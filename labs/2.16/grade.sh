#!/usr/bin/env bash
# grade.sh - silent score recorder for the CKA mock exam (module 2.16).
#
# Runs on: controlplane, as your normal lab user.
#   bash labs/2.16/grade.sh start     # record the start time (do this when you start the 2-hour timer)
#   bash labs/2.16/grade.sh 05        # grade Task 5 NOW and store the result WITHOUT showing it
#   bash labs/2.16/grade.sh report    # after the exam: show every stored result and the total
#   bash labs/2.16/grade.sh 05 --show # grade one task and show the details (for review after the exam)
#
# Why grade right after each task? The real exam gives every task its own cluster. Here all 17 tasks
# share one cluster, and Tasks 8, 15 and 17 disturb nodes. Recording each task as soon as you finish it
# freezes its result, exactly like separate clusters would. Re-running a task's grade overwrites it.
#
# The checks look only at the result, never at how you got there - like the real exam.
set -uo pipefail

RESULTS=/opt/course/results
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
eq()  { [[ "$1" == "$2" ]]; }                                   # string equality
not() { ! "$@"; }
jp()  { kubectl get "$@" 2>/dev/null; }                         # kubectl get ... -o jsonpath=...
ready_ok() { [[ "$(jp node "$1" -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}')" == "True" ]]; }

# --------------------------------------------------------------------------------------------- Task 1
can() { kubectl auth can-i "$@" --as=system:serviceaccount:t01:deploy-bot; }
t01() {
  check 1 "ServiceAccount t01/deploy-bot exists" kubectl -n t01 get serviceaccount deploy-bot
  check 1 "deploy-bot can create and delete deployments in t01 (not in default)" \
    bash -c "$(declare -f can); can create deployments.apps -n t01 && can delete deployments.apps -n t01 && ! can create deployments.apps -n default"
  check 1 "deploy-bot can get, list and watch pods in t01" \
    bash -c "$(declare -f can); can get pods -n t01 && can list pods -n t01 && can watch pods -n t01"
  check 1 "deploy-bot can NOT delete pods in t01" not can delete pods -n t01
  check 1 "deploy-bot can list nodes (cluster-wide)" can list nodes
}
# --------------------------------------------------------------------------------------------- Task 2
t02_endpoints() {
  local n; n=$(jp endpointslice -n t02 -l kubernetes.io/service-name=web-np \
    -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\n"}{end}' | grep -c .)
  [[ "$n" -eq 2 ]] && curl -s -m 5 http://worker-1:30080 | grep -qi nginx
}
t02() {
  check 1 "Service t02/web-np is type NodePort" eq "$(jp svc web-np -n t02 -o jsonpath='{.spec.type}')" NodePort
  check 1 "nodePort is 30080 and port is 80" eq "$(jp svc web-np -n t02 -o jsonpath='{.spec.ports[0].nodePort}/{.spec.ports[0].port}')" "30080/80"
  check 1 "2 endpoints and nginx answers on worker-1:30080" t02_endpoints
  check 1 "/opt/course/02/fqdn.txt holds the Service FQDN" \
    eq "$(tr -d '[:space:]' < /opt/course/02/fqdn.txt 2>/dev/null)" "web-np.t02.svc.cluster.local"
}
# --------------------------------------------------------------------------------------------- Task 3
t03_mount() {
  [[ "$(kubectl -n t03 exec cfg-pod -- cat /etc/app-sec/API_KEY 2>/dev/null)" == "s3cr3t-k3y" ]] &&
  [[ "$(jp pod cfg-pod -n t03 -o jsonpath='{.spec.containers[0].volumeMounts[?(@.mountPath=="/etc/app-sec")].readOnly}')" == "true" ]]
}
t03() {
  check 1 "ConfigMap app-cfg has MODE=production and LOG_LEVEL=info" \
    eq "$(jp cm app-cfg -n t03 -o jsonpath='{.data.MODE}/{.data.LOG_LEVEL}')" "production/info"
  check 1 "Secret app-sec has API_KEY=s3cr3t-k3y" \
    eq "$(jp secret app-sec -n t03 -o jsonpath='{.data.API_KEY}' | base64 -d)" "s3cr3t-k3y"
  check 1 "cfg-pod runs with MODE and LOG_LEVEL as environment variables" \
    eq "$(kubectl -n t03 exec cfg-pod -- sh -c 'echo $MODE/$LOG_LEVEL' 2>/dev/null)" "production/info"
  check 1 "Secret mounted read-only at /etc/app-sec" t03_mount
}
# --------------------------------------------------------------------------------------------- Task 4
t04_top() {
  local name; name=$(tr -d '[:space:]' < /opt/course/04/top-cpu.txt 2>/dev/null)
  [[ "$name" == cpu-burner-* ]] && kubectl -n t04 get pod "$name"
}
t04() {
  check 1 "top-cpu.txt names the cpu-burner Pod" t04_top
  check 1 "restarts.txt names the Pod with the most restarts (flaky)" \
    eq "$(tr -d '[:space:]' < /opt/course/04/restarts.txt 2>/dev/null)" "flaky"
  check 2 "flaky-previous.log holds the crashed container's output" \
    bash -c "grep -q FLAKY-RUN /opt/course/04/flaky-previous.log && grep -q 'fatal - config missing' /opt/course/04/flaky-previous.log"
}
# --------------------------------------------------------------------------------------------- Task 5
t05_logger() {
  local node; node=$(jp pods -n t05 -l app=logger -o jsonpath='{.items[?(@.status.phase=="Running")].spec.nodeName}')
  [[ "$node" == "worker-1" ]] && $SSH worker-1 'sudo test -s /mnt/data/t05/log.txt'
}
t05() {
  check 1 "PV logs-pv: 200Mi, RWO, Retain, class manual, hostPath /mnt/data/t05" \
    eq "$(jp pv logs-pv -o jsonpath='{.spec.capacity.storage}|{.spec.accessModes[0]}|{.spec.persistentVolumeReclaimPolicy}|{.spec.storageClassName}|{.spec.hostPath.path}')" \
       "200Mi|ReadWriteOnce|Retain|manual|/mnt/data/t05"
  check 1 "PV logs-pv is pinned to worker-1 (nodeAffinity)" \
    eq "$(jp pv logs-pv -o jsonpath='{.spec.nodeAffinity.required.nodeSelectorTerms[0].matchExpressions[0].values[0]}')" "worker-1"
  check 2 "PVC t05/logs-pvc is Bound to logs-pv" \
    eq "$(jp pvc logs-pvc -n t05 -o jsonpath='{.status.phase}/{.spec.volumeName}')" "Bound/logs-pv"
  check 2 "logger runs on worker-1 and /mnt/data/t05/log.txt has content" t05_logger
}
# --------------------------------------------------------------------------------------------- Task 6
t06() {
  check 2 "shop runs nginx:1.31 and the rollout is complete" \
    bash -c '[[ "$(kubectl -n t06 get deploy shop -o jsonpath="{.spec.template.spec.containers[0].image}")" == "nginx:1.31" ]] &&
             kubectl -n t06 rollout status deploy shop --timeout=5s'
  check 1 "shop has 4 replicas, all available" \
    eq "$(jp deploy shop -n t06 -o jsonpath='{.spec.replicas}/{.status.availableReplicas}')" "4/4"
  check 1 "strategy maxSurge=2, maxUnavailable=0" \
    eq "$(jp deploy shop -n t06 -o jsonpath='{.spec.strategy.rollingUpdate.maxSurge}/{.spec.strategy.rollingUpdate.maxUnavailable}')" "2/0"
}
# --------------------------------------------------------------------------------------------- Task 7
t07() {
  check 2 "snapshot file exists and is not empty" sudo test -s /opt/course/07/etcd-snapshot.db
  check 2 "etcdutl accepts it as a valid snapshot" sudo etcdutl snapshot status /opt/course/07/etcd-snapshot.db
  check 2 "snapshot-status.txt holds the status table" \
    bash -c "grep -q REVISION /opt/course/07/snapshot-status.txt && grep -q HASH /opt/course/07/snapshot-status.txt"
}
# --------------------------------------------------------------------------------------------- Task 8
t08() {
  check 4 "worker-2 is Ready" ready_ok worker-2
  check 2 "kubelet on worker-2 is enabled (survives a reboot)" \
    eq "$($SSH worker-2 'systemctl is-enabled kubelet' 2>/dev/null)" "enabled"
  check 2 "kubelet config points at the real cluster CA" \
    $SSH worker-2 "sudo grep -q 'clientCAFile: /etc/kubernetes/pki/ca.crt' /var/lib/kubelet/config.yaml"
}
# --------------------------------------------------------------------------------------------- Task 9
curl_billing() { kubectl -n "$1" exec "deploy/$2" -- curl -s -m 3 -o /dev/null -w '%{http_code}' http://billing-svc.billing:8080/hostname 2>/dev/null; }
t09_slices() {
  local n; n=$(jp endpointslice -n billing -l kubernetes.io/service-name=billing-svc \
    -o jsonpath='{range .items[*].endpoints[?(@.conditions.ready==true)]}{.addresses[0]}{"\n"}{end}' | grep -c .)
  [[ "$n" -eq 2 ]]
}
t09() {
  check 2 "[A] billing-svc selects app=billing" eq "$(jp svc billing-svc -n billing -o jsonpath='{.spec.selector.app}')" "billing"
  check 2 "[A] billing-svc has 2 ready endpoints" t09_slices
  check 2 "[A] edge/gateway reaches billing-svc:8080" eq "$(curl_billing edge gateway)" "200"
  check 1 "[B] a NetworkPolicy in billing selects app=billing for Ingress on port 8080" \
    bash -c "kubectl -n billing get networkpolicy -o jsonpath='{range .items[*]}{.spec.podSelector.matchLabels.app}|{.spec.policyTypes}|{.spec.ingress[*].ports[*].port}{\"\n\"}{end}' | grep -q '^billing|.*Ingress.*|8080$'"
  check 2 "[B] edge/scanner (wrong pod label) is blocked" not eq "$(curl_billing edge scanner)" "200"
  check 2 "[B] partner/gateway (wrong namespace) is blocked" not eq "$(curl_billing partner gateway)" "200"
  check 1 "[B] edge/gateway is still allowed with the policy in place" eq "$(curl_billing edge gateway)" "200"
}
# --------------------------------------------------------------------------------------------- Task 10
t10() {
  check 1 "HPA t10/api targets Deployment api" \
    eq "$(jp hpa.v2.autoscaling api -n t10 -o jsonpath='{.spec.scaleTargetRef.kind}/{.spec.scaleTargetRef.name}')" "Deployment/api"
  check 1 "minReplicas 2, maxReplicas 6" eq "$(jp hpa.v2.autoscaling api -n t10 -o jsonpath='{.spec.minReplicas}/{.spec.maxReplicas}')" "2/6"
  check 1 "target: CPU utilization 60%" \
    eq "$(jp hpa.v2.autoscaling api -n t10 -o jsonpath='{.spec.metrics[0].resource.name}/{.spec.metrics[0].resource.target.averageUtilization}')" "cpu/60"
  check 1 "scale-down stabilization window 60 s" \
    eq "$(jp hpa.v2.autoscaling api -n t10 -o jsonpath='{.spec.behavior.scaleDown.stabilizationWindowSeconds}')" "60"
}
# --------------------------------------------------------------------------------------------- Task 11
t11_crds() {
  diff <(kubectl get crd -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' | grep '\.gateway\.networking\.k8s\.io$' | sort) \
       <(tr -d ' \r' < /opt/course/11/gateway-crds.txt | grep -v '^$' | sed 's#^customresourcedefinition.apiextensions.k8s.io/##' | sort)
}
t11() {
  check 3 "Helm release eg (gateway-helm 1.10.0) is deployed in envoy-gateway-system" \
    bash -c "helm -n envoy-gateway-system list --deployed -o json | grep '\"name\":\"eg\"' | grep -q '1\.10\.0'"
  check 1 "Deployment envoy-gateway is Available" \
    eq "$(jp deploy envoy-gateway -n envoy-gateway-system -o jsonpath='{.status.conditions[?(@.type=="Available")].status}')" "True"
  check 2 "gateway-crds.txt lists exactly the gateway.networking.k8s.io CRDs" t11_crds
  check 2 "GatewayClass eg uses the Envoy controller and is Accepted" \
    eq "$(jp gatewayclass eg -o jsonpath='{.spec.controllerName}/{.status.conditions[?(@.type=="Accepted")].status}')" \
       "gateway.envoyproxy.io/gatewayclass-controller/True"
}
# --------------------------------------------------------------------------------------------- Task 12
t12_weights() {
  local rules; rules=$(jp httproute web-route -n t12 -o jsonpath='{range .spec.rules[*]}{range .backendRefs[*]}{.name}={.weight},{end};{end}')
  grep -qE '(^|;)(app-v1=80,app-v2=20,|app-v2=20,app-v1=80,);' <<<"$rules"
}
t12_canary() {
  local svc pid out ok=0
  svc=$(jp svc -n envoy-gateway-system -l gateway.envoyproxy.io/owning-gateway-namespace=t12,gateway.envoyproxy.io/owning-gateway-name=web-gw \
        -o jsonpath='{.items[0].metadata.name}')
  [[ -n "$svc" ]] || return 1
  kubectl -n envoy-gateway-system port-forward "svc/$svc" 18888:80 >/dev/null 2>&1 & pid=$!
  sleep 3
  for _ in 1 2 3 4 5; do
    out=$(curl -s -m 3 -H 'Host: shop.example.com' -H 'x-canary: true' http://127.0.0.1:18888/hostname)
    [[ "$out" == app-v2-* ]] || ok=1
  done
  kill "$pid" 2>/dev/null; wait "$pid" 2>/dev/null
  return $ok
}
t12() {
  # Accepted, not Programmed: without a LoadBalancer the Envoy Service gets no address, and Envoy Gateway
  # then reports Programmed=False (reason AddressNotAssigned) even though traffic flows through port-forward.
  check 1 "Gateway t12/web-gw uses class eg and is Accepted" \
    eq "$(jp gateway web-gw -n t12 -o jsonpath='{.spec.gatewayClassName}/{.status.conditions[?(@.type=="Accepted")].status}')" "eg/True"
  check 1 "HTTPRoute t12/web-route is Accepted by web-gw" \
    eq "$(jp httproute web-route -n t12 -o jsonpath='{.status.parents[0].parentRef.name}/{.status.parents[0].conditions[?(@.type=="Accepted")].status}')" "web-gw/True"
  check 2 "one rule splits traffic app-v1=80 / app-v2=20" t12_weights
  check 2 "requests with header x-canary: true always reach app-v2" t12_canary
}
# --------------------------------------------------------------------------------------------- Task 13
t13() {
  check 1 "ConfigMap orders-config was not changed" \
    eq "$(jp cm orders-config -n t13 -o jsonpath='{.data}')" '{"db_host":"orders-db.t13.svc.cluster.local"}'
  check 1 "DB_HOST still comes from the ConfigMap key db_host" \
    eq "$(jp deploy orders -n t13 -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="DB_HOST")].valueFrom.configMapKeyRef.key}')" "db_host"
  check 2 "both replicas of orders are Ready" eq "$(jp deploy orders -n t13 -o jsonpath='{.status.readyReplicas}')" "2"
  check 1 "Service orders has 2 ready endpoints" \
    eq "$(jp endpointslice -n t13 -l kubernetes.io/service-name=orders -o jsonpath='{range .items[*].endpoints[?(@.conditions.ready==true)]}x{end}')" "xx"
}
# --------------------------------------------------------------------------------------------- Task 14
t14() {
  check 1 "StorageClass local-wffc: no-provisioner + WaitForFirstConsumer" \
    eq "$(jp sc local-wffc -o jsonpath='{.provisioner}/{.volumeBindingMode}')" "kubernetes.io/no-provisioner/WaitForFirstConsumer"
  check 1 "local-wffc is the one and only default StorageClass" \
    eq "$(kubectl get sc -o jsonpath='{range .items[*]}{.metadata.name}={.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' | grep '=true$')" "local-wffc=true"
  check 1 "claim-a got class local-wffc and is Bound to t14-pv" \
    eq "$(jp pvc claim-a -n t14 -o jsonpath='{.spec.storageClassName}/{.status.phase}/{.spec.volumeName}')" "local-wffc/Bound/t14-pv"
  check 1 "Pod consumer runs on worker-2" \
    eq "$(jp pod consumer -n t14 -o jsonpath='{.status.phase}/{.spec.nodeName}')" "Running/worker-2"
}
# --------------------------------------------------------------------------------------------- Task 15
t15_spread() {
  local nodes; nodes=$(jp pods -n default -l app=checkout -o jsonpath='{range .items[?(@.status.phase=="Running")]}{.spec.nodeName}{"\n"}{end}')
  [[ "$(jp deploy checkout -n default -o jsonpath='{.status.readyReplicas}')" == "2" ]] &&
  [[ "$(sort -u <<<"$nodes" | grep -c .)" -eq 2 ]] && [[ "$(grep -c . <<<"$nodes")" -eq 2 ]]
}
t15_schedulable() { ready_ok worker-1 && [[ -z "$(jp node worker-1 -o jsonpath='{.spec.unschedulable}')" ]]; }
t15() {
  local cp; cp=$(jp node controlplane -o jsonpath='{.status.nodeInfo.kubeletVersion}')
  check 3 "[A] worker-1 kubelet matches the control plane (${cp})" \
    eq "$(jp node worker-1 -o jsonpath='{.status.nodeInfo.kubeletVersion}')" "$cp"
  check 1 "[A] kubeadm on worker-1 matches too" eq "$($SSH worker-1 'kubeadm version -o short' 2>/dev/null)" "$cp"
  check 2 "[A] worker-1 is Ready and schedulable (uncordoned)" t15_schedulable
  check 1 "[B] checkout has required podAntiAffinity on kubernetes.io/hostname" \
    eq "$(jp deploy checkout -n default -o jsonpath='{.spec.template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution[0].topologyKey}')" "kubernetes.io/hostname"
  check 2 "[B] 2 ready replicas on 2 different nodes" t15_spread
}
# --------------------------------------------------------------------------------------------- Task 16
dns() { kubectl run "grade-dns-$RANDOM" --rm -i --restart=Never --image=busybox:1.37 --quiet -- nslookup "$1" 2>/dev/null; }
t16() {
  check 2 "legacy-db.corp.internal resolves to 192.0.2.10" bash -c "$(declare -f dns); dns legacy-db.corp.internal | grep -q '192.0.2.10'"
  check 1 "cluster names still resolve (kubernetes.default.svc.cluster.local)" \
    bash -c "$(declare -f dns); dns kubernetes.default.svc.cluster.local | grep -q 'Name:'"
  check 1 "all CoreDNS replicas are Ready" \
    bash -c '[[ "$(kubectl -n kube-system get deploy coredns -o jsonpath="{.status.readyReplicas}")" == "$(kubectl -n kube-system get deploy coredns -o jsonpath="{.spec.replicas}")" ]]'
}
# --------------------------------------------------------------------------------------------- Task 17
t17() {
  check 3 "kube-scheduler is Running and Ready" \
    eq "$(jp pods -n kube-system -l component=kube-scheduler -o jsonpath='{.items[0].status.containerStatuses[0].ready}')" "true"
  check 3 "all 3 pending-app Pods are scheduled and Ready" eq "$(jp deploy pending-app -n t17 -o jsonpath='{.status.readyReplicas}')" "3"
  check 1 "/etc/kubernetes/manifests holds only the 4 control-plane manifests" \
    eq "$(sudo ls /etc/kubernetes/manifests | sort | tr '\n' ' ')" "etcd.yaml kube-apiserver.yaml kube-controller-manager.yaml kube-scheduler.yaml "
}

# --------------------------------------------------------------------------------------------- main
report() {
  local total=0 totalmax=0 line
  printf '%-6s %-7s\n' "Task" "Score"
  for i in $(seq -w 1 17); do
    if [[ -f "$RESULTS/$i.txt" ]]; then
      line=$(head -n1 "$RESULTS/$i.txt")                       # "<score> <max>"
      printf '%-6s %s/%s\n' "$i" ${line}
      total=$((total + ${line%% *})); totalmax=$((totalmax + ${line##* }))
    else
      printf '%-6s %s\n' "$i" "not recorded"
    fi
  done
  echo "-----------------"
  echo "Total: ${total} / 100 points (graded tasks: ${totalmax} points). Pass mark of the real CKA: 66%."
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
    declare -F "t$n" >/dev/null || { echo "No task $n (1-17)." >&2; exit 1; }
    "t$n"
    { echo "$score $max"; printf '%s' "$notes"; } > "$RESULTS/$n.txt"
    if [[ "${2:-}" == "--show" ]]; then echo "Task $n: $score/$max"; printf '%s' "$notes"; else echo "Task $n recorded."; fi ;;
  *)
    echo "Usage: $0 start | <task 1-17> [--show] | report" >&2; exit 1 ;;
esac
