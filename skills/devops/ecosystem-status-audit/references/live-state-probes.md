# Live-state probes: fields, gotchas, reading the output

## Cron jobs — `~/.hermes/cron/jobs.json`
Real field names (a query for `last_run` returns `None` for every job and looks like a dead scheduler):

`id` `name` `enabled` `state` `schedule` (`{"kind":"interval","minutes":360}` or `{"kind":"cron","expr":"0 6 * * *"}`) `schedule_display` `last_run_at` `last_status` `last_error` `last_delivery_error` `failure_streak` `next_run_at` `last_dispatch` (`{scheduled_at, dispatched_at, lateness_seconds, kind}`) `deliver` `script` `no_agent` `monitor_script` `monitor_url` `skills` `model` `provider` `prompt`

```python
import json
d = json.load(open('/home/agentuser/.hermes/cron/jobs.json'))
jobs = d if isinstance(d, list) else (d.get('jobs') or d)
if isinstance(jobs, dict): jobs = list(jobs.values())
```

Payload invariants worth checking (they are enforced in `cron/jobs.py`):
- `no_agent=True` REQUIRES `script`; the script's stdout IS the job, and empty stdout means nothing is delivered.
- `no_agent` cannot be combined with `monitor_script` / `monitor_url` — those monitor a source for changes and spawn an agent.
- `deliver: local` = saved to `~/.hermes/cron/output/` only (quiet-by-design jobs); a topic id = posted to that thread.

`last_run_at=None` on a freshly created interval job is **not yet due**, not broken — compare against `created_at` plus the interval before reporting.

## Sessions / usage — `~/.hermes/state.db`
Useful columns on `sessions`: `id` `model` `model_config` `api_call_count` `input_tokens` `output_tokens` `estimated_cost_usd` `actual_cost_usd` `billing_provider` `started_at` `ended_at` `cwd` `title` `profile_name`.

- `started_at` is a **float unix epoch**, not an ISO string. Filter with `started_at > time.time() - N*86400`.
- Session ids encode the source: `cron_<jobid>_<timestamp>` for cron, plain id for interactive. Splitting usage by that prefix answers "how much are the automations costing".
- Read-only connection so a live gateway can keep writing:
  `sqlite3.connect('file:/path/state.db?mode=ro', uri=True)`

## Logs — `~/.hermes/logs/*.log`
- `errors.log` can be flagged binary; use `grep -a` or you will conclude "no errors" from a single `binary file matches` line.
- `WARNING` lines that contain a recovery message (`transport recovered via …`, `polling restarted after network error`) are the failover logic succeeding. Count them separately from genuine errors before escalating.
- `agent.tool_executor ... returned error` lines are often the agent's own rejected tool calls (refusing an overwrite, a missing skill name) — self-correcting, not infrastructure faults.

## Services and endpoints
```bash
systemctl --user is-active <unit>
curl -s -o /dev/null -w 'HTTP %{http_code}\n' -H "Authorization: Bearer $(grep -m1 '^<KEY_ENV>=' ~/.hermes/.env | cut -d= -f2-)" <endpoint>
```
On this ecosystem, a self-hosted LLM router answers `/v1/models` and does NOT authorize `/api/*` on the same port — probing the wrong subpath looks like a dead service.

## Version checks
Provider/router versions are cheap and drift silently: run the binary's `--version` and compare with the number in the SSOT doc.

## Interpreting growth
Snapshot/backup size is a proxy for state growth. Capture both the per-item size and the repo/snapshot count, and check whether the growth is linear or compounding — a snapshot that went 11 MB → 20 MB → 26 MB across consecutive runs is a real finding, not noise.