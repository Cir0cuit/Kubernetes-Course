#!/usr/bin/env bash
# restore.sh - undo the break scripts of the CKA mock exam (module 2.16) without solving the task.
#
# Runs on: controlplane:
#   bash labs/2.16/restore.sh 08     # worker-2 kubelet back to the original config, enabled and started
#   bash labs/2.16/restore.sh 17     # original kube-scheduler manifest back in place
#   bash labs/2.16/restore.sh all    # both
# Use it when you skipped Task 8 or 17 and a later task needs a healthy cluster, or after the exam.
set -euo pipefail
SSH="ssh -o BatchMode=yes -o ConnectTimeout=5"

restore08() {
  $SSH worker-2 'sudo bash -s' <<'EOF'
set -euo pipefail
if [[ -f /root/mock-backup/kubelet-config.yaml ]]; then
  cp /root/mock-backup/kubelet-config.yaml /var/lib/kubelet/config.yaml
fi
systemctl enable --now kubelet
rm -rf /root/mock-backup
EOF
  echo "worker-2 kubelet restored."
}

restore17() {
  if sudo test -f /root/mock-backup/kube-scheduler.yaml; then
    # Copy to /tmp first and move into place, so the kubelet never sees a half-written file.
    sudo cp /root/mock-backup/kube-scheduler.yaml /tmp/kube-scheduler.yaml
    sudo mv /tmp/kube-scheduler.yaml /etc/kubernetes/manifests/kube-scheduler.yaml
  fi
  sudo rm -rf /root/mock-backup
  echo "kube-scheduler manifest restored. The scheduler is back within about 30 seconds."
}

case "${1:-}" in
  08|8) restore08 ;;
  17)   restore17 ;;
  all)  restore08; restore17 ;;
  *)    echo "Usage: $0 08|17|all" >&2; exit 1 ;;
esac
