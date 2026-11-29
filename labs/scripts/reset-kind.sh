#!/usr/bin/env bash
# reset-kind.sh - delete and re-create a kind cluster from a config file, then wait until it is Ready.
#
# Why: many labs leave a cluster in a strange state on purpose (broken DNS, deleted Pods, policies that
# block everything). A fresh cluster takes about a minute and is the fastest way back to a known start.
#
# Runs on: your computer (Linux, macOS, or WSL2 on Windows) with Docker running and kind + kubectl
#          installed. On Windows without WSL2, run the same three kind/kubectl commands by hand in
#          PowerShell (see labs/README.md, "Reset the kind cluster").
#
# Usage (from the repository root; a config path you pass is relative to your current directory):
#   bash labs/scripts/reset-kind.sh                          # re-create the 3-node "course" cluster
#   bash labs/scripts/reset-kind.sh labs/kind/single-node.yaml   # re-create the "single" cluster
#   bash labs/scripts/reset-kind.sh --yes                    # do not ask before deleting
#
# Idempotent: if the cluster does not exist yet it is simply created; running it twice in a row gives
# the same result (a fresh, Ready cluster).

# -e: stop on the first failing command; -u: treat unset variables as errors;
# -o pipefail: a pipeline fails if any command in it fails (not only the last one).
set -euo pipefail

# Directory this script lives in, so default paths work no matter where you run it from.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Default config: the course cluster (1 control plane + 2 workers, name "course").
CONFIG="${SCRIPT_DIR}/../kind/course-cluster.yaml"
# Ask before deleting unless --yes / -y is given.
ASSUME_YES=false
# The kind release this course was written for (only used for a friendly warning).
EXPECTED_KIND="v0.33."

# Parse arguments: an optional --yes flag and an optional config file path.
for arg in "$@"; do
  case "$arg" in
    -y|--yes) ASSUME_YES=true ;;
    -h|--help)
      # Print the usage block at the top of this file (lines 2-17) and exit.
      sed -n '2,17p' "$0"; exit 0 ;;
    *) CONFIG="$arg" ;;
  esac
done

# Fail early with a clear message if the config file is missing.
if [[ ! -f "$CONFIG" ]]; then
  echo "ERROR: kind config file not found: $CONFIG" >&2
  exit 1
fi

# Check that the tools exist before doing anything destructive.
for tool in docker kind kubectl; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "ERROR: '$tool' is not installed or not on PATH. See module 0.05 (lab setup)." >&2
    exit 1
  fi
done

# kind needs a running container engine. 'docker info' fails if the Docker daemon is not reachable
# (for example Docker Desktop is not started, or WSL integration is off for this distro).
if ! docker info >/dev/null 2>&1; then
  echo "ERROR: Docker is not running (or this shell cannot reach it). Start Docker and retry." >&2
  exit 1
fi

# Warn (do not fail) when the kind version differs from the one the course was tested with.
# 'kind version' prints e.g. "kind v0.33.0 go1.25.1 linux/amd64".
KIND_VERSION="$(kind version | awk '{print $2}')"
if [[ "$KIND_VERSION" != ${EXPECTED_KIND}* ]]; then
  echo "WARNING: kind ${KIND_VERSION} found; this course was written for kind ${EXPECTED_KIND}x."
  echo "         The node image digest in the config belongs to kind v0.33.0 - check your release notes."
fi

# Read the cluster name from the 'name:' line of the config (first match, top-level key).
# Fallback "kind" is kind's own default name when the config has no name.
CLUSTER_NAME="$(awk '/^name:[[:space:]]*/{print $2; exit}' "$CONFIG" | tr -d "\"'")"
CLUSTER_NAME="${CLUSTER_NAME:-kind}"
echo "Config:  $CONFIG"
echo "Cluster: $CLUSTER_NAME (kubectl context kind-${CLUSTER_NAME})"

# Delete the cluster if it already exists. 'kind get clusters' lists one name per line.
if kind get clusters 2>/dev/null | grep -qx "$CLUSTER_NAME"; then
  if [[ "$ASSUME_YES" != true ]]; then
    # read -r: keep backslashes literal; -p: prompt text. Anything but y/Y aborts.
    read -r -p "Delete cluster '$CLUSTER_NAME' and ALL its workloads? [y/N] " answer
    if [[ "$answer" != [yY] ]]; then
      echo "Aborted. Nothing was changed."
      exit 0
    fi
  fi
  echo ">> Deleting existing cluster '$CLUSTER_NAME' ..."
  kind delete cluster --name "$CLUSTER_NAME"
fi

# Create the cluster. --wait makes kind wait until the control plane reports Ready (up to 3 minutes).
echo ">> Creating cluster '$CLUSTER_NAME' ..."
kind create cluster --config "$CONFIG" --wait 3m

# kind already switched the current context, but be explicit: every later command targets this cluster.
kubectl config use-context "kind-${CLUSTER_NAME}"

# Wait until every node (including the workers, which join last) reports Ready.
echo ">> Waiting for all nodes to become Ready ..."
kubectl wait --for=condition=Ready nodes --all --timeout=180s

# Wait for CoreDNS, because almost every lab needs DNS. Label k8s-app=kube-dns selects the CoreDNS Pods.
kubectl -n kube-system wait --for=condition=Ready pods -l k8s-app=kube-dns --timeout=180s

# Show the result so you can compare it with the expected output in the README.
echo
kubectl get nodes -o wide
echo
echo "Done. Cluster '$CLUSTER_NAME' is Ready. Current context: $(kubectl config current-context)"
