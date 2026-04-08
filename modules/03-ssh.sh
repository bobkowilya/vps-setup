#!/bin/bash
set -euo pipefail
# SSH hardening — keep password auth enabled
# Root login is NOT disabled here — run disable-root.sh after verifying new user access

info "Configuring SSH..."

# Use a drop-in file with low number (01) so it takes priority over
# cloud provider defaults like 60-cloudimg-settings.conf (first-match-wins in OpenSSH)
cat > /etc/ssh/sshd_config.d/01-vps-setup.conf << 'EOF'
PasswordAuthentication yes
PubkeyAuthentication yes
EOF

systemctl restart ssh
info "SSH configured"
info "Root login is still enabled — run disable-root.sh after verifying new user access"
