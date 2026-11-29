#!/usr/bin/env bash
# make-candidates.sh - module 3.04, Part A (exam-style binary verification).
#
# Creates /opt/candidates with four Kubernetes binaries. Some are genuine copies of the binaries this
# node runs, some are not. Your job in the lab is to find out which ones match the official release
# hashes and to delete the others - without looking at this script first.
#
# Runs on: a Kubernetes node as root - the kind node (docker exec -i course-control-plane bash < this file)
#          or the kubeadm controlplane VM (sudo bash labs/3.04/make-candidates.sh).
# Idempotent: re-running it deletes /opt/candidates and builds it again.
set -euo pipefail

DIR=/opt/candidates
rm -rf "$DIR"
mkdir -p "$DIR"

# The running kube-apiserver binary, reached through the process's root filesystem in /proc.
APISERVER_PID=$(pgrep -x kube-apiserver | head -1 || true)
if [ -z "$APISERVER_PID" ]; then
  echo "kube-apiserver is not running on this node - run the script on the control-plane node" >&2
  exit 1
fi

cp "/proc/${APISERVER_PID}/root/usr/local/bin/kube-apiserver" "$DIR/kube-apiserver"   # genuine
cp /usr/bin/kubelet "$DIR/kubelet"                                                       # genuine
cp /usr/bin/kubectl "$DIR/kubectl"
printf '\x00' >> "$DIR/kubectl"                         # one extra byte: a "trojaned" binary
cp /usr/bin/kubeadm "$DIR/kube-controller-manager"      # wrong binary under a trusted name

chmod 0755 "$DIR"/*
echo "Created $DIR for Kubernetes $(kubelet --version | awk '{print $2}'):"
ls -l "$DIR"
