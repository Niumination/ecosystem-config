---
name: ecosystem-zb-vela
description: Use when operating or referencing the zb-vela VPS node.
---

# ZB-Vela Ecosystem — Node Reference

## Node Identity
- **Hostname**: zb-vela (Tailscale: 100.77.18.39, tailnet tailec8707)
- **VPS**: VM-11-184-ubuntu (Linux)
- **A2A agent**: hermes-VM-11-184-ubuntu v1.0.0, port 9900
- **Relay**: Singapore ("sin"), ~251–690ms RTT from Mac
- **Owner**: Afrizal Munthe (same GitHub account: Niumination)

## Domain Map (Cloudflare Tunnel `zb-vela`)
Most hostnames are on the zb-vela Cloudflare connector; zbmaus currently points at the Mac zb-mac tunnel — verify live.

| Hostname | Origin | Service | Status |
|---|---|---|---|
| pipatung.abstract.biz.id | 127.0.0.1:3100 | PiPatung | ⚠️ 502 (not running) |
| zbmaus.abstract.biz.id | 127.0.0.1:8799 (zb-vela legacy) | OMB UI (OpenMausBot) | ⚠️ public now Mac tunnel → 8798; zb-vela 8799 legacy |
| niudrive.abstract.biz.id | Mac zb-mac `:5173` (backend `:4000`) | niudrive | ✅ public after cutover; verify live |
| zb-humanoid.abstract.biz.id | Mac zb-mac `:3001` (legacy zb-vela `:3001`) | zb-humanoid API+site | ✅ API/health public after cutover; root 404 may be static-absent, verify live |
| ombrelay.abstract.biz.id | 127.0.0.1:8801 | Relay-bridge chat | ✅ healthy; only reason zb-vela root cloudflared stays |
| dsh.abstract.biz.id | 127.0.0.1:3080 | DSH WebUI (DeepSeek Harness) | ✅ 401 (token auth) |
| opencraft.abstract.biz.id | 127.0.0.1:6081 | noVNC token-gate | ✅ 401 (gate key) |
| Mission Control | — | zb-vela.tailec8707.ts.net (funnel→8765) | ✅ 200 |

## Current routing override (verify live)
- zbmaus public CNAME -> Mac zb-mac tunnel (`e4b5ab99-...cfargotunnel.com`); Mac config routes it to 127.0.0.1:8798. zb-vela ombnew on 8799 is legacy and is not the public target.
- Probe DNS CNAME, local listener, and public response separately; a single 200 is not proof of the new path.
- zb-vela root cloudflared remains active for ombrelay; do not stop it or delete temp parts without approval.
- **Current role:** zb-vela is the SSOT hub, not the 24/7 production host; Lightvela is production 24/7. zb-vela is active but a temporary free-tier worker; do not retire/delete without backup + restore proof + owner gas. No wave-2/cleanup/DNS/deletion without separate gas.
- **Fresh-start config reset (config only):** upgrade zb-vela's definitions/manifests to the full biome config without touching data/state. Scope: indexed device/agent/service/domain/backup entries and their definitions; out of scope: data, state, active profiles, caches, secrets. "Full biome" means every indexed entry in the SSOT, not a runtime wipe. Order: read-only inventory (repo HEAD/status, systemd user/system units, timers, Hermes profiles/cron, A2A listener, listeners/docker/cloudflared) → backup/evidence → `git fetch` + `git pull --ff-only` → schema/validator/dry-run → apply only non-destructive config/manifest changes → health → drift report. No `rm -rf`, OS reinstall, service stop, or data migration in this phase unless a separate gated phase says so.

## Systemd Services (all enabled, survive reboot)
User: ombnew (8799/8800), omb-relay-bridge (8801), novnc-gate (6081), 9router (20128), hermes-gateway, hermes-agent-os-dashboard (8765), zb-humanoid (3001)
System: cloudflared, deepseek-harness (3080, --trusted-host), vela-x11vnc (5900), vela-novnc (6080), tailscaled

## Key Apps
- **zbmaus-humanoid**: Vercel (zbmaus-humanoid.vercel.app), chat live ↔ OMB sinkron (~8 dtk)
- **OMB webhooks**: endpoint wh_knBDiZz4DGRydSZi, bot ZbmausHumanoid-Vercel
- **DSH**: token login, cookie 30 hari
- **OpenCraft**: gate key + VNC password, cookie 7 hari

## Credentials (locations, NEVER values)
- Webhook bearer: ~/zb/zbmaus-humanoid-webhook-secret.txt
- noVNC gate key: ~/zb/omb-new/novnc-gate.key
- OpenCraft URL: ~/zb/opencraft-access-url.txt
- DSH token: journalctl -u deepseek-harness | grep 'dsh web:'
- VNC password: ~/.vnc/passwd (encrypted)

## Security
- Cloudflare Bot Fight Mode: OFF (wajib — BFM mematikan chat live site)
- Proteksi per-hostname: pairing (zbmaus), token (dsh), gate key+sandi VNC (opencraft), bearer (ombrelay)

## Backup
- zb-backup.timer: Mingguan Senin 00:57 → Google Drive via Composio
- zb-backup-full.timer: 8 Nov 02:30

## New-service deployment pattern (no public ports)
- This node has no public 443/80 for new services — expose via Cloudflare Tunnel `zb-vela` on `abstract.biz.id`: the service listens on `127.0.0.1:<free-port>`, then add an ingress hostname → origin. Never run a second TLS terminator (own Caddy/cert) on this node.
- Ask the owner for secrets/API keys before writing `.env` — never invent them; never commit `.env`.
- Prove deployment with three facts: service selftest output + `curl` health from the VPS + external `curl` without VPN.
- Host-bound services (bind `127.0.0.1` — e.g. `omb-relay-bridge` :8801) are UNREACHABLE from a Docker container on the same host: inside a compose network `127.0.0.1` is the container itself, so the call fails regardless of credentials. When a container consumer must reach such a service, add a bind env with a loopback default (e.g. `BRIDGE_HOST=<bridge-ip>`) instead of hardcoding `0.0.0.0`, then verify with `docker exec <svc> python3 -c "httpx.get(...)"` against each candidate URL.
- **Port selection:** check existing tunnel mappings (Domain Map above) and `ss -tlnp` to avoid collisions. Port 3000 is free and is the standard Next.js / OSIRIS default.
- **Systemd user service** recommended over bare `docker compose up -d`: wraps container lifecycle, auto-restart on failure, survives reboots. Pattern:
  ```ini
  [Unit]
  Description=<Service Name>
  After=docker.service
  Requires=docker.service

  [Service]
  Type=simple
  WorkingDirectory=/home/<user>/<service-dir>
  ExecStart=/usr/bin/docker compose -f /home/<user>/<service-dir>/docker-compose.yml up
  ExecStop=/usr/bin/docker compose -f /home/<user>/<service-dir>/docker-compose.yml down
  Restart=on-failure
  RestartSec=10

  [Install]
  WantedBy=default.target
  ```
  Save to `~/.config/systemd/user/<name>.service`, then `systemctl --user daemon-reload && enable && start`.
- **Cloudflare Tunnel registration:** after service is healthy locally, register hostname via `cloudflared tunnel route dns <tunnel-name> <hostname>` then reload tunnel (`sudo systemctl restart cloudflared` or user-level equivalent). Verify externally with `curl -s https://<hostname>/health`.

## Verifikasi klaim dari node ini (pengganti SSH)
- **Config per-host.** zb-vela menjalankan 9router-nya sendiri (systemd, :20128) dan Hermes-nya sendiri. Perubahan config/DB di sana **tidak** otomatis berlaku di Mac — setiap klaim "sudah di-patch di VPS" harus dibuktikan ulang dari sisi Mac: `~/.hermes/config.yaml`, `~/.9router/db/data.sqlite` (node + connection), atau endpoint publik.
- **SSH butuh tailnet hidup + alias di `~/.ssh/config`.** Untuk probe read-only, pakai hostname publik di Domain Map (mis. `https://zbmaus.abstract.biz.id` → 200) — tidak perlu VPN dan tidak bergantung pada status tailscale.
- **Fallback SSH via tailnet IP.** Bila hostname `zb-velva` tak terresolve di `~/.ssh/config`, coba langsung ke IP tailnet: `ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new 100.77.18.39 '<cmd>'`. Tailscale harus UP dulu (`tailscale up`) sebelum IP reachable. Jika SSH tetap ditolak `Permission denied`, berarti key belum terdaftar di VPS — koordinasikan dengan owner untuk menambahkan public key ke `~/.ssh/authorized_keys`.
- **Hostname bisa beda tunnel.** Domain Map di atas milik tunnel `zb-vela`; layanan lain di zone yang sama boleh tinggal di tunnel berbeda, jadi absennya satu hostname dari tabel bukan bukti ia tidak ada.

## Known Issues / Pending
1. PiPatung tidak jalan (port 3100 kosong) — kode di ~/zb/pi-patung
2. Cloudflare API token di Composio kurang scope DNS/zone (composio proxy REST works)
3. Antigravity engine OMB authenticated=false (OAuth callback :53727 pending)
4. Hermes wiki + offsite backup deployment menunggu keputusan user

## Live reconciliation rules
- Reconcile the SSOT to live evidence, not the reverse. `hermes cron list` distinguishes total jobs from enabled ones; a completed one-off is not an active schedule. Record total/enabled separately.
- `systemctl --user list-unit-files` can say disabled while the unit is active; runtime truth is `systemctl --user is-active` / `systemctl status`.
- Verify A2A by the `:9900` listener and audit log; use the Hermes version's A2A command if present, not a guessed subcommand.
- A green pull is not a data-plane migration; a NodeManifest is not runtime truth.

## Quick Ops
```bash
systemctl --user is-active ombnew omb-relay-bridge novnc-gate 9router hermes-gateway zb-humanoid hermes-agent-os-dashboard
systemctl --user restart omb-relay-bridge novnc-gate
sudo journalctl -u deepseek-harness | grep 'dsh web:'
composio execute CLOUDFLARE_UPDATE_TUNNEL_CONFIGURATION --data '{...}'
```

## GitHub Repos (zb-vela related)
| Repo | Last Push | Deskripsi |
|---|---|---|
| zbmaus-humanoid | 2026-11-03 | OMB-connected humanoid interface (fork of Niu-Humanoid), debug probe removed, chat live ↔ bot OMB sinkron |
| zb-humanoid | 2026-11-02 | Humanoid interface project, agent-control bridge |
| ecosystem-omb | 2026-10-30 | Registry OMB, tier 3 domain lain |
| Niu-Humanoid / mira-humanoid | 2026-11-07 | APEX humanoid rebuild (Vite + React + TS) — shared concept |

## Node Topology (user's infrastructure)
- Mac (zhalls-macbook-pro): 100.120.57.37 — local dev, MIRAI :8800, Hermes gateway
- lightvela: 100.65.20.34 — cloud peer A2A (hermes-VM-6-34-ubuntu), relay Singapore
- zb-vela: 100.77.18.39 — second VPS (hermes-VM-11-184-ubuntu), relay Singapore
- aperture: 100.78.217.67 — Linux node
- All on Tailscale tailnet 'tailec8707'
- All repos push to same GitHub account: Niumination
