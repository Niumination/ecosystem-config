---
name: omb-operations
version: 0.1.0
description: "Use when diagnosing an OpenMausBot instance or its glue."
license: MIT
platforms: [linux]
---

# OMB Instance Operations

## Layout (zb-vela instance)

- App: npm package `openmausbot`, pinned 0.1.130, installed globally under the bundled node. Upstream `milind-soni/OpenMausBot` releases faster than deployments are updated — verify the installed version (`grep version <global>/node_modules/openmausbot/package.json`) before assuming upstream behavior or docs apply.

## Deciding whether to upgrade OMB ("perlu di-update?")
- Check installed vs latest: with the bundled node on PATH, `npm ls -g --depth=0 | grep -i openmaus` for installed, `npm view openmausbot version` for latest. `openmausbot --version` is NOT supported (prints help), so use npm.
- Read release notes via `GET /repos/milind-soni/OpenMausBot/releases?per_page=15` (Composio proxy) before recommending anything. Many releases are desktop-app/UI work (chat compactness, Cloud sign-in, pairing, model picker, Windows installers) that do NOT touch the headless `--no-pair` server surface (API :8799, routines, OAuth, write-back).
- Default to DEFER on a healthy instance: service active, 0 restarts, health 200, routines running. A 40+ version jump carries regression risk to a stable config (pairing, topic routing, routines) for zero benefit when the changes are desktop-only. Present installed/latest + a relevance summary and let the user decide; never auto-upgrade.
- If upgrading is approved: back up `routines.json` + data first, then verify with the stop→write→start order from the routine-write-back section below.
- Launch: `~/zb/omb-new/start.sh` → `openmausbot serve --port 8799 --no-pair`, systemd user unit `ombnew.service` (MemoryMax 1G, MemoryHigh 800M).
- State runtime: `~/.openmausbot-ombnew/` (bots.json, config.json, bots/, memory, browser profiles, messages.db — all bot chat history lives here, not in per-bot workspaces). Not in git; protected only by VPS backup. Static fallback copies live under `~/zb/omb-backup-<timestamp>/`.
- Glue scripts `~/zb/omb-new/` (start.sh, novnc-gate.mjs, relay-bridge.mjs): now published as repo pair `Niumination/zbmaus-vela` (PUBLIC: services, generified systemd units, install.sh, docs incl. bots.json schema) + `Niumination/zbmaus-vela-secrets` (PRIVATE: real env files, bots.json, per-bot souls, config.json, production units incl. zb-humanoid agent token). Local working copies: `~/zb/zbmaus-vela{,-secrets}`. Restore = zbmaus-vela install.sh, then copy secrets repo contents back to original paths, `chmod 600 env/*`, restart units. Keep the pair symmetric on config change: public = how to set up (no real values), secrets = actual credentials & live state. `Niumination/ecosystem-omb` remains registry/policies only — never assume `git pull` covers instance glue from it. Fresh-server installs by another Hermes agent follow `docs/INSTALL-PROMPT.md` in the public repo (full procedure incl. 9Router setup + cloudflared http2 drop-in); point the remote agent at that file instead of re-deriving the steps.

## Diagnosing

1. `systemctl --user status ombnew` for liveness; `curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8799/` for the UI; `curl 127.0.0.1:20128/v1/models` for the routing engine.
2. Read `/tmp/omb-serve.log` — the unit sets `StandardOutput/StandardError=append:...`, so journalctl shows nothing for this service. The log grows forever: always grep a tail window (`tail -c 200000 ... | grep -i error`), never the whole file.
3. Per-bot activity: grep `[omb-turn] bot=<uuid> text=...` lines; count by uuid to see which bots serve traffic.
4. Known non-fatal failure mode: the auto skill-review feature calls OpenCode background and fails with "Insufficient balance" after 3 retries. Chat/memory/turns are unaffected — treat those log errors as noise unless the user asks for a fix (fix = top up OpenCode credits, or set `features.skillReview=false` in config.json); report it as a separate issue, not an OMB outage.
5. Model catalog caching: OMB fetches the 9Router `/v1/models` list live, but per-engine driver caches live in `providers/engine-models/*.json` inside the data dir (opencodeGo, claude, grok, …). After a 9Router upgrade, a stale cache still serves old model lists — verify freshness there before assuming OMB shows the new catalog. Don't blanket-delete the cache to refresh: OMB re-fetches on restart, and a deleted file changes the engine's stored `default` model (diff against a backup copy before accepting).

## Per-bot model fix ("banyak model bermasalah")

- Bot model config lives in `bots.json` per bot under `modelSelection: {instanceId, model}` (NOT top-level `model`/`engine` keys — bots.json is a state dump; check `modelSelection`).
- **Free-chain fallback (5 Des 2026)**: set `instanceId: "openaiCompat", model: "free-chain"` on all bots using 9Router. `free-chain` is a 9Router combo (kind: fallback) with models `["kilo/kilo-auto/free", "llm7/codestral-latest"]` — auto-fallback if first model is rate-limited, dead, or errors. No bot restart needed; 9Router handles fallback at request level.
- Before reassigning any model, LIVE-TEST each candidate through the 9Router: `POST 127.0.0.1:20128/v1/chat/completions` with the real model id and max_tokens >= 200 (low max_tokens returns empty content from reasoning models — looks dead when it isn't). Parse with `json.JSONDecoder().raw_decode` — 9Router sometimes emits trailing bytes/whitespace after the JSON. HTTP 429 on all models of one upstream chain (e.g. `oc/*`) = account-level quota exhausted, not per-model breakage; reassign to a different engine's model, don't retry the chain.
- Apply with the same stop→edit→start order as routine prompts: `systemctl --user stop ombnew` → backup + edit `bots.json` on disk → `systemctl --user start ombnew` → verify via `GET /api/bots` (shows live modelSelection per bot).
- After the fix, push the changed `bots.json` to `Niumination/zbmaus-vela-secrets` (Contents API, blob-hash verify) and refresh `~/zb/zbmaus-vela-secrets/bots.json` — keep the secrets pair symmetric on any config change.
- Engine caches (`providers/engine-models/<engine>.json`) may keep a dead `default` model after reassignment; harmless once no bot uses that engine — leave it until the engine itself is re-enabled.
- Dead-model signatures seen on the 9Router: HTTP 410 `ModelDeprecated` = the upstream removed the model (never comes back — reassign permanently); HTTP 429 `FreeUsageLimitError` on every model of an engine chain = account-level free quota exhausted; CF error 1033 on a bot's custom openai-compat instance = its tunnel host is dead, re-point the bot to a live engine instead of waiting.
- The same custom endpoint dying (e.g. a Kaggle tunnel that is only up when a session runs) silently kills its bots — audit ALL bots' `modelSelection` against live endpoints whenever the user reports 'models are broken', not just the ones in recent log errors.

## Webhook integrations (external callers → OMB)

- OMB webhooks are async (202 + `runId`); synchronous callers must go through `~/zb/omb-new/relay-bridge.mjs` on :8801. Load `references/webhook-bridge-contract.md` for the exact request/response contract and the `/api/webhooks` creation surface before writing any adapter — generic HTTP helpers use different field names and will silently fail.
- Give each new surface its own bot + webhook; sharing the production humanoid webhook mixes replies across surfaces.

## Repo pair (zbmaus-vela / -secrets / -eco) — sync & audit
- THREE repos exist now: `zbmaus-vela` (PUBLIC blueprint, 19 files), `zbmaus-vela-secrets` (PRIVATE), and `zbmaus-vela-eco` (PUBLIC zero-credentials ecosystem snapshot: chief + 6 bots roster, routines, souls, team memory). When asked to 'sinkron ke semua repo terkait', audit ALL three, not just the pair.
- Local `~/zb/zbmaus-vela{,-secrets}` working copies are NOT live git repos (no commits / no .git) — sync happens via the Contents API per file, never `git pull`.
- Parity check: compare per-file git-blob hash (`sha1('blob <len>\0'+data)`) against the remote tree listing; a public README can drift (remote gains sections the local copy lacks) — overwrite local from remote when remote is newer.
- A daily OMB routine ('Sinkronisasi & Pembaruan Harian zbmaus-vela-eco', cron 23:00 WIB) pushes eco+secrets updates; before hand-syncing, check the repos' latest commit timestamps first — the routine may have already done it.
- Snapshot roster check: eco `ecosystem/bots.json` stores `chief_bot` + `teammates` (7 total = DB truth); `bots.json` on disk is a flat list — count both sides before declaring drift.

## Editing routine prompts (routines.json write-back trap)

- OMB keeps routines in memory and **writes them back to `routines.json` on PATCH and on shutdown/restart**. Editing the file while the service is live, or using `PATCH /api/routines/:id` with a `prompt` field, silently loses the new prompt — the API returns 200 but GET still shows the old text.
- Reliable order: **stop the unit → edit `routines.json` on disk → start the unit → verify via `GET /api/routines`**. Back the file up first. Confirm success by checking a distinctive token in the served prompt, not by trusting a 200 PATCH.
- API surface notes: `POST /api/routines/:id/run` queues a run and returns `{run:{id,status:'queued'}}`; there is no `GET /api/runs`, `/api/runs/:id`, or `/api/routines/reload` route. `PATCH /api/routines/:id` accepts `enabled` for toggles but ignores `prompt` updates.
- Running bots inherit NOPASSWD sudo grants for external helper scripts; verify a migration end-to-end by grepping the sudo journal for the exact helper command issued from a task workspace, since a manual test call does not prove the bot uses the new path.

## Computer surfaces ("tidak ada komputer yang aktif" / routine runs failing on file access)

- Diagnose a bot's computer from source + data, not from another bot's report: read `dist-server/server/` (surface.js `resolveSurface`, index.js mount logic) and check each bot's `computer` field in `bots.json` (`null` = no explicit surface → falls through to cloud, which fails when Boat is unconfigured, and the bot then improvises in a remote sandbox where VPS paths don't exist).
- `runOn` semantics: schema is `z.enum(["maus","cloud"])` — **`maus` = run on THIS server**, `cloud` = Boat cloud. There is no "box"/"vps" value; proposing a rename is a schema error. When an external bot suggests changing `runOn`, verify the enum in source before touching it.
- Surface options for a bot's `computer` field: `cloud` (Boat, needs Boat API key in Settings), `vm` (Local VM — a docker container on this host), `local` (host computer — requires the Electron desktop app grant, impossible on a headless `serve` install), `browser`, `off`.
- Local VM viability on a headless VPS: docker daemon may be up while the OMB user still can't use it — check `id` vs docker group membership and `/var/run/docker.sock` perms (`docker info` permission-denied = group issue, not daemon-down). Fix = add user to docker group + one service restart (group membership only re-reads on restart). The VM route mounts the bot's workspace, so routines regain file access without Boat or Composio.
- Forensic path for failed routines: query `messages.db` (node:sqlite DatabaseSync, readOnly) for the failing thread — the bot's own tool calls (e.g. `agents_select_computer` → all surfaces dead → improvised elsewhere) reveal the root cause that log lines don't.
- Two extra routine-failure signatures: missing binaries the prompt assumes (e.g. ffprobe — install or remove the step) and context overflow ("provider reasoning details exceeded the size limit" — the routine prompt/instructions need trimming), not surface problems; triage all three before blaming routing.
- The stop→edit→start routine-write-back order applies to any bots.json/routines.json change; back up first.

### Local VM setup recipe (surface `vm`)
- Status endpoint: `GET /api/local-computer` on the app API port — fields `daemonUp`, `image`, `managed`, `imageMatches`, `container`, `desktopReady`, `ready`, `problem`. Triage in that order; `problem` carries the real failure text. Lifecycle: `POST /api/local-computer/pull` (build/verify managed image), `/start`, `/stop`, `/run` (create+start container), `/remove`. There is no `/create` — `/run` creates the container; calling `/run` when one exists returns `A Local VM already exists` (remove first). `/start` alone does NOT create a missing container — it reports `container: missing` / `Create the Local VM`. Container name: `openmausbot-computer`.
- Expected managed image tag is `localhost/openmausbot/cua-local-vm:driver-<driverVersion>-v6` — NOT `latest`. A locally built image tagged `latest` shows `imageMatches:false`; retag to the driver-tagged name and re-check before assuming the build is wrong.
- Pre-build the image manually instead of letting the first bot wake build it: extract the `managedImageDockerfile` function + `BASE_IMAGE_REPOSITORY/DIGEST`, `CUA_EXECUTABLE`, `CUA_SOCKET` consts from `dist-server/server/container-computer.js` via Python regex, substitute the placeholders, and `docker build -t localhost/openmausbot/cua-local-vm` the result — never hand-write a Dockerfile from memory.
- The VM's entrypoint mkdirs `/home/cua/workspace` (the bind-mounted bot workspace) at startup. Host workspace dir owned by a uid the container's `cua` (1000) can't write shows `Permission denied` in `problem` even after the bind mount is correct — fix with `setfacl -m u:1000:rwx` (+ `-d -m` default) on the workspace dir, then stop→rm→re-`run` the container; the failed startup attempt does not self-heal. Verify the ACL by `docker exec -u cua openmausbot-computer mkdir -p /home/cua/workspace/sub` before restarting.
- After any group/docker or image fix, `docker rm -f openmausbot-computer` before re-running so a stale half-started container doesn't mask the fix.
- Distinguish stale errors from live ones before chasing permissions: `desktop_error`/`problem` can show an OLD failure after the underlying fix landed — reproduce the failing step directly in the container (`docker exec -u cua openmausbot-computer <step>`), and if it succeeds, just re-`/run` instead of re-fixing.
- If the workspace fix survives restarts but mkdir still fails, check the ACL **mask**, not just the ACL entries: a `chmod 0700` run inside the container (workspace prepare script) rewrites the mask to `---` and voids every `u:1000` entry. Fix recursively with mask included: `setfacl -R -m u:1000:rwx,d:u:1000:rwx,m::rwx,d:m::rwx <workspace>`.
- VNC/X failing with `hostname: Temporary failure in name resolution` inside the container is a DNS/host-entries problem, not permissions: Docker copies the HOST resolv.conf into the container when no `/etc/docker/daemon.json` exists, so with systemd-resolved + Tailscale DNS the container never gets embedded DNS 127.0.0.11 and its own hostname doesn't resolve. Permanent fix: give the image an ENTRYPOINT wrapper (`grep -q "127.0.0.1 $(hostname)" /etc/hosts || echo "127.0.0.1 $(hostname)" >> /etc/hosts; exec "$@"`) before `exec supervisord`, rebuild, and retag to the driver-versioned tag. (One-off host-entry `docker exec` fixes don't survive container recreation.)
- Port conflict triage: `POST /run` creating the container then erroring on start can be the viewer port (`127.0.0.1:6080`) already bound by a host noVNC/websockify service — check `sudo -n ss -ltnp | grep 6080` and free the port (stop/disable the unused host service) before re-`/run`; OMB has no port override.
- Full recreate order when state is broken: `POST /api/local-computer/remove` → `POST /run` (OMB supplies all create args — labels, hostname, caps, mounts, port map). `docker run` by hand produces a container OMB doesn't recognize as managed.
- Container uid mapping: container `cua` = uid 1000, but host uid 1000 may be a different user (e.g. `ubuntu`) while the OMB workspace is owned by another uid (1002); never chown — grant via ACL on the host path. End-to-end verification: `GET /api/bots/<bot-uuid>/local-computer` for that bot (all fields true, `problem:null`) + `POST .../local-computer/screenshot` and check the PNG actually shows an XFCE desktop (API-ready with a black frame still happens).

## Verifying a Composio reconnect ("sudah di reconnect, periksa")

- Read the API key + user id from `config.json` section `composio` in Python and never print them; then call `https://backend.composio.dev/api/v3` directly with header `X-API-Key` (urllib is fine). The composio CLI/proxy endpoints are not needed for verification.
- Endpoint gotchas: `GET /api/v3/tools?toolkit_slug=youtube` lists real slugs (they are NOT raw YouTube method names — e.g. `YOUTUBE_GET_CHANNEL_STATISTICS`, `YOUTUBE_UPLOAD_VIDEO`; `YOUTUBE_VIDEOS_LIST` does not exist → 404 `Tool_ToolNotFound`). Execute = `POST /api/v3/tools/execute/{SLUG}` with body `{"user_id": <uid>, "arguments": {...}}`.
- Distinguish auth failure from quota failure before concluding anything: revoked/disconnected token = `invalid_grant`/`401`-class; a shared-project `429 Quota exceeded` (Composio runs YouTube calls through its own Google project, ~25k searches/day globally) means the connection is VALID but the call was refused — verify with a cheaper-slug call or via the local helper before reporting 'still broken'.
- Report verdict-first: connection status ACTIVE + alias/account id, then a live tool call result, then the quota caveat. Fix order already agreed with the user: reconnect Composio first, monitor the next routine run, and only consider the Local VM route for routines that genuinely need VPS bash/file access (ffmpeg, workspace files) — do not push VM unprompted.

## Messaging a bot from the coordinator (Hermes side)

- Send into a bot's chat with `curl -X POST http://127.0.0.1:8799/api/bots/<bot-uuid>/messages -H 'Content-Type: application/json' --data-binary @/tmp/payload.json` (write the JSON payload to a file first). Port 8800 rejects `/api/bots/...` with `Unknown webhook endpoint` — 8799 is the app API, 8800 is ingress webhook only. The loopback path needs no auth token and returns the thread id + message id on success.
- Read the bot's chat from `~/.openmausbot-ombnew/messages.db` read-only (`file:messages.db?mode=ro`, table `messages(thread_id, id, at, role, text, json)`); get the thread id from a recent message row or `thread_state`. Long bot turns are mid-turn-cut in the last row — check the tail rows for a final answer before judging.
- Bot turns may lack file tools, so a bot stuck asking for a 'computer' to write workspace files will loop on `agents_select_computer` forever. Break the loop yourself: the coordinator has direct filesystem access — write the files into `workspaces/<bot-workspace-uuid>/...` (task dirs, `memory/`, `produksi/`), then message the bot with the exact paths written and an explicit 'do not retry / do not create a cleanup routine' instruction. Label any reconstructed file with a provenance header naming its source message, so the bot treats it as reconstruction, not a live artifact.

## Device pairing ("tidak bisa diakses" from a new device)
- Sessions are per-browser; a new browser/device must pair first. Server is healthy if service active + domain 200 + 0 log errors — check registered sessions in `sessions.json` (labels + lastSeenAt, no secrets) before diagnosing deeper.
- Mint a pairing code: `openmausbot pair --label "<device>"` (needs node bin dir on PATH) → give the user the code + `https://zbmaus.abstract.biz.id/pair` — codes are single-use and expire in ~15 min.

## When reporting status

Give service uptime + restart count, endpoint codes (tunnel and localhost), engine reachability, active bots, and any persistent log errors — user expects concise verdict-first Indonesian reports with one-line command evidence.