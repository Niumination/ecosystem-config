#!/usr/bin/env bash
# buka-produksi — open the owner's production/demo/work surfaces in a browser.
# Read-only launch: no site edits, no login automation, no form filling.
set -euo pipefail

usage() {
  cat <<'EOF'
buka-produksi — open Niumination production/demo/work surfaces

Usage:
  buka-produksi --list                 list groups and URLs (default)
  buka-produksi --group NAME           open one group: hub|demo|dao|tools|vps
  buka-produksi --group all            same as --all
  buka-produksi --all                  open every registered URL
  buka-produksi --dry-run              print actions without opening
  buka-produksi --browser NAME         firefox (default) or chrome

Notes:
  - This only opens tabs. It does not click, log in, fill forms, or edit sites.
  - Auth-gated URLs may land on a 401/login page.
  - No secrets or tokens are passed in the command.
EOF
}

# name|url|purpose
REGISTRY=(
  "hub|https://niumination.github.io/NiuHomePage/|Niumination home / hub"
  "hub|https://niumination.github.io/zaryu.startpage/|Startpage (personal)"
  "hub|https://niumination.github.io/Niu-Startpage/|Niu Startpage"
  "hub|https://niumination.github.io/niu-private/|Niu Kanban / private dashboard"
  "hub|https://niumination.github.io/niu-dash/|NIU DASH / dark nexus"
  "hub|https://niumination.github.io/Niu-LKH/|Niu LKH app"
  "hub|https://abstract.biz.id/|Abstract sandbox root"
  "hub|https://www.abstract.biz.id/|LightVela dashboard"
  "hub|https://asn.abstract.biz.id/|ASN portal"
  "hub|https://niumination.web.id/|Niumination stable hub"
  "demo|https://townhall-scribe-ember.vercel.app/|Demo candidate: townhouse/scribe"
  "demo|https://tedeo-web.vercel.app/|Demo candidate: Tedeo"
  "demo|https://sapa-smart-ai.vercel.app/|Demo candidate: Sapa AI"
  "demo|https://kelas-hazel.vercel.app/|Demo candidate: kelas platform"
  "demo|https://mata.abstract.biz.id/|MATA watchdog demo"
  "demo|https://cuaca.abstract.biz.id/|Cuaca / agroclimate demo"
  "demo|https://edu.niumination.web.id/|Education site demo"
  "demo|https://kelas.niumination.web.id/|Class platform demo"
  "demo|https://niumination.github.io/SPBE-DevOps-Academy/|SPBE DevOps Academy demo"
  "dao|https://dao-playables.vercel.app/|DAO playables — direction fix required"
  "tools|https://oc.niumination.id/|OpenCode / OC workspace"
  "tools|https://elmaus.abstract.biz.id/|Elmaus work tool"
  "tools|https://grid.abstract.biz.id/|Grid work tool"
  "tools|https://oc.abstract.biz.id/|OC work tool"
  "tools|https://zbmaus-mac.abstract.biz.id/|ZBMaus Mac work tool"
  "tools|https://zbmaus.abstract.biz.id/|ZBMaus / OMB work surface"
  "tools|https://niudrive.abstract.biz.id/login|Niudrive login / work tool"
  "vps|https://lightvela.ai/|LightVela VPS service page"
)

group_names="hub demo dao tools vps"

group_urls() {
  local want="$1" row g u p
  for row in "${REGISTRY[@]}"; do
    IFS='|' read -r g u p <<< "$row"
    if [ "$want" = "all" ] || [ "$g" = "$want" ]; then
      printf '%s\t%s\t%s\n' "$g" "$u" "$p"
    fi
  done
}

list_groups() {
  local g
  for g in $group_names; do
    printf '\n[%s]\n' "$g"
    group_urls "$g" | while IFS=$'\t' read -r _ u p; do
      printf '  %-58s %s\n' "$u" "$p"
    done
  done
}

open_url() {
  local url="$1" browser="$2"
  case "$browser" in
    firefox)
      if command -v firefox >/dev/null 2>&1; then
        open -a Firefox "$url"
      elif command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$url" >/dev/null 2>&1 || true
      else
        echo "buka-produksi: Firefox not found" >&2
        return 2
      fi
      ;;
    chrome)
      if command -v google-chrome >/dev/null 2>&1; then
        open -a "Google Chrome" "$url"
      elif command -v chromium >/dev/null 2>&1; then
        open -a "Chromium" "$url"
      elif command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$url" >/dev/null 2>&1 || true
      else
        echo "buka-produksi: Chrome/Chromium not found" >&2
        return 2
      fi
      ;;
    *)
      echo "buka-produksi: unknown browser: $browser" >&2
      return 2
      ;;
  esac
}

want="list"
browser="firefox"
dry_run=0

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --list) want="list" ;;
    --all) want="all" ;;
    --group)
      [ $# -ge 2 ] || { echo "buka-produksi: --group needs a name" >&2; exit 2; }
      want="$2"; shift
      ;;
    --browser)
      [ $# -ge 2 ] || { echo "buka-produksi: --browser needs firefox|chrome" >&2; exit 2; }
      browser="$2"; shift
      ;;
    --dry-run) dry_run=1 ;;
    *)
      echo "buka-produksi: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

case "$want" in
  list) list_groups; exit 0 ;;
  all|group) ;;
  *)
    if [[ " $group_names " != *" $want "* ]]; then
      echo "buka-produksi: unknown group: $want" >&2
      echo "Known groups: $group_names" >&2
      exit 2
    fi
    ;;
esac

count=0
while IFS=$'\t' read -r g u p; do
  count=$((count + 1))
  if [ "$dry_run" -eq 1 ]; then
    printf '%-5s %-58s %s\n' "$g" "$u" "$p"
  else
    printf 'OPEN %-5s %s\n' "$g" "$u"
    open_url "$u" "$browser"
  fi
done < <(group_urls "$want")

if [ "$dry_run" -eq 0 ]; then
  printf '\nOpened %s URL(s) with %s.\n' "$count" "$browser"
fi