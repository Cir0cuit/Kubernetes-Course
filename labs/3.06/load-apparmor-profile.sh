#!/usr/bin/env bash
# load-apparmor-profile.sh - copy an AppArmor profile to every node and load it there.
# Module 3.06. Run on controlplane (kubeadm VMs), where "ssh worker-1" / "ssh worker-2" work.
#
#   ./load-apparmor-profile.sh deny-write-profile
#
# It installs the file as /etc/apparmor.d/<file name>, so apparmor.service loads it again
# at boot. "apparmor_parser -r" adds the profile if it is new and replaces it if it is
# already loaded, so you can run the script again after editing the profile.
set -euo pipefail

PROFILE_FILE="${1:?usage: $0 <profile-file>}"
NAME="$(basename "$PROFILE_FILE")"
INSTALL="sudo install -m 0644 /tmp/$NAME /etc/apparmor.d/$NAME && sudo apparmor_parser -r -q /etc/apparmor.d/$NAME"

for NODE in $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}'); do
  echo "== $NODE"
  if [ "$NODE" = "$(hostname)" ]; then
    cp "$PROFILE_FILE" "/tmp/$NAME"
    bash -c "$INSTALL"
  else
    scp -q "$PROFILE_FILE" "$NODE:/tmp/$NAME"
    ssh "$NODE" "$INSTALL"
  fi
done

echo
echo "Check on any node with: sudo aa-status | grep <profile name>"
echo "(the profile NAME is the word after 'profile' inside the file, which may differ from the file name)"
