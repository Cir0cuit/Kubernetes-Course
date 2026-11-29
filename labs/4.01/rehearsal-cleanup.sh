#!/usr/bin/env bash
# rehearsal-cleanup.sh - undo everything rehearsal-setup.sh and your answers created (module 4.01).
#
# Runs on: your computer (Windows: inside WSL2), from the repository root:
#   bash labs/4.01/rehearsal-cleanup.sh
#   CTX=kind-course CLUSTER=course bash labs/4.01/rehearsal-cleanup.sh
set -uo pipefail

CTX="${CTX:-kind-course}"
CLUSTER="${CLUSTER:-course}"
NODE_CONTAINER="${CLUSTER}-control-plane"
K="kubectl --context ${CTX}"

$K delete namespace exam-a exam-b --ignore-not-found
for n in $($K get nodes -o jsonpath='{.items[*].metadata.name}'); do
  $K taint node "$n" exam=rehearsal:NoSchedule- 2>/dev/null || true   # trailing '-' removes the taint
done
docker exec "${NODE_CONTAINER}" rm -f /root/q6.txt /root/kube-apiserver.yaml.bak 2>/dev/null || true
rm -rf "${HOME}/exam"
echo "Rehearsal cleaned up."
