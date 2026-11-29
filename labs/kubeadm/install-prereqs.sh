#!/usr/bin/env bash
# install-prereqs.sh - prepare ONE Ubuntu 24.04 machine to become a kubeadm node.
#
# Runs on: EVERY node - controlplane, worker-1 and worker-2 - as root (sudo).
# Then:    run init-controlplane.sh on controlplane only, and join the workers (join-worker.md).
#
# What it does, in order (module 2.02 explains every step in depth):
#   1. sanity checks (root, Ubuntu 24.04, cgroup v2, enough CPU/RAM)
#   2. turns swap off now and after reboots
#   3. enables IPv4 forwarding (the only kernel setting the Kubernetes docs require)
#   4. installs containerd 2.x (Docker's containerd.io package) and configures it for Kubernetes
#   5. adds the pkgs.k8s.io apt repository for ONE Kubernetes minor version (default v1.37)
#   6. installs kubelet, kubeadm and kubectl and holds them (no accidental upgrades)
#   7. points crictl at containerd and, if requested, pins the kubelet node IP
#
# Usage:
#   sudo bash install-prereqs.sh                          # Kubernetes v1.37, newest patch in the repo
#                                                         # (re-run on an installed node: keeps its minor)
#   sudo K8S_MINOR=v1.36 bash install-prereqs.sh          # older minor, e.g. for the upgrade lab (2.04)
#   sudo K8S_PATCH=1.37.3 bash install-prereqs.sh         # exact patch (installs package 1.37.3-*;
#                                                         # the repository minor follows from it)
#   sudo NODE_IP=192.168.56.11 bash install-prereqs.sh    # force the kubelet's node IP (multi-NIC VMs)
# NODE_IP defaults to the content of /etc/lab/node-ip when that file exists (the course Vagrantfile
# writes it), otherwise the kubelet picks the IP of the default-route interface by itself.
#
# Idempotent: safe to run again. It never upgrades or downgrades Kubernetes packages that are
# already installed - changing versions is a cluster upgrade, done with kubeadm (module 2.04).
#
# Sources: kubernetes.io "Installing kubeadm" and "Container Runtimes" pages, docs.docker.com
# "Install Docker Engine on Ubuntu" (repository part only), containerd docs/cri/config.md.

# -e: stop at the first error; -u: unset variables are errors; -o pipefail: catch failures in pipes.
set -euo pipefail

# ---------------------------------------------------------------------------------------------------
# Settings (override with environment variables, see Usage above)
# ---------------------------------------------------------------------------------------------------
K8S_MINOR="${K8S_MINOR:-}"          # pkgs.k8s.io has one repository per minor version
K8S_PATCH="${K8S_PATCH:-}"          # empty = newest patch of K8S_MINOR
NODE_IP="${NODE_IP:-}"              # empty = let the kubelet choose (or read /etc/lab/node-ip)

# An exact patch implies its minor: K8S_PATCH=1.36.7 alone must use the v1.36 repository, because the
# v1.37 repository does not contain 1.36.x packages. 'cut -d. -f1,2' keeps "1.36".
if [[ -z "$K8S_MINOR" && -n "$K8S_PATCH" ]]; then
  K8S_MINOR="v$(echo "$K8S_PATCH" | cut -d. -f1,2)"
fi

# Default minor: if kubeadm is already installed (a re-run), keep ITS minor so a re-run never
# re-points the repository of a v1.36 node at v1.37 behind your back; on a fresh node use v1.37.
# 'kubeadm version -o short' prints e.g. v1.36.7; cut keeps "v1.36".
if [[ -z "$K8S_MINOR" ]]; then
  if command -v kubeadm >/dev/null 2>&1; then
    K8S_MINOR="$(kubeadm version -o short | cut -d. -f1,2)"
  else
    K8S_MINOR="v1.37"
  fi
fi

# Helper functions that print plain, greppable progress lines.
log()  { echo -e "\n>> $*"; }
warn() { echo "WARNING: $*" >&2; }
die()  { echo "ERROR: $*" >&2; exit 1; }

# Non-interactive apt: never stop to ask questions (for example about changed config files).
export DEBIAN_FRONTEND=noninteractive

# ---------------------------------------------------------------------------------------------------
# 1. Sanity checks
# ---------------------------------------------------------------------------------------------------
log "Step 1/7: sanity checks"

# Must run as root: we edit /etc, install packages and restart services.
[[ "$(id -u)" -eq 0 ]] || die "run me as root: sudo bash $0"

# The course is tested on Ubuntu 24.04 LTS. Other versions may work but are not supported here.
# /etc/os-release defines ID (ubuntu) and VERSION_ID (24.04).
. /etc/os-release
if [[ "${ID}" != "ubuntu" || "${VERSION_ID}" != "24.04" ]]; then
  warn "this script targets Ubuntu 24.04; found ${PRETTY_NAME}. Continuing anyway."
fi

# Since Kubernetes v1.35 the kubelet refuses to start on cgroup v1 hosts (failCgroupV1 defaults to true).
# On a cgroup v2 host, /sys/fs/cgroup is a filesystem of type "cgroup2fs". Ubuntu 24.04 uses v2 by default.
if [[ "$(stat -fc %T /sys/fs/cgroup)" != "cgroup2fs" ]]; then
  die "this host uses cgroup v1; the kubelet (v1.35+) will not start. Use Ubuntu 24.04 (cgroup v2)."
fi

# kubeadm's preflight checks need 2+ CPUs on a control-plane node and about 2 GB RAM.
# nproc = number of CPUs; MemTotal in /proc/meminfo is in KiB.
CPUS="$(nproc)"
MEM_MB="$(( $(awk '/^MemTotal/{print $2}' /proc/meminfo) / 1024 ))"
[[ "$CPUS" -ge 2 ]]      || warn "only ${CPUS} CPU(s); kubeadm init needs 2 on the control plane."
[[ "$MEM_MB" -ge 1700 ]] || warn "only ${MEM_MB} MB RAM; give each node at least 2 GB (4 GB recommended)."

# Every node needs a unique hostname - it becomes the Kubernetes node name.
echo "Hostname: $(hostname)   CPUs: ${CPUS}   RAM: ${MEM_MB} MB"

# ---------------------------------------------------------------------------------------------------
# 2. Swap off
# ---------------------------------------------------------------------------------------------------
log "Step 2/7: disabling swap"

# By default the kubelet fails to start when it detects swap. swapoff -a disables all swap now.
swapoff -a
# ...and comment out swap lines in /etc/fstab so swap stays off after a reboot.
# The regex only matches lines that do not already start with '#', so re-runs change nothing.
sed -i -E '/^[^#].*[[:space:]]swap[[:space:]]/ s/^/#/' /etc/fstab
# 'swapon --show' prints nothing when no swap is active.
if [[ -n "$(swapon --show)" ]]; then
  die "swap is still active: $(swapon --show)"
fi

# ---------------------------------------------------------------------------------------------------
# 3. Kernel networking setting
# ---------------------------------------------------------------------------------------------------
log "Step 3/7: enabling IPv4 forwarding"

# The kubernetes.io container-runtimes page requires only net.ipv4.ip_forward = 1: the node must be
# allowed to route packets between Pods (on other nodes) and the outside world.
# Files in /etc/sysctl.d/ are re-applied at every boot.
cat > /etc/sysctl.d/k8s.conf <<'EOF'
net.ipv4.ip_forward = 1
EOF
# Apply all sysctl files now (quietly), then print the value as proof.
sysctl --system >/dev/null
sysctl net.ipv4.ip_forward

# NOTE (updated from older guides): many older tutorials also load the 'overlay' and 'br_netfilter'
# modules and set net.bridge.bridge-nf-call-iptables=1. The current Kubernetes docs no longer list
# these as required; some CNI plugins or legacy setups still need them. Calico (used in this course)
# does not. If a plugin you install asks for them, uncomment:
# printf 'overlay\nbr_netfilter\n' > /etc/modules-load.d/k8s.conf
# modprobe overlay; modprobe br_netfilter
# printf 'net.bridge.bridge-nf-call-iptables = 1\nnet.bridge.bridge-nf-call-ip6tables = 1\n' >> /etc/sysctl.d/k8s.conf
# sysctl --system

# ---------------------------------------------------------------------------------------------------
# 4. containerd 2.x
# ---------------------------------------------------------------------------------------------------
log "Step 4/7: installing and configuring containerd 2.x"

# Tools needed to add HTTPS apt repositories and their signing keys.
apt-get update -q
apt-get install -y -q apt-transport-https ca-certificates curl gpg

# Why Docker's repository: Ubuntu 24.04's own 'containerd' package is 2.2.x in noble-updates (or 1.7
# in the original release pocket). containerd 2.2 reached end of life on 2026-11-06 and is not on
# containerd's recommended list for Kubernetes 1.37 (2.3+ or 2.4+). Docker's 'containerd.io' package
# ships containerd 2.4.x plus runc. We install ONLY containerd.io - not the Docker engine.

# Ubuntu's containerd/runc packages conflict with containerd.io; remove them if present.
for pkg in containerd runc; do
  if dpkg -s "$pkg" >/dev/null 2>&1; then
    apt-get remove -y -q "$pkg"
  fi
done

# Docker's signing key, stored where apt's 'Signed-By' points. -m 0755 creates the folder if missing.
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

# Docker's repository in the deb822 ".sources" format used by the current Docker docs.
# UBUNTU_CODENAME is "noble" on 24.04; dpkg --print-architecture is amd64 or arm64.
cat > /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${UBUNTU_CODENAME:-$VERSION_CODENAME}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

apt-get update -q
# Installing an already-installed package is a no-op, so this line is safe to repeat.
# --force-confold: if a newer containerd.io arrives on a re-run, keep OUR config.toml instead of
# asking (or replacing it with the package's CRI-disabled default).
apt-get install -y -q -o Dpkg::Options::=--force-confold containerd.io

# Check we really got containerd 2.x (Kubernetes 1.36+ no longer supports containerd 1.x).
# grep -oE pulls the first x.y.z version number out of 'containerd --version'.
CTR_VERSION="$(containerd --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
echo "containerd version: ${CTR_VERSION}"
[[ "${CTR_VERSION%%.*}" -ge 2 ]] || die "containerd ${CTR_VERSION} is too old; Kubernetes 1.36+ needs 2.x."

CONFIG=/etc/containerd/config.toml
mkdir -p /etc/containerd

# The containerd.io package installs a tiny config.toml that DISABLES the CRI plugin
# (disabled_plugins = ["cri"]) because Docker does not need it. The kubelet talks to containerd
# only through CRI, so with that file kubeadm fails with "container runtime is not running".
# We (re)generate the full default config when the file is missing, has no 'version = 3' or newer
# (containerd 2.x formats; 'containerd config default' of containerd 2.4 writes 'version = 4',
# with the same plugin names as version 3), or disables cri. Otherwise we keep your file (it may
# contain later additions such as the gVisor runtime from module 3.07) and only fix the cgroup setting.
if [[ ! -f "$CONFIG" ]] \
   || ! grep -qE '^version[[:space:]]*=[[:space:]]*([3-9]|[1-9][0-9])[[:space:]]*$' "$CONFIG" \
   || grep -qE '^disabled_plugins.*"cri"' "$CONFIG"; then
  # Keep a timestamped backup of whatever was there.
  [[ -f "$CONFIG" ]] && cp "$CONFIG" "${CONFIG}.bak.$(date +%Y%m%d%H%M%S)"
  containerd config default > "$CONFIG"
  echo "Wrote a fresh default ${CONFIG}"
fi

# Use the systemd cgroup driver. On a systemd host, systemd must be the only manager of cgroups;
# containerd 2.x then reports this driver to the kubelet over CRI, and the kubelet adopts it
# automatically (so we do NOT set cgroupDriver in the kubelet configuration).
# containerd 2.x path:  [plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runc.options]
# (the old 1.x path "io.containerd.grpc.v1.cri" is wrong for containerd 2.x).
if grep -q 'SystemdCgroup = false' "$CONFIG"; then
  sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' "$CONFIG"
elif ! grep -q 'SystemdCgroup = true' "$CONFIG"; then
  # Line missing entirely: add it right below the runc options table header.
  sed -i "/\[plugins\.'io\.containerd\.cri\.v1\.runtime'\.containerd\.runtimes\.runc\.options\]/a\            SystemdCgroup = true" "$CONFIG"
fi

# Apply the configuration and make containerd start at boot.
systemctl restart containerd
systemctl enable containerd >/dev/null 2>&1

# Proof: 'containerd config dump' prints the configuration containerd actually loaded.
if containerd config dump 2>/dev/null | grep -q 'SystemdCgroup = true'; then
  echo "containerd: SystemdCgroup = true (loaded)"
else
  die "containerd did not load SystemdCgroup = true - inspect ${CONFIG}"
fi

# ---------------------------------------------------------------------------------------------------
# 5. Kubernetes package repository (pkgs.k8s.io)
# ---------------------------------------------------------------------------------------------------
log "Step 5/7: adding the pkgs.k8s.io repository for ${K8S_MINOR}"

# pkgs.k8s.io has ONE repository per minor version (…/v1.36/deb/, …/v1.37/deb/). The old
# apt.kubernetes.io repository has been frozen since September 2023 - never use it.
# All minors are signed with the same key. --batch --yes lets gpg overwrite the file on re-runs.
curl -fsSL "https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/deb/Release.key" \
  | gpg --batch --yes --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

# The repository line. If the file already points at another minor, this rewrites it - which is
# exactly the "switch the repo before upgrading" step of module 2.04.
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/deb/ /" \
  > /etc/apt/sources.list.d/kubernetes.list
cat /etc/apt/sources.list.d/kubernetes.list
apt-get update -q

# ---------------------------------------------------------------------------------------------------
# 6. kubelet, kubeadm, kubectl
# ---------------------------------------------------------------------------------------------------
log "Step 6/7: installing kubelet, kubeadm and kubectl"

if dpkg -s kubeadm >/dev/null 2>&1; then
  # Already installed: do not touch the versions (that would be an unplanned upgrade).
  echo "Kubernetes packages already installed - leaving versions unchanged:"
else
  if [[ -n "$K8S_PATCH" ]]; then
    # Package versions look like 1.37.3-1.1; the docs' wildcard form '1.37.3-*' matches any build.
    apt-get install -y -q "kubelet=${K8S_PATCH}-*" "kubeadm=${K8S_PATCH}-*" "kubectl=${K8S_PATCH}-*"
  else
    # Newest patch available in the configured minor repository.
    apt-get install -y -q kubelet kubeadm kubectl
  fi
fi
# Hold the packages: 'apt upgrade' must never move Kubernetes versions behind your back.
# (Holding an already-held package is a no-op.)
apt-mark hold kubelet kubeadm kubectl >/dev/null
# Show what is installed and held.
dpkg-query -W -f='  ${Package} ${Version}\n' kubelet kubeadm kubectl
apt-mark showhold | sed 's/^/  held: /'

# Make the containerd sandbox ("pause") image match what this kubeadm expects, so kubeadm's
# preflight does not warn about an inconsistent sandbox image. 'kubeadm config images list' with an
# explicit version works offline. containerd 2.4 and kubeadm 1.37 both use pause:3.10.2 already;
# this keeps the pair consistent if either is a different version on your node.
KUBEADM_VERSION="$(kubeadm version -o short)"
PAUSE_IMAGE="$(kubeadm config images list --kubernetes-version "$KUBEADM_VERSION" 2>/dev/null | grep '/pause:' || true)"
if [[ -n "$PAUSE_IMAGE" ]] && grep -qE "^[[:space:]]*sandbox = '" "$CONFIG" \
   && ! grep -q "sandbox = '${PAUSE_IMAGE}'" "$CONFIG"; then
  sed -i -E "s#^([[:space:]]*sandbox = ')[^']*'#\1${PAUSE_IMAGE}'#" "$CONFIG"
  systemctl restart containerd
  echo "containerd sandbox image set to ${PAUSE_IMAGE}"
fi

# ---------------------------------------------------------------------------------------------------
# 7. crictl and kubelet node IP
# ---------------------------------------------------------------------------------------------------
log "Step 7/7: crictl configuration and kubelet node IP"

# crictl (from the cri-tools package, installed with kubeadm) is the CRI debugging CLI you will use
# when the API server is down. Point it at containerd's socket so it does not probe other runtimes.
cat > /etc/crictl.yaml <<'EOF'
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
timeout: 10
EOF

# Node IP: on VMs with two network cards (Vagrant/VirtualBox gives every VM the SAME NAT address
# 10.0.2.15 on the first card) the kubelet would register the wrong IP. --node-ip fixes that.
# The kubeadm systemd drop-in reads KUBELET_EXTRA_ARGS from /etc/default/kubelet on Debian/Ubuntu.
if [[ -z "$NODE_IP" && -f /etc/lab/node-ip ]]; then
  NODE_IP="$(tr -d '[:space:]' < /etc/lab/node-ip)"
fi
if [[ -n "$NODE_IP" ]]; then
  echo "KUBELET_EXTRA_ARGS=--node-ip=${NODE_IP}" > /etc/default/kubelet
  echo "kubelet will register node IP ${NODE_IP} (/etc/default/kubelet)"
  systemctl daemon-reload
fi

# Start the kubelet at boot. Until 'kubeadm init' or 'kubeadm join' writes its configuration, the
# kubelet restarts every few seconds in a crash loop - that is EXPECTED at this point.
systemctl enable --now kubelet >/dev/null 2>&1

log "Done on $(hostname)."
cat <<EOF
  containerd ${CTR_VERSION} (SystemdCgroup = true), $(kubeadm version -o short) from pkgs.k8s.io ${K8S_MINOR}
  Next:
    on controlplane:  sudo bash init-controlplane.sh
    on each worker:   run the 'kubeadm join' command printed by init-controlplane.sh (see join-worker.md)
  'systemctl status kubelet' shows "activating (auto-restart)" until init/join - this is normal.
EOF
