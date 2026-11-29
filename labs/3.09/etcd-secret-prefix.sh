#!/usr/bin/env bash
# etcd-secret-prefix.sh - show how ONE object is stored in etcd: encrypted (with which provider and key) or plain text.
# Module 3.09.
#
# Runs on: a kubeadm control-plane node (controlplane), as a user with sudo, or as root inside a kind node.
# Usage:   bash etcd-secret-prefix.sh <namespace> <name>                 # a Secret
#          RESOURCE=configmaps bash etcd-secret-prefix.sh kube-system kube-proxy
# Output:  k8s:enc:aescbc:v1:key1:    /registry/secrets/default/api-token
#          PLAINTEXT                  /registry/secrets/default/api-token
#
# Why --print-value-only: plain 'etcdctl get' prints the KEY on the first line and the value on the second,
# so 'strings | head -n 1' would only ever show the key path (source guide Capstone 4 erratum).
# Connection settings default to kubeadm's paths; override with the usual ETCDCTL_* variables.
set -uo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <namespace> <name>   (RESOURCE=secrets by default)" >&2
  exit 2
fi
RESOURCE="${RESOURCE:-secrets}"
KEY="/registry/${RESOURCE}/$1/$2"

SUDO=""; [[ $EUID -ne 0 ]] && SUDO="sudo"
ENDPOINTS="${ETCDCTL_ENDPOINTS:-https://127.0.0.1:2379}"
CACERT="${ETCDCTL_CACERT:-/etc/kubernetes/pki/etcd/ca.crt}"
CERT="${ETCDCTL_CERT:-/etc/kubernetes/pki/etcd/server.crt}"
KEYFILE="${ETCDCTL_KEY:-/etc/kubernetes/pki/etcd/server.key}"

command -v etcdctl >/dev/null || { echo "etcdctl not found - see labs/2.05/install-etcd-tools.sh" >&2; exit 1; }

# First 64 bytes of the stored value; non-printable bytes become '.' so bash can hold them safely.
head64=$($SUDO etcdctl --endpoints="$ENDPOINTS" --cacert="$CACERT" --cert="$CERT" --key="$KEYFILE" \
  get "$KEY" --print-value-only 2>/dev/null | head -c 64 | tr -c '[:print:]' '.')

if [[ -z "$head64" ]]; then
  printf '%-26s %s\n' "NOT FOUND" "$KEY"
  exit 1
elif [[ "$head64" =~ ^(k8s:enc:[a-z0-9]+:v[0-9]+:[^:]+:) ]]; then
  printf '%-26s %s\n' "${BASH_REMATCH[1]}" "$KEY"
else
  # Unencrypted objects start with the protobuf magic 'k8s' + a zero byte (shown here as 'k8s.').
  printf '%-26s %s\n' "PLAINTEXT" "$KEY"
fi
