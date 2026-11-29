# labs/4.01 — Exam-day playbook

Files for [module 4.01](../../level-4-beyond/4.01-exam-day-playbook.md).

| File | Used in | Runs on |
|---|---|---|
| `exam-shell.sh` | Lab step 1 | your computer (WSL2) or any practice host |
| `vimrc` | Lab step 1 | your computer or any practice host |
| `rehearsal-setup.sh` | Lab step 2 | your computer, kind cluster `course` (needs 2 workers) |
| `rehearsal-grade.sh` | Lab step 5 | your computer |
| `rehearsal-cleanup.sh` | Lab step 7 | your computer |
| `checkout-deployment.yaml`, `checkout-patch.yaml` | Practice challenge 2 (PDF Capstone 1) | `controlplane` (kubeadm VMs) |
| `falco_rules.local.yaml` | Practice challenge 3 (PDF Lab 10 Part B) | every worker node with Falco |

All three rehearsal scripts accept `CTX=<kube context>` and `CLUSTER=<kind cluster name>`
(defaults: `kind-course`, `course`).
