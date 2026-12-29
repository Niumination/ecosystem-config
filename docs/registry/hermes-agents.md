# Registry Hermes Agent — SSOT (D-2026-1214-09)

> **Sumber kebenaran tunggal** untuk semua Hermes agent di seluruh device.
> Device lain **pull** dari repo ini; perubahan dicatat di `docs/DECISIONS.md`.
> Tanpa secret — hanya nama host, IP tailscale, port, dan referensi vault.

## Konvensi

- host produksi = Lightvela (24/7); hub SSOT = zb-vela (D-2026-1214-11).
- Status device mengikuti `config/devices/*.yaml` (bukti probe + timestamp wajib).

## Daftar Hermes Agent

| # | Device | Address (tailscale) | Role | Profile Hermes | Cron / A2A / Bots | Status |
|---|---|---|---|---|---|---|
| 1 | **zb-vela** | `100.77.18.39` | hub SSOT/config/agents + DB + OMB canonical + DSH | default, developer, researcher, writer | 3 aktif live (29 Des 2026; manifest 15 Des: 4 defined / 2 aktif, termasuk 2 one-off completed); A2A peer `lightvela`; bots: a2a, lightclawbot, telegram, vela_im | 🟢 active |
| 2 | **Mac macbook-pro-zhall** (`macbook-pro-zhall`) | `100.100.97.63` | mitigasi/staging (bukan target 24/7, D-2026-1212-03); host Hermes lokal ini | default + developer/research/writer | A2A peer `cloud` (Lightvela); Telegram channel overrides; 27 job entries in `jobs.json` — 1 aktif / 26 paused (29 Des 2026); profiles developer/research/writer; Tailscale active; gateway `ai.hermes.gateway` PID 590 | 🟢 active (Hermes) — A2A `:9900` tidak listening |
| 3 | **lightvela** | `100.65.20.34` | host produksi 24/7 (D-2026-1214-01; inventaris penuh 14 Des) | default (hermes-gateway.service) | 6 aktif live (29 Des 2026; manifest 14 Des: 3/3); A2A peers `mac`, `zb-vela`; bots: a2a, lightclawbot, vela_im | 🟢 active |
| 4 | **cloudbaik** | `100.107.73.10` | client-workstation — **tanpa Hermes** | — | NodeManifest `2026-12-14`; live: anim3d-preview, ascii-studio, opencode, postgresql16, sahabatskp-api (synthetic), cloudflared; no A2A/cron | ⚪ no-hermes |

## A2A & Orchestration Matrix (2026-12-14, live-verified)

- A2A endpoint: `:9900` on each Hermes host, Tailscale-only. Bearer tokens stay in per-device vault; no tokens in repo.
- Peer matrix:
  - Lightvela → Mac (`100.120.57.37:9900`), zb-vela (`100.77.18.39:9900`).
  - zb-vela → Lightvela (`100.65.20.34:9900`).
  - Mac → cloud (`100.65.20.34:9900`, key `cloud`).
  - zb-vela has no Mac peer entry; Mac has no zb-vela peer entry. Verify before adding either.
- Profiles/subagents:
  - Lightvela: no separate profiles; gateway uses `default`.
  - zb-vela: `default`, `developer`, `researcher`, `writer`.
- Cron (one owner per schedule; no duplicate timers):
  - Lightvela: `b5b3493f703c` backup daily 06:00; `c1d8da8a6edb` 9router health every 360m; `356296eb03c2` 9router sync meta daily.
  - zb-vela: `d4165674ae2a` yt OAuth yearly; `2155713032f4` Qwen GPU monitor every 5m; `1adc879fe5b3` final VPS backup 15 Dec 02:00 (completed); `c6767abe03f9` Kaggle TPU check (completed). Active 2 / defined 4.
- Cron di atas = snapshot 14 Des 2026. Live 29 Des 2026: lightvela 6 aktif, zb-vela 3 aktif, Mac 27 entri (1 aktif / 26 paused). Verifikasi: `ssh agentuser@<device> 'hermes cron list'`.
- Bots/platforms enabled:
  - Lightvela: `a2a`, `lightclawbot`, `vela_im`.
  - zb-vela: `a2a`, `lightclawbot`, `telegram`, `vela_im`.
- Delegation: `max_iterations: 250` on both. Use `delegate_task` for bounded subagents; `hermes send` is delivery only, not orchestration.
- Do not add a peer/cron entry from a summary; verify live `hermes cron list` and A2A reachability first.

## Aturan perubahan

1. Manifest device: `config/devices/<device>.yaml` — satu sumber status device.
2. Keputusan arsitektur/kebijakan: `docs/DECISIONS.md` (append-only).
3. Registry ini hanya mengindex; detail teknis tetap di manifest + registry lain.
4. Device baru: tambahkan device yaml + baris di tabel + keputusan di DECISIONS.
5. Perubahan tanpa bukti probe = status `unverified`, bukan `active`.

## Catatan 29 Des 2026 (ketidaksesuaian manifest)

- `config/devices/mac.yaml` masih berisi `hostname: zhalls-macbook-pro` dan
  `address: 100.120.57.37`, padahal device sekarang `macbook-pro-zhall` /
  `100.100.97.63` (reinstall 23 Des 2026 — lihat
  `docs/reports/MAC-POST-REINSTALL-2026-12-23.md`). Registry ini menulis kondisi
  nyata; manifest perlu diperbarui pemiliknya (di luar cakupan reconciliasi ini).
- `config/devices/zb-vela.yaml` (15 Des) dan `lightvela.yaml` (14 Des) masih memakai
  angka cron lama; live diukur di atas.

## Riwayat sinkron

| Tanggal | Peristiwa |
|---|---|
| 2026-12-14 | SSOT diresmikan (D-2026-1214-09); zb-vela ditetapkan host utama + hub; repo lokal non-SSOT dihapus (D-2026-1214-10) |
| 2026-12-14 | D-2026-1214-11: peran final — Lightvela host produksi 24/7; zb-vela hub SSOT/config/agents |
| 2026-12-29 | Registry disinkronkan: Mac = `macbook-pro-zhall` `100.100.97.63` (reinstall 23 Des; `zhalls-macbook-pro` `100.120.57.37` offline); A2A `:9900` Mac tidak listening; cron live: Mac 27 entri (1 aktif/26 paused), zb-vela 3 aktif, lightvela 6 aktif |
