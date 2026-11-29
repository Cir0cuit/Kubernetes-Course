#!/usr/bin/env bash
# capstone4-check.sh - Week 12 readiness gate (module 4.02).
# Verifies the four kube-apiserver controls of the source guide's Capstone 4 and prints PASS/FAIL:
#   (1) anonymous authentication disabled   (2) NodeRestriction admission enabled
#   (3) Secrets encrypted at rest in etcd    (4) audit log written to /var/log/kubernetes/audit/audit.log
# plus API responsiveness (/readyz). Exit code = number of failed checks.
#
# Run on the control-plane node as a user whose kubectl works; the script calls sudo where needed.
# It creates and then deletes ONE test Secret (default/roadmap-verify-enc). It changes nothing else.
# Uses a local etcdctl if installed (module 2.05), otherwise runs etcdctl inside the etcd Pod.
set -uo pipefail

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
AUDIT_LOG=/var/log/kubernetes/audit/audit.log
SECRET=roadmap-verify-enc
K="${KUBECTL:-kubectl}"
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO=sudo
ETCD_FLAGS=(--endpoints=https://127.0.0.1:2379
            --cacert=/etc/kubernetes/pki/etcd/ca.crt
            --cert=/etc/kubernetes/pki/etcd/server.crt
            --key=/etc/kubernetes/pki/etcd/server.key)
fails=0
pass() { printf 'PASS  %s\n' "$*"; }
fail() { printf 'FAIL  %s\n' "$*"; fails=$(( fails + 1 )); }
skip() { printf 'SKIP  %s\n' "$*"; }

if ! $SUDO test -r "$MANIFEST"; then
  echo "Cannot read $MANIFEST. Run this on the control-plane node." >&2; exit 99
fi
flags="$($SUDO grep -E -- '--(anonymous-auth|authentication-config|enable-admission-plugins|encryption-provider-config|audit-log-path|audit-policy-file)' "$MANIFEST")"

# (1) Anonymous authentication: the live answer decides, the manifest is the fallback.
if command -v curl >/dev/null 2>&1; then
  code=$(curl -sk -o /dev/null -w '%{http_code}' https://127.0.0.1:6443/api/v1/namespaces)
  if [ "$code" = 401 ]; then pass "(1) anonymous request -> 401 Unauthorized"
  else fail "(1) anonymous request -> $code (expected 401; 403 means anonymous is still accepted)"; fi
elif grep -qE -- '--anonymous-auth=false|--authentication-config' <<<"$flags"; then
  skip "(1) curl not installed; manifest sets --anonymous-auth=false or --authentication-config"
else
  fail "(1) no --anonymous-auth=false and no --authentication-config in the manifest"
fi

# (2) NodeRestriction admission plugin
if grep -qE -- '--enable-admission-plugins=([^ ]*,)?NodeRestriction' <<<"$flags"; then
  pass "(2) NodeRestriction is in --enable-admission-plugins"
else
  fail "(2) NodeRestriction missing from --enable-admission-plugins"
fi

# Create the test Secret used by checks (3) and (4)
$K -n default delete secret "$SECRET" --ignore-not-found >/dev/null 2>&1
if ! $K -n default create secret generic "$SECRET" --from-literal=k=v >/dev/null; then
  fail "(3)+(4) could not create the test Secret; is the API server up?"
else
  # (3) Encryption at rest: read the raw value from etcd, bypassing the API server
  if ! grep -q -- '--encryption-provider-config' <<<"$flags"; then
    fail "(3) no --encryption-provider-config flag"
  else
    if command -v etcdctl >/dev/null 2>&1; then
      prefix=$($SUDO etcdctl "${ETCD_FLAGS[@]}" get "/registry/secrets/default/$SECRET" \
               --print-value-only 2>/dev/null | head -c 23 | tr -d '\000')
    else
      pod=$($K -n kube-system get pod -l component=etcd -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
      prefix=$($K -n kube-system exec "$pod" -- etcdctl "${ETCD_FLAGS[@]}" get \
               "/registry/secrets/default/$SECRET" --print-value-only 2>/dev/null | head -c 23 | tr -d '\000')
    fi
    case "$prefix" in
      k8s:enc:*) pass "(3) Secret stored encrypted, prefix ${prefix%%:v[12]:*}:..." ;;
      "")        fail "(3) could not read the Secret from etcd (etcdctl, certificates, endpoint?)" ;;
      *)         fail "(3) Secret stored in plain text (no k8s:enc: prefix)" ;;
    esac
  fi

  # (4) Audit log at the required path, and it records the create we just did
  if ! grep -q -- "--audit-log-path=$AUDIT_LOG" <<<"$flags"; then
    fail "(4) --audit-log-path is not $AUDIT_LOG"
  else
    sleep 2   # give the log backend a moment to flush
    if $SUDO grep -q "\"name\":\"$SECRET\"" "$AUDIT_LOG" 2>/dev/null; then
      pass "(4) audit log at $AUDIT_LOG records the test Secret"
    else
      fail "(4) $AUDIT_LOG has no event for the test Secret (policy level None? missing mount?)"
    fi
  fi
  $K -n default delete secret "$SECRET" --ignore-not-found >/dev/null 2>&1
fi

# API still healthy?
if [ "$($K get --raw='/readyz' 2>/dev/null)" = ok ]; then
  pass "(5) /readyz answers ok"
else
  fail "(5) /readyz does not answer ok"
fi

echo "----"
if [ "$fails" -eq 0 ]; then echo "All controls verified. Capstone 4 gate passed."
else echo "$fails check(s) failed. Fix them (module 3.02, 3.09, 3.15) and run again."; fi
exit "$fails"
