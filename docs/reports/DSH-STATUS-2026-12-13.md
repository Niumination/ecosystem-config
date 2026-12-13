# DSH status and storage decision (2026-12-13)

- **Status:** Read-only assessment. No DSH start/stop, no DNS/tunnel change, no disk cleanup, no backup restore.
- **Time:** 2026-12-13 ~12:57 WIB (`2026-12-13T05:57Z`).
- **Owner note:** `dsh.niumination.id` is still used. The DSH service is being shut down because VPS storage is insufficient.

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
  - DSH storage itself is small: `/home/agentuser/.dsh` 124M + `/opt/lightvela/dsh` 499M ≈ 623M.
  - Stopping DSH will not materially fix 3.0G free. The larger pressure is `/tmp`, `.openmausbot-ombnew` 6.1G, `.hermes-prewarm-*` 2.3G, `.hermes` 2.0G, `.local` 1.4G, `Documents/deepseek-harness` 611M, etc.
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

## 4. Decision

- **Do not remove `dsh.niumination.id` DNS or route now.** The address is still used. Removing it would convert a known 502 into a 404 and break the address.
- **Do not start/stop/restart DSH yet.** The stop appears intentional/in-progress; the current zb-vela instance is still active. Stopping it is not a safe response to Cloudbaik disk pressure.
- **Do not edit Cloudbaik `config.yml` and assume it fixes 502.** The running cloudflared process still has the old route. Any route change needs a reload/restart, which briefly affects all Cloudflare routes on tunnel `4f016243…`.
- **No cleanup/restore/decommission actioned.**

## 5. Options (conditional, need owner decision)

1. **Maintenance response on `dsh.niumination.id`**
   - Put a small static maintenance page behind the existing Cloudflare route on Cloudbaik, then restart cloudflared.
   - Pros: clients get a clear “service down / storage” message instead of raw 502.
   - Cons: touches all Cloudflare routes briefly; needs a small persistent HTTP origin or a status endpoint; rollback = restore old config/restart. Not done without approval.
2. **Keep 502/503 until restore**
   - Simplest, no new service. Downside: raw error, no clear message.
3. **Restore DSH on zb-vela / new VPS**
   - If `dsh.niumination.id` is meant to point to zb-vela, add/repoint the tunnel route and verify `401` → token → `303` → `200`. If it is a separate VPS, that host is still `UNCHECKED`; do not assume.
   - Restore requires full runtime install from `REINSTALL.md`, not just extracting the Mac tar.
4. **Free storage safely**
   - Identify ownership before deleting. Candidate temp/build/cache spaces: zb-vela `/tmp/zb-final-20261211-130657.tar.gz.part-00/01` (~1.57G total), `/tmp/omb-consol` 450M, `/tmp/gc` 86M, `/tmp/nine-stage` 39M; Cloudbaik `/opt/android-sdk` 3.1G, `/root/.rustup` 1.8G, `/home/ubuntu/Niumination-VpsBaik` 3.8G.
   - These are **candidates only**; no deletion without owner approval and confirmation they are not active/unique data.

## 6. What would settle the remaining unknowns

- Confirm with owner: is the stop on zb-vela or Cloudbaik, and is it approved/in progress?
- Confirm whether `dsh.niumination.id` must point to zb-vela, a separate `dsh-vps`, or stay on Cloudbaik.
- Confirm client dependence on `dsh.niumination.id` / `judol.niumination.id`.
- Full `du` attribution on Cloudbaik for `/opt`, `/root`, `/home`, `/usr`; safe reclaim estimate.
- Restore test of the Mac DSH backup on an isolated target, including node24/npm/pnpm/systemd and a route check.

## 7. Evidence commands (abridged)

- `systemctl is-active/is-enabled deepseek-harness`; `systemctl show -p MainPID ...` on zb-vela.
- `ss -ltnp | grep -E ':(3080|8000)\b'` on zb-vela/Cloudbaik.
- `curl -I https://dsh.niumination.id/` → 502; `curl -I https://dsh.abstract.biz.id/` → 401.
- `journalctl -u cloudflared` on Cloudbaik: 00:30:59 “Updated to new configuration” with `dsh`/`judol`; later `connection refused` to `:3080`/`:8080`.
- `df -h /`, `df -i /`, `du -x -h -d 1` on zb-vela/Cloudbaik.
- `gzip -t`/`tar -tzf` on Mac DSH tarballs; SHA-256.

## 8. Next actions / gates

- Owner decision: maintenance page vs keep error vs restore vs storage cleanup.
- If route maintenance is approved: backup config, validate, restart cloudflared, probe all hostnames, verify rollback config.
- If restore is approved: isolated target, runtime install, restore data/secrets, systemd, route, functional test; do not switch DNS until verified.
- If cleanup is approved: ownership check + safe temp/cache list + deletion log; never delete unique/active data.