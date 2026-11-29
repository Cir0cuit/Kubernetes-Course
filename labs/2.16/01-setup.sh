#!/usr/bin/env bash
# 01-setup.sh - build the starting state of the CKA mock exam (module 2.16). Run it BEFORE you start the timer.
#
# Runs on: controlplane, as your normal lab user, from the repository root:
#   bash labs/2.16/01-setup.sh
# Needs:   kubectl access, passwordless sudo, 'ssh worker-1' and 'ssh worker-2', helm, etcdctl + etcdutl.
#
# What it does:
#   - checks the cluster (node names, versions, SSH, tools) and installs metrics-server if missing
#   - creates /opt/course/01 ... /opt/course/17 (answer files go there, as on killer.sh)
#   - DELETES and recreates the mock namespaces (t01-t17, billing, edge, partner) and mock objects
#   - removes the "default" flag from every StorageClass (remembered, restored by 99-cleanup.sh)
#   - applies the starting state of every task
# It does NOT break anything yet: Tasks 8 and 17 start with their own break script.
#
# Re-running it resets the mock exam (your answers are deleted).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SSH="ssh -o BatchMode=yes -o ConnectTimeout=5"
BACKUP=/opt/course/.backup
say()  { printf '\n==> %s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

# ---------------------------------------------------------------------------------------------------
say "1/7 Checking the cluster and the tools"
for n in controlplane worker-1 worker-2; do
  kubectl get node "$n" >/dev/null 2>&1 || die "node '$n' not found. The mock exam needs the kubeadm VMs from 0.05/2.02."
done
for n in worker-1 worker-2; do
  $SSH "$n" true || die "cannot 'ssh $n' without a password (module 0.05, SSH step)."
done
sudo -n true 2>/dev/null || die "passwordless sudo is required on controlplane."
command -v helm >/dev/null || die "helm is missing. Install it (module 2.06 or https://helm.sh/docs/intro/install/)."
command -v etcdctl >/dev/null && command -v etcdutl >/dev/null \
  || die "etcdctl/etcdutl missing. Run: bash labs/2.05/install-etcd-tools.sh"

CP_VER="$(kubectl get node controlplane -o jsonpath='{.status.nodeInfo.kubeletVersion}')"
W1_VER="$(kubectl get node worker-1 -o jsonpath='{.status.nodeInfo.kubeletVersion}')"
W2_VER="$(kubectl get node worker-2 -o jsonpath='{.status.nodeInfo.kubeletVersion}')"
echo "controlplane=${CP_VER} worker-1=${W1_VER} worker-2=${W2_VER}"
[[ "$W1_VER" != "$CP_VER" ]] || warn "worker-1 already matches the control plane: Task 15 part A has nothing to upgrade (see 00-prepare-versions.sh)."
[[ "$W2_VER" == "$CP_VER" ]] || warn "worker-2 (${W2_VER}) differs from the control plane (${CP_VER}). Run 00-prepare-versions.sh first."
kubectl wait --for=condition=Ready node --all --timeout=60s >/dev/null || die "not every node is Ready. Fix the cluster first."

if sudo test -e /root/mock-backup || $SSH worker-2 'sudo test -e /root/mock-backup'; then
  warn "/root/mock-backup exists: a break script from an earlier run may still be active. Run: bash labs/2.16/restore.sh all"
fi
if helm -n envoy-gateway-system status eg >/dev/null 2>&1; then
  die "Helm release 'eg' already exists. Task 11 installs it. Remove it first: helm -n envoy-gateway-system uninstall eg"
fi
if kubectl get crd gateways.gateway.networking.k8s.io >/dev/null 2>&1; then
  warn "Gateway API CRDs already exist (module 2.11?). Task 11 still works: Helm skips CRDs that already exist."
fi

if ! kubectl get apiservice v1beta1.metrics.k8s.io >/dev/null 2>&1; then
  say "Installing metrics-server (lab only: --kubelet-insecure-tls, see module 2.09)"
  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
  kubectl -n kube-system patch deployment metrics-server --type=json \
    -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
  kubectl -n kube-system rollout status deployment metrics-server --timeout=180s
fi

# ---------------------------------------------------------------------------------------------------
say "2/7 Answer directories under /opt/course"
sudo mkdir -p /opt/course/results "$BACKUP"
for i in $(seq -w 1 17); do sudo mkdir -p "/opt/course/$i"; done
sudo chown -R "$(id -un):$(id -gn)" /opt/course
rm -f /opt/course/results/* /opt/course/??/* 2>/dev/null || true
sudo rm -f /opt/course/07/* 2>/dev/null || true        # an old etcd snapshot belongs to root

# Original CoreDNS Corefile, so 99-cleanup.sh can undo Task 16 (saved only once).
[[ -s "$BACKUP/Corefile" ]] || kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}' > "$BACKUP/Corefile"

# ---------------------------------------------------------------------------------------------------
say "3/7 Removing objects from an earlier run (this can take a minute)"
kubectl delete namespace t01 t02 t03 t04 t05 t06 t10 t12 t13 t14 t17 billing edge partner \
  --ignore-not-found --wait=true
kubectl delete deployment checkout -n default --ignore-not-found --wait=true
kubectl delete pv logs-pv t14-pv --ignore-not-found
kubectl delete clusterrolebinding deploy-bot-node-reader --ignore-not-found
kubectl delete clusterrole node-reader --ignore-not-found
kubectl delete storageclass local-wffc --ignore-not-found
kubectl delete gatewayclass eg --ignore-not-found 2>/dev/null || true
$SSH worker-1 'sudo rm -rf /mnt/data/t05'
$SSH worker-2 'sudo rm -rf /mnt/t14 && sudo mkdir -p /mnt/t14'     # a local PV needs an existing directory

# ---------------------------------------------------------------------------------------------------
say "4/7 Removing the default flag from every StorageClass (Task 14)"
# Print "name=<value of the default annotation>" per class, keep the ones set to true.
DEFAULTS="$(kubectl get storageclass -o jsonpath='{range .items[*]}{.metadata.name}={.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' \
  | grep '=true$' | cut -d= -f1 || true)"
if [[ -n "$DEFAULTS" ]]; then
  echo "$DEFAULTS" >> "$BACKUP/default-storageclasses.txt"
  for sc in $DEFAULTS; do
    kubectl annotate storageclass "$sc" storageclass.kubernetes.io/is-default-class=false --overwrite
  done
fi

# ---------------------------------------------------------------------------------------------------
say "5/7 Creating the starting state of every task"
kubectl create namespace t01
kubectl create namespace t03
kubectl create namespace t05
kubectl create namespace t17
for f in t02-web t04-monitoring t09-capstone2 t10-api t12-backends t13-orders t14-storage t15-checkout; do
  kubectl apply -f "$HERE/setup/$f.yaml"
done

# ---------------------------------------------------------------------------------------------------
say "6/7 Building the rollout history of Task 6 (revision 1 -> 2 -> broken 3)"
kubectl apply -f "$HERE/setup/t06-shop.yaml"
kubectl -n t06 rollout status deployment shop --timeout=180s
kubectl -n t06 set image deployment/shop web=nginx:1.31
kubectl -n t06 annotate deployment shop kubernetes.io/change-cause="v2: nginx 1.31" --overwrite
kubectl -n t06 rollout status deployment shop --timeout=180s
kubectl -n t06 set image deployment/shop web=nginx:1.31.99
kubectl -n t06 annotate deployment shop kubernetes.io/change-cause="v3: nginx 1.31.99 hotfix" --overwrite

# ---------------------------------------------------------------------------------------------------
say "7/7 Waiting for the starting Pods"
kubectl -n t02 rollout status deployment web --timeout=180s
kubectl -n t12 rollout status deployment app-v1 --timeout=180s
kubectl -n billing rollout status deployment billing --timeout=180s
kubectl -n edge rollout status deployment gateway --timeout=180s
kubectl -n default rollout status deployment checkout --timeout=180s
kubectl get pods -o wide -l app=checkout

cat <<'EOF'

Setup complete. Before you start the timer:
  1. Open the exam paper in module 2.16 (do not open the solutions).
  2. Start the clock:   bash labs/2.16/grade.sh start
  3. After EACH task:   bash labs/2.16/grade.sh <task-number>    (records silently, no feedback)
  4. After 2 hours:     bash labs/2.16/grade.sh report
EOF
