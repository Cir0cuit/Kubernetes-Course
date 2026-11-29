#!/usr/bin/env bash
# lab5b-break-apiserver-flag.sh - module 2.15, Solved Lab 5 Part B ("typo in the kube-apiserver manifest").
#
# Misspells one kube-apiserver flag in the static Pod manifest. The kubelet recreates the Pod, the new
# container exits immediately with "Error: unknown flag: ...", and kubectl can no longer connect.
#
# Runs on: the CONTROL PLANE node, as root.
#   kubeadm VMs:  sudo bash lab5b-break-apiserver-flag.sh            (on controlplane)
#   kind:         docker exec -i course-control-plane bash -s < labs/2.15/lab5b-break-apiserver-flag.sh
#
# Escape hatch: /root/lab-2.15/kube-apiserver.yaml.orig on the node (copy it back into
# /etc/kubernetes/manifests/ to undo). The backup lives OUTSIDE the manifests directory on purpose:
# the kubelet would try to run every *.yaml it finds in there.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo bash $0)." >&2
  exit 1
fi

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
[[ -f $MANIFEST ]] || { echo "$MANIFEST not found - run this on the control plane node." >&2; exit 1; }
grep -q -- '--enable-bootstrap-token-auth' "$MANIFEST" || {
  echo "Flag --enable-bootstrap-token-auth not found in $MANIFEST - already broken?" >&2; exit 1; }

mkdir -p /root/lab-2.15
cp -n "$MANIFEST" /root/lab-2.15/kube-apiserver.yaml.orig

sed -i 's/--enable-bootstrap-token-auth/--enable-bootstrap-tken-auth/' "$MANIFEST"

echo "Lab 5 Part B is armed. Wait 30-60 seconds, then try 'k get nodes'."
