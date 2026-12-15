# UP-ECO-MULTIDEVICE-2026-12-15

Handoff/upgrade ID: UE-2026-12-15
Created: 2026-12-15 (WIB)
Status: implemented, read-only, tested `--devices-only`

## Goal

`up-eco` v5.2 adds a device check so one command can inspect the whole single ecosystem without touching remote services.

## Usage

```bash
cd ~/Desktop/Niumination
bash scripts/up-eco.sh --devices-only
bash scripts/up-eco.sh --devices          # add device check before normal phases
```

- `--devices-only`: exit `0` all checkable OK, `1` drift, `2` unreachable.
- `--devices`: add the device section, continue normal up-eco phases.
- No remote writes, no commits, no upgrades.

## Source of truth

`config/nodes/*.yaml` — not a hardcoded device list. Device id/address/role/lastApplied come from the manifest.

## Checks per device

- SSH/Tailscale reachability via `agentuser@<host>` (or local for Mac).
- Disk, uptime.
- `cloudflared` service: system unit or user unit.
- Hermes version and active cron count.
- Docker container count (when available).
- Repo path: dirty count, HEAD, `origin/main`, behind count.
- Lightvela: six public routes must return 200.
- No repo / no access: `UNCHECKED`, not silently OK.

## Baseline 2026-12-15

- `mac-zhalls`: reachable, repo clean after commit; dirty was only the uncommitted up-eco/skill work at test time.
- `lightvela`: reachable, cloudflared `user-active`, Hermes v0.21.5, 3 active cron, Docker 2, repo clean, 6/6 public routes 200.
- `zb-vela`: reachable, cloudflared active, Hermes v0.21.5, 2 active cron, Docker 2, repo clean.
- `cloudbaik`: reachable, cloudflared active, no repo — `UNCHECKED` (expected, not drift).

## Notes

- `zb-vela` reports 2 active cron jobs, not 3. The previous “3/3” is not reproduced by `hermes cron list`; treat the current output as authoritative and investigate any missing job separately.
- `dsh` remains absent because `config/devices/dsh.yaml` has no verified address/access.
- `up-eco` does not upgrade, restart, or pull remote devices.