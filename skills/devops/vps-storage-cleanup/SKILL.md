---
name: vps-storage-cleanup
description: "Use when VPS disk is full or safe cleanup is requested."
version: 1.0.0
author: Hermes ZB
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [vps, storage, cleanup, zb-vela]
    related_skills: [zb-up, zb-vela-ecosystem]
---

# VPS storage cleanup (zb-vela)

## When to use
Disk pressure on the VPS (`df -h /` above ~85%), or a request for "opsi aman pembersihan storage".

## Standing rules
- **Measure first, propose tiers, act only on explicit approval.** Deleting backup artifacts needs confirmation even when stale and from a failed job. Never clean opportunistically.
- apt upgrade and reboot are postponed indefinitely — `apt-get clean` (cache only) is fine, but NEVER install/upgrade/reboot as part of cleanup.
- Never delete: `~/.openmausbot-ombnew` (live OMB data + voice models), `~/.hermes`, DSH/vault archives, `~/niudrive` data, Docker images/containers/volumes, or any source repo under `~/zb`.
- Report disk with the SAME command before and after (`df -h / | tail -1`) and re-verify live services after cleanup.

## Procedure
1. Audit read-only: `df -h /`, `df -i /`, `du -h -d 2 /home /var /opt /tmp /root | sort -rh | head`, `find <roots> -xdev -type f -size +200M -printf '%s %p\n' | sort -rn`, `journalctl --disk-usage`, `sudo -n docker system df`, `du -sh ~/.npm/_cacache ~/.cache/*`.
2. Classify into tiers and present the reclaimable size of each; wait for the user to pick a tier.
3. Execute only the approved tier, printing `df -h / | tail -1` after each step.
4. Verify: disk delta, container still Up, `curl` health endpoints, `systemctl --user is-active` for core units.

## Tier 1 — safe, no service impact
- Stale `/tmp/*-backup-*.part-*` from a FAILED backup job: count first (`ls ... | wc -l`), `rm -f`, verify zero remain. State plainly that no restore point existed from that attempt.
- `sudo -n journalctl --vacuum-size=200M`
- `sudo -n docker builder prune -f` — build cache only; does NOT touch images/containers/volumes.
- `sudo -n apt-get clean` — downloaded `.deb` cache only.
- `npm cache clean --force` (harmless `npm warn using --force` warning).

## Tier 2 — safe after a quick check
- `~/.cache/ms-playwright` (keep `/opt/ms-playwright` — runtime), `/var/cache/browser-vnc-offline`, pip cache (`~/.cache/pip`).

## Verify an externally-produced cleanup plan before executing
When a plan arrives from another thread/agent, re-verify EVERY line with fresh measurement before executing — do not trust its numbers or labels. Each claim gets a specific check:
- Sizes: `du -sh <path>` (plans routinely mis-add; one plan said 3,8 GB for ~5 GB of partials).
- "Unused cache": `ps aux` for consumers AND `grep -rl <dirname> <app-configs>/node_modules` — a plan marked `~/.cache/ms-playwright` deletable while agent tooling referenced it; move such items to do-not-touch.
- "Dormant app data": check the app is not RUNNING (a `vela-desktop-browser` entry was classified deletable while its chrome + x11vnc processes were live with the profile inside the target dir).
- "Already uploaded/safe to delete": confirm the remote copy exists before deleting the local one — a plan claimed backup tars were on Drive but `~/niudrive/backup/` held only a state JSON.
- For agent-workspace task dirs: find the live workspace and its published-artifacts map (e.g. `PUBLISHED-MAP.json`); anything absent from the map AND missing from the live workspace is an UNPUBLISHED final output — back it up (to `~/niudrive/backup/` or Drive) before deleting its stale task copy. Also compare against a newer dated copy in the live workspace (old episode dir superseded by a re-render = safe duplicate).
- Apps with STOP→write→START persistence (OMB): never delete inside their data dirs while running.

## Pitfalls
- **Backup failure with a 91%-full local disk is often the DESTINATION, not the disk.** Read the failing unit's journal before touching local files: `journalctl --user -u <backup-unit> --since '<date>'`. A `403 ... storage quota has been exceeded` means the archive was built fine and the remote Drive account is full — local cleanup changes nothing. Confirm the quota directly instead of guessing: `composio proxy 'https://www.googleapis.com/drive/v3/about?fields=storageQuota%2Cuser(displayName%2CemailAddress)' -t googledrive --skip-connection-check`, then name the actual consumers with `.../files?q=trashed%3Dfalse&orderBy=quotaBytesUsed+desc&pageSize=15&fields=files(name%2Csize)` and let the user choose what to delete.
- **`usageInDriveTrash: "0"` means emptying trash frees nothing** — don't offer trash-emptying as a fix when that field is already zero; report which user files hold the quota instead.
- **`/tmp` refills between sessions with model/binary downloads** — multi-GB `.gguf`/llama.cpp leftovers from Kaggle jobs accumulate fast and duplicate copies (`flog`, `flog4..7`) are common. Age-check with `stat` and confirm no live process (`ps aux | grep -iE 'llama|rpc|kaggle'`) before classifying as Tier 1, and state that the model is re-downloadable.
- **Dangling symlinks break recursive copies and silently kill backups** — sweep live app dirs with `find <dir> -xtype l -delete` (symlinks only, no real files) before any bulk copy/archive; 60+ broken skill symlinks in an agent workspace were enough to fail a whole `copytree`.
- **`docker system df` shows the active image as 100% RECLAIMABLE — it is in use. Never `docker image prune -a` or `docker system prune` while the gateway container runs; prune build cache only.
- A `failed (Result: exit-code)` backup service that left parts in `/tmp` is NOT a valid backup; deleting the parts loses nothing, but say so explicitly rather than implying a backup still exists.
- A 404 on a bare host is not a dead service — check `/health` first (see `zb-vela-ecosystem`).
- Live production workspaces (bot content dirs with a published-map) are NEVER cleanup targets — only their stale task-workspace copies, and only after unpublished final outputs are backed up.
- Present the revised plan with corrections called out (item moved to do-not-touch, size fixes, pending-verification holds) so the user can approve the exact final scope, then execute item-by-item with a log.
- Cleanup must be repeatable: keep the commands in this skill rather than reconstructing them from shell history.
