#!/usr/bin/env bash
# s09-fill-disk.sh - module 2.15, scenario 9 ("full disk"), kubeadm VM version.
#
# Fills the filesystem that holds /var/lib/kubelet and /var/lib/containerd on a WORKER until only
# about 5% is free. That is below the kubelet's default hard eviction thresholds on Linux
# (nodefs.available<10%, imagefs.available<15%), so the kubelet reports DiskPressure, the node gets
# the taint node.kubernetes.io/disk-pressure:NoSchedule, unused images are garbage-collected and
# then Pods are evicted.
#
# Runs on: a WORKER node VM, as root.   sudo bash s09-fill-disk.sh      (on worker-1)
# NEVER run it on controlplane (etcd stops accepting writes on a full disk) and NEVER inside a kind
# node container (a kind node shares your computer's Docker disk). For kind use s09-kind-disk-pressure.sh.
#
# The filler file has a boring name on purpose - finding it is part of the exercise.
# Escape hatch: the path is recorded in /root/lab-2.15/filler-path on the node.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo bash $0)." >&2
  exit 1
fi
if [[ -d /etc/kubernetes/manifests ]] && ls /etc/kubernetes/manifests/kube-apiserver.yaml >/dev/null 2>&1; then
  echo "This looks like a control plane node. Run it on a worker." >&2
  exit 1
fi
if [[ -d /kind ]]; then                      # kind node images keep their helpers in /kind
  echo "This looks like a kind node container. Use s09-kind-disk-pressure.sh instead." >&2
  exit 1
fi

TARGET_DIR=/var/lib/kubelet
# df in 1K blocks: total size and available space of the filesystem holding TARGET_DIR.
read -r size_kb avail_kb < <(df --output=size,avail -k "$TARGET_DIR" | tail -1)
keep_kb=$(( size_kb * 5 / 100 ))            # leave ~5% free
fill_kb=$(( avail_kb - keep_kb ))
(( fill_kb > 0 )) || { echo "Disk is already below 5% free." >&2; exit 1; }

FILLER=/var/tmp/.cache-$(date +%s).img       # an innocent-looking name
fallocate -l "$(( fill_kb * 1024 ))" "$FILLER"

mkdir -p /root/lab-2.15
echo "$FILLER" > /root/lab-2.15/filler-path

echo "Scenario 9 is armed on $(hostname). Watch the node and its Pods from the control plane."
