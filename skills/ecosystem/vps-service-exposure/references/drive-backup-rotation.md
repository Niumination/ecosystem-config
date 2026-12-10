# Google Drive backup scripts for the VPS (rotation & upload reliability)

User's scripts: `~/zb/backup-zb-vela.py` (daily small) and `~/zb/backup-full-zb.py` (weekly full, `--secret` mode includes .env). Both upload via composio `GOOGLEDRIVE_UPLOAD_FILE` and create a timestamped Drive folder per run.

## Standing rules
- **Every timestamped-folder backup script MUST have retention cleanup** (keep ~3 newest folders, DELETE the rest via Drive API). A create-only script accumulates a folder per run until quota fills; the user notices and reads it as a bug.
- **A failed upload run leaves garbage behind** — stale `part-*` files and archives in `/tmp` fill the small disk (the NEXT run then fails too, masking the real cause). At script start, glob-delete the script's own `/tmp/<prefix>*` leftovers from previous runs.
- **Big files must be split before upload**: composio `GOOGLEDRIVE_UPLOAD_FILE` silently fails (empty output) on large single files; ~350–400 MB parts work, 50 MB test uploads always work — test small before a long run.
- **Systemd user services do not inherit the login PATH**: add `Environment=PATH=/home/agentuser/.local/bin:<existing>:...` in the unit (composio lives in `~/.local/bin`), then `daemon-reload`. A backup timer failing after a reboot with 'composio not found' is this.
- **Long uploads must run via `background:true` + notify**, results read from `~/.hermes/logs/process-results/proc_<id>.json`; nohup+`&` dies with the shell timeout.
- **Verify cloud uploads by listing the folder, not by trusting exit codes** — a partial multi-part upload can exit non-zero after all parts landed (cosmetic traceback) or zero with a part missing.

## Verifying Drive state (composio)
```bash
# list backup folders
composio proxy "https://www.googleapis.com/drive/v3/files?q=name contains 'zb-vela-backups' and mimeType='application/vnd.google-apps.folder'&fields=files(name,id)&pageSize=100&orderBy=createdTime desc" -t googledrive --skip-connection-check
# delete one
composio proxy "https://www.googleapis.com/drive/v3/files/<id>" -t googledrive --skip-connection-check -X DELETE
```
Composio proxy may interleave non-JSON output — parse the last JSON block, and remember batch GETs hit rate limits mid-batch (a run of 404s is the limit, not real misses).

## Auditing "messy Drive" reports before deleting anything
- **Resolve a folder's full ancestry before calling it garbage** — a root-level listing that shows many short-named folders (`MacOS`, `Contents`, `b0`, `.git`…) is usually deep NESTED content under a legitimate root (e.g. an EFI backup inside `9drive/<device>/…`), not loose junk. Trace `parents` up to root first; deleting on a flat sample destroys real backups.
- **Get root-level folders by querying `'root' in parents` with the resolved root ID, not by flat listing** — flat listings interleave all depths and inflate the apparent mess; the true root of the user's Drive held only a handful of folders while the flat query suggested thousands.
- **Ask the user before deleting anything with a personal-looking name** — folders the user created manually (manual backups, exports) look like junk in a flat listing but are irreplaceable; present the candidate list and let them classify each.
- Counting items via `totalSize` is unreliable without proper `fields`; count with paged `files.list` per parent instead.
