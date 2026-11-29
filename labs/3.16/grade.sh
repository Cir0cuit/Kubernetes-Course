#!/usr/bin/env bash
# grade.sh - silent score recorder for the CKS mock exam (module 3.16).
#
# Runs on: controlplane, as your normal lab user (it uses sudo and 'ssh worker-1/2' for node checks).
#   bash labs/3.16/grade.sh start     # record the start time (when you start the 2-hour timer)
#   bash labs/3.16/grade.sh 05        # grade Task 5 NOW and store the result WITHOUT showing it
#   bash labs/3.16/grade.sh report    # after the exam: every stored result and the total
#   bash labs/3.16/grade.sh 05 --show # grade one task and show the details (for review after the exam)
#
# Why grade right after each task? The real exam gives every task its own cluster. Here all 16 tasks
# share one cluster, and several of them touch the same nodes. Recording each task as soon as you finish
# it freezes its result. Re-running a task's grade overwrites the stored result.
#
# The checks look only at the result, never at how you got there - like the real exam.
# Task 16 creates and deletes probe objects in namespace t16 (a Pod and a Secret) to test the API server.
set -uo pipefail

RESULTS=/opt/course/results
BACKUP=/opt/course/.backup
SSH="ssh -o BatchMode=yes -o ConnectTimeout=5"
mkdir -p "$RESULTS"

score=0; max=0; notes=""
check() {            # check <points> <description> <command...>: award points when the command succeeds
  local pts=$1 desc=$2; shift 2
  max=$((max + pts))
  if "$@" >/dev/null 2>&1; then
    score=$((score + pts)); notes+="  [${pts}/${pts}] ${desc}"$'\n'
  else
    notes+="  [0/${pts}] ${desc}"$'\n'
  fi
}
eq()  { [[ "$1" == "$2" ]]; }
not() { ! "$@"; }
jp()  { kubectl get "$@" 2>/dev/null; }
w1()  { $SSH worker-1 "$@"; }
w2()  { $SSH worker-2 "$@"; }
# first Running, not-terminating Pod with a label selector: running_pod <ns> <selector>
running_pod() {
  kubectl get pod -n "$1" -l "$2" --field-selector=status.phase=Running \
    -o go-template='{{range .items}}{{if not .metadata.deletionTimestamp}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' 2>/dev/null | head -n 1
}
export -f running_pod

# --------------------------------------------------------------------------------------------- Task 1
curl_billing() { kubectl -n "$1" exec "deploy/$2" -- curl -s -m 3 -o /dev/null -w '%{http_code}' http://billing-svc.billing:8080/hostname 2>/dev/null; }
t01_slices() {
  local n; n=$(jp endpointslice -n billing -l kubernetes.io/service-name=billing-svc \
    -o jsonpath='{range .items[*].endpoints[?(@.conditions.ready==true)]}{.addresses[0]}{"\n"}{end}' | grep -c .)
  [[ "$n" -eq 2 ]]
}
t01_blocked() { [[ "$(curl_billing edge scanner)" != "200" && "$(curl_billing partner gateway)" != "200" ]]; }
t01_default_deny() {
  kubectl -n billing get networkpolicy default-deny-ingress -o jsonpath='{.spec.podSelector}|{.spec.policyTypes}|{.spec.ingress}' 2>/dev/null \
    | grep -qE '^\{\}\|\["Ingress"\]\|$'
}
t01() {
  check 1 "[A] billing-svc selects app=billing" eq "$(jp svc billing-svc -n billing -o jsonpath='{.spec.selector.app}')" "billing"
  check 1 "[A] billing-svc has 2 ready endpoints" t01_slices
  check 1 "[B] edge/gateway (tier=gateway, env=edge) reaches billing-svc:8080" eq "$(curl_billing edge gateway)" "200"
  check 1 "[B] edge/scanner and partner/gateway are both blocked" t01_blocked
  check 1 "[B] default-deny-ingress selects every Pod and denies all ingress" t01_default_deny
}
# --------------------------------------------------------------------------------------------- Task 2
kb() { w1 "sudo kube-bench run --targets node --benchmark cis-1.12 --check $1 --noremediations" 2>/dev/null | grep -q "^\[PASS\] $1 "; }
t02_anon() {
  [[ "$(curl -sk -m 3 -o /dev/null -w '%{http_code}' https://worker-1:10250/pods)" == "401" ]] &&
  [[ "$(jp node worker-1 -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}')" == "True" ]]
}
t02() {
  check 1 "kube-bench 4.2.1 (anonymous auth) PASS on worker-1" kb 4.2.1
  check 1 "kube-bench 4.2.2 (authorization mode) PASS on worker-1" kb 4.2.2
  check 1 "read-only port 10255 on worker-1 is closed" not curl -s -m 3 http://worker-1:10255/pods
  check 1 "anonymous request to worker-1:10250 gets 401 and worker-1 is Ready" t02_anon
}
# --------------------------------------------------------------------------------------------- Task 3
t03() {
  check 1 "only kubectl-2 is left in /opt/course/03" eq "$(cd /opt/course/03 && ls kubectl-* 2>/dev/null | tr '\n' ' ')" "kubectl-2 "
  check 1 "genuine.txt names kubectl-2" eq "$(tr -d '[:space:]' < /opt/course/03/genuine.txt 2>/dev/null)" "kubectl-2"
  check 1 "kubectl-2 is unchanged (official SHA-512)" \
    eq "$(sha512sum /opt/course/03/kubectl-2 2>/dev/null | cut -d' ' -f1)" "$(cat "$BACKUP/t03-genuine.sha512" 2>/dev/null)"
}
# --------------------------------------------------------------------------------------------- Task 4
t04_secret() {
  [[ "$(jp secret secure-tls -n t04 -o jsonpath='{.type}')" == "kubernetes.io/tls" ]] &&
  diff <(jp secret secure-tls -n t04 -o jsonpath='{.data.tls\.crt}' | base64 -d) /opt/course/04/tls.crt
}
t04() {
  check 1 "Secret t04/secure-tls is type kubernetes.io/tls with the provided certificate" t04_secret
  check 1 "Ingress secure-web: class exam-ingress, secure.example.com / -> web:80" \
    eq "$(jp ingress secure-web -n t04 -o jsonpath='{.spec.ingressClassName}|{.spec.rules[0].host}|{.spec.rules[0].http.paths[0].path}|{.spec.rules[0].http.paths[0].backend.service.name}:{.spec.rules[0].http.paths[0].backend.service.port.number}')" \
       "exam-ingress|secure.example.com|/|web:80"
  check 1 "Ingress terminates TLS for secure.example.com with secure-tls" \
    eq "$(jp ingress secure-web -n t04 -o jsonpath='{.spec.tls[0].hosts[0]}|{.spec.tls[0].secretName}')" "secure.example.com|secure-tls"
}
# --------------------------------------------------------------------------------------------- Task 5
can5() { kubectl auth can-i "$@" --as=system:serviceaccount:t05:ci-runner 2>/dev/null; }
t05() {
  check 1 "ci-runner can create and patch deployments in t05" \
    bash -c "$(declare -f can5); can5 create deployments.apps -n t05 && can5 patch deployments.apps -n t05"
  check 1 "ci-runner can NOT delete deployments in t05" not can5 delete deployments.apps -n t05
  check 1 "ci-runner can NOT read secrets in t05" not can5 get secrets -n t05
  check 1 "ci-runner can NOT list pods in kube-system" not can5 list pods -n kube-system
  check 1 "ci-runner can NOT create clusterrolebindings or rolebindings" \
    bash -c "$(declare -f can5); ! can5 create clusterrolebindings && ! can5 create rolebindings -n t05"
}
# --------------------------------------------------------------------------------------------- Task 6
t06_notoken() {
  local pods p; pods=$(kubectl get pod -n t06 -l app=frontend -o go-template='{{range .items}}{{if not .metadata.deletionTimestamp}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}')
  [[ -n "$pods" ]] || return 1
  for p in $pods; do
    jp pod "$p" -n t06 -o jsonpath='{.spec.volumes[*].name}' | grep -q kube-api-access && return 1
  done
  return 0
}
t06() {
  check 1 "ServiceAccount frontend-sa exists with automountServiceAccountToken: false" \
    eq "$(jp sa frontend-sa -n t06 -o jsonpath='{.automountServiceAccountToken}')" "false"
  check 1 "frontend uses frontend-sa and 2 replicas are ready" \
    eq "$(jp deploy frontend -n t06 -o jsonpath='{.spec.template.spec.serviceAccountName}/{.status.readyReplicas}')" "frontend-sa/2"
  check 1 "no frontend Pod has a ServiceAccount token volume" t06_notoken
  check 1 "default SA in t06 has automountServiceAccountToken: false" \
    eq "$(jp sa default -n t06 -o jsonpath='{.automountServiceAccountToken}')" "false"
  check 1 "default SA in t06 can no longer modify deployments" \
    not kubectl auth can-i update deployments.apps -n t06 --as=system:serviceaccount:t06:default
}
# --------------------------------------------------------------------------------------------- Task 7
x7() { kubectl -n t07 exec guarded -- "$@" 2>/dev/null; }
t07() {
  check 1 "profile k8s-deny-write is loaded on worker-1" bash -c "$SSH worker-1 'sudo aa-status' | grep -q k8s-deny-write"
  check 1 "Pod t07/guarded runs on worker-1" eq "$(jp pod guarded -n t07 -o jsonpath='{.status.phase}/{.spec.nodeName}')" "Running/worker-1"
  check 2 "the container is confined by k8s-deny-write (enforce)" eq "$(x7 cat /proc/1/attr/current)" "k8s-deny-write (enforce)"
  check 1 "seccomp filter active (Seccomp: 2)" bash -c "kubectl -n t07 exec guarded -- grep -q '^Seccomp:[[:space:]]*2' /proc/1/status"
  check 1 "writes inside the container are denied" not x7 touch /tmp/probe
}
# --------------------------------------------------------------------------------------------- Task 8
t08_port() { w2 'sudo ss -ltnH' >/dev/null || return 1; ! w2 'sudo ss -ltnH' | grep -qE '[:.]21[[:space:]]'; }
t08_pkg()  { w2 true || return 1; ! w2 "dpkg-query -W -f='\${Status}' vsftpd 2>/dev/null" | grep -q 'install ok installed'; }
t08() {
  check 1 "nothing listens on TCP port 21 on worker-2" t08_port
  check 1 "package vsftpd is removed from worker-2" t08_pkg
  check 1 "/opt/course/08/package.txt names vsftpd" eq "$(tr -d '[:space:]' < /opt/course/08/package.txt 2>/dev/null)" "vsftpd"
  check 1 "root is the only UID 0 account on worker-2" eq "$($SSH worker-2 "awk -F: '\$3==0{print \$1}' /etc/passwd" 2>/dev/null)" "root"
}
# --------------------------------------------------------------------------------------------- Task 9
t09_proc() {
  local pod; pod=$(running_pod core app=legacy-api); [[ -n "$pod" ]] || return 1
  [[ "$(kubectl exec -n core "$pod" -- id -u)" != "0" ]] &&
  kubectl exec -n core "$pod" -- grep -q '^CapEff:[[:space:]]*0000000000000000' /proc/1/status &&
  kubectl exec -n core "$pod" -- grep -q '^NoNewPrivs:[[:space:]]*1' /proc/1/status
}
t09_fs() {
  local pod; pod=$(running_pod core app=legacy-api); [[ -n "$pod" ]] || return 1
  ! kubectl exec -n core "$pod" -- touch /usr/share/nginx/html/pwned 2>/dev/null &&
  kubectl exec -n core "$pod" -- touch /tmp/ok &&
  kubectl exec -n core "$pod" -- curl -sf -o /dev/null http://localhost:8080
}
t09_notoken() {
  local pod; pod=$(running_pod core app=legacy-api); [[ -n "$pod" ]] || return 1
  ! kubectl exec -n core "$pod" -- ls /var/run/secrets/kubernetes.io/serviceaccount/token 2>/dev/null
}
t09() {
  check 1 "namespace core enforces the restricted Pod Security Standard" \
    eq "$(jp ns core -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}')" "restricted"
  check 2 "legacy-api rolled out: 2 of 2 replicas ready" \
    bash -c "kubectl -n core rollout status deploy/legacy-api --timeout=5s && [[ \$(kubectl -n core get deploy legacy-api -o jsonpath='{.status.readyReplicas}') == 2 ]]"
  check 2 "non-root, no capabilities, no_new_privs" t09_proc
  check 1 "no ServiceAccount token in the Pod" t09_notoken
  check 2 "read-only root FS, writable /tmp, app answers on :8080" t09_fs
}
# --------------------------------------------------------------------------------------------- Task 10
t10_pod() {
  local pod; pod=$(running_pod t10 app=untrusted); [[ -n "$pod" ]] || return 1
  [[ "$(jp pod "$pod" -n t10 -o jsonpath='{.spec.nodeName}')" == "worker-1" ]] &&
  kubectl -n t10 exec "$pod" -- dmesg 2>/dev/null | grep -qi gvisor
}
t10() {
  check 1 "RuntimeClass sandboxed uses handler runsc" eq "$(jp runtimeclass sandboxed -o jsonpath='{.handler}')" "runsc"
  check 1 "RuntimeClass sandboxed schedules onto sandbox=gvisor nodes" \
    eq "$(jp runtimeclass sandboxed -o jsonpath='{.scheduling.nodeSelector.sandbox}')" "gvisor"
  check 2 "Deployment untrusted uses runtimeClassName sandboxed and is ready" \
    eq "$(jp deploy untrusted -n t10 -o jsonpath='{.spec.template.spec.runtimeClassName}/{.status.readyReplicas}')" "sandboxed/1"
  check 2 "the Pod runs on worker-1 inside gVisor (dmesg)" t10_pod
  check 1 "/opt/course/10/dmesg.txt holds the gVisor kernel log" grep -qi gvisor /opt/course/10/dmesg.txt
}
# --------------------------------------------------------------------------------------------- Task 11
t11() {
  check 1 "Pod web-legacy (nginx:1.19.10, CRITICAL findings) deleted" not kubectl -n t11 get pod web-legacy
  check 1 "Pod proxy-legacy (httpd:2.4.46, CRITICAL findings) deleted" not kubectl -n t11 get pod proxy-legacy
  check 1 "Pod placeholder (no CRITICAL findings) kept and Running" eq "$(jp pod placeholder -n t11 -o jsonpath='{.status.phase}')" "Running"
  check 2 "JSON report of nginx:1.19.10 with CRITICAL findings saved" \
    bash -c "grep -Eq '\"ArtifactName\": ?\"nginx:1.19.10\"' /opt/course/11/nginx-1.19.10.json && grep -Eq '\"Severity\": ?\"CRITICAL\"' /opt/course/11/nginx-1.19.10.json"
  check 1 "SBOM is CycloneDX JSON" grep -Eq '"bomFormat": ?"CycloneDX"' /opt/course/11/nginx-1.30.cdx.json
  check 1 "SBOM describes nginx:1.30" grep -q 'nginx:1.30' /opt/course/11/nginx-1.30.cdx.json
  check 1 "SBOM lists the openssl package" grep -q 'openssl' /opt/course/11/nginx-1.30.cdx.json
}
# --------------------------------------------------------------------------------------------- Task 12
DF=/opt/course/12/Dockerfile
t12_from() { local f; f=$(grep -m1 -E '^FROM ' "$DF") || return 1; [[ "$f" != *:latest* ]] && [[ "$f" =~ ubuntu(:[0-9]|@sha256:) ]]; }
t12_notoken() {  # no instruction (comments ignored) still sets API_TOKEN or contains the token value
  [[ -f "$DF" ]] || return 1
  ! grep -vE '^[[:space:]]*#' "$DF" | grep -qE 'API_TOKEN|prod-4f9c2a71e3b8'
}
t12_user() { local u; u=$(grep -E '^USER ' "$DF" | tail -n 1 | awk '{print $2}' | cut -d: -f1); [[ -n "$u" && "$u" != root && "$u" != 0 ]]; }
t12_live() {
  [[ -z "$(jp deploy scanner-api -n t12 -o jsonpath='{.spec.template.spec.hostPID}{.spec.template.spec.containers[0].securityContext.privileged}' | tr -d 'false')" ]] &&
  [[ "$(jp deploy scanner-api -n t12 -o jsonpath='{.status.readyReplicas}')" == "1" ]]
}
t12() {
  check 1 "Dockerfile base image pinned (not :latest)" t12_from
  check 1 "no API_TOKEN baked into the Dockerfile" t12_notoken
  check 1 "Dockerfile ends with a non-root USER" t12_user
  check 1 "kubesec report of the original manifest saved" bash -c "grep -q 'privileged' /opt/course/12/kubesec.json && grep -q 'score' /opt/course/12/kubesec.json"
  check 1 "scanner-api runs without privileged and hostPID" t12_live
  check 1 "scanner-api has runAsNonRoot: true and allowPrivilegeEscalation: false" \
    eq "$(jp deploy scanner-api -n t12 -o jsonpath='{.spec.template.spec.containers[0].securityContext.runAsNonRoot}/{.spec.template.spec.containers[0].securityContext.allowPrivilegeEscalation}')" "true/false"
}
# --------------------------------------------------------------------------------------------- Task 13
t13() {
  check 2 "policy allowed-registries bound with Deny to namespaces labelled registry-policy=enforced" \
    eq "$(jp validatingadmissionpolicybinding allowed-registries-binding -o jsonpath='{.spec.policyName}|{.spec.validationActions}|{.spec.matchResources.namespaceSelector.matchLabels.registry-policy}')" \
       'allowed-registries|["Deny"]|enforced'
  check 2 "a Pod with nginx:1.30 is rejected in t13" not kubectl run vap-probe -n t13 --image=nginx:1.30 --dry-run=server
  check 1 "a Pod from registry.k8s.io is allowed in t13" kubectl run vap-probe -n t13 --image=registry.k8s.io/pause:3.10.1 --dry-run=server
  check 1 "namespaces without the label are not affected" kubectl run vap-probe -n default --image=nginx:1.30 --dry-run=server
}
# --------------------------------------------------------------------------------------------- Task 14
t14() {
  check 1 "rule 'Shadow file read in container' in falco_rules.local.yaml or rules.d" \
    bash -c "$SSH worker-1 'sudo grep -rqs \"rule: Shadow file read in container\" /etc/falco/falco_rules.local.yaml /etc/falco/rules.d'"
  check 1 "Falco is running on worker-1" eq "$($SSH worker-1 'systemctl is-active falco-modern-bpf' 2>/dev/null)" "active"
  check 2 "alerts.log on worker-1 holds the rule's alert naming the metrics-agent Pod" \
    bash -c "$SSH worker-1 'grep \"Shadow file read in container\" /opt/course/14/alerts.log' | grep -q 'metrics-agent'"
  check 2 "metrics-agent scaled to 0, report-builder still running" \
    eq "$(jp deploy metrics-agent -n t14 -o jsonpath='{.spec.replicas}')/$(jp deploy report-builder -n t14 -o jsonpath='{.status.readyReplicas}')" "0/1"
  check 1 "culprit.txt says t14/metrics-agent" eq "$(tr -d '[:space:]' < /opt/course/14/culprit.txt 2>/dev/null)" "t14/metrics-agent"
}
# --------------------------------------------------------------------------------------------- Task 15
t15_ledger() {
  local pod; pod=$(running_pod t15 app=ledger); [[ -n "$pod" ]] || return 1
  [[ "$(jp pod "$pod" -n t15 -o jsonpath='{.spec.containers[0].securityContext.readOnlyRootFilesystem}')" == "true" ]] &&
  [[ "$(kubectl -n t15 exec "$pod" -- sh -c 'wc -l < /data/ledger.log' 2>/dev/null)" -ge 1 ]]
}
t15_ro() { local pod; pod=$(running_pod t15 app=ledger); [[ -n "$pod" ]] && ! kubectl -n t15 exec "$pod" -- touch /probe 2>/dev/null; }
t15() {
  check 2 "Pods worker (writable root FS) and agent (privileged) deleted" \
    bash -c "! kubectl -n t15 get pod worker && ! kubectl -n t15 get pod agent"
  check 1 "immutable Pods cache and api kept" bash -c "kubectl -n t15 get pod cache && kubectl -n t15 get pod api"
  check 3 "ledger: readOnlyRootFilesystem true and still writing /data/ledger.log" t15_ledger
  check 1 "ledger cannot write to its root filesystem" t15_ro
}
# --------------------------------------------------------------------------------------------- Task 16
APISERVER=https://127.0.0.1:6443
ETCD_POD=etcd-controlplane
etcd_prefix() {  # etcd_prefix <ns> <name>: first 23 bytes of the raw value stored in etcd
  kubectl -n kube-system exec "$ETCD_POD" -- etcdctl \
    --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key \
    get "/registry/secrets/$1/$2" --print-value-only 2>/dev/null | head -c 23
}
alog() { sudo grep -h "$1" /var/log/kubernetes/audit/audit.log 2>/dev/null; }
t16_probe() {   # generate the API traffic the audit checks look for
  kubectl -n t16 delete pod audit-probe --ignore-not-found --wait=true >/dev/null 2>&1
  kubectl -n t16 delete secret enc-probe audit-probe-secret --ignore-not-found >/dev/null 2>&1
  kubectl -n t16 create secret generic enc-probe --from-literal=k=v >/dev/null 2>&1
  kubectl -n t16 create secret generic audit-probe-secret --from-literal=token=do-not-log-me >/dev/null 2>&1
  kubectl -n t16 run audit-probe --image=registry.k8s.io/pause:3.10.1 --restart=Never >/dev/null 2>&1
  kubectl -n t16 get pod audit-probe >/dev/null 2>&1
  sleep 3
}
t16_cmd() { sudo grep -q -- "$1" /etc/kubernetes/manifests/kube-apiserver.yaml; }
t16_secret_meta() {
  local l; l=$(alog '"name":"audit-probe-secret"' | grep '"verb":"create"' | tail -n 1)
  [[ -n "$l" ]] && grep -q '"level":"Metadata"' <<<"$l" && ! grep -q 'do-not-log-me\|ZG8tbm90LWxvZy1tZQ' <<<"$l"
}
t16_pod_rr() { alog '"name":"audit-probe"' | grep '"verb":"create"' | grep '"resource":"pods"' | grep -q '"level":"RequestResponse"'; }
t16_pod_get() {
  local l; l=$(alog '"name":"audit-probe"' | grep '"verb":"get"' | grep '"resource":"pods"' | tail -n 1)
  [[ -n "$l" ]] && grep -q '"level":"Metadata"' <<<"$l"
}
t16_ready() {
  [[ "$(kubectl get --raw=/readyz 2>/dev/null)" == "ok" ]] &&
  [[ "$(jp pod kube-apiserver-controlplane -n kube-system -o jsonpath='{.status.containerStatuses[0].ready}')" == "true" ]]
}
t16() {
  t16_probe
  check 2 "[A] anonymous GET /api/v1/namespaces is refused with 401" \
    eq "$(curl -sk -m 5 -o /dev/null -w '%{http_code}' $APISERVER/api/v1/namespaces)" "401"
  check 1 "[A] anonymous GET /livez still answers ok (kubelet probes keep working)" \
    eq "$(curl -sk -m 5 $APISERVER/livez)" "ok"
  check 1 "[A] NodeRestriction is in --enable-admission-plugins" \
    bash -c "sudo grep -E -- '--enable-admission-plugins=' /etc/kubernetes/manifests/kube-apiserver.yaml | grep -q NodeRestriction"
  check 1 "[A] kube-apiserver Ready and /readyz ok" t16_ready
  check 2 "[B] a new Secret is stored as k8s:enc:aescbc:v1:key1:" eq "$(etcd_prefix t16 enc-probe)" "k8s:enc:aescbc:v1:key1:"
  check 2 "[B] the pre-existing Secret legacy-secret is re-encrypted too" eq "$(etcd_prefix t16 legacy-secret)" "k8s:enc:aescbc:v1:key1:"
  check 1 "[B] legacy-secret is still readable through the API" \
    eq "$(jp secret legacy-secret -n t16 -o jsonpath='{.data.password}' | base64 -d)" "written-before-encryption"
  check 1 "[C] audit flags: policy file, log path, maxage 7, maxbackup 2" \
    bash -c "$(declare -f t16_cmd); t16_cmd '--audit-policy-file=/etc/kubernetes/audit/audit-policy.yaml' && t16_cmd '--audit-log-path=/var/log/kubernetes/audit/audit.log' && t16_cmd '--audit-log-maxage=7' && t16_cmd '--audit-log-maxbackup=2'"
  check 2 "[C] Secret creation logged at Metadata, without the secret value" t16_secret_meta
  check 2 "[C] Pod creation in t16 logged at RequestResponse" t16_pod_rr
  check 1 "[C] Pod read in t16 logged at Metadata (only mutations at RequestResponse)" t16_pod_get
  kubectl -n t16 delete pod audit-probe --ignore-not-found --wait=false >/dev/null 2>&1
}

# --------------------------------------------------------------------------------------------- main
report() {
  local total=0 totalmax=0 line
  printf '%-6s %-7s\n' "Task" "Score"
  for i in $(seq -w 1 16); do
    if [[ -f "$RESULTS/$i.txt" ]]; then
      line=$(head -n1 "$RESULTS/$i.txt")
      printf '%-6s %s/%s\n' "$i" ${line}
      total=$((total + ${line%% *})); totalmax=$((totalmax + ${line##* }))
    else
      printf '%-6s %s\n' "$i" "not recorded"
    fi
  done
  echo "-----------------"
  echo "Total: ${total} / 100 points (graded tasks: ${totalmax} points). Pass mark of the real CKS: 67%."
  if [[ -f "$RESULTS/start" ]]; then
    echo "Time used: $(( ( $(date +%s) - $(cat "$RESULTS/start") ) / 60 )) minutes (limit 120)."
  fi
  echo; echo "Details per task:"; for f in "$RESULTS"/??.txt; do [[ -f "$f" ]] && { echo "Task $(basename "$f" .txt):"; tail -n +2 "$f"; }; done
}

case "${1:-}" in
  start)
    date +%s > "$RESULTS/start"
    echo "Timer started at $(date +%H:%M). Stop at $(date -d '+120 min' +%H:%M)." ;;
  report)
    report ;;
  [0-9]|[0-9][0-9])
    n=$(printf '%02d' "$((10#$1))")
    declare -F "t$n" >/dev/null || { echo "No task $n (1-16)." >&2; exit 1; }
    "t$n"
    { echo "$score $max"; printf '%s' "$notes"; } > "$RESULTS/$n.txt"
    if [[ "${2:-}" == "--show" ]]; then echo "Task $n: $score/$max"; printf '%s' "$notes"; else echo "Task $n recorded."; fi ;;
  *)
    echo "Usage: $0 start | <task 1-16> [--show] | report" >&2; exit 1 ;;
esac
