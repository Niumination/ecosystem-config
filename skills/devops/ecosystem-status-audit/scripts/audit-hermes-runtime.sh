#!/usr/bin/env bash
# Read-only live-state probe for a Hermes instance.
# Prints service status, model/provider config, cron jobs, usage split,
# recent errors and endpoint liveness. Never prints a secret value.
#
# Usage:  bash scripts/audit-hermes-runtime.sh
# Env:    HERMES_HOME (default ~/.hermes)
#         BASE_URL    (default: model.base_url from config.yaml)
#         KEY_ENV     (default CUSTOM_API_KEY)
set -uo pipefail

H="${HERMES_HOME:-$HOME/.hermes}"

echo "== services =="
systemctl --user list-units --type=service --state=running --no-pager 2>/dev/null \
  | grep -Ei 'hermes|router|office|agro|funnel' || echo "(no matching user services / systemd unavailable)"

echo
echo "== model + provider (config.yaml) =="
python3 - "$H/config.yaml" <<'PY'
import sys
try:
    import yaml
except ImportError:
    print("  (pyyaml unavailable)"); raise SystemExit
cfg = yaml.safe_load(open(sys.argv[1])) or {}
m = cfg.get('model', {}) or {}
print('  default :', m.get('default'))
print('  provider:', m.get('provider'))
print('  base_url:', m.get('base_url'))
print('  api_mode:', m.get('api_mode'))
print('  aliases :', m.get('aliases'))
for cp in cfg.get('custom_providers') or []:
    print(f"  custom  : {cp.get('name')} -> {cp.get('base_url')} "
          f"(default {cp.get('model')}, {len(cp.get('models') or {})} pinned)")
PY

echo
echo "== cron jobs =="
python3 - "$H/cron/jobs.json" <<'PY'
import json, sys, os
p = sys.argv[1]
if not os.path.exists(p):
    print("  (no jobs.json)"); raise SystemExit
d = json.load(open(p))
jobs = d if isinstance(d, list) else (d.get('jobs') or d)
if isinstance(jobs, dict): jobs = list(jobs.values())
for j in jobs:
    print(f"- {j.get('name')} [{j.get('id')}]")
    print(f"    sched   : {j.get('schedule_display')}  enabled={j.get('enabled')}  state={j.get('state')}")
    print(f"    last    : {j.get('last_run_at')}  status={j.get('last_status')}  streak={j.get('failure_streak')}")
    print(f"    next    : {j.get('next_run_at')}   deliver={j.get('deliver')}")
    print(f"    payload : no_agent={j.get('no_agent')} script={j.get('script')} "
          f"monitor={j.get('monitor_script')} skills={j.get('skills')} model={j.get('model')}")
    if j.get('last_error'):
        print(f"    ERROR   : {str(j['last_error'])[:160]}")
PY

echo
echo "== usage split, last 3 days (state.db) =="
python3 - "$H/state.db" <<'PY'
import sqlite3, sys, time, os
p = sys.argv[1]
if not os.path.exists(p):
    print("  (no state.db)"); raise SystemExit
c = sqlite3.connect(f"file:{p}?mode=ro", uri=True)
cut = time.time() - 3 * 86400
print("  (started_at is a float unix epoch, not ISO text)")
q = ("select case when id like 'cron_%' then 'CRON' else 'MAIN' end k, count(*), "
     "sum(api_call_count), sum(input_tokens+output_tokens) from sessions "
     "where started_at > ? group by 1")
rows = list(c.execute(q, (cut,)))
if not rows:
    print("  no rows — check the timestamp filter, not the usage")
for k, n, calls, tok in rows:
    print(f"  {k:5} sessions={n:<5} api_calls={calls or 0:<7} tokens={tok or 0:,}")
print("  models in use:")
for m, n in c.execute("select model, count(*) from sessions where started_at > ? group by 1 order by 2 desc", (cut,)):
    print(f"    {str(m):24} x{n}")
PY

echo
echo "== recent log warnings/errors (binary-safe) =="
if [ -f "$H/logs/errors.log" ]; then
  echo "-- last 15 --"
  tail -c 400000 "$H/logs/errors.log" 2>/dev/null \
    | grep -aE 'ERROR|WARNING' | tail -15 | cut -c1-170
  echo "-- recovery lines (failover succeeded, not incidents) --"
  tail -c 400000 "$H/logs/errors.log" 2>/dev/null | grep -ac 'transport recovered' || true
else
  echo "  (no errors.log)"
fi

echo
echo "== model endpoint liveness (key value never printed) =="
BASE="${BASE_URL:-$(grep -m1 '^ *base_url:' "$H/config.yaml" 2>/dev/null | sed 's/.*base_url: *//' | tr -d "\"'")}"
KEYENV="${KEY_ENV:-CUSTOM_API_KEY}"
KEY=$(grep -m1 "^${KEYENV}=" "$H/.env" 2>/dev/null | cut -d= -f2-)
if [ -n "$BASE" ] && [ -n "$KEY" ]; then
  curl -s -o /dev/null -m 30 -w "  ${BASE}/models -> HTTP %{http_code}\n" \
    -H "Authorization: Bearer $KEY" "${BASE%/}/models" \
    || echo "  ${BASE}/models -> connection failed"
  echo "  200 = ok · 402/429 = credits exhausted · 401/403 = plan expired"
else
  echo "  (skipped: BASE_URL or ${KEYENV} not found)"
fi