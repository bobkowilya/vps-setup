#!/bin/bash
set -euo pipefail

# =============================================================================
# Verification — checks that all setup steps completed successfully
# Can be run independently at any time
# =============================================================================

# --- Colors ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASS=0
FAIL=0

ok()   { echo -e "${GREEN}[PASS]${NC} $1"; PASS=$((PASS+1)); }
fail() { echo -e "${RED}[FAIL]${NC} $1"; FAIL=$((FAIL+1)); }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

# =============================================================================
# Input
# =============================================================================

NEW_USER="${NEW_USER:-}"
if [[ -z "$NEW_USER" ]]; then
  read -rp "Username to verify: " NEW_USER
fi

# =============================================================================
# User — check user exists, has sudo and docker group membership
# =============================================================================

echo ""
echo "=== User ==="

if id "$NEW_USER" &>/dev/null; then
  ok "User $NEW_USER exists"
else
  fail "User $NEW_USER does not exist"
fi

# sudo group allows running commands as root via sudo
if groups "$NEW_USER" | grep -q '\bsudo\b'; then
  ok "User $NEW_USER is in sudo group"
else
  fail "User $NEW_USER is NOT in sudo group"
fi

# docker group allows running docker without sudo
if groups "$NEW_USER" | grep -q '\bdocker\b'; then
  ok "User $NEW_USER is in docker group"
else
  fail "User $NEW_USER is NOT in docker group"
fi

# =============================================================================
# SSH — check service is running and auth settings are correct
# =============================================================================

echo ""
echo "=== SSH ==="

if systemctl is-active --quiet ssh; then
  ok "SSH service is running"
else
  fail "SSH service is not running"
fi

# Password auth must be enabled since we don't use SSH keys
if sshd -T 2>/dev/null | grep -q "passwordauthentication yes"; then
  ok "Password authentication is enabled"
else
  fail "Password authentication is not enabled"
fi

# Root login — warn if still enabled (disable-root.sh not yet run)
ROOT_LOGIN=$(sshd -T 2>/dev/null | grep "^permitrootlogin" | awk '{print $2}')
if [[ "$ROOT_LOGIN" == "no" ]]; then
  ok "Root login is disabled"
else
  warn "Root login is: $ROOT_LOGIN (run disable-root.sh when ready)"
fi

# =============================================================================
# UFW — check firewall is active and required ports are open
# =============================================================================

echo ""
echo "=== UFW ==="

if ufw status | grep -q "Status: active"; then
  ok "UFW is active"
else
  fail "UFW is not active"
fi

# Required ports: 22 (SSH), 80 (HTTP), 443 (HTTPS)
for port in 22 80 443; do
  if ufw status | grep -q "^${port}/tcp"; then
    ok "Port $port/tcp is open"
  else
    fail "Port $port/tcp is not open"
  fi
done

# =============================================================================
# Fail2ban — check service is running and sshd jail is active
# =============================================================================

echo ""
echo "=== Fail2ban ==="

if systemctl is-active --quiet fail2ban; then
  ok "Fail2ban is running"
else
  fail "Fail2ban is not running"
fi

# sshd jail bans IPs after too many failed SSH login attempts
if fail2ban-client status sshd &>/dev/null; then
  ok "Fail2ban sshd jail is active"
else
  fail "Fail2ban sshd jail is not active"
fi

# =============================================================================
# Docker — check daemon is running, compose plugin works, containers can start
# =============================================================================

echo ""
echo "=== Docker ==="

if systemctl is-active --quiet docker; then
  ok "Docker is running"
else
  fail "Docker is not running"
fi

if docker compose version &>/dev/null; then
  ok "Docker Compose plugin is available"
else
  fail "Docker Compose plugin is not available"
fi

# Run hello-world to verify Docker can pull images and start containers
if docker run --rm hello-world &>/dev/null; then
  ok "Docker can run containers"
else
  fail "Docker cannot run containers"
fi

# =============================================================================
# Swap — check swapfile is mounted and swappiness is tuned
# =============================================================================

echo ""
echo "=== Swap ==="

if swapon --show | grep -q '/swapfile'; then
  SWAP_SIZE=$(swapon --show --noheadings | awk '{print $3}')
  ok "Swap is active ($SWAP_SIZE)"
else
  fail "Swap is not active"
fi

# Swappiness controls how aggressively the kernel uses swap (10 = conservative)
SWAPPINESS=$(cat /proc/sys/vm/swappiness)
if [[ "$SWAPPINESS" -le 10 ]]; then
  ok "Swappiness is $SWAPPINESS"
else
  warn "Swappiness is $SWAPPINESS (expected 10)"
fi

# =============================================================================
# Summary
# =============================================================================

echo ""
echo "=============================="
if [[ $FAIL -eq 0 ]]; then
  echo -e "${GREEN} All checks passed ($PASS/$((PASS+FAIL)))${NC}"
else
  echo -e "${RED} $FAIL check(s) failed, $PASS/$((PASS+FAIL)) passed${NC}"
fi
echo "=============================="
echo ""

if [[ $FAIL -gt 0 ]]; then
  exit 1
fi
