---
name: zb-vela-ecosystem
description: "zb-vela VPS services, domains, tunnels, and access map."
version: 0.1.0
author: Afrizal Munthe, Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [zb-vela, cloudflare-tunnel, omb, novnc, dsh]
    related_skills: [vps-service-exposure]
---

# ZB-Vela Ecosystem

Live architecture map for the zb-vela VPS: public hostnames, running services, credentials file locations, and the hard-won gotchas (Cloudflare Bot Fight Mode, DSH trust fence, replace-style tunnel edits). Full narrative status doc: `~/zb/ECOSYSTEM-STATUS.md`.

## When to Use

- Exposing, repointing, or verifying any `abstract.biz.id` hostname
- Debugging the zbmaus-humanoid live-site chat bridge or OMB webhooks
- Granting or rotating access to DSH, OpenCraft/noVNC, or OMB UI
- Reporting current ecosystem status to the user

Don't use for generic Cloudflare setup on other hosts — use `vps-service-exposure`.

## Domain Map

Zone `762ed25a87cead530391792341d414ad`, tunnel `zb-vela` `3a74a97c-f6a7-452d-b0e4-a939e4b57591`.

- `pipatung` → :3100 PiPatung (often down; start from `~/zb/pi-patung` when needed)
- `zbmaus` → :8799 OMB UI (device pairing required)
- `zb-humanoid` → :3001 public by design
- `ombrelay` → :8801 relay bridge for zbmaus-humanoid chat
- `dsh` → :3080 DSH WebUI (token login, unit has `--trusted-host`)
- `opencraft` → :6081 novnc-gate → :6080 websockify → :5900 x11vnc (rfbauth)
- `niudrive` → :5173 UI 9Drive; `api` → :4000 backend
- `yt` → :8099 OAuth callback YouTube mandiri (`yt.abstract.biz.id`, health ok, `/auth` 302). **Tidak bisa pakai `yt.maus.*`** — wildcard cert CF hanya 1 level.
- `voice` → :8091 voice gateway `watch-fit-ai` (`https://voice.abstract.biz.id`, health `{"ok":true}`, 3 device, TTS piper Indonesia). **Patch lokal `docker-compose.yml` port `127.0.0.1:8091:8080`** — upstream masih `expose: 8080`, harus di-apply ulang tiap pull. Jangan jalankan Caddy (gateway-only).

## Credentials (never paste into chat)

- OMB webhook bearer: `~/zb/zbmaus-humanoid-webhook-secret.txt`
- noVNC gate key: `~/zb/omb-new/novnc-gate.key` and `.env`
- OpenCraft URL: `~/zb/opencraft-access-url.txt`
- DSH token: `sudo journalctl -u deepseek-harness | grep 'dsh web:'` — rotates on every service restart
- VNC password: `~/.vnc/passwd`; reset with `x11vnc -storepasswd '<pw>' ~/.vnc/passwd` then restart `vela-x11vnc`

## Critical Gotchas

1. **Bot Fight Mode must stay OFF** on this zone. When ON, server-to-server fetches from Vercel get a Cloudflare 403 challenge (`Just a moment...`) and the humanoid chat dies with a generic network-error message. Toggle: `composio proxy 'https://api.cloudflare.com/client/v4/zones/762ed25a87cead530391792341d414ad/bot_management' --toolkit cloudflare -X PUT -d '{"fight_mode":false,"enable_js":false}'`
2. **DSH browser-trust fence**: set `--trusted-host` to the served domain in the unit's ExecStart (old `dsh.abstract.biz.id` on this host; `dsh.niumination.id` is a SEPARATE new VPS (21 Nov, user: \"sudah aman\") — don't change this host's unit; on whichever host serves a domain, `--trusted-host` must match or every `/api` call from the public domain returns 403 `forbidden` and the UI loops on reconnecting. Any DSH restart invalidates the old token URL.
3. **Tunnel config updates are replace-style**: always send the complete ingress list plus the trailing `http_status:404` catch-all, or existing routes disappear.
4. **Never borrow a live hostname** to publish a new service. A temporary `pipatung` → :8801 repoint confused the user and broke PiPatung. Create a fresh DNS CNAME via `composio proxy ... /dns_records -X POST` instead.
5. **OMB webhooks are async** (202 + runId, reply lands in a new thread). Synchronous callers need the bridge: `~/zb/omb-new/relay-bridge.mjs` polls `runtime.db` assignments by `requester_run_id`, then reads the bot reply from `messages.db` (`role='bot'`, `kind='text'`).
6. **noVNC WS needs HTTP/1.1**: `curl --http2` against `/websockify` returns 404; real browsers negotiate 1.1 and get 101.
7. **YouTube OAuth mandiri (19 Nov)**: token Composio di-revoke → semua operasi YouTube via `sudo -n /opt/yt-oauth/yt-*.py` (helper `yt-manage`, `yt-reply`, `yt-upload`, dll). Scope `youtube` + `youtube.force-ssl` WAJIB (komentar 403 tanpa `force-ssl`). Jangan pernah cetak token/secret. Panduan: `~/.openmausbot-ombnew/workspaces/3bbb857a-.../memory/yt-oauth-helpers.md`.
8. **OMB routine write-back**: `PATCH /api/routines/:id` atau restart saat OMB hidup bisa menimpa `routines.json` dengan state lama. Urutan aman edit routine: STOP ombnew → tulis file → START ombnew.
9. **apt upgrade & reboot DITUNDA tanpa batas** (keputusan user 15 Nov, server belum pernah reboot) — jangan usulkan.
12. **Update zbmaus DITUNDA** (keputusan user 20 Nov): terpasang `openmausbot@0.1.130`, terbaru `0.1.173` (43 versi, mayoritas fitur desktop/UI, tidak relevan untuk deployment headless `--no-pair`). zbmaus sehat → jangan update otomatis. Bila nanti: backup `routines.json` → update → verifikasi stop→write→start (PATCH prompt diabaikan OMB).
13. **OMB relay bridge dua listener (24 Nov)**: `relay-bridge.mjs` dipatch `BRIDGE_HOST` (default `127.0.0.1`) + `BRIDGE_EXTRA_HOST=172.18.0.1` di `relay-bridge.env`. Jangan bind `0.0.0.0` (UFW inactive) — cloudflared `ombrelay` pakai `127.0.0.1:8801`, container voice gateway pakai `172.18.0.1:8801`. Voice gateway `DEFAULT_AGENT=omb` (override `.env`) agar jawaban AI sungguhan, bukan fallback. Webhook sementara `wh_knBDiZz4DGRydSZi` (jawaban bisa muncul di situs humanoid).
15. **9Router free lanes (1 Des)**: lane gratis (kilo/ovh/llm7 + openrouter :free) dikonfigurasi via DB langsung (~/.9router/db/data.sqlite, pola stop→tulis→start; admin API butuh session). Backup: db/backups/data.sqlite.bak-freemodels-20261201. Mac punya 9Router sendiri — JANGAN bind 9Router VPS ke Tailscale / ubah `-H 127.0.0.1` (keputusan user 1 Des, ditunda). Detail: ~/zb/free-model-access-research.md.
14. **Kaggle uncensored LIVE (25 Nov)**: model Gyro-S abliterated jalan di 2× T4, `https://arbitrage-model.abstract.biz.id/health` = 200 `loaded:true`, dipakai Hermes Mac via 9Router `strata/qwen3.8-flash-next-gyro-gyro-s`. Sesi tidak kekal (mati → 530). Notebook versi 6, 8 bug diaudit & diperbaiki. Detail → skill `kaggle-gpu-models`. **v7 (25 Nov): keep-alive 6 jam** di cell 19 supaya sesi tidak mati otomatis (disk turun 80→2 GB saat restart karena `MODEL_RESTORE_MODE=copy`). Push `--no-run` aman. **Fix context mismatch (25 Nov):** akar 262144 = wildcard `*qwen*` di 9router chunk 8402.js. Pin `context_length=32768` HARUS cocok dgn base_url client: VPS `127.0.0.1`, Mac `localhost` — keduanya perlu entri (via `providers.*` + `custom_providers`). Detail → skill `kaggle-gpu-models`.
11. **Vault kredensial**: repo PUBLIK `ecosystem-config` TIDAK boleh simpan rahasia — index metadata saja (`docs/VAULT-BACKUP-INDEX.md`). Cadangan terenkripsi (GPG RSA-3072) di repo PRIVAT `zbmaus-vela-secrets/vault/`; private key + passphrase hanya di VPS `~/.gnupg/` (700/600). plaintext di-shred setelah enkripsi.
10. **Health check YouTube on-demand**: job `d4165674ae2a`, `no_agent=true` menjalankan `yt-oauth-healthcheck.sh` (script read-only, tanpa LLM). Dipicu manual via `cronjob_manage action=run`; jadwal 1 Januari tahunan = praktis tidak pernah rutin. Job berbasis LLM bisa gagal bila model gratis dihapus — pakai script.

## Quick Commands

```bash
systemctl --user is-active ombnew omb-relay-bridge novnc-gate 9router niudrive-backend niudrive-frontend hermes-gateway zb-humanoid hermes-agent-os-dashboard
systemctl is-active cloudflared tailscaled deepseek-harness vela-x11vnc vela-novnc ytoauth
curl -s https://yt.abstract.biz.id/health   # ok
sudo -n /opt/yt-oauth/yt-api.py channels part=snippet mine=true

curl -X POST https://zbmaus-humanoid.vercel.app/api/chat -H 'content-type: application/json' -d '{"message":"tes"}'
curl -s https://ombrelay.abstract.biz.id/health

composio proxy 'https://api.cloudflare.com/client/v4/zones/762ed25a87cead530391792341d414ad/dns_records' --toolkit cloudflare -X POST -d '{"type":"CNAME","name":"<sub>.abstract.biz.id","content":"3a74a97c-f6a7-452d-b0e4-a939e4b57591.cfargotunnel.com","proxied":true}'

tailscale file cp <file> 'zhalls-macbook-pro:'   # SSH to the Mac is closed; Taildrop works
```

## Verification

- Public map: `curl -s -o /dev/null -w '%{http_code}' https://<host>.abstract.biz.id/` — expect 200 for open apps, 401 for token-gated ones (dsh, opencraft), 404 on bare `ombrelay` (its `/health` returns `{"ok":true}`).
- Chat chain: the curl above must return `{"reply": ...}` in under ~30s.
- Services: all units in the status one-liner report `active` and are `enabled`.
