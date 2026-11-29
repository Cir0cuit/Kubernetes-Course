#!/usr/bin/env bash
# init-controlplane.sh - create the cluster on controlplane with kubeadm, then install Calico.
#
# Runs on: controlplane ONLY, as root (sudo), AFTER install-prereqs.sh has run on this node.
# Then:    join worker-1 and worker-2 (see join-worker.md).
#
# What it does:
#   1. checks prerequisites and picks the API server address and the Pod network range
#   2. kubeadm init (skipped if this node already is a control plane)
#   3. copies the admin kubeconfig to root and to the user who called sudo
#   4. installs Calico (operator method) as the CNI - Calico enforces NetworkPolicy
#   5. waits until Calico and the node are Ready
#   6. prints (and saves) the 'kubeadm join' command for the workers
#
# Usage:
#   sudo bash init-controlplane.sh
#   sudo POD_CIDR=10.200.0.0/16 bash init-controlplane.sh     # if 10.244.0.0/16 overlaps your network
#   sudo CALICO_ENCAPSULATION=VXLAN bash init-controlplane.sh # cloud VMs: always encapsulate
#   sudo ADVERTISE_ADDRESS=192.168.56.10 bash init-controlplane.sh
#
# Idempotent: re-running skips kubeadm init when /etc/kubernetes/admin.conf exists and skips each
# Calico step whose objects already exist; it always prints a fresh join command at the end.
#
# Updated from the source guide: the guide never shows how to build its cluster. This script follows
# the verified correction in the course errata, adapted to the course conventions: node name
# controlplane (the guide says cp-node), Pod CIDR 10.244.0.0/16 (192.168.0.0/16 overlaps typical home
# and VirtualBox networks such as 192.168.56.0/24), Calico v3.33.1 with the Tigera operator.
set -euo pipefail

# ---------------------------------------------------------------------------------------------------
# Settings
# ---------------------------------------------------------------------------------------------------
POD_CIDR="${POD_CIDR:-10.244.0.0/16}"                    # Pod IP range; Calico's IP pool must match it
CALICO_VERSION="${CALICO_VERSION:-v3.33.1}"              # latest Calico release at the time of writing
CALICO_ENCAPSULATION="${CALICO_ENCAPSULATION:-VXLANCrossSubnet}"  # IPIP|IPIPCrossSubnet|VXLAN|VXLANCrossSubnet|None
ADVERTISE_ADDRESS="${ADVERTISE_ADDRESS:-}"              # IP the API server listens on / advertises
CALICO_URL="https://raw.githubusercontent.com/projectcalico/calico/${CALICO_VERSION}/manifests"

log()  { echo -e "\n>> $*"; }
warn() { echo "WARNING: $*" >&2; }
die()  { echo "ERROR: $*" >&2; exit 1; }

# ---------------------------------------------------------------------------------------------------
# 1. Checks and addresses
# ---------------------------------------------------------------------------------------------------
log "Step 1/6: checks"

[[ "$(id -u)" -eq 0 ]] || die "run me as root: sudo bash $0"
command -v kubeadm >/dev/null || die "kubeadm not found - run install-prereqs.sh on this node first"

# The labs expect the control-plane node to be called 'controlplane' (the node name = hostname).
[[ "$(hostname)" == "controlplane" ]] || warn "hostname is '$(hostname)', the labs expect 'controlplane'."

# API server address: explicit setting > /etc/lab/node-ip (written by the course Vagrantfile) >
# the source address the kernel would use to reach the internet. 'ip route get' only looks up the
# route; it sends nothing. awk prints the word after 'src'.
if [[ -z "$ADVERTISE_ADDRESS" && -f /etc/lab/node-ip ]]; then
  ADVERTISE_ADDRESS="$(tr -d '[:space:]' < /etc/lab/node-ip)"
fi
if [[ -z "$ADVERTISE_ADDRESS" ]]; then
  ADVERTISE_ADDRESS="$(ip -4 route get 1.1.1.1 | awk '{for (i=1;i<NF;i++) if ($i=="src") print $(i+1)}')"
fi
[[ -n "$ADVERTISE_ADDRESS" ]] || die "could not detect this node's IP - set ADVERTISE_ADDRESS"

# The Pod network must not overlap the network your VMs live on, or routing breaks in confusing ways.
# python3 (preinstalled on Ubuntu) does the CIDR math; exit code 1 = overlap.
if ! python3 -c "import ipaddress,sys; sys.exit(ipaddress.ip_address('${ADVERTISE_ADDRESS}') in ipaddress.ip_network('${POD_CIDR}'))"; then
  die "node IP ${ADVERTISE_ADDRESS} is inside POD_CIDR ${POD_CIDR}. Pick another range, e.g. POD_CIDR=10.200.0.0/16"
fi

# The Kubernetes version to deploy = the installed kubeadm's version (e.g. v1.37.3). Without this,
# kubeadm asks dl.k8s.io for the newest patch, which could be newer than your kubelet package.
K8S_VERSION="$(kubeadm version -o short)"
echo "Kubernetes ${K8S_VERSION}   API server address ${ADVERTISE_ADDRESS}   Pod CIDR ${POD_CIDR}"

# Every kubectl call in this script uses the cluster-admin kubeconfig written by kubeadm.
export KUBECONFIG=/etc/kubernetes/admin.conf

# ---------------------------------------------------------------------------------------------------
# 2. kubeadm init
# ---------------------------------------------------------------------------------------------------
log "Step 2/6: kubeadm init"

if [[ -f /etc/kubernetes/admin.conf ]]; then
  echo "Already initialized (/etc/kubernetes/admin.conf exists) - skipping kubeadm init."
  echo "To start over: sudo kubeadm reset -f  (destroys this cluster; see module 2.02)"
else
  # --pod-network-cidr           : Pod IP range; the controller-manager hands each node a slice of it
  # --apiserver-advertise-address: the IP other nodes use to reach the API server (port 6443)
  # --kubernetes-version         : pin control-plane images to the installed kubeadm version
  # tee keeps a copy of the full output (including the join command) in /root/kubeadm-init.log.
  kubeadm init \
    --pod-network-cidr="${POD_CIDR}" \
    --apiserver-advertise-address="${ADVERTISE_ADDRESS}" \
    --kubernetes-version="${K8S_VERSION}" \
    | tee /root/kubeadm-init.log
fi

# ---------------------------------------------------------------------------------------------------
# 3. kubeconfig for root and for the sudo user
# ---------------------------------------------------------------------------------------------------
log "Step 3/6: kubeconfig"

# install -D creates parent folders; -m 600 keeps the cluster-admin credentials private.
install -D -m 600 /etc/kubernetes/admin.conf /root/.kube/config
# SUDO_USER is the account that ran 'sudo' (ubuntu on Multipass, vagrant on Vagrant).
if [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
  USER_HOME="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
  USER_GROUP="$(id -gn "$SUDO_USER")"
  install -D -m 600 -o "$SUDO_USER" -g "$USER_GROUP" /etc/kubernetes/admin.conf "${USER_HOME}/.kube/config"
  echo "kubeconfig copied to ${USER_HOME}/.kube/config (user ${SUDO_USER})"
fi

# ---------------------------------------------------------------------------------------------------
# 4. Calico CNI (Tigera operator)
# ---------------------------------------------------------------------------------------------------
log "Step 4/6: Calico ${CALICO_VERSION}"

# Until a CNI plugin is installed, nodes stay NotReady and CoreDNS stays Pending - that is normal.
# Calico implements Pod networking AND enforces NetworkPolicy (Flannel alone does not).
# The Calico docs use 'kubectl create' (not apply): the CRDs are too large for client-side apply.
# Each step checks first whether its objects exist, so re-runs do not fail on "AlreadyExists".

# 4a. Calico API CRDs. Kubernetes 1.36+ uses v3_projectcalico_org.yaml; 1.34/1.35 use the -v1beta1 file.
MINOR="$(echo "$K8S_VERSION" | cut -d. -f2)"    # v1.37.3 -> 37
if [[ "$MINOR" -ge 36 ]]; then CRD_FILE="v3_projectcalico_org.yaml"; else CRD_FILE="v3_projectcalico_org-v1beta1.yaml"; fi
if kubectl get crd installations.operator.tigera.io >/dev/null 2>&1; then
  echo "Calico CRDs already present."
else
  kubectl create -f "${CALICO_URL}/${CRD_FILE}"
fi

# 4b. The Tigera operator: a Deployment that installs and upgrades Calico for you.
if kubectl -n tigera-operator get deployment tigera-operator >/dev/null 2>&1; then
  echo "Tigera operator already present."
else
  kubectl create -f "${CALICO_URL}/tigera-operator.yaml"
fi

# 4c. The Installation resource tells the operator how to configure Calico. We download the upstream
# example and change two things:
#   - the IP pool CIDR (upstream example: 192.168.0.0/16) must equal our kubeadm --pod-network-cidr;
#   - nodeAddressAutodetectionV4 'kubernetes: NodeInternalIP' makes Calico use the node IP that the
#     kubelet registered (important on multi-NIC VMs such as Vagrant, where the first NIC is NAT).
if kubectl get installation default >/dev/null 2>&1; then
  echo "Calico Installation 'default' already present."
else
  curl -fsSL "${CALICO_URL}/custom-resources.yaml" -o /root/calico-custom-resources.orig.yaml
  awk -v cidr="$POD_CIDR" -v enc="$CALICO_ENCAPSULATION" '
    /^[[:space:]]*cidr:/          { sub(/cidr:.*/, "cidr: " cidr) }          # replace the pool CIDR
    /^[[:space:]]*encapsulation:/ { sub(/encapsulation:.*/, "encapsulation: " enc) }
    { print }
    /^  calicoNetwork:[[:space:]]*$/ {                                       # add IP autodetection
      print "    nodeAddressAutodetectionV4:"
      print "      kubernetes: NodeInternalIP"
    }' /root/calico-custom-resources.orig.yaml > /root/calico-custom-resources.yaml
  # Refuse to continue if the upstream file changed shape and our edits did not apply.
  grep -q "cidr: ${POD_CIDR}" /root/calico-custom-resources.yaml \
    && grep -q "kubernetes: NodeInternalIP" /root/calico-custom-resources.yaml \
    || die "could not customize /root/calico-custom-resources.yaml - edit it by hand, then: kubectl create -f it"
  echo "Customized Calico resources saved as /root/calico-custom-resources.yaml"
  kubectl create -f /root/calico-custom-resources.yaml
fi

# ---------------------------------------------------------------------------------------------------
# 5. Wait for Calico and the node
# ---------------------------------------------------------------------------------------------------
log "Step 5/6: waiting for Calico and for the node to become Ready (a few minutes)"

# The operator creates TigeraStatus objects as it works. Wait until the 'calico' one exists ...
for _ in $(seq 1 60); do
  kubectl get tigerastatus calico >/dev/null 2>&1 && break
  sleep 5
done
# ... and then until it reports Available=True (images are being pulled meanwhile).
kubectl wait --for=condition=Available tigerastatus/calico --timeout=10m
# With the CNI running, the kubelet reports the node Ready.
kubectl wait --for=condition=Ready "node/$(hostname)" --timeout=5m
kubectl get tigerastatus

# ---------------------------------------------------------------------------------------------------
# 6. Join command for the workers
# ---------------------------------------------------------------------------------------------------
log "Step 6/6: join command for the workers"

# Bootstrap tokens expire after 24 hours, so we create a fresh one on every run. The printed command
# contains the token and the hash of the cluster CA certificate, which the worker uses to verify
# that it is talking to the right control plane.
JOIN_CMD="$(kubeadm token create --print-join-command)"
# Save it root-only: anyone holding a valid token can join a machine to your cluster.
install -m 600 /dev/null /root/kubeadm-join-command.sh
echo "sudo ${JOIN_CMD}" > /root/kubeadm-join-command.sh

kubectl get nodes -o wide
cat <<EOF

Control plane is ready. Run this on worker-1 and worker-2 (as root / with sudo):

  sudo ${JOIN_CMD}

(Saved in /root/kubeadm-join-command.sh. Token valid for 24 h; make a new one any time with:
 sudo kubeadm token create --print-join-command)
Then check from controlplane:  kubectl get nodes -o wide   (all three nodes Ready after ~1 minute)
EOF
