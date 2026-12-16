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
  up-eco                 local status (Mac: full; remote: read-only device check)
  up-eco --devices       include remote device check
  up-eco --devices-only  device check only
  up-eco --full          full up-eco phases (remote: via Mac)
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

# Remote node: read-only status by default. No --fix, no writes.
MAC="${UP_ECO_MAC:-zaryu@zhalls-macbook-pro}"
MAC_ROOT="/Users/zaryu/Desktop/Niumination"

case "${1:-}" in
  -h|--help)
    cat <<'EOF'
up-eco — Niumination ecosystem status command

Usage:
  up-eco                 local status (Mac: full; remote: read-only device check)
  up-eco --devices       include remote device check
  up-eco --devices-only  device check only
  up-eco --full          full up-eco phases (remote: via Mac)
  up-eco --fix           Mac only; owner approval required for fixes

Remote nodes are read-only. They do not commit, pull, restart, or upgrade.
EOF
    exit 0
    ;;
  --fix)
    echo "up-eco: --fix is supported only on the Mac/owner host." >&2
    exit 2
    ;;
esac

# Remote: delegate read-only device check to the Mac. Preserve useful flags.
ARGS="$*"
if [ -z "$ARGS" ]; then
  ARGS="--devices-only"
elif [ "$ARGS" = "--full" ]; then
  ARGS=""
else
  # Strip --fix before delegating; it is intentionally unsupported remotely.
  ARGS="$(printf '%s ' "$@" | sed -E 's/--fix//g; s/[[:space:]]+/ /g; s/^ //; s/ $//')"
  [ -z "$ARGS" ] && ARGS="--devices-only"
fi

exec ssh -o BatchMode=yes -o ConnectTimeout=10 "$MAC" \
  "cd '$MAC_ROOT' && bash scripts/up-eco.sh $ARGS"