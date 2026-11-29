#!/usr/bin/env bash
# generate-traffic.sh - creates known API requests so you can check the audit policy (module 3.15, Lab 10 Part A).
#
# Runs on: any machine where kubectl talks to the cluster as an admin
#          (controlplane, or your computer with context kind-course).
#   bash generate-traffic.sh            # create the test objects
#   bash generate-traffic.sh --cleanup  # delete them again
#
# Every request below should end up in the audit log at a level you can predict:
#   secrets                    -> Metadata (rule 1), never a body
#   prod Pod/ConfigMap writes  -> RequestResponse (rule 2)
#   prod Pod/ConfigMap reads   -> Metadata (rule 3, thanks to the verbs fix)
set -euo pipefail

if [[ "${1:-}" == "--cleanup" ]]; then
  kubectl delete namespace prod --ignore-not-found --wait=false
  exit 0
fi

kubectl create namespace prod --dry-run=client -o yaml | kubectl apply -f -
kubectl -n prod create configmap app-config --from-literal=mode=blue          # create -> RequestResponse
kubectl -n prod get configmap app-config -o name                              # get    -> Metadata
kubectl -n prod patch configmap app-config -p '{"data":{"mode":"green"}}'     # patch  -> RequestResponse
kubectl -n prod create secret generic db-credentials \
  --from-literal=password='S3cr3t-Pa55'                                       # create -> Metadata (no body)
kubectl -n prod get secret db-credentials -o name                             # get    -> Metadata
kubectl -n prod run web --image=nginx:1.30 --restart=Never                    # create -> RequestResponse
kubectl -n prod wait --for=condition=Ready pod/web --timeout=120s
kubectl -n prod get pods                                                      # list   -> Metadata
echo "Traffic generated at $(date -u +%Y-%m-%dT%H:%M:%SZ)"
