#!/usr/bin/env bash
# s02-break-apiserver-cert-path.sh - module 2.15, scenario 2 ("wrong kube-apiserver flag value").
#
# Unlike Lab 5 Part B (an unknown flag NAME), here the flag name is valid but its VALUE points at a
# file that does not exist. kube-apiserver starts, fails to load its serving certificate and exits.
#
# Runs on: the CONTROL PLANE node, as root.
#   kubeadm VMs:  sudo bash s02-break-apiserver-cert-path.sh            (on controlplane)
#   kind:         docker exec -i course-control-plane bash -s < labs/2.15/s02-break-apiserver-cert-path.sh
#
# Escape hatch: /root/lab-2.15/kube-apiserver.yaml.s02 on the node.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo bash $0)." >&2
  exit 1
fi

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
[[ -f $MANIFEST ]] || { echo "$MANIFEST not found - run this on the control plane node." >&2; exit 1; }
grep -q -- '--tls-cert-file=/etc/kubernetes/pki/apiserver.crt$' "$MANIFEST" || {
  echo "Expected --tls-cert-file=/etc/kubernetes/pki/apiserver.crt in $MANIFEST - already broken?" >&2; exit 1; }

mkdir -p /root/lab-2.15
cp -n "$MANIFEST" /root/lab-2.15/kube-apiserver.yaml.s02

sed -i 's|--tls-cert-file=/etc/kubernetes/pki/apiserver.crt$|--tls-cert-file=/etc/kubernetes/pki/apiserver.crtt|' "$MANIFEST"

echo "Scenario 2 is armed. Wait about a minute, then try 'k get nodes'."
