#!/usr/bin/env bash
# Module 3.00: install the CKS command-line toolbox on a Linux machine (Ubuntu 24.04 VM, or Ubuntu in WSL2).
# Every download is pinned to an exact version and checked against the checksum file the project publishes
# BEFORE it is installed. That is the "verify platform binaries" habit from CKS domain 1, applied to your tools.
#
# Usage:   bash labs/3.00/install-cks-tools.sh            # client tools only (your computer/WSL2 or controlplane)
#          bash labs/3.00/install-cks-tools.sh --node     # also install kube-bench (run this on controlplane/worker VMs)
#
# Versions below were current on 2026-11-28. To update, change the numbers and re-run; check the
# release pages first (links in module 3.00, section "Your CKS lab toolbox").
# Not installed here on purpose (they change the node itself and have their own module):
#   Falco -> module 3.14, gVisor runsc -> 3.07, AppArmor profiles -> 3.06, Istio/Cilium -> 3.10.
set -euo pipefail

TRIVY_VERSION=0.76.2
KUBESEC_VERSION=2.15.0
KUBELINTER_VERSION=0.8.3
SYFT_VERSION=1.57.2
COSIGN_VERSION=3.1.6
KUBEBENCH_VERSION=0.16.0

INSTALL_DIR=/usr/local/bin

case "$(uname -m)" in
  x86_64)  ARCH=amd64; TRIVY_ARCH=64bit; KL_SUFFIX="" ;;
  aarch64) ARCH=arm64; TRIVY_ARCH=ARM64; KL_SUFFIX="_arm64" ;;
  *) echo "Unsupported CPU architecture: $(uname -m)" >&2; exit 1 ;;
esac

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

fetch() {   # fetch <url> [output-name]
  curl -fsSL --retry 3 -o "${2:-$(basename "$1")}" "$1"
}

verify() {  # verify <checksum-file> <file> : fails the script if the hash does not match
  if grep -E "  \*?$2\$" "$1" | sha256sum --check --strict -; then
    return 0
  fi
  echo "CHECKSUM MISMATCH for $2 - not installing it." >&2
  exit 1
}

echo "== trivy v${TRIVY_VERSION}"
fetch "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_Linux-${TRIVY_ARCH}.tar.gz"
fetch "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_checksums.txt"
verify "trivy_${TRIVY_VERSION}_checksums.txt" "trivy_${TRIVY_VERSION}_Linux-${TRIVY_ARCH}.tar.gz"
tar -xzf "trivy_${TRIVY_VERSION}_Linux-${TRIVY_ARCH}.tar.gz" trivy
sudo install -m 0755 trivy "$INSTALL_DIR/trivy"

echo "== kubesec v${KUBESEC_VERSION}"
fetch "https://github.com/controlplaneio/kubesec/releases/download/v${KUBESEC_VERSION}/kubesec_linux_${ARCH}.tar.gz"
fetch "https://github.com/controlplaneio/kubesec/releases/download/v${KUBESEC_VERSION}/kubesec_checksums.txt"
verify kubesec_checksums.txt "kubesec_linux_${ARCH}.tar.gz"
tar -xzf "kubesec_linux_${ARCH}.tar.gz" kubesec
sudo install -m 0755 kubesec "$INSTALL_DIR/kubesec"

echo "== syft v${SYFT_VERSION}"
fetch "https://github.com/anchore/syft/releases/download/v${SYFT_VERSION}/syft_${SYFT_VERSION}_linux_${ARCH}.tar.gz"
fetch "https://github.com/anchore/syft/releases/download/v${SYFT_VERSION}/syft_${SYFT_VERSION}_checksums.txt"
verify "syft_${SYFT_VERSION}_checksums.txt" "syft_${SYFT_VERSION}_linux_${ARCH}.tar.gz"
tar -xzf "syft_${SYFT_VERSION}_linux_${ARCH}.tar.gz" syft
sudo install -m 0755 syft "$INSTALL_DIR/syft"

echo "== cosign v${COSIGN_VERSION}"
fetch "https://github.com/sigstore/cosign/releases/download/v${COSIGN_VERSION}/cosign-linux-${ARCH}"
fetch "https://github.com/sigstore/cosign/releases/download/v${COSIGN_VERSION}/cosign_checksums.txt"
verify cosign_checksums.txt "cosign-linux-${ARCH}"
sudo install -m 0755 "cosign-linux-${ARCH}" "$INSTALL_DIR/cosign"

echo "== kube-linter v${KUBELINTER_VERSION}"
# kube-linter publishes Sigstore bundles (*.sigstore.json) but no plain checksum file.
# We record the SHA-256 we received (trust on first use); verifying Sigstore bundles is taught in module 3.12.
fetch "https://github.com/stackrox/kube-linter/releases/download/v${KUBELINTER_VERSION}/kube-linter-linux${KL_SUFFIX}.tar.gz"
sha256sum "kube-linter-linux${KL_SUFFIX}.tar.gz" | tee -a "$HOME/cks-tool-hashes.txt"
tar -xzf "kube-linter-linux${KL_SUFFIX}.tar.gz" kube-linter
sudo install -m 0755 kube-linter "$INSTALL_DIR/kube-linter"

if [[ "${1:-}" == "--node" ]]; then
  echo "== kube-bench v${KUBEBENCH_VERSION} (.deb, installs its CIS config files under /etc/kube-bench/cfg)"
  fetch "https://github.com/aquasecurity/kube-bench/releases/download/v${KUBEBENCH_VERSION}/kube-bench_${KUBEBENCH_VERSION}_linux_${ARCH}.deb"
  fetch "https://github.com/aquasecurity/kube-bench/releases/download/v${KUBEBENCH_VERSION}/kube-bench_${KUBEBENCH_VERSION}_checksums.txt"
  verify "kube-bench_${KUBEBENCH_VERSION}_checksums.txt" "kube-bench_${KUBEBENCH_VERSION}_linux_${ARCH}.deb"
  sudo apt-get install -y "./kube-bench_${KUBEBENCH_VERSION}_linux_${ARCH}.deb"
fi

echo
echo "== Installed versions"
trivy --version | head -n 1
kubesec version 2>/dev/null || true
syft version | grep -E '^Version'
cosign version 2>/dev/null | grep -E '^GitVersion'
kube-linter version
if command -v kube-bench >/dev/null; then kube-bench version; fi
