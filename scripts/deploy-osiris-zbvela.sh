#!/usr/bin/env bash
# ============================================================
#  OSIRIS Self-Host Deploy Script — zb-velva
#  Run ON THE VPS only. Requires: docker, docker compose, git, cloudflared
#  Usage: bash deploy-osiris-zbvela.sh
# ============================================================
set -euo pipefail

REPO_DIR="$HOME/osiris"
TUNNEL_HOSTNAME="osint.abstract.biz.id"
OSIRIS_PORT=3000

RED='\033[0;31m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'; NC='\033[0m'

info()    { echo -e "${CYAN}[INFO]${NC} $*"; }
ok()      { echo -e "${GREEN}[ OK ]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
fail()    { echo -e "${RED}[FAIL]${NC} $*"; exit 1; }

echo -e "${CYAN}╔══════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  OSIRIS Deploy — zb-velva               ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════╝${NC}"
echo ""

# ── Pre-flight checks ──────────────────────────────────────
info "Pre-flight checks..."

command -v docker      >/dev/null 2>&1 || fail "docker not found — install first"
command -v git         >/dev/null 2>&1 || fail "git not found"
command -v cloudflared >/dev/null 2>&1 || warn "cloudflared not found — tunnel step skipped"

# Port check
if ss -tlnp 2>/dev/null | grep -q ":${OSIRIS_PORT} "; then
  warn "Port ${OSIRIS_PORT} already in use. Set OSIRIS_PORT differently in .env."
fi

# Disk space
avail_kb=$(df -k "$HOME" | awk 'NR==2{print $4}')
(( avail_kb > 3000000 )) || warn "Low disk space: ${avail_kb}KB free (recommend ≥3GB)"

ok "Pre-flight passed"
echo ""

# ── Clone or pull ──────────────────────────────────────────
info "Repository..."
if [[ -d "$REPO_DIR/.git" ]]; then
  cd "$REPO_DIR"
  git fetch --quiet
  git pull --ff-only || warn "Pull failed, using local copy"
  ok "Repo updated (HEAD $(git rev-parse --short HEAD))"
else
  rm -rf "$REPO_DIR"
  git clone --depth 1 --branch master https://github.com/simplifaisoul/osiris.git "$REPO_DIR"
  ok "Cloned to $REPO_DIR"
fi
echo ""

# ── .env setup ─────────────────────────────────────────────
info "Environment file..."
if [[ ! -f "$REPO_DIR/.env" ]]; then
  cp "$REPO_DIR/.env.example" "$REPO_DIR/.env"
  ok "Created .env from template (all defaults = keyless feeds work)"
else
  ok ".env already exists, skipping"
fi

# Inject port if overridden
if [[ "${OSIRIS_PORT:-3000}" != "3000" ]]; then
  sed -i "s/^OSIRIS_PORT=.*/OSIRIS_PORT=${OSIRIS_PORT}/" "$REPO_DIR/.env"
  ok "OSIRIS_PORT set to $OSIRIS_PORT in .env"
fi
echo ""

# ── Build & start ──────────────────────────────────────────
info "Building Docker image (first run takes ~3-5 min)..."
cd "$REPO_DIR"
docker compose down --remove-orphans 2>/dev/null || true
docker compose up -d --build

ok "Docker build complete"
echo ""

# Wait for health
info "Waiting for service to become healthy (up to 60s)..."
for i in $(seq 1 12); do
  sleep 5
  status=$(curl -sf http://localhost:${OSIRIS_PORT}/api/stats 2>/dev/null && echo "ok" || echo "wait")
  if [[ "$status" == "ok" ]]; then
    ok "Service healthy after ${i}s"
    break
  fi
  [[ $i -eq 12 ]] && warn "Service may still be starting; check manually with 'docker logs osiris'"
done
echo ""

# ── Systemd service ────────────────────────────────────────
info "Installing systemd user service..."
mkdir -p "$HOME/.config/systemd/user"

cat > "$HOME/.config/systemd/user/osiris.service" << UNITSVC
[Unit]
Description=OSIRIS OSINT Dashboard
After=network.target docker.service
Requires=docker.service

[Service]
Type=simple
WorkingDirectory=${REPO_DIR}
ExecStart=/usr/bin/docker compose -f ${REPO_DIR}/docker-compose.yml up
ExecStop=/usr/bin/docker compose -f ${REPO_DIR}/docker-compose.yml down
Restart=on-failure
RestartSec=10

[Install]
WantedBy=default.target
UNITSVC

systemctl --user daemon-reload
systemctl --user enable  osiris
systemctl --user restart osiris
ok "Systemd service installed & enabled"
echo ""

# ── Cloudflare Tunnel ──────────────────────────────────────
if command -v cloudflared >/dev/null 2>&1; then
  info "Registering Cloudflare Tunnel hostname..."
  
  # Try route DNS approach first
  if cloudflared tunnel route dns zb-velva "${TUNNEL_HOSTNAME}" 2>/dev/null; then
    ok "Tunnel route registered: ${TUNNEL_HOSTNAME} -> localhost:${OSIRIS_PORT}"
  else
    warn "cloudflared tunnel route failed — manual DNS registration needed"
    warn "Run: cloudflared tunnel route dns <tunnel-uuid> ${TUNNEL_HOSTNAME}"
  fi
  
  # Reload tunnel
  sudo systemctl restart cloudflared 2>/dev/null \
    || systemctl --user restart cloudflared 2>/dev/null \
    || warn "Cloudflared reload failed — check manually"
else
  warn "cloudflared not found — skip tunnel registration"
  warn "Manual step needed: add hostname mapping in Cloudflare dashboard or config.yml"
fi
echo ""

# ── Final verification ─────────────────────────────────────
info "Final verification..."
echo ""
echo "  Local health:  curl http://localhost:${OSIRIS_PORT}/api/stats"
echo "  Container:     docker ps --filter name=osiris"
echo "  Logs:          docker logs osiris --tail 30"
echo "  Service:       systemctl --user status osiris"
echo ""

# External check if we can reach it
external_url="https://${TUNNEL_HOSTNAME}"
ext_code=$(curl -s --max-time 8 -o /dev/null -w "%{http_code}" "${external_url}/api/stats" 2>/dev/null || echo "000")
if [[ "$ext_code" == "200" ]]; then
  ok "External endpoint reachable: ${external_url}"
  echo "  Stats: $(curl -s --max-time 5 "${external_url}/api/stats" | head -c 200)"
else
  warn "External endpoint not yet reachable (HTTP ${ext_code}) — tunnel may need time to propagate"
  warn "Retest with: curl -s https://${TUNNEL_HOSTNAME}/api/stats"
fi
echo ""

echo -e "${GREEN}╔══════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  ✅ OSIRIS DEPLOYMENT COMPLETE           ║${NC}"
echo -e "${GREEN}║                                          ║${NC}"
echo -e "${GREEN}║  Internal:   http://localhost:${OSIRIS_PORT}        ║${NC}"
echo -e "${GREEN}║  External:   https://${TUNNEL_HOSTNAME}  ║${NC}"
echo -e "${GREEN}║  Repo:       ${REPO_DIR}            ║${NC}"
echo -e "${GREEN}║  .env:       ${REPO_DIR}/.env           ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════╝${NC}"
echo ""
echo "Next steps:"
echo "  1. Visit https://${TUNNEL_HOSTNAME} in browser"
echo "  2. Check /api/stats to confirm feeds are populating"
echo "  3. Configure OI Forecast model key via UI (Settings → AI Key)"
echo "  4. Optional: set SCANNER_URL/KEY for active RECON features"
