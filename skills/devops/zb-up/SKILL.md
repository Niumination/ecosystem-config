---
name: zb-up
description: Use when user says zb-up. VPS ecosystem status report (read-only).
version: 1.0.0
author: Hermes ZB
license: MIT
metadata:
  hermes:
    tags: [VPS, zb-vela, ecosystem, health-check, auto-fix]
    related_skills: [vps-remote-access]
---

# zb-up: VPS zb-vela Ecosystem Health Check & Auto-Fix

## Trigger

- `zb-up` → **status report only** (read-only, no changes).

## Services & Endpoints

| Service | Port | Check | Start command | Public URL |
|---|---|---|---|---|
| Hermes Gateway | 8765 | `curl 127.0.0.1:8765` | `systemctl --user restart hermes-gateway` | https://zb-vela.tailec8707.ts.net |
| OMB (OpenMausBot) | 8799 | `curl 127.0.0.1:8799/api/health` | `systemctl --user restart ombnew` | https://zbmaus.abstract.biz.id |
| 9Router | 20128 | `curl 127.0.0.1:20128/v1/models` | `systemctl --user restart 9router` | (internal) |
| PiPatung | 3100 | `curl 127.0.0.1:3100/` | `cd ~/zb/pi-patung && node server.js` (background) | https://pipatung.abstract.biz.id |
| A2A inbound | 9900 | `curl 127.0.0.1:9900/.well-known/agent-card.json` | (part of gateway) | (tailnet only) |

## Procedure: zb-up (status only)

1. Run health checks for all services above.
2. Check A2A peer LightVela: `curl -s http://100.65.20.34:9900/.well-known/agent-card.json` (tailnet).
3. Report in table format (Indonesian), include: service, port, status (✅/❌), public URL.
4. List any issues found.
5. Do NOT make changes.

## Procedure: zb-up (status only)

This skill is READ-ONLY. It does NOT restart any service.
If a service is down, report it and suggest the manual restart command.
Do NOT execute restarts from within the gateway session.

## Note

This script is READ-ONLY. It does not restart any service.
Restart commands must be run manually from a separate shell.
