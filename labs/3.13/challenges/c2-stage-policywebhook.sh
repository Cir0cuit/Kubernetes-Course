#!/usr/bin/env bash
# Module 3.13, Practice challenge 2 setup. Run as root ON THE CONTROL-PLANE NODE.
# Stages exam-style ImagePolicyWebhook files in /etc/kubernetes/policywebhook (fail OPEN, on purpose).
# It does NOT touch the kube-apiserver manifest; that is your job.
set -euo pipefail
D=/etc/kubernetes/policywebhook
mkdir -p "$D"
cat > "$D/admission_config.yaml" <<'YAML'
apiVersion: apiserver.config.k8s.io/v1
kind: AdmissionConfiguration
plugins:
  - name: ImagePolicyWebhook
    configuration:
      imagePolicy:
        kubeConfigFile: /etc/kubernetes/policywebhook/kubeconf
        allowTTL: 50
        denyTTL: 50
        retryBackoff: 500
        defaultAllow: true
YAML
cat > "$D/kubeconf" <<'YAML'
apiVersion: v1
kind: Config
clusters:
- name: image-bouncer
  cluster:
    insecure-skip-tls-verify: true
    server: https://image-bouncer.course.internal:1323/image_policy
contexts:
- name: image-bouncer
  context:
    cluster: image-bouncer
    user: api-server
current-context: image-bouncer
users:
- name: api-server
  user: {}
YAML
ls -l "$D"
echo "Staged. Backend image-bouncer.course.internal does not exist (it never resolves)."
