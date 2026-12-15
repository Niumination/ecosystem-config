# Ecosystem Continuity Plan — No New VPS, Mac as Non-24/7 Target

- **Date:** 2026-12-15
- **Status:** DECISION RECORDED, NOT EXECUTED
- **Owner:** Afrizal Munthe
- **Related:** `D-2026-1215-02`, `D-2026-1214-11`, `D-2026-1213-06`, `D-2026-1213-08`

## 1. Hard constraints

- No subscription extension. All non-Mac devices are free-tier and temporary.
- No new VPS is planned.
- Lightvela is active only until **2027-01-03**.
- zb-vela is active only until **2027-01-17**.
- Cloudbaik is active only until **2027-02-10**.
- Mac is the only device the owner can rely on for non-24/7 needs.
- There is no 24/7 target after **2027-01-17**. This is accepted, not an open question.
- `zv-rea-uncen` moves to Mac before Cloudbaik expires on 2027-02-10.

## 2. Roles

### Lightvela — temporary production worker
- Active until **2027-01-03**.
- Production/stateless worker and public edge during its window.
- Not the long-term target. Freeze/export before expiry; migrate what is still needed.

### zb-vela — temporary hub / DB / OpenMausBot / DSH
- Active until **2027-01-17**.
- Hub SSOT/config/agents, shared DB, canonical OpenMausBot, and DSH runtime.
- Not the long-term target after 2027-01-17. Freeze/export; restore proof on Mac/archive; then retire.

### Cloudbaik — temporary OpenCode / `zv-rea-uncen` / DSH
- Active until **2027-02-10**.
- OpenCode is both owner and runner of `zv-rea-uncen` during this window.
- DSH is deleted from Cloudbaik after backup and DNS cutover. Cloudbaik itself remains for OpenCode/`zv-rea-uncen` until 2027-02-10.
- `zv-rea-uncen` must move to Mac before 2027-02-10, or be archived/stopped.

### Mac — control / workspace / private-testing / non-24/7
- Control plane and workspace; not a 24/7 production target.
- Manual standby/failover only when Lightvela is down.
- Target for `zv-rea-uncen` after Cloudbaik.
- Restore target for zb-vela/OpenMausBot/DSH where non-24/7 continuity is needed.
- Mac cannot be the automatic 24/7 control plane; use explicit manual runbooks.

### DSH
- Canonical runtime stays on zb-vela.
- Delete DSH completely from Cloudbaik after backup and cutover.
- Point zb-vela DSH at `dsh.niumination.id`; retire `dsh.abstract.biz.id`.
- DSH is not an agent/ecosystem component; it is a one-time service.

### OpenCode
- Cloudbaik: owner + runner of `zv-rea-uncen` until 2027-02-10.
- Mac: target for `zv-rea-uncen` after migration.
- zb-vela OpenCode: not part of `zv-rea-uncen`; separate/non-active for ecosystem work.
- Antigravity/new ecosystem: outside biome and outside `zv-rea-uncen`.

## 3. Source / backup / restore model

- **GitHub:** kitchen/source of truth for code, configs, decisions, manifests, reports, runbooks.
- **Vault:** secrets and credentials. No secrets in GitHub or plaintext backup archives.
- **Niudrive / cloud / other accessible accounts:** encrypted artifacts and backups.
- At least two independent copies where practical; one must be off-device.
- Backups must include:
  - runtime state that is not regenerable;
  - DSH config/data before deletion;
  - OpenMausBot bots, routines, memory, messages/runtime state, attachments if present;
  - OpenCode configs/workspaces for `zv-rea-uncen`;
  - Hermes/cron/agent manifests and current device inventory.
- Prune regenerable cache only after confirming it is not needed. For OpenMausBot on zb-vela, core is ~924 MB; cache is ~5.2 GB and should not be blindly archived.
- Every backup before decommission needs a restore test or a documented restore drill.
- No secrets in repo, backup archive, chat, or logs.

## 4. Freeze / export windows

| Device | Expiry | Freeze/export | Final backup/restore proof |
|---|---:|---:|---:|
| Lightvela | 2027-01-03 | 2026-12-20 | 2026-12-27 |
| zb-vela | 2027-01-17 | 2027-01-03 | 2027-01-10 |
| Cloudbaik | 2027-02-10 | 2027-01-27 | 2027-02-03 |

Freeze means: stop changes, export state, verify checksums, test restore, then keep the device read-only/retired only after proof.

## 5. DSH cutover

Order:

1. Backup zb-vela DSH (`~/.dsh`, `/opt/lightvela/dsh`, `Documents/deepseek-harness`, config, data as applicable).
2. Add/point `dsh.niumination.id` to the zb-vela tunnel/DNS path to `:3080`.
3. Verify token-gated access/health through the new route before removing anything.
4. Remove `dsh.abstract.biz.id` route/DNS.
5. Remove DSH service/route from Cloudbaik.
6. Re-verify `dsh.niumination.id`; keep a documented rollback route.

Do not delete Cloudbaik DSH or `dsh.abstract.biz.id` before the new path is verified. DSH is one-time; still preserve a minimal backup/archive if any state may be needed.

## 6. OpenMausBot

- Canonical runtime: zb-vela.
- Do not run three independent OMB instances as if they were equal.
- Backup non-regenerable state; prune regenerable cache.
- Mac is the restore target if zb-vela expires and non-24/7 continuity is required.
- If OMB is not needed after 2027-01-17, archive/stop instead of keeping three copies.

## 7. `zv-rea-uncen`

- Cloudbaik OpenCode is owner + runner until 2027-02-10.
- Before 2027-02-10: move workspace/config/state to Mac, verify access and a representative task, define Mac as owner.
- zb-vela OpenCode is not part of `zv-rea-uncen`; do not merge it.
- If migration fails before 2027-02-10, decide stop/archive rather than losing the workspace silently.

## 8. Acceptance criteria

- Every expiry has a freeze/export date before the device dies.
- Every critical backup has a restore test or documented drill.
- `dsh.niumination.id` works through zb-vela before `dsh.abstract.biz.id` is removed.
- DSH is fully removed from Cloudbaik only after backup + verification.
- OpenMausBot canonical state is known and backed up; no duplicate runtime assumption.
- `zv-rea-uncen` is moved to Mac or explicitly stopped before 2027-02-10.
- No secrets in GitHub, chat, logs, or plaintext backups.
- No 24/7 claim after 2027-01-17.