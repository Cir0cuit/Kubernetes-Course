#!/usr/bin/env bash
# Module 0.02 - rebuild the lab network in one go (Parts B and C of the lab).
# Use it if you want to skip straight to Part D or to the practice challenges.
#
#   sudo bash netlab-setup.sh
#
# Creates two network namespaces ("Pods") joined by a veth pair:
#   pod-a  veth-a  10.244.1.10/24
#   pod-b  veth-b  10.244.1.11/24   runs a web server on :8080
# and a fake "Service" 10.96.0.50:80 -> 10.244.1.11:8080 (DNAT inside pod-a),
# reachable from pod-a by the names "web" and "web.demo.svc.cluster.local".
# Nothing on your computer's own network is changed. Undo with netlab-cleanup.sh.
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run me with sudo: sudo bash $0" >&2
  exit 1
fi

WWW=/tmp/netlab-www

if ip netns list | grep -qE '^pod-(a|b)( |$)'; then
  echo "pod-a or pod-b already exists. Run netlab-cleanup.sh first." >&2
  exit 1
fi

# 1. Two "Pods" = two network namespaces, loopback up
ip netns add pod-a
ip netns add pod-b
ip netns exec pod-a ip link set lo up
ip netns exec pod-b ip link set lo up

# 2. A virtual cable between them
ip link add veth-a type veth peer name veth-b
ip link set veth-a netns pod-a
ip link set veth-b netns pod-b
ip netns exec pod-a ip addr add 10.244.1.10/24 dev veth-a
ip netns exec pod-b ip addr add 10.244.1.11/24 dev veth-b
ip netns exec pod-a ip link set veth-a up
ip netns exec pod-b ip link set veth-b up

# 3. A web server inside pod-b
mkdir -p "$WWW"
echo "hello from pod-b" > "$WWW/index.html"
ip netns exec pod-b python3 -m http.server 8080 --directory "$WWW" >/tmp/netlab-http.log 2>&1 &
sleep 1

# 4. A fake Service IP: route the Service range, then DNAT it to pod-b
ip netns exec pod-a ip route add 10.96.0.0/16 dev veth-a
ip netns exec pod-a iptables -t nat -A OUTPUT -d 10.96.0.50/32 -p tcp --dport 80 \
  -j DNAT --to-destination 10.244.1.11:8080

# 5. Names for pod-a only (ip netns exec bind-mounts /etc/netns/pod-a/hosts over /etc/hosts)
mkdir -p /etc/netns/pod-a
cat > /etc/netns/pod-a/hosts <<'HOSTS'
127.0.0.1    localhost
10.96.0.50   web.demo.svc.cluster.local web
10.244.1.11  secure.demo.svc
HOSTS

echo "Check:"
ip netns exec pod-a curl -sS --max-time 3 http://web/
