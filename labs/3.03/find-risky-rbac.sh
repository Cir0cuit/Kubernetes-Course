#!/usr/bin/env bash
# find-risky-rbac.sh - a quick RBAC risk report that needs ONLY kubectl, awk and grep (module 3.03).
#
# Usage (on your computer for kind, or on controlplane for kubeadm VMs; you need cluster-admin):
#   bash labs/3.03/find-risky-rbac.sh                # ServiceAccounts in all namespaces except kube-system
#   bash labs/3.03/find-risky-rbac.sh finance        # only ServiceAccounts in one namespace
#   INCLUDE_SYSTEM=1 bash labs/3.03/find-risky-rbac.sh   # also check kube-system controllers
#
# Part 3 runs one `kubectl auth can-i` per check per ServiceAccount, so it takes a while on big
# clusters. Namespaced checks run in the ServiceAccount's OWN namespace (plus one cluster-wide
# Secret check). A RoleBinding that gives an SA rights in ANOTHER namespace is not detected here;
# part 1 and a look at `k get rolebindings -A -o wide` cover that.
#
# It prints:
#   1. every ClusterRoleBinding and RoleBinding that grants cluster-admin
#   2. non-system Roles/ClusterRoles that contain a "*" in verbs, resources or apiGroups
#   3. for every ServiceAccount: which dangerous actions `kubectl auth can-i` says it may perform
# Default system:* roles and kube-system ServiceAccounts are expected to have some of these rights;
# investigate everything else.
set -euo pipefail

NS_FILTER="${1:-}"

echo "== 1. Bindings to cluster-admin ======================================="
kubectl get clusterrolebindings -o wide | awk 'NR==1 || $2=="ClusterRole/cluster-admin"'
echo
kubectl get rolebindings -A -o wide 2>/dev/null | awk 'NR==1 || $3=="ClusterRole/cluster-admin"'
echo

echo "== 2. Wildcards in non-system roles ==================================="
kubectl get clusterroles -o custom-columns='KIND:.kind,NAME:.metadata.name,APIGROUPS:.rules[*].apiGroups,VERBS:.rules[*].verbs,RESOURCES:.rules[*].resources' --no-headers \
  | grep -v ' system:' | grep -F '*' | awk '{print $1"/"$2}' || echo "(none)"
kubectl get roles -A -o custom-columns='NS:.metadata.namespace,NAME:.metadata.name,APIGROUPS:.rules[*].apiGroups,VERBS:.rules[*].verbs,RESOURCES:.rules[*].resources' --no-headers 2>/dev/null \
  | grep -v ' system:' | grep -F '*' | awk '{print "Role/"$1"/"$2}' || echo "(none)"
echo

echo "== 3. Dangerous permissions per ServiceAccount ========================"
# Each check: "<verb> <resource> [extra kubectl auth can-i flags]"
# Namespaced checks are evaluated in the SA's own namespace; cluster-scoped ones ignore -n.
CHECKS=(
  "list secrets -A"
  "get secrets"
  "list secrets"
  "create pods --subresource=exec"
  "create pods --subresource=attach"
  "create pods"
  "create deployments.apps"
  "escalate roles"
  "bind roles"
  "escalate clusterroles"
  "bind clusterroles"
  "create rolebindings"
  "create clusterrolebindings"
  "impersonate users"
  "impersonate groups"
  "impersonate serviceaccounts"
  "create serviceaccounts --subresource=token"
  "get nodes --subresource=proxy"
  "update certificatesigningrequests --subresource=approval"
  "patch namespaces"
  "create persistentvolumes"
  "update mutatingwebhookconfigurations.admissionregistration.k8s.io"
)

if [[ -n "$NS_FILTER" ]]; then
  SAS=$(kubectl get sa -n "$NS_FILTER" -o jsonpath='{range .items[*]}{.metadata.namespace}{":"}{.metadata.name}{"\n"}{end}')
else
  SAS=$(kubectl get sa -A -o jsonpath='{range .items[*]}{.metadata.namespace}{":"}{.metadata.name}{"\n"}{end}')
  if [[ -z "${INCLUDE_SYSTEM:-}" ]]; then
    SAS=$(echo "$SAS" | grep -v '^kube-system:' || true)
  fi
fi

for sa in $SAS; do
  ns="${sa%%:*}"
  findings=()
  for check in "${CHECKS[@]}"; do
    # word splitting of $check is intended: it carries the verb, resource and flags
    # shellcheck disable=SC2086
    if kubectl auth can-i $check -n "$ns" --as="system:serviceaccount:${sa}" >/dev/null 2>&1; then
      findings+=("$check")
    fi
  done
  if (( ${#findings[@]} > 0 )); then
    echo "system:serviceaccount:${sa}"
    for f in "${findings[@]}"; do echo "    can: $f"; done
  fi
done
echo "== done =============================================================="
