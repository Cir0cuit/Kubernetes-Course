#!/usr/bin/env bash
# 99-cleanup.sh - remove everything the CKA mock exam (module 2.16) created and undo its cluster changes.
#
# Runs on: controlplane:   bash labs/2.16/99-cleanup.sh
# Keeps: the node upgrades (worker-1 stays on the new version), the Gateway API / Envoy Gateway CRDs
# (Helm never deletes CRDs it installed from a chart's crds/ directory), metrics-server and /opt/course/results.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SSH="ssh -o BatchMode=yes -o ConnectTimeout=5"
BACKUP=/opt/course/.backup

bash "$HERE/restore.sh" all || true

kubectl delete namespace t01 t02 t03 t04 t05 t06 t10 t12 t13 t14 t17 billing edge partner --ignore-not-found
kubectl delete deployment checkout -n default --ignore-not-found
kubectl delete pv logs-pv t14-pv --ignore-not-found
kubectl delete clusterrolebinding deploy-bot-node-reader --ignore-not-found
kubectl delete clusterrole node-reader --ignore-not-found
kubectl delete storageclass local-wffc --ignore-not-found
kubectl delete gatewayclass eg --ignore-not-found 2>/dev/null || true
helm -n envoy-gateway-system uninstall eg 2>/dev/null || true
kubectl delete namespace envoy-gateway-system --ignore-not-found

# Undo Task 16: put the original Corefile back and restart CoreDNS.
if [[ -s "$BACKUP/Corefile" ]]; then
  kubectl -n kube-system create configmap coredns --from-file=Corefile="$BACKUP/Corefile" \
    --dry-run=client -o yaml | kubectl apply -f -
  kubectl -n kube-system rollout restart deployment coredns
fi

# Give the default flag back to the StorageClasses that had it before the mock exam.
if [[ -s "$BACKUP/default-storageclasses.txt" ]]; then
  for sc in $(sort -u "$BACKUP/default-storageclasses.txt"); do
    kubectl annotate storageclass "$sc" storageclass.kubernetes.io/is-default-class=true --overwrite || true
  done
fi

$SSH worker-1 'sudo rm -rf /mnt/data/t05' || true
$SSH worker-2 'sudo rm -rf /mnt/t14' || true
sudo rm -rf /opt/course/0? /opt/course/1? "$BACKUP"
echo "Mock exam cleaned up. Your score sheets are still in /opt/course/results."
