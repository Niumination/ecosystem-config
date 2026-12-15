# Ecosystem Execution Todo — Fresh-Start Reset

- **Date:** 2026-12-15
- **Status:** DRAFT / NOT STARTED
- **Owner:** Afrizal Munthe
- **Executor:** Hermes, via `agentuser@lightvela`, `agentuser@zb-vela`, `agentuser@100.107.73.10`
- **Decision:** `D-2026-1215-02`
- **Plan:** `docs/reports/ECOSYSTEM-CONTINUITY-PLAN-2026-12-15.md`

## 0. Meaning of “fresh start”

Fresh start means: one canonical runtime per function, SSOT definitions applied everywhere, duplicates/caches/temporary artifacts removed, and data/state preserved or intentionally archived.

It does **not** mean blind deletion, OS reinstall, or deleting the only copy of data. OS reinstall is a separate, larger plan and is not authorized by this todo.

Hard rules:

- Recover → verify → delete.
- No deletion without a durable destination and restore proof.
- No secrets in plaintext archives, chat, logs, or repo.
- One writer per resource; one owner per cron/A2A schedule.
- No 24/7 claim after 2027-01-17.
- If a device is unreachable or a probe is missing, mark `UNCHECKED`; do not treat it as OK.
- Stop a phase if the failure could make data loss unavoidable.

## 1. Access and scope gate

- [ ] Confirm `tailscale status` and SSH as `agentuser@` for all three devices.
- [ ] Confirm `zaryu@` is not used; it is denied by tailnet policy.
- [ ] Inventory each device: hostname, repo `HEAD`/clean status, Hermes profiles/cron/A2A, services/listeners/tunnels, cron, backup timers, disk, data paths, secret locations (names only).
- [ ] Record `UNCHECKED` for anything not directly probed.
- [ ] Confirm the execution window and that no destructive phase starts without explicit gas.

Acceptance: access matrix with transport, SSH user, hostname, repo HEAD/status, and live probe per device.

## 2. Backup and evidence gate — mandatory before any reset/cleanup

For each device:

- [ ] `hermes backup` snapshot where applicable; `unzip -t`/decrypt/list verify.
- [ ] Repo bundles or verified clones for all non-removable repos.
- [ ] DB dumps/row-count baseline where applicable.
- [ ] DSH config/data backup before any Cloudbaik removal or zb-vela change.
- [ ] OpenMausBot non-regenerable state backup (bots, routines, memory, messages/runtime, attachments if present); prune regenerable cache only after confirmation.
- [ ] OpenCode configs/workspaces for `zv-rea-uncen`; note zb-vela OpenCode is separate.
- [ ] Niudrive/cloud encrypted artifact copy; at least two independent copies where practical, one off-device.
- [ ] Verify archives: decrypt/list/SHA/file count; restore-drill at least one critical path.
- [ ] Record `ARCHIVED`, `RESTORED`, or `STARTED`; do not call a backup final without drill.

Acceptance: every critical path has a durable copy and a restore result; no deletion before this gate.

## 3. SSOT reset per device

For each device, in order:

- [ ] Pull `ecosystem-config` with `--ff-only`; confirm clean worktree and expected `HEAD`.
- [ ] Run validator and schema checks.
- [ ] Apply only non-destructive desired-state changes; dry-run first.
- [ ] Verify service/agent health, cron/A2A peer reachability, listeners, and repo drift.
- [ ] Record actual `lastAppliedCommit` only after pull is verified.
- [ ] Do not sync runtime state, session DB, caches, active profiles, or credentials.

Acceptance: device matches SSOT definitions; no unmanaged device edits; drift report created if needed.

Per device:

- [ ] **Mac:** control/workspace/private-testing; keep manual standby; do not make it 24/7. Back up Hermes/OpenCode/`zv-rea-uncen`; clean rebuildable caches only; verify `zv-rea-uncen` target later.
- [ ] **Lightvela:** freeze/export before 2027-01-03; reset SSOT; verify 6 routes and key services; final backup/restore proof by 2026-12-27.
- [ ] **zb-vela:** freeze/export before 2027-01-17; preserve DB/OMB/DSH; reset SSOT; verify hub/agents; final backup/restore proof by 2027-01-10.
- [ ] **Cloudbaik:** reset OpenCode/`zv-rea-uncen` owner/runner state; DSH cutover/removal later; final backup/restore proof by 2027-02-03.

## 4. Cleanup todo — only after inventory and backup

- [ ] List candidates with `du -sh` before/after and free space.
- [ ] Separate irreplaceable data from rebuildable/expendable artifacts.
- [ ] Delete only named temporary targets, not whole parents by default.
- [ ] Clean: partial downloads, temporary extracts, package caches, build output, logs older than retention, duplicate units/configs, stale tunnel configs, obsolete cron entries.
- [ ] Do **not** clean: user data, app data, DBs, session state, vault, credentials, browser profiles, `.hermes` runtime unless explicitly backed up, the only archive.
- [ ] Before deleting a directory, check symlinks pointing into it; fix or remove dangling links.
- [ ] Before removing a Git clone/ref: full-push gate (upstream match, no unpushed commits/branches, clean tree, ignored-file scan; only regenerable patterns pass). Otherwise move/archive, not delete.
- [ ] After cleanup: verify kept archives, public health, free space, and services; record exact deleted paths and before/after.

Acceptance: cleanup report names exact paths, before/after sizes, and verification; no claim of “clean” if a known item was intentionally deferred.

## 5. DSH cutover/removal

- [ ] Backup zb-vela DSH (`~/.dsh`, `/opt/lightvela/dsh`, `Documents/deepseek-harness`, config/data as applicable).
- [ ] Add/point `dsh.niumination.id` to zb-vela tunnel/DNS path to `:3080`.
- [ ] Verify token-gated access/health before removing anything.
- [ ] Remove `dsh.abstract.biz.id` route/DNS only after verification.
- [ ] Remove DSH service/route from Cloudbaik only after backup + verification.
- [ ] Re-verify `dsh.niumination.id`; keep rollback path.
- [ ] Record `ARCHIVED`/`RESTORED`/`STARTED`; DSH is one-time, but preserve minimal state if any may be needed.

Acceptance: `dsh.niumination.id` works through zb-vela; Cloudbaik has no DSH runtime/route; rollback documented.

## 6. OpenMausBot / `zv-rea-uncen`

### OpenMausBot
- [ ] Canonical runtime confirmed on zb-vela; no duplicate runtime assumption.
- [ ] Backup non-regenerable state; prune regenerable cache only after confirmation.
- [ ] Mac restore drill for non-24/7 continuity if zb-vela expires.
- [ ] If OMB is not needed after 2027-01-17, archive/stop instead of keeping copies.

### `zv-rea-uncen`
- [ ] Export workspace/config/state from Cloudbaik OpenCode to Mac.
- [ ] Restore on Mac; define Mac as owner; run a representative task.
- [ ] Verify only then remove/move Cloudbaik runtime ownership.
- [ ] Do not merge zb-vela OpenCode into `zv-rea-uncen`.
- [ ] If migration fails before 2027-02-10, decide stop/archive explicitly; do not lose the workspace silently.

## 7. Decommission / expiry gates

- [ ] Lightvela: freeze/export, final backup/restore proof, then retire only after proof; target 2027-01-03.
- [ ] zb-vela: freeze/export, final backup/restore proof, then retire only after proof; target 2027-01-17.
- [ ] Cloudbaik: `zv-rea-uncen` moved to Mac or explicitly stopped; DSH removed; final backup/restore proof by 2027-02-03; target 2027-02-10.
- [ ] No 24/7 claim after 2027-01-17.
- [ ] No claim that Mac is 24/7 or automatic failover.

## 8. Do-not list

- Do not delete the only copy of a DB, state, credential, or archive.
- Do not clean a directory blindly; inventory first.
- Do not stop both canonical and duplicate units.
- Do not reset Hermes cron/A2A without one-owner-per-schedule review.
- Do not put secrets or raw resident data in GitHub/plaintext archives.
- Do not treat a successful pull/sync as data-plane migration.
- Do not claim 24/7 from a Mac snapshot/soak.
- Do not execute destructive steps without explicit gas and a rollback/restore path.

## 9. Open items before execution

1. Exact Niudrive/cloud backup account(s) and credentials via vault — not chat.
2. Backup schedule and who executes each T-14/T-7 step.
3. Which services/state must survive after each expiry (minimum list).
4. Whether “fresh start” includes OS/app reinstall or only runtime/config cleanup.
5. Explicit gas per phase; destructive steps remain gas-gated.
