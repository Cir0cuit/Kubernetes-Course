#!/usr/bin/env bash
# verify-lab10a.sh - checks Solved Lab 10 Part A (module 3.15) and prints PASS/FAIL.
#
# Runs on: controlplane (needs sudo, kubectl and jq), AFTER you ran generate-traffic.sh.
#   bash verify-lab10a.sh
# On kind: run it as root inside the control-plane node (the node image has jq and kubectl with
# KUBECONFIG=/etc/kubernetes/admin.conf already set, but no sudo):
#   docker cp labs/3.15/verify-lab10a.sh course-control-plane:/root/
#   docker exec course-control-plane bash /root/verify-lab10a.sh
# Read-only: it changes nothing.
set -uo pipefail

# Already root (for example inside a kind node, which has no sudo): run the commands directly.
if [[ $EUID -eq 0 ]]; then sudo() { "$@"; }; fi

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
POLICY=/etc/kubernetes/audit/policy.yaml
LOG=/var/log/kubernetes/audit/audit.log
pass=0; fail=0
ok()  { echo "PASS  $*"; pass=$((pass+1)); }
bad() { echo "FAIL  $*"; fail=$((fail+1)); }

command -v jq >/dev/null || { echo "jq is missing: sudo apt-get install -y jq" >&2; exit 2; }

echo "== Configuration =="
for flag in "--audit-policy-file=$POLICY" "--audit-log-path=$LOG" \
            "--audit-log-maxage=30" "--audit-log-maxbackup=10" "--audit-log-maxsize=100"; do
  if sudo grep -q -- "$flag" "$MANIFEST"; then ok "manifest has $flag"; else bad "manifest lacks $flag"; fi
done
if sudo test -f "$POLICY"; then ok "policy file exists"; else bad "policy file $POLICY missing"; fi
if sudo grep -q 'verbs:' "$POLICY"; then ok "prod rule is limited by verbs (errata fix)"
else bad "no verbs in policy: reads in prod would log full bodies"; fi
if kubectl get --raw /readyz >/dev/null 2>&1; then ok "API server is ready"; else bad "API server not ready"; fi

echo "== Log content =="
if ! sudo test -s "$LOG"; then bad "audit.log missing or empty"; echo "pass=$pass fail=$fail"; exit 1; fi
ok "audit.log exists and is not empty"

# q FILTER -> the sorted, unique results on one line
q() { sudo jq -r "$1" "$LOG" 2>/dev/null | sort -u | tr '\n' ' '; }

lv=$(q 'select(.objectRef.resource=="secrets" and .objectRef.namespace=="prod") | .level')
if [[ "$lv" == "Metadata " ]]; then ok "prod Secrets logged at Metadata only"
else bad "prod Secret levels: '${lv:-none}' (want Metadata; did you run generate-traffic.sh?)"; fi

n=$(sudo grep -c -e 'S3cr3t-Pa55' -e 'UzNjcjN0LVBhNTU' "$LOG")
if [[ "$n" == "0" ]]; then ok "Secret value never appears in the log"; else bad "Secret value found in $n log lines"; fi

lv=$(q 'select(.objectRef.namespace=="prod" and .objectRef.resource=="configmaps" and (.verb=="create" or .verb=="patch")) | .level')
if [[ "$lv" == "RequestResponse " ]]; then ok "prod ConfigMap writes at RequestResponse"
else bad "prod ConfigMap write levels: '${lv:-none}'"; fi

lv=$(q 'select(.objectRef.namespace=="prod" and .objectRef.resource=="pods" and .objectRef.subresource==null and .verb=="create") | .level')
if [[ "$lv" == "RequestResponse " ]]; then ok "prod Pod create at RequestResponse"
else bad "prod Pod create levels: '${lv:-none}'"; fi

lv=$(q 'select(.objectRef.namespace=="prod" and (.objectRef.resource=="configmaps" or .objectRef.resource=="pods") and (.verb=="get" or .verb=="list" or .verb=="watch")) | .level')
if [[ "$lv" == "Metadata " ]]; then ok "prod Pod/ConfigMap reads at Metadata"
else bad "prod read levels: '${lv:-none}' (want Metadata)"; fi

lv=$(q 'select(.objectRef.namespace=="kube-system" and .objectRef.resource=="configmaps") | .level')
if [[ -z "$lv" || "$lv" == "Metadata " ]]; then ok "other namespaces at Metadata"
else bad "kube-system ConfigMap levels: '$lv' (want Metadata)"; fi

st=$(q '.stage')
if [[ "$st" != *RequestReceived* ]]; then ok "no RequestReceived events (omitStages works)"
else bad "RequestReceived events present"; fi

echo "pass=$pass fail=$fail"
[[ $fail -eq 0 ]]
