# zb-vela full config rebuild plan (2026-12-13)

- **Status:** Plan/prep only. No deletion, no service stop/start, no DNS/route change, no restore.
- **Time:** 2026-12-13 ~13:20 WIB (`2026-12-13T06:20Z`).
- **Owner decisions (2026-12-13):** zb-vela gets one more free month; target remains **zb-vela**. Owner will delete/recreate configuration there. Final DSH hostname: **`dsh.abstract.biz.id`**; `dsh.niumination.id` is retired/redirected after cutover. Backup bundle goes to Mac **if storage enough** (currently 7.9G free; bundle size TBD). Delete scope is **not final**; it will be adjusted on zb-vela later. “Tidak ada” window/downtime is interpreted as **zero-downtime**; confirm if it only means no scheduled window.
- **Core rule:** rebuild **configuration**, not destroy **data**. Back up and verify before any deletion; keep old config/data until the new stack is verified.

## 1. Current inventory (read-only)

### System/systemd

Custom/system-level units observed:

- `cloudflared.service` — active, **disabled** (important: may not start after reboot/rebuild).
- `deepseek-harness.service` — active/enabled; DSH on zb-vela.
- `opencraft-desktop-input-gateway.service`, `opencraft-desktop-observer-proxy.service`.
- `vela-desktop-input.service`, `vela-desktop-observer.service`, `vela-desktop-wm.service`, `vela-xvfb.service`, `vela-novnc.service`, `vela-x11vnc.service`.
- `ytoauth.service` — YouTube OAuth callback, user `ytoauth`, env `/opt/yt-oauth/yt-oauth.env`.
- `tat_agent.service`, `tat_install.service`.
- `envd.service`, `hermes-upgrade-guard.service`.
- `cloudflared-update.service/.timer`.

### User/systemd (agentuser)

Running user services:

- `9router.service`, `9router-scrub-proxy.service`
- `hermes-gateway.service`, `hermes-agent-os-dashboard.service`
- `niudrive-backend.service`, `niudrive-frontend.service`
- `novnc-gate.service`
- `omb-relay-bridge.service`, `ombnew.service`
- `zb-humanoid.service`

User timers:

- `zb-backup.timer` — next 14 Dec 00:09; last 7 Dec failed.
- `niudrive-backup.timer` — next 14 Dec 01:30; last 13 Dec partial/failed.
- `zb-backup-full.timer` — next 20 Dec 02:30; last 13 Dec ENOSPC staging.
- `launchpadlib-cache-clean.timer`.

### Cloudflare Tunnel

- Tunnel: `zb-humanoid-quick`.
- `/etc/cloudflared/config.yml` routes:
  - `pipatung.abstract.biz.id` → `localhost:3100`
  - `zbmaus.abstract.biz.id` → `localhost:8799`
  - `niudrive.abstract.biz.id` → `localhost:5173`
  - `yt.maus.abstract.biz.id` → `localhost:8099`
  - `api.abstract.biz.id` → `localhost:4000`
  - catch-all 404.
- Token: `/etc/cloudflared/token` (184B, root-only; do not copy into repo/chat).
- `dsh.abstract.biz.id` is **not** in this tunnel config; its route may live on another tunnel/DNS record. Do not assume it is covered.
- `dsh.niumination.id` is on Cloudbaik's tunnel with a stale route to dead `:3080`; it is not served by zb-vela currently.

### Hermes

- Profiles: `developer`, `researcher`, `writer`.
- Key paths: `~/.hermes/config.yaml`, `~/.hermes/.env`, `~/.hermes/profiles/*`, `~/.hermes/cron`, `~/.hermes/plugins`, `~/.hermes/hermes-agent`, `~/.hermes/gateway`, `~/.hermes/a2a_conversations`, `~/.hermes/kanban.db`.
- Running: `hermes-gateway.service`, `hermes-agent-os-dashboard.service`, `lightvela-hermes-host-*`, `lightvela-loopback-*`.
- Hermes jobs: 1 active / 27 total on Mac; zb-vela profile/job health not fully inventoried here.

### Applications/data

- niudrive: backend `:4000`, frontend `:5173`, MariaDB `9drive`/`9drive_prod`, Google Drive storage remote.
- zb-humanoid: API/static `:3001`.
- OMB: `ombnew`, `omb-relay-bridge`, webhook `:8801`, MIRAI `:8800`.
- 9Router: `:20128`, scrub `:20271`.
- noVNC gate `:6081` → `:6080`; OpenCode `:49374`; DSH `:3080`; yt-oauth `:8099`.
- Docker: `openmausbot-computer`, `gateway-gateway-1`.
- DSH data: `/home/agentuser/.dsh` 124M; `/home/agentuser/Documents/deepseek-harness` 611M; `/opt/lightvela/dsh` 499M.
- zb-vela disk: 50G/45G/**3.0G free (94%)**; `/tmp` 2.6G; `/home/agentuser` 16G; `/var` 6.1G.
- Cloudbaik: 19G/18G/**542M free (98%)**; no DSH/listener; stale `dsh.niumination.id` route.

## 2. What counts as “configuration” vs “data”

Likely configuration to rebuild:

- base OS packages/runtime: Node/Python, Docker/MariaDB, Tailscale, cloudflared, git, build tools;
- system/user unit files and timers;
- `/etc/cloudflared/config.yml`, token, tunnel/DNS routes;
- Hermes `config.yaml`, `.env`, profiles, plugins, cron, channel/A2A/kanban configuration;
- app env files, Docker Compose/override files, reverse-proxy configs;
- OAuth/app secrets (via vault/Keychain, not repo).

Likely data to preserve:

- DSH `/home/agentuser/.dsh` and `Documents/deepseek-harness`;
- niudrive MariaDB dump/data and file inventory/Google Drive linkage;
- OMB/9router/application databases and queues;
- Hermes profiles/state/kanban/cron definitions (some are config, some state);
- opencode/OpenCode state and project workspaces;
- any user files/uploads.

**Delete scope is not final.** Owner will adjust the deletion list on zb-vela later. “All configuration” must not silently include `.dsh`, niudrive data, Hermes profiles/state, or app databases.

## 3. Backup/restore gate before deletion

Create and verify a rebuild bundle on Mac **if storage is enough** (currently 7.9G free; bundle size TBD). Working artifacts: `~/Migration/zb-vela-rebuild-2026-12-13/` with `manifest.json`, `README.md`, `backup.sh`, and encrypted output.

1. system/user unit files, timers, drop-ins, cloudflared config/token (secure), cron/timer definitions.
2. Hermes `config.yaml`, `.env`, profile manifests, plugin lists, cron/job exports; do not copy secrets into git.
3. app env/compose files, MariaDB dumps (`9drive`, OMB/9router as applicable), Docker container volumes if used.
4. DSH data and workspace; niudrive file inventory/DB; OMB/9router data.
5. Cloudflare route/DNS inventory: tunnel IDs, hostname→service mappings, proxied/TTL, DNS records; note token/secret separately.
6. Verify `tar -tzf`/`gzip -t`, SHA-256, counts; run a restore/dry-run on a scratch location if feasible.
7. Keep old config/data until new stack passes smoke; rollback = restore bundle/config and DNS/route.

Secrets: use vault/encrypted storage; never commit or paste keys/tokens into chat/docs.

## 4. Rebuild order (proposed)

1. **Freeze/backup** — stop deploys, take bundle, verify integrity; record current service/route state.
2. **Base** — OS/runtime/users/SSH/firewall/timezone; install Node/Python/Docker/MariaDB/Tailscale/cloudflared; ensure `cloudflared.service` enabled (currently disabled).
3. **Data/DB** — restore MariaDB dumps and app data; verify counts/checksums; do not start app workers until schemas are verified.
4. **Apps** — install/restore app directories, env, units; start non-public services first (DSH, 9router, OMB, niudrive backend/frontend, zb-humanoid, Hermes gateway/dashboard, novnc, yt-oauth).
5. **Local health** — probe `:3080`, `:4000`, `:5173`, `:3001`, `:8799`, `:8801`, `:20128`, `:20271`, `:8099`, `:49374`; check logs/errors.
6. **Tunnel/DNS** — create/repair Cloudflare tunnel routes; verify locally before public switch. Final DSH hostname: `dsh.abstract.biz.id`; `dsh.niumination.id` is retired/redirected after cutover. For zero-downtime, use a parallel/new origin and switch route/edge rather than stopping the old service prematurely.
7. **Public smoke** — `401 → token → 303 → 200` for DSH; niudrive/OMB/zb-humanoid health; upload/login where safe; check Cloudflare 502/404/503.
8. **Hermes/cron** — import profiles/jobs, verify gateway/dashboard, run a no-agent smoke; check cron last-run.
9. **Retire old** — only after sign-off: remove old config/route, stop old services, cleanup with ownership check; no unique-data deletion without proof.

## 5. DSH specifics

- Active zb-vela DSH: `deepseek-harness.service`, PID `4149318`, `:3080`, `--trusted-host dsh.abstract.biz.id`, `Restart=always`.
- Final DSH hostname is **`dsh.abstract.biz.id`**. `dsh.niumination.id` is retired/redirected after cutover; do not keep it as an active hostname.
- DSH data: `.dsh` 124M, `Documents/deepseek-harness` 611M, `/opt/lightvela/dsh` 499M. Code/runtime may be reinstallable; data/workspace must be preserved.
- Mac backup is for Cloudbaik `dsh.niumination.id` (Dec 4), not active zb-vela data. Not restore-tested. A new rebuild bundle on Mac must be verified before deletion.
- If the rebuild deletes `/etc/systemd/system/deepseek-harness.service`, back it up and recreate with the same `User/Group/WorkingDirectory/ExecStart/Environment/DSH_HOME/Restart`.

## 6. Rollback

- Keep old units/config/data and old Cloudflare routes until new stack is verified.
- If cutover fails: restore old config/data, start old services, revert DNS/route.
- If rebuild is on the same host, prefer stop/start old/new units rather than deleting old files immediately.
- Do not delete old config/data after a failed cutover.

## 7. Unknowns / needed owner inputs

1. Delete scope: exact paths to be removed. Final list to be adjusted on zb-vela later; confirm data (`.dsh`, niudrive DB/files, OMB/9router DBs, Hermes profiles/state, opencode workspaces) is preserved.
2. Backup target/retention: Mac **if storage enough**; current 7.9G free, bundle size TBD. Verify before deletion.
3. Cloudflare access: tunnel token/route ownership; how `dsh.niumination.id` will be redirected/retired after cutover.
4. Final DSH hostname is `dsh.abstract.biz.id`; confirm no other hostname must remain active.
5. Zero-downtime interpretation: “tidak ada” = no downtime/window. If true, use parallel origin/route switch or blue-green; if it only means no scheduled window, confirm.
6. MariaDB/app DB dumps and Google Drive storage linkage; OAuth tokens/secrets source.
7. Whether “recreate” means fresh install or restore from backup; desired versions.

## 8. Next actions (gated)

- Owner confirms final delete scope/data retention and zero-downtime execution.
- Agent: critical rebuild bundle on Mac if storage, verify, and produce dry-run plan; no deletion.
- Only after backup verification and delete-scope approval: execute rebuild, one change per session, with rollback.