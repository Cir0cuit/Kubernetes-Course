#!/usr/bin/env bash
# Module 3.10 - call httpbin in "foo" and "bar" from the curl client in "foo", "bar" and "legacy".
# Prints one line per pair with the HTTP status code:
#   200 = request succeeded
#   000 = no HTTP response (connection reset/refused); kubectl then also prints
#         "command terminated with exit code 56" (curl: failure receiving network data)
#   403 = an Istio AuthorizationPolicy denied the request (practice challenge 3)
# Usage (on your computer, from the repository root):  bash labs/3.10/istio/check-mtls.sh
for from in foo bar legacy; do
  pod=$(kubectl get pod -l app=curl -n "$from" -o jsonpath='{.items[0].metadata.name}')
  for to in foo bar; do
    kubectl exec "$pod" -c curl -n "$from" -- \
      curl -s -o /dev/null -m 5 -w "curl.${from} to httpbin.${to}: %{http_code}\n" "http://httpbin.${to}:8000/ip"
  done
done
