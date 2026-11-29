#!/usr/bin/env bash
# Connectivity matrix for namespace shop (module 2.12, Lab 3).
# Every source Pod curls every other Pod's Service with a 3 s timeout.
# Usage (on your computer, from the repository root): bash labs/2.12/shop-matrix.sh
# Uses the current kubectl context; pass another one with: KCTX=kind-course bash labs/2.12/shop-matrix.sh
#
# Cells: ALLOW = HTTP request succeeded (curl exit 0)
#        DENY  = curl timed out (exit 28): the packets were dropped, as a NetworkPolicy does
#        ERR:n = anything else (n = exit code), e.g. a kubectl exec hiccup or a missing Pod;
#                that is NOT a policy result, so re-run the script.
NS=shop
PODS="frontend api db"
CTX=${KCTX:+--context=$KCTX}

probe() {   # probe <source-pod> <target-service>; prints the curl/kubectl exit code
  kubectl $CTX exec -n "$NS" "$1" -- curl -s -o /dev/null --max-time 3 "http://$2" >/dev/null 2>&1
  echo $?
}

printf '%-10s' 'from\to'
for t in $PODS; do printf '%-9s' "$t"; done
echo
for s in $PODS; do
  printf '%-10s' "$s"
  for t in $PODS; do
    if [ "$s" = "$t" ]; then printf '%-9s' '-'; continue; fi
    rc=$(probe "$s" "$t")
    # one retry for errors that are not a curl result (kubectl exec stream errors exit with 1)
    case $rc in 0|28) ;; *) rc=$(probe "$s" "$t") ;; esac
    case $rc in
      0)  printf '%-9s' 'ALLOW' ;;
      28) printf '%-9s' 'DENY' ;;
      *)  printf '%-9s' "ERR:$rc" ;;
    esac
  done
  echo
done
