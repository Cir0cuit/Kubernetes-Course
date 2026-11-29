#!/usr/bin/env bash
# s09-kind-disk-pressure.sh - module 2.15, scenario 9 ("full disk"), kind version (simulated).
#
# kind nodes share your computer's Docker disk, so filling one for real would fill your computer. kind also
# switches disk eviction off (its kubelet config sets evictionHard nodefs.available: 0%). This script
# therefore SIMULATES a full disk: it raises the kubelet's nodefs.available hard eviction threshold to
# 99%, so the kubelet believes the disk is almost full. The symptoms are the real ones: DiskPressure,
# the disk-pressure taint and evicted Pods.
#
# Runs on: a kind WORKER node container, as root. From the repository root on your computer:
#   docker exec -i course-worker bash -s < labs/2.15/s09-kind-disk-pressure.sh
#
# Escape hatch: /root/lab-2.15/kubelet-config.yaml.s09 on the node.
set -euo pipefail

CFG=/var/lib/kubelet/config.yaml
grep -q '  nodefs.available: 0%' "$CFG" || {
  echo "Expected kind's '  nodefs.available: 0%' in $CFG - not a kind node, or already armed?" >&2; exit 1; }

mkdir -p /root/lab-2.15
cp -n "$CFG" /root/lab-2.15/kubelet-config.yaml.s09

sed -i 's/  nodefs.available: 0%/  nodefs.available: "99%"/' "$CFG"
systemctl restart kubelet

echo "Scenario 9 (simulated) is armed on $(hostname). Watch the node and its Pods."
