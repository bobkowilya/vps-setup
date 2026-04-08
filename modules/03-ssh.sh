#!/bin/bash
set -euo pipefail
# SSH hardening — keep password auth enabled
# Root login is NOT disabled here — run disable-root.sh after verifying new user access

info "Configuring SSH..."

SSHD_CONFIG="/etc/ssh/sshd_config"

# Only backup once — don't overwrite original backup on subsequent runs
if [[ ! -f "${SSHD_CONFIG}.bak" ]]; then
  cp "$SSHD_CONFIG" "${SSHD_CONFIG}.bak"
fi

sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' "$SSHD_CONFIG"
sed -i 's/^#\?PubkeyAuthentication.*/PubkeyAuthentication yes/' "$SSHD_CONFIG"

systemctl restart ssh
info "SSH configured"
info "Root login is still enabled — run disable-root.sh after verifying new user access"
