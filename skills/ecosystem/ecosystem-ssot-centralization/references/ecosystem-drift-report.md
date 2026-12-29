# Ecosystem drift report

Use after an SSOT pull/expand, or when a device inventory may have drifted from the repo. The report is read-only: it compares desired state with evidence and records gaps. It does not authorize cleanup, deletion, service changes, or DNS/tunnel changes.

## Procedure

1. **Sync state.** On the reporting device, `git fetch`, then `git pull --ff-only origin main`. Confirm `git status` is clean; record the commit. If the pull conflicts, resolve from the remote commit or stop and report; do not force-push.
2. **Run the structural check.** Run the ecosystem/config validator and record the exact summary line. If it fails, list the missing/extra identifiers and whether they are tracking or content issues.
3. **Inventory vs desired state.** For each device/service/domain in scope, compare:
   - device role/status, address, host, platform
   - service IDs, ports, bind address, runtime/unit, health path
   - listeners, units, timers, failed units
   - Docker containers/images/network
   - cron/A2A jobs and enabled count
   - disk/uptime/public probes where relevant
   - tracked vs untracked files: use `git ls-files` and `git check-ignore -v`, not `ls` alone
4. **Label evidence.** Distinguish:
   - `verified` — direct probe or command output you ran
   - `owner-reported` — a device owner's cross-check, clearly attributed
   - `UNCHECKED` — not observed
   Never present owner-reported numbers as independent proof, and never present `UNCHECKED` as OK.
5. **Write the report.** Use a summary table, a per-item cross-check, a drift/notes section, and a next-actions section. For each drift item give: field, expected, actual, evidence, impact, and whether it is blocking. Keep secrets out; refer to vault names only.
6. **Commit the report as its own small change.** Do not bundle it with live config changes. If the report finds a config gap, record it and ask for approval; the report itself is not approval.
7. **Close the loop.** Tell the device owner exactly which fields were checked, which are owner-reported, and which remain `UNCHECKED`. If a mismatch appears, ask the owner to re-probe that specific field rather than rerunning the whole report.

## Report shape

```markdown
# Drift Report — <device> (<date>)

Read-only. No live service changed.
Basis: <inventory/source commit> + <pull commit> + <cross-check source>.

## Summary
| Area | SSOT | Live / cross-check | Status |
|---|---|---|---|

## Cross-check
| Item | Expected | Actual | Evidence | Result |
|---|---|---|---|---|

## Drift / notes
1. ...

## Next
- ...
```

## Gates

- A drift report is not a backup, restore, or cleanup approval.
- A clean pull is not proof that the data plane is intact; verify counts/storage/upload where applicable.
- A shallow clone or ignored file cannot establish absence; check tracking and ignore rules before reporting missing.
- Do not merge or apply device-file changes from another device without the one-writer/review rule and the owner's explicit decision when role or ownership changes.

## Cleanup follow-up

When the report identifies a duplicate unit/config and the owner gives gas:

1. Record the current unit state, ExecStart, enabled state, metrics/listener ports, and the rollback command before changing anything.
2. Identify the canonical unit. Disable/stop the duplicate, keep the canonical active. Do not stop both.
3. Verify the metrics port count, process count, and all public routes through the surviving tunnel/path. Record actual outputs, not assumptions.
4. If any route fails, restore the duplicate immediately with the documented rollback and report the incident as unresolved.
5. Commit the cleanup as its own change with before/after state and verification; update the drift report rather than leaving a stale "cleanup not executed" note.