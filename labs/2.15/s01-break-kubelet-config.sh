#!/usr/bin/env bash
# s01-break-kubelet-config.sh - module 2.15, scenario 1 ("broken kubelet config").
#
# Introduces a one-character typo into the kubelet's own configuration file
# /var/lib/kubelet/config.yaml. The kubelet process can no longer start: systemd keeps restarting it
# and it exits every time. The node goes NotReady about 50 seconds later.
#
# Runs on: a WORKER node, as root.
#   kubeadm VMs:  sudo bash s01-break-kubelet-config.sh                 (on worker-2)
#   kind:         docker exec -i course-worker2 bash -s < labs/2.15/s01-break-kubelet-config.sh
#
# Escape hatch: /root/lab-2.15/kubelet-config.yaml.orig on the node.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo bash $0)." >&2
  exit 1
fi

CFG=/var/lib/kubelet/config.yaml
[[ -f $CFG ]] || { echo "$CFG not found - is this a kubeadm/kind node?" >&2; exit 1; }
grep -q 'clientCAFile: /etc/kubernetes/pki/ca.crt$' "$CFG" || {
  echo "Expected 'clientCAFile: /etc/kubernetes/pki/ca.crt' in $CFG - already broken?" >&2; exit 1; }

mkdir -p /root/lab-2.15
cp -n "$CFG" /root/lab-2.15/kubelet-config.yaml.orig

# ca.crt -> ca.cert : the file the kubelet is told to load does not exist.
sed -i 's|clientCAFile: /etc/kubernetes/pki/ca.crt$|clientCAFile: /etc/kubernetes/pki/ca.cert|' "$CFG"
systemctl restart kubelet || true    # the restart itself "succeeds"; the process dies a moment later

echo "Scenario 1 is armed on $(hostname). Start from 'k get nodes' on the control plane."
