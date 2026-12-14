# zb-vela rebuild backup — critical bundle (2026-12-13)

- **Status:** restore drill lulus dengan penjelasan. `9drive_restore_test`: 19 tabel. Selisih baris terhadap `mysql-prod-final-20261212.sql.gz` semua cocok dengan baris yang dibuat setelah max timestamp DB final (`audit_logs +3308`, `files +2514`, `folder_drive_mappings +719`, `folders +794`, `upload_sessions +4468`, `user_sessions +2`); tabel lain 0. DB sementara dan file drill sudah dihapus. Arsip final tetap SHA `e0b7bc4b20c84fde4789fcf0593875135181c59f54118067316e1ee97e0e24dd`.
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

## Restore drill result (2026-12-14)

- Imported `9drive.sql.gz` from the verified archive into `9drive_restore_test` with a temporary MySQL 8.4.0 instance.
- Table count: **19** (match).
- Key counts: `users` 29, `connected_accounts` 9, `storage_accounts` 9, `api_keys` 2.
- Full row-count diff vs `mysql-prod-final-20261212.sql.gz`:

| table | diff | rows newer than final max |
|---|---:|---:|
| `audit_logs` | 3308 | 3308 |
| `files` | 2514 | 2514 |
| `folder_drive_mappings` | 719 | 719 |
| `folders` | 794 | 794 |
| `upload_sessions` | 4468 | 4468 |
| `user_sessions` | 2 | 2 |
| all other tables | 0 | 0 |

The archive is newer than the 12 Dec final dump (max timestamps 2026-12-12 17:35 vs 2026-12-11 05:16), so every row-count difference is explained by rows added after the older dump. No unexplained difference remains.

- Temporary databases `9drive_restore_test` and `9drive_1212_restore` were dropped; temporary MySQL data/dump files were removed. Only the final encrypted archive and reports remain.

## Background job results / cleanup

- `proc_8233` (successful bundle run): completed and produced the verified 1.075 GB archive.
- `proc_b24d22880997` (restart attempt): failed before completion because `--exclude` was placed after non-option tar arguments; GNU tar reported the excludes had no effect. This is fixed in `backup.sh` (excludes now before paths). That failed attempt did not replace the final archive.
- `proc_987c8d58d3e3` (first decrypt/list verification): failed because the GPG passphrase was not supplied at that moment. Later verification used `$HOME/.gnupg/vault-passphrase` and passed.
- The final archive contains some rebuildable caches/`releases` because it was produced by the old exclude ordering; that is acceptable for the current verified bundle. A future clean rerun uses the fixed script and should be smaller.