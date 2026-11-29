#!/usr/bin/env bash
# 99-cleanup.sh - remove what the CKS mock exam (module 3.16) created and undo its node changes.
#
# Runs on: controlplane:   bash labs/3.16/99-cleanup.sh
#
# Undone:  all mock namespaces and cluster-scoped objects, worker-1's kubelet config and Falco local rules
#          (restored from /root/mock-backup-3.16), the Task 14 drop-in
#          /etc/falco/config.d/zz-mock-3.16-rule-matching.yaml, the AppArmor profile k8s-deny-write, vsftpd and the
#          extra UID-0 account on worker-2 (if you did not remove them during the exam).
# Kept on purpose:
#   - the kube-apiserver changes of Task 16 (anonymous restrictions, encryption at rest, auditing).
#     They are a sound baseline, and switching encryption off in the wrong order destroys Secrets.
#     Module 3.09 shows the safe order if you want to remove it.
#   - gVisor, Falco, kube-bench and the CKS tools (00-prepare-nodes.sh), the sandbox=gvisor label,
#     and /opt/course/results (your score sheets).
set -euo pipefail
SSH="ssh -o BatchMode=yes -o ConnectTimeout=5"

kubectl delete namespace billing edge partner core t04 t05 t06 t07 t10 t11 t12 t13 t14 t15 t16 --ignore-not-found
kubectl delete clusterrolebinding metrics-reader --ignore-not-found
kubectl delete runtimeclass sandboxed --ignore-not-found
kubectl delete validatingadmissionpolicybinding allowed-registries-binding --ignore-not-found
kubectl delete validatingadmissionpolicy allowed-registries --ignore-not-found
kubectl delete ingressclass exam-ingress --ignore-not-found

$SSH worker-1 'bash -s' <<'REMOTE'
set -uo pipefail
B=/root/mock-backup-3.16
sudo rm -f /etc/falco/config.d/zz-mock-3.16-rule-matching.yaml   # Task 14 solution's rule_matching drop-in
if sudo test -s $B/kubelet-config.yaml; then
  sudo cp $B/kubelet-config.yaml /var/lib/kubelet/config.yaml && sudo systemctl restart kubelet && echo "worker-1 kubelet config restored."
fi
if sudo test -e $B/falco_rules.local.yaml; then
  sudo cp $B/falco_rules.local.yaml /etc/falco/falco_rules.local.yaml && sudo systemctl restart falco-modern-bpf && echo "Falco local rules restored."
fi
if sudo aa-status 2>/dev/null | grep -q k8s-deny-write; then
  for f in /etc/apparmor.d/k8s-deny-write /opt/course/07/k8s-deny-write; do
    sudo test -e "$f" && { sudo apparmor_parser -R "$f" && break; }
  done
fi
sudo rm -f /etc/apparmor.d/k8s-deny-write
sudo rm -rf /opt/course
REMOTE

$SSH worker-2 'bash -s' <<'REMOTE'
set -uo pipefail
export DEBIAN_FRONTEND=noninteractive
sudo -E apt-get purge -y -qq vsftpd >/dev/null 2>&1 && echo "vsftpd purged on worker-2." || true
getent passwd svc-backup >/dev/null && sudo userdel -f svc-backup && echo "svc-backup removed on worker-2." || true
REMOTE

rm -rf /opt/course/0? /opt/course/1? 2>/dev/null || true
echo "Mock exam cleaned up. Your score sheets are still in /opt/course/results."
echo "Task 16's API server settings were kept on purpose (see the header of this script)."
