#!/bin/bash
set -euo pipefail

# =============================================================================
# Disable root SSH login
# Run this ONLY after verifying that the new user can log in successfully
# =============================================================================

# --- Colors ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()    { echo -e "${GREEN}[INFO]${NC} $1"; }
warning() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

if [[ $EUID -ne 0 ]]; then
  error "Run as root: sudo bash disable-root.sh"
fi

# SUDO_USER is set when the script is run via sudo from a non-root user.
# If it's set and not root, the user is already connected via SSH with working sudo access —
# which is exactly what we need to confirm before disabling root login.
if [[ -z "${SUDO_USER:-}" || "$SUDO_USER" == "root" ]]; then
  error "Run this script as a non-root user with sudo: sudo bash disable-root.sh
This proves you have working SSH access as that user before root login is disabled."
fi

echo ""
warning "This will disable root login via SSH."
warning "Make sure you can log in as a sudo user in another session before continuing."
echo ""
read -rp "Have you verified access as the new user? (yes/no): " CONFIRM

if [[ "$CONFIRM" != "yes" ]]; then
  echo "Aborted."
  exit 0
fi

SSHD_CONFIG="/etc/ssh/sshd_config"
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' "$SSHD_CONFIG"
systemctl restart ssh

info "Root SSH login disabled."
