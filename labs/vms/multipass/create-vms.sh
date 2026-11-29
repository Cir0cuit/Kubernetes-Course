#!/usr/bin/env bash
# create-vms.sh - create the three course VMs with Multipass (Linux or macOS host).
#   controlplane, worker-1, worker-2 : Ubuntu 24.04 LTS, 2 CPUs, 4 GB RAM, 20 GB disk each.
# Windows users: run create-vms.ps1 in PowerShell instead (same result).
#
# Runs on: your computer, from any folder:   bash labs/vms/multipass/create-vms.sh
# Needs:   Multipass 1.17.1 or newer (1.17.1 fixed a file-transfer vulnerability; this script uses
#          'multipass transfer'), about 12 GB of free RAM and 60 GB of free disk.
#          Linux: sudo snap install multipass   macOS: installer from canonical.com/multipass
#
# What it does:
#   1. launches each VM with cloud-init.yaml (or starts it if it exists but is stopped)
#   2. waits until cloud-init has finished inside each VM
#   3. copies the course scripts into each VM under ~/labs/ (kubeadm/ and scripts/)
#   4. writes all three node names into /etc/hosts on every VM
#   5. creates an SSH key on controlplane and authorizes it on all nodes ('ssh worker-1' just works)
# It does NOT install Kubernetes - that is module 2.02 (labs/kubeadm/).
#
# Settings (environment variables):  IMAGE=24.04 CPUS=2 MEMORY=4G DISK=20G
#   e.g. smaller workers on a computer with 16 GB of RAM:  MEMORY=3G bash create-vms.sh
#
# Idempotent: re-running skips VMs that are already running and re-applies steps 3-5.
# Remove everything:  multipass delete --purge controlplane worker-1 worker-2
set -euo pipefail

# ---------------------------------------------------------------------------------------------------
# Settings and paths
# ---------------------------------------------------------------------------------------------------
IMAGE="${IMAGE:-24.04}"        # Ubuntu 24.04 LTS ("noble"); 'multipass find' lists available images
CPUS="${CPUS:-2}"              # kubeadm requires 2 CPUs on the control plane
MEMORY="${MEMORY:-4G}"
DISK="${DISK:-20G}"
NODES=(controlplane worker-1 worker-2)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"   # labs/vms/multipass
LABS_DIR="$(cd "${SCRIPT_DIR}/../.." && pwd)"                 # labs/
CLOUD_INIT="${SCRIPT_DIR}/cloud-init.yaml"
VM_LABS="/home/ubuntu/labs"                                   # where the scripts go inside each VM

log() { echo -e "\n>> $*"; }
die() { echo "ERROR: $*" >&2; exit 1; }

command -v multipass >/dev/null 2>&1 || die "multipass not found. Install it first (see labs/README.md)."
[[ -f "$CLOUD_INIT" ]] || die "missing $CLOUD_INIT"
# First line of 'multipass version' is "multipass  1.17.2" (client version).
echo "Using $(multipass version | head -1)"

# Current state of an instance ("Running", "Stopped", "Suspended", "Deleted", ...), or "" if absent.
# 'multipass info' prints lines such as "State:          Running".
vm_state() { multipass info "$1" 2>/dev/null | awk '/^State:/{print $2}'; }

# ---------------------------------------------------------------------------------------------------
# 1. Launch or start the VMs
# ---------------------------------------------------------------------------------------------------
for node in "${NODES[@]}"; do
  state="$(vm_state "$node")"
  case "$state" in
    "")
      log "Launching ${node} (Ubuntu ${IMAGE}, ${CPUS} CPU, ${MEMORY} RAM, ${DISK} disk) - a few minutes"
      # --cloud-init: first-boot config. --timeout 900: allow 15 min for download + cloud-init
      # (the default limit is 5 min per phase, too short on slow connections).
      multipass launch "$IMAGE" --name "$node" --cpus "$CPUS" --memory "$MEMORY" --disk "$DISK" \
        --cloud-init "$CLOUD_INIT" --timeout 900
      ;;
    Running)
      log "${node} already running - skipping launch" ;;
    Deleted)
      # 'multipass delete' without --purge only marks an instance deleted; 'recover' brings it back.
      log "${node} was deleted but not purged - recovering it"
      multipass recover "$node"; multipass start "$node" ;;
    *)
      log "${node} is ${state} - starting it"
      multipass start "$node" ;;
  esac
done

# ---------------------------------------------------------------------------------------------------
# 2-3. Wait for cloud-init and copy the course scripts
# ---------------------------------------------------------------------------------------------------
for node in "${NODES[@]}"; do
  log "Preparing ${node}"
  # Blocks until cloud-init is done. It can exit non-zero for harmless warnings, hence '|| true';
  # the status line is printed so you can see it.
  multipass exec "$node" -- cloud-init status --wait || true

  # Folders in the home of the VM's default user 'ubuntu'.
  multipass exec "$node" -- mkdir -p "${VM_LABS}/kubeadm" "${VM_LABS}/scripts"
  # Copy the scripts into the VM ("<vm>:<path>" is the destination inside the VM).
  multipass transfer "${LABS_DIR}"/kubeadm/*.sh "${LABS_DIR}"/kubeadm/join-worker.md "${node}:${VM_LABS}/kubeadm/"
  multipass transfer "${LABS_DIR}"/scripts/exam-shell-setup.sh "${LABS_DIR}"/vms/lab-node-setup.sh "${node}:${VM_LABS}/scripts/"
  # Strip Windows line endings in case the repository was checked out with CRLF (bash would fail
  # with "$'\r': command not found"), then make the scripts executable.
  multipass exec "$node" -- bash -c "sed -i 's/\r\$//' ${VM_LABS}/kubeadm/*.sh ${VM_LABS}/scripts/*.sh && chmod +x ${VM_LABS}/kubeadm/*.sh ${VM_LABS}/scripts/*.sh"
  # Install the helper system-wide as /usr/local/sbin/lab-node-setup.
  multipass exec "$node" -- sudo install -m 0755 "${VM_LABS}/scripts/lab-node-setup.sh" /usr/local/sbin/lab-node-setup
done

# ---------------------------------------------------------------------------------------------------
# 4. Node names in /etc/hosts
# ---------------------------------------------------------------------------------------------------
log "Collecting IP addresses"
# The IP each VM uses to reach the outside world = its main address on the Multipass network.
# 'ip route get' only looks up a route; awk prints the word after 'src'.
# IPS is a plain indexed array in NODES order (macOS ships bash 3.2, which has no associative arrays).
IPS=()
for node in "${NODES[@]}"; do
  ip="$(multipass exec "$node" -- ip -4 route get 1.1.1.1 \
    | awk '{for (i=1;i<NF;i++) if ($i=="src") print $(i+1)}')"
  [[ -n "$ip" ]] || die "could not read the IP of ${node}"
  IPS+=("$ip")
  echo "  ${node}: ${ip}"
done

log "Writing /etc/hosts on every node"
for node in "${NODES[@]}"; do
  # Arguments in the order controlplane, worker-1, worker-2.
  multipass exec "$node" -- sudo lab-node-setup hosts "${IPS[0]}" "${IPS[1]}" "${IPS[2]}"
done

# ---------------------------------------------------------------------------------------------------
# 5. SSH from controlplane to every node
# ---------------------------------------------------------------------------------------------------
log "Setting up SSH keys (controlplane -> all nodes)"
# 'ssh-key' prints the public key as its last line.
PUBKEY="$(multipass exec controlplane -- sudo lab-node-setup ssh-key | tail -1)"
for node in "${NODES[@]}"; do
  multipass exec "$node" -- sudo lab-node-setup authorize-key "$PUBKEY"
done
# Prove it works: run 'hostname' on worker-1 over SSH, from controlplane.
multipass exec controlplane -- ssh -o BatchMode=yes worker-1 hostname

# ---------------------------------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------------------------------
log "All VMs are ready"
multipass list
cat <<'EOF'

Next steps (module 2.02 explains each one):
  multipass shell controlplane                      # open a shell on a VM (same for worker-1/2)
  sudo bash ~/labs/kubeadm/install-prereqs.sh       # on ALL three VMs
  sudo bash ~/labs/kubeadm/init-controlplane.sh     # on controlplane only
  then join the workers: ~/labs/kubeadm/join-worker.md
Stop / start all VMs:  multipass stop --all  /  multipass start --all
EOF
