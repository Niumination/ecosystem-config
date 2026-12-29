#!/usr/bin/env bash
# Probe kontrak API agent (OpenCode/relay/webhook) sebelum menulis adapter.
# Pakai: BASE=http://127.0.0.1:PORT bash scripts/probe-agent-api.sh
set -uo pipefail
BASE="${BASE:-http://127.0.0.1:8080}"
AUTH="${AUTH:-}"   # mis. "-u opencode:rahasia" ; biarkan kosong untuk tanpa auth

ct() { curl -s -o /dev/null -w "%{http_code} %{content_type}" "$@"; }

for p in / /api/session /session /hooks/test; do
  printf "%-18s -> %s\n" "$p" "$(ct "$BASE$p")"
done

echo "-- method matrix /api/session --"
for m in GET POST PUT PATCH DELETE; do
  printf "%-7s -> %s\n" "$m" "$(ct -X $m $AUTH -H 'content-type: application/json' -d '{}' "$BASE/api/session")"
done

echo "-- auth header yang diminta --"
curl -s -D - -o /dev/null $AUTH "$BASE/api/session" | grep -iE "^www-authenticate|^HTTP/" || echo "(tidak ada 401)"

echo "-- uji webhook (body message/state, baca reply) --"
curl -s -X POST $AUTH -H 'content-type: application/json' \
     -d '{"message":"halo","state":"idle"}' "$BASE/hooks/test" | head -c 400
echo
