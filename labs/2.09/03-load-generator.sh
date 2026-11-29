#!/usr/bin/env bash
# 03-load-generator.sh - make the log-processor Pods busy so the HPA has something to react to (module 2.09).
#
# Run on your computer (kind) or on controlplane (kubeadm VMs), from the repository root:
#   bash labs/2.09/03-load-generator.sh            # 240 s of load on every running log-processor Pod
#   bash labs/2.09/03-load-generator.sh 120        # 120 s instead
#
# How it works: for each running Pod it starts an endless shell loop inside the "app" container with
# kubectl exec. A process started by exec runs in the container's cgroup, so its CPU use counts for
# the container, exactly as if the app itself were busy. The loop wants a full core, but the app
# container's CPU limit (200m) throttles it to 0.2 core. The Pod's CPU request is 100m + 100m = 200m,
# so the Pod reports about 100% utilization against a 65% target.
# busybox "timeout" kills the loop after DURATION seconds, so nothing keeps running if you close
# the terminal. Ctrl+C stops only the local kubectl exec processes: the loops inside the containers
# keep running until their timeout ends. To stop them at once, delete the Pods (the Deployment
# replaces them) or wait for the timeout.
set -uo pipefail

DURATION="${1:-240}"
NS="${NS:-default}"
SELECTOR="${SELECTOR:-app=log-processor}"
CONTAINER="${CONTAINER:-app}"

pods=$(kubectl -n "$NS" get pods -l "$SELECTOR" --field-selector=status.phase=Running -o name)
if [ -z "$pods" ]; then
  echo "No running Pods match $SELECTOR in namespace $NS." >&2
  exit 1
fi

trap 'echo "Stopping load..."; kill $(jobs -p) 2>/dev/null; exit 0' INT TERM

for p in $pods; do
  echo "Loading $p (container $CONTAINER) for ${DURATION}s"
  kubectl -n "$NS" exec "$p" -c "$CONTAINER" -- \
    timeout "$DURATION" sh -c 'while :; do :; done' >/dev/null 2>&1 &
done

wait
echo "Load finished. Watch the HPA scale down: kubectl get hpa log-processor -w"
