#!/usr/bin/env bash
# break-task08.sh - starting state of Task 8 (module 2.16). Run it when you REACH Task 8, not before.
#
# Runs on: controlplane:   bash labs/2.16/break-task08.sh
# It breaks worker-2 over SSH. Do not read the commands below before you have solved the task:
# finding the fault is the exercise.
# Undo without solving: bash labs/2.16/restore.sh 08
set -euo pipefail
SSH="ssh -o BatchMode=yes -o ConnectTimeout=5"

$SSH worker-2 'sudo bash -s' <<'EOF'
set -euo pipefail
mkdir -p /root/mock-backup
cp -n /var/lib/kubelet/config.yaml /root/mock-backup/kubelet-config.yaml   # -n: keep the first, clean copy
sed -i 's#clientCAFile: /etc/kubernetes/pki/ca.crt#clientCAFile: /etc/kubernetes/pki/ca-cert.crt#' /var/lib/kubelet/config.yaml
systemctl disable --now kubelet
EOF
echo "Task 8 is ready. The node needs about a minute to show NotReady."
