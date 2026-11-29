#!/usr/bin/env bash
# lab5a-break-kubelet-port.sh - module 2.15, Solved Lab 5 Part A ("maintenance script gone wrong").
#
# Simulates a maintenance script that rewrote the kubelet's kubeconfig so it talks to the API server
# on port 6444 instead of 6443. The node goes NotReady about 50 seconds later
# (kube-controller-manager --node-monitor-grace-period, default 50s).
#
# Runs on: a WORKER node, as root.
#   kubeadm VMs:  copy to worker-1, then:   sudo bash lab5a-break-kubelet-port.sh
#   kind:         from the repo root on your computer:
#                 docker exec -i course-worker bash -s < labs/2.15/lab5a-break-kubelet-port.sh
#
# Escape hatch (only if you are completely stuck): the original file is saved in
# /root/lab-2.15/kubelet.conf.orig on the node.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo bash $0)." >&2
  exit 1
fi

CONF=/etc/kubernetes/kubelet.conf
[[ -f $CONF ]] || { echo "$CONF not found - is this a kubeadm/kind node?" >&2; exit 1; }
grep -q ':6443' "$CONF" || { echo "No ':6443' in $CONF - already broken, or a non-default port." >&2; exit 1; }

mkdir -p /root/lab-2.15
cp -n "$CONF" /root/lab-2.15/kubelet.conf.orig      # -n: never overwrite an earlier, good backup

# The "maintenance script" bug: wrong API server port.
sed -i 's/:6443/:6444/' "$CONF"
systemctl restart kubelet

echo "Lab 5 Part A is armed on $(hostname). Wait about a minute, then start from 'k get nodes' on the control plane."
