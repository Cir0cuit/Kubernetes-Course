#!/usr/bin/env bash
# audit-node.sh - read-only host attack-surface report for a Kubernetes node (module 3.05).
# It changes NOTHING. It prints what it finds and a PASS/WARN line per check.
#
# Runs on: any lab node (controlplane, worker-1, worker-2), as root:
#   sudo bash audit-node.sh
#
# The "expected" lists below match a kubeadm node with Calico from module 2.02. Adapt them to your
# own nodes: anything not on the list is not automatically bad, it is something to explain.
set -uo pipefail

[[ "$(id -u)" -eq 0 ]] || { echo "ERROR: run as root (sudo bash $0)" >&2; exit 1; }

pass() { printf '  [PASS] %s\n' "$*"; }
warn() { printf '  [WARN] %s\n' "$*"; WARNINGS=$((WARNINGS+1)); }
WARNINGS=0

echo "== 1. Listening sockets on non-loopback addresses ======================"
# Ports a kubeadm + Calico node is expected to expose. 22 ssh, 179 BGP, 4789 VXLAN, 5473 Typha,
# 6443 apiserver, 2379/2380 etcd, 10250 kubelet, 10256 kube-proxy health, 68 DHCP client.
EXPECTED_PORTS=" 22 68 179 2379 2380 4789 5473 6443 10250 10256 "
ss -H -tulnp | while read -r netid state recvq sendq local peer rest; do
  addr="${local%:*}"; port="${local##*:}"
  case "$addr" in 127.*|"[::1]"|*%lo) continue ;; esac      # loopback only: not reachable from outside
  proc=$(sed -n 's/.*(("\([^"]*\)".*/\1/p' <<<"$rest")
  if [[ "$EXPECTED_PORTS" == *" $port "* ]]; then
    pass "$netid $local ${proc:-<kernel>}"
  else
    printf '  [WARN] %s %s %s  <- not on the expected list, explain or remove it\n' "$netid" "$local" "${proc:-<kernel>}"
  fi
done

echo "== 2. Accounts with UID 0 ================================================"
uid0=$(awk -F: '$3 == 0 {print $1}' /etc/passwd)
if [[ "$uid0" == "root" ]]; then pass "only root has UID 0"; else warn "UID 0 accounts: $(echo $uid0)"; fi

echo "== 3. Accounts with an empty password field ============================="
empty=$(awk -F: '$2 == "" {print $1}' /etc/shadow)
if [[ -z "$empty" ]]; then pass "no empty passwords"; else warn "empty password: $empty"; fi

echo "== 4. sudo rights ========================================================"
echo "  members of group sudo: $(getent group sudo | cut -d: -f4)"
echo "  members of group admin: $(getent group admin | cut -d: -f4)"
grep -rHn --exclude='README' -E '^[^#].*ALL' /etc/sudoers /etc/sudoers.d/ 2>/dev/null | sed 's/^/  rule: /'
if grep -rqs --exclude='README' -E '^[^#].*NOPASSWD' /etc/sudoers /etc/sudoers.d/; then
  warn "NOPASSWD rules exist (the cloud image's own rule for the lab user is expected; anything else is not)"
else
  pass "no NOPASSWD rules"
fi
if visudo -c >/dev/null 2>&1; then pass "visudo -c: sudoers syntax OK"; else warn "visudo -c reports errors"; fi

echo "== 5. Effective sshd settings ============================================"
eff=$(sshd -T 2>/dev/null)
for kv in "permitrootlogin no" "passwordauthentication no" "kbdinteractiveauthentication no" \
          "permitemptypasswords no" "x11forwarding no"; do
  if grep -qx "$kv" <<<"$eff"; then pass "$kv"; else warn "want '$kv', have '$(grep "^${kv% *} " <<<"$eff")'"; fi
done

echo "== 6. Risky kernel modules =============================================="
for m in sctp dccp; do
  if lsmod | awk '{print $1}' | grep -qx "$m"; then
    warn "$m is LOADED"
  elif modprobe -n -v "$m" 2>/dev/null | grep -q 'install /bin/false'; then
    pass "$m is blocked (install /bin/false)"
  elif ! modinfo "$m" >/dev/null 2>&1; then
    pass "$m is not available in this kernel"
  else
    warn "$m is not loaded but could be auto-loaded"
  fi
done

echo "== 7. Host firewall ======================================================"
if command -v ufw >/dev/null; then
  ufw status | head -1 | sed 's/^/  /'
else
  echo "  ufw not installed"
fi

echo
echo "Done: $WARNINGS warning(s) from checks 2-6 (check 1 prints its own WARN lines)."
