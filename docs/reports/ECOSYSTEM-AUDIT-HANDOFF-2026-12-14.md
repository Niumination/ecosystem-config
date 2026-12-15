# ECOSYSTEM-AUDIT-HANDOFF-2026-12-14

Handoff ID: EH-2026-12-14
Created: 2026-12-14 (WIB)
Status: PARTIAL — K1/K2/Z1/Z2/S3/S4 executed; S1/R1/Z3/Z4 open; no additional live changes by this handoff
Scope: documentation + execution status + follow-up plan
Authors: Hermes Mac (synthesis), Lightvela audit (`e6654c2`), zb-vela audit

## Source facts

- Lightvela audit: `docs/reports/AUDIT-PASCA-PENYATUAN-2026-12-14.md`, commit `e6654c2`.
- Metadata reconciliation: commit `8e3bbb5` (device roles/inventory, NodeManifest `lastAppliedCommit`, registry convention, drift reports).
- Repository state at handoff: `origin/main` `26096c3`.
- Lightvela clone: `5ab59f7`; zb-vela clone: `04813b2`; Mac: `56b898b` (not re-probed for this commit).
- This handoff commit `26096c3` is not yet pulled by Lightvela/zb-vela.
- No live service was changed for this handoff. One change per session remains the rule.

## Execution log — 2026-12-14 (verified live)

- **Lightvela K1:** `agroclimate-alerts.timer` and `agroclimate-alerts-fast.timer` enabled; next triggers 22:20/22:25 CST at probe time; 30-minute cycle ran successfully; anti-noise held the alert.
- **Lightvela K2:** `satudata-pgdump.timer` enabled; first scheduled run 15 Dec 07:30 CST; test dump `pgdump-20261214T184442Z.sql.gz` passed gzip/sha256 and 5 kernel tables.
- **Lightvela S3/S4:** `config/services/hermes-gateway-lightvela.yaml` added; `config/nodes/lightvela.yaml` refreshed (13G, 52 days); commit `6740b2b`.
- **zb-vela Z1:** disk 84% (40G used, 7.7G free) after prewarm/core cleanup + journal vacuum; Docker images in use untouched.
- **zb-vela Z2:** `zb-backup-full`/`zb-backup` repaired and successful (70 MB tar.gz to Drive); `niudrive-backup` disabled by decision; no failed units remain.
- **zb-vela Z4:** `docs/reports/LAPORAN-ZB-VELA-2026-12-14.md` committed in SSOT at `04813b2`.
- **Repo state:** `origin/main` `26096c3`; Lightvela clone `5ab59f7`; zb-vela clone `04813b2`; Mac `56b898b`.
- **This handoff follow-up:** added `hermes-gateway-zb-vela.yaml`, indexed 20 services, refreshed device/node metadata, expanded `docs/registry/hermes-agents.md`, and appended `D-2026-1214-12`; commit `26096c3`.
- **Mac Z3/S1 handoff follow-up:** added `config/nodes/mac.yaml`, updated Mac registry/A2A row, wrote S1 options and `HANDOFF-ZB-VELA-LIGHTVELA-2026-12-14.md`; commit `2da516e` plus follow-up. Remote probes remain UNCHECKED because Tailscale is stopped.
- **Cloudbaik Z3 follow-up:** added `config/nodes/cloudbaik.yaml` from live probe (anim3d-preview, ascii-studio, opencode, postgresql16, sahabatskp-api synthetic, cloudflared; no Hermes; disk 75%, uptime 5 days). dsh remains `unverified`/unknown address; no manifest fabricated.
- **R1 follow-up:** Lightvela upgraded cloudflared 2026.10.0 → 2026.12.0; commit `22aa610`; six routes 200; single unit active; duplicate still disabled. NodeManifest `lightvela`/`zb-vela` updated to `22aa610`.

## Summary of findings

### Critical / fast action

#### K1 — agroclimate alert timers disabled

- `agroclimate-alerts.timer`: `UnitFileState=disabled`, last trigger `2026-12-13 01:13:05 CST`; >40 hours without scheduled flood/landslide/fire/rust alerts.
- `agroclimate-alerts-fast.timer`: also `UnitFileState=disabled`, but active/waiting from manual start.
- Risk: both vanish after reboot; 30-minute alert is already silent now.
- Fix: enable both timers, then verify next triggers and one Telegram delivery.
- Do this before SatuData backup; higher immediate risk than 4.5 GB free disk.

#### K2 — SatuData database has no routine backup

- `satudata-db` (Postgres 16, ~46.7 MB) healthy.
- Only archive is migration `2026-12-11`; no periodic `pg_dump`, no cron/timer.
- Data is resident personal data under contract; loss is a serious incident.
- Fix: daily `pg_dump` + hash/retention + inclusion in daily backup payload.
- Test one dump first; do not assume schedule is safe without a successful restore or at least integrity check.

### Medium

#### S1 — daily backup payload is thin

- Daily job succeeds (`06:00`, GitHub push proven), but `hermes backup --quick` payload is ~8 MB.
- Missing coverage: OMB, SatuData, agroclimate runtime, mata.
- Decision needed: explicit critical-state scope for the daily backup.

#### S2 — zb-vela 3 backup units FAILED

- `niudrive-backup.service`, `zb-backup-full.service`, `zb-backup.service`.
- Reported causes: Drive error, disk full, 802 upload failure.
- zb-vela is the SSOT hub, so its backup must be either healthy or formally disabled.
- Decision: repair one session, or append-only decision to disable; do not leave recurring failures as false alarms.

#### S3 — SSOT missing `hermes-gateway` service entry

- `hermes-gateway.service` is a core runtime/A2A entry but has no `config/services/*.yaml`.
- `mata-loop` is correctly a supporting process for `mata-web`; it does not need a separate service.
- Add `hermes-gateway-lightvela.yaml` as doc-only/config after current one-change session.

#### S4 — NodeManifest Lightvela drift

- Uptime 51 days in manifest vs 52 live; disk 14 GB free vs 13 GB live.
- Time drift is acceptable, but there is no automatic refresh mechanism.
- Add periodic refresh or record verification date in handoff execution.

### Light

#### R1 — cloudflared version outdated

- Installed `2026.10.0`; `2026.12.0` available.
- Upgrade later, one change per session, with rollback/notes.

#### R2 — fast timer disabled

- Part of K1; enabling both timers must happen together.

#### R3 — old Mac report mentions manifest gap

- Resolved by `4e1a87c`/`8e3bbb5`; archive/ignore old report to avoid confusion.

### zb-vela operational findings

#### Z1 — disk 91% full

- Disk `43/50 GB`, free `4.5 GB` (~91%).
- Safe candidates:
  - `.hermes-prewarm-0230.QDsgMY` ~2.3 GB
  - `.hermes-core-0230.bNVVSv` ~0.9 GB
  - systemd journal ~244 MB, vacuum to ~50 MB
- Expected: ~3.5 GB free, disk ~84%.
- Do **not** delete Docker images blindly. `docker system df` first; only remove images not used by running containers (`docker ps --format '{{.Image}}'`). OMB/SatuData images may be required.
- Verify prewarm/core paths are old leftovers before deletion.

#### Z2 — 3 zb-vela backup units FAILED

- Same units as S2: `niudrive-backup`, `zb-backup-full`, `zb-backup`.
- No routine backup is running despite enabled schedules.
- Decide repair vs disable; append-only decision. Final migration backup exists, but daily backup is not redundant until fixed.

#### Z3 — 3 devices lack NodeManifest

- Missing: `mac`, `dsh`, `cloudbaik`.
- Present and valid: `zb-vela`, `lightvela`.
- Add missing manifests as doc-only/schema-validated work, one change per session.

#### Z4 — Mac reports outside repo

- `~/Migration/LAPORAN-ZB-VELA-2026-12-14.md` and `LAPORAN-LIGHTVELA-2026-12-14.md` are not in `docs/reports/`.
- For true SSOT, copy final reports into `docs/reports/` and commit.

### Healthy / no action

- YAML parse OK; 2 NodeManifest valid schema.
- Public routes `abstract.biz.id`, `maus`, `cuaca` return 200; A2A `100.77.18.39:9900` returns 200.
- Memory/load safe: ~4.1 GB available, load 0.16; uptime 58 days.
- Repo clean of secrets; tokens only referenced by path.
- zb-vela timers are scheduled, though the alert timers are disabled (K1).

## Handoff A — VPS / zb-vela

Owner: zb-vela operator, with Afrizal gas approval.
Current VPS state: `5a1f15f`; pull `56b898b`/`8e3bbb5` before treating repo as current.

Order:

1. **Pull repo**: `git -C ~/zb/ecosystem-config pull --ff-only`; confirm `git log -1` and `git status` clean.
2. **Disk cleanup Z1** — gas required, one session:
   - Inspect: `du -sh ~/.hermes-prewarm-0230.* ~/.hermes-core-0230.*`; `journalctl --disk-usage`; `docker system df`.
   - Prewarm/core: only after confirming they are old leftovers.
   - Journal: vacuum to ~50 MB (sudo may be required).
   - Docker: do **not** remove images used by running containers. If removing unused images, verify with `docker ps` and `docker image inspect`.
   - Done criteria: free space increases, running services still active, disk usage recorded.
3. **Backup units Z2** — decision required:
   - Inspect: `systemctl --user list-units --failed`; `systemctl --user is-enabled ...`; `journalctl --user -u <unit> -n 100 --no-pager`.
   - Either repair the failed backup path or append-only decision to disable. Do not leave false alarms.
4. **NodeManifests Z3** — doc-only, one session:
   - Add `config/nodes/mac.yaml`, `config/nodes/dsh.yaml`, `config/nodes/cloudbaik.yaml` after reading device YAML and schema.
   - Validate with `jsonschema` + repo validator.
   - Do not touch live services.
5. **Reports copy Z4** — if starting from VPS, copy/commit only after Mac prepares final reports; do not duplicate divergent copies.

Do not: restart DSH, change DSH DNS/routes, stop cloudflared, or touch platform SDK units under this handoff.

## Handoff B — Mac / Lightvela (from here)

Owner: Hermes Mac / Lightvela.
Current state: `56b898b`; origin/main `8e3bbb5`.

Order:

1. **Timer K1** — gas required, one session, on Lightvela:
   - `systemctl --user enable --now agroclimate-alerts.timer agroclimate-alerts-fast.timer`
   - Verify: `systemctl --user list-timers --all | grep agroclimate`; `systemctl --user show` for `NextElapseUSecRealtime`/`LastTriggerUSec`.
   - Verify one service run/Telegram delivery.
   - Done criteria: both timers enabled, next ~30 min and ~5 min visible, one successful delivery.
2. **SatuData K2** — gas required, next session:
   - One-off `pg_dump` with existing DB credentials; check size/integrity/hash.
   - Add daily job + retention + daily backup payload inclusion.
   - Done criteria: successful test dump and scheduled job recorded; restore/integrity check path documented.
3. **S1 backup scope** — decision:
   - Review current `06:00` job payload and list critical paths (OMB, SatuData, agroclimate runtime, mata).
   - Append-only decision on scope; implement in one change.
4. **S3 hermes-gateway entry** — doc-only:
   - Add `config/services/hermes-gateway-lightvela.yaml` based on live unit/ExecStart/ports, no live edit.
   - Validate repo.
5. **Z4 reports copy** — doc-only:
   - Copy final Mac/VPS reports into `docs/reports/`, update links/SHA notes, commit.
6. **S4 manifest refresh** — after execution, update `lastVerified`/resources in NodeManifest; record actual uptime/disk.

Do not: upgrade cloudflared now, change DSH, touch platform SDK units, or restart live services without separate gas.

## Acceptance criteria

- K1: both timers enabled; next triggers visible; one alert cycle delivered or documented as scheduled.
- K2: successful dump + scheduled job + backup payload inclusion; restore path documented.
- Z1: recorded free space after cleanup; no running service stopped; Docker images only removed if verified unused.
- Z2: explicit repair or disable decision, with append-only record.
- Z3: missing NodeManifests valid and validator still OK.
- Z4: final reports inside repo, no divergent copies.

## Open decisions

- Backup scope: exact critical-state list for daily backup.
- zb-vela backup units: repair vs disable (append-only decision).
- Docker image cleanup: only after image usage proof; otherwise leave.
- NodeManifests for `dsh`/`cloudbaik`: required for full coverage or optional? Recommend add later, one session.
- Mac reports: copy into repo as final handoff; keep old copies only if explicitly marked archive.

## Safety / do-not

- No secret values in this file or commits.
- No live service changes without explicit gas.
- One change per session; verification after each.
- Do not restart DSH; do not change DSH DNS/routes; do not stop cloudflared.
- Do not touch `lightvela-hermes-host-*` or platform SDK units.
- Do not delete Docker images used by running containers.
- Do not reuse the old Mac report as current truth; it is superseded by this handoff.