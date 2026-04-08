#!/bin/bash
set -euo pipefail
# Fail2ban — copy local configs and start service

info "Configuring Fail2ban..."

CONFIGS_DIR="$SCRIPT_DIR/configs/fail2ban"

if [[ -f "$CONFIGS_DIR/fail2ban.local" ]]; then
  cp "$CONFIGS_DIR/fail2ban.local" /etc/fail2ban/fail2ban.local
  info "Copied fail2ban.local"
else
  warning "fail2ban.local not found, using defaults"
fi

if [[ -f "$CONFIGS_DIR/jail.local" ]]; then
  cp "$CONFIGS_DIR/jail.local" /etc/fail2ban/jail.local
  info "Copied jail.local"
else
  warning "jail.local not found, using defaults"
fi

systemctl enable fail2ban
systemctl restart fail2ban
info "Fail2ban started"

# =============================================================================
# Fail2ban log rotation — weekly, keep 4 weeks
# =============================================================================

info "Configuring Fail2ban log rotation..."

cat > /etc/logrotate.d/fail2ban << 'EOF'
/var/log/fail2ban.log {
    weekly
    rotate 4
    compress
    delaycompress
    missingok
    notifempty
    postrotate
        fail2ban-client flushlogs 1>/dev/null
    endscript
}
EOF

info "Fail2ban log rotation configured (weekly, 4 weeks)"
