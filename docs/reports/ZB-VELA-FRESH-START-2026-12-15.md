# zb-vela Fresh Start — Config-Only (2026-12-15)

- **Status:** EXECUTED — config-only; no runtime restart, no data/state deletion
- **Owner:** Afrizal Munthe
- **Executor:** Hermes
- **Decision:** `D-2026-1215-03`
- **SSOT:** `Niumination/ecosystem-config`
- **Scope:** configuration/ecosystem manifests for `zb-vela` only

## 1. Meaning

Fresh start here = converge `zb-vela` to the full biome definition set: correct SSOT entries, complete coverage for live units, correct timestamps/commit pointers, and a documented gap/ownership matrix.

It does **not** mean: OS reinstall, data migration, unit replacement, service stop/start, DNS/tunnel change, or deletion of state. Data/state remains untouched unless explicitly decided unused.

## 2. Identity / access

- Host: `VM-11-184-ubuntu` (tailnet `zb-vela`, `100.77.18.39`)
- SSH: `agentuser@zb-vela` works; `zaryu@` is denied by tailnet policy.
- Repo clone: `~/zb/ecosystem-config`, branch `main`, clean before work.
- Before pull: bundle backup + verify + SHA.
- After pull: expected `99b4ae2cb8ec675d9008cbfefa5d52955f29704c` or later, depending on final commit.

## 3. Repo drift before work

- zb-vela clone: `79fc53a`; remote: `ce1ddb6`; 2 commits behind.
- Both commits are docs-only:
  - `7e52fd0` — `D-2026-1215-02` / continuity plan
  - `ce1ddb6` — execution todo
- `git diff 79fc53a ce1ddb6 -- config/` empty.
- 43/43 `config/` files byte-identical on both sides.
- Validator on Mac: `OK: 5 devices, 20 services, 9 domains, 1 backups`.
- zb-vela lacks `yq`, so the index validator cannot run there; validate from a Mac snapshot instead.

## 4. Coverage matrix — 11 live user units

| # | Live unit | Port/listener | SSOT status | Classification |
|---|---|---|---|---|
| 1 | `hermes-gateway.service` | `127.0.0.1:9119`, `100.77.18.39:9900` | `hermes-gateway-zb-vela` | Covered |
| 2 | `omb-relay-bridge.service` | `127.0.0.1:8801` | `omb-relay-bridge-vps` | Covered |
| 3 | `ombnew.service` | `127.0.0.1:8799` | `ombnew` | Covered — canonical OMB |
| 4 | `zb-humanoid.service` | `0.0.0.0:3001` | `zb-humanoid.yaml` says `mac-zhalls` | Conflict/legacy duplicate — probe, do not stop |
| 5 | `niudrive-backend.service` | `0.0.0.0:4000` | `niudrive.yaml` says `mac-zhalls` | Conflict/legacy duplicate — probe, do not stop |
| 6 | `niudrive-frontend.service` | `127.0.0.1:5173` | `niudrive.yaml` says `mac-zhalls` | Conflict/legacy duplicate — probe, do not stop |
| 7 | `9router.service` | `127.0.0.1:20128` | `9router-zb-vela` | Covered — zb-vela local router |
| 8 | `9router-scrub-proxy.service` | `127.0.0.1:20271` | `9router-scrub-proxy.yaml` says `mac-zhalls` | Conflict/legacy duplicate — probe, do not stop |
| 9 | `hermes-agent-os-dashboard.service` | `127.0.0.1:8765` | `hermes-agent-os-dashboard` | Covered — read-only dashboard, degraded 503 |
| 10 | `novnc-gate.service` | `127.0.0.1:6081` → `6080` | `novnc-gate` | Covered — local token gate |
| 11 | `zb-biome-dash.service` | `127.0.0.1:8920` | `zb-biome-dash` | Covered — local dashboard |

System-level coverage:

- `deepseek-harness.service` → now SSOT `config/services/dsh.yaml` (`device: zb-vela`, `127.0.0.1:3080`), public cutover pending.
- `cloudflared.service` / `cloudflared-update.timer` → active but disabled at boot; recorded in device inventory.
- `tailscaled`, `mariadb`, Docker containers, `vela-desktop-*`, `envd` → recorded/UNCHECKED where no SSOT mapping; not silently treated as covered.

## 5. SSOT corrections applied

- `README.md` role table and `D-2026-1215-02` summary.
- `config/services/dsh.yaml` → `device: zb-vela`, local active on `:3080`, public `502`, target `dsh.niumination.id`, rollback `dsh.abstract.biz.id`.
- `config/domains/dsh.yaml` → `device: zb-vela`, target `127.0.0.1:3080`, `pending-cutover`.
- `config/services/hermes-gateway-zb-vela.yaml` → cron `4 defined / 2 active`, last verified `2026-12-15`.
- New service manifests: `ombnew`, `hermes-agent-os-dashboard`, `novnc-gate`, `zb-biome-dash`, `9router-zb-vela`.
- `config/ecosystem.yaml` index updated to include the five new services.
- `config/devices/zb-vela.yaml` → 2026-12-15 inventory, disk/uptime, 11 running units, cloudflared `enabled_at_boot: disabled`, `zb-biome-collect.timer`, failed `vela-x11vnc.service`, cron `4/2`, gap/fresh-start report reference, DSH/OMB/DSH notes.
- `config/nodes/zb-vela.yaml` → 10 agents, 2026-12-15 resources, notes for live risks.
- `docs/registry/hermes-agents.md` → zb-vela row + cron list.
- `docs/DECISIONS.md` → `D-2026-1215-03`.

## 6. Execution order used

1. Read-only audit + coverage matrix.
2. `git bundle create` + verify + SHA on zb-vela.
3. `git pull --ff-only`.
4. Snapshot/validate on Mac.
5. Apply SSOT corrections on Mac (writer only).
6. Commit/push.
7. Pull zb-vela again; verify HEAD, clean tree, hash parity, validator.
8. Record `lastAppliedCommit` in a metadata commit if required.

No service was stopped/restarted. No data path was written. No DNS/tunnel/DSSH change was made.

## 7. Verification evidence

- `git status` clean on both after pull.
- `git rev-parse HEAD` = `99b4ae2cb8ec675d9008cbfefa5d52955f29704c`.
- Node manifest `sync.lastAppliedCommit` = `49ab272` (coverage manifests commit).
- `git diff --stat HEAD -- config/` empty after pull.
- Index validator: `OK: 5 devices, 25 services, 9 domains, 1 backups`.
- 4/4 NodeManifests schema-valid.
- `config/` file hashes Mac vs zb-vela snapshot: identical.
- `hermes cron list`: 2 active; `jobs.json`: 4 defined, 2 enabled.
- `systemctl --user` core units active; `cloudflared.service` active but `disabled` at boot.
- Public DSH still `502`; local `3080` token-gated.

## 8. Remaining gaps / owner decisions

1. Decide one owner per function for `zb-humanoid`, `niudrive`, and `9router-scrub-proxy`; current SSOT has Mac/zb-vela duplicates. Add zb-vela scrub-proxy variant or accept Mac manifest as canonical with live note.
2. DSH cutover: update `deepseek-harness --trusted-host`, add/verify tunnel route to `dsh.niumination.id`, verify, then retire `dsh.abstract.biz.id`.
3. `cloudflared` enable at boot; remove stale `yt.maus` route; document or disable `grid` route.
4. `hermes-agent-os-dashboard` deleted cwd / 503; `zb-humanoid` deleted cwd + literal token 664; `cf-kaggle-token.md` 644; tokens in `config.yaml`.
5. `zb-backup-full` ENOSPC on 13 Dec; next run 20 Dec; restore proof due 2027-01-10.
6. Docker `openmausbot-computer` restart policy; desktop units disabled at boot.

## 9. Do not touch

Data/state: `~/.dsh`, `/opt/lightvela/dsh`, MariaDB `9drive*`, OMB queues/attachments, 9router DB, Hermes `kanban.db`/sessions/`a2a_conversations`, OpenCode workspaces, Docker volumes, `/var/lib/mysql`.

Secrets/locality: `/etc/cloudflared/token`, `~/zb/*` secrets, vault, `.env` contents, SSH/Tailscale config, firewall, OS/packages, browser profiles.

Services: no stop/start/reload/delete of any unit; no cron edits; no DNS/tunnel changes; no DSH cutover; no Mac tunnel routes.

## 10. Acceptance

- [x] Repo pulled to latest; clean tree; validator OK; manifests valid.
- [x] SSOT DSH/cron/cloudflared/biome entries normalized to live + new decisions.
- [x] Coverage matrix classifies all 11 live user units: 8 covered, 3 conflict/legacy; no silent `UNCHECKED`.
- [x] No runtime restart/delete/data mutation; rebuildable cache cleanup executed (root-owned leftovers untouched).
- [ ] Owner decisions for duplicate ownership (`zb-humanoid`, `niudrive`, `9router-scrub-proxy`).
- [ ] DSH cutover + resilience/security fixes in separate gas-gated phases.

## 11. Cleanup executed

Rebuildable caches only; no data/state, no unit changes, no secrets.

| Path | Before | Result |
|---|---:|---|
| `~/.cache/uv` | 26 MB | removed |
| `~/.cache/pip/http-v2` | 2.8 MB | removed |
| `~/.cache/typescript/6.0` | 7.5 MB | removed |
| `/tmp/ks-guard-doc-v1`, `-v2`, `/tmp/ks-guard` | 6.7 + 8.9 + 0.5 MB | removed |
| `/tmp/superpowers-study` | 3.3 MB | removed |
| `/tmp/niudbuild1` | 8.9 MB | removed |
| `/tmp/.bun-1002-…so` | 5.1 MB | removed |
| `/tmp/node-compile-cache` | 15 MB | top-level removed; root-owned leftovers 2.6 MB remain |
| `/tmp/.bun-0-…`, `/tmp/.bun-0-…`, `/tmp/.bun-0-…node` | 14 + 13 + 0.5 MB | root-owned, not removed |

Health after cleanup: 6 user units active, `hermes-gateway` OK, `ombnew` OK. Disk remained ~8.0 GB free (84%).
