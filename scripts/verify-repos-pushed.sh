#!/usr/bin/env bash
# verify-repos-pushed.sh — gate before deleting any local clone.
#
# A repo is SAFE only when all of these hold:
#   1. it has an origin remote
#   2. the working tree has no uncommitted *tracked* changes
#   3. HEAD is reachable from a remote-tracking ref (no unpushed commits)
#   4. every local branch either has an upstream with nothing ahead,
#      or is already contained in a remote branch
#   5. origin actually answers (one batched parallel network pass)
#
# Usage:
#   bash scripts/verify-repos-pushed.sh [root] [--fix-hints] [--fast]
#
#   --fix-hints   print a suggested command per failure
#   --fast        skip the network pass (local checks only; weaker guarantee)
#
# Exit: 0 = every repo SAFE, 1 = at least one BLOCKED.
set -uo pipefail

ROOT="."
HINTS=0
FAST=0
for arg in "$@"; do
  case "$arg" in
    --fix-hints) HINTS=1 ;;
    --fast)      FAST=1 ;;
    -h|--help)   sed -n '2,20p' "$0"; exit 0 ;;
    *)           ROOT="$arg" ;;
  esac
done

cd "$ROOT" || { echo "no such root: $ROOT" >&2; exit 2; }

# Never let a credential prompt or a dead SSH host stall the gate.
export GIT_TERMINAL_PROMPT=0
export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=8 -o StrictHostKeyChecking=accept-new"

WORK="$(mktemp -d "${TMPDIR:-/tmp}/verify-repos.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

# ---------------------------------------------------------------- discovery ---
find . -name .git -maxdepth 5 \
  -not -path "*/node_modules/*" \
  -not -path "*/.next/*" \
  -not -path "*/venv/*" \
  -not -path "*/.venv/*" \
  -type d 2>/dev/null | sed 's|/\.git$||' | sort -u > "$WORK/repos.txt"
echo "." >> "$WORK/repos.txt"
sort -u -o "$WORK/repos.txt" "$WORK/repos.txt"

# ------------------------------------------------------------ local checks ---
: > "$WORK/local.tsv"
: > "$WORK/need-remote.txt"

while IFS= read -r dir; do
  name="${dir#./}"; [ "$name" = "." ] && name="."
  [ -d "$dir/.git" ] || continue

  status="SAFE"; reasons=""

  origin=$(git -C "$dir" remote get-url origin 2>/dev/null || true)
  [ -z "$origin" ] && { status="BLOCKED"; reasons+="no origin remote; "; }

  tracked_dirty=$(git -C "$dir" status --porcelain --untracked-files=no 2>/dev/null | wc -l | tr -d ' ')
  untracked=$(git -C "$dir" status --porcelain --untracked-files=normal 2>/dev/null | grep -c '^??' || true)
  [ "${tracked_dirty:-0}" -gt 0 ] && { status="BLOCKED"; reasons+="$tracked_dirty tracked change(s) uncommitted; "; }

  if [ -n "$origin" ] && ! git -C "$dir" branch -r --contains HEAD 2>/dev/null | grep -q .; then
    status="BLOCKED"; reasons+="HEAD not on any remote branch; "
  fi

  while IFS= read -r br; do
    [ -z "$br" ] && continue
    if git -C "$dir" rev-parse --abbrev-ref "$br@{u}" >/dev/null 2>&1; then
      ahead=$(git -C "$dir" rev-list --count "$br@{u}..$br" 2>/dev/null || echo 0)
      [ "${ahead:-0}" -gt 0 ] && { status="BLOCKED"; reasons+="branch $br ahead $ahead; "; }
    else
      git -C "$dir" branch -r --contains "$br" 2>/dev/null | grep -q . \
        || { status="BLOCKED"; reasons+="branch $br has no upstream and no remote copy; "; }
    fi
  done < <(git -C "$dir" for-each-ref --format='%(refname:short)' refs/heads/ 2>/dev/null)

  head=$(git -C "$dir" rev-parse --short HEAD 2>/dev/null || echo "-")
  printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$status" "$head" "${untracked:-0}" "$reasons" >> "$WORK/local.tsv"

  if [ "$status" = "SAFE" ] && [ -n "$origin" ] && [ "$FAST" -eq 0 ]; then
    printf '%s\t%s\n' "$dir" "$name" >> "$WORK/need-remote.txt"
  fi
done < "$WORK/repos.txt"

# ----------------------------------------------------------- network check ---
if [ -s "$WORK/need-remote.txt" ]; then
  # One parallel pass; each job writes "<name>\t<ok|fail>".
  cat "$WORK/need-remote.txt" | while IFS=$'\t' read -r dir name; do
    printf '%s\t%s\n' "$dir" "$name"
  done | xargs -P 8 -n 2 bash -c '
    dir="$0"; name="$1"
    if git -C "$dir" ls-remote --exit-code origin HEAD >/dev/null 2>&1; then
      printf "%s\tok\n" "$name"
    else
      printf "%s\tfail\n" "$name"
    fi
  ' > "$WORK/remote.tsv" 2>/dev/null
fi

# ------------------------------------------------------------------- report ---
echo "repo verification — root: $(pwd)"
[ "$FAST" -eq 1 ] && echo "mode: --fast (network reachability NOT checked)"
echo "================================================================"

safe=0; blocked=0
declare -a BLOCKED_LIST=()

while IFS=$'\t' read -r name status head untracked reasons; do
  if [ "$status" = "SAFE" ] && [ -s "$WORK/remote.tsv" ]; then
    # BSD grep has no -P; exact-match the name field with awk instead.
    if awk -F'\t' -v n="$name" '$1 == n && $2 == "fail" { found = 1 } END { exit !found }' \
         "$WORK/remote.tsv"; then
      status="BLOCKED"; reasons="origin unreachable or empty; "
    fi
  fi

  note=""; [ "${untracked:-0}" -gt 0 ] && note=" (${untracked} untracked)"

  if [ "$status" = "SAFE" ]; then
    safe=$((safe+1))
    printf 'SAFE     %-44s %s%s\n' "$name" "$head" "$note"
  else
    blocked=$((blocked+1)); BLOCKED_LIST+=("$name")
    printf 'BLOCKED  %-44s %s%s\n' "$name" "$head" "$note"
    printf '%s\n' "$reasons" | tr ';' '\n' | sed '/^[[:space:]]*$/d; s/^ */         - /'
    if [ "$HINTS" -eq 1 ]; then
      printf '         hint: (cd %q && git push -u origin --all && git push --tags)\n' "$name"
    fi
  fi
done < "$WORK/local.tsv"

# Trees that are not repos at all — deleting them loses data outright.
echo "----------------------------------------------------------------"
for extra in archive .local-assets logs .folder-icons .hermes .hermes-memory; do
  [ -d "$extra" ] || continue
  [ -d "$extra/.git" ] && continue
  n=$(find "$extra" -maxdepth 4 -name .git -type d 2>/dev/null | wc -l | tr -d ' ')
  if [ "$n" -eq 0 ]; then
    printf 'LOCAL-ONLY  %-42s (no repo, no remote — archive before delete)\n' "$extra"
  else
    printf 'MIXED       %-42s (%s nested repo(s) — check each one above)\n' "$extra" "$n"
  fi
done

echo "================================================================"
echo "safe: $safe   blocked: $blocked"
if [ "$blocked" -gt 0 ]; then
  echo "DO NOT delete clones until every BLOCKED row is resolved."
  printf 'blocked: %s\n' "${BLOCKED_LIST[*]}"
  exit 1
fi
[ "$FAST" -eq 1 ] && { echo "Local checks clean. Re-run without --fast before deleting."; exit 0; }
echo "All repos have a reachable remote copy of HEAD."
exit 0
