#!/usr/bin/env bash
# 00-install-metrics-server.sh - install metrics-server once per lab cluster (module 2.09).
#
# Run on your computer (kind) or on controlplane (kubeadm VMs), from the repository root:
#   bash labs/2.09/00-install-metrics-server.sh
#
# Idempotent: if the Metrics API (v1beta1.metrics.k8s.io) is already registered, it changes nothing.
#
# LAB ONLY: --kubelet-insecure-tls makes metrics-server skip verification of the kubelets' serving
# certificates. kind and a default kubeadm cluster use self-signed kubelet serving certificates, so
# without the flag metrics-server cannot scrape the nodes. metrics-server's own docs say the flag is
# "for testing purposes only". In production, set serverTLSBootstrap: true in the kubelet
# configuration and approve the kubelet-serving CertificateSigningRequests instead (CKS topic).
set -euo pipefail

if kubectl get apiservice v1beta1.metrics.k8s.io >/dev/null 2>&1; then
  echo "Metrics API already registered - nothing to do."
else
  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
  kubectl -n kube-system patch deployment metrics-server --type=json \
    -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
  kubectl -n kube-system rollout status deployment metrics-server --timeout=180s
fi

kubectl get apiservice v1beta1.metrics.k8s.io
echo "First metrics can take 30-60 seconds. Then try: kubectl top nodes"
