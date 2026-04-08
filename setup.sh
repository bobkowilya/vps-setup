#!/bin/bash
set -euo pipefail

# =============================================================================
# Ubuntu VPS Setup — Main Entry Point
# =============================================================================

# --- Colors ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()    { echo -e "${GREEN}[INFO]${NC} $1"; }
warning() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

export RED GREEN YELLOW NC
export -f info warning error

# --- Must be run as root ---
if [[ $EUID -ne 0 ]]; then
  error "Run as root: sudo bash setup.sh"
fi

# --- Resolve script directory ---
export SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Get username ---
export NEW_USER="${1:-}"
if [[ -z "$NEW_USER" ]]; then
  read -rp "New username: " NEW_USER
fi
if [[ -z "$NEW_USER" ]]; then
  error "Username cannot be empty"
fi

# --- Get password (only if user doesn't exist yet) ---
export NEW_USER_PASSWORD=""
if ! id "$NEW_USER" &>/dev/null; then
  while true; do
    read -rsp "Password for $NEW_USER: " NEW_USER_PASSWORD
    echo ""
    read -rsp "Confirm password: " NEW_USER_PASSWORD_CONFIRM
    echo ""
    if [[ "$NEW_USER_PASSWORD" == "$NEW_USER_PASSWORD_CONFIRM" ]]; then
      break
    fi
    warning "Passwords do not match, try again"
  done
  if [[ -z "$NEW_USER_PASSWORD" ]]; then
    error "Password cannot be empty"
  fi
fi

# --- Run modules ---
MODULES=(
  "01-system.sh"
  "02-user.sh"
  "03-ssh.sh"
  "04-ufw.sh"
  "05-fail2ban.sh"
  "06-docker.sh"
  "07-swap.sh"
)

for module in "${MODULES[@]}"; do
  echo ""
  echo -e "${YELLOW}--- $module ---${NC}"
  bash "$SCRIPT_DIR/modules/$module"
done

# --- Run verification ---
echo ""
echo -e "${YELLOW}--- verify.sh ---${NC}"
bash "$SCRIPT_DIR/verify.sh"
