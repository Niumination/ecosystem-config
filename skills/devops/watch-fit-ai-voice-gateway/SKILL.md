---
name: watch-fit-ai-voice-gateway
description: "Use for watch-fit-ai voice gateway deploy, devices, TTS."
version: 0.1.0
author: Afrizal Munthe, Hermes Agent
license: MIT
platforms: [linux]
---

# watch-fit-ai Voice Gateway (zb-vela)

## When to Use

- Pulling/rebuilding/deploying the voice gateway for the Huawei Watch Fit 5 voice workflow
- Registering a new Android device, debugging 401/422/500 on `/ask-audio`
- Wiring the gateway to OMB instead of the dead OpenCode agent

Repo `Niumination/watch-fit-ai`, local clone `~/zb/voice-gateway`. Public domain `https://voice.abstract.biz.id` → Cloudflare tunnel `zb-vela` → `127.0.0.1:8091`. Container name `gateway-gateway-1` (NOT `voice-gateway-gateway-1`). Docker needs `sg docker -c ...` in the Hermes session.

## Deploy / update loop

```bash
cd ~/zb/voice-gateway && git pull origin main
# RE-APPLY local override after EVERY pull (upstream still has expose:8080):
#   docker-compose.yml: expose: ["8080"]  ->  ports: ["127.0.0.1:8091:8080"]
cd gateway && sg docker -c 'docker compose build gateway'
sg docker -c 'docker compose up -d --force-recreate gateway'   # gateway only, NEVER caddy
```
Verify: `curl -s https://voice.abstract.biz.id/health` → `{"ok":true}`; `bash tools/run_selftest.sh` → 5/5 PASS.

Aliases `/health` and base image `python:3.11-slim` are now upstream as of commit `c0685fb` — do not re-add manually. The port-8091 override is NOT upstream and must be re-applied after every pull.

## Gotchas (cost real debugging time)

1. **Local edits conflict with `git pull`**: before pulling, save `git diff` of `main.py`/`docker-compose.yml`, `git checkout --` them, pull, then re-apply only the port override. Do not `git checkout` blindly — back up `gateway/.env` first (production credentials live there, mode 600).
2. **Container env change needs recreate**: editing `.env` (`DEVICE_TOKENS`, `TTS_BACKEND`) requires `docker compose up -d --force-recreate gateway`; a plain `restart` does not re-read `env_file`.
3. **`POST /ask-audio` without body → 422**: that is the EXPECTED healthy signal (route alive), not an error. With a real WAV + valid device → 200 + `audio/wav` starting with `RIFF`. A 500 in the log is a real failure — always read `docker logs --tail N gateway-gateway-1`.
4. **Device auth**: `DEVICE_TOKENS` in `gateway/.env` is comma-separated `id:secret`. New HP device IDs are random (`and-5ddb4c9f`, `and-78ed6a33`) but share the SAME 64-hex secret as the seeded `and-zbvela-4277`. Append `,<id>:<secret>` without printing the secret. Verify with `docker exec gateway-gateway-1 python3 -c "from app import auth; print(sorted(auth.DEVICES.keys()))"`.
5. **TTS piper**: `models/` is root-owned — `tools/fetch-piper-model.sh` fails with Permission denied; download with `sudo -n curl -fL -o models/id_ID-news.onnx <huggingface rhasspy/piper-voices id/id_ID/news_tts/medium url>` (+ `.json`). `piper-phonemize~=1.1.0` has NO Linux cp312 wheel → image must be `python:3.11-slim`. Good output: WAV >50 KB, e.g. 63 KB / ~2 s; fallback tone is only ~11 KB / 0.5 s. No `nada pengganti` warning in logs = piper real.
6. **OpenCode agent is dead** (why OMB replaced it): `OPENCODE_URL=http://127.0.0.1:4096` does not exist; OpenCode actually listens at `127.0.0.1:49374` on the HOST (unreachable from the container) and its skill-review credits are exhausted (`Insufficient balance`). With `opencode` as default, `/ask-audio` returns 200 but `x-transcript-out: Maaf, agent tidak menjawab.` — never accept that as a real answer.
7. **OMB integration is LIVE** — default agent is `omb` (`OmbAgent`, `gateway/app/adapters/omb.py`, upstream). Env in `gateway/.env`: `OMB_BRIDGE_URL=http://172.18.0.1:8801`, `OMB_WEBHOOK_ID=wh_knBDiZz4DGRydSZi` (reused humanoid webhook), `OMB_WEBHOOK_TOKEN` from `OMB_WEBHOOK_BEARER` in `~/zb/omb-new/relay-bridge.env`. `DEFAULT_AGENT=omb` in `.env` overrides `agents.json` — changing the config default alone does nothing. Real answer proof: `x-transcript-out` is a sentence from the bot, WAV >50 KB. See `omb-operations` + its `references/webhook-bridge-contract.md` for the contract and the two container-reachability blockers.
8. Cloudflare challenges `python-urllib` UA with 403; use curl or a browser-like User-Agent for HTTPS tests.

## OMB snapshot (24 Nov 2026)

`ombnew.service` active 5 days, v0.1.130 (update to 0.1.173 deferred), localhost :8799 + `zbmaus.abstract.biz.id` 200, 9Router :20128 200, 7 bots, 14 routines (12 enabled), relay bridge active. Only persistent error: non-fatal skill-review OpenCode insufficient-balance.
