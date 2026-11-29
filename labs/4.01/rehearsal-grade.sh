#!/usr/bin/env bash
# rehearsal-grade.sh - score the exam-day dress rehearsal (module 4.01).
#
# Runs on: your computer (Windows: inside WSL2), from the repository root, AFTER the timer ends:
#   bash labs/4.01/rehearsal-grade.sh
#   CTX=kind-course CLUSTER=course bash labs/4.01/rehearsal-grade.sh
#
# Like the real exam, it checks only the END STATE of the cluster and the answer files, never the
# commands you typed. Each task is split into checks, and you get the share of the task's points that
# matches the share of checks you passed. (The real exam's partial-credit rules are not published;
# this script only illustrates why partial work is worth saving.)
set -uo pipefail

CTX="${CTX:-kind-course}"
CLUSTER="${CLUSTER:-course}"
NODE_CONTAINER="${CLUSTER}-control-plane"
K="kubectl --context ${CTX}"

TOTAL=0
task_score() { # $1=task no, $2=weight, $3=passed checks, $4=all checks, $5=title
  local pts=$(( $2 * $3 / $4 ))
  TOTAL=$(( TOTAL + pts ))
  printf 'Task %s  %-48s %2d/%2d checks  %2d/%2d points\n' "$1" "$5" "$3" "$4" "$pts" "$2"
}
check() { # run a test command quietly; count it; print a hint when it fails
  if eval "$1" >/dev/null 2>&1; then PASS=$((PASS + 1)); LAST=1; else printf '        - failed: %s\n' "$2"; LAST=0; fi
  ALL=$((ALL + 1))
}
# "Do NOT" checks pass on an untouched cluster, so they count only once the task's main check passed.
gate() { [ "$KEY" -eq 1 ] || PASS=0; }
j() { $K "$@" 2>/dev/null; }

echo "Grading context ${CTX} ..."
echo

# ---- Task 1 (12): Deployment + Service shop in exam-a ---------------------------------------------
PASS=0; ALL=0
check '[ "$(j -n exam-a get deploy shop -o jsonpath="{.spec.template.spec.containers[0].image}")" = nginx:1.30 ]' "deploy/shop uses image nginx:1.30"
check '[ "$(j -n exam-a get deploy shop -o jsonpath="{.status.readyReplicas}")" = 3 ]' "deploy/shop has 3 ready replicas"
check '[ "$(j -n exam-a get svc shop -o jsonpath="{.spec.type}/{.spec.ports[0].port}/{.spec.ports[0].targetPort}")" = ClusterIP/8080/80 ]' "svc/shop is ClusterIP, port 8080 -> targetPort 80"
check '[ "$(j -n exam-a get endpointslice -l kubernetes.io/service-name=shop -o jsonpath="{range .items[*].endpoints[*]}{.conditions.ready}{\"\n\"}{end}" | grep -c true)" -ge 3 ]' "svc/shop has 3 ready endpoints"
task_score 1 12 $PASS $ALL "shop Deployment and Service"

# ---- Task 2 (12): RBAC for ServiceAccount auditor ---------------------------------------------------
PASS=0; ALL=0
SA="system:serviceaccount:exam-a:auditor"
check 'j -n exam-a get sa auditor' "ServiceAccount exam-a/auditor exists"
check '[ "$(j auth can-i list pods -n exam-a --as=$SA)" = yes ]' "auditor can list pods in exam-a"; KEY=$LAST
check '[ "$(j auth can-i watch pods -n exam-a --as=$SA)" = yes ]' "auditor can watch pods in exam-a"
check '[ "$(j auth can-i delete pods -n exam-a --as=$SA)" = no ]' "auditor can NOT delete pods"
check '[ "$(j auth can-i list secrets -n exam-a --as=$SA)" = no ]' "auditor can NOT list secrets"
check '[ "$(j auth can-i list pods -n exam-b --as=$SA)" = no ]' "auditor can NOT list pods in exam-b (Role, not ClusterRole)"
gate; task_score 2 12 $PASS $ALL "RBAC for ServiceAccount auditor"

# ---- Task 3 (8): Pod with the most restarts ---------------------------------------------------------
PASS=0; ALL=0
EXPECTED="$(j -n exam-b get pods -o jsonpath='{range .items[*]}{.status.containerStatuses[0].restartCount} {.metadata.name}{"\n"}{end}' | sort -n | tail -1 | cut -d' ' -f2)"
check '[ -f "$HOME/exam/q3.txt" ]' "file ~/exam/q3.txt exists"
check '[ "$(tr -d "[:space:]" < "$HOME/exam/q3.txt")" = "$EXPECTED" ]' "~/exam/q3.txt contains only the Pod name ($EXPECTED)"
task_score 3 8 $PASS $ALL "Pod with the most restarts"

# ---- Task 4 (14): fix Service backend ----------------------------------------------------------------
PASS=0; ALL=0
check '[ "$(j -n exam-b get svc backend -o jsonpath="{.spec.selector.app}")" = backend ]' "svc/backend selects app=backend"; KEY=$LAST
check '[ "$(j -n exam-b get deploy backend -o jsonpath="{.spec.template.metadata.labels.app}")" = backend ]' "Deployment backend was not changed (Pods still labelled app=backend)"
check '[ "$(j -n exam-b get endpointslice -l kubernetes.io/service-name=backend -o jsonpath="{range .items[*].endpoints[*]}{.conditions.ready}{\"\n\"}{end}" | grep -c true)" -ge 2 ]' "svc/backend has 2 ready endpoints"
gate; task_score 4 14 $PASS $ALL "Service backend has endpoints"

# ---- Task 5 (14): Pod probe-web with readiness probe -------------------------------------------------
PASS=0; ALL=0
check '[ "$(j -n exam-a get pod probe-web -o jsonpath="{.spec.containers[0].image}")" = nginx:1.30 ]' "pod/probe-web uses nginx:1.30"
check '[ "$(j -n exam-a get pod probe-web -o jsonpath="{.metadata.labels.tier}")" = web ]' "pod/probe-web has label tier=web"
check '[ "$(j -n exam-a get pod probe-web -o jsonpath="{.spec.containers[0].readinessProbe.httpGet.path}:{.spec.containers[0].readinessProbe.httpGet.port}")" = /:80 ]' "readinessProbe is httpGet path / port 80"
check '[ "$(j -n exam-a get pod probe-web -o jsonpath="{.status.conditions[?(@.type==\"Ready\")].status}")" = True ]' "pod/probe-web is Ready"
task_score 5 14 $PASS $ALL "Pod probe-web with readiness probe"

# ---- Task 6 (14): control-plane host: backup + flag value -------------------------------------------
PASS=0; ALL=0
FLAG="$(docker exec "$NODE_CONTAINER" grep -- '--service-cluster-ip-range=' /etc/kubernetes/manifests/kube-apiserver.yaml 2>/dev/null | sed 's/.*=//' | tr -d '[:space:]')"
check 'docker exec "$NODE_CONTAINER" cmp -s /etc/kubernetes/manifests/kube-apiserver.yaml /root/kube-apiserver.yaml.bak' "/root/kube-apiserver.yaml.bak is an exact copy of the manifest"; KEY=$LAST
check '[ "$(docker exec "$NODE_CONTAINER" ls /etc/kubernetes/manifests | wc -l)" -eq 4 ]' "/etc/kubernetes/manifests holds only the 4 original manifests (no backups inside!)"
check '[ "$(docker exec "$NODE_CONTAINER" cat /root/q6.txt 2>/dev/null | tr -d "[:space:]")" = "$FLAG" ]' "/root/q6.txt contains only the value $FLAG"
gate; task_score 6 14 $PASS $ALL "control-plane host: backup and flag value"

# ---- Task 7 (10): nodes with taints ------------------------------------------------------------------
PASS=0; ALL=0
EXP7="$(j get nodes -o jsonpath='{range .items[?(@.spec.taints)]}{.metadata.name}{"\n"}{end}' | sort)"
check '[ -f "$HOME/exam/q7.txt" ]' "file ~/exam/q7.txt exists"
check '[ "$(sed "s/[[:space:]]*$//" "$HOME/exam/q7.txt" | grep -v "^$" | sort)" = "$EXP7" ]' "~/exam/q7.txt lists exactly: $(echo $EXP7)"
task_score 7 10 $PASS $ALL "nodes that have taints"

# ---- Task 8 (16): CronJob report ----------------------------------------------------------------------
PASS=0; ALL=0
check '[ "$(j -n exam-a get cronjob report -o jsonpath="{.spec.schedule}")" = "*/15 * * * *" ]' "cronjob/report schedule is */15 * * * *"
check '[ "$(j -n exam-a get cronjob report -o jsonpath="{.spec.jobTemplate.spec.template.spec.containers[0].image}")" = busybox:1.37 ]' "cronjob/report uses busybox:1.37"
check '[ "$(j -n exam-a get cronjob report -o jsonpath="{.spec.jobTemplate.spec.template.spec.containers[0].command[0]}")" = date ]' "cronjob/report runs the command date"
check '[ "$(j -n exam-a get cronjob report -o jsonpath="{.spec.successfulJobsHistoryLimit}")" = 2 ]' "successfulJobsHistoryLimit is 2"
task_score 8 16 $PASS $ALL "CronJob report"

echo
printf 'Score: %d / 100   (CKA pass mark: 66%%, CKS: 67%%)\n' "$TOTAL"
if [ "$TOTAL" -ge 66 ]; then echo "Result: PASS level. Now repeat it faster."; else echo "Result: below the pass mark. Read the failed checks above, then redo those tasks."; fi
