#!/usr/bin/env bash
# verify-capstone4.sh - checks the four control plane controls of Capstone 4 (module 3.09, lab C) and
# prints PASS/FAIL for each:
#   1. anonymous authentication disabled (anonymous API request -> 401, health endpoint still open)
#   2. NodeRestriction admission plugin enabled
#   3. Secrets encryption at rest active (a NEW Secret is stored with a k8s:enc: prefix in etcd)
#   4. audit log written to /var/log/kubernetes/audit/audit.log
# plus API health (/readyz) and a stable kube-apiserver restart count.
#
# Runs on: controlplane, as the user that owns ~/.kube/config (sudo is used where needed):
#   bash verify-capstone4.sh
# Inside a kind node (as root, no ~/.kube/config): the script falls back to /etc/kubernetes/admin.conf.
# Needs: kubectl, curl, etcdctl, crictl, sudo. It creates and deletes one test Secret in 'default'.
set -uo pipefail

API="https://127.0.0.1:6443"
MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
AUDIT_LOG=/var/log/kubernetes/audit/audit.log
TEST="capstone4-check-$RANDOM"
SUDO=""; [[ $EUID -ne 0 ]] && SUDO="sudo"
if [[ ! -f "$HOME/.kube/config" && -z "${KUBECONFIG:-}" && -r /etc/kubernetes/admin.conf ]]; then
  export KUBECONFIG=/etc/kubernetes/admin.conf
fi
pass=0; fail=0
ok()   { echo "PASS  $*"; pass=$((pass+1)); }
bad()  { echo "FAIL  $*"; fail=$((fail+1)); }
warn() { echo "WARN  $*"; }

etcd() {
  $SUDO etcdctl --endpoints="${ETCDCTL_ENDPOINTS:-https://127.0.0.1:2379}" \
    --cacert="${ETCDCTL_CACERT:-/etc/kubernetes/pki/etcd/ca.crt}" \
    --cert="${ETCDCTL_CERT:-/etc/kubernetes/pki/etcd/server.crt}" \
    --key="${ETCDCTL_KEY:-/etc/kubernetes/pki/etcd/server.key}" "$@"
}
attempt() {   # ATTEMPT column of the running kube-apiserver container (6th column of 'crictl ps')
  $SUDO crictl ps --name kube-apiserver 2>/dev/null | awk 'NR==2 {print $(NF-3)}'
}

a1=$(attempt)

# --- Control 1: anonymous authentication ---------------------------------------------------------
if $SUDO grep -q -- '--anonymous-auth=true' "$MANIFEST"; then
  bad "manifest sets --anonymous-auth=true"
else
  ok "manifest has no --anonymous-auth=true"
fi
$SUDO grep -q -- '--anonymous-auth=false' "$MANIFEST" && \
  warn "--anonymous-auth=false is set: kubeadm's anonymous /livez and /readyz probes will fail (see module 3.02)"
code=$(curl -sk -o /dev/null -w '%{http_code}' "$API/api/v1/namespaces")
[[ "$code" == "401" ]] && ok "anonymous GET /api/v1/namespaces -> 401" \
  || bad "anonymous GET /api/v1/namespaces -> $code (want 401; 403 means anonymous auth is still ON)"
code=$(curl -sk -o /dev/null -w '%{http_code}' "$API/livez")
[[ "$code" == "200" ]] && ok "anonymous GET /livez -> 200 (probes keep working)" \
  || warn "anonymous GET /livez -> $code (kubelet probes may fail)"

# --- Control 2: NodeRestriction ------------------------------------------------------------------
$SUDO grep -E -- '--enable-admission-plugins=' "$MANIFEST" | grep -q 'NodeRestriction' \
  && ok "NodeRestriction admission plugin enabled" || bad "NodeRestriction missing from --enable-admission-plugins"

# --- Control 3: encryption at rest ---------------------------------------------------------------
if $SUDO grep -q -- '--encryption-provider-config=' "$MANIFEST"; then
  ok "--encryption-provider-config is set"
else
  bad "--encryption-provider-config is missing"
fi
if kubectl create secret generic "$TEST" --from-literal=k=v -n default >/dev/null 2>&1; then
  head64=$(etcd get "/registry/secrets/default/$TEST" --print-value-only 2>/dev/null | head -c 64 | tr -c '[:print:]' '.')
  if [[ "$head64" =~ ^(k8s:enc:[a-z0-9]+:v[0-9]+:[^:]+:) ]]; then
    ok "new Secret stored as ${BASH_REMATCH[1]}"
  else
    bad "new Secret is stored as PLAIN TEXT in etcd (first provider is identity, or the flag/file is wrong)"
  fi
else
  bad "could not create test Secret $TEST"
fi

# --- Control 4: audit log ------------------------------------------------------------------------
if $SUDO grep -q -- "--audit-log-path=$AUDIT_LOG" "$MANIFEST" && $SUDO grep -q -- '--audit-policy-file=' "$MANIFEST"; then
  found=no
  for _ in $(seq 1 10); do                 # the log backend writes in batches; give it a few seconds
    $SUDO grep -q "$TEST" "$AUDIT_LOG" 2>/dev/null && { found=yes; break; }
    sleep 1
  done
  [[ $found == yes ]] && ok "audit log $AUDIT_LOG records the test Secret" \
    || bad "audit flags set, but $AUDIT_LOG has no entry for the test Secret (mount missing? policy level None?)"
else
  bad "--audit-log-path=$AUDIT_LOG and/or --audit-policy-file missing"
fi
kubectl delete secret "$TEST" -n default >/dev/null 2>&1

# --- API health and stability --------------------------------------------------------------------
[[ "$(kubectl get --raw='/readyz' 2>/dev/null)" == "ok" ]] && ok "/readyz -> ok" || bad "/readyz is not ok"
sleep 15
a2=$(attempt)
if [[ -n "$a1" && "$a1" == "$a2" ]]; then
  ok "kube-apiserver restart count stable (attempt $a2)"
else
  bad "kube-apiserver attempt changed from '${a1:-?}' to '${a2:-?}' - it is restarting (check probes and logs)"
fi

echo
echo "Result: $pass passed, $fail failed"
[[ $fail -eq 0 ]]
