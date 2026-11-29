#!/usr/bin/env bash
# Module 1.11 - end-to-end check of the todo app.
# Run on your computer, from the repository root:   bash labs/1.11/verify.sh
# Needs kubectl (current context: your kind cluster) and curl. Windows: run it in WSL.
# Override the URL if you use port-forward instead of NodePort 30080:
#   URL=http://127.0.0.1:8080 bash labs/1.11/verify.sh
set -u
NS=todo
URL=${URL:-http://127.0.0.1:30080}
failed=0

pass() { printf 'PASS  %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; failed=1; }

# 1. Every workload has finished rolling out (all replicas updated, available and ready).
for w in statefulset/db deployment/api deployment/frontend; do
  if kubectl -n "$NS" rollout status "$w" --timeout=90s >/dev/null 2>&1; then
    pass "$w is fully rolled out"
  else
    fail "$w is not rolled out  ->  kubectl -n $NS rollout status $w ; kubectl -n $NS get pods"
  fi
done

# 2. The database volume is bound.
phase=$(kubectl -n "$NS" get pvc data-db-0 -o jsonpath='{.status.phase}' 2>/dev/null)
if [ "$phase" = "Bound" ]; then pass "PVC data-db-0 is Bound"; else fail "PVC data-db-0 is '${phase:-missing}'"; fi

# 3. Every Service has at least one READY endpoint (EndpointSlices list not-ready Pods too).
for svc in db api frontend; do
  ready=$(kubectl -n "$NS" get endpointslice -l kubernetes.io/service-name="$svc" \
    -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}={.conditions.ready}{"\n"}{end}' 2>/dev/null \
    | grep -c '=true')
  if [ "$ready" -gt 0 ]; then
    pass "Service $svc has $ready ready endpoint(s)"
  else
    fail "Service $svc has no ready endpoints  ->  compare its selector with the Pod labels"
  fi
done

# 4. The app works end to end: page, read, write, read back, delete.
code=$(curl -s -o /dev/null -w '%{http_code}' "$URL/")
if [ "$code" = "200" ]; then pass "frontend page answers 200"; else fail "frontend page answered '$code' at $URL/"; fi

code=$(curl -s -o /dev/null -w '%{http_code}' "$URL/api/todos")
if [ "$code" = "200" ]; then pass "GET /api/todos answers 200"; else fail "GET /api/todos answered '$code'"; fi

task="verify-$(date +%s)"
code=$(curl -s -o /dev/null -w '%{http_code}' -X POST -H 'Content-Type: application/json' \
  -d "{\"task\":\"$task\"}" "$URL/api/todos")
if [ "$code" = "201" ]; then pass "POST /api/todos created a row"; else fail "POST /api/todos answered '$code'"; fi

if curl -s "$URL/api/todos?task=eq.$task" | grep -q "$task"; then
  pass "the new row can be read back"
else
  fail "the new row was not found"
fi
curl -s -o /dev/null -X DELETE "$URL/api/todos?task=eq.$task"   # tidy up the test row

echo
if [ "$failed" -eq 0 ]; then echo "ALL CHECKS PASSED"; else echo "SOME CHECKS FAILED"; exit 1; fi
