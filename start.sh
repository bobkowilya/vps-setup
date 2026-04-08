#!/bin/bash
set -euo pipefail

# =============================================================================
# Bootstrap — download repo archive and run setup
# Usage: curl -fsSL https://raw.githubusercontent.com/bobkowilya/vps-setup/master/start.sh | sudo bash
# =============================================================================

REPO_URL="https://github.com/bobkowilya/vps-setup"
ARCHIVE_URL="$REPO_URL/archive/refs/heads/master.tar.gz"
WORK_DIR="/tmp/vps-setup"

rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"

echo "Downloading setup files..."
curl -fsSL "$ARCHIVE_URL" | tar -xz -C "$WORK_DIR" --strip-components=1

bash "$WORK_DIR/setup.sh" </dev/tty
