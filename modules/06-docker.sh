#!/bin/bash
set -euo pipefail
# Docker + Docker Compose plugin

info "Installing Docker..."

# Remove old versions if present
apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

# Add official Docker repository
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | gpg --yes --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" \
  | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -q
apt-get install -y -q \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin

# Allow user to run docker without sudo
usermod -aG docker "$NEW_USER"

# =============================================================================
# Docker log limits — max 10MB per file, keep 5 files (50MB per container)
# =============================================================================

info "Configuring Docker log limits..."

mkdir -p /etc/docker
cat > /etc/docker/daemon.json << 'EOF'
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "5"
  }
}
EOF

systemctl enable docker
systemctl start docker

info "Docker $(docker --version | cut -d' ' -f3 | tr -d ',') installed"
info "Docker Compose $(docker compose version --short) installed"
