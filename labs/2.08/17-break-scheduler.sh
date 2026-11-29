#!/usr/bin/env bash
# 17-break-scheduler.sh - Practice challenge 4: breaks kube-scheduler on purpose.
# It backs up the static Pod manifest to /root (NOT inside /etc/kubernetes/manifests/)
# and then points --kubeconfig at a file that does not exist.
#
#   kind (on your computer):   bash labs/2.08/17-break-scheduler.sh kind
#   kubeadm (on controlplane): sudo bash labs/2.08/17-break-scheduler.sh
set -euo pipefail
MANIFEST=/etc/kubernetes/manifests/kube-scheduler.yaml
CMD="cp $MANIFEST /root/kube-scheduler.yaml.bak && sed -i 's#--kubeconfig=/etc/kubernetes/scheduler.conf#--kubeconfig=/etc/kubernetes/scheduler.cnf#' $MANIFEST"
if [ "${1:-}" = "kind" ]; then
  docker exec "${CLUSTER:-course}-control-plane" sh -c "$CMD"
else
  sh -c "$CMD"
fi
echo "kube-scheduler is now broken. Good luck."
