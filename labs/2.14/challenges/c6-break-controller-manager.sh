#!/usr/bin/env bash
# Challenge 6 (module 2.14): break kube-controller-manager on the kind control-plane node.
# Run on your computer:  bash labs/2.14/challenges/c6-break-controller-manager.sh
# Undo (if you give up): docker exec course-control-plane cp /root/kube-controller-manager.yaml.bak /etc/kubernetes/manifests/kube-controller-manager.yaml
set -euo pipefail
NODE="${1:-course-control-plane}"
docker exec "$NODE" bash -c '
  cp /etc/kubernetes/manifests/kube-controller-manager.yaml /root/kube-controller-manager.yaml.bak
  sed -i "s#--kubeconfig=/etc/kubernetes/controller-manager.conf#--kubeconfig=/etc/kubernetes/controller-manager.conff#" \
    /etc/kubernetes/manifests/kube-controller-manager.yaml
'
echo "Done. Backup saved on $NODE at /root/kube-controller-manager.yaml.bak"
echo "Now try: k create deployment probe --image=nginx:1.30 --replicas=2 && k get deploy,rs,pods -l app=probe"
