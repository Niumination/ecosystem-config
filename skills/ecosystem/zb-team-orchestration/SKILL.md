---
name: zb-team-orchestration
description: Use when setting up multi-bot Kanban orchestration.
---

# ZB-Group Multi-Bot Repo Orchestration (Hermes Kanban)

Set up a shared Kanban board so researcher/writer/developer profile bots can work one repo as a team, with the coordinator (default profile) reviewing and pushing to GitHub.

## Procedure

1. **Board + workdir** — one board per project as a hard boundary:
   ```
   hermes kanban boards create <name> --name "<Title>" --description "..." --switch
   hermes kanban boards set-default-workdir <name> /home/agentuser/<name>-work
   git clone <repo-url> /home/agentuser/<name>-work/<Repo>   # git identity lokal per repo
   ```
2. **AGENTS.md at the repo root (workdir)** — always-on team rules every worker reads: role table (researcher/writer/developer/coordinator), what each may do, and hard gates (e.g. no performance claims, append-only artifacts, coordinator-only GitHub push). Commit it to the repo.
3. **Task cards with dependency chains** — research tasks for `researcher`, content drafts for `writer` (state `review`), code tasks for `developer` with `--parent <research-task-id>` so they stay `todo` until the parent research is done.
4. **Check profile toolsets BEFORE creating cards** — see Pitfall 1. Fix now, not after workers block.
5. **Dispatch** — gateway dispatcher (`dispatch_in_gateway` default true) auto-claims ready tasks; `hermes kanban dispatch --max N` forces manual dispatch. Watch `hermes kanban stats` / `list` and `ps` for worker processes.
- **Review loop** — writer output lands as `review` status; coordinator reads it via `hermes kanban show <id>`, approves or comments. Coordinator pushes accepted work to GitHub via Composio (git push CLI fails in this environment).
- **Quant/backtest task cards** — follow `references/backtest-methodology.md` (costs in engine, robustness gate, NOT VERIFIED labels) when authoring or reviewing backtest tasks.
7. **Announce** — post a status summary to the ZB-Group topic via Telegram Bot API (token from `~/.hermes/.env`, never printed).

## Pitfalls (read before first dispatch)

- **Profiles created as web-only/no-mcp have NO kanban toolset — their workers cannot `kanban_complete`, so tasks hang `running` then flip `blocked` with a protocol_violation ("session lacks kanban tools").** Before dispatch, fix ALL of: `platform_toolsets.cli` AND `platform_toolsets.telegram` to `["no_mcp","web","kanban","file","terminal"]`, and set `agent.disabled_toolsets: []` (a stale `[kanban]` there silently removes the one toolset workers need). `"web"+"kanban"` alone is INSUFFICIENT for any code/file task — workers will block with "this session exposes only kanban_* + web tools" even though config looks plausible; `file` and `terminal` must be listed explicitly. If `config set` rejects list args, edit `~/.hermes/profiles/<p>/config.yaml` directly. Verify the fix empirically before re-dispatching: `hermes -p <p> -z "list your tools" --cli` — the answer must mention terminal AND read_file/write_file, not just web_search. Config is read at worker spawn, so no gateway restart is needed — just `kanban unblock <task-id> --reason ...`.
- **When `kanban show` doesn't reveal why a task is blocked, read the DB directly:** `sqlite3 ~/.hermes/kanban/boards/<name>/kanban.db "select id,status,last_failure_error,consecutive_failures from tasks"` — `last_failure_error` carries the worker's verbatim last output and the exact tool that was missing.
- **Never trust a task's first blocked failure as its only symptom** — one profile can fail for TWO stacked config reasons (missing platform_toolsets entries AND a non-empty disabled_toolsets); fix one, re-dispatch, and it blocks again with a new message. Grep the whole profile config for `toolset` and `disabled` before declaring fixed.
- **Fix profile configs for ALL profiles in one pass** (researcher, writer, developer) — fixing only the profile that complained leaves the next one blocking a different task an hour later.
- **A task blocked by retry circuit needs an explicit `kanban unblock` after fixing the root cause** — it does not retry itself.
- **Give task bodies enough context to stand alone** — workers see only the card text, not this conversation. Include file paths, repo URL, and exact deliverable expectations in the body.
- **Non-developer workers (especially researcher) don't know the workdir — a review task blocks with "repo cannot be identified anywhere"** unless the card body carries the ABSOLUTE path to the clone. When it already blocked, `kanban unblock <id> --reason "<absolute repo path> + exact files to review"` and it completes on the next run.
- **Non-spawnable or blocked tasks show as Spawned: 0 with no error** — check `kanban show` events to distinguish 'nothing ready' from 'spawn failed'.
- **`review_dispatch: true` in config means worker RESULTS need coordinator approval** — expect a `review` status in the pipeline; don't treat it as a dispatch blocker.
- **Dependency via `--parent` keeps child tasks `todo` and auto-promotes them when the parent completes** — use this instead of manually re-dispatching in sequence.
- **Coordinator GitHub push via `composio proxy`**: for a handful of files, PUT contents API per file — include `sha` for EXISTING files (GET `.../contents/<path>?ref=main` first), omit it for NEW files; PUT without sha on an existing file returns `"sha" wasn't supplied`. Body is JSON (`message`, `content` base64, `branch`, optional `sha`); pass it with `--data @file` and delete the temp file after. Compose the JSON with `json.dumps` in Python, never string-interpolated shell.
- **For bulk sync (more than ~20 files) use the Git Data API instead of the per-file contents loop** — a per-file PUT/GET loop gets rate-limited or intermittently fails at scale and retrying takes as long as the first pass. One atomic commit: POST `git/blobs` (base64) per changed file → POST `git/trees` with `base_tree` = current head tree and items `[{path, mode:'100644', type:'blob', sha}]` (or `sha: null` for deletions) → POST `git/commits` `{message, tree, parents:[head_sha]}` → PATCH `git/refs/heads/main` `{sha, force:false}`. Then `git fetch && git reset --hard origin/main` locally. Verify with the trees API (`git/trees/main?recursive=1`) comparing `git hash-object` of every local file to remote blob shas — content-match, not file-count.
- **Never let a worker dump hundreds of per-item files into a schema-gated or public directory** — one file per signal/event bloats the repo and makes every future push a bulk sync. Keep bulk run logs as a single JSONL under a results/ dir; expose only schema-valid per-record files where the format demands it.
- A long multi-file push loop can fail a handful of PUTs transiently — collect the failures and retry only those once before reporting done, then verify via the repo's git trees API.
- **Don't judge push success by per-PUT return flags** — when files already exist remotely, the loop's 'fails' count is mostly false positives (each one may just be the `sha wasn't supplied` 422). After any bulk loop, reconcile with the trees API (`git/trees/main?recursive=1` vs local `git hash-object` per file) and push only the true drift.
- **Trust the PUT error over the GET probe: a contents-API PUT that returns 422 `"sha" wasn't supplied` means the file EXISTS remotely, even when `GET .../contents/<path>?ref=main` just returned 404** (the GET probe is unreliable for recently pushed files). When the PUT demands a sha, re-GET the sha and PUT with it — or skip GET probes entirely and reconcile against `git/trees/main?recursive=1` first, pushing only true drift. This halves the PUT volume and avoids rate-limit churn.
- **Never mass-GET-probe in a batch loop — the proxy/API budget exhausts mid-batch and every subsequent GET returns a false 404**, so the loop 'verifies' already-pushed files as missing and triggers pointless re-PUTs (which 422). Verify content-match in a paced single-file pass (`git hash-object <f>` vs remote sha, ~1s apart); if a file 404s in a batch but matched earlier one-by-one, treat it as rate-limit noise and recheck it alone later.
- **The trees API can lag or under-report right after a burst of contents-API commits** — a 'missing' path it lists may already exist (confirm with a spaced-out per-file GET). Give the API a settle delay after bursts before the final parity check, and reconcile before re-pushing anything.
- **When the task comment is 'NO COMMENT' but the task is done, the deliverable usually exists as a local commit in the workdir clone's git history** — recover with `git log --all --oneline` / `git show <sha> --stat`, then `git fetch origin && git reset --hard origin/main && git cherry-pick <sha>` onto main before pushing. Commit objects survive even after the workspace prune; disk files and branches do not.
- **Check task attachments before hunting the workdir: documents produced by non-pushing workers (writer/researcher) often land as task attachments at `~/.hermes/kanban/boards/<name>/attachments/<task-id>/`** — duplicate-numbered copies (`_1.md`) may be the real content while the plain-named file is a 5-byte stub; check file sizes and copy the largest valid one into the repo, audit for secrets, then push.
- **Worker deliverables may land on a separate git branch/worktree, not the main workdir** — a 'done' task with nothing new in the clone usually means the worker committed to its own branch (check `git branch -a` and `git worktree list`; the kanban run summary names the branch/commit). Merge that branch into main, re-run the tests yourself, then push ALL changed files (git diff --name-only origin/main main) via the Composio PUT loop — a file-by-file contents-API push must include every changed file, not just the 'headline' ones.
- **`kanban create` takes the title as a POSITIONAL arg (no --board/--title flags)**; the board is whatever is currently selected. Use `--json` and grep the returned id for dependency wiring.
- **Worker completion workspaces under `~/.hermes/kanban/boards/<name>/workspaces/<task-id>/` are pruned after the task closes** — extract/merge deliverables promptly; they may exist only there (or on the worker's branch) and nowhere else.
- **Review worker deliverables before pushing: run the code locally (syntax check, execute against sample data), grep for secrets/long-hex tokens, and diff `git ls-remote` vs local — workers occasionally leave corrupted or duplicated-block files on disk even when their task comment claims success** (verify the artifact, not the comment).
- **Worker tasks whose deliverable is an infra action only the coordinator can do (Pages enable, token-gated push) block by design** — do the infra step yourself as coordinator, then unblock the worker with a reason naming exactly what was done so it can verify and close (`kanban unblock <id> --reason "docs/index.html pushed + Pages enabled from main:/docs; verify URL and complete"`). Only `/` and `/docs` are valid source paths (not a custom folder like `/dashboard`) — write the generated `index.html` to `docs/` via the contents API, then `POST /repos/<r>/pages` `{"source":{"branch":"main","path":"/docs"}}`. Verify with `GET .../pages/builds/latest` (status `built`) and `curl` the `html_url` for HTTP 200. Set the coordinator, not the worker, as the card's completion path when the deliverable is an infra action like this.
- **Don't push worker build artifacts** (e.g. generated `dashboard/index.html`, `__pycache__`) — add `.gitignore` for them; push source only.
- **When a sprint changes the project's conclusions, sync the standing docs (README phase checklist, VERIFICATION/strategy docs) in the same pass as the results push** — a repo that still says 'iteration running' while the last sprint triggered a stop criteria misleads every future reader, and a full end-of-project audit (tests, leak scan, remote parity, docs-vs-results consistency) is the coordinator's closing step, not the workers'.
- **Protect schema-gated directories (e.g. `signals/`) from worker output formats** — a backtest worker may dump an array-root JSON log there, breaking the parser/CI test suite (`root harus object JSON`). Keep such dirs strictly one-artifact-per-file per schema; relocate bulk run logs to a results/ dir and re-run the test suite as a merge gate before pushing.

## Monitoring long-running tasks (GB-scale downloads, big builds)

- **Track progress via heartbeat payloads in the DB, not by re-running the work:** `select payload,created_at from task_events where kind='heartbeat' and payload is not null order by id desc` — workers self-report progress notes (e.g. "2020-2023 done; 2024-2025 downloading"). A fresh `last_heartbeat_at` within a few minutes = alive; answer the user's 'cek hasil' checks from these notes plus a `du` on the workspace.
- **Distinguish 'running normally but slow' from 'stalled' before intervening** — a multi-GB download legitimately runs for hours; unblocking/re-dispatching a healthy long task restarts it from scratch.
- **Per-user check-in cadence: on every 'no results yet' message, pull board list + last events + workspace size and report concrete progress** (what finished, what's downloading, ETA) — never answer 'still running' without evidence from the DB.

## Health-check routine (user asks "status orkestrasi / pekerjaan tertunda")

- Check in this order: `systemctl --user is-active hermes-gateway` → `hermes kanban stats` (any blocked/running) → failed systemd units (`systemctl --user list-units --state=failed`) → last runs of backup timers via `journalctl --user -u <unit> --since '<date>'` → cron jobs.
- Backup failures surface HERE first: a Drive-quota 403 (`storage quota has been exceeded`) or a crashed script makes the timer's unit show failed while the board looks fine — check backup unit journals on every orchestration status request.
- Before declaring fixed, `systemctl reset-failed` the unit and verify the actual root cause (e.g. dangling symlinks breaking copytree), not just the crash symptom.

## Reporting style (user preference)

- Reports to the group/user: concise Bahasa Indonesia, status table or labeled lines, transparent about anomalies and fixes applied mid-way.
- Credentials never printed to chat/logs/files; report file reads, not contents.
