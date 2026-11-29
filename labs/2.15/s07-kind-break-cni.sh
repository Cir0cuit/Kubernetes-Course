#!/usr/bin/env bash
# s07-kind-break-cni.sh - module 2.15, scenario 7 ("missing CNI"), kind version.
#
# kind's CNI is kindnet, a DaemonSet whose Pod on each node writes /etc/cni/net.d/10-kindnet.conflist
# when it starts. To make the CNI really "missing" on one node, this script
#   1. adds an extra nodeSelector key to the kindnet DaemonSet that no node matches, so every kindnet
#      Pod goes away (Pods that already run keep working; the config files on the other nodes stay), and
#   2. moves the CNI config file out of /etc/cni/net.d inside the node container course-worker2.
# Result: course-worker2 turns NotReady with "cni plugin not initialized".
#
# Runs on: your computer (Docker + kubectl + the kind "course" cluster), from the repository root:
#   bash labs/2.15/s07-kind-break-cni.sh
# Another cluster name:  CLUSTER=mycluster bash labs/2.15/s07-kind-break-cni.sh
# The script always targets the kubectl context kind-<CLUSTER> explicitly, never "whatever context
# happens to be current" - patching the wrong cluster's CNI is a real-world outage.
#
# Escape hatch (removes ONLY the key this script added; kindnet's own kubernetes.io/os selector stays):
#   kubectl --context kind-course -n kube-system patch ds kindnet --type json \
#     -p '[{"op":"remove","path":"/spec/template/spec/nodeSelector/lab-2-15~1cni"}]'
set -euo pipefail

CLUSTER="${CLUSTER:-course}"
NODE="${CLUSTER}-worker2"
CTX="kind-${CLUSTER}"

command -v docker  >/dev/null || { echo "docker not found." >&2; exit 1; }
command -v kubectl >/dev/null || { echo "kubectl not found." >&2; exit 1; }
docker inspect "$NODE" >/dev/null 2>&1 || { echo "Node container $NODE not found." >&2; exit 1; }
kubectl config get-contexts "$CTX" >/dev/null 2>&1 || { echo "kubectl context $CTX not found." >&2; exit 1; }

# 1. Remove every kindnet Pod (the label key lab-2-15/cni exists on no node). A merge patch ADDS the
#    key next to the existing nodeSelector entries instead of replacing them.
kubectl --context "$CTX" -n kube-system patch daemonset kindnet --type merge \
  -p '{"spec":{"template":{"spec":{"nodeSelector":{"lab-2-15/cni":"off"}}}}}'
kubectl --context "$CTX" -n kube-system wait --for=delete pod -l app=kindnet --timeout=90s || true

# 2. Remove the CNI config from one node. MSYS_NO_PATHCONV stops Git Bash on Windows from rewriting
#    the Linux paths; it is ignored everywhere else.
MSYS_NO_PATHCONV=1 docker exec "$NODE" sh -c \
  'mkdir -p /root/lab-2.15/cni-net.d && mv /etc/cni/net.d/* /root/lab-2.15/cni-net.d/'

echo "Scenario 7 is armed on $NODE. Start from 'k get nodes' in about 30 seconds."
