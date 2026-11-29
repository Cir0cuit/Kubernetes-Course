#!/usr/bin/env bash
# verify-lab6.sh - checks all three Solved Lab 6 findings (module 3.02) and prints PASS/FAIL.
#
# Runs on: controlplane, as the user that owns ~/.kube/config (sudo is used where needed):
#   bash verify-lab6.sh            # checks worker-1
#   bash verify-lab6.sh worker-2   # checks another node's kubelet
#
# Needs: kubectl, curl, sudo (not needed when run as root, e.g. inside a kind node). Read-only: it changes nothing.
# On kind: docker cp verify-lab6.sh course-control-plane:/root/ && docker exec course-control-plane bash /root/verify-lab6.sh course-worker
set -uo pipefail

NODE="${1:-worker-1}"
SUDO=sudo; [[ $EUID -eq 0 ]] && SUDO=""   # kind node images have no sudo; root does not need it
API="https://127.0.0.1:6443"
pass=0; fail=0
ok()  { echo "PASS  $*"; pass=$((pass+1)); }
bad() { echo "FAIL  $*"; fail=$((fail+1)); }

NODE_IP=$(kubectl get node "$NODE" -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}')
[[ -n "$NODE_IP" ]] || { echo "Cannot find InternalIP of node $NODE" >&2; exit 2; }

echo "== Finding 1: kube-apiserver =="
MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
if $SUDO grep -q -- '--anonymous-auth=true' "$MANIFEST"; then bad "--anonymous-auth=true is set"; fi
code=$(curl -sk -o /dev/null -w '%{http_code}' "$API/api/v1/namespaces")
[[ "$code" == "401" ]] && ok "anonymous GET /api/v1/namespaces -> 401" || bad "anonymous GET /api/v1/namespaces -> $code (want 401)"
code=$(curl -sk -o /dev/null -w '%{http_code}' "$API/livez")
[[ "$code" == "200" ]] && ok "anonymous GET /livez -> 200 (probes keep working)" || bad "anonymous GET /livez -> $code (want 200)"
$SUDO grep -q -- '--profiling=false' "$MANIFEST" && ok "--profiling=false" || bad "--profiling=false missing"
$SUDO grep -E -- '--authorization-mode=' "$MANIFEST" | grep -q 'Node,RBAC' && ! $SUDO grep -q 'AlwaysAllow' "$MANIFEST" \
  && ok "--authorization-mode=Node,RBAC (no AlwaysAllow)" || bad "authorization mode is not Node,RBAC"
$SUDO grep -E -- '--enable-admission-plugins=' "$MANIFEST" | grep -q 'NodeRestriction' \
  && ok "NodeRestriction admission enabled" || bad "NodeRestriction missing"
perm=$($SUDO stat -c '%a' "$MANIFEST")
[[ "$perm" == "600" ]] && ok "manifest mode 600" || bad "manifest mode is $perm (want 600)"

echo "== Finding 2: kubelet on $NODE ($NODE_IP) =="
if curl -s -m 3 -o /dev/null "http://$NODE_IP:10255/healthz"; then
  bad "read-only port 10255 answers"
else
  ok "read-only port 10255 closed"
fi
code=$(curl -sk -m 5 -o /dev/null -w '%{http_code}' "https://$NODE_IP:10250/pods")
[[ "$code" == "401" ]] && ok "anonymous GET :10250/pods -> 401" || bad "anonymous GET :10250/pods -> $code (want 401)"
mode=$(kubectl get --raw "/api/v1/nodes/$NODE/proxy/configz" | grep -o '"authorization":{"mode":"[A-Za-z]*"')
[[ "$mode" == *Webhook* ]] && ok "kubelet authorization mode Webhook" || bad "kubelet authorization: ${mode:-unknown}"

echo "== Finding 3: audit-bot RBAC and token =="
SA=system:serviceaccount:finance:audit-bot
kubectl get clusterrolebinding audit-bot-admin >/dev/null 2>&1 && bad "ClusterRoleBinding audit-bot-admin still exists" || ok "audit-bot-admin removed"
[[ $(kubectl auth can-i get secrets --as=$SA -n finance) == "no" ]] && ok "cannot get secrets" || bad "can still get secrets"
[[ $(kubectl auth can-i list configmaps --as=$SA -n finance) == "yes" ]] && ok "can list configmaps" || bad "cannot list configmaps"
[[ $(kubectl auth can-i list pods --as=$SA -A) == "no" ]] && ok "no cluster-wide pod access" || bad "still has cluster-wide access"
sa_flag=$(kubectl get sa audit-bot -n finance -o jsonpath='{.automountServiceAccountToken}')
[[ "$sa_flag" == "false" ]] && ok "SA automountServiceAccountToken=false" || bad "SA automount is '${sa_flag:-unset}'"
mounts=$(kubectl get pods -n finance -l app=audit-bot -o jsonpath='{.items[*].spec.containers[*].volumeMounts[*].mountPath}')
[[ "$mounts" != *serviceaccount* ]] && ok "running audit-bot Pods have no token mount" || bad "a running Pod still mounts the token"

echo
echo "Result: $pass passed, $fail failed"
[[ $fail -eq 0 ]]
