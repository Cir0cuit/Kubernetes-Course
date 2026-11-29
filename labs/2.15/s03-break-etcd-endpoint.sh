#!/usr/bin/env bash
# s03-break-etcd-endpoint.sh - module 2.15, scenario 3 ("etcd endpoint typo").
#
# Points kube-apiserver at etcd's PEER port 2380 instead of the CLIENT port 2379 - the exact mistake
# the source guide warns about. etcd itself stays healthy; the API server cannot reach its database,
# retries for about 20 seconds and exits ("error creating storage factory ... context deadline exceeded").
#
# Runs on: the CONTROL PLANE node, as root.
#   kubeadm VMs:  sudo bash s03-break-etcd-endpoint.sh                  (on controlplane)
#   kind:         docker exec -i course-control-plane bash -s < labs/2.15/s03-break-etcd-endpoint.sh
#
# Escape hatch: /root/lab-2.15/kube-apiserver.yaml.s03 on the node.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo bash $0)." >&2
  exit 1
fi

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
[[ -f $MANIFEST ]] || { echo "$MANIFEST not found - run this on the control plane node." >&2; exit 1; }
grep -q -- '--etcd-servers=https://127.0.0.1:2379' "$MANIFEST" || {
  echo "Expected --etcd-servers=https://127.0.0.1:2379 in $MANIFEST - already broken?" >&2; exit 1; }

mkdir -p /root/lab-2.15
cp -n "$MANIFEST" /root/lab-2.15/kube-apiserver.yaml.s03

sed -i 's|--etcd-servers=https://127.0.0.1:2379|--etcd-servers=https://127.0.0.1:2380|' "$MANIFEST"

echo "Scenario 3 is armed. Wait about a minute, then try 'k get nodes'."
