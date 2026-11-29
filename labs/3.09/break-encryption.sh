#!/usr/bin/env bash
# break-encryption.sh - practice challenge 3 of module 3.09: simulates a colleague who "prepared a new key"
# badly, then restarted the API server. After this, kube-apiserver no longer starts. Your job: find out why
# from its logs and fix it.
#
# What it does (spoiler, read only if you are stuck): it inserts a second key named key3 under the FIRST
# provider in /etc/kubernetes/enc/enc.yaml, with a secret that is only 6 bytes long, and restarts
# kube-apiserver. Nothing is ever encrypted with key3, so no data is at risk.
# A copy of the untouched file is saved to /root/enc.yaml.before-break.
#
# Runs on: controlplane, as root:  sudo bash break-encryption.sh   (inside a kind node: bash break-encryption.sh)
# Needs:   lab A of module 3.09 done (encryption at rest configured).
set -euo pipefail

FILE=/etc/kubernetes/enc/enc.yaml
if [[ $EUID -ne 0 ]]; then echo "Run as root: sudo bash $0" >&2; exit 1; fi
[[ -f "$FILE" ]] || { echo "$FILE not found - do lab A of module 3.09 first." >&2; exit 1; }
grep -q "name: key3" "$FILE" && { echo "key3 is already in $FILE - already broken." >&2; exit 1; }

cp -p "$FILE" /root/enc.yaml.before-break

# After the FIRST 'secret:' line, add '- name: key3' / 'secret: c2VjcmV0' with matching indentation.
awk '
  !done && /^[[:space:]]*secret:/ {
    print
    match($0, /^[[:space:]]*/); ind = substr($0, 1, RLENGTH)
    print substr(ind, 3) "- name: key3"
    print ind "secret: c2VjcmV0"
    done = 1; next
  }
  { print }
' /root/enc.yaml.before-break > "$FILE"
chmod 600 "$FILE"

# Restart: stop the running container; the kubelet starts a new one, which reads the broken file.
crictl stop "$(crictl ps -q --name kube-apiserver)" >/dev/null
echo "Done. kube-apiserver was restarted with a 'new key'. Try: kubectl get nodes"
