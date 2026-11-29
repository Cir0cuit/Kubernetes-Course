#!/bin/bash
# verify.sh - checks the results of the module 0.01 lab
pass=0; fail=0
check() {   # usage: check "description" command [args...]
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "PASS  $desc"; pass=$((pass + 1))
  else echo "FAIL  $desc"; fail=$((fail + 1)); fi
}
check "user ops exists and is in group sudo"  bash -c 'id -nG ops | grep -qw sudo'
check "~/.vimrc sets expandtab"               grep -q '^set expandtab' "$HOME/.vimrc"
check "broken.yaml contains no tabs"          bash -c "! grep -qP '\t' $HOME/linux-lab/broken.yaml"
check "broken.yaml: app label under labels"   grep -qx '    app: hello' "$HOME/linux-lab/broken.yaml"
check "secret.txt has mode 600"               bash -c '[ "$(stat -c %a /tmp/permlab/secret.txt)" = 600 ]'
check "jq is held"                            bash -c 'apt-mark showhold | grep -qx jq'
check "heartbeat is active"                   systemctl is-active heartbeat
check "heartbeat is enabled"                  systemctl is-enabled heartbeat
check "heartbeat runs as ops"                 bash -c '[ "$(ps -o user= -p "$(systemctl show -p MainPID --value heartbeat)")" = ops ]'
check "journal shows a clean SIGTERM stop"    bash -c 'sudo journalctl -u heartbeat --no-pager | grep -q "received SIGTERM"'
check "lab SSH key has mode 600"              bash -c '[ "$(stat -c %a "$HOME/.ssh/course_lab")" = 600 ]'
check "key login to host alias lab works"     ssh -o BatchMode=yes lab true
check "/etc/course/node.conf has mode 640"    bash -c '[ "$(stat -c %a /etc/course/node.conf)" = 640 ]'
check "restarts.txt lists 2 pods"             bash -c '[ "$(wc -l < "$HOME/linux-lab/restarts.txt")" -eq 2 ]'
echo "----"
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
