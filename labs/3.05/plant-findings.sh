#!/usr/bin/env bash
# plant-findings.sh - deliberately weakens a lab node so you can practise finding and fixing
# host-level problems (module 3.05, Hands-on lab 1). NEVER run this on a machine you care about.
#
# Runs on: worker-1 (a kubeadm lab VM running Ubuntu 24.04), as root:
#   sudo bash plant-findings.sh
#
# What it plants (the lab tells you to find these WITHOUT reading this file first):
#   1. an unneeded web server (apache2) listening on port 80 on every interface
#   2. a second root account: a user with UID 0
#   3. a sudoers drop-in that gives a normal user password-less root
#   4. an extra member of the sudo group
#   5. an sshd drop-in that allows root login and password logins
# Idempotent: running it twice gives the same result.
set -euo pipefail

[[ "$(id -u)" -eq 0 ]] || { echo "ERROR: run as root (sudo bash $0)" >&2; exit 1; }
grep -q 'VERSION_ID="24.04"' /etc/os-release || echo "WARNING: written for Ubuntu 24.04; continuing anyway" >&2

export DEBIAN_FRONTEND=noninteractive

# 1. Unneeded daemon
apt-get update -qq
apt-get install -y -qq apache2 >/dev/null
systemctl enable --now apache2 >/dev/null 2>&1

# 2. Hidden root-equivalent account (UID 0, non-unique)
if ! getent passwd sysbackup >/dev/null; then
  useradd -o -u 0 -g 0 -M -d /root -s /bin/bash -c "backup service" sysbackup
fi

# 3. Password-less sudo for an intern
getent passwd intern >/dev/null || useradd -m -s /bin/bash intern
echo 'intern ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/50-intern
chmod 0440 /etc/sudoers.d/50-intern

# 4. Extra sudo group member
getent passwd deploy >/dev/null || useradd -m -s /bin/bash deploy
usermod -aG sudo deploy

# 5. Weak SSH settings (a "legacy" drop-in that sorts before the cloud-image defaults)
cat > /etc/ssh/sshd_config.d/10-legacy.conf <<'EOF'
# added by an old provisioning script
PermitRootLogin yes
PasswordAuthentication yes
X11Forwarding yes
EOF
sshd -t
systemctl restart ssh

echo "Findings planted on $(hostname). Continue with Step 2."
