# LIGHTVELA-INVENTORY-DEEP-2026-12-14

Bahan T2 (konsolidasi konfigurasi proyek Lightvela ke `config/`). Kumpulan read-only
oleh Hermes Lightvela, 14 Des 2026. Tidak ada file live yang diubah.

## 1. Unit systemd user (path fragmen: `~/.config/systemd/user/`)

| Unit | ExecStart (inti) | Workdir | Port |
|---|---|---|---|
| agroclimate-api.service | node server/index.js | ~/niumination/niu-gayo-agroclimate | 127.0.0.1:7455 |
| agroclimate.service | python3 scripts/serve.py (dist/) | idem | 127.0.0.1:7444 |
| lightvela-dash.service | node server.js | ~/niumination/lightvela-dash (HEAD 007b57c) | 127.0.0.1:8080 |
| mata-web.service | python3 run.py web -p 8787 | ~/mata/mata (.venv) | 0.0.0.0:8787 |
| mata-loop.service | python3 run.py loop --interval 3600 | idem | - |
| nine-router.service | ~/.npm-global/bin/9router -p 20128 -H 127.0.0.1 --no-browser --skip-update | - | 127.0.0.1:20128 |
| hermes-gateway.service | hermes-agent venv python -m hermes_cli.main gateway run | ~/.hermes | 9119 internal; A2A 100.65.20.34:9900 |
| cloudflared.service | cloudflared --config ~/.cloudflared/config.yml tunnel run lightvela | - | metrics 20241 |
| cloudflared-tunnel.service | identik (duplikat unit, keduanya jalan — dicatat, tidak diubah) | - | metrics 20242 |

Unit system lightvela-* (SDK platform): `lightvela-hermes-host-09dcafd0c0d715d31ca7`
+ `lightvela-loopback-f1f0fdcc35a709041706` (node hermes-host-server.mjs,
config /run/lightvela-agent-sdk/*.json) — milik platform, jangan disentuh.

## 2. Cloudflare Tunnel `lightvela` (ingress aktual dari ~/.cloudflared/config.yml)

| hostname | service |
|---|---|
| mata.abstract.biz.id | :8787 (mata-web) |
| maus.abstract.biz.id | :8799 (OMB container) |
| cuaca.abstract.biz.id | :7455 (agroclimate API; entri :7444 www ada di bawahnya) |
| cuaca-api.abstract.biz.id | :7455 |
| www.abstract.biz.id & abstract.biz.id | :8080 (lightvela-dash) |
| lightvela.ai & *.lightvela.ai | :9900 (A2A Hermes) |
| catch-all | http_status:404 |

## 3. Docker

- `omb`: image `omb-local:latest`, **net=host**, restart unless-stopped, group_add 988
  (docker.sock untuk Local VM per-bot), 27 instance config, decider=openrouter via
  baseUrl 9router. Compose: `~/openmausbot/docker-compose.yml`.
- `satudata-db`: postgres:16-alpine, 127.0.0.1:5433→5432 (SatuData Aceh Tengah).
- `openmausbot-computer-a95dade549221d6a`: noVNC computer-use, healthy.

## 4. Hermes cron (9 job, 3 aktif)

- Backup Harian LightVela → GitHub (06:00) — aktif
- 9router Health-Check Model Gratis (tiap 6h) — aktif
- 9router Sync Model Meta (tiap 24h) — aktif
- 6 lain paused (Status Mitigasi, Peringatan Dini, up-lightvela Monitor, Radar Tren,
  QA Studio, Laporan Cuan). crontab OS kosong.

## 5. Catatan untuk file `config/services/*.yaml` terkait Lightvela

- `agroclimate`: status live 2.3.4 + A4 (commit 44c3992); domain cuaca.abstract.biz.id
  + cuaca-api.abstract.biz.id; unit agroclimate-api/agroclimate.
- `lightvela-dash`: domain www.abstract.biz.id + abstract.biz.id.
- `mata-web`: domain mata.abstract.biz.id (+ mata-loop sebagai proses pendukung).
- OMB (maus.abstract.biz.id) menempel net=host di port 8799 — listener 8799 adalah container.
- A2A: lightvela.ai + wildcard → :9900 (tailnet-bound 100.65.20.34).
- Temuan kecil: `cloudflared` & `cloudflared-tunnel` = 2 unit berjalan dengan config
  sama (metrics 20241/20242) — duplikat historis, aman tapi sebaiknya dirapikan
  suatu saat (butuh gas, satu perubahan per sesi).
