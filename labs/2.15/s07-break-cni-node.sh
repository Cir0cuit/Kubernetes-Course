#!/usr/bin/env bash
# s07-break-cni-node.sh - module 2.15, scenario 7 ("missing CNI"), kubeadm VM version.
#
# Moves the CNI configuration files out of /etc/cni/net.d on one node. containerd then reports
# "NetworkReady=false ... cni plugin not initialized", the kubelet marks the node NotReady and
# new Pods on that node cannot get an IP address.
#
# Runs on: a WORKER node of the kubeadm VM cluster (Calico or Cilium installed), as root.
#   sudo bash s07-break-cni-node.sh                                     (on worker-1)
# For kind use s07-kind-break-cni.sh instead (kindnet would put the file back by itself).
#
# Note: some CNIs rewrite their config file on their own after a while or when their node agent
# restarts. If the node turns Ready again by itself, that is the CNI self-healing - the diagnosis
# path is still the one to learn.
#
# Escape hatch: the files are in /root/lab-2.15/cni-net.d/ on the node.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo bash $0)." >&2
  exit 1
fi

shopt -s nullglob
files=(/etc/cni/net.d/*)
(( ${#files[@]} > 0 )) || { echo "/etc/cni/net.d is already empty - is a CNI installed?" >&2; exit 1; }

mkdir -p /root/lab-2.15/cni-net.d
mv "${files[@]}" /root/lab-2.15/cni-net.d/

echo "Scenario 7 is armed on $(hostname). Start from 'k get nodes' on the control plane in a minute."
