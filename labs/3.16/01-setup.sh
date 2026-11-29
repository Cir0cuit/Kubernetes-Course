#!/usr/bin/env bash
# 01-setup.sh - build the starting state of the CKS mock exam (module 3.16). Run it BEFORE you start the timer.
#
# Runs on: controlplane, as your normal lab user, from the repository root:
#   bash labs/3.16/01-setup.sh
# Needs:   kubectl access, passwordless sudo on every node, 'ssh worker-1' and 'ssh worker-2',
#          internet access, and the tools from 00-prepare-nodes.sh.
#
# What it does:
#   - checks the cluster and the tools
#   - backs up what the mock changes (kube-apiserver manifest, worker-1 kubelet config, Falco local rules)
#     to /root/mock-backup-3.16 on each node (only on the FIRST run, so a re-run never overwrites the original)
#   - DELETES and recreates the mock namespaces and objects (billing, edge, partner, core, t04-t16)
#   - creates /opt/course/01 ... /opt/course/16 on controlplane (answer files go there)
#   - plants the starting faults: a weakened kubelet on worker-1 (Task 2), tampered binaries (Task 3),
#     an FTP server and a second UID-0 account on worker-2 (Task 8)
# It does NOT touch the kube-apiserver: Task 16 starts from whatever your API server runs now.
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
say "1/8 Checking the cluster and the tools"
for n in controlplane worker-1 worker-2; do
  kubectl get node "$n" >/dev/null 2>&1 || die "node '$n' not found. The mock exam needs the kubeadm VMs from 0.05/2.02."
done
for n in worker-1 worker-2; do
  $SSH "$n" 'sudo -n true' || die "cannot 'ssh $n' with passwordless sudo (module 0.05)."
done
sudo -n true 2>/dev/null || die "passwordless sudo is required on controlplane."
for t in trivy kubesec openssl curl; do
  command -v "$t" >/dev/null || die "'$t' missing on controlplane. Run: bash labs/3.16/00-prepare-nodes.sh"
done
for t in kube-bench runsc falco apparmor_parser; do
  $SSH worker-1 "command -v $t" >/dev/null 2>&1 || die "'$t' missing on worker-1. Run: bash labs/3.16/00-prepare-nodes.sh"
done
[[ "$(kubectl get node worker-1 -o jsonpath='{.metadata.labels.sandbox}')" == "gvisor" ]] \
  || die "worker-1 lacks the label sandbox=gvisor. Run: bash labs/3.16/00-prepare-nodes.sh"
kubectl wait --for=condition=Ready node --all --timeout=60s >/dev/null || die "not every node is Ready. Fix the cluster first."
kubectl -n kube-system get pods -o name | grep -qE 'calico|cilium' \
  || warn "no Calico or Cilium Pods found: NetworkPolicy (Task 1) may not be enforced by your CNI."
CP_VER="$(kubectl get node controlplane -o jsonpath='{.status.nodeInfo.kubeletVersion}')"
ARCH="$(dpkg --print-architecture)"
echo "Kubernetes ${CP_VER} on ${ARCH}"

# ---------------------------------------------------------------------------------------------------
say "2/8 Backups (first run only) and answer directories"
sudo mkdir -p /root/mock-backup-3.16
sudo test -e /root/mock-backup-3.16/kube-apiserver.yaml \
  || sudo cp /etc/kubernetes/manifests/kube-apiserver.yaml /root/mock-backup-3.16/kube-apiserver.yaml
$SSH worker-1 'sudo mkdir -p /root/mock-backup-3.16
  sudo test -e /root/mock-backup-3.16/kubelet-config.yaml || sudo cp /var/lib/kubelet/config.yaml /root/mock-backup-3.16/kubelet-config.yaml
  sudo touch -a /etc/falco/falco_rules.local.yaml
  sudo test -e /root/mock-backup-3.16/falco_rules.local.yaml || sudo cp /etc/falco/falco_rules.local.yaml /root/mock-backup-3.16/falco_rules.local.yaml'

sudo mkdir -p /opt/course/results "$BACKUP"
for i in $(seq -w 1 16); do sudo mkdir -p "/opt/course/$i"; done
sudo chown -R "$(id -un):$(id -gn)" /opt/course
rm -rf /opt/course/results/* /opt/course/??/* 2>/dev/null || true
$SSH worker-1 'sudo rm -rf /opt/course && sudo mkdir -p /opt/course/07 /opt/course/14'

if sudo grep -qE 'encryption-provider-config|audit-policy-file|authentication-config' /etc/kubernetes/manifests/kube-apiserver.yaml; then
  warn "kube-apiserver already has encryption, audit or authentication-config flags (from 3.02/3.09/3.15?)."
  warn "Task 16 then starts partly solved. That is fine; check every control against the task text anyway."
fi

# ---------------------------------------------------------------------------------------------------
say "3/8 Removing objects from an earlier run (this can take a minute)"
kubectl delete namespace billing edge partner core t04 t05 t06 t07 t10 t11 t12 t13 t14 t15 t16 \
  --ignore-not-found --wait=true
kubectl delete clusterrolebinding metrics-reader --ignore-not-found
kubectl delete runtimeclass sandboxed --ignore-not-found
kubectl delete validatingadmissionpolicybinding allowed-registries-binding --ignore-not-found
kubectl delete validatingadmissionpolicy allowed-registries --ignore-not-found
kubectl delete ingressclass exam-ingress --ignore-not-found

# ---------------------------------------------------------------------------------------------------
say "4/8 Kubernetes objects of every task"
for f in t01-capstone2 t04-web t05-rbac t06-frontend t09-capstone3 t10-untrusted t11-images t14-exporter t15-pods t16-legacy-secret; do
  kubectl apply -f "$HERE/setup/$f.yaml"
done
kubectl create namespace t07
kubectl create namespace t12
kubectl apply -f "$HERE/setup/t12-deploy.yaml"
cp "$HERE/setup/t12-deploy.yaml" /opt/course/12/deploy.yaml
cp "$HERE/setup/t12-Dockerfile" /opt/course/12/Dockerfile
kubectl create namespace t13
kubectl label namespace t13 registry-policy=enforced

# ---------------------------------------------------------------------------------------------------
say "5/8 Task 2: weakening the kubelet on worker-1 (anonymous auth, AlwaysAllow, read-only port)"
$SSH worker-1 'bash -s' <<'REMOTE'
set -euo pipefail
CFG=/var/lib/kubelet/config.yaml
sudo cp /root/mock-backup-3.16/kubelet-config.yaml "$CFG"           # start from the original every run
sudo sed -i '/^  anonymous:/{n;s/enabled: false/enabled: true/}' "$CFG"
sudo sed -i 's/^  mode: Webhook$/  mode: AlwaysAllow/' "$CFG"
if sudo grep -q '^readOnlyPort:' "$CFG"; then
  sudo sed -i 's/^readOnlyPort:.*/readOnlyPort: 10255/' "$CFG"
else
  echo 'readOnlyPort: 10255' | sudo tee -a "$CFG" >/dev/null
fi
sudo systemctl restart kubelet
REMOTE
kubectl wait --for=condition=Ready node/worker-1 --timeout=120s >/dev/null

# ---------------------------------------------------------------------------------------------------
say "6/8 Task 3: three kubectl binaries that all claim to be ${CP_VER}"
curl -fsSL -o /opt/course/03/kubectl-2 "https://dl.k8s.io/release/${CP_VER}/bin/linux/${ARCH}/kubectl"
sha512sum /opt/course/03/kubectl-2 | cut -d' ' -f1 > "$BACKUP/t03-genuine.sha512"
cp /opt/course/03/kubectl-2 /opt/course/03/kubectl-1
printf '\n# patched\n' >> /opt/course/03/kubectl-1                              # appended bytes
cp /opt/course/03/kubectl-2 /opt/course/03/kubectl-3
printf 'CKS!' | dd of=/opt/course/03/kubectl-3 bs=1 seek=1000000 conv=notrunc status=none   # 4 bytes changed in place
chmod +x /opt/course/03/kubectl-*
echo "${CP_VER}" > /opt/course/03/VERSION

# ---------------------------------------------------------------------------------------------------
say "7/8 Task 4 certificate, Task 7 AppArmor profile, Task 8 worker-2 findings, Task 14 Falco rules"
openssl req -x509 -newkey rsa:2048 -nodes -days 90 -subj "/CN=secure.example.com" \
  -addext "subjectAltName=DNS:secure.example.com" \
  -keyout /opt/course/04/tls.key -out /opt/course/04/tls.crt 2>/dev/null

scp -q "$HERE/setup/t07-k8s-deny-write" worker-1:/tmp/k8s-deny-write
$SSH worker-1 'sudo mv /tmp/k8s-deny-write /opt/course/07/k8s-deny-write
  if sudo aa-status 2>/dev/null | grep -q k8s-deny-write; then sudo apparmor_parser -R /opt/course/07/k8s-deny-write; fi
  sudo rm -f /etc/apparmor.d/k8s-deny-write'

$SSH worker-2 'bash -s' <<'REMOTE'
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
sudo -E apt-get update -qq
sudo -E apt-get install -y -qq vsftpd >/dev/null
sudo systemctl enable --now vsftpd >/dev/null 2>&1
getent passwd svc-backup >/dev/null || sudo useradd -o -u 0 -g 0 -M -d /root -s /bin/bash -c "backup service" svc-backup
REMOTE

$SSH worker-1 'sudo cp /root/mock-backup-3.16/falco_rules.local.yaml /etc/falco/falco_rules.local.yaml
  sudo systemctl restart falco-modern-bpf'

# ---------------------------------------------------------------------------------------------------
say "8/8 Waiting for the starting Pods"
kubectl -n billing rollout status deployment billing --timeout=180s
kubectl -n edge rollout status deployment gateway --timeout=180s
kubectl -n core rollout status deployment legacy-api --timeout=180s
kubectl -n t14 rollout status deployment metrics-agent --timeout=180s
kubectl -n t15 rollout status deployment ledger --timeout=180s
kubectl -n t11 wait --for=condition=Ready pod --all --timeout=300s || warn "a Task 11 image is slow to pull; it will catch up."

cat <<'EOF'

Setup complete. Before you start the timer:
  1. Open the exam paper in module 3.16 (do not open the solutions).
  2. Start the clock:   bash labs/3.16/grade.sh start
  3. After EACH task:   bash labs/3.16/grade.sh <task-number>    (records silently, no feedback)
  4. After 2 hours:     bash labs/3.16/grade.sh report
EOF
