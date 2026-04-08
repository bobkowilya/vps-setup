#!/bin/bash
set -euo pipefail
# Create sudo user with interactively entered password

if id "$NEW_USER" &>/dev/null; then
  warning "User $NEW_USER already exists, skipping"
else
  info "Creating user $NEW_USER..."
  useradd -m -s /bin/bash "$NEW_USER"
  echo "$NEW_USER:$NEW_USER_PASSWORD" | chpasswd
  usermod -aG sudo "$NEW_USER"
  info "User $NEW_USER created and added to sudo"
fi

# Clear password from environment
unset NEW_USER_PASSWORD
