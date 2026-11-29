#!/usr/bin/env bash
# Lab 3.12 - scan every image used by the Pods of one namespace with Trivy.
# Improved version of the loop in Solved Lab 9 Part A of the source guide:
#   - reads containers, initContainers AND ephemeralContainers (the guide reads containers only)
#   - de-duplicates images, so each image is scanned once
#   - prints the Pods that use each image, so you know what to remediate
#
# Usage:   ./02-scan-namespace.sh <namespace> [SEVERITIES] [PATTERN]
# Example: ./02-scan-namespace.sh staging CRITICAL 'openssl|libssl|libcrypto'
# Runs on: your computer (or any host with kubectl access and trivy installed)
set -euo pipefail

NS="${1:?usage: $0 <namespace> [SEVERITIES] [PATTERN]}"
SEV="${2:-CRITICAL}"
PATTERN="${3:-openssl|libssl|libcrypto}"

# One line per container: "<pod> <image>", for all three container lists.
# A go-template is used because it can remember the Pod name ($p) while it
# walks the container lists; a missing list (no initContainers) is skipped.
TPL='{{range .items}}{{$p := .metadata.name}}'
TPL+='{{range .spec.initContainers}}{{$p}} {{.image}}{{"\n"}}{{end}}'
TPL+='{{range .spec.containers}}{{$p}} {{.image}}{{"\n"}}{{end}}'
TPL+='{{range .spec.ephemeralContainers}}{{$p}} {{.image}}{{"\n"}}{{end}}'
TPL+='{{end}}'
pairs=$(kubectl get pods -n "$NS" -o go-template="$TPL")

for img in $(echo "$pairs" | awk '{print $2}' | sort -u); do
  pods=$(echo "$pairs" | awk -v i="$img" '$2==i {print $1}' | sort -u | paste -sd, -)
  echo "=== Scanning $img (pods: $pods) ==="
  # --quiet hides progress bars; --scanners vuln skips the slower secret scan.
  # '|| true' keeps the loop going when grep finds nothing (clean images print no table).
  trivy image --quiet --scanners vuln --severity "$SEV" "$img" | grep -iE "${PATTERN}|Total:" || true
done
