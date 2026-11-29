#!/usr/bin/env bash
# s04-break-scheduler.sh - module 2.15, scenario 4 ("scheduler down").
#
# Misspells the kubeconfig path the kube-scheduler uses to talk to the API server. The scheduler
# crash-loops; the API server keeps working, so kubectl works but every NEW Pod stays Pending with
# no node and no events.
#
# Runs on: the CONTROL PLANE node, as root.
#   kubeadm VMs:  sudo bash s04-break-scheduler.sh                      (on controlplane)
#   kind:         docker exec -i course-control-plane bash -s < labs/2.15/s04-break-scheduler.sh
#
# Escape hatch: /root/lab-2.15/kube-scheduler.yaml.orig on the node.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo bash $0)." >&2
  exit 1
fi

MANIFEST=/etc/kubernetes/manifests/kube-scheduler.yaml
[[ -f $MANIFEST ]] || { echo "$MANIFEST not found - run this on the control plane node." >&2; exit 1; }
grep -q -- '--kubeconfig=/etc/kubernetes/scheduler.conf' "$MANIFEST" || {
  echo "Expected --kubeconfig=/etc/kubernetes/scheduler.conf in $MANIFEST - already broken?" >&2; exit 1; }

mkdir -p /root/lab-2.15
cp -n "$MANIFEST" /root/lab-2.15/kube-scheduler.yaml.orig

# Only the --kubeconfig flag; the volume mount and the two auth kubeconfig flags stay correct.
sed -i 's|--kubeconfig=/etc/kubernetes/scheduler.conf|--kubeconfig=/etc/kubernetes/schedular.conf|' "$MANIFEST"

echo "Scenario 4 is armed. Create a Pod in a minute and watch what happens to it."
