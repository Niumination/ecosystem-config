# DSH status and storage decision (2026-12-13)

- **Status:** Read-only assessment. No DSH start/stop, no DNS/tunnel change, no disk cleanup, no backup restore.
- **Time:** 2026-12-13 ~12:57 WIB (`2026-12-13T05:57Z`).
- **Owner note:** `dsh.niumination.id` is still used. The DSH service is being shut down because VPS storage is insufficient.
- **Owner decisions (2026-12-13):** no maintenance page; storage pressure is on **zb-vela** (3.0G/94%); `dsh.abstract.biz.id` = active DSH on zb-vela; `dsh.niumination.id` = DSH intended for Cloudbaik but currently stale/no listener; all DSH will be unified on the rebuilt zb-vela after the owner deletes/recreates the host configuration.

## 1. Current DSH state

- **DSH service on zb-vela:** active and enabled.
  - Unit: `deepseek-harness.service` (`enabled`/`active`), started 2026-11-21 23:17:40 CST.
  - Main PID: `4149318`; Node `/opt/lightvela/dsh/current/...` v0.2.0-rc.2-5318d25915f9-f546bf63.
  - Listen: `127.0.0.1:3080`; command includes `--trusted-host dsh.abstract.biz.id`.
  - Public `dsh.abstract.biz.id/` → **401** (token-gated), so this instance is alive.
  - This is **not an orphan/unmanaged process**; it is under systemd. The earlier "no systemd unit / orphan" note is stale.
- **`dsh.niumination.id`:** public **502**. This is not served by the zb-vela DSH process; it is a stale Cloudflare Tunnel route on Cloudbaik.
  - **Doc drift:** `docs/ECOSYSTEM-STATUS.md` lines 16/47/60 still say `dsh.niumination.id` is active (401 without token) on a separate new VPS. Current probe is 502 and there is no DSH on Cloudbaik; the machine wins. Treat that document as stale until the new VPS/DNS is confirmed.
  - Cloudbaik `cloudflared` PID `149430`, started 2026-12-13 00:30:57, loaded the **old** config with `dsh.niumination.id → 127.0.0.1:3080` and `judol.niumination.id → 127.0.0.1:8080`.
  - `/etc/cloudflared/config.yml` on disk is clean (no `dsh`/`judol`), but the running process still has the old in-memory config. A reload/restart is required to drop those routes; editing the file alone is not enough.
  - No DSH process/listener on Cloudbaik (`:3080`/`:8000` not listening).
  - No DSH systemd unit on Cloudbaik; no `/opt/lightvela`, no node24. A restore there is a full reinstall, not an untar.
- **`judol.niumination.id`:** also 502; same stale route. Retired per project catalog, but no evidence of client use.

## 2. Storage / disk

- **zb-vela:** `/dev/vda2` 50G, 45G used, **3.0G free (94%)**. Inodes 22% used.
  - `/home/agentuser` 16G; `/tmp` 2.6G; `/var` 6.1G; `/opt` 1.3G.
  - DSH data/runtime: `/home/agentuser/.dsh` 124M + `/home/agentuser/Documents/deepseek-harness` 611M + `/opt/lightvela/dsh` 499M ≈ 1.23G total.
  - Stopping DSH will not materially fix 3.0G free. The larger pressure is `/tmp`, `.openmausbot-ombnew` 6.1G, `.hermes-prewarm-*` 2.3G, `.hermes` 2.0G, `.local` 1.4G, etc.
- **Cloudbaik:** `/dev/vda1` 19G, 18G used, **542M free (98%)**. Inodes 11% used.
  - `/root` 2.9G, `/opt` 3.6G (`android-sdk` 3.1G), `/home` 3.8G (`Niumination-VpsBaik` 3.8G), `/usr` 4.8G, `/var` 698M, `/tmp` 103M.
  - No DSH process here. Shutting down DSH on zb-vela does not free Cloudbaik space.
- No cleanup was performed. No file was deleted.

## 3. DSH backup / restore reality

- Mac backup:
  - `dsh-niumination-id-main-20261204-164133.tar.gz` — 791,866 B, SHA-256 `fb5548320358f50aeb3a1d815e3078154a6986be322f4579d6aa40d5c3889062`, gzip OK, 207 entries.
  - `dsh-niumination-id-secrets-20261204-164133.tar.gz` — 1,361 B, SHA-256 `d7320c216c8d1e2c292b38b743d7794bdd221554bdba28c0e0b78ba03a7eeaed`, gzip OK, 7 entries.
  - `REINSTALL.md` expects node24 v24.11.0, `/opt/lightvela/dsh`, npm/pnpm install, systemd `deepseek-harness.service`, `/home/agentuser/.dsh`, `/home/agentuser/dsh.niumination.id`, and a cloudflared route.
  - Backup has **no `node_modules`**; restore needs runtime/install. Not restore-tested; per rule #7 a backup is not valid until a restore test is done.

## 4. Decision (owner, 2026-12-13)

- **No maintenance page** for `dsh.niumination.id`. Keep the current 502 until the new instance/route is ready.
- **Storage pressure is on zb-vela** (3.0G/94%), not Cloudbaik. Do not stop zb-vela DSH to fix disk; DSH data/runtime is ~1.23G, not the main consumer.
- **Mapping:** `dsh.abstract.biz.id` = active zb-vela DSH; `dsh.niumination.id` = Cloudbaik address, currently stale route to dead `:3080`.
- **All DSH will be unified** in the new ecosystem/VPS. The target identity/access is still `UNCHECKED`.
- **Do not stop/start/restart zb-vela DSH**, do not change DNS/route, do not clean/restore, without gas and backup/rollback.
- **Do not delete old data/routes** until the new instance is verified and old traffic is drained.

## 5. Migration path (proposed)

1. Intake target: new VPS identity/access, OS/disk/node24, final hostname, tunnel/route ownership.
2. Inventory/backup zb-vela DSH: systemd unit metadata (redacted), `/home/agentuser/.dsh` 124M, `/home/agentuser/Documents/deepseek-harness` 611M, `/opt/lightvela/dsh` 499M metadata/code; verify checksums.
3. Freeze/drain only after backup and window: stop service, preserve data; keep old host for rollback.
4. Restore to target: install runtime, restore data/workspace/plugins, configure unit, start locally, verify health.
5. Cutover: point final `dsh` hostname to new tunnel/origin; keep old route/rollback; verify `401 → token → 303 → 200`, profiles/plugins/sessions/workspaces.
6. Retire old only after sign-off: remove stale Cloudflare route, stop zb-vela DSH, cleanup with ownership check; no unique-data deletion without proof.
7. Document final target/hostname/date in `docs/ECOSYSTEM-STATUS.md` and decisions.

## 6. Unknowns / needed inputs

- New VPS identity/access, final hostname, tunnel/route ownership, disk/runtime.
- Whether to use the Mac Cloudbaik backup at all, or migrate only active zb-vela data; reconcile differences.
- Client traffic/dependency on each `dsh` hostname.
- Exact plugin/profile/session/workspace inventory and size after compression.
- Whether zb-vela decommission 17 Dec constrains the window.

## 7. Evidence commands (abridged)

- `systemctl is-active/is-enabled deepseek-harness`; `systemctl show -p MainPID ...` on zb-vela.
- `ss -ltnp | grep -E ':(3080|8000)\b'` on zb-vela/Cloudbaik.
- `curl -I https://dsh.niumination.id/` → 502; `curl -I https://dsh.abstract.biz.id/` → 401.
- `journalctl -u cloudflared` on Cloudbaik: 00:30:59 “Updated to new configuration” with `dsh`/`judol`; later `connection refused` to `:3080`/`:8080`.
- `df -h /`, `df -i /`, `du -x -h -d 1` on zb-vela/Cloudbaik.
- `gzip -t`/`tar -tzf` on Mac DSH tarballs; SHA-256.

## 8. Next actions / gates

- Owner: confirm rebuild scope/data retention, backup target, final DSH hostname(s), and maintenance window on zb-vela.
- Agent: prepare zb-vela DSH backup/manifest (no stop), full rebuild bundle manifest, dry-run restore plan, and cutover checklist.
- Do not stop `deepseek-harness`, delete configuration, or change DNS/route until backup + target + rollback are ready.