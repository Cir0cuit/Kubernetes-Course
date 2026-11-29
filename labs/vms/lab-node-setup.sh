#!/usr/bin/env bash
# lab-node-setup.sh - small helper that the VM creation scripts install on every lab VM as
# /usr/local/sbin/lab-node-setup. It makes the three VMs know each other by name and lets you
# 'ssh worker-1' from controlplane, as the labs assume.
#
# Runs on: each lab VM (controlplane, worker-1, worker-2), as root. You normally never call it
#          yourself: create-vms.sh / create-vms.ps1 (Multipass) and the Vagrantfile call it for you.
#
# Subcommands:
#   lab-node-setup hosts <controlplane-ip> <worker-1-ip> <worker-2-ip>
#       Writes the three names into /etc/hosts between marker lines (replaced on every run).
#   lab-node-setup ssh-key
#       Creates an SSH key pair for the lab user if it does not exist yet, lets the lab user ssh to the
#       lab nodes without a host-key prompt, and prints the PUBLIC key on stdout.
#   lab-node-setup authorize-key "<public key line>"
#       Adds that public key to the lab user's ~/.ssh/authorized_keys (once).
#
# The lab user is the first normal account (UID 1000): 'ubuntu' on Multipass, 'vagrant' on Vagrant.
# Override with LAB_USER=<name>.
#
# Idempotent: every subcommand can be run any number of times with the same result.
set -euo pipefail

LAB_USER="${LAB_USER:-$(getent passwd 1000 | cut -d: -f1)}"
LAB_HOME="$(getent passwd "$LAB_USER" | cut -d: -f6)"
NODES=(controlplane worker-1 worker-2)
BEGIN_MARK="# BEGIN k8s-course lab nodes"
END_MARK="# END k8s-course lab nodes"

die() { echo "ERROR: $*" >&2; exit 1; }
[[ "$(id -u)" -eq 0 ]] || die "run as root (sudo)"
[[ -n "$LAB_USER" && -d "$LAB_HOME" ]] || die "cannot find the lab user (UID 1000); set LAB_USER"

cmd="${1:-}"; shift || true
case "$cmd" in
  hosts)
    [[ $# -eq 3 ]] || die "usage: lab-node-setup hosts <controlplane-ip> <worker-1-ip> <worker-2-ip>"
    # Build the new file in a temp file: everything except our previous block (marker to marker,
    # inclusive), then the fresh block with one "IP name" line per node.
    TMP_HOSTS="$(mktemp)"
    sed "/^${BEGIN_MARK}\$/,/^${END_MARK}\$/d" /etc/hosts > "$TMP_HOSTS"
    {
      echo "$BEGIN_MARK"
      for i in 0 1 2; do
        idx=$((i + 1))
        echo "${!idx} ${NODES[$i]}"      # ${!idx} = value of positional parameter number idx
      done
      echo "$END_MARK"
    } >> "$TMP_HOSTS"
    # 'cat >' rewrites /etc/hosts in place (same file, same permissions) - this also works where
    # /etc/hosts is a mount point and cannot be replaced by a rename, as 'sed -i' would do.
    cat "$TMP_HOSTS" > /etc/hosts
    rm -f "$TMP_HOSTS"
    echo "/etc/hosts on $(hostname):"; sed -n "/^${BEGIN_MARK}\$/,/^${END_MARK}\$/p" /etc/hosts
    ;;

  ssh-key)
    # ~/.ssh must exist and be private (sshd ignores keys in group/world-writable folders).
    install -d -m 700 -o "$LAB_USER" -g "$(id -gn "$LAB_USER")" "${LAB_HOME}/.ssh"
    # Generate an ed25519 key without a passphrase (lab only!) unless one exists. Run as the lab user
    # so the files belong to them. -q quiet, -N '' empty passphrase, -C comment shown in authorized_keys.
    if [[ ! -f "${LAB_HOME}/.ssh/id_ed25519" ]]; then
      sudo -u "$LAB_USER" ssh-keygen -q -t ed25519 -N '' -C "${LAB_USER}@$(hostname)-k8s-course" \
        -f "${LAB_HOME}/.ssh/id_ed25519"
    fi
    # Client config: accept a lab node's host key automatically the FIRST time (and still refuse a
    # changed one later). Written between markers so re-runs replace instead of duplicating.
    SSH_CFG="${LAB_HOME}/.ssh/config"
    touch "$SSH_CFG"
    sed -i "/^${BEGIN_MARK}\$/,/^${END_MARK}\$/d" "$SSH_CFG"
    printf '%s\nHost %s\n    StrictHostKeyChecking accept-new\n%s\n' \
      "$BEGIN_MARK" "${NODES[*]}" "$END_MARK" >> "$SSH_CFG"
    chown "$LAB_USER": "$SSH_CFG"; chmod 600 "$SSH_CFG"
    # The public key goes to stdout so the caller can hand it to the other nodes.
    cat "${LAB_HOME}/.ssh/id_ed25519.pub"
    ;;

  authorize-key)
    [[ $# -ge 1 ]] || die 'usage: lab-node-setup authorize-key "<public key line>"'
    KEY="$*"                                    # join all words: a key line contains spaces
    [[ "$KEY" == ssh-* ]] || die "that does not look like an SSH public key: $KEY"
    install -d -m 700 -o "$LAB_USER" -g "$(id -gn "$LAB_USER")" "${LAB_HOME}/.ssh"
    AUTH="${LAB_HOME}/.ssh/authorized_keys"
    touch "$AUTH"
    # grep -qxF: fixed-string, whole-line match - only append the key if it is not there yet.
    grep -qxF "$KEY" "$AUTH" || echo "$KEY" >> "$AUTH"
    chown "$LAB_USER": "$AUTH"; chmod 600 "$AUTH"
    echo "Key authorized for ${LAB_USER} on $(hostname)"
    ;;

  *)
    sed -n '2,20p' "$0"; exit 1 ;;
esac
