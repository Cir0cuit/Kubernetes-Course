# Lab files for module 3.13 — Admission Control and Policy

Module: [level-3-cks/3.13-admission-control-and-policy.md](../../level-3-cks/3.13-admission-control-and-policy.md)

| Path | Used in | Runs where |
|---|---|---|
| `imagepolicywebhook/admission_config.yaml` | Lab A step 4 | copy to `/etc/kubernetes/epconfig/` on the control-plane node |
| `imagepolicywebhook/webhook_kubeconfig-lab.yaml` | Lab A step 3 (unreachable backend, lab only) | same, as `webhook_kubeconfig.yaml` |
| `imagepolicywebhook/webhook_kubeconfig-production-example.yaml` | Reference: real kubeconfig with CA and client cert | n/a |
| `imagepolicywebhook/kube-apiserver-snippet.yaml` | Lab A step 5: the three manifest edits | n/a (fragments) |
| `imagepolicywebhook/apply-imagepolicywebhook.sh` | Lab A step 5 without an editor (kind) | as root on the control-plane node |
| `vap/00-namespaces.yaml` … `vap/22-binding-allowed-registries.yaml` | Lab B | `kubectl apply` from your computer |
| `vap/30-mutating-policy-pull-always.yaml` | MutatingAdmissionPolicy section | `kubectl apply` |
| `gatekeeper/*.yaml` | Gatekeeper section (needs Gatekeeper v3.23.x installed) | `kubectl apply` |
| `kyverno/validatingpolicy-disallow-latest.yaml` | Kyverno section (needs Kyverno 1.20+) | `kubectl apply` |
| `challenges/c2-stage-policywebhook.sh` | Practice challenge 2 setup | as root on the control-plane node |
| `challenges/c4-break-apiserver.sh` | Practice challenge 4 setup (breaks kube-apiserver) | as root on the control-plane node |
| `challenges/c5-broken-webhook.yaml` | Practice challenge 5 setup | `kubectl apply` |

All manifests were tested on a kind v0.33.0 cluster running Kubernetes v1.37.0.
