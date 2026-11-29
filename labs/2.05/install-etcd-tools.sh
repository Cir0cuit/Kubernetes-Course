#!/usr/bin/env bash
# install-etcd-tools.sh - install etcdctl + etcdutl on a kubeadm control-plane node (module 2.05).
#
# Why: kubeadm runs etcd only as a container (static Pod), so the node itself has neither etcdctl
# nor etcdutl. Ubuntu's etcd-client package is too old and contains no etcdutl at all.
# This script downloads the official etcd release that MATCHES the etcd version your cluster runs
# (read from the static Pod manifest) and installs only the two client tools to /usr/local/bin.
#
# Runs on: controlplane (as a user with sudo). Needs: curl, tar, internet access to github.com.
# Usage:   bash install-etcd-tools.sh            # auto-detect version from the manifest
#          ETCD_VER=3.7.0 bash install-etcd-tools.sh   # force a version
#
# Safe to re-run: it simply overwrites the two binaries.
set -euo pipefail

MANIFEST=/etc/kubernetes/manifests/etcd.yaml

# 1. Which etcd version does the cluster run? The image line looks like:
#      image: registry.k8s.io/etcd:3.7.0-0
#    grep -oP with \K keeps only what follows "etcd:", and [0-9.]+ stops before the "-0" build suffix.
#    sudo is needed because kubeadm writes manifests with mode 0600 (root only).
if [[ -z "${ETCD_VER:-}" ]]; then
  ETCD_VER="$(sudo grep -oP 'image:.*etcd:\K[0-9.]+' "$MANIFEST" | head -n1 || true)"
fi
if [[ -z "${ETCD_VER}" ]]; then
  echo "Could not read the etcd version from ${MANIFEST}. Set it by hand, e.g. ETCD_VER=3.7.0 bash $0" >&2
  exit 1
fi

# 2. Which CPU architecture? Debian/Ubuntu print amd64 or arm64, which is exactly the naming the
#    etcd release assets use (etcd-v3.7.0-linux-amd64.tar.gz). Wrong arch = "Exec format error".
ARCH="$(dpkg --print-architecture)"

URL="https://github.com/etcd-io/etcd/releases/download/v${ETCD_VER}/etcd-v${ETCD_VER}-linux-${ARCH}.tar.gz"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

echo "Downloading etcd v${ETCD_VER} (${ARCH}) client tools from ${URL}"
# -f: fail on HTTP errors instead of saving an HTML error page; -L: follow GitHub's redirect.
curl -fsSL "$URL" | tar xz -C "$WORKDIR"

# 3. Install only the client tools. We do NOT install the etcd server binary: the cluster's etcd
#    keeps running from its container image.
sudo install -m 0755 \
  "${WORKDIR}/etcd-v${ETCD_VER}-linux-${ARCH}/etcdctl" \
  "${WORKDIR}/etcd-v${ETCD_VER}-linux-${ARCH}/etcdutl" \
  /usr/local/bin/

echo
etcdctl version
etcdutl version
