# Ecosystem SSOT — inventory consolidation (2026-12-13)

- **Status:** Read-only consolidation. No service started/stopped/reconfigured, no DNS/tunnel change, no DSH change, no data copy, no apply/migration/wave-2/cleanup.
- **Pembaruan 29 Des 2026:** skill manifest 339/1583 (report ini 13 Des 2026: 326/1,540 — riwayat).
- **Time:** 2026-12-13 ~12:45 WIB (`2026-12-13T05:45Z`). Mac checks 12:38–12:41 WIB; SSH checks 12:39–12:41 WIB. zb-vela/Lightvela timestamps below are local CST (UTC+8) where shown.
- **Scope:** Mac `zhalls-macbook-pro`; zb-vela `100.77.18.39`; Lightvela `100.65.20.34`; Cloudbaik `103.30.146.23`; new/unknown VPS.
- **Not in scope / UNCHECKED:** any node not listed. Absence is not “healthy”.
- **Related:** `docs/architecture/ecosystem-ssot-biome-adr.md`, `docs/architecture/ecosystem-ssot-pilot-readonly.md`, `config/schema/ecosystem-node.schema.json`, `config/ecosystem.yaml`, `docs/reports/ECOSYSTEM-SSOT-PILOT-2026-12-13.md`, `docs/reports/DSH-STATUS-2026-12-13.md`, `docs/reports/DSH-MIGRATION-PLAN-2026-12-13.md`, `docs/reports/ZB-VELA-RECONFIG-PLAN-2026-12-13.md`, `ECOSYSTEM-INVENTORY-2026-12-11.md`, `ZB-VELA-GOLIVE-2026-12-12.md`, `ZB-VELA-F5-2026-12-11.md`, `MIGRATION-ZB-VELA-2026-12-10.md`, `D-2026-1210-01`, `D-2026-1212-01`–`08`.

## 1. Result summary

- Four of five known locations were reachable for read-only inventory; the new/unknown VPS is **UNCHECKED**.
- **Mac:** full observed. Hermes gateway `1 active / 27 total`; profiles `developer`, `research`, `writer`; skills manifest `326` / `1,540` files (v1, generated `2026-12-11T19:29:10Z`). Disk 8.1G available / 60% capacity; uptime 15 min at check (recent reboot, so soak clock reset). Launchd services healthy except `com.zbvela.zb-mac` (running, `runs=4`, `last exit code=1`; transient QUIC churn, public 200s).
- **zb-vela:** full observed, but **legacy / decommission-pending** (VPS ends 17 Dec 2026). Disk 3.0G free / 94% (up from 2.1G/96% at pilot). 10 app user services + 2 standard; 3 backup timers **all failing**; old cloudflared tunnel alive; rollback path to old UUID documented; DSH runs under `deepseek-harness.service` (enabled/active since 21 Nov) on `:3080`. `dsh.niumination.id` is a stale Cloudflare route on Cloudbaik to a dead `:3080`, not the zb-vela service.
- **Lightvela:** reachable via tailnet/SSH. Disk 13G free / 74%; uptime 51 days. Hermes v0.21.5, `3 active / 9 total`, no `profiles/` directory; characterized in the pilot as Hermes host SDK. Public OMB `maus.abstract.biz.id` 200. Internal service/port inventory **PARTIAL**.
- **Cloudbaik:** reachable via SSH. Disk **542M free / 98%** at 12:57 WIB (down from 791M/96%) — critical. `opencode`, `anim3d-preview`, `ascii-studio`, `cloudflared` running; no Hermes; no DSH units and no `:8000`/`:3080` listeners. `oc.niumination.id` 200; `dsh.niumination.id` 502 (stale Cloudflare route to dead `:3080`); `dsh.abstract.biz.id` 401.
- **New/unknown VPS:** **UNCHECKED** — no identity, hardware, network, access, services, disk, Hermes profile/job count, or DSH data.

### Master inventory

| Node | Access | Coverage | Uptime | Disk free/total | Hermes | Status / caveat |
|---|---|---|---|---|---|---|
| Mac `zhalls-macbook-pro` | local | Full observed | 15 min | 8.1G / 128G (60%) | gateway, 1/27 jobs, 3 profiles | Active; mitigation only; tunnel churn |
| zb-vela `100.77.18.39` | SSH tailnet + CF Tunnel | Full observed | 57 days | 3.0G / 50G (94%) | v0.21.5, 3 profiles | Legacy; decommission 17 Dec; backups failing; DSH under `deepseek-harness.service`; stale `dsh.niumination.id` route on Cloudbaik |
| Lightvela `100.65.20.34` | Tailnet peer + SSH `agentuser@lightvela` | Partial (internal) | 51 days | 13G / 50G (74%) | v0.21.5, 3/9 jobs, no profiles dir | Active; internal PARTIAL |
| Cloudbaik `103.30.146.23` | SSH `vps-baik` | Partial (DSH gap) | 2d 21h | 542M / 19G (98%) | none | Disk-critical; DSH missing here; zb-vela has active DSH |
| New/unknown VPS | unknown | None | UNCHECKED | UNCHECKED | UNCHECKED | UNCHECKED |

**Verdict:** Continue read-only expansion; no apply/decommission. Mac is mitigation-only (D-2026-1212-03), not 24/7. zb-vela’s backup pipeline is failing; DSH is under `deepseek-harness.service` on zb-vela, while `dsh.niumination.id` is a stale Cloudbaik route to a dead `:3080`. Cloudbaik disk is critical; do not start/stop/restart DSH, do not delete temp data, and do not touch DNS/tunnels without owner gas and rollback/restore proof. See `docs/reports/DSH-STATUS-2026-12-13.md`.

## 2. Mac `zhalls-macbook-pro`

### 2.1 Observed

- **Uptime:** 15 min at 12:38 WIB. This was a recent reboot; any soak/24h clock resets at this boot. Load was 9.67/7.80/9.15 at check — transient, likely build/upload; watch but not a baseline.
- **Disk:** `df -h /` at 12:38 WIB: 128G size, 12G used, **8.1G available**, 60% capacity (pilot: 7.5G available). APFS accounting includes snapshots/purgeable, so size/used/avail do not sum simply.
- **Launchd running:**
  - `ai.hermes.gateway` (PID 566) — Hermes gateway
  - `ai.hermes.camofox` (549) — Camofox `:9377`
  - `ai.hermes.gateway-marker`
  - `com.zbvela.omb` (job 2282) — OMB `:8798` (listener PID 2298)
  - `com.zbvela.zb-mac` (1898) — `zb-mac` tunnel runner; running, `runs=4`, `last exit code=1`
  - `com.zbvela.niudrive-backend` (552) — `:4000`
  - `com.zbvela.niudrive-frontend` (543) — `:5173`
  - `com.zbvela.zb-humanoid` (548) — `:3001`
  - `com.zbvela.9router` (555) — `:20128`
  - `com.zbvela.9router-scrub-proxy` (565) — `:20271`
  - `com.zbvela.yt-oauth` (561) — `:8099`
  - `com.niumination.opencode-tunnel` (1894)
  - `com.mirai.mission-control` (539) — MIRAI `:8800`
- **Listeners:**
  - `127.0.0.1:8798` (OMB, PID 2298)
  - `127.0.0.1:8801` (webhook, PID 2298)
  - `127.0.0.1:8800` (MIRAI, 539)
  - `127.0.0.1:9377` (Camofox, 549)
  - `127.0.0.1:20128` (9router, 2046)
  - `127.0.0.1:20271` (9router scrub, 565)
  - `127.0.0.1:8099` (yt-oauth, 561)
  - `127.0.0.1:5173` (niudrive frontend, 543)
  - `*:3001` (zb-humanoid, 548)
  - `*:4000` (niudrive backend, 552)
  - `100.120.57.37:9900` (A2A, PID 1789)
- **Public probes (13 Dec, from Mac):** `niudrive.abstract.biz.id/` 200, `/api/health` 200; `zb-humanoid.abstract.biz.id/api/health` 200, `/api/humanoid/status` 200; `zbmaus.abstract.biz.id/` 200.
- **Hermes:** gateway running; `hermes status` = **1 active / 27 total**. Profiles under `~/.hermes/profiles`: `developer`, `research`, `writer`. Job-level health was not fully inventoried; sample cron output shows paused jobs failing with OpenAI `404 No active credentials`.
- **Skills:** `skills/manifest.json` **326** skills / **1,540** files, version 1, generated `2026-12-11T19:29:10Z`.
- **Note:** Mac is a **mitigation** host for niudrive/zb-humanoid, not the 24/7 target (D-2026-1212-03). The 24h soak clock resets at the latest reboot; do not use the old 22:18 WIB target as current.

### 2.2 Risks/notes

- `com.zbvela.zb-mac` is running but has restarted 4 times with last exit 1. `/tmp/zb-mac-tunnel.err` shows QUIC datagram timeouts/reconnects 05:25–05:37Z; public endpoints are 200. This is transient churn/auto-reconnect, not a confirmed current outage. Monitor 30–60 min; repeated exits or public failures → stop and report.
- Disk 8.1G is workable, but Mac is not 24/7 and builds/uploads can grow it. Monitor.
- Load 9.67 at check is transient; if sustained, investigate before heavy work.
- Uptime/soak resets at every reboot; do not treat old 24h timestamps as current.

## 3. zb-vela `100.77.18.39`

### 3.1 Observed

- **Uptime/load/disk:** 57 days; load 0.03/0.08/0.08; `/dev/vda2` 50G total, 45G used, **3.0G free (94%)** at 12:39 WIB (pilot: 2.1G free / 96%).
- **Hermes:** v0.21.5 (`2026.9.24`), Python 3.11.17; profiles `developer`, `researcher`, `writer`.
- **User services running (12 units; 10 app + 2 standard):**
  - `9router.service`, `9router-scrub-proxy.service`
  - `hermes-agent-os-dashboard.service`, `hermes-gateway.service`
  - `niudrive-backend.service`, `niudrive-frontend.service`
  - `novnc-gate.service`
  - `omb-relay-bridge.service`, `ombnew.service`
  - `zb-humanoid.service`
  - plus `dbus-broker.service`, `gpg-agent.service` (standard, not app)
- **Timers (CST, UTC+8):**
  - `zb-backup.timer` — next 14 Dec 00:09, last 7 Dec 00:54; last run **failed** (Google Drive upload error via composio, exit 1); 6-day gap since last fire.
  - `niudrive-backup.timer` — next 14 Dec 01:30, last 13 Dec 01:30; run **failed** with 1,292 uploaded / 802 failed / 305 skipped / 5 zero-byte, exit 1.
  - `zb-backup-full.timer` — next 20 Dec 02:30, last 13 Dec 02:30; run **failed** with `OSError: [Errno 28] No space left on device` staging `/tmp/zb-full-backup-*/9router`, exit 1.
  - Note: `systemctl show ... Result=success` is stale/misleading for `zb-backup.service`; journal shows the failure. Do not trust `Result` alone.
- **Listeners:**
  - `*:4000` niudrive backend
  - `0.0.0.0:3001` zb-humanoid
  - `127.0.0.1:20128` 9router
  - `127.0.0.1:20271` 9router scrub
  - `127.0.0.1:3080` DSH — Node PID 4149318, `/opt/lightvela/dsh/current/...` v0.2.0-rc.2-5318d25915f9-f546bf63, `web --host 127.0.0.1 --port 3080 --trusted-host dsh.abstract.biz.id`, under `deepseek-harness.service` (enabled/active since 2026-11-21; not an orphan)
  - `127.0.0.1:49374` OpenCode legacy endpoint (voice gateway archived; endpoint still listening)
  - `127.0.0.1:5173` niudrive frontend
  - `127.0.0.1:8799` OMB
  - `127.0.0.1:8801` OMB relay bridge (also `172.18.0.1:8801` Docker bridge)
- `cloudflared.service` (system root) active; `tailscaled` active.
- **Disk context:** `/tmp` 2.6G; `.hermes-prewarm-*` 2.3G; `.hermes-core-*` 902M; `.hermes` 2.0G. These are potential reclaimable space but **not actioned**; deleting temp/cache can break running Hermes/OpenCode.
- **Old tunnel / rollback:**
  - Old cloudflared UUID `3a74a97c-f6a7-452d-b0e4-a939e4b57591`; active config name `zb-humanoid-quick`; routes `zbmaus → :8799`, `niudrive → :5173`, `api → :4000`, `pipatung → :3100`, `yt → :8099`.
  - New Mac tunnel `e4b5ab99-8e6f-4f4a-be43-b01a5608a6f7` (`zb-mac`); DNS for `niudrive`/`zb-humanoid` points to Mac since 12 Dec.
  - Rollback: revert DNS CNAMEs to old UUID; old cloudflared stays active and must not be stopped/deleted before soak/verification. The old UUID is not readable from the Mac token (184B root-only); confirm explicitly before any DNS change (F5 correction).
  - `zb-humanoid-tunnel.service` and `zb-kaggle-tunnel.service` are disabled; do not assume tunnels exist because a unit is listed.
- **Decommission context:** VPS ends **17 Dec 2026**. F5 final backup 11 Dec (home 1.7GB/3 parts, system 117MB, MySQL 19MB, root supplement 959B / SHA `cb9c4183…37337823`); full extract 1,759,970,418 B / SHA `99fa80bf…a34a2cd`, 125,291 entries, 4.1GB/107,217 files; service-level restore proof 12 Dec (OMB `:8797`, webhook `:8796`, MySQL 19 tables/29 users, niudrive `:4000`/`:5173`).
  - GO-LIVE 12 Dec: niudrive/zb-humanoid cut to Mac; `opencraft` and `api/ombrelay` final A (VPS stays); `pipatung` M; `voice` archived. Wave-2 deletion and temp cleanup **deferred**, no gas.
  - VPS remains as fallback; do not shut down before the target new VPS is live/verified.

### 3.2 Risks/notes

- **Backup pipeline is not healthy:** all three backup services failed at their last run (`zb-backup` 7 Dec; `niudrive-backup` and `zb-backup-full` 13 Dec). `zb-backup-full` failed because staging `/tmp` ran out of space; `niudrive-backup` had 802 upload failures; `zb-backup` had a Drive upload error and a 6-day timer gap. Treat zb-vela backups as unproven until a clean run + restore check.
- Disk 3.0G/94% is tight; `/tmp` 2.6G, prewarm 2.3G, core 902M, `.hermes` 2.0G. Cleanup needs owner approval and a safe plan; do not delete unique data or active caches.
- DSH on zb-vela is managed by `deepseek-harness.service` (enabled/active since 21 Nov), not an orphan; it is not the main disk consumer (~124M `.dsh` + ~499M `/opt/lightvela/dsh`). Stopping it will not solve the 3.0G free space. Do not start/stop/restart it without owner decision.
- `49374` OpenCode legacy still listening even though the voice gateway is archived; decide whether to leave or stop as part of decommission (owner gas).
- 17 Dec is 4 days away; wave-2 deletion/temp cleanup deferred. Confirm target new VPS before shutdown.

## 4. Lightvela `100.65.20.34`

### 4.1 Observed

- **Access:** Tailscale peer visible; `ssh agentuser@lightvela` works read-only (BatchMode). Public IP `103.30.146.232` previously unresponsive (registry note); access is via tailnet.
- **Uptime/load/disk:** 51 days; load 0.06/0.07/0.06; `/dev/vda2` 50G total, 35G used, **13G free (74%)** at 12:40 WIB.
- **Hermes:** v0.21.5 (`2026.9.24`), Python 3.11.16; `~/.hermes` present (~273MB); **no `profiles/` directory**; `hermes-gateway.service` running; `hermes status` = **3 active / 9 total**, model auto. Pilot characterized this as Hermes host SDK (`lightvela-hermes-host-*`, `lightvela-loopback-*`); current check shows the user gateway unit. Either way, this is not a Mac-style multi-profile gateway set in the inspected paths.
- **Public OMB:** `maus.abstract.biz.id/` 200, `/health` 200 (13 Dec).
- **Internal PARTIAL:** internal service/port inventory not complete. Prior registry listed `nine-router` 20128, `mata-web` 8787, `agroclimate` 7444/7455, `lightvela-dash` 8080; not re-verified in this pass. Do not treat Lightvela as fully inventoried.

### 4.2 Risks/notes

- Internal PARTIAL is a coverage gap, not a health claim. Map user/system units and listeners before using Lightvela as a target.
- No profiles directory: Hermes jobs exist (3/9) but profile-based routing/parity is not established. Do not force parity with Mac/zb-vela.

## 5. Cloudbaik `103.30.146.23`

### 5.1 Observed

- **Access:** SSH `vps-baik` → `103.30.146.23`; also a tailnet listener `100.107.73.10:18080`.
- **Uptime/load/disk:** 2d 21h 16m; load 0.58/0.46/0.22; `/dev/vda1` 19G total, 18G used, **542M free (98%)** at 12:57 WIB (pilot: 791M/96%).
- **Services running:** `opencode.service` (OpenCode serve), `anim3d-preview.service`, `ascii-studio.service`, `cloudflared.service`.
- **No Hermes:** `which hermes` empty; no Hermes binary/profile set observed.
- **Listeners:** `127.0.0.1:4173` (anim3d), `127.0.0.1:49374` (opencode), `127.0.0.1:5037`, `127.0.0.1:5432`, `100.107.73.10:18080`.
- **DSH gap:** no `dsh-web.service`, `dsh-auth-proxy`, or DSH unit; `:8000` and `:3080` not listening. Public `dsh.niumination.id` 502 from a stale Cloudflare route to dead `:3080`; `dsh.abstract.biz.id` 401 (token-gated, served by zb-vela). `oc.niumination.id` 200.
- **DSH footprint is split/resolved for now:** zb-vela has an active `deepseek-harness.service` on `:3080` (v0.2.0-rc.2, `/opt/lightvela/dsh/current`, enabled since 21 Nov); Cloudbaik has none; `config/devices/dsh.yaml` describes a separate `dsh-vps` with unknown address and status `unverified`; infrastructure-topology is outdated. `dsh.niumination.id` route is stale on Cloudbaik; ownership/intent still needs owner confirmation.
- **Disk breakdown:** `/home/ubuntu/Niumination-VpsBaik` 3.8G (`rune/target` 2.3G), `/root` 2.9G (`.rustup` 1.8G), `/opt` 3.6G (`android-sdk` 3.1G), `/usr` 4.8G, `/var` 698M, `/tmp` 103M. Cause not fully isolated; no cleanup actioned.

### 5.2 Risks/notes

- Disk 542M/98% is critical: any build/package/cache growth can fill the disk and take down services. Monitor immediately; no cleanup/restart without owner.
- DSH is missing on Cloudbaik, but zb-vela has an active `deepseek-harness.service`; the `dsh.niumination.id` route is stale on Cloudbaik. Do not start/restart DSH or change Cloudflare routes without ownership confirmation, backup/rollback, and gas.
- `oc.niumination.id` 200 is healthy for OpenCode, but OpenCode is not the 24/7 target per current decisions; keep separate from zb-vela legacy.

## 6. New / unknown VPS

- **UNCHECKED.** No host identity, hardware, network, access method, services, listeners, disk, Hermes profile/job count, or DSH status. Do not assume it is the 24/7 target or that it exists/ready.
- Decision context only: D-2026-1212-03 says final 24/7 belongs to a new VPS with new ecosystem governance; zb-vela ends 17 Dec. The new VPS identity/target is not recorded in this inventory.

## 7. Risk/watch register

| Risk | Current evidence | Watch / mitigation | Action needed |
|---|---|---|---|
| zb-vela backup failure | `zb-backup` last 7 Dec failed (Drive upload); `niudrive-backup` 13 Dec 802/1292 failures; `zb-backup-full` 13 Dec ENOSPC staging | Treat backups unproven; check results before relying on them | Owner decision + safe fix; no service changes by agent |
| zb-vela disk 94% / 3.0G | 50G/45G/3.0G; `/tmp` 2.6G; prewarm 2.3G; core 902M; `.hermes` 2.0G | Monitor; full backup needs staging headroom | Cleanup plan only with owner; do not delete unique data |
| zb-vela decommission 17 Dec | 4 days; VPS still fallback; wave-2 deferred | Confirm new VPS live/verified; keep old tunnel/rollback | Owner gas + separate plan |
| zb-vela DSH service | `deepseek-harness.service` active/enabled, PID 4149318, `:3080`, v0.2.0-rc.2 | Service is alive; DSH storage ~623M; not main disk consumer | Owner decision on stop/restart; do not stop to fix Cloudbaik disk |
| zb-vela timer gap | `zb-backup` last 7 Dec; next 14 Dec | 6-day gap; timer enabled ≠ healthy | Check journal/fix; owner |
| Mac tunnel churn | `zb-mac` running, runs=4, last exit 1; QUIC timeouts 05:25–05:37Z; public 200 | Monitor 30–60 min; repeated exits → stop/report | None unless regression |
| Mac disk 8.1G/60% | 128G/12G/8.1G | Workable; builds/uploads grow | Monitor |
| Mac mitigation-only | niudrive/zb-humanoid on Mac; D-2026-1212-03 | Do not claim 24/7; soak resets at reboot | Owner decision on target |
| Lightvela internal PARTIAL | internal services/ports not complete | Coverage gap, not health | Read-only internal inventory |
| Cloudbaik disk 98% / 542M | 19G/18G/542M | Critical; any growth can fill disk | Immediate monitor; cleanup plan with owner |
| Cloudbaik DSH missing / stale route | No DSH unit/listener; `dsh.niumination.id` 502 from old cloudflared route to dead `:3080`; zb-vela DSH active | Route and service ownership split; clients see 502 | Owner decision; backup/rollback; gas; no route change now |
| New VPS UNCHECKED | no data | Do not assume target/ready | Owner supplies identity/access |
| Hermes job health not inventoried | Mac 1/27, Lightvela 3/9; sample paused jobs with OpenAI 404 | Active/total ≠ healthy | Review jobs separately; not inventory |

## 8. What would settle UNCHECKED / gaps

| Item | Read-only method | Success criteria | Out of scope |
|---|---|---|---|
| New VPS identity/access | Owner supplies hostname/IP/access; then SSH/tailnet read-only probes | Hostname/kernel, uptime/load, df, units/listeners, Hermes version/profiles/jobs, container status, public DNS/HTTP | No apply/migration |
| Lightvela internal inventory | SSH read-only: `systemctl --user`/`systemctl list-units`, `ss -lntp`, `df`, `hermes status`, map ports to services | Complete internal service/port map or explicit PARTIAL per subsystem | No config changes |
| Cloudbaik DSH ownership | Read-only DNS/tunnel/config check (`dig`/`curl` CNAME, cloudflared configs on Cloudbaik/zb-vela, `ps` for PID 4149318), owner decision | Written ownership/intent: zb-vela active `deepseek-harness.service`, Cloudbaik stale route, or separate `dsh-vps` | No DSH start/stop/route change |
| Cloudbaik disk cause | Deeper `du`/`df -i`, package/cache audit | Cause + safe cleanup plan with reclaimable estimate | No deletion/cleanup |
| zb-vela backup health | `systemctl --user show`, journal, last-run results; then a controlled test with owner gas | Clean run + restore/check proof | No timer/service changes |
| zb-vela rollback/UUID | Read-only confirm old UUID/config via CF dashboard or scoped token; DNS CNAME targets | UUID/name confirmed and rollback steps documented | No DNS/tunnel change |
| Mac tunnel | Monitor 30–60 min; public probes; `launchctl print`/journal | Stable or repeated exits/failures identified | No restart/change |

## 9. Validation / evidence

- Read-only commands: `launchctl print/list`, `lsof -nP -iTCP`, `df -h`, `uptime`, `hermes status`, read of `skills/manifest.json`, public `curl` probes, and SSH read-only queries (`uptime`, `df`, `systemctl --user list-units/list-timers/show`, `journalctl`, `ss`, `ps`, `du`) on zb-vela/Lightvela/Cloudbaik.
- `python3 scripts/validate-ecosystem.py --config config/ecosystem.yaml` → `OK: 5 devices, 15 services, 9 domains, 1 backups`.
- No secrets values were read; only metadata, unit names, process args, and public HTTP codes. No service started/stopped/reconfigured, no DSH change, no DNS/tunnel change, no data copy, no apply/migration/wave-2/cleanup.
- Data timestamps: Mac 12:38–12:41 WIB; zb-vela/Lightvela/Cloudbaik 12:39–12:41 WIB. zb-vela `df` 12:39 WIB; Cloudbaik 12:40 WIB. Numbers can drift on live nodes.
- Public probes are from Mac only; internal state is from SSH read-only. Absence of a listener is observed at that moment, not proof of permanent absence.

## 10. Next steps / recommendation

1. **New VPS:** owner supplies identity/access/hardware/network; run the read-only probe set; mark per-subsystem VERIFIED/UNCHECKED. Do not assume it is the 24/7 target.
2. **Lightvela:** complete internal service/port inventory; then decide whether it is a target or secondary host.
3. **Cloudbaik:** identify the disk consumer and safe reclaim; resolve DSH ownership (zb-vela active service, Cloudbaik stale route, or separate `dsh-vps`); no DSH start/restart/route change without owner, backup/rollback, gas.
4. **zb-vela:** monitor backups; require a clean backup run + restore proof before relying on them; do not wave-2 delete or shut down before the target new VPS is live/verified and rollback is confirmed; 17 Dec deadline.
5. **Mac:** monitor `zb-mac` 30–60 min; soak resets at reboot; disk 8.1G; keep mitigation-only framing.
6. **Any apply/decommission/cleanup:** one change per session, backup/restore proof, dry-run/schema/health/rollback, owner gas; never combine with migration/cleanup.

**Recommendation:** continue read-only expansion; do not apply/decommission; do not start/restart DSH; treat zb-vela backups as unproven and Cloudbaik disk as critical until the checks above are done.
