#!/usr/bin/env bash
# restore-apiserver.sh - emergency undo for Task 16 of the CKS mock exam (module 3.16).
# Puts back the kube-apiserver manifest that 01-setup.sh saved on its first run.
#
# Runs on: controlplane:   bash labs/3.16/restore-apiserver.sh [--force]
#
# DANGER: if encryption at rest already worked for a while, some Secrets in etcd are now encrypted.
# The saved manifest has no --encryption-provider-config, so the API server could no longer read them.
# The script therefore checks etcd first and refuses when it finds encrypted Secrets. In that case keep
# the encryption flag and its volume, and fix the other part of your edit instead (module 3.09 shows how
# to turn encryption off safely: identity first, rewrite all Secrets, then remove the flag).
set -euo pipefail

BACKUP=/root/mock-backup-3.16/kube-apiserver.yaml
sudo test -s "$BACKUP" || { echo "No backup at $BACKUP (01-setup.sh makes it)." >&2; exit 1; }

ETCD=$(sudo crictl ps --name '^etcd$' -q | head -n 1)
if [[ -n "$ETCD" ]]; then
  n=$(sudo crictl exec "$ETCD" etcdctl \
        --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key \
        get /registry/secrets --prefix --print-value-only 2>/dev/null | grep -a -c '^k8s:enc:' || true)
  if [[ "${n:-0}" -gt 0 && "${1:-}" != "--force" ]]; then
    echo "etcd holds ${n} encrypted Secret(s). Restoring the old manifest would make them unreadable." >&2
    echo "Keep --encryption-provider-config and its mount; fix the rest by hand. (--force overrides.)" >&2
    exit 1
  fi
else
  echo "WARNING: could not find the etcd container, skipping the encryption check." >&2
fi

sudo cp /etc/kubernetes/manifests/kube-apiserver.yaml "/root/mock-backup-3.16/kube-apiserver.broken.$(date +%H%M%S).yaml"
sudo cp "$BACKUP" /etc/kubernetes/manifests/kube-apiserver.yaml
echo "Manifest restored. Waiting for the API server..."
for _ in $(seq 1 60); do
  if kubectl get --raw=/readyz >/dev/null 2>&1; then echo "API server is back."; exit 0; fi
  sleep 5
done
echo "API server not ready after 5 minutes: sudo crictl ps -a | grep kube-apiserver; sudo crictl logs <id>" >&2
exit 1
