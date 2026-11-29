#!/usr/bin/env bash
# kind-install-etcd-tools.sh - put etcdctl + etcdutl inside a kind control-plane node (module 2.05).
#
# kind nodes are Docker containers built by kubeadm, so etcd runs there exactly as on a kubeadm VM
# (static Pod, /etc/kubernetes/manifests/etcd.yaml, data in /var/lib/etcd). The node image does not
# ship the etcd client tools, and it may have no curl, so this script downloads them on YOUR COMPUTER
# and copies them into the node with `docker cp`.
#
# Runs on: your computer (Linux, macOS, or WSL2 on Windows). Needs: docker, curl, tar.
# Usage:   bash labs/2.05/kind-install-etcd-tools.sh                 # node: course-control-plane
#          NODE=mycluster-control-plane bash labs/2.05/kind-install-etcd-tools.sh
set -euo pipefail

NODE="${NODE:-course-control-plane}"

# The etcd version the cluster runs, read from the manifest inside the node.
ETCD_VER="${ETCD_VER:-$(docker exec "$NODE" grep -oP 'image:.*etcd:\K[0-9.]+' /etc/kubernetes/manifests/etcd.yaml | head -n1)}"
# The node's CPU architecture (kind node images are Debian-based, so dpkg exists).
# On an Apple Silicon Mac this is arm64; on most PCs amd64. It must match, or the binaries won't run.
ARCH="$(docker exec "$NODE" dpkg --print-architecture)"

URL="https://github.com/etcd-io/etcd/releases/download/v${ETCD_VER}/etcd-v${ETCD_VER}-linux-${ARCH}.tar.gz"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

echo "Node ${NODE}: etcd v${ETCD_VER}, arch ${ARCH}"
curl -fsSL "$URL" | tar xz -C "$WORKDIR"

for tool in etcdctl etcdutl; do
  docker cp "${WORKDIR}/etcd-v${ETCD_VER}-linux-${ARCH}/${tool}" "${NODE}:/usr/local/bin/${tool}"
done

docker exec "$NODE" etcdctl version
docker exec "$NODE" etcdutl version
echo "Done. Open a shell in the node with: docker exec -it ${NODE} bash"
