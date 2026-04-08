#!/bin/bash
set -euo pipefail
# Swap — 4GB with low swappiness

SWAP_SIZE="4G"

info "Configuring swap (${SWAP_SIZE})..."

if swapon --show | grep -q '/swapfile'; then
  warning "Swap already exists, skipping"
else
  fallocate -l "$SWAP_SIZE" /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile

  # Persist across reboots
  if ! grep -q '/swapfile' /etc/fstab; then
    echo '/swapfile none swap sw 0 0' >> /etc/fstab
  fi

  # Lower swappiness — default 60 is too aggressive for a server
  echo 'vm.swappiness=10' >> /etc/sysctl.d/99-swap.conf
  sysctl -p /etc/sysctl.d/99-swap.conf

  info "Swap ${SWAP_SIZE} created, swappiness=10"
fi
