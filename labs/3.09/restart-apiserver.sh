#!/usr/bin/env bash
# restart-apiserver.sh - restart the kube-apiserver static Pod and wait until it is ready again. Module 3.09.
#
# Why: the kubelet restarts kube-apiserver when its MANIFEST changes, but it does not watch
# /etc/kubernetes/enc/enc.yaml. After editing only the encryption file (rotating a key, removing identity)
# you must restart the API server yourself. This script moves the manifest out of
# /etc/kubernetes/manifests (the kubelet stops the Pod), waits until the container is gone, moves it back
# (the kubelet starts a fresh Pod) and waits for /readyz.
#
# Runs on: a kubeadm control-plane node, as root:  sudo bash restart-apiserver.sh
#          inside a kind node (already root):        bash restart-apiserver.sh
set -uo pipefail

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
MOVED=/tmp/kube-apiserver.yaml.moved
TIMEOUT="${TIMEOUT:-180}"

if [[ $EUID -ne 0 ]]; then echo "Run as root: sudo bash $0" >&2; exit 1; fi
if [[ ! -f "$MANIFEST" ]]; then
  echo "$MANIFEST not found." >&2
  [[ -f "$MOVED" ]] && echo "It is still at $MOVED from an earlier run: sudo mv $MOVED $MANIFEST" >&2
  exit 1
fi

# If anything goes wrong after the move, put the manifest back so the cluster is not left without an API server.
restore() { [[ -f "$MOVED" && ! -f "$MANIFEST" ]] && mv "$MOVED" "$MANIFEST" && echo "Manifest restored."; }
trap restore EXIT

echo "Stopping kube-apiserver (moving its manifest to $MOVED) ..."
mv "$MANIFEST" "$MOVED"
for _ in $(seq 1 60); do
  [[ -z "$(crictl ps -q --name kube-apiserver 2>/dev/null)" ]] && break
  sleep 1
done
echo "kube-apiserver container is gone."

echo "Starting kube-apiserver again ..."
mv "$MOVED" "$MANIFEST"

# Ask /readyz as the cluster admin if possible (works even when anonymous access is fully off);
# fall back to an anonymous curl (works with the default setup and with health-only anonymous access).
ready() {
  if command -v kubectl >/dev/null && [[ -f /etc/kubernetes/admin.conf ]]; then
    [[ "$(kubectl --kubeconfig /etc/kubernetes/admin.conf get --raw /readyz 2>/dev/null)" == "ok" ]]
  else
    [[ "$(curl -sk https://127.0.0.1:6443/readyz 2>/dev/null)" == "ok" ]]
  fi
}

printf 'Waiting for https://127.0.0.1:6443/readyz ... '
start=$SECONDS
while (( SECONDS - start < TIMEOUT )); do
  if ready; then
    echo "ok (after $((SECONDS - start))s)"
    exit 0
  fi
  sleep 2
done

echo "NOT READY after ${TIMEOUT}s."
echo "Find out why:  crictl ps -a --name kube-apiserver   then   crictl logs <newest-container-id> 2>&1 | tail -n 20"
echo "Typical cause: an error in /etc/kubernetes/enc/enc.yaml (key length, indentation, missing '-')."
exit 1
