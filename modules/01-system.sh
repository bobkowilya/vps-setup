#!/bin/bash
set -euo pipefail
# System update and base packages

info "Updating system..."
apt-get update -q
apt-get upgrade -y -q
apt-get autoremove -y -q

info "Installing base packages..."
apt-get install -y -q \
  curl \
  wget \
  git \
  htop \
  ufw \
  fail2ban \
  ca-certificates \
  gnupg \
  lsb-release \
  unzip

info "System updated"

# =============================================================================
# Journal log limits — max 500MB on disk, keep 2 weeks
# =============================================================================

info "Configuring journald log limits..."

mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/limits.conf << 'EOF'
[Journal]
SystemMaxUse=500M
MaxRetentionSec=2week
EOF

systemctl restart systemd-journald
info "Journald configured (max 500MB, 2 weeks retention)"
