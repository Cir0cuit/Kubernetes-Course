#!/usr/bin/env bash
# etcd-backup.sh - timestamped, verified etcd backup with retention (module 2.05, practice challenge).
#
# What it does, in order:
#   1. etcdctl snapshot save  -> /var/backups/etcd/etcd-<UTC timestamp>.db  (online, no downtime)
#   2. etcdutl snapshot status -> fails the script if the file is not a valid snapshot
#   3. archives /etc/kubernetes/pki (certificates are NOT inside the etcd snapshot)
#   4. deletes backups older than RETENTION_DAYS
#
# Runs on: controlplane, as root (cron, a systemd timer, or by hand with sudo).
# Usage:   sudo bash etcd-backup.sh
#          sudo BACKUP_DIR=/mnt/nfs/etcd RETENTION_DAYS=14 bash etcd-backup.sh
#
# Real backups must also leave the node (another host, object storage): a backup that lives only
# on the control plane disk dies with that disk.
set -euo pipefail

BACKUP_DIR="${BACKUP_DIR:-/var/backups/etcd}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
ENDPOINT="${ENDPOINT:-https://127.0.0.1:2379}"
PKI=/etc/kubernetes/pki

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (the etcd client key and the manifests are readable by root only)." >&2
  exit 1
fi

umask 077                                   # snapshots contain every Secret: owner-only files
mkdir -p "$BACKUP_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
SNAP="${BACKUP_DIR}/etcd-${STAMP}.db"

# 1. Online snapshot. Exactly ONE endpoint: etcdctl refuses a snapshot from several members.
etcdctl --endpoints="$ENDPOINT" \
  --cacert="${PKI}/etcd/ca.crt" \
  --cert="${PKI}/etcd/server.crt" \
  --key="${PKI}/etcd/server.key" \
  snapshot save "$SNAP"

# 2. Verify. A truncated or corrupt file makes etcdutl exit non-zero, and set -e stops the script.
etcdutl --write-out=table snapshot status "$SNAP"

# 3. Certificates and keys: needed to rebuild a control plane that can read the restored data.
tar czf "${BACKUP_DIR}/pki-${STAMP}.tar.gz" -C /etc/kubernetes pki

# 4. Retention: delete snapshot and pki archives older than RETENTION_DAYS days.
find "$BACKUP_DIR" -maxdepth 1 -type f \( -name 'etcd-*.db' -o -name 'pki-*.tar.gz' \) \
  -mtime +"$RETENTION_DAYS" -print -delete

echo "Backup OK: ${SNAP}"
