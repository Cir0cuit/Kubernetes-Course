#!/usr/bin/env bash
# break-task17.sh - starting state of Task 17 (module 2.16). Run it when you REACH Task 17, not before:
# from this moment on, no new Pod in the cluster gets scheduled until you fix the fault.
#
# Runs on: controlplane:   bash labs/2.16/break-task17.sh
# Do not read the commands below before you have solved the task.
# Undo without solving: bash labs/2.16/restore.sh 17
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST=/etc/kubernetes/manifests/kube-scheduler.yaml

sudo mkdir -p /root/mock-backup                          # backups live OUTSIDE the manifests directory
sudo cp -n "$MANIFEST" /root/mock-backup/kube-scheduler.yaml
sudo sed -i 's#--kubeconfig=/etc/kubernetes/scheduler.conf#--kubeconfig=/etc/kubernetes/scheduler.cfg#' "$MANIFEST"

# The kubelet re-reads the manifest directory about every 20 seconds. Wait until the old scheduler
# container is gone (two empty checks in a row), so the healthy scheduler cannot place the new Pods.
echo "Waiting for the kubelet to pick up the change (up to 2 minutes)..."
empty=0
for _ in $(seq 1 40); do
  if [[ -z "$(sudo crictl ps --name kube-scheduler -q 2>/dev/null)" ]]; then
    empty=$((empty + 1)); [[ $empty -ge 2 ]] && break
  else
    empty=0
  fi
  sleep 3
done

kubectl apply -f "$HERE/setup/t17-pending-app.yaml"
echo "Task 17 is ready."
