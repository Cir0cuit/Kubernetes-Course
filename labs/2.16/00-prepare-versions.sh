#!/usr/bin/env bash
# 00-prepare-versions.sh - put the kubeadm lab cluster into the starting state of the CKA mock exam (module 2.16).
#
# Runs on: controlplane, as your normal lab user (needs sudo, kubectl access and 'ssh worker-2').
# Starting point: a fresh 3-node cluster built in module 2.02 at the OLDER minor, e.g.
#   sudo K8S_MINOR=v1.36 bash labs/kubeadm/install-prereqs.sh   (on every node)
#   sudo bash labs/kubeadm/init-controlplane.sh                  (on controlplane, then join the workers)
#
# What it does (the same commands module 2.04 explains, Parts B and C):
#   1. upgrades controlplane to the newest patch of TARGET_MINOR (default v1.37) with 'kubeadm upgrade apply'
#   2. upgrades worker-2 to the same version with 'kubeadm upgrade node'
#   3. leaves worker-1 on the old minor: upgrading worker-1 is Task 15 (Capstone Scenario 1) of the mock exam
#
# Usage:   bash labs/2.16/00-prepare-versions.sh
#          TARGET_MINOR=v1.38 bash labs/2.16/00-prepare-versions.sh   # when the exam has moved on
# Safe to re-run: nodes already on TARGET_MINOR are skipped.
set -euo pipefail

TARGET_MINOR="${TARGET_MINOR:-v1.37}"      # pkgs.k8s.io repo name, e.g. v1.37
MINOR_NUM="${TARGET_MINOR#v}"              # 1.37
SSH="ssh -o BatchMode=yes -o ConnectTimeout=5"
REPO_FILE=/etc/apt/sources.list.d/kubernetes.list

say() { printf '\n==> %s\n' "$*"; }
node_version() { kubectl get node "$1" -o jsonpath='{.status.nodeInfo.kubeletVersion}'; }

for n in controlplane worker-1 worker-2; do
  kubectl get node "$n" >/dev/null || { echo "Node $n not found. This script expects the course node names." >&2; exit 1; }
done
$SSH worker-2 true || { echo "Cannot 'ssh worker-2' from here (see module 0.05, SSH step)." >&2; exit 1; }

# ---------------------------------------------------------------------------------------------------
# 1. Control plane
# ---------------------------------------------------------------------------------------------------
if [[ "$(node_version controlplane)" == "v${MINOR_NUM}."* ]]; then
  say "controlplane already runs $(node_version controlplane) - skipping"
else
  say "Pointing the controlplane apt repository at ${TARGET_MINOR}"
  # pkgs.k8s.io has one repository per minor version; replace whatever /v1.NN/ is in the file.
  sudo sed -i "s#/v1\.[0-9]*/#/${TARGET_MINOR}/#" "$REPO_FILE"
  sudo apt-get update -q
  # Newest package of the target minor, e.g. 1.37.3-1.1 (column 3 of apt-cache madison).
  PKG="$(apt-cache madison kubeadm | awk '{print $3}' | grep "^${MINOR_NUM}\." | sort -V | tail -n1)"
  [[ -n "$PKG" ]] || { echo "No kubeadm ${MINOR_NUM}.x package found. Check ${REPO_FILE}." >&2; exit 1; }
  VER="v${PKG%%-*}"                         # 1.37.3-1.1 -> v1.37.3
  say "Upgrading controlplane to ${VER} (package ${PKG})"
  sudo apt-mark unhold kubeadm && sudo apt-get install -y kubeadm="$PKG" && sudo apt-mark hold kubeadm
  sudo kubeadm upgrade plan
  sudo kubeadm upgrade apply -y "$VER"     # -y: do not prompt for confirmation
  kubectl drain controlplane --ignore-daemonsets --delete-emptydir-data
  sudo apt-mark unhold kubelet kubectl && sudo apt-get install -y kubelet="$PKG" kubectl="$PKG" && sudo apt-mark hold kubelet kubectl
  sudo systemctl daemon-reload && sudo systemctl restart kubelet
  kubectl uncordon controlplane
fi

CP_VER="$(kubeadm version -o short)"      # e.g. v1.37.3 - the version the control plane now runs
PKG="${CP_VER#v}-*"                         # e.g. 1.37.3-*  (wildcard form used by the official docs)

# ---------------------------------------------------------------------------------------------------
# 2. worker-2 (worker-1 stays behind on purpose)
# ---------------------------------------------------------------------------------------------------
if [[ "$(node_version worker-2)" == "$CP_VER" ]]; then
  say "worker-2 already runs ${CP_VER} - skipping"
else
  say "Upgrading kubeadm on worker-2 and running 'kubeadm upgrade node'"
  $SSH worker-2 "sudo bash -s" <<EOF
set -euo pipefail
sed -i "s#/v1\.[0-9]*/#/${TARGET_MINOR}/#" ${REPO_FILE}
apt-get update -q
apt-mark unhold kubeadm && apt-get install -y kubeadm='${PKG}' && apt-mark hold kubeadm
kubeadm upgrade node
EOF
  kubectl drain worker-2 --ignore-daemonsets --delete-emptydir-data
  say "Upgrading kubelet and kubectl on worker-2"
  $SSH worker-2 "sudo bash -s" <<EOF
set -euo pipefail
apt-mark unhold kubelet kubectl && apt-get install -y kubelet='${PKG}' kubectl='${PKG}' && apt-mark hold kubelet kubectl
systemctl daemon-reload && systemctl restart kubelet
EOF
  kubectl uncordon worker-2
fi

say "Waiting for all nodes to be Ready"
kubectl wait --for=condition=Ready node --all --timeout=180s
kubectl get nodes
if [[ "$(node_version worker-1)" == "$CP_VER" ]]; then
  echo "WARNING: worker-1 already runs ${CP_VER}. Task 15 (Capstone 1) will have nothing to upgrade." >&2
  echo "Rebuild the cluster at the older minor if you want the full Task 15 experience." >&2
fi
echo "Done. Next: bash labs/2.16/01-setup.sh"
