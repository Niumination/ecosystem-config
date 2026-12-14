# Drift Report — Lightvela (2026-12-14)

Read-only. No live Lightvela service changed.
Basis: `535c5db` inventory + Lightvela pull to `3a12aa7` + Lightvela cross-check of T2 `17f9103`.

## Summary

| Area | SSOT | Live / cross-check | Status |
|---|---|---|---|
| Repo sync | `origin/main` `3a12aa7` | Lightvela clean at `3a12aa7` | ✅ |
| Validator | 5 devices, 18 services, 9 domains, 1 backups | same | ✅ |
| T2 service ports | agroclimate 7444/7455; dash 8080; mata 8787; OMB 8799; 9router 20128; SatuData 5433 | all six match | ✅ |
| Device role | Lightvela = production host 24/7 (D-01/D-11) | `config/devices/lightvela.yaml` `primary-host` | ✅ |
| Registry | zb-vela = hub SSOT/config/agents (D-11) | registry row/history updated | ✅ |
| NodeManifest v1 | only `zb-vela` manifest exists | no Lightvela manifest | ⚠️ coverage gap, not blocking |

## T2 cross-check

| Config file | Port(s) | Lightvela live | Result |
|---|---:|---|---|
| `agroclimate.yaml` | 7444 / 7455 | both listening | ✅ |
| `lightvela-dash.yaml` | 8080 | listening | ✅ |
| `mata-web.yaml` | 8787 | listening | ✅ |
| `omb-lightvela.yaml` | 8799 | container `omb`, net=host | ✅ |
| `9router-lightvela.yaml` | 20128 | `nine-router.service` | ✅ |
| `satudata-db.yaml` | 5433 | Docker `satudata-db` | ✅ |

No numeric mismatch found. Lightvela confirmed all six.

## Drift / notes

1. **NodeManifest v1 coverage gap** — only `config/nodes/zb-vela.yaml` exists; Lightvela has no `config/nodes/lightvela.yaml`. The device manifest (`config/devices/lightvela.yaml`) is current and authoritative for this report. Not blocking unless you require a NodeManifest for every device.
2. **Duplicate cloudflared units** — `cloudflared.service` and `cloudflared-tunnel.service` both run with the same tunnel config; metrics `20241`/`20242`. Safe but redundant. Cleanup requires explicit gas and one change; not done here.
3. **Platform SDK units** — `lightvela-hermes-host-*` and `lightvela-loopback-*` are platform-owned; do not touch. Excluded from service configs by design.
4. **MATA loop** — `mata-loop.service` is a supporting process for `mata-web`, not a separate service. Recorded in `mata-web.yaml`.
5. **Hermes gateway** — `hermes-gateway.service` is the Hermes runtime/A2A entry; not represented as a separate `config/services/*.yaml`. This is a coverage note, not a live failure.

## Next

- Decide whether Lightvela needs a NodeManifest v1 or whether device manifest is sufficient.
- Optional cleanup of duplicate `cloudflared` units — requires gas, later, one change.
- No live changes from this report.