#!/usr/bin/env bash
# ufw-worker.sh - a host firewall for a kubeadm WORKER node running Calico (module 3.05, lab 1, Step 10).
#
# Runs on: worker-1, as root. You must tell it your node subnet (the network your VMs share):
#   getent hosts controlplane worker-1 worker-2       # see the node IPs, e.g. 192.168.56.10-12
#   sudo NODE_SUBNET=192.168.56.0/24 bash ufw-worker.sh
# Optional: POD_CIDR (default 10.244.0.0/16, the value used in module 2.02).
#
# Design:
#   - incoming: deny by default; allow SSH from anywhere, cluster ports only from the node subnet
#     and the Pod CIDR, NodePorts from anywhere (they are meant to be reachable).
#   - routed (forwarded) traffic: ALLOW. Pod-to-Pod traffic is forwarded through the node; filtering it
#     is the job of NetworkPolicy, not of the host firewall. A DROP here breaks Pod networking.
#   - outgoing: allow.
# Calico's own docs recommend Calico host endpoints instead of host iptables managers; ufw is used here
# because it is the generic tool you meet on any Ubuntu node. Turn it off again in the cleanup step.
set -euo pipefail

[[ "$(id -u)" -eq 0 ]] || { echo "ERROR: run as root" >&2; exit 1; }
: "${NODE_SUBNET:?set NODE_SUBNET, for example NODE_SUBNET=192.168.56.0/24 (see the header of this script)}"
POD_CIDR="${POD_CIDR:-10.244.0.0/16}"

command -v ufw >/dev/null || apt-get install -y ufw

ufw --force reset >/dev/null                    # start from a clean rule set (keeps backups in /etc/ufw)

ufw default deny incoming
ufw default allow outgoing
ufw default allow routed

# 1. SSH first, so enabling the firewall cannot lock you out
ufw allow 22/tcp comment 'ssh'

# 2. Kubernetes worker ports (kubernetes.io "Ports and Protocols"), only from other nodes
ufw allow proto tcp from "$NODE_SUBNET" to any port 10250 comment 'kubelet API'
ufw allow proto tcp from "$NODE_SUBNET" to any port 10256 comment 'kube-proxy health'

# 3. Calico (docs.tigera.io network requirements), only from other nodes
ufw allow proto tcp from "$NODE_SUBNET" to any port 179  comment 'Calico BGP'
ufw allow proto udp from "$NODE_SUBNET" to any port 4789 comment 'Calico VXLAN'
ufw allow proto tcp from "$NODE_SUBNET" to any port 5473 comment 'Calico Typha'

# 4. Pods talking to their own node (metrics-server -> kubelet, probes from hostNetwork agents, ...)
ufw allow from "$POD_CIDR" comment 'Pod CIDR'

# 5. NodePort Services (default range 30000-32767, TCP and UDP). These two rules document intent only:
#    kube-proxy DNATs NodePort traffic to a Pod IP before the firewall's INPUT rules are consulted, so the
#    packets take the routed (FORWARD) path and ufw's incoming rules never see them. Restrict NodePorts
#    with kube-proxy nodePortAddresses, NetworkPolicy or the cloud firewall instead (see module 3.05).
ufw allow 30000:32767/tcp comment 'NodePort TCP'
ufw allow 30000:32767/udp comment 'NodePort UDP'

ufw --force enable
ufw status verbose
