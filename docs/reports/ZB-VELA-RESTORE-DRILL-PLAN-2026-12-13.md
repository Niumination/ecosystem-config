# zb-vela rebuild backup — restore drill plan (2026-12-13)

- **Status:** plan only. Bundle is being created on Mac; no restore yet.
- **Source bundle:** `~/Migration/zb-vela-rebuild-2026-12-13/zb-vela-rebuild-critical-2026-12-13.tar.zst.gpg`
- **Working restore area:** `/tmp/zb-vela-restore-2026-12-13` (delete after drill; it is not the final destination).

## Preconditions

- `backup.sh` exits 0.
- SHA-256/size recorded in `zb-vela-rebuild-critical-2026-12-13.sha256`.
- Archive listing is non-empty and contains key paths.

## Drill steps

1. **Decrypt/verify**
   ```bash
   cd "/Users/zaryu/Migration/zb-vela-rebuild-2026-12-13"
   sha256sum -c zb-vela-rebuild-critical-2026-12-13.sha256
   gpg --batch --decrypt zb-vela-rebuild-critical-2026-12-13.tar.zst.gpg \
     | tar --zstd -tf - > /tmp/zb-vela-restore-list.txt
   test -s /tmp/zb-vela-restore-list.txt
   ```
2. **Extract to temp**
   ```bash
   rm -rf /tmp/zb-vela-restore-2026-12-13
   mkdir -p /tmp/zb-vela-restore-2026-12-13
   gpg --batch --decrypt zb-vela-rebuild-critical-2026-12-13.tar.zst.gpg \
     | tar --zstd -xf - -C /tmp/zb-vela-restore-2026-12-13
   ```
3. **Key-path checks**
   - `etc/systemd/system/cloudflared.service`
   - `etc/cloudflared/config.yml`
   - `etc/cloudflared/token`
   - `home/agentuser/.hermes/config.yaml`
   - `home/agentuser/.hermes/.env`
   - `home/agentuser/.9router`
   - `home/agentuser/niudrive`
   - `home/agentuser/.dsh`
   - `home/agentuser/Documents/deepseek-harness`
   - `opt/lightvela/dsh`
   - `tmp/zb-vela-dumps/9drive.sql.gz`
4. **DB restore drill**
   - Create a throwaway MariaDB database `9drive_restore_test`.
   - Restore `9drive.sql.gz` into it with a compatible client.
   - Compare table count (expect 19) and key row counts against the source/known baseline: 29 users, 9 connected accounts, 54.272 files, 10.481 folders, 9 storage accounts, 64.224 upload sessions, 2 API keys (before test uploads).
   - Do not restore into production `9drive` or any live app DB.
5. **Config sanity**
   - Check YAML/JSON syntax for key configs (if validators available).
   - Compare file hashes for a small set of config files against the source manifest/live values, if hashes are recorded.
6. **Cleanup**
   - Remove `/tmp/zb-vela-restore-2026-12-13` after the drill.
   - Record pass/fail, what was restored, and any assumptions.

## Success criteria

- SHA and listing pass.
- All key paths extract.
- `9drive_restore_test` has 19 tables and expected key counts.
- No writes to production services/data.