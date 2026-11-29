#!/usr/bin/env bash
# 00-prepare-nodes.sh - install what the CKS mock exam (module 3.16) expects to be PRESENT on the nodes.
# On the real CKS these tools are pre-installed; you are tested on using them, not on installing them.
#
# Runs on: controlplane, as your normal lab user, from the repository root:
#   bash labs/3.16/00-prepare-nodes.sh
# Needs:   passwordless sudo on all nodes, 'ssh worker-1' and 'ssh worker-2', internet access.
#
# What it does (each step is skipped when already done, so re-running is safe):
#   controlplane : trivy, kubesec, kube-linter, syft, cosign (labs/3.00/install-cks-tools.sh)
#   worker-1     : kube-bench (same script with --node)
#                  gVisor runsc from the gVisor apt repo + a "runsc" handler in containerd 2.x
#                  node label sandbox=gvisor
#                  Falco (modern eBPF driver, automatic rule updates off)
# Versions follow modules 3.00, 3.07 and 3.14. Nothing here weakens a node; 01-setup.sh does that.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
SSH="ssh -o BatchMode=yes -o ConnectTimeout=5"
say() { printf '\n==> %s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

say "Checking nodes and SSH"
for n in controlplane worker-1 worker-2; do
  kubectl get node "$n" >/dev/null 2>&1 || die "node '$n' not found (the mock needs the kubeadm VMs from 0.05/2.02)."
done
for n in worker-1 worker-2; do
  $SSH "$n" 'sudo -n true' || die "'ssh $n' with passwordless sudo is required (module 0.05)."
done

# ------------------------------------------------------------------------------------ controlplane tools
if command -v trivy >/dev/null && command -v kubesec >/dev/null && command -v kube-linter >/dev/null; then
  say "controlplane: CKS client tools already installed"
else
  say "controlplane: installing the CKS client tools (pinned + checksum-verified)"
  bash "$REPO/labs/3.00/install-cks-tools.sh"
fi
say "controlplane: downloading the Trivy vulnerability database now, so Task 11 is not slowed down by it"
trivy image --download-db-only --quiet

# ------------------------------------------------------------------------------------ worker-1: kube-bench
if $SSH worker-1 'command -v kube-bench' >/dev/null 2>&1; then
  say "worker-1: kube-bench already installed"
else
  say "worker-1: installing kube-bench"
  scp -q "$REPO/labs/3.00/install-cks-tools.sh" worker-1:/tmp/install-cks-tools.sh
  $SSH worker-1 'bash /tmp/install-cks-tools.sh --node'
fi

# ------------------------------------------------------------------------------------ worker-1: gVisor
say "worker-1: gVisor (runsc) and the containerd handler"
$SSH worker-1 'bash -s' <<'REMOTE'
set -euo pipefail
if ! command -v runsc >/dev/null; then
  curl -fsSL https://gvisor.dev/archive.key | sudo gpg --dearmor --yes -o /usr/share/keyrings/gvisor-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/gvisor-archive-keyring.gpg] https://storage.googleapis.com/gvisor/releases release main" \
    | sudo tee /etc/apt/sources.list.d/gvisor.list >/dev/null
  sudo apt-get update -qq && sudo apt-get install -y -qq runsc
fi
CFG=/etc/containerd/config.toml
if ! sudo grep -q 'runtimes.runsc\]' "$CFG"; then
  sudo grep -q '^version = 3' "$CFG" \
    || { echo "containerd config is not 'version = 3' (containerd 2.x expected, module 2.02)" >&2; exit 1; }
  sudo cp "$CFG" /root/config.toml.before-3.16
  printf '\n[plugins."io.containerd.cri.v1.runtime".containerd.runtimes.runsc]\n  runtime_type = "io.containerd.runsc.v1"\n' \
    | sudo tee -a "$CFG" >/dev/null
  sudo systemctl restart containerd
fi
sudo containerd config dump | grep -q 'runtimes.runsc' && echo "runsc handler registered"
REMOTE
kubectl label node worker-1 sandbox=gvisor --overwrite

# ------------------------------------------------------------------------------------ worker-1: Falco
say "worker-1: Falco (modern eBPF)"
$SSH worker-1 'bash -s' <<'REMOTE'
set -euo pipefail
if ! command -v falco >/dev/null; then
  curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | sudo gpg --dearmor --yes -o /usr/share/keyrings/falco-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" \
    | sudo tee /etc/apt/sources.list.d/falcosecurity.list >/dev/null
  sudo apt-get update -qq
  sudo FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf FALCOCTL_ENABLED=no apt-get install -y -qq falco
fi
sudo systemctl enable --now falco-modern-bpf >/dev/null 2>&1 || true
systemctl is-active falco-modern-bpf && falco --version | head -n1
REMOTE

say "Done. Next: bash labs/3.16/01-setup.sh"
