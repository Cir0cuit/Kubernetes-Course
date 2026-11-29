#!/usr/bin/env bash
# Module 0.02 - remove everything the lab and the practice challenges created.
#
#   sudo bash netlab-cleanup.sh
#
# Stops processes running inside the lab namespaces, deletes the namespaces
# (their veth interfaces, routes and iptables rules disappear with them)
# and removes the per-namespace /etc/netns files. Safe to run more than once.
# Your certificates in ~/netlab are left alone: delete them with  rm -rf ~/netlab
set -u

if [ "$(id -u)" -ne 0 ]; then
  echo "Run me with sudo: sudo bash $0" >&2
  exit 1
fi

for ns in pod-a pod-b pod-x pod-y router; do
  if ip netns list | grep -qE "^${ns}( |$)"; then
    ip netns pids "$ns" | xargs -r kill 2>/dev/null
    ip netns del "$ns"
    echo "deleted namespace $ns"
  fi
  rm -rf "/etc/netns/${ns}"
done

rm -rf /tmp/netlab-www /tmp/netlab-http.log
echo "Remaining lab namespaces (should be none):"
ip netns list
