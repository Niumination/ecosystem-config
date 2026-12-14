# HERMES-TWO-NODE-MAP-2026-12-14

Probe: 2026-12-14 ~22:20 CST, read-only on Lightvela and zb-vela.
Scope: per-device Hermes characteristics, A2A peers, cron, profiles/bots, and SSOT mapping.
No tokens or secrets are recorded here. Live config was not modified by this report.

## Verified facts

### Lightvela — production host 24/7

- Hermes: v0.21.5 (2026.9.24), Python 3.11.16.
- Gateway: active, `127.0.0.1:9119` internal, `100.65.20.34:9900` A2A (tailnet).
- Profiles: none separate; gateway uses `default`.
- Cron: 3/3 active:
  - `b5b3493f703c` Backup Harian LightVela → GitHub, daily 06:00.
  - `c1d8da8a6edb` 9router Health-Check Model Gratis, every 360m.
  - `356296eb03c2` 9router Sync Model Meta, daily.
- A2A peers: `mac` (`100.120.57.37:9900`), `zb-vela` (`100.77.18.39:9900`).
- Enabled platforms/bots: `a2a`, `lightclawbot`, `vela_im`. Telegram not enabled in this Hermes config.
- Model: provider `custom`, base URL `https://token.lightvela.ai/v1`, default `auto`; aliases include `9router`, `free-chain`, `agnes`.
- Delegation: `max_iterations: 250`.
- Disk/uptime: 13G free / 73%; 52 days.
- Cron/alert timers: agroclimate alerts enabled (next ~5m/30m); `satudata-pgdump.timer` next 15 Dec 07:30.
- S3/S4: `hermes-gateway-lightvela.yaml` added and manifest refreshed.

### zb-vela — SSOT hub / fallback

- Hermes: v0.21.5 (2026.9.24), Python 3.11.17.
- Gateway: active, `127.0.0.1:9119` internal, `100.77.18.39:9900` A2A (tailnet).
- Profiles: `default`, `developer`, `researcher`, `writer`.
- Cron: 3/3 active:
  - `d4165674ae2a` Cek Kesehatan OAuth YouTube & Ekosistem, yearly 00:00 on 1 Jan.
  - `2155713032f4` Pantau Qwen3.8-27B GPU Kaggle, every 5m.
  - `1adc879fe5b3` FINAL BACKUP VPS 15 Des, 15 Dec 02:00 (one-shot).
- A2A peer: `lightvela` (`100.65.20.34:9900`).
- Enabled platforms/bots: `a2a`, `lightclawbot`, `telegram`, `vela_im`. Telegram home channel is `2077300493` (`Afrizal Munthe`).
- Model: provider `ninerouter`, default `free-chain`.
- Delegation: `max_iterations: 250`.
- Disk/uptime: 7.7G free / 84%; 58 days.
- Failed units: none. `niudrive-backup` disabled by decision; `zb-backup-full`/`zb-backup` repaired and scheduled (full backup 20 Dec 02:30).
- Repo: report says pulled to `04813b2`; independent probe pending.

## A2A communication

- Protocol: Hermes A2A on `:9900`, Tailscale-only, bearer tokens per device vault.
- Matrix:
  - Lightvela → Mac, zb-vela.
  - zb-vela → Lightvela.
  - Mac → cloud (`100.65.20.34:9900`, key `cloud`).
- No token values in this report or SSOT.
- `hermes send` is delivery, not orchestration. Use `delegate_task` for bounded subagents; cron remains local scheduler.

## Orchestration / bots

- One owner per cron/A2A schedule; do not duplicate timers.
- Lightvela and zb-vela each have 3 active cron jobs; no duplicate schedule observed.
- Subagent profiles exist only on zb-vela; Lightvela has no separate profiles.
- Enabled bots differ: zb-vela includes Telegram; Lightvela does not.

## SSOT mapping

- `config/services/hermes-gateway-lightvela.yaml` — Lightvela gateway.
- `config/services/hermes-gateway-zb-vela.yaml` — zb-vela gateway (new in this handoff).
- `config/devices/lightvela.yaml` / `config/devices/zb-vela.yaml` — device status and Hermes profile/cron/A2A metadata.
- `config/nodes/lightvela.yaml` / `config/nodes/zb-vela.yaml` — node manifest and last applied commit.
- `docs/registry/hermes-agents.md` — agent registry + A2A/orchestration matrix.
- `docs/DECISIONS.md` — `D-2026-1214-12` for the per-device Hermes/A2A policy.

## Remaining work

- Z3: add/validate NodeManifests for `mac`, `dsh`, `cloudbaik`.
- S1: decide backup scope; SatuData raw dump must not be pushed to the public repo. Keep local mode 700, GPG-encrypt if remote, or offline only.
- R1: cloudflared upgrade later, one change per session.
- qwen36 queue and ombrelay A/B remain separate decisions.
- Mac A2A peer is `cloud` (Lightvela); zb-vela has no Mac peer; verify before adding either.