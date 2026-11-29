#!/usr/bin/env bash
# check-secrets-encryption.sh - list EVERY Secret (or other resource) in etcd with its storage prefix,
# then a summary. Use it to prove that 'kubectl replace' re-encrypted everything, that no Secret still uses
# an old key after a rotation, and before removing the identity provider. Module 3.09.
#
# Runs on: a kubeadm control-plane node (controlplane), as a user with sudo, or as root inside a kind node.
# Usage:   bash check-secrets-encryption.sh                               # all Secrets
#          PREFIX=/registry/configmaps/ bash check-secrets-encryption.sh  # all ConfigMaps
# Exit code: 0 when nothing is plain text, 1 otherwise (handy in scripts).
# Read-only: it changes nothing. It makes one etcdctl call per object, so it is slow on big clusters.
set -uo pipefail

PREFIX="${PREFIX:-/registry/secrets/}"
LABEL="$(basename "$PREFIX")"           # "secrets", "configmaps", ...

SUDO=""; [[ $EUID -ne 0 ]] && SUDO="sudo"
ENDPOINTS="${ETCDCTL_ENDPOINTS:-https://127.0.0.1:2379}"
CACERT="${ETCDCTL_CACERT:-/etc/kubernetes/pki/etcd/ca.crt}"
CERT="${ETCDCTL_CERT:-/etc/kubernetes/pki/etcd/server.crt}"
KEYFILE="${ETCDCTL_KEY:-/etc/kubernetes/pki/etcd/server.key}"
etcd() { $SUDO etcdctl --endpoints="$ENDPOINTS" --cacert="$CACERT" --cert="$CERT" --key="$KEYFILE" "$@"; }

command -v etcdctl >/dev/null || { echo "etcdctl not found - see labs/2.05/install-etcd-tools.sh" >&2; exit 1; }

keys=$(etcd get "$PREFIX" --prefix --keys-only) || { echo "etcdctl failed - check certificates and endpoint" >&2; exit 1; }

total=0; encrypted=0; plain=0
prefixes=""
while read -r key; do
  [[ -z "$key" ]] && continue                     # --keys-only prints a blank line after each key
  total=$((total + 1))
  head64=$(etcd get "$key" --print-value-only 2>/dev/null | head -c 64 | tr -c '[:print:]' '.')
  if [[ "$head64" =~ ^(k8s:enc:[a-z0-9]+:v[0-9]+:[^:]+:) ]]; then
    p="${BASH_REMATCH[1]}"
    encrypted=$((encrypted + 1))
    prefixes+="$p"$'\n'
  else
    p="PLAINTEXT"
    plain=$((plain + 1))
  fi
  printf '%-26s %s\n' "$p" "$key"
done <<< "$keys"

echo "Summary: ${total} ${LABEL}, ${encrypted} encrypted, ${plain} plaintext"
# One line per prefix in use, e.g. "     14 k8s:enc:aescbc:v1:key1:" - two lines here mean two keys in use.
[[ -n "$prefixes" ]] && printf '%s' "$prefixes" | sort | uniq -c
[[ $plain -eq 0 ]]
