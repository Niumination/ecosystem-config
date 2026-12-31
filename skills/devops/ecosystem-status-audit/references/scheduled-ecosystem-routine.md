# Scheduled ecosystem/biome upkeep

Use when the owner explicitly asks for periodic (cron) ecosystem/biome upkeep, or asks to schedule `up-eco`/`up-biome`. Manual `up-biome` remains the default; scheduling is opt-in and must be monitor-gated. Do not treat this as a reason to activate the whole cron ledger.

## Job design

- One routine job: read-only drift sweep plus an agent only when the monitor shows a real change. Schedule by risk, not by emptiness; a typical every-6-hours or daily routine is enough. Do not activate every existing job.
- One biome job: a weekly full sweep, or the owner's explicit cadence, with read-only output. Keep `up-biome` manual if no explicit scheduling request exists.
- Delivery: main DM (`telegram:<chat_id>`), set both `deliver` and `failure-deliver`. Do not use `origin`; it resolves to the job's creation thread and can misroute automation.
- If a job must never call an agent, use script/no-agent. If it may act on change, use agent plus monitor. A job that always runs an agent on every tick is a fixed cost, not a routine.
- Keep existing `up-eco-lightfix` and eco-guard jobs paused unless the owner asks. Fold their checks into the monitor/routine instead of adding parallel jobs.
- Before enabling: create or edit, inspect `jobs.json`, run once, read the output, confirm delivery, then enable/resume only when desired. A job that is registered but has a stale next run and failures is not healthy.

## Monitor contract

Write a read-only monitor that emits stable, actionable output:

- No timestamps, absolute temp paths, PIDs, raw free-disk bytes, or volatile job counts unless they are the decision signal. Normalize numbers/units or exclude them.
- Only `[MASALAH]`/`[PERIKSA]` lines plus a short stable status. An all-clear output should be brief and byte-identical.
- Never write the repo, config, or cron state. No commits, pushes, restarts, deletes, or cleanup. If the monitor writes state, the next run changes.
- Run it two to five times consecutively and compare SHA-256/diff before relying on silent mode. If hashes differ, inspect each volatile field and normalize or exclude it. Do not enable a monitor that cannot produce stable output.
- A new job or changed schedule legitimately changes a job-count signal; that is a real change, not noise. But the routine itself must not mutate jobs.

## Routine decision procedure

1. Run the monitor; capture output and hash.
2. If byte-identical to the last known good and status OK: reply exactly `[SILENT]`. Do not run `up-eco`, `up-biome`, or lightfix. Do not append commentary.
3. If changed or drift: run read-only checks (`up-eco`; `up-biome` only when the scope requires it) and diagnose.
4. Run `up-eco-lightfix` only for skill/INDEX/registry/manifest drift (derived artifacts), never for repo dirty/deploy/decision items.
5. Include eco-guard in the monitor or run it read-only. Do not activate a separate job by default.
6. Report: verdict, changed signals, fixes applied (only allowed read-only/derived), decisions awaiting the owner, next action.
7. Never execute owner-decision actions: Vercel non-live changes, disk cleanup, Composio install/removal, data/archive deletions, skill deletion/merge, Mac Hermes upgrade, config/DNS/ingress/restart, or provider changes. Report them as decisions; do not "fix" them in routine.
8. If a fix is read-only and explicitly allowed by the owner, do it; otherwise propose it.

## Biome audit procedure

- Use the full sweep plus cross-host. Read-only by default.
- Cross-host: test the exact direction and report `UNREACHABLE` per direction. A refused port is not host-down evidence; check Tailscale/SSH policy first. Do not infer the reverse from one successful direction.
- Disk trend: one JSON entry per run with every probed host and an explicit missing list; the next delta must compare the same host set. A partial entry can fake a spike or drop. Use a stable cache path; keep volatile values out of the monitor hash if they would change every run.
- Archive integrity: newest archive SHA256SUMS, sample the largest files, backup age threshold, restore-kit presence. "Hash OK" does not prove the whole backup is complete.
- Data-warga guard: pgdump exists, size within ±30% of baseline, and not pushed plain. PII stays local or encrypted.
- Output: verdict per node, ranked drift, disk delta/day, archive/data status, decisions. No fixes unless approved.

## Verification

- `hermes cron list` is not a total. Read `jobs.json` for total/enabled/inactive, `last_status`, and `next_run_at`.
- Confirm the delivery target by editing `deliver`/`failure-deliver` and reading the job ledger; do not assume it.
- Run one job manually, read its output, and verify no forbidden actions (no commit/push/restart/DNS/decision).
- After any routine agent run, check repo status. If it made changes, stop and report; a routine should not leave dirty work unless explicitly allowed.

## Prompt skeleton

- Routine: monitor first; if unchanged and OK, `[SILENT]`; otherwise read-only up-eco/lightfix on derived drift only; report decisions; no commit/push/restart/DNS/decision actions.
- Biome: read-only full sweep plus cross-host; write disk trend/archive/data checks; report per-node verdicts and decisions; no fixes or mutations.

## Pitfalls

- Do not enable silent mode on a monitor that has not produced stable output twice; a one-off clean run can hide a timestamp/path leak.
- Do not use `origin` delivery for automation.
- Do not conflate "job exists" with "job healthy"; read last status/next run.
- Do not run a full sweep on every tick just because it is scheduled; that defeats the purpose and wastes budget.
- Do not execute a decision item because the routine found it; that is the gate the owner set.
