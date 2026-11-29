#!/usr/bin/env bash
# make-user-kubeconfig.sh - create a "normal user" with the CertificateSigningRequest API and write
# a standalone kubeconfig for that user (module 2.03).
#
# Usage (on your computer for kind, or on controlplane for kubeadm VMs; needs kubectl, openssl, base64):
#   bash labs/2.03/make-user-kubeconfig.sh <user> [group] [lifetime-seconds]
# Examples:
#   bash labs/2.03/make-user-kubeconfig.sh jane dev-team          # 1-day certificate
#   bash labs/2.03/make-user-kubeconfig.sh carlos qa 3600         # 1-hour certificate
#
# Output files in the current directory: <user>.key, <user>.csr, <user>.crt, <user>.kubeconfig
# Test:  kubectl --kubeconfig <user>.kubeconfig auth whoami
#
# Run it with an admin context active: approving CSRs needs the "approve" verb on the signer.
set -euo pipefail

USER_NAME="${1:?usage: $0 <user> [group] [lifetime-seconds]}"
GROUP="${2:-}"
LIFETIME="${3:-86400}"          # the API refuses less than 600 seconds

SUBJ="/CN=${USER_NAME}"         # CN  = the username Kubernetes will see
if [ -n "$GROUP" ]; then
  SUBJ="${SUBJ}/O=${GROUP}"     # O   = a group (repeat /O=... for more groups)
fi

# 1. Private key (keep it secret: whoever holds it IS this user) and PKCS#10 request.
openssl genrsa -out "${USER_NAME}.key" 3072
openssl req -new -key "${USER_NAME}.key" -out "${USER_NAME}.csr" -subj "$SUBJ"

# 2. Submit a CertificateSigningRequest object. Delete an old one with the same name first.
kubectl delete csr "${USER_NAME}" --ignore-not-found
cat <<EOF | kubectl apply -f -
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: ${USER_NAME}
spec:
  request: $(base64 < "${USER_NAME}.csr" | tr -d '\n')
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: ${LIFETIME}
  usages:
  - client auth
EOF

# 3. Approve it; kube-controller-manager then signs it with the cluster CA.
kubectl certificate approve "${USER_NAME}"

# 4. Wait for .status.certificate to appear, then decode it.
CERT=""
for _ in $(seq 1 30); do
  CERT="$(kubectl get csr "${USER_NAME}" -o jsonpath='{.status.certificate}')"
  [ -n "$CERT" ] && break
  sleep 1
done
[ -n "$CERT" ] || { echo "certificate was not issued - check: kubectl describe csr ${USER_NAME}" >&2; exit 1; }
echo "$CERT" | base64 -d > "${USER_NAME}.crt"

# 5. Build a kubeconfig that contains only this cluster, this user and one context.
CLUSTER="$(kubectl config view --minify -o jsonpath='{.clusters[0].name}')"
SERVER="$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')"
KCFG="${USER_NAME}.kubeconfig"
kubectl config view --minify --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' \
  | base64 -d > "${USER_NAME}-cluster-ca.crt"

kubectl config set-cluster "$CLUSTER" --server="$SERVER" \
  --certificate-authority="${USER_NAME}-cluster-ca.crt" --embed-certs=true --kubeconfig="$KCFG"
kubectl config set-credentials "$USER_NAME" \
  --client-key="${USER_NAME}.key" --client-certificate="${USER_NAME}.crt" --embed-certs=true --kubeconfig="$KCFG"
kubectl config set-context "${USER_NAME}@${CLUSTER}" --cluster="$CLUSTER" --user="$USER_NAME" --kubeconfig="$KCFG"
kubectl config use-context "${USER_NAME}@${CLUSTER}" --kubeconfig="$KCFG"
rm -f "${USER_NAME}-cluster-ca.crt"

echo
echo "Done. Try:  kubectl --kubeconfig ${KCFG} auth whoami"
echo "The user has NO permissions until you bind a Role or ClusterRole to '${USER_NAME}'${GROUP:+ or to group '${GROUP}'}."
