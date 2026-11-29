#!/usr/bin/env bash
# install-falco.sh - install Falco from the official Debian/Ubuntu repository with the
# modern eBPF driver, without automatic rule updates, and start it under systemd.
# Module 3.14. Run as root on EVERY node that should be monitored (worker-1, worker-2):
#
#   sudo bash install-falco.sh
#
# Falco only sees the syscalls of the node it runs on.
set -euo pipefail

KEYRING=/usr/share/keyrings/falco-archive-keyring.gpg
FINGERPRINT=478B2FBBC75F4237B731DA4365106822B35B1B1F   # signing key since Falco 0.43.0

# 1. Repository signing key, checked against the published fingerprint
curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | gpg --dearmor --yes -o "$KEYRING"
if ! gpg --show-keys "$KEYRING" | tr -d ' ' | grep -qi "$FINGERPRINT"; then
  echo "ERROR: Falco key fingerprint does not match $FINGERPRINT" >&2
  exit 1
fi

# 2. Repository (overwrite, so re-running does not duplicate the line)
echo "deb [signed-by=$KEYRING] https://download.falco.org/packages/deb stable main" \
  > /etc/apt/sources.list.d/falcosecurity.list
apt-get update -y

# 3. Non-interactive install: modern_ebpf driver, falcoctl rule auto-update disabled
env FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf FALCOCTL_ENABLED=no \
  apt-get install -y falco

# 4. Enable the unit (creates the falco.service alias) and show its state
systemctl enable --now falco-modern-bpf.service
systemctl is-active falco-modern-bpf
falco --version 2>/dev/null | head -1   # log lines go to stderr; keep only "Falco version: ..."
