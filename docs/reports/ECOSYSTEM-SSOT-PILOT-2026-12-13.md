# Ecosystem SSOT — read-only pilot results (Mac + zb-vela)

- **Status:** Pilot read-only completed for the scoped nodes. No apply, no DNS/tunnel change, no deletion, no data copy.
- **Time:** 2026-12-13 ~00:05 WIB (`2026-12-12T17:05Z`)
- **Scope:** Mac `zhalls-macbook-pro` and zb-vela `100.77.18.39`.
- **Not in scope / UNCHECKED:** Lightvela, Cloudbaik, new VPS, and any unknown node. Their absence is not “healthy”.
- **Related:** `docs/architecture/ecosystem-ssot-biome-adr.md`, `docs/architecture/ecosystem-ssot-pilot-readonly.md`, `config/schema/ecosystem-node.schema.json`.

## 1. Result summary

- Mac and zb-vela are reachable for read-only inventory.
- Both have Hermes gateways/profile sets; Mac also has OpenCode.
- Active service listeners exist on both, but the supervision models differ:
  - Mac: launchd labels.
  - zb-vela: user systemd units, plus Hermes gateway as parent for some processes.
- Draft manifests for Mac and zb-vela were created and pass the node JSON Schema.
- Active ecosystem validator passes: `OK: 5 devices, 15 services, 9 domains, 1 backups`.
- No sync/apply script exists yet; “dry-run” was limited to manifest/schema validation and inventory diff. No production write was attempted.
- **Go/no-go:** ready for the next read-only expansion; **not ready for apply/migration** until supervision, profiles, package inventory, and cleanup ownership are fully mapped.

## 2. Mac `zhalls-macbook-pro`

Observed:

- Uptime: 45 minutes at check → any soak/24h clock resets at this boot.
- Disk: 7.5G available (`/`).
- Launchd:
  - `com.zbvela.niudrive-backend` running, `:4000`
  - `com.zbvela.niudrive-frontend` running, `:5173`
  - `com.zbvela.zb-humanoid` running, `:3001`
  - `com.zbvela.omb` running
  - `ai.hermes.gateway` running
  - `com.zbvela.zb-mac` running, but `last exit code = 1` at check; monitor. Public health was still 200.
- Local listeners: `:3001`, `:4000`, `:5173`, `:8798`, `:8800`, `:8801`, `:20128`, `:9377`, `:9900` (A2A on tailnet IP).
- Public probes: niudrive `/` `200`, `/api/health` `200`; zb-humanoid `/api/health` `200`, `/api/humanoid/status` `200`.
- Hermes: gateway running; `1 active / 27 total` jobs; profiles under `~/.hermes/profiles`: `developer`, `research`, `writer`.
- Skills: manifest `326` skills / `1,540` files, generated `2026-12-11T19:29:10Z`.

Risks/notes:

- `com.zbvela.zb-mac` last exit code 1 is a monitoring item, not proof of outage because it was running and public probes passed. Check tunnel logs/restart history before apply.
- Mac uptime 45m means soak starts at this boot; do not treat old 24h timestamps as current.
- Disk 7.5G is workable but not large; monitor before package/cache growth.

## 3. zb-vela `100.77.18.39`

Observed:

- Uptime: 56 days; load low (`0.43/0.20/0.13`).
- Disk: 2.1G free / 96% used.
- Hermes: `v0.21.5`; profiles under `~/.hermes/profiles`: `developer`, `researcher`, `writer`.
- User systemd services running:
  - `9router.service`
  - `9router-scrub-proxy.service`
  - `niudrive-backend.service`
  - `niudrive-frontend.service`
  - `ombnew.service`
  - `omb-relay-bridge.service`
  - `zb-humanoid.service`
  - `hermes-gateway.service`
  - `hermes-agent-os-dashboard.service`
  - `novnc-gate.service`
- Timers enabled include `niudrive-backup.timer`, `zb-backup.timer`, `zb-backup-full.timer`.
- Disabled tunnel units: `zb-humanoid-tunnel.service`, `zb-kaggle-tunnel.service`.
- Listeners observed: `:8799`, `:8801`, `:3001`, `:5173`, `:20271`, `:20128`, `:4000`; DSH on `:3080`; cloudflared active.
- `cloudflared.service` active at system level.
- No secrets were read; no data was copied or dumped.

Risks/notes:

- Disk 2.1G/96% is tight; package/cache growth or backups need monitoring. Do not delete unique data to free space.
- Supervision is user systemd, not system systemd; manifest/apply logic must target the right scope.
- `zb-humanoid-tunnel.service` and `zb-kaggle-tunnel.service` are disabled; do not assume tunnels exist just because a unit is listed.
- Backup timers are enabled, but “enabled” is not “verified successful”; restore test still required.

## 4. Drafts created

- `docs/schemas/drafts/mac-zhalls.node.yaml`
- `docs/schemas/drafts/zb-vela.node.yaml`

Both pass `config/schema/ecosystem-node.schema.json` (`SCHEMA_OK` each). They are **drafts**, not live config. They record profiles, runtimes, sync mode `pull`, apply policy `readonly`, and known constraints.

## 5. Dry-run / validation performed

- YAML parse via `yq`; JSON Schema validation for both drafts: pass.
- `python3 scripts/validate-ecosystem.py --config config/ecosystem.yaml`: pass (`5 devices, 15 services, 9 domains, 1 backups`).
- `skills/manifest.json`: `326` / `1,540` / version `1` / generated `2026-12-11T19:29:10Z`.
- No SSOT sync/apply script was run because none exists yet. No production diff or apply was performed.

## 6. Risk register update

| Risk | Pilot finding | Mitigation/next |
|---|---|---|
| Data loss | No data copied; only metadata inspected | Keep old copies; backup/restore test before migration |
| Secrets leak | No secret values read | Refs only; scan before commit |
| Wrong supervision scope | zb-vela uses user systemd; Mac uses launchd | Target correct scope in manifests/apply |
| Auto-apply error | No apply run | Dry-run/schema/health/rollback; manual gas for disruptive |
| Mac mobile/offline | Uptime 45m; disk 7.5G | Soak resets; monitor disk; no Mac-only 24/7 |
| VPS disk pressure | 2.1G/96% | Monitor; no unique deletion; plan cleanup after migration |
| Tunnel/restart | `zb-mac` last exit 1 but running/public 200 | Inspect logs/restart history; keep old tunnel/rollback |
| Profile drift | Mac `research`; zb-vela `researcher` | Use explicit profile names/templates; no forced parity |
| Coverage gaps | Light/Cloud/new UNCHECKED | Expand read-only inventory before apply |
| Backup unverified | Timers enabled, but restore status not proven | Restore-test before relying on backup |

## 7. Next steps

1. Inspect `com.zbvela.zb-mac` restart/log history and confirm tunnel health.
2. Expand read-only inventory to Lightvela, Cloudbaik, and any new VPS; mark unknown nodes `UNCHECKED`.
3. Map skill/tool/plugin inventory and provenance; do not install anything yet.
4. Define the first non-destructive sync/apply script with dry-run, schema, health, and rollback; test on scratch/one non-critical node.
5. Only after owner gas: apply pilot on non-critical config, with backup and rollback; never combine with migration/cleanup.

**Recommendation:** continue read-only expansion; do not apply yet.

## 8. zb-mac follow-up — 2026-12-13 ~00:10 WIB

`com.zbvela.zb-mac` remains running (PID 1895) with `last exit code = 1`; launchd `KeepAlive` restarted it. The runner is `/Users/zaryu/bin/zb-mac-tunnel-run.sh` → `cloudflared --config ~/.cloudflared/config-zb-mac.yml tunnel run`.

`/tmp/zb-mac-tunnel.err` shows earlier QUIC/timeout/reconnect churn around 16:20–17:00Z on 2026-12-12, including request timeouts to `zbmaus.abstract.biz.id/api/events`, but the log ends with successful tunnel registrations at 17:05:23Z. Current public probes for niudrive/zb-humanoid were 200. This looks like transient tunnel/network instability with auto-restart/reconnect, not a confirmed current outage. Monitor the next 30–60 minutes; if repeated exits or public failures appear, stop and report before any apply.

## 9. Expanded read-only inventory — Lightvela + Cloudbaik

### Lightvela `100.65.20.34`

- Tailscale peer visible; SSH `agentuser@lightvela` works read-only.
- Uptime 50 days; load `1.44/1.04/0.49`; disk 13G free / 74%.
- Hermes `v0.21.5` installed. No `~/.hermes/profiles` entries returned; active host services are `lightvela-hermes-host-...` and `lightvela-loopback-...` (Hermes host SDK), not a full local gateway/profile set in the inspected paths.
- Public OMB `maus.abstract.biz.id/` and `/health` → `200`.
- Internal OMB service/port details not fully inventoried; mark `PARTIAL`.

### Cloudbaik `103.30.146.23`

- Uptime 2 days 8h; disk **791M free / 96%** — tight; load low.
- Running: `opencode.service` (OpenCode serve), `anim3d-preview.service`, `ascii-studio.service`, `cloudflared.service`.
- OpenCode active since 2026-12-10; `oc.niumination.id` → `200`.
- No Hermes install/profile set; consistent with Cloudbaik being an OpenCode/DSH node, not a Hermes node.
- **DSH issue:** no `dsh-web.service` or DSH unit found; ports `:8000` and `:3080` not listening. Public `dsh.niumination.id` → `502`; `dsh.abstract.biz.id` → `401` (likely different/auth-protected path). This is a real gap: DSH appears not running on this node, or is intentionally absent. Confirm ownership/intent before any restart.
- No secrets read; no services changed.

### New/unknown VPS

- `UNCHECKED`; no host identity/hardware/network assumptions.

### Updated pilot verdict

- Still **read-only expansion in progress**; no apply.
- New findings: Cloudbaik disk pressure and DSH not running; Lightvela partial; zb-mac tunnel transient churn with current recovery.
- Do not start/restart DSH or change Cloudbaik/Lightvela config without owner confirmation and a rollback/backup plan.