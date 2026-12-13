# zb-vela rebuild backup — critical bundle (2026-12-13)

- **Status:** bundle creation restarted after an interrupted session. No successful archive yet.
- **Source:** zb-vela `100.77.18.39` / host `agentuser`.
- **Target:** Mac `zhalls-macbook-pro`, `~/Migration/zb-vela-rebuild-2026-12-13/`.
- **Scope:** critical config/data for zb-vela rebuild. Not a full VM image; excludes rebuildable dependencies and large install caches.
- **Transport:** zb-vela is via DERP relay. Measured ~200 KB/s; a full 4.5 GB bundle would take hours. This critical bundle is smaller by design.

## Manifest

`manifest.json` lists included paths, sizes, categories, exclusions, encryption recipient, and status. Working files:

- `README.md` — scope and verification.
- `backup.sh` — creates `zb-vela-rebuild-critical-2026-12-13.tar.zst.gpg`, records SHA-256/size, decrypts and lists the archive, and checks key paths.
- `manifest.json` — inventory.

## Included

- `/etc/systemd/system`
- `/etc/cloudflared` (config/token)
- `/home/agentuser/.hermes` (excludes `hermes-agent/node_modules`, `hermes-agent/venv`)
- `/home/agentuser/.config` (includes user systemd units)
- `/home/agentuser/.ssh`
- `/home/agentuser/.9router`
- `/home/agentuser/niudrive` (excludes frontend/backend `node_modules`)
- `/home/agentuser/.dsh`
- `/home/agentuser/Documents/deepseek-harness`
- `/opt/lightvela/dsh` (excludes `releases`)
- `/tmp/zb-vela-dumps/9drive.sql.gz` (live-consistent dump of `9drive`; 19 tables; `gzip -t` OK).

## Excluded / deferred

- `/home/agentuser/.openmausbot-ombnew` — 6.1 GB OMB workspace; deferred.
- `/home/agentuser/.local` — 1.4 GB; deferred/caches.
- `/home/agentuser/.opencode` — 293 MB `node_modules`/`bin`; excluded.
- `/home/agentuser/.hermes/hermes-agent/node_modules`, `venv` — rebuildable dependencies.
- `/home/agentuser/niudrive/{frontend,backend}/node_modules` — rebuildable dependencies.
- `/opt/lightvela/dsh/releases` — 501 MB install archive; rebuildable/installer payload.
- `/home/agentuser/.hermes-core-*`, `.hermes-prewarm-*` — temporary caches.
- `/tmp` except the `9drive` dump; `/var/tmp`; `/var/lib/mysql` raw live DB.

## Verification gate

Do not call the backup complete until:

1. `backup.sh` exits 0.
2. SHA-256 and size are recorded.
3. `gpg --decrypt ... | tar --zstd -tf -` succeeds and is non-empty.
4. Key paths are present: `etc/systemd/system/cloudflared.service`, `etc/cloudflared/config.yml`, `etc/cloudflared/token`, `home/agentuser/.hermes/config.yaml`, `home/agentuser/.hermes/.env`, `home/agentuser/.9router`, `home/agentuser/niudrive`, `home/agentuser/.dsh`, `home/agentuser/Documents/deepseek-harness`, `opt/lightvela/dsh`, `tmp/zb-vela-dumps/9drive.sql.gz`.
5. A restore/dry-run of the `9drive` dump and a small config subset succeeds.

The previous full-scope attempt was stopped: DERP throughput ~200 KB/s would have made a 4.5 GB bundle take hours. Restore drill: `docs/reports/ZB-VELA-RESTORE-DRILL-PLAN-2026-12-13.md`.