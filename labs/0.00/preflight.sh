#!/usr/bin/env bash
# preflight.sh - module 0.00 pre-flight check for Linux, macOS and WSL2.
# Read-only: it changes nothing on your machine.
# Usage:  bash preflight.sh
# The thresholds are this course's recommendations, not official requirements.

set -u

os="$(uname -s)"
arch="$(uname -m)"
wsl="no"

if [ "$os" = "Linux" ] && grep -qi microsoft /proc/version 2>/dev/null; then
  wsl="yes"
fi

if [ "$os" = "Darwin" ]; then
  os_name="macOS $(sw_vers -productVersion)"
  cpus="$(sysctl -n hw.ncpu)"
  ram_gb=$(( $(sysctl -n hw.memsize) / 1024 / 1024 / 1024 ))
  if [ "$(sysctl -n kern.hv_support 2>/dev/null)" = "1" ]; then virt="yes"; else virt="no"; fi
else
  os_name="$( . /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-Linux}" )"
  cpus="$(nproc)"
  ram_gb=$(( $(awk '/^MemTotal:/ {print $2}' /proc/meminfo) / 1024 / 1024 ))
  if [ -e /dev/kvm ] || grep -qE '(vmx|svm)' /proc/cpuinfo 2>/dev/null; then virt="yes"; else virt="no"; fi
fi

# Free space in your home directory, in GB (POSIX df output: column 4 = available 1K blocks)
disk_gb=$(( $(df -Pk "$HOME" | awk 'NR==2 {print $4}') / 1024 / 1024 ))

if command -v docker >/dev/null 2>&1; then docker_found="yes"; else docker_found="no (installed in module 0.05)"; fi

echo "== Kubernetes course pre-flight check =="
echo "OS:                  $os_name"
echo "CPU architecture:    $arch"
echo "Logical CPUs:        $cpus"
echo "RAM (GB):            $ram_gb"
echo "Free disk in \$HOME:  $disk_gb GB"
echo "Virtualization:      $virt"
echo "Running inside WSL:  $wsl"
echo "docker command:      $docker_found"
echo

if [ "$wsl" = "yes" ]; then
  echo "NOTE: inside WSL2 you see the WSL virtual machine, which gets 50% of the Windows RAM by default."
  echo "      Run preflight.ps1 in Windows PowerShell to see the real host numbers."
  echo
fi

# Course tiers (see module 0.00, section "What hardware you need")
if [ "$ram_gb" -ge 15 ] && [ "$cpus" -ge 8 ] && [ "$disk_gb" -ge 100 ] && [ "$virt" = "yes" ]; then
  tier="Tier 1 - full local lab: kind for Levels 0-1 and three local VMs for Levels 2-3"
elif [ "$ram_gb" -ge 7 ] && [ "$cpus" -ge 4 ] && [ "$disk_gb" -ge 40 ]; then
  tier="Tier 2 - kind on this machine; node-level labs on Killercoda or cloud VMs"
else
  tier="Tier 3 - browser labs (Killercoda) or cloud VMs for everything"
fi
echo "Suggested lab tier:  $tier"
