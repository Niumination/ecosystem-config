# DSH unification to new ecosystem/VPS — plan (2026-12-13)

- **Status:** Plan/prep only. No DSH stop/start, no DNS/tunnel change, no restore, no cleanup, no backup copy yet.
- **Time:** 2026-12-13 ~13:10 WIB (`2026-12-13T06:10Z`).
- **Owner decisions:**
  1. No maintenance page for `dsh.niumination.id`.
  2. Storage pressure is on **zb-vela** (3.0G/94%); DSH exists on both zb-vela and Cloudbaik.
  3. `dsh.abstract.biz.id` = DSH on zb-vela; still running/active.
  4. `dsh.niumination.id` = DSH intended for Cloudbaik; currently 502 via stale Cloudflare route.
  5. All DSH will be unified in the new ecosystem/VPS.

## 1. Current mapping

| Address | Host/role | Current state |
|---|---|---|
| `dsh.abstract.biz.id` | zb-vela `100.77.18.39` | Active. `deepseek-harness.service` enabled/active since 2026-11-21, PID `4149318`, `127.0.0.1:3080`, `Restart=always`, user `agentuser`, `WorkingDirectory=/home/agentuser`, `--trusted-host dsh.abstract.biz.id`. Public 401 (token-gated). |
| `dsh.niumination.id` | Cloudbaik `103.30.146.23` | **Not running behind that route.** Cloudbaik has no DSH process/unit/listener on `:3080`/`:8000`, no `/opt/lightvela`, no node24. Cloudflare Tunnel process `149430` still has old route `dsh.niumination.id → 127.0.0.1:3080` and `judol → :8080`; disk config is clean. Public 502. |
| `judol.niumination.id` | Cloudbaik | Same stale route; retired per catalog; no client-use evidence. |

Important: the "DSH on Cloudbaik" is the intended address/route, but there is currently no DSH service/listener behind it. It is a stale tunnel route, not an active instance.

## 2. Data/runtime inventory on zb-vela

- `/home/agentuser/.dsh` — **124M**
  - `profiles/web` ~122M (profiles/plugins/config)
  - sessions, attachments, storages, cache, logs, channel-pack, our-free-model, openai-gateway
- `/home/agentuser/Documents/deepseek-harness` — **611M**
  - `default-workspace/superagent` ~293M
  - `default-workspace/harness` ~250M
  - `default-workspace/motion-studio` ~41M
  - `pypkgs`, `frontier-eval`, `kune-ya.com`, `.pnpm-home`, `.xdg-cache`
- `/opt/lightvela/dsh` — **499M**
  - runtime/code/current symlink; likely reinstallable, but version/patch must be pinned
- No `/home/agentuser/dsh.niumination.id` on zb-vela; that path is in the Cloudbaik `REINSTALL.md`, not the zb-vela data path.
- zb-vela disk: 50G/45G/**3.0G free (94%)**; inodes 22%. `/tmp` 2.6G, `/home/agentuser` 16G, `/var` 6.1G.
- `dsh.abstract.biz.id` public 401, confirming the service is alive/token-gated.

## 3. Cloudbaik / `dsh.niumination.id` reality

- Disk 19G/18G/**542M free (98%)**; inodes 11%.
- No DSH unit, no `/root/.dsh`, no `/opt/lightvela`, no node24. A restore there is a full reinstall, not an untar.
- Mac backup exists for `dsh.niumination.id` (Dec 4):
  - main 791,866 B, SHA `fb5548320358f50aeb3a1d815e3078154a6986be322f4579d6aa40d5c3889062`, 207 entries, no `node_modules`
  - secrets 1,361 B, SHA `d7320c216c8d1e2c292b38b743d7794bdd221554bdba28c0e0b78ba03a7eeaed`, 7 entries
  - `REINSTALL.md`: node24 v24.11.0, `/opt/lightvela/dsh`, npm/pnpm, systemd `deepseek-harness.service`, `/home/agentuser/.dsh`, `/home/agentuser/dsh.niumination.id`, cloudflared route.
  - **Not restore-tested.**
- This Mac backup is for the Cloudbaik address; it is **not** a backup of the active zb-vela instance.

## 4. Target and cutover principles

- Target: new ecosystem/VPS. Identity/access/hostname is **not recorded yet** (`UNCHECKED`).
- All DSH should converge on the new VPS. Decide the final hostname(s): keep `dsh.niumination.id`, use a new name, or keep both temporarily.
- Do not delete old data/routes until the new instance is verified and old traffic is drained.
- One change per session; backup before stop; dry-run before restore; rollback path before cutover.
- Cloudbaik disk is critical. No cleanup/retire until migration is verified; no DSH restart on Cloudbaik (it is not installed).

## 5. Migration sequence (proposed)

1. **Target intake** — record new VPS hostname/IP/access, OS, disk, runtime (node24), user, domain/tunnel ownership. Mark everything else UNCHECKED.
2. **Inventory/backup zb-vela DSH** — capture:
   - `/etc/systemd/system/deepseek-harness.service` (and drop-ins) with secrets redacted/securely handled;
   - `/home/agentuser/.dsh`;
   - `/home/agentuser/Documents/deepseek-harness`;
   - `/opt/lightvela/dsh` package/runtime metadata, not necessarily full 499M if reinstallable;
   - token/login evidence and `dsh` version.
   Verify checksums/size; store outside zb-vela if possible.
3. **Freeze/drain** — only after backup and maintenance window: stop `deepseek-harness`, preserve data, confirm no writes. Keep old VPS available for rollback.
4. **Target restore** — install node24/runtime, restore `.dsh` and workspace, install/pin plugins, configure systemd unit, start on a local port, verify health.
5. **Cloudflare/DNS cutover** — point the chosen `dsh` hostname to the new tunnel/origin; keep old route as rollback. Do not remove old route until new address passes 401 → token → 303 → 200 and smoke tests.
6. **Verify** — login flow, profile/plugins, sessions/workspaces, attachments/storages, background jobs; compare key counts/spaces; check logs/errors.
7. **Retire old** — only after owner sign-off: remove old Cloudflare route, stop old zb-vela DSH, clean temp data with ownership check. Do not delete unique data without backup/verification.
8. **Document** — update `docs/ECOSYSTEM-STATUS.md`, registry/decisions, and DSH inventory with final target/hostname/date.

## 6. Rollback

- Before cutover: keep zb-vela DSH service and data intact; keep Cloudflare old config/route backup.
- If new instance fails: restore previous systemd/config/data path, start old service, revert DNS/route.
- If `dsh.niumination.id` is cut over first: old Cloudbaik route can be restored only if an origin exists; currently it does not, so the immediate rollback is to keep the old `dsh.abstract.biz.id` path and postpone the new hostname.
- Backup is not valid until restore-tested; the Mac Cloudbaik backup is not yet restore-tested.

## 7. Unknowns / needed inputs

- New VPS identity, access, OS, disk, user, node24 availability, domain/tunnel ownership.
- Final hostname: keep `dsh.niumination.id`, new name, or dual-run.
- Whether to migrate only zb-vela active data, or also use Mac backup for Cloudbaik-side state; reconcile differences.
- Plugin/profile inventory and session/workspace counts; exact size after compression.
- Client traffic/dependency on `dsh.abstract.biz.id` vs `dsh.niumination.id`.
- Whether zb-vela decommission 17 Dec constrains the migration window.

## 8. Next actions (gated)

- Owner: provide new VPS identity/access and final hostname.
- Agent: prepare zb-vela DSH backup/manifest (no stop), dry-run restore plan, and cutover checklist.
- Agent: do not stop `deepseek-harness` or change DNS/route until backup + target + rollback are ready.