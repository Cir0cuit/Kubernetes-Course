#!/usr/bin/env bash
# plan-dates.sh - print the week-by-week calendar of a study plan from module 4.02.
# Usage: plan-dates.sh <standard|parttime|fasttrack|cks-only> [first-monday YYYY-MM-DD]
#   With no date, the plan starts next Monday.
# Needs GNU date (Linux, WSL2). On macOS: brew install coreutils, then run it as
#   DATE=gdate bash plan-dates.sh standard 2027-01-04
set -euo pipefail

DATE="${DATE:-date}"
plan="${1:-}"
start="${2:-$($DATE -d 'next monday' +%F)}"

if ! $DATE -d "$start" +%F >/dev/null 2>&1; then
  echo "Cannot read the date '$start'. Use YYYY-MM-DD (and GNU date, see the header)." >&2; exit 1
fi
if [ "$($DATE -d "$start" +%u)" != 1 ]; then
  echo "Note: $start is a $($DATE -d "$start" +%A), not a Monday. Weeks start on that day." >&2
fi

# One entry per week: "label|modules and milestone". Entries containing "SIT" are exam weeks.
case "$plan" in
  standard) weeks=(
    "W-6|0.00 welcome, 0.01 Linux"
    "W-5|0.02 networking, 0.03 containers"
    "W-4|0.04 YAML and APIs, 0.05 lab setup, 1.01, 1.02"
    "W-3|1.03 pods, 1.04 labels, 1.05 deployments"
    "W-2|1.06 services, 1.07 config, 1.08 storage, 1.09 workload types"
    "W-1|1.10 health, 1.11 project; weekend: W0 gate (1.11 cold in <= 3 h)"
    "W1|2.00 exam shell, 2.01 architecture, 2.02 kubeadm; buy the CKA"
    "W2|2.03 RBAC, 2.04 upgrades, 2.05 etcd, 2.06 Helm/Kustomize/CRDs"
    "W3|2.07 workloads, 2.08 scheduling, 2.09 autoscaling"
    "W4|2.10 networking, 2.11 Gateway API, 2.12 NetworkPolicy, 2.13 storage"
    "W5|2.14 + 2.15 troubleshooting; killer.sh CKA session 1"
    "W6|2.16 mock, 4.01 playbook, killer.sh CKA session 2; SIT CKA"
    "W7|3.00 mindset, 3.01 kube-bench, 3.02 control plane, 3.03 SA/RBAC; buy the CKS"
    "W8|3.04 binaries/TLS, 3.05 host OS, 3.06 AppArmor/seccomp"
    "W9|3.07 gVisor, 3.08 PSS, 3.09 encryption at rest, 3.10 mTLS"
    "W10|3.11 images, 3.12 scanning/SBOM/signing, 3.13 admission"
    "W11|3.14 Falco, 3.15 audit logging; killer.sh CKS session 1"
    "W12|3.16 mock, Capstone 4 gate, killer.sh CKS session 2; SIT CKS"
  ) ;;
  parttime) weeks=(
    "P1|0.00 welcome, 0.01 Linux (first half)"
    "P2|0.01 Linux (second half), 0.02 networking"
    "P3|0.03 containers, 0.04 YAML, 0.05 lab setup"
    "P4|1.01, 1.02 kubectl, 1.03 pods"
    "P5|1.04 labels, 1.05 deployments"
    "P6|1.06 services, 1.07 config"
    "P7|1.08 storage, 1.09 workload types, 1.10 health"
    "P8|1.11 project; gate: 1.11 cold in <= 3 h"
    "P9|2.00 exam shell, 2.01 architecture; buy the CKA"
    "P10|2.02 kubeadm cluster build"
    "P11|2.03 RBAC, 2.04 upgrades"
    "P12|2.05 etcd, 2.06 Helm/Kustomize/CRDs"
    "P13|2.07 workloads, 2.08 scheduling, 2.09 autoscaling"
    "P14|2.10 networking, 2.11 Gateway API"
    "P15|2.12 NetworkPolicy, 2.13 storage"
    "P16|2.14 + 2.15 troubleshooting; killer.sh CKA session 1"
    "P17|2.16 mock, 4.01 playbook, killer.sh CKA session 2; SIT CKA"
    "P18|3.00 mindset, 3.01 kube-bench, 3.02 control plane; buy the CKS"
    "P19|3.03 SA/RBAC, 3.04 binaries/TLS, 3.05 host OS"
    "P20|3.06 AppArmor/seccomp, 3.07 gVisor"
    "P21|3.08 PSS, 3.09 encryption at rest, 3.10 mTLS"
    "P22|3.11 images, 3.12 scanning/SBOM/signing, 3.13 admission"
    "P23|3.14 Falco, 3.15 audit logging; killer.sh CKS session 1"
    "P24|3.16 mock, Capstone 4 gate, killer.sh CKS session 2; SIT CKS"
  ) ;;
  fasttrack) weeks=(
    "F1|2.00-2.06: shell, architecture, kubeadm, RBAC, upgrades, etcd, Helm; buy the CKA"
    "F2|2.07-2.13: workloads, scheduling, autoscaling, networking, Gateway API, NetworkPolicy, storage"
    "F3|2.14-2.16, 4.01, both killer.sh CKA sessions; SIT CKA"
    "F4|3.00-3.06: kube-bench, control plane, RBAC, binaries/TLS, host OS, AppArmor/seccomp; buy the CKS"
    "F5|3.07-3.13: gVisor, PSS, encryption, mTLS, images, scanning/signing, admission"
    "F6|3.14-3.16, Capstone 4 gate, both killer.sh CKS sessions; SIT CKS"
  ) ;;
  cks-only) weeks=(
    "C1|refresh 2.00, 2.03, 2.05, 2.12; 3.00 mindset, 3.01 kube-bench; buy the CKS"
    "C2|3.02 control plane, 3.03 SA/RBAC, 3.04 binaries/TLS"
    "C3|3.05 host OS, 3.06 AppArmor/seccomp, 3.07 gVisor"
    "C4|3.08 PSS, 3.09 encryption at rest, 3.10 mTLS"
    "C5|3.11 images, 3.12 scanning/SBOM/signing, 3.13 admission"
    "C6|3.14 Falco, 3.15 audit, 3.16 mock, Capstone 4 gate, both killer.sh sessions; SIT CKS"
  ) ;;
  *)
    sed -n '2,6p' "$0"; exit 1 ;;
esac

printf '%-5s %-10s   %-10s  %s\n' "WEEK" "FROM" "TO" "PLAN"
i=0
for entry in "${weeks[@]}"; do
  label="${entry%%|*}"
  text="${entry#*|}"
  from=$($DATE -d "$start + $(( i * 7 )) days" +%F)
  to=$($DATE -d "$start + $(( i * 7 + 6 )) days" +%F)
  mark=""
  case "$text" in *SIT*) mark="   <== exam by $to" ;; esac
  printf '%-5s %-10s - %-10s  %s%s\n' "$label" "$from" "$to" "$text" "$mark"
  i=$(( i + 1 ))
done
echo "Total: ${#weeks[@]} weeks, $start to $($DATE -d "$start + $(( i * 7 - 1 )) days" +%F)."
