#!/usr/bin/env bash
# Module 3.13, Lab A helper: applies the three kube-apiserver.yaml edits with sed.
# Run as root ON THE CONTROL-PLANE NODE (kubeadm controlplane, or inside the kind node container).
# It refuses to run if the manifest does not look like a stock kubeadm one.
set -euo pipefail
M=/etc/kubernetes/manifests/kube-apiserver.yaml
BAK=/root/kube-apiserver.yaml.bak-3.13
grep -q -- '- --enable-admission-plugins=NodeRestriction$' "$M" || { echo "unexpected --enable-admission-plugins line; edit by hand"; exit 1; }
grep -q 'epconfig' "$M" && { echo "manifest already mentions epconfig; edit by hand"; exit 1; }
[ -f "$BAK" ] || cp "$M" "$BAK"
cp "$M" /root/kas-edit.yaml
sed -i 's|- --enable-admission-plugins=NodeRestriction$|- --enable-admission-plugins=NodeRestriction,ImagePolicyWebhook\n    - --admission-control-config-file=/etc/kubernetes/epconfig/admission_config.yaml|' /root/kas-edit.yaml
sed -i 's|^    volumeMounts:$|    volumeMounts:\n    - mountPath: /etc/kubernetes/epconfig\n      name: epconfig\n      readOnly: true|' /root/kas-edit.yaml
sed -i 's|^  volumes:$|  volumes:\n  - hostPath:\n      path: /etc/kubernetes/epconfig\n      type: DirectoryOrCreate\n    name: epconfig|' /root/kas-edit.yaml
diff "$BAK" /root/kas-edit.yaml || true
cp /root/kas-edit.yaml "$M"
echo "Manifest updated. Backup: $BAK"
