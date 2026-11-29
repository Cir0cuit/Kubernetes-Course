#!/usr/bin/env bash
# rehearsal-setup.sh - build the starting state of the exam-day dress rehearsal (module 4.01).
#
# Runs on: your computer (Windows: inside WSL2), from the repository root:
#   bash labs/4.01/rehearsal-setup.sh
# Optional settings (defaults match the course kind cluster from module 0.05):
#   CTX=kind-course CLUSTER=course bash labs/4.01/rehearsal-setup.sh
#
# What it does:
#   - DELETES and recreates the namespaces exam-a and exam-b (re-running resets the rehearsal)
#   - starts three Pods in exam-b, one of which crash-loops quickly (task 3)
#   - creates a Deployment "backend" and a Service "backend" whose selector is wrong (task 4)
#   - taints the last worker node with exam=rehearsal:NoSchedule (task 7)
#   - creates the answer folder ~/exam/ and removes old answers inside the control-plane node
# Undo everything with: bash labs/4.01/rehearsal-cleanup.sh
set -euo pipefail

CTX="${CTX:-kind-course}"
CLUSTER="${CLUSTER:-course}"
NODE_CONTAINER="${CLUSTER}-control-plane"
K="kubectl --context ${CTX}"

say() { printf '\n==> %s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

say "1/5 Checking the cluster"
$K get nodes >/dev/null 2>&1 || die "cannot reach context '${CTX}'. Is the kind cluster running? (kind get clusters)"
docker inspect "${NODE_CONTAINER}" >/dev/null 2>&1 \
  || die "container '${NODE_CONTAINER}' not found. Set CLUSTER=<your kind cluster name>."
WORKERS="$($K get nodes -l '!node-role.kubernetes.io/control-plane' -o name | wc -l)"
[ "${WORKERS}" -ge 2 ] || die "found ${WORKERS} worker node(s). The rehearsal needs 2 (the course cluster from 0.05 has 2)."
WORKER="$($K get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[-1:].metadata.name}')"

say "2/5 Resetting namespaces exam-a and exam-b"
$K delete namespace exam-a exam-b --ignore-not-found --wait=true
$K create namespace exam-a
$K create namespace exam-b

say "3/5 Creating the starting objects"
cat <<'EOF' | $K apply -f -
# Task 3: three Pods; api-2 crashes after 1 s, api-3 after 30 s, api-1 never.
apiVersion: v1
kind: Pod
metadata: {name: api-1, namespace: exam-b, labels: {app: api}}
spec:
  containers:
  - {name: api, image: busybox:1.37, command: ["sh", "-c", "sleep 3600"]}
---
apiVersion: v1
kind: Pod
metadata: {name: api-2, namespace: exam-b, labels: {app: api}}
spec:
  containers:
  - {name: api, image: busybox:1.37, command: ["sh", "-c", "sleep 1; exit 1"]}
---
apiVersion: v1
kind: Pod
metadata: {name: api-3, namespace: exam-b, labels: {app: api}}
spec:
  containers:
  - {name: api, image: busybox:1.37, command: ["sh", "-c", "sleep 30; exit 1"]}
---
# Task 4: the Deployment's Pods carry app=backend ...
apiVersion: apps/v1
kind: Deployment
metadata: {name: backend, namespace: exam-b, labels: {app: backend}}
spec:
  replicas: 2
  selector: {matchLabels: {app: backend}}
  template:
    metadata: {labels: {app: backend}}
    spec:
      containers:
      - name: nginx
        image: nginx:1.30
        ports: [{containerPort: 80}]
---
# ... but the Service selects app=backend-api, so it has no endpoints.
apiVersion: v1
kind: Service
metadata: {name: backend, namespace: exam-b}
spec:
  selector: {app: backend-api}
  ports: [{port: 80, targetPort: 80}]
EOF

say "4/5 Tainting node ${WORKER} with exam=rehearsal:NoSchedule"
$K taint node "${WORKER}" exam=rehearsal:NoSchedule --overwrite

say "5/5 Preparing answer locations"
mkdir -p "${HOME}/exam"
rm -f "${HOME}/exam/q3.txt" "${HOME}/exam/q7.txt"
docker exec "${NODE_CONTAINER}" rm -f /root/q6.txt /root/kube-apiserver.yaml.bak

$K -n exam-b rollout status deploy/backend --timeout=120s
printf '\nReady. Start a 40-minute timer, then open the task list in module 4.01 (lab step 3).\n'
printf 'Answer files on your computer go to: %s/exam/\n' "${HOME}"
printf 'The "exam host" for task 6 is the container %s (docker exec -it %s bash).\n' "${NODE_CONTAINER}" "${NODE_CONTAINER}"
