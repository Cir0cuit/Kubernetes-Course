#!/usr/bin/env bash
# Module 3.13, Practice challenge 4 setup ("break it"). Run as root ON THE CONTROL-PLANE NODE.
# Leaves kube-apiserver crash-looping with TWO admission-related faults for you to find.
# Backup of the original manifest: /root/kube-apiserver.yaml.orig-c4 (try not to use it).
set -euo pipefail
M=/etc/kubernetes/manifests/kube-apiserver.yaml
grep -q -- '- --enable-admission-plugins=NodeRestriction$' "$M" || { echo "unexpected manifest; run on a stock kubeadm/kind control plane"; exit 1; }
cp "$M" /root/kube-apiserver.yaml.orig-c4
mkdir -p /etc/kubernetes/epconfig
cat > /etc/kubernetes/epconfig/webhook_kubeconfig.yaml <<'YAML'
apiVersion: v1
kind: Config
clusters:
- name: image-checker
  cluster:
    insecure-skip-tls-verify: true
    server: https://127.0.0.1:1234/image_policy
contexts:
- name: image-checker
  context:
    cluster: image-checker
    user: api-server
current-context: image-checker
users:
- name: api-server
  user: {}
YAML
cat > /etc/kubernetes/epconfig/admission_config.yaml <<'YAML'
apiVersion: apiserver.config.k8s.io/v1
kind: AdmissionConfiguration
plugins:
  - name: ImagePolicyWebhook
    configuration:
      imagePolicy:
        kubeConfigFile: /etc/kubernetes/epconfig/webhook-kubeconfig.yaml
        allowTTL: 50
        denyTTL: 50
        retryBackoff: 500
        defaultAllow: true
YAML
cp "$M" /root/kas-c4.yaml
sed -i 's|- --enable-admission-plugins=NodeRestriction$|- --enable-admission-plugins=NodeRestriction,ImagePolicyWebhook\n    - --admission-control-config-file=/etc/kubernetes/admission/admission_config.yaml|' /root/kas-c4.yaml
sed -i 's|^    volumeMounts:$|    volumeMounts:\n    - mountPath: /etc/kubernetes/epconfig\n      name: epconfig\n      readOnly: true|' /root/kas-c4.yaml
sed -i 's|^  volumes:$|  volumes:\n  - hostPath:\n      path: /etc/kubernetes/epconfig\n      type: DirectoryOrCreate\n    name: epconfig|' /root/kas-c4.yaml
cp /root/kas-c4.yaml "$M"
rm -f /root/kas-c4.yaml
echo "kube-apiserver is now broken. Goal: ImagePolicyWebhook enabled (fail open is fine) and the API server Running."
