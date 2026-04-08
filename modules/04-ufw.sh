#!/bin/bash
set -euo pipefail
# Firewall — allow SSH, HTTP, HTTPS

info "Configuring UFW..."

ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp   comment 'SSH'
ufw allow 80/tcp   comment 'HTTP'
ufw allow 443/tcp  comment 'HTTPS'
ufw --force enable

info "UFW enabled: ports 22, 80, 443 open"
