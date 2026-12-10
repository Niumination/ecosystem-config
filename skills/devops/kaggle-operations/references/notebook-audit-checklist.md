# Notebook Audit Checklist (Kaggle GPU kernels)

Use when asked to audit or fix a Kaggle notebook WITHOUT pushing. All work stays in a scratch copy; a push requires explicit per-instance user approval because it starts a GPU run that burns quota.

## Pull & read
1. `kaggle kernels pull <user>/<slug> -p <dir> -m` — `-m` keeps `kernel-metadata.json`. Note `enable_gpu` and `machine_shape` (e.g. NvidiaTeslaT4): pushing this kernel will spin up that GPU.
2. Dump all cell sources to text (`nb['cells'][i]['source']`) and read them in order. Config and markdown cells carry the defaults that cause instant errors.

## Pre-flight checks (each has cost a run before)
- **Config placeholders**: `KAGGLE_USERNAME = "your-kaggle-username"`-style values make helper credential functions raise on the first cell (e.g. `ValueError: Set KAGGLE_USERNAME...`), failing in seconds before GPU work. Replace with the real account owner.
- **Credential path**: a helper like `sk.kaggle_env()` that only calls `UserSecretsClient` has NO fallback — batch/pushed runs cannot read Secrets. Wrap the call in try/except and fall back to `kaggle.json` from the attached creds dataset into `/tmp/.../.kaggle` (chmod 600), setting `KAGGLE_CONFIG_DIR` / `KAGGLE_USERNAME`. Audit the CLONED HELPER's credential function too, not just `get_secret` calls in notebook cells.
- **Large-download guard**: before any multi-GB `curl`, add a pre-flight glob of `/kaggle/input/**/<file>` with an expected-size check that prints PASS/FAIL. Without it, a missing or mismatched attached dataset silently re-downloads tens of GB. Verify the expected byte count against `kaggle datasets files <user>/<slug>` (exact size), not `datasets list` (compressed/display size).
- **Monitor/supervision loops**: `MONITOR_HOURS = 6`-style loops hold the GPU for the whole window even when idle. Default them to 0; enable only on request.
- **Cache upload flags**: keep `UPLOAD_CACHES = False` unless the user confirms the model license permits a private copy.

## Verify a local fix (no Kaggle contact)
- `json.load` the notebook; `ast.parse(''.join(cell['source']))` every code cell — expect zero syntax errors.
- Assert each replacement marker is present in the saved file — a silent no-op `re.sub` otherwise ships a known-bad notebook.
- Simulate the credential fallback against an ALREADY-downloaded copy of the creds dataset; check keys/username exist and never print the key value.
- Regex-scan the notebook for embedded tokens (`eyJ...`, `KAGGLE_KEY = "..."`, `Bearer ...`) — expect none.
- Re-check `kaggle kernels status <user>/<slug>` — remote status must be unchanged (the fix was local only).

## Handoff
Present the fixed file path and the checklist results; wait for explicit approval before `kernels push`. State exactly what the user must confirm in the dashboard (Secrets present, datasets attached, GPU selected) so the eventual run does not fail for a missing input.

## After push / before a manual dashboard Run
- If the user will start the session by hand in the web editor, first re-pull the pushed kernel and compare it to the local fixed copy **cell-by-cell** (`''.join(cell['source'])`), plus `ast.parse` every code cell. A whole-file hash mismatch is expected — Kaggle rewrites JSON formatting — so do not report the live notebook as stale on a hash alone.
- Tell the user the exact gate lines to watch (e.g. a cache PASS line) and the precise condition that means STOP before running cells that start the model/tunnel.
- Do not spin on `kernels status` in one turn: a fresh GPU push sits `QUEUED` for many minutes. Schedule ONE read-only one-shot check (`enabled_toolsets: ['terminal']`, `deliver: origin`) with an explicit no-push/no-relaunch/no-watchdog prompt, and delete that cron if the user cancels the session manually.
- If the console shows `DatasetVersion ... DatasetId=<n> not mounted to session ...`: map `<n>` to a slug via `kaggle datasets metadata <owner>/<slug>` → `info.datasetId`, and verify files with `kaggle datasets files <owner>/<slug>`. While it still says `Session is starting...` this is a stale UI version reference before any cell ran — no GPU burned. Persisting after Running → detach and re-add that dataset via Add Input.

## After the user stops a session manually
Check every owned kernel's status (`COMPLETE`/`CANCEL_ACKNOWLEDGED` = safe; `QUEUED` = still pending) and probe the public endpoints (530 on both = no live origin). Rule out orphaned relaunchers: a `[watchdogd]` kernel thread without `/dev/watchdog` is benign; the real risks are a cloudflared holding the Kaggle tunnel token, a systemd timer, or a scheduler cron. Remove any monitoring cron created for that cancelled run.

## Niudrive auto-push cell (added to serving notebooks)
When a serving notebook must deliver outputs to Google Drive via niudrive, audit/extend:
- The uploader script and its credential JSON both live in the private creds dataset; the cell loads the script with `importlib` from the globbed mount path (never embed secrets in cell code).
- The watcher must be a daemon thread scanning output dirs every ~60s with a seen-list file so repeated scans never double-upload; place the cell AFTER serving cells so a credentials failure surfaces late, not before the model is up.
- Uploads use email+password login (NOT the backup API key) against the public niudrive API — reachable from Kaggle even when the same endpoints 403 from the VPS itself.
- A 201 upload does not name the receiving Drive account (routing picks any healthy connected account). Verify placement via the niudrive `files` DB row (`connected_account_id` join) before telling the user which account got the output; `invalid_grant` tokens on the named account mean uploads land elsewhere until the user re-auths in niudrive Settings.
