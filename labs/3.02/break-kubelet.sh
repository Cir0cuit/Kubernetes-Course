#!/usr/bin/env bash
# break-kubelet.sh - creates finding (2) of Solved Lab 6 (module 3.02) on ONE node.
#
# Runs on: worker-1 (or a kind worker: docker exec -it course-worker bash), as root:
#   sudo bash break-kubelet.sh
#
# It makes the kubelet INSECURE on purpose:
#   authentication.anonymous.enabled: true   (anyone may talk to :10250)
#   authorization.mode: AlwaysAllow          (and may do anything there, incl. running commands)
#   readOnlyPort: 10255                      (plain-HTTP, unauthenticated read API)
#
# A pristine copy of the config is saved first to /root/kubelet-config.yaml.orig
# (outside /var/lib/kubelet, never next to the live file). Restore it with:
#   sudo cp /root/kubelet-config.yaml.orig /var/lib/kubelet/config.yaml && sudo systemctl restart kubelet
#
# Lab use only. Never run this on a cluster you care about.
set -euo pipefail

CFG=/var/lib/kubelet/config.yaml

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo bash $0" >&2
  exit 1
fi
[[ -f "$CFG" ]] || { echo "$CFG not found - is this a kubeadm node?" >&2; exit 1; }

# Keep the very first original; do not overwrite it on a second run.
[[ -f /root/kubelet-config.yaml.orig ]] || cp "$CFG" /root/kubelet-config.yaml.orig

# 1) anonymous: the line after "  anonymous:" is "    enabled: false" in a kubeadm config.
sed -i '/^  anonymous:$/{n;s/enabled: false/enabled: true/}' "$CFG"

# 2) authorization mode Webhook -> AlwaysAllow (only the top-level authorization.mode line).
sed -i 's/^  mode: Webhook$/  mode: AlwaysAllow/' "$CFG"

# 3) read-only port: drop any existing line, then add ours at top level.
sed -i '/^readOnlyPort:/d' "$CFG"
echo 'readOnlyPort: 10255' >> "$CFG"

systemctl restart kubelet
sleep 5
systemctl is-active kubelet

echo
echo "Kubelet is now deliberately insecure. Relevant settings:"
grep -n -A1 -E '^  anonymous:|^authorization:|^readOnlyPort' "$CFG"
echo
echo "Listening ports (expect 10250 and 10255):"
ss -tlnp | grep -E ':(10250|10255)\b' || true
