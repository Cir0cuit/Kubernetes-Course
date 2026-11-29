#!/usr/bin/env bash
# s05-break-coredns.sh - module 2.15, scenario 5 ("CoreDNS crash").
#
# Puts a typo into the CoreDNS Corefile (ConfigMap kube-system/coredns) and restarts the CoreDNS Pods.
# Why the restart: CoreDNS's 'reload' plugin refuses to load a broken Corefile and keeps the old one,
# so running Pods would hide the bug until the next restart (a node reboot, an upgrade...). Deleting
# the Pods makes the time bomb go off now. All Pods then crash-loop and cluster DNS stops answering.
#
# Runs on: wherever kubectl works against the cluster (your computer for kind, controlplane for VMs).
#   CONTEXT=kind-course bash labs/2.15/s05-break-coredns.sh     # kind
#   bash s05-break-coredns.sh                                   # on controlplane (current context)
# The script prints the context it is about to break and asks for confirmation.
#
# Escape hatch: the original ConfigMap is saved as ./coredns-configmap.orig.yaml in the directory
# you run the script from:  kubectl replace -f coredns-configmap.orig.yaml
set -euo pipefail

command -v kubectl >/dev/null || { echo "kubectl not found." >&2; exit 1; }

CONTEXT="${CONTEXT:-$(kubectl config current-context)}"
kc() { kubectl --context "$CONTEXT" "$@"; }

read -r -p "Break CoreDNS in context '$CONTEXT'? [y/N] " answer
[[ $answer == [yY] ]] || { echo "Aborted."; exit 1; }

# Save a copy without resourceVersion/uid/creationTimestamp, so 'kubectl replace -f' accepts it later
# (a stale resourceVersion makes replace fail with a Conflict error).
kc -n kube-system get configmap coredns -o yaml \
  | sed -e '/^  resourceVersion:/d' -e '/^  uid:/d' -e '/^  creationTimestamp:/d' \
  > coredns-configmap.orig.yaml
grep -q '        forward \. ' coredns-configmap.orig.yaml || {
  echo "No 'forward .' line found in the Corefile - already broken, or a customised Corefile?" >&2; exit 1; }

# forward -> forwardd : an unknown plugin name is a fatal parse error for CoreDNS.
sed 's/        forward \. /        forwardd . /' coredns-configmap.orig.yaml | kc replace -f -
kc -n kube-system delete pod -l k8s-app=kube-dns

echo "Scenario 5 is armed. Test name resolution from a Pod in 20 seconds."
