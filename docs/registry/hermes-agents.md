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
| 1 | **zb-vela** | `100.77.18.39` | hub SSOT/config/agents + DB + OMB canonical + DSH | default, developer, researcher, writer | 2 aktif / 4 defined; A2A peer `lightvela`; bots: a2a, lightclawbot, telegram, vela_im | 🟢 active |
| 2 | **Mac zhalls** (`zhalls-macbook-pro`) | `100.120.57.37` | mitigasi/staging (bukan target 24/7, D-2026-1212-03) | default + developer/research/writer | A2A peer `cloud` (Lightvela); Telegram channel overrides; 27 job entries in `jobs.json` (verify enabled/active); profiles developer/research/writer; Tailscale active again; remote probes re-run | 🟢 active |
| 3 | **lightvela** | `100.65.20.34` | host produksi 24/7 (D-2026-1214-01; inventaris penuh 14 Des) | default (hermes-gateway.service) | 3/3 cron; A2A peers `mac`, `zb-vela`; bots: a2a, lightclawbot, vela_im | 🟢 active |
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

## Riwayat sinkron

| Tanggal | Peristiwa |
|---|---|
| 2026-12-14 | SSOT diresmikan (D-2026-1214-09); zb-vela ditetapkan host utama + hub; repo lokal non-SSOT dihapus (D-2026-1214-10) |
| 2026-12-14 | D-2026-1214-11: peran final — Lightvela host produksi 24/7; zb-vela hub SSOT/config/agents |
