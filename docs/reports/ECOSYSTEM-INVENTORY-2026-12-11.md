# Ecosystem inventory — 2026-12-11

Scope: read-only inventory of known devices/services/domains plus a draft of
`Niumination/config/ecosystem.yaml`. No host service was stopped, started,
reconfigured, or deleted. No secret values were read or written.

## Devices

| ID | Host / role | Evidence | Status |
|---|---|---|---|
| `mac-zhalls` | `zhalls-macbook-pro`; primary agent services | launchd + listeners; public probes 2026-12-11 | active |
| `zb-vela` | `zb-vela` VPS; legacy target | systemd/user units, listeners, disk, root cloudflared; 2026-12-11 | decommission-pending |
| `lightvela` | `lightvela`; secondary host | systemd/user units, listeners; 2026-12-11 | active |
| `cloudbaik` | `arch-kali-baik2641-client-cloudbaik-id`; client/workstation | partial units/listeners; 2026-12-11 | partial |
| `dsh` | separate VPS | public 502 only | unverified |

Key observations:

- Mac: `com.zbvela.omb` 8798, `com.zbvela.zb-mac` tunnel, `com.zbvela.9router`
  20128, `com.zbvela.yt-oauth` 8099, `com.zbvela.9router-scrub-proxy` 20271,
  Mirai 8800, Hermes, webhook 8801, Camofox 9377. niudrive is not running here.
- zb-vela: `ombnew` 8799, `zb-humanoid` 3001, `omb-relay-bridge` 8801,
  `9router` 20128, scrub proxy 20271, niudrive backend 4000 + frontend 5173.
  Disk 50G / 45G used / 2.2G free (96%). Root `cloudflared.service` active since
  2026-11-12; old tunnel UUID `3a74a97c-f6a7-452d-b0e4-a939e4b57591`.
- lightvela: `nine-router` 20128, `mata-web` 8787, `agroclimate` 7444/7455,
  `lightvela-dash` 8080, `agroclimate-api` 7455, own Cloudflare tunnels.
  It also has a listener on 8799; ownership/role is not yet proven.
- cloudbaik: `anim3d-preview` and `cloudflared` running; 8080/18080/5037/5432
  listeners. Full inventory not complete.
- dsh is a separate VPS, not zb-vela. Do not fold it into the zb-vela rebuild.

## Services

- `omb-mac`: 8798, active; Mac launchd.
- `yt-oauth`: 8099, active; Mac launchd.
- `9router-mac`: 20128, active; Mac launchd.
- `9router-scrub-proxy`: 20271, active; root 404 expected.
- `omb-relay-bridge-vps`: 8801, active on zb-vela. Mac also has an 8801 webhook
  listener; these are separate processes.
- `niudrive`: backend 4000 + frontend 5173 on zb-vela; code source is
  `zv-rea-uncen/projects/niudrive`. Public niudrive 200 originates from VPS.
- `zb-humanoid`: 3001 on zb-vela, active locally; public 404.
- `opencraft`: public 401; no matching unit/origin identified.
- `mata-web`: 8787 on lightvela, active.
- `agroclimate`: 7444/7455 on lightvela, active.
- `lightvela-dash`: 8080 on lightvela, active.
- `cloudbaik-anim3d`: 4173 on cloudbaik, active; public route not checked.
- `voice`: archived; public 404; source tarball only.
- `dsh`: out-of-scope separate VPS; public 502.
- `pipatung`: public 502; process/unit not confirmed.

## Domains — draft P/A/M baseline

- `zbmaus.abstract.biz.id` → `omb-mac` / Mac tunnel / 8798; P; public 200.
- `yt.abstract.biz.id` → `yt-oauth` / Mac tunnel / 8099; P; public 200.
- `niudrive.abstract.biz.id` → `niudrive` / zb-vela / 4000; P; public 200.
- `zb-humanoid.abstract.biz.id` → `zb-humanoid` / zb-vela / 3001; P; public 404.
- `opencraft.abstract.biz.id` → `opencraft`; A; public 401.
- `api.abstract.biz.id` / `ombrelay.abstract.biz.id` → `omb-relay-bridge-vps`;
  A; public 404.
- `dsh.niumination.id` → `dsh`; P until Fase 3; public 502.
- `voice.abstract.biz.id` → `voice`; P; archived; public 404.
- `pipatung.abstract.biz.id` → `pipatung`; M; public 502.

## Draft SSOT

Created under `Niumination/config/`:

- `ecosystem.yaml` — index of 5 devices, 15 services, 9 domains, 1 backup.
- `schema/ecosystem.schema.json` — root schema.
- `devices/*.yaml`, `services/*.yaml`, `domains/*.yaml`, `backups/*.yaml`.
- `scripts/validate-ecosystem.py` — reads index + referenced files, checks IDs,
  cross-references, and secret-looking keys. Exit 0 with:
  `OK: 5 devices, 15 services, 9 domains, 1 backups`.

No secret values are present; the validator found no password/token/API-key
assignments. The draft is untracked and not committed. Commit is intentionally
pending review; the pre-commit hook also currently reports an unrelated
`skills/devops/zb-up/SKILL.md` change.

## F5 / restore drill

- VPS-side final backup remains verified: home 1.76 GB / 3 parts, system 121.7 MB,
  MySQL 19.19 MB, root supplement 959 B / SHA `cb9c4183…37337823`.
- Full archive reassembled on Mac: 1.759.970.418 bytes; SHA-256
  `99fa80bfe976ce590a1f56650f2983477d0e074c6721a73717d922662a34a2cd`.
- `gzip -t`: OK. `tar -tzf`: 125.291 entries.
- Full extract to `~/Migration/f5-restore-drill-2026-12-11/extract`: 4.1 GB,
  107.217 files, exit 0.
- Key checksums: `.hermes/config.yaml`
  `96a449da7bfb8d9fb00f0f9098ec67a4e21a86559bb9e1cdb5b0a0a48ace9eeb`;
  `niudrive/backend/package.json`
  `afc1fe58a5d401c04c24511b85329fbaf93754a99b4565dc396f406a421a637e`;
  `.openmausbot-ombnew/bots.json`
  `547dc5e989bbb3ba21deba0bb34aee9befa3889273c2d5325bedb89164fa01a3`.
- This is full extraction, not service boot/restore. Firewall: root
  `cloudflared.service` remains active; no cloudflared stop, wave-2 deletion,
  or temp-part cleanup was performed.
- 2026-12-12: service-level restore proof **lulus** in Mac isolation: MySQL
  19 tables / 29 users imported from app-only dump; OMB `:8797` `/api/health`
  200 and webhook `:8796` `/health` 200; niudrive backend `:4000` `/health`
  200 and frontend preview `:5173` 200 after clean `npm ci` + build. Live OMB
  `:8798` still 200. GO-LIVE/cutover/wave-2 still require explicit approval.

## Next

1. Review the full-extract result; keep archive/parts safe until cleanup approval.
2. Finalize P/A/M decisions after inventory; current values are baseline only.
3. Review/commit the config draft in small changes with validation; no bulk apply.
4. Choose per-screen Mac vs new VPS target; rebuild in scratch before cutover.