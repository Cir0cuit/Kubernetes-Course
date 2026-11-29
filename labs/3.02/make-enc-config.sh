#!/usr/bin/env bash
# make-enc-config.sh - writes /etc/kubernetes/enc/enc.yaml for Capstone 4 (module 3.02).
# Module 3.09 explains encryption at rest in depth.
#
# Runs on: controlplane, as root:   sudo bash make-enc-config.sh
#
# Provider: aescbc with key name key1, because the source guide's capstone expects the prefix
# k8s:enc:aescbc:v1:key1: in etcd. The Kubernetes docs mark aescbc "not recommended" (CBC padding
# oracle) and recommend KMS v2 for production; aescbc is fine for learning and still appears in the
# official how-to. To try secretbox instead, run with PROVIDER=secretbox (prefix k8s:enc:secretbox:v1:key1:).
set -euo pipefail

PROVIDER="${PROVIDER:-aescbc}"
DIR=/etc/kubernetes/enc
FILE=$DIR/enc.yaml

if [[ $EUID -ne 0 ]]; then echo "Run as root: sudo bash $0" >&2; exit 1; fi
if [[ -f "$FILE" ]]; then
  echo "$FILE already exists - not overwriting (losing the key makes existing Secrets unreadable)." >&2
  exit 1
fi

mkdir -p "$DIR"
chmod 700 "$DIR"
KEY=$(head -c 32 /dev/urandom | base64)   # 32 random bytes = AES-256 / secretbox key

cat > "$FILE" <<EOF
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
- resources:
  - secrets
  providers:
  - ${PROVIDER}:            # first provider = used for every new write
      keys:
      - name: key1
        secret: ${KEY}
  - identity: {}            # still able to READ Secrets written before encryption was on
EOF
chmod 600 "$FILE"
echo "Wrote $FILE (provider ${PROVIDER}, key key1). Back up this file securely: it holds the key."
