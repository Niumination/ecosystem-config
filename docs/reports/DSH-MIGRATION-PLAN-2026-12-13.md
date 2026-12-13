# DSH unification to zb-vela rebuild — plan (2026-12-13)

- **Status:** Plan/prep only. No DSH stop/start, no DNS/tunnel change, no restore, no cleanup, no backup copy yet.
- **Time:** 2026-12-13 ~13:10 WIB (`2026-12-13T06:10Z`).
- **Owner decisions:**
  1. No maintenance page for `dsh.niumination.id`.
  2. Storage pressure is on **zb-vela** (3.0G/94%); DSH exists on both zb-vela and Cloudbaik.
  3. `dsh.abstract.biz.id` = DSH on zb-vela; still running/active.
  4. `dsh.niumination.id` = DSH intended for Cloudbaik; currently 502 via stale Cloudflare route.
  5. All DSH will be unified on the rebuilt zb-vela.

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

- Target: rebuilt **zb-vela** (one extra free month). Identity/access already exists; no new VPS.
- All DSH should converge on the rebuilt zb-vela. Final hostname: **`dsh.abstract.biz.id`**. `dsh.niumination.id` is retired/redirected after cutover; keep it only as an old route during transition.
- Do not delete old data/routes until the new stack is verified and old traffic is drained.
- One change per session; backup before stop; dry-run before restore; rollback path before cutover.
- Cloudbaik disk is critical. No cleanup/retire until migration is verified; no DSH restart on Cloudbaik (it is not installed).

## 5. Migration sequence (proposed)

1. **Freeze/backup** — backup zb-vela DSH config/data and the full rebuild bundle; verify checksums/sizes; keep old host/config for rollback.
2. **Target intake** — confirm final hostname (`dsh.abstract.biz.id`), tunnel/route ownership, and redirect/retirement of `dsh.niumination.id`.
3. **Inventory/backup zb-vela DSH** — capture systemd unit metadata (redacted), `/home/agentuser/.dsh`, `/home/agentuser/Documents/deepseek-harness`, `/opt/lightvela/dsh` package/runtime metadata, token/login evidence, version.
4. **Freeze/drain** — only after backup and maintenance window: stop `deepseek-harness`, preserve data, confirm no writes. Keep old VPS available for rollback.
5. **Rebuild/restore** — recreate systemd/runtime, restore `.dsh` and workspace, install/pin plugins, configure unit, start on local port, verify health.
6. **Cloudflare/DNS cutover** — point final DSH hostname(s) to zb-vela tunnel/origin; keep old route as rollback. Verify `401 → token → 303 → 200` and smoke tests.
7. **Verify** — login flow, profile/plugins, sessions/workspaces, attachments/storages, background jobs; compare key counts/spaces; check logs/errors.
8. **Retire old** — only after owner sign-off: remove stale Cloudflare route, stop old zb-vela DSH, cleanup temp data with ownership check. Do not delete unique data without backup/verification.
9. **Document** — update `docs/ECOSYSTEM-STATUS.md`, registry/decisions, and DSH inventory with final hostname/date.

## 6. Rollback

- Before cutover: keep zb-vela DSH service and data intact; keep Cloudflare old config/route backup.
- If new instance fails: restore previous systemd/config/data path, start old service, revert DNS/route.
- If `dsh.niumination.id` is cut over first: old Cloudbaik route can be restored only if an origin exists; currently it does not, so the immediate rollback is to keep the old `dsh.abstract.biz.id` path and postpone the new hostname.
- Backup is not valid until restore-tested; the Mac Cloudbaik backup is not yet restore-tested.

## 7. Unknowns / needed inputs

- Final hostname on rebuilt zb-vela: `dsh.abstract.biz.id`; `dsh.niumination.id` is retired/redirected after cutover.
- Backup bundle on Mac if storage enough (7.9G free; size TBD); old Mac Cloudbaik backup remains separate and untested.
- Client traffic/dependency on each `dsh` hostname.
- Exact plugin/profile/session/workspace inventory and size after compression.
- Whether zb-vela decommission/free-month constraints affect the window.

## 8. Next actions (gated)

- Owner: confirm final delete scope/data retention and zero-downtime execution.
- Agent: prepare zb-vela DSH backup/manifest on Mac if storage, no stop; full rebuild bundle manifest; dry-run restore plan; cutover checklist for `dsh.abstract.biz.id`.
- Do not stop `deepseek-harness`, delete configuration, or change DNS/route until backup + target + rollback are ready.