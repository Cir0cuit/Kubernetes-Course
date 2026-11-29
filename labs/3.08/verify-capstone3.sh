#!/usr/bin/env bash
# verify-capstone3.sh - checks that Capstone 3 (module 3.08) is solved.
#
#   bash labs/3.08/verify-capstone3.sh            # uses the current kubectl context
#
# Prints PASS/FAIL per check and exits non-zero if any check fails.
# Git Bash on Windows: run with MSYS_NO_PATHCONV=1 so paths like /tmp are not rewritten.
set -u
NS=core
DEPLOY=legacy-api
fail=0
check() {  # check "<description>" <command...>
  local desc=$1; shift
  if "$@" >/dev/null 2>&1; then echo "PASS  $desc"; else echo "FAIL  $desc"; fail=1; fi
}

label=$(kubectl get ns "$NS" -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}')
check "namespace $NS has enforce=restricted (found: '${label}')" test "$label" = restricted

check "deployment $DEPLOY rolled out" kubectl rollout status deploy/"$DEPLOY" -n "$NS" --timeout=60s

ready=$(kubectl get deploy "$DEPLOY" -n "$NS" -o jsonpath='{.status.readyReplicas}')
want=$(kubectl get deploy "$DEPLOY" -n "$NS" -o jsonpath='{.spec.replicas}')
check "all replicas ready (${ready:-0}/${want})" test "${ready:-0}" = "$want"

# first Running pod that is not being deleted (old pods linger in Terminating for a few seconds)
pod=$(kubectl get pod -n "$NS" -l app="$DEPLOY" --field-selector=status.phase=Running \
      -o go-template='{{range .items}}{{if not .metadata.deletionTimestamp}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' \
      | head -n 1)
if [ -z "$pod" ]; then echo "FAIL  no running pod found"; exit 1; fi
echo "      inspecting pod $pod"

uid=$(kubectl exec -n "$NS" "$pod" -- id -u)
check "process runs as non-root (uid=$uid)" test "$uid" != 0

capeff=$(kubectl exec -n "$NS" "$pod" -- grep CapEff /proc/1/status | awk '{print $2}')
check "no effective capabilities (CapEff=$capeff)" test "$capeff" = 0000000000000000

nnp=$(kubectl exec -n "$NS" "$pod" -- grep NoNewPrivs /proc/1/status | awk '{print $2}')
check "no_new_privs is set (NoNewPrivs=$nnp)" test "$nnp" = 1

check "no ServiceAccount token mounted" \
  bash -c "! kubectl exec -n $NS $pod -- ls /var/run/secrets/kubernetes.io/serviceaccount/token"

# /etc/nginx is group-0 writable in nginx-unprivileged, so as a non-root UID with GID 0 the only
# reason this touch can fail is a read-only root filesystem. Require that exact error: a plain
# "Permission denied" (e.g. on /usr/share/nginx/html, owned by root) would prove nothing.
check "root filesystem is read-only" \
  bash -c "kubectl exec -n $NS $pod -- touch /etc/nginx/pwned 2>&1 | grep -q 'Read-only file system'"

check "/tmp is writable" kubectl exec -n "$NS" "$pod" -- touch /tmp/ok

check "app still answers on :8080" \
  kubectl exec -n "$NS" "$pod" -- curl -sf -o /dev/null http://localhost:8080

if [ "$fail" -eq 0 ]; then echo "Capstone 3: ALL CHECKS PASSED"; else echo "Capstone 3: some checks failed"; fi
exit "$fail"
