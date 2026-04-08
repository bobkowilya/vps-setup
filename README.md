# VPS Setup

Automated Ubuntu VPS configuration script for Docker-based deployments.  
Sets up a secure, production-ready server from scratch in a single command.

---

## What Gets Configured

- **User** — new sudo user with password set interactively
- **SSH** — password and key auth enabled, root login disabled separately
- **Firewall** — UFW with ports 22, 80, 443 open
- **Fail2ban** — SSH brute-force protection, 24h ban, weekly log rotation
- **Docker** — latest Docker CE + Compose plugin, container log limits
- **Swap** — 4GB swapfile, swappiness tuned for server use
- **Logs** — journald capped at 500MB, 2 weeks retention

---

## Quick Start

```bash
curl -fsSL https://raw.githubusercontent.com/bobkowilya/vps-setup/master/start.sh | sudo bash
```

After setup, log in as the new user in a **separate session** to verify access, then disable root SSH login:

```bash
sudo bash /tmp/vps-setup/disable-root.sh
```

> Root login is intentionally left enabled during setup so you don't lose access if something goes wrong.

---

## Modules

| Module           | Description                                                        |
|------------------|--------------------------------------------------------------------|
| `01-system.sh`   | System update, base packages, journald limits (500MB / 2 weeks)   |
| `02-user.sh`     | Creates sudo user, password entered interactively                  |
| `03-ssh.sh`      | Enables password + key auth, backs up original sshd_config         |
| `04-ufw.sh`      | Enables firewall, opens ports 22, 80, 443                          |
| `05-fail2ban.sh` | Copies local configs, starts service, configures log rotation      |
| `06-docker.sh`   | Installs Docker + Compose plugin, sets log limits (10MB × 5 files) |
| `07-swap.sh`     | Creates 4GB swapfile, sets swappiness to 10                        |

### Fail2ban Settings

| Setting            | Value      |
|--------------------|------------|
| Ban duration       | 24 hours   |
| Detection window   | 5 minutes  |
| Max failed retries | 5 attempts |
| Log level          | NOTICE     |

---

## Verification

Run at any time to check that everything is configured correctly:

```bash
sudo bash /tmp/vps-setup/verify.sh
```

| Section   | Checks                                                              |
|-----------|---------------------------------------------------------------------|
| User      | Exists, in `sudo` and `docker` groups                              |
| SSH       | Service running, password auth enabled, root login status           |
| UFW       | Active, ports 22 / 80 / 443 open                                   |
| Fail2ban  | Service running, sshd jail active                                  |
| Docker    | Daemon running, Compose available, containers can start            |
| Swap      | Swapfile mounted, swappiness correct                               |

---

## Repository Structure

```
start.sh            # Downloads repo and runs setup (no git required)
setup.sh            # Main entry point — runs all modules in order
disable-root.sh     # Run separately after verifying new user access
verify.sh           # Verifies all setup steps completed correctly
modules/
  01-system.sh
  02-user.sh
  03-ssh.sh
  04-ufw.sh
  05-fail2ban.sh
  06-docker.sh
  07-swap.sh
configs/
  fail2ban/
    fail2ban.local  # Log level, DB purge settings
    jail.local      # Ban rules and sshd jail config
```
