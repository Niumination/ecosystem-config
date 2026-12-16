#!/usr/bin/env bash
# up-eco — canonical ecosystem command for the Niumination biome.
# Mac / repo host: full up-eco.sh. Remote node: read-only device check via Mac.
set -euo pipefail

SOURCE="${BASH_SOURCE[0]}"
while [ -L "$SOURCE" ]; do
  DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"
  SOURCE="$(readlink "$SOURCE")"
  case "$SOURCE" in
    /*) ;;
    *) SOURCE="$DIR/$SOURCE" ;;
  esac
done
ROOT="$(cd -P "$(dirname "$SOURCE")/.." && pwd)"

case "${1:-}" in
  -h|--help)
    cat <<'EOF'
up-eco — Niumination ecosystem status command

Usage:
  up-eco                 local status (Mac: full; remote: local read-only check)
  up-eco --devices       include remote device check (remote: local if Mac SSH unavailable)
  up-eco --devices-only  device check only (remote: local; Mac: all nodes)
  up-eco --full          full up-eco phases (remote: via Mac; exit 2 if Mac SSH unavailable)
  up-eco --fix           Mac only; owner approval required for fixes

Remote nodes are read-only. They do not commit, pull, restart, or upgrade.
EOF
    exit 0
    ;;
esac

# Local Mac / repo host: canonical full checker. --full is a no-op on Mac.
LOCAL_ARGS=("$@")
if [ "${1:-}" = "--full" ]; then
  LOCAL_ARGS=("${@:2}")
fi
if [ -x "$ROOT/scripts/up-eco.sh" ]; then
  exec bash "$ROOT/scripts/up-eco.sh" "${LOCAL_ARGS[@]}"
fi

# Remote node: read-only local check by default. Delegation to Mac only when SSH works.
MAC="${UP_ECO_MAC:-zaryu@zhalls-macbook-pro}"
MAC_ROOT="/Users/zaryu/Desktop/Niumination"

remote_help() {
  cat <<'EOF'
up-eco — Niumination ecosystem status command

Usage:
  up-eco                 local status (Mac: full; remote: local read-only check)
  up-eco --devices       include remote device check (remote: local if Mac SSH unavailable)
  up-eco --devices-only  device check only (remote: local; Mac: all nodes)
  up-eco --full          full up-eco phases (remote: via Mac; exit 2 if Mac SSH unavailable)
  up-eco --fix           Mac only; owner approval required for fixes

Remote nodes are read-only. They do not commit, pull, restart, or upgrade.
EOF
}

remote_local() {
  echo "=== up-eco remote local check ==="
  echo "NODE: $(hostname 2>/dev/null || echo unknown)"
  echo "PLATFORM: $(uname -srm 2>/dev/null || echo unknown)"
  echo "DISK: $(df -P / 2>/dev/null | awk 'NR==2 {print $4" free / "$2" total ("$5" used)"}')"
  echo "UPTIME: $(uptime -p 2>/dev/null || uptime 2>/dev/null || echo unknown)"
  if command -v systemctl >/dev/null 2>&1; then
    echo "cloudflared: system=$(systemctl is-active cloudflared.service 2>/dev/null || true) user=$(systemctl --user is-active cloudflared.service 2>/dev/null || true)"
  else
    echo "cloudflared: systemctl n/a"
  fi
  if command -v hermes >/dev/null 2>&1; then
    echo "Hermes: $(hermes --version 2>/dev/null | head -n 1 || echo unknown)"
    local cron_out
    cron_out="$(hermes cron list 2>&1 || true)"
    echo "cron_active: $(printf '%s\n' "$cron_out" | grep -c '^\[active\]' 2>/dev/null || true)"
  else
    echo "Hermes: NA"
    echo "cron_active: NA"
  fi
  if command -v docker >/dev/null 2>&1; then
    echo "docker: $(docker ps -q 2>/dev/null | wc -l | tr -d ' ')"
  else
    echo "docker: n/a"
  fi
  echo "NOTE: remote local check is read-only; full up-eco phases run on Mac."
}

ssh_ok() {
  ssh -o BatchMode=yes -o ConnectTimeout=5 "$MAC" true >/dev/null 2>&1
}

remote_ssh() {
  local args="$*"
  exec ssh -o BatchMode=yes -o ConnectTimeout=10 "$MAC" \
    "cd '$MAC_ROOT' && bash scripts/up-eco.sh $args"
}

case "${1:-}" in
  --fix)
    echo "up-eco: --fix is supported only on the Mac/owner host." >&2
    exit 2
    ;;
  --full)
    if ssh_ok; then
      remote_ssh --full
    else
      echo "up-eco: full scope unavailable — Mac SSH ($MAC) is not reachable." >&2
      exit 2
    fi
    ;;
  --devices)
    if ssh_ok; then
      remote_ssh --devices
    else
      remote_local
    fi
    ;;
  --devices-only)
    if ssh_ok; then
      remote_ssh --devices-only
    else
      remote_local
    fi
    ;;
  *)
    remote_local
    ;;
esac