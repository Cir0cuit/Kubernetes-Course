# Appendix E — Errata and updates

> **Applies to:** every level · **Kubernetes version:** v1.37 (latest patch v1.37.3 at the time of writing, November 2026)
> **Exams:** CKA and CKS, curricula v1.37 · **Use it when:** you compare this course with the source guide, or with older notes, blog posts and question banks

## Why this appendix exists

This course is built on a source guide, *Mastering Kubernetes Administration & Security — CKA & CKS Complete Guide* (a 39-page PDF). Every concept, command, lab and capstone from that guide appears somewhere in the course, explained in more depth. The guide also contains mistakes, and some of what it teaches was correct when it was written but is out of date now.

Each suspected problem was checked against official sources: kubernetes.io, the upstream project repositories and the tools' own documentation. When the check confirmed it, the course teaches the corrected version, and the module carries a short note that starts with **"Updated from the source guide:"**. This appendix collects all of those corrections in one place, so you can see at a glance:

- what the guide said, page by page;
- what is correct today, and why;
- where to read the official source yourself;
- which module of this course teaches the corrected version.

The second half, [Updates since the PDF](#updates-since-the-pdf), lists the deprecations, removals and new defaults in Kubernetes and its tooling that every 2026 learner needs to know, whether or not the guide mentions them.

If you never read the PDF, you can still use this page as a checklist of traps that older material (blog posts, video courses, exam "dumps") will set for you.

## The version this course targets

- **Kubernetes v1.37.** v1.37.0 was released on 2026-08-26; the latest patch at the time of writing is v1.37.3 (2026-11-25). The project supports the three newest minor versions, currently 1.37, 1.36 and 1.35.
- **CKA and CKS exams.** The Linux Foundation pages say both exams are "based on Kubernetes v1.37". The curricula are `CKA_Curriculum_v1.37.pdf` and `CKS_Curriculum v1.37.pdf` in the [cncf/curriculum](https://github.com/cncf/curriculum) repository.
- **The next minor is close.** Kubernetes v1.38 is planned for 2026-12-16. The Linux Foundation moves the exam environment to a new minor about 4–8 weeks after its release, so expect v1.38 exams around January–February 2027. Always check the current version on the [CKA](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/) and [CKS](https://training.linuxfoundation.org/certification/certified-kubernetes-security-specialist/) pages before you book.
- **The source guide's versions.** The guide practises an upgrade from 1.31 to 1.32. Both are end-of-life: 1.31 since 2025-11-11 and 1.32 since 2026-02-28. They get no security fixes, so the course uses the supported hop 1.36 → 1.37 instead.

You can look up the current stable release at any time:

```bash
# on your computer or any node
curl -L -s https://dl.k8s.io/release/stable.txt     # prints e.g. v1.37.3
kubectl version                                     # client and server versions of your cluster
```

## How to read the entries

Every confirmed erratum has a **kind**:

| Kind | What it means for you |
|---|---|
| **breaks lab** | If you follow the guide exactly, the lab fails (an error, a crash loop, or a result that never appears). |
| **wrong fact** | The guide states something that is not true. |
| **outdated** | It was true once, but Kubernetes or the tool has changed since. |
| **missing step** | Something you need is not in the guide, so you cannot finish the task from the guide alone. |
| **minor** | A small slip, but one that would confuse a beginner. |

Each entry then has the same five parts: **The guide said**, **Correct now**, **Why**, **Official source** and **Learn it in** (the course module).

Commands use `k`, the usual alias for `kubectl` (`alias k=kubectl`), which the course introduces in [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md). Each command block says where it runs (`# on your computer`, `# on controlplane`, `# on worker-1`).

Two changes apply to the whole guide, so they are not repeated in every entry:

- **Node names.** The guide calls the control-plane node `cp-node`. This course uses `controlplane`, `worker-1` and `worker-2`, the same names you see on Killercoda and in the exam environment. If your names differ, substitute them in every command.
- **Image tags.** The guide pins `nginx:1.26`, `busybox:1.36`, `nginxinc/nginx-unprivileged:1.26` and `golang:1.23-alpine`. All of them are frozen or end-of-life. The course pins current tags instead; see [Container images](#container-images) below.

## Summary table

| PDF page | Topic | Kind | Course module |
|---|---|---|---|
| p.2 | kind and Minikube called "single-container tools" | minor | [0.05](../level-0-foundations/0.05-lab-setup.md), [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md) |
| p.2 | The guide never shows how to build the lab cluster | missing step | [0.05](../level-0-foundations/0.05-lab-setup.md), [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md) |
| p.3 | Upgrade example 1.31 → 1.32 (both end-of-life) | outdated | [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md) |
| p.3 | kube-proxy described as "iptables or IPVS" | outdated | [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md) |
| p.4 | Control-plane upgrade without switching the package repo | breaks lab | [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md) |
| p.6 | `etcdctl`/`etcdutl` never installed | missing step | [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md) |
| p.6 | `grep` on a root-only manifest without `sudo` | minor | [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md) |
| p.6 (also p.18, p.29, p.33) | Commands split across two lines without `\` | minor | [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md), [2.15](../level-2-cka/2.15-troubleshooting-labs.md), [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md), [3.14](../level-3-cks/3.14-runtime-security-with-falco.md) |
| p.10 | HPA without metrics-server; `--cpu-percent` | missing step | [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md) |
| p.10 | Gateway API presented as built in; ingress-nginx retirement missing | missing step | [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md) |
| p.11 | Lab 3 exposes only one Pod and has no baseline test | missing step | [2.12](../level-2-cka/2.12-network-policies.md) |
| p.12 | `curl -sI` expected to print an error it suppresses | minor | [2.12](../level-2-cka/2.12-network-policies.md) |
| p.13 | PVC/PV `accessModes` "must match exactly" | wrong fact | [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md) |
| p.15–16 | hostPath PV with no node pinning | breaks lab | [2.13](../level-2-cka/2.13-storage.md) |
| p.17 | `k get endpoints` in the troubleshooting matrix | outdated | [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [2.15](../level-2-cka/2.15-troubleshooting-labs.md) |
| p.17 | Certificate renewal without restarting static Pods or refreshing kubeconfig | missing step | [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [2.15](../level-2-cka/2.15-troubleshooting-labs.md) |
| p.19–20 | `--anonymous-auth=false` on a kubeadm API server | wrong fact / breaks lab | [3.01](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md) |
| p.19 | Verifying binaries with `sha512sum`, no command given | missing step | [3.01](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md), [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md) |
| p.20 | `roles/escalate` treated as a resource | wrong fact | [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md) |
| p.21 | Disabling token automount only on the ServiceAccount | missing step | [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md) |
| p.22 | Seccomp `RuntimeDefault` "blocks ptrace"; `Unconfined` always the default | wrong fact | [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md) |
| p.24 | `aescbc` taught as the way to encrypt Secrets | outdated | [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md) |
| p.24 | Pod Security Admission "configured purely through namespace labels" | wrong fact | [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md) |
| p.27 | nginx-unprivileged with a read-only root filesystem but no writable `/tmp` | breaks lab | [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md) |
| p.28 | Trivy used but never installed; no supply-chain warning | breaks lab | [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md) |
| p.29 | `golang:1.23-alpine` and `static-debian12`; image never built or checked | outdated / missing step | [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md) |
| p.30 | ImagePolicyWebhook files and directory never created | breaks lab | [3.13](../level-3-cks/3.13-admission-control-and-policy.md) |
| p.31 | Audit rule without `verbs` logs every read at RequestResponse | wrong fact | [3.15](../level-3-cks/3.15-audit-logging.md) |
| p.33 | Falco never installed; rule YAML invalid; validation fails | breaks lab | [3.14](../level-3-cks/3.14-runtime-security-with-falco.md) |
| p.33 | `Controlled By` expected to show the Deployment | minor | [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [3.14](../level-3-cks/3.14-runtime-security-with-falco.md) |
| p.33 | `k expose ... --target-port=8080` for an nginx Deployment | minor | [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) |
| p.34 | `k top` without metrics-server | missing step | [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md) |
| p.35 | Capstone 1: worker upgrade without switching the repo | breaks lab | [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md) |
| p.35 | Capstone 1: anti-affinity patch stalls the rollout | breaks lab | [2.08](../level-2-cka/2.08-scheduling.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md) |
| p.36 | Capstone 2: `k get endpoints` | outdated | [2.12](../level-2-cka/2.12-network-policies.md), [2.16](../level-2-cka/2.16-cka-mock-exam.md) |
| p.37 | Capstone 3: "export" step that exports nothing | wrong fact | [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md), [3.16](../level-3-cks/3.16-cks-mock-exam.md) |
| p.38 | Capstone 4: encryption-prefix check prints the key, not the prefix | wrong fact | [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md), [3.16](../level-3-cks/3.16-cks-mock-exam.md) |

## Errata, page by page

### p.2 — kind and Minikube are not "single-container tools" · *minor*

- **The guide said:** "Single-container tools such as Kind or Minikube work well for Chapters 2, 3, and 4."
- **Correct now:** kind runs **each node** as its own container and builds multi-node clusters from a config file (one control plane plus one or more workers). Minikube builds several nodes with `--nodes=2` or more. Both start with a single node by default, so create at least one worker for the node-affinity exercises. On kind v0.24.0 and later, NetworkPolicy is enforced out of the box; on Minikube, start with an enforcing CNI such as `--cni=calico`. Lab 2 also needs metrics-server, and Lab 3 needs the Gateway API CRDs plus a Gateway controller.
- **Why:** "single-container" makes beginners think they cannot practise drains, node affinity or anti-affinity locally, which is wrong.
- **Official source:** [kind configuration](https://kind.sigs.k8s.io/docs/user/configuration/), [Minikube multi-node](https://minikube.sigs.k8s.io/docs/tutorials/multi_node/), [kind v0.24.0 release notes](https://github.com/kubernetes-sigs/kind/releases/tag/v0.24.0)
- **Learn it in:** [0.05 — Lab setup](../level-0-foundations/0.05-lab-setup.md), [2.02 — Building a cluster with kubeadm](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)

### p.2 — The lab cluster is never built · *missing step*

- **The guide said:** the labs need "a multi-node Linux Kubernetes cluster with root privileges", for example "two Ubuntu 22.04/24.04 cloud instances bootstrapped via kubeadm". It never shows `kubeadm init`, `kubeadm join`, host naming or `/etc/hosts`, yet every lab hard-codes node names and runs `ssh worker-1`.
- **Correct now:** use **three** machines (one control plane, two workers), Ubuntu 24.04, 2 vCPU and 2–4 GB RAM each. Set the hostnames **before** installing anything, because kubeadm uses the hostname as the node name. Disable swap, install containerd 2.x and kubeadm/kubelet/kubectl from pkgs.k8s.io, run `kubeadm init` with a Pod CIDR that does not overlap your LAN (the course uses `10.244.0.0/16`, not `192.168.0.0/16`), install a CNI that **enforces** NetworkPolicy (Calico in this course; plain Flannel does not), then join both workers.
- **Why:** two machines are not enough. kubeadm taints the control plane `NoSchedule`, so with one worker you have only one schedulable node, and Capstone 1 needs two replicas on **different** nodes.
- **Official source:** [Installing kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/), [Creating a cluster with kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/), [Minikube network policy](https://minikube.sigs.k8s.io/docs/handbook/network_policy/)
- **Learn it in:** [0.05 — Lab setup](../level-0-foundations/0.05-lab-setup.md) (the VMs), [2.02 — Building a cluster with kubeadm](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md) (the install)

### p.3 — Upgrade example uses end-of-life versions · *outdated*

- **The guide said:** "Kubernetes supports sequential minor version upgrades only (for example, 1.31.x to 1.32.x — never skip a minor release)." The upgrade blocks on p.4 and in Capstone 1 (p.34–35) pin `1.32.0-1.1` and `kubeadm upgrade apply v1.32.0`.
- **Correct now:** the rule is still right: upgrade one minor at a time, control plane before workers, kubeadm before kubelet and kubectl. The example is not. The course practises **1.36 → 1.37** and uses the wildcard package form from the docs (`kubeadm='1.37.x-*'`), with the exact patch taken from `apt-cache madison kubeadm`.
- **Why:** 1.31 and 1.32 are end-of-life and no longer receive patches. Practising on them teaches you versions you will never meet on the exam.
- **Official source:** [Kubernetes releases](https://kubernetes.io/releases/), [Upgrading kubeadm clusters](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/)
- **Learn it in:** [2.04 — Cluster upgrades and node maintenance](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)

### p.3 — kube-proxy modes · *outdated*

- **The guide said:** kube-proxy "maintains Linux kernel iptables or IPVS packet-forwarding rules on every node".
- **Correct now:** kube-proxy has three Linux modes. **iptables** is still the default. **nftables** has been GA since v1.33, needs kernel 5.13 or later, and is planned as the future default. **ipvs** has been deprecated since v1.35; it will be disabled by default from v1.40 and removed in v1.43. Some CNIs (for example Cilium's kube-proxy replacement) take over kube-proxy's job entirely.
- **Why:** teaching IPVS as a normal choice sends you towards a mode that is on its way out.
- **Official source:** [Virtual IPs and service proxies](https://kubernetes.io/docs/reference/networking/virtual-ips/), [Scheduling the removal of the kube-proxy IPVS backend](https://kubernetes.io/blog/2026/11/16/ipvs-removal/)
- **Learn it in:** [2.01 — Cluster architecture](../level-2-cka/2.01-cluster-architecture.md), [2.10 — Cluster networking, Services and DNS](../level-2-cka/2.10-cluster-networking-services-dns.md)

### p.4 — Control-plane upgrade sequence · *breaks lab*

- **The guide said:**

  ```bash
  # as printed in the guide (p.4) - do not use as is
  sudo apt-mark unhold kubeadm
  sudo apt-get update && sudo apt-get install -y kubeadm=1.32.0-1.1
  ```

  followed later by `sudo kubeadm upgrade apply v1.32.0`.
- **Correct now:** pkgs.k8s.io has a **separate repository for each minor version**. Point apt at the new minor first, on **every** node, then upgrade:

  ```bash
  # on controlplane (repeat the repo switch on each worker before upgrading it)
  sudo sed -i 's|/v1.36/|/v1.37/|' /etc/apt/sources.list.d/kubernetes.list
  sudo apt-get update && apt-cache madison kubeadm          # pick the latest 1.37 patch
  sudo apt-mark unhold kubeadm && sudo apt-get install -y kubeadm='1.37.x-*' && sudo apt-mark hold kubeadm
  sudo kubeadm upgrade plan
  sudo kubeadm upgrade apply v1.37.x                        # replace x with the patch
  k drain controlplane --ignore-daemonsets --delete-emptydir-data
  sudo apt-mark unhold kubelet kubectl && sudo apt-get install -y kubelet='1.37.x-*' kubectl='1.37.x-*' && sudo apt-mark hold kubelet kubectl
  sudo systemctl daemon-reload && sudo systemctl restart kubelet
  k uncordon controlplane
  ```

  Other control-plane nodes and workers run `sudo kubeadm upgrade node` instead of `upgrade apply`.
- **Why:** a node still pointed at the old minor's repo has no packages of the new minor, so `apt-get install` fails with `Version '...' for 'kubeadm' was not found`. The repo switch is not needed for patch upgrades inside one minor.
- **Official source:** [Changing the Kubernetes package repository](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/change-package-repository/), [Upgrading kubeadm clusters](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/)
- **Learn it in:** [2.04 — Cluster upgrades and node maintenance](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)

### p.6 — etcd tools are never installed · *missing step*

- **The guide said:** Solved Lab 1 runs `sudo ETCDCTL_API=3 etcdctl snapshot save ...`, then `etcdutl snapshot status` and `etcdutl snapshot restore`, with no install step.
- **Correct now:** kubeadm runs etcd only as a container, so a fresh node has neither tool. Install both, matching the cluster's etcd version and your CPU architecture:

  ```bash
  # on controlplane
  ETCD_VER=$(sudo grep -oP 'image:.*etcd:\K[0-9.]+' /etc/kubernetes/manifests/etcd.yaml)
  ARCH=$(dpkg --print-architecture)   # amd64 or arm64
  curl -fsSL https://github.com/etcd-io/etcd/releases/download/v${ETCD_VER}/etcd-v${ETCD_VER}-linux-${ARCH}.tar.gz | tar xz -C /tmp
  sudo install /tmp/etcd-v${ETCD_VER}-linux-${ARCH}/etcdctl /tmp/etcd-v${ETCD_VER}-linux-${ARCH}/etcdutl /usr/local/bin/
  etcdctl version && etcdutl version
  ```

- **Why:** without the binaries the very first command fails with `command not found`. Ubuntu's `etcd-client` package is older and contains no `etcdutl`. The exam terminal has the tools, but your own lab does not.
- **Official source:** [Operating etcd clusters for Kubernetes](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/), [etcd releases](https://github.com/etcd-io/etcd/releases)
- **Learn it in:** [2.05 — etcd backup and restore](../level-2-cka/2.05-etcd-backup-and-restore.md)

### p.6 — Reading a static Pod manifest needs `sudo` · *minor*

- **The guide said:** `grep -E "cert-file|key-file|trusted-ca-file|listen-client-urls" /etc/kubernetes/manifests/etcd.yaml` (and the same bare `grep` on `kube-apiserver.yaml` in Capstone 4, p.38).
- **Correct now:** `sudo grep -E "cert-file|key-file|trusted-ca-file|listen-client-urls" /etc/kubernetes/manifests/etcd.yaml`, on one line.
- **Why:** kubeadm creates `/etc/kubernetes/manifests` with mode `0700` and writes each manifest with mode `0600`, owned by root. A normal user gets `Permission denied`.
- **Official source:** [kubeadm static Pod writer (source code)](https://github.com/kubernetes/kubernetes/blob/master/cmd/kubeadm/app/util/staticpod/utils.go)
- **Learn it in:** [2.05 — etcd backup and restore](../level-2-cka/2.05-etcd-backup-and-restore.md), [3.09 — Secrets encryption at rest](../level-3-cks/3.09-secrets-encryption-at-rest.md)

### p.6, p.18, p.29, p.33 — Commands broken across lines · *minor*

- **The guide said:** several long commands are printed with a hard line break and no trailing `\`. Examples: the `sed` on `etcd.yaml` (p.6), the `sed` on `kube-apiserver.yaml` (p.18), the JSONPath/Trivy loop (p.29) and the Falco `output:` line (p.33).
- **Correct now:** put the whole command on one line, or end each broken line with `\`:

  ```bash
  # on controlplane
  sudo sed -i 's|path: /var/lib/etcd$|path: /var/lib/etcd-lab1|g' \
    /etc/kubernetes/manifests/etcd.yaml
  sudo grep -n 'etcd-lab1' /etc/kubernetes/manifests/etcd.yaml   # expect only the etcd-data hostPath line
  ```

- **Why:** pasted as printed, `sed` runs with no input file (`sed: no input files`) and the shell then tries to execute the manifest path as a command. The manifest never changes and the lab fails without an obvious error. The `sed` expression itself is correct.
- **Official source:** [Bash manual — escape character (line continuation)](https://www.gnu.org/software/bash/manual/bash.html#Escape-Character)
- **Learn it in:** [2.05 — etcd backup and restore](../level-2-cka/2.05-etcd-backup-and-restore.md), [2.15 — Troubleshooting labs](../level-2-cka/2.15-troubleshooting-labs.md), [3.12 — Image scanning, SBOM and signing](../level-3-cks/3.12-image-scanning-sbom-and-signing.md), [3.14 — Runtime security with Falco](../level-3-cks/3.14-runtime-security-with-falco.md)

### p.10 — HPA without metrics-server, and `--cpu-percent` · *missing step*

- **The guide said:** `k autoscale deploy log-processor --cpu-percent=65 --min=2 --max=6`, with no metrics-server install.
- **Correct now:** install metrics-server first if `k get apiservice v1beta1.metrics.k8s.io` finds nothing. On kubeadm and kind, add the **lab-only** flag `--kubelet-insecure-tls`, because the kubelets' serving certificates are self-signed. Then use the current flag:

  ```bash
  # on your computer (kubectl v1.34 or newer)
  k autoscale deploy log-processor --cpu=65% --min=2 --max=6
  k get hpa log-processor -w    # TARGETS changes from <unknown>/65% to a real value after 30-60 s
  ```

- **Why:** without metrics-server the HPA shows `<unknown>/65%` forever and `k top` fails with `error: Metrics API not available`. `--cpu-percent` has been deprecated since kubectl v1.34 (it still works, with a warning); on kubectl v1.33 or older, `--cpu` does not exist yet. In production, do not use `--kubelet-insecure-tls`; get the kubelet serving certificates signed instead (`serverTLSBootstrap: true` plus CSR approval).
- **Official source:** [metrics-server](https://github.com/kubernetes-sigs/metrics-server), [kubectl autoscale](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_autoscale/)
- **Learn it in:** [2.09 — Autoscaling and Solved Lab 2](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)

### p.10 — Ingress vs. Gateway API · *missing step*

- **The guide said:** "While legacy Ingress remains widely deployed, the Gateway API (gateway.networking.k8s.io/v1) is the modern standard tested heavily on the CKA exam."
- **Correct now:** three facts are missing or overstated.
  1. Gateway API is **not** part of core Kubernetes. You install its CRDs (`kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml`) and a Gateway controller that provides a GatewayClass (this course uses Envoy Gateway). Without the CRDs, kubectl reports `no matches for kind "HTTPRoute"`; without a controller, Gateways are never programmed.
  2. The community **ingress-nginx** controller was retired in March 2026: no more releases, bug fixes or security fixes. The **Ingress API** itself is still GA (`networking.k8s.io/v1`) and will not be removed, but it is frozen.
  3. The CKA curriculum lists **both** "Use the Gateway API to manage Ingress traffic" and "Know how to use Ingress controllers and Ingress resources" in the 20% Services & Networking domain. Gateway API is tested, but not "heavily", and it has not replaced Ingress on the exam. Learn both.
- **Why:** without the install step, Lab 3 Step 4 fails on any fresh cluster, and a learner who skips Ingress loses points on a topic that is still examined.
- **Official source:** [Ingress NGINX retirement](https://kubernetes.io/blog/2025/11/11/ingress-nginx-retirement/), [Ingress (concept page)](https://kubernetes.io/docs/concepts/services-networking/ingress/), [Gateway API getting started](https://gateway-api.sigs.k8s.io/guides/), [CKA curriculum](https://github.com/cncf/curriculum)
- **Learn it in:** [2.11 — Ingress and Gateway API](../level-2-cka/2.11-ingress-and-gateway-api.md)

### p.11 — Lab 3 setup misses two Services and a baseline · *missing step*

- **The guide said:** the scenario asks for "three nginx Pods with Services on port 80: frontend, api, and db", but Step 1 runs only `k expose pod db --port=80 -n shop`. There is no test before the policies go on, and no cleanup.
- **Correct now:** expose all three Pods, wait for them to be Ready, and prove that traffic works **before** you apply any policy:

  ```bash
  # on your computer
  for p in frontend api db; do k expose pod $p --port=80 -n shop; done
  k wait --for=condition=Ready pod --all -n shop --timeout=90s
  k exec -n shop frontend -- curl -sI --max-time 3 http://db | head -1   # baseline: HTTP/1.1 200 OK
  # ...apply the policies, then test again...
  k delete ns shop                                                       # cleanup at the end
  ```

- **Why:** NetworkPolicy is enforced by the CNI, not by Kubernetes itself. If your CNI ignores policies (plain Flannel, Minikube's default), frontend → db still succeeds after the policy, and without a baseline you cannot tell whether your YAML or your CNI is at fault.
- **Official source:** [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/)
- **Learn it in:** [2.12 — Network policies](../level-2-cka/2.12-network-policies.md)

### p.12 — `curl -s` hides the error you are told to expect · *minor*

- **The guide said:** `k exec -n shop frontend -- curl -sI --max-time 3 http://db`, expecting `curl: (28) Connection timed out`.
- **Correct now:** add `-S` so that curl shows errors even in silent mode:

  ```bash
  # on your computer
  k exec -n shop frontend -- curl -sSI --max-time 3 http://db
  ```

  ```text
  curl: (28) Connection timed out after 3001 milliseconds
  command terminated with exit code 28
  ```

  The number of milliseconds varies a little from run to run.
- **Why:** `-s` suppresses error messages, so the original prints only kubectl's line `command terminated with exit code 28`.
- **Official source:** [curl manual (`-s`, `-S`)](https://curl.se/docs/manpage.html)
- **Learn it in:** [2.12 — Network policies](../level-2-cka/2.12-network-policies.md)

### p.13 — How a PVC binds to a PV · *wrong fact*

- **The guide said:** a PVC binds to a PV "whose capacity is greater than or equal to the request and whose accessModes and storageClassName match exactly".
- **Correct now:** a PVC binds one-to-one to a PV whose capacity is greater than or equal to the request, whose `storageClassName` and `volumeMode` are the same as the PVC's, whose `accessModes` **include** every mode the PVC requests (the PV may offer more), and which matches the PVC's label selector if it has one.
- **Why:** access modes are a "contains" check, not an exact match. A PV offering `[ReadWriteOnce, ReadOnlyMany]` binds a PVC that asks only for `ReadWriteOnce`. Believing "exactly" sends you hunting for the wrong cause of a Pending PVC.
- **Official source:** [Persistent Volumes](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)
- **Learn it in:** [1.08 — Storage basics](../level-1-fundamentals/1.08-storage-basics.md), [2.13 — Storage](../level-2-cka/2.13-storage.md)

### p.15–16 — hostPath PV without node pinning · *breaks lab*

- **The guide said:** the PV `pv-archive` uses `hostPath: /mnt/archive` (`DirectoryOrCreate`) with no `nodeAffinity`, and neither `writer-pod` nor `reader-pod` is pinned to a node.
- **Correct now:** pick a real, schedulable worker and pin the PV to it, so every Pod that uses the claim lands on that node:

  ```yaml
  # PV spec (excerpt). Replace worker-1 with a node name from `k get nodes`.
  hostPath:
    path: /mnt/archive
    type: DirectoryOrCreate
  nodeAffinity:                      # Pods that use this PV are scheduled only onto this node
    required:
      nodeSelectorTerms:
        - matchExpressions:
            - key: kubernetes.io/hostname
              operator: In
              values:
                - worker-1
  ```

- **Why:** a hostPath directory exists on one node only. With two or more workers, `reader-pod` can land on a different node, find an empty `/mnt/archive`, fail its `cat`, and never print `CKA-PERSISTENCE-OK`. The docs describe hostPath as "for single node testing only". You *can* add `nodeAffinity` to an existing PV that has none; changing it once it is set is rejected. For production-style local storage, use a `local:` volume with a `WaitForFirstConsumer` StorageClass.
- **Official source:** [Persistent Volumes — node affinity, hostPath](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)
- **Learn it in:** [2.13 — Storage](../level-2-cka/2.13-storage.md)

### p.17 — `k get endpoints` in the diagnostic matrix · *outdated*

- **The guide said:** `k get endpoints <svc>` (check selector vs Pod labels).
- **Correct now:**

  ```bash
  # on your computer
  k get endpointslices -n <ns> -l kubernetes.io/service-name=<svc>
  ```

  The old command still works, but it prints `Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice`. `k describe svc <svc>` is a quick cross-check.
- **Why:** the v1 Endpoints API has been deprecated since v1.33. EndpointSlices are what kube-proxy reads. A Service can have several slices whose names you cannot predict, so you select them by label.
- **Official source:** [Continuing the transition from Endpoints to EndpointSlices](https://kubernetes.io/blog/2025/04/24/endpoints-deprecation/)
- **Learn it in:** [2.14 — Troubleshooting methodology](../level-2-cka/2.14-troubleshooting-methodology.md), [2.10 — Cluster networking, Services and DNS](../level-2-cka/2.10-cluster-networking-services-dns.md), [2.15 — Troubleshooting labs](../level-2-cka/2.15-troubleshooting-labs.md)

### p.17 — Certificate renewal stops halfway · *missing step*

- **The guide said:** "renew if expired using sudo kubeadm certs renew all followed by restarting control plane Pods."
- **Correct now:** the control-plane Pods are **static Pods**, so `kubectl delete pod` only removes their mirror object. Restart them by moving the manifests out and back, then refresh your own kubeconfig:

  ```bash
  # on controlplane (on an HA cluster, on EVERY control-plane node)
  sudo kubeadm certs check-expiration
  sudo kubeadm certs renew all
  sudo mkdir -p /root/manifests-off
  sudo sh -c 'mv /etc/kubernetes/manifests/*.yaml /root/manifests-off/'   # the glob must expand as root
  sleep 20                                                                # kubelet fileCheckFrequency
  sudo sh -c 'mv /root/manifests-off/*.yaml /etc/kubernetes/manifests/'
  sudo cp /etc/kubernetes/admin.conf $HOME/.kube/config && sudo chown $(id -u):$(id -g) $HOME/.kube/config
  kubectl get nodes
  ```

- **Why:** without the restart, the running components keep the old certificates in memory. Your `~/.kube/config` is a copy of the old `admin.conf`, so its client certificate is still the expired one and kubectl stays broken. The manifests directory is root-only (`0700`), so the glob must run inside a root shell, and `/root` is a safer parking place than `/tmp`, which can be cleared on reboot.
- **Official source:** [Certificate management with kubeadm](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-certs/)
- **Learn it in:** [2.14 — Troubleshooting methodology](../level-2-cka/2.14-troubleshooting-methodology.md), [2.15 — Troubleshooting labs](../level-2-cka/2.15-troubleshooting-labs.md)

### p.19–20 — `--anonymous-auth=false` on a kubeadm API server · *wrong fact / breaks lab*

- **The guide said:** the CIS hardening table (p.19), Solved Lab 6 Step 1 (p.20) and Capstone 4 (p.38) add `--anonymous-auth=false` to kube-apiserver, because it "rejects unauthenticated anonymous API calls".
- **Correct now:** on kubeadm clusters, the kubelet's liveness, readiness and startup probes for kube-apiserver are **anonymous** HTTPS requests to `/livez` and `/readyz`. With anonymous auth off they get HTTP 401, and the kubelet restarts the API server in a loop. Turning anonymous auth off completely also breaks `kubeadm join` token discovery. Since v1.34 the stable way is to allow anonymous requests **only** on the health endpoints:

  ```yaml
  # /etc/kubernetes/auth-config.yaml
  # Pass --authentication-config=/etc/kubernetes/auth-config.yaml, mount the file into the
  # kube-apiserver static Pod (hostPath, readOnly), and remove any --anonymous-auth flag.
  apiVersion: apiserver.config.k8s.io/v1   # v1.34+; use v1beta1 on v1.32-1.33
  kind: AuthenticationConfiguration
  anonymous:
    enabled: true
    conditions:
    - path: /livez
    - path: /readyz
    - path: /healthz
  ```

  Back up the manifest to `/tmp/` first, and check that kube-apiserver stays Running afterwards. If an exam task explicitly asks for `--anonymous-auth=false`, do what it says and then confirm the container is stable.
- **Why:** the flag and the `anonymous` block cannot be combined; the API server refuses to start if you set both. With the file in place, anonymous requests to every other path are rejected.
- **Official source:** [Authenticating — anonymous requests](https://kubernetes.io/docs/reference/access-authn-authz/authentication/#anonymous-requests)
- **Learn it in:** [3.02 — Control plane and kubelet hardening](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md), [3.01 — CIS benchmarks and kube-bench](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md)

### p.19 — Verifying platform binaries · *missing step*

- **The guide said:** "verify their cryptographic integrity using sha512sum against the official release hash", with no command.
- **Correct now:** the official hashes are published next to every binary on `dl.k8s.io`:

  ```bash
  # on the node that runs the binary
  V=v1.37.3          # the version the binary claims to be (kubelet --version)
  ARCH=amd64
  curl -LO "https://dl.k8s.io/release/${V}/bin/linux/${ARCH}/kubelet"
  curl -LO "https://dl.k8s.io/release/${V}/bin/linux/${ARCH}/kubelet.sha512"
  echo "$(cat kubelet.sha512)  kubelet" | sha512sum --check     # TWO spaces before the file name
  sha512sum /usr/bin/kubelet; cat kubelet.sha512                # an installed binary: both hashes must match
  ```

  ```text
  kubelet: OK
  ```

- **Why:** the hash file contains only the hex digest, not the file name, so you build the `<hash>  <file>` line yourself. `FAILED` means: do not install or run that binary.
- **Official source:** [Install and set up kubectl on Linux (validate the binary)](https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/)
- **Learn it in:** [3.04 — Platform binaries and Ingress TLS](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md), [3.01 — CIS benchmarks and kube-bench](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md)

### p.20 — `roles/escalate` is not a resource · *wrong fact*

- **The guide said:** "Restricting access to secrets, pods/exec, and roles/escalate."
- **Correct now:** restrict access to `secrets`, to the `pods/exec` and `pods/attach` subresources, to the **verbs** `escalate` and `bind` on `roles` and `clusterroles`, and to the **verb** `impersonate` on users, groups and serviceaccounts.
- **Why:** `escalate` is a verb, not a subresource. A rule with `resources: ["roles/escalate"]` is accepted but never matches a real request, so it does nothing.
- **Official source:** [Using RBAC authorization — privilege escalation prevention](https://kubernetes.io/docs/reference/access-authn-authz/rbac/#privilege-escalation-prevention-and-bootstrapping), [RBAC good practices](https://kubernetes.io/docs/concepts/security/rbac-good-practices/)
- **Learn it in:** [3.03 — ServiceAccounts and RBAC minimization](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)

### p.21 — Disabling token automount on the ServiceAccount only · *missing step*

- **The guide said:** Solved Lab 6 Step 3 runs `k patch sa audit-bot -n finance -p '{"automountServiceAccountToken": false}'` and then checks only RBAC with `auth can-i`.
- **Correct now:** the ServiceAccount setting applies only to Pods created **afterwards**, and a Pod spec that sets the field wins over the ServiceAccount. So fix the workload as well, and recreate its Pods:
  - **Pod owned by a Deployment:** patch the Pod template (`spec.template.spec.automountServiceAccountToken: false`) and wait for the rollout.
  - **Bare Pod:** export it, delete the `kube-api-access-*` volume and its volumeMount, set `automountServiceAccountToken: false`, then run `k replace --force -f pod.yaml`.
  - **Verify:** `k get pod <pod> -n finance -o jsonpath='{.spec.volumes[*].name}'` shows no `kube-api-access-*` volume. This check works even on images without a shell.
- **Why:** the token volume is added by admission when the Pod is created, and a running Pod's volumes cannot change. A plain `get -o yaml` export contains the token volume explicitly, so re-applying it unchanged brings the token back.
- **Official source:** [Configure Service Accounts for Pods](https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/), [Managing Service Accounts](https://kubernetes.io/docs/reference/access-authn-authz/service-accounts-admin/)
- **Learn it in:** [3.03 — ServiceAccounts and RBAC minimization](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md), [3.02 — Control plane and kubelet hardening](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)

### p.22 — What seccomp `RuntimeDefault` blocks · *wrong fact*

- **The guide said:** "Unconfined (default if unset—unsafe), RuntimeDefault (blocks ~44 dangerous syscalls such as reboot, kexec_load, and ptrace)".
- **Correct now:** `Unconfined` is the default only when no profile is set **and** the kubelet's `seccompDefault` is off. With `seccompDefault: true` (stable since v1.27), `RuntimeDefault` becomes the node default. Privileged containers always run `Unconfined`. `RuntimeDefault` denies roughly 44 of 300+ syscalls: `kexec_load` and `keyctl` are always denied; `reboot`, `init_module`/`delete_module` and `open_by_handle_at` are denied unless the container has `CAP_SYS_BOOT`, `CAP_SYS_MODULE` or `CAP_DAC_READ_SEARCH` respectively. **`ptrace` is allowed** on kernels 4.8 and newer.
- **Why:** what stops a container from tracing other processes is the missing `CAP_SYS_PTRACE` capability, not seccomp. Knowing which layer blocks what matters when you debug a "permission denied".
- **Official source:** [Seccomp and Kubernetes](https://kubernetes.io/docs/reference/node/seccomp/), [Restrict a container's syscalls with seccomp](https://kubernetes.io/docs/tutorials/security/seccomp/), [Docker seccomp security profiles](https://docs.docker.com/engine/security/seccomp/)
- **Learn it in:** [3.06 — AppArmor and seccomp](../level-3-cks/3.06-apparmor-and-seccomp.md)

### p.24 — `aescbc` presented as the way to encrypt Secrets · *outdated*

- **The guide said:** "placing aescbc first and identity: {} second allows seamless migration ... after which every Secret in etcd is stored as AES-CBC ciphertext." `aescbc` is the only provider the guide ever shows.
- **Correct now:** the sentence itself is accurate, and `aescbc` is still worth learning, because CKS tasks and the official walkthrough use it. But the Kubernetes docs rate `aescbc` as **Weak** and do not recommend it: CBC is open to padding-oracle attacks, and the key sits in a file on the control-plane host. `aesgcm` is not recommended either, unless keys are rotated automatically. For production, use the **KMS v2** provider (stable since v1.29), where AES-GCM data keys are wrapped by a key held in an external KMS. `secretbox` is rated Strong and is the better local-key option. After every Secret has been rewritten (`kubectl get secrets -A -o json | kubectl replace -f -`), remove `identity` from the list and restart each kube-apiserver, so plaintext can no longer be read.
- **Why:** a security guide that shows only the weakest encrypting provider, with no caveat, teaches it as the default choice.
- **Official source:** [Encrypting confidential data at rest](https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/)
- **Learn it in:** [3.09 — Secrets encryption at rest](../level-3-cks/3.09-secrets-encryption-at-rest.md)

### p.24 — Pod Security Admission is not "purely" namespace labels · *wrong fact*

- **The guide said:** "Pod Security Admission is a built-in admission controller configured purely through namespace labels".
- **Correct now:** each namespace sets its own levels with labels (`pod-security.kubernetes.io/<mode>=<level>`, plus an optional `<mode>-version` label; mode is `enforce`, `audit` or `warn`). **Cluster-wide** defaults (used when a namespace has no labels) and **exemptions** (by username, runtimeClass or namespace) live in an `AdmissionConfiguration` file with a plugin named `PodSecurity`, whose configuration is a `PodSecurityConfiguration` (`pod-security.admission.config.k8s.io/v1`). That file is passed to kube-apiserver with `--admission-control-config-file`. PSA was on by default as beta from v1.23 and became stable in v1.25.
- **Why:** the configuration file is a documented, exam-relevant mechanism; "purely labels" hides it.
- **Official source:** [Enforce Pod Security Standards by configuring the built-in admission controller](https://kubernetes.io/docs/tasks/configure-pod-container/enforce-standards-admission-controller/), [Pod Security Admission](https://kubernetes.io/docs/concepts/security/pod-security-admission/)
- **Learn it in:** [3.08 — Pod Security Standards and securityContext](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)

### p.27 — nginx-unprivileged with a read-only root filesystem · *breaks lab*

- **The guide said:** Solved Lab 8 Step 4 runs `nginxinc/nginx-unprivileged:1.26` with `readOnlyRootFilesystem: true` and writable emptyDirs only at `/var/cache/nginx` and `/var/run`.
- **Correct now:** this image writes its PID file (`/tmp/nginx.pid`) and all its temp directories (`/tmp/*_temp`) to **`/tmp`**, so `/tmp` must be the writable volume:

  ```yaml
  # Pod spec (excerpt)
  containers:
    - name: app
      image: nginx/nginx-unprivileged:1.30   # the image moved from nginxinc/ to nginx/; 1.26 is frozen
      securityContext:
        readOnlyRootFilesystem: true
      volumeMounts:
        - name: tmp
          mountPath: /tmp                    # PID file and temp dirs live here in this image
  volumes:
    - name: tmp
      emptyDir: {}
  ```

  The `/var/cache/nginx` and `/var/run` mounts are what the **official** `nginx` image needs; for nginx-unprivileged they are harmless but not enough. Remember that this image listens on port **8080** and runs as UID 101.
- **Why:** with `/tmp` read-only, nginx exits at startup with a `Read-only file system` error and the Pod goes into CrashLoopBackOff instead of the expected `1/1 Running`. The guide's own Capstone 3 (p.37) mounts `/tmp` correctly, so the two labs contradict each other.
- **Official source:** [nginx-unprivileged image (README and Dockerfile)](https://github.com/nginx/docker-nginx-unprivileged), [Configure a security context](https://kubernetes.io/docs/tasks/configure-pod-container/security-context/)
- **Learn it in:** [3.08 — Pod Security Standards and securityContext](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)

### p.28 — Trivy is used but never installed · *breaks lab*

- **The guide said:** `trivy image --severity HIGH,CRITICAL --ignore-unfixed nginx:1.25`, with no install step.
- **Correct now:** install Trivy from the official apt repository (or a pinned release), check the version, and download the vulnerability database once before the first scan:

  ```bash
  # on your computer or a lab VM (Debian/Ubuntu)
  wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null
  echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | sudo tee /etc/apt/sources.list.d/trivy.list
  sudo apt-get update && sudo apt-get install -y trivy
  trivy --version                      # must NOT be 0.69.4
  trivy image --download-db-only       # first run: downloads the DB (needs internet, takes a while)
  trivy image --severity HIGH,CRITICAL --ignore-unfixed nginx:1.30
  ```

- **Why:** in March 2026 Trivy itself was the victim of a supply-chain attack (CVE-2026-33634 / GHSA-69fq-xp46-6x23). Release v0.69.4 (GitHub, deb, rpm and images) was malicious, and so were the Docker Hub tags 0.69.5 and 0.69.6. A supply-chain chapter must not have you install a scanner blindly; never use an unpinned `curl ... | sh` install. If one of those versions ever ran on your machine or in CI, rotate every secret it could reach. In the real CKS exam Trivy is already installed.
- **Official source:** [Trivy security advisory GHSA-69fq-xp46-6x23](https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23), [Trivy installation](https://github.com/aquasecurity/trivy/blob/main/docs/getting-started/installation.md)
- **Learn it in:** [3.12 — Image scanning, SBOM and signing](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)

### p.29 — The hardened Dockerfile uses old base images and is never built · *outdated / missing step*

- **The guide said:** `FROM golang:1.23-alpine AS builder` ... `FROM gcr.io/distroless/static-debian12:nonroot`, and the lab ends right after writing the file.
- **Correct now:**
  - Use a supported Go release. Go supports each release until two newer ones are out, so on 2026-11-28 that means 1.27 or 1.26. The course uses `golang:1.27-alpine`.
  - Use `gcr.io/distroless/static-debian13:nonroot` (UID 65532). The debian12 images are deprecated and no longer built.
  - Build, check and rescan the result, on a machine with Docker or Podman (kubeadm nodes have only containerd, which cannot build images):

  ```bash
  # on your computer
  docker build --platform linux/amd64 -f Dockerfile.hardened -t api-server:hardened .
  docker image inspect api-server:hardened --format '{{.Config.User}}'   # expect 65532:65532
  docker run --rm --entrypoint sh api-server:hardened || echo 'no shell - as intended'
  trivy image --severity HIGH,CRITICAL api-server:hardened
  ```

- **Why:** Go 1.23 has had no security fixes since August 2025. Trivy reads the Go version embedded in the binary, so the "hardened" image would fail its own scan. The official `golang` image also sets `GOTOOLCHAIN=local`, so a `go.mod` that asks for Go 1.24 or newer does not build on 1.23 at all.
- **Official source:** [Go release history and support policy](https://go.dev/doc/devel/release), [distroless](https://github.com/GoogleContainerTools/distroless)
- **Learn it in:** [3.11 — Minimal images and Dockerfile hardening](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)

### p.30 — ImagePolicyWebhook files never created · *breaks lab*

- **The guide said:** `cat <<EOF | sudo tee /etc/kubernetes/epconfig/admission_config.yaml` with `kubeConfigFile: /etc/kubernetes/epconfig/webhook_kubeconfig.yaml`, and the comment "Ensure /etc/kubernetes/epconfig is mounted as a readOnly hostPath volume."
- **Correct now:**
  1. Create the directory first (`sudo mkdir -p /etc/kubernetes/epconfig`) and back up `kube-apiserver.yaml` to `/tmp/`.
  2. Make sure the webhook kubeconfig **and every file it references** (CA certificate, client certificate and key) exist, and that the backend URL is reachable over HTTPS. In the CKS exam these files are usually provided; check with `ls /etc/kubernetes/epconfig`.
  3. Add `ImagePolicyWebhook` to the **existing** `--enable-admission-plugins` list (do not add a second copy of the flag), set `--admission-control-config-file=/etc/kubernetes/epconfig/admission_config.yaml`, and add the volume and volumeMount for real (hostPath `/etc/kubernetes/epconfig`, `readOnly: true`).
  4. Wait for kube-apiserver to come back, then test with a Pod. Keep the backup ready as your rollback.
- **Why:** if the kubeconfig file is missing, the plugin cannot initialize and **kube-apiserver does not start**. If the backend is unreachable, `defaultAllow: false` (fail-closed) rejects **every** new Pod in every namespace, including kube-system (CoreDNS, DaemonSet replacements). Running Pods are not affected.
- **Official source:** [Admission controllers — ImagePolicyWebhook](https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/#imagepolicywebhook)
- **Learn it in:** [3.13 — Admission control and policy](../level-3-cks/3.13-admission-control-and-policy.md)

### p.31 — Audit rule without `verbs` · *wrong fact*

- **The guide said:** the rule for Pod and ConfigMap **mutations** in namespace `prod` has `level: RequestResponse` and no `verbs` list.
- **Correct now:**

  ```yaml
  - level: RequestResponse
    namespaces: ["prod"]
    verbs: ["create", "update", "patch", "delete", "deletecollection"]   # mutations only
    resources:
      - group: ""
        resources: ["pods", "configmaps"]
  ```

  Reads (`get`, `list`, `watch`) then fall through to the final `Metadata` catch-all, as the scenario asks. Add `"pods/*"` if you also want writes to Pod subresources (such as `pods/exec`) at that level.
- **Why:** an empty `verbs` list means **every** verb. Because the first matching rule wins, every read of those Pods and ConfigMaps is logged with full response bodies, which floods the log and does not match the task.
- **Official source:** [Audit policy reference (`audit.k8s.io/v1`)](https://kubernetes.io/docs/reference/config-api/apiserver-audit.v1/), [Auditing](https://kubernetes.io/docs/tasks/debug/debug-cluster/audit/)
- **Learn it in:** [3.15 — Audit logging](../level-3-cks/3.15-audit-logging.md)

### p.33 — The Falco lab cannot work as printed · *breaks lab*

- **The guide said:** "On the worker node where Falco runs, write the custom rule", then `sudo falco --validate /etc/falco/falco_rules.local.yaml`, `sudo systemctl restart falco` and `sudo journalctl -u falco -f | grep ALERT_SHADOW`. The rule's `output:` text is printed at column 0.
- **Correct now:**
  - **Install Falco** on every worker (lab only; the exam provides it), with the modern eBPF driver. Its systemd unit is `falco-modern-bpf.service`; `falco.service` is only an alias created when that unit is enabled.
  - **Indent** the output string under `output: >`, otherwise the rules file is invalid YAML.
  - **Validate together with the default rules**, because the macros `open_read` and `container` are defined there:

    ```bash
    # on the worker that runs the Pod
    sudo falco -V /etc/falco/falco_rules.yaml -V /etc/falco/falco_rules.local.yaml
    sudo systemctl restart falco-modern-bpf
    sudo journalctl -u falco-modern-bpf -f | grep ALERT_SHADOW
    ```

  - **Create the test workload and trigger the rule** (the guide does neither): create namespace `prod` and Deployment `rogue-app`, find the node its Pod runs on with `k get pod -o wide`, start watching the journal on that node, then run `k exec -n prod deploy/rogue-app -- cat /etc/shadow`.
  - Back up `/etc/falco/falco_rules.local.yaml` before `tee` overwrites it.
- **Why:** with no Falco, no workload and no trigger, the "solved" alert can never appear. Validating the local file alone fails with `Undefined macro 'open_read' used in filter`.
- **Official source:** [Falco — install from packages](https://falco.org/docs/setup/packages/), [Falco CLI options (source)](https://github.com/falcosecurity/falco/blob/master/userspace/falco/app/options.cpp)
- **Learn it in:** [3.14 — Runtime security with Falco](../level-3-cks/3.14-runtime-security-with-falco.md)

### p.33 — `Controlled By` shows the ReplicaSet, not the Deployment · *minor*

- **The guide said:** `k describe pod rogue-app-7b9d4f6c8-x2k9p -n prod | grep "Controlled By"`, then scales `deploy rogue-app`, as if the first command had named the Deployment.
- **Correct now:** a Deployment's Pod is controlled by its **ReplicaSet**; follow one more hop:

  ```bash
  # on controlplane (or wherever kubectl is configured)
  k describe pod rogue-app-7b9d4f6c8-x2k9p -n prod | grep "Controlled By"   # ReplicaSet/rogue-app-7b9d4f6c8
  k describe rs rogue-app-7b9d4f6c8 -n prod | grep "Controlled By"          # Deployment/rogue-app
  ```

- **Why:** the guide's step only works because of the naming convention (Deployment name + hash). When names do not follow that pattern, the guess is wrong.
- **Official source:** [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/), [Owners and dependents](https://kubernetes.io/docs/concepts/overview/working-with-objects/owners-dependents/)
- **Learn it in:** [1.05 — Deployments and rollouts](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [3.14 — Runtime security with Falco](../level-3-cks/3.14-runtime-security-with-falco.md)

### p.33 — Exposing nginx on the wrong target port · *minor*

- **The guide said:** the command matrix creates `k create deploy app --image=nginx:1.26 --replicas=3`, then `k expose deploy app --port=80 --target-port=8080 --type=NodePort`.
- **Correct now:** `k expose deploy app --port=80 --target-port=80 --type=NodePort` (or omit `--target-port`, which defaults to `--port`).
- **Why:** nginx listens on port 80. With `--target-port=8080` the Service gets endpoints, but every connection is refused.
- **Official source:** [kubectl expose](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_expose/)
- **Learn it in:** [2.00 — CKA exam and shell setup](../level-2-cka/2.00-cka-exam-and-shell-setup.md)

### p.34 — `k top` without metrics-server · *missing step*

- **The guide said:** `k top pods -A --sort-by=cpu`.
- **Correct now:** the command is right, but it needs the Metrics API. Check with `k get apiservice v1beta1.metrics.k8s.io` (AVAILABLE must be `True`); if it is missing, install metrics-server as described for p.10.
- **Why:** kubeadm does not install metrics-server, so on your own cluster the command fails with `error: Metrics API not available`. Exam clusters normally have it.
- **Official source:** [Resource metrics pipeline](https://kubernetes.io/docs/tasks/debug/debug-cluster/resource-metrics-pipeline/), [metrics-server](https://github.com/kubernetes-sigs/metrics-server)
- **Learn it in:** [2.00 — CKA exam and shell setup](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [2.09 — Autoscaling and Solved Lab 2](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)

### p.35 — Capstone 1: worker upgrade without the repo switch · *breaks lab*

- **The guide said:** `ssh worker-1`, then `sudo apt-mark unhold kubeadm` and `sudo apt-get install -y kubeadm=1.32.0-1.1`.
- **Correct now:** each node has its own `/etc/apt/sources.list.d/kubernetes.list`, so switch it on the worker too, then upgrade with `kubeadm upgrade node`:

  ```bash
  # on worker-1 (the course's hop is 1.36 -> 1.37)
  sudo sed -i 's|/v1.36/|/v1.37/|' /etc/apt/sources.list.d/kubernetes.list
  sudo apt-get update
  sudo apt-mark unhold kubeadm && sudo apt-get install -y kubeadm='1.37.x-*' && sudo apt-mark hold kubeadm
  sudo kubeadm upgrade node
  ```

  Then drain the worker from the control plane, upgrade kubelet and kubectl, restart the kubelet and uncordon, as in the p.4 entry.
- **Why:** switching the repo on the control plane does nothing for the worker, so the worker cannot find the new packages.
- **Official source:** [Upgrading Linux nodes](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/upgrading-linux-nodes/), [Changing the Kubernetes package repository](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/change-package-repository/)
- **Learn it in:** [2.04 — Cluster upgrades and node maintenance](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)

### p.35 — Capstone 1: required anti-affinity stalls the rollout · *breaks lab*

- **The guide said:** patch Deployment `checkout` (2 replicas) with required `podAntiAffinity` on `kubernetes.io/hostname`, then `k rollout status deploy/checkout`.
- **Correct now:** you need at least **two schedulable workers**, and a rollout strategy that removes an old Pod before adding a new one:

  ```yaml
  # checkout-patch.yaml
  spec:
    strategy:
      type: RollingUpdate
      rollingUpdate:
        maxSurge: 0          # do not create an extra Pod first...
        maxUnavailable: 1    # ...remove one old Pod, then schedule its replacement
    template:
      spec:
        affinity:
          podAntiAffinity:
            requiredDuringSchedulingIgnoredDuringExecution:
              - labelSelector:
                  matchLabels:
                    app: checkout
                topologyKey: kubernetes.io/hostname
  ```

- **Why:** with 2 replicas the defaults are `maxSurge=1` and `maxUnavailable=0`, so a third Pod must start first. Under required anti-affinity it needs a node with no `app=checkout` Pod, and with two workers there is none: it stays Pending and the rollout fails after `progressDeadlineSeconds` (600 s by default). On the guide's suggested two-machine lab, even the two final replicas cannot both be placed.
- **Official source:** [Deployments — rolling update](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#rolling-update-deployment), [Assigning Pods to nodes — inter-pod affinity](https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/#inter-pod-affinity-and-anti-affinity)
- **Learn it in:** [2.08 — Scheduling](../level-2-cka/2.08-scheduling.md), [2.04 — Cluster upgrades and node maintenance](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md), [1.05 — Deployments and rollouts](../level-1-fundamentals/1.05-deployments-and-rollouts.md)

### p.36 — Capstone 2: `k get endpoints` · *outdated*

- **The guide said:** `k get endpoints billing-svc -n billing`.
- **Correct now:** `k get endpointslices -n billing -l kubernetes.io/service-name=billing-svc -o wide`. The old command still runs but prints the v1.33+ deprecation warning (see the p.17 entry).
- **Why:** same reason as p.17: Endpoints is deprecated, EndpointSlice is the current API.
- **Official source:** [Continuing the transition from Endpoints to EndpointSlices](https://kubernetes.io/blog/2025/04/24/endpoints-deprecation/)
- **Learn it in:** [2.12 — Network policies](../level-2-cka/2.12-network-policies.md), [2.16 — CKA mock exam](../level-2-cka/2.16-cka-mock-exam.md), [3.16 — CKS mock exam](../level-3-cks/3.16-cks-mock-exam.md)

### p.37 — Capstone 3: "export" that exports nothing · *wrong fact*

- **The guide said:** "# 1. Export current Deployment and rewrite hardened spec", followed by a brand-new Deployment typed in a heredoc and piped to `k apply`, with the image swapped for `nginxinc/nginx-unprivileged:1.26`.
- **Correct now:** really export the live object, back it up, and harden it in place:

  ```bash
  # on your computer (or the exam's task host)
  k get deploy legacy-api -n core -o yaml > legacy-api.yaml
  cp legacy-api.yaml /tmp/legacy-api.bak.yaml
  # edit legacy-api.yaml - keep spec.selector, labels, container names and image; add the
  # pod/container securityContext, drop NET_ADMIN, mount an emptyDir at /tmp,
  # set automountServiceAccountToken: false, remove hostNetwork/hostPID/hostPath if present
  k replace -f legacy-api.yaml
  k rollout status deploy/legacy-api -n core
  ```

- **Why:** a Deployment's `spec.selector` is immutable, so applying a different selector fails. If the live container has another name, the old root container with `NET_ADMIN` can survive next to the new one. And replacing the application's image with an unrelated one is not "hardening" the workload. If the existing image cannot run as a non-root user with a read-only root filesystem, use a non-root build of the **same** application.
- **Official source:** [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/), [Deployments — label selector updates](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#label-selector-updates)
- **Learn it in:** [3.08 — Pod Security Standards and securityContext](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md), [3.16 — CKS mock exam](../level-3-cks/3.16-cks-mock-exam.md)

### p.38 — Capstone 4: the encryption check prints the key name · *wrong fact*

- **The guide said:** `etcdctl get /registry/secrets/default/verify-enc ... | strings | head -n 1`, expecting the prefix `k8s:enc:aescbc:v1:key1:`.
- **Correct now:** ask etcdctl for the value only:

  ```bash
  # on controlplane
  sudo ETCDCTL_API=3 etcdctl get /registry/secrets/default/verify-enc --print-value-only \
    --cacert=/etc/kubernetes/pki/etcd/ca.crt \
    --cert=/etc/kubernetes/pki/etcd/server.crt \
    --key=/etc/kubernetes/pki/etcd/server.key | head -c 23; echo
  ```

  ```text
  k8s:enc:aescbc:v1:key1:
  ```

  `hexdump -C | head` on the full output works too, as the guide does elsewhere.
- **Why:** `etcdctl get` prints the key on the first line and the value on the second, so `head -n 1` always shows `/registry/secrets/default/verify-enc`. The original is also missing a `\` after the `etcdctl` line.
- **Official source:** [Encrypting confidential data at rest — verifying](https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/)
- **Learn it in:** [3.09 — Secrets encryption at rest](../level-3-cks/3.09-secrets-encryption-at-rest.md), [3.16 — CKS mock exam](../level-3-cks/3.16-cks-mock-exam.md)

## Checked and found correct

Some passages looked suspicious but turned out to be right after checking. They are **not** errors, and the course teaches them as the guide does (sometimes with extra explanation):

- **p.3** — the kube-scheduler description (filtering, scoring, writing a Binding).
- **p.7** — Lab 2's two-container logging Pod. Native sidecars exist, but the lab's pattern still works.
- **p.13** — the HTTPRoute `parentRefs` with no namespace, and applying the route to an existing Gateway `prod-gw`: the scenario says the Gateway is already there, as on the exam.
- **p.16** — `k logs reader-pod` expecting `CKA-PERSISTENCE-OK` (once the PV is pinned to a node, see p.15–16).
- **p.18** — fixing the wrong API server port (6444 → 6443) in `kubelet.conf`.
- **p.19** — `kube-bench run --targets master|etcd|node` is valid syntax. On Kubernetes 1.35 and newer, also pass `--benchmark cis-1.12` (see [Security tooling](#security-tooling)).
- **p.20** — the statement that Pods mount the namespace's `default` ServiceAccount token by default, and the Lab 6 scenario's premise.
- **p.21** — the kubelet hardening step (anonymous off, webhook authn/authz, `readOnlyPort: 0`).
- **p.23** — the `gvisor` RuntimeClass with `handler: runsc`.
- **p.24** — the AppArmor `touch /tmp/exploit` → `Permission denied` check.
- **p.25** — generating the encryption key with `head -c 32 /dev/urandom | base64`.
- **p.29** — the image-scanning loop's logic (only its line breaks are a problem).
- **p.34** — `k delete pod <name> -n <ns> $now`, where `$now` is `--force --grace-period=0`.
- **p.36** — Capstone 2's NetworkPolicy `podSelector`, given the namespace label the task states.

## Updates since the PDF

Kubernetes ships three minor releases a year, and the tools around it move just as fast. This section lists what changed between the guide's era and Kubernetes v1.37 that you need to know as a learner, whether or not the guide mentions it. Each item says what changed, what to do now, where the official source is, and which module teaches it.

> **Tip:** when you read any older tutorial, blog post or exam "dump", run it against this list. Most broken commands you will meet trace back to one of these changes.

### Cluster installation and upgrades

- **pkgs.k8s.io has one repository per minor version.** The legacy `apt.kubernetes.io` / `yum.kubernetes.io` repositories were frozen on 2023-09-13. Today you add `https://pkgs.k8s.io/core:/stable:/v1.37/deb/`, and for every **minor** upgrade you edit `/etc/apt/sources.list.d/kubernetes.list` to the next minor before `apt-cache madison`. Package versions look like `1.37.3-1.1`; use the docs' wildcard form `kubeadm='1.37.x-*'`.
  Source: [Changing the Kubernetes package repository](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/change-package-repository/) · Learn it in: [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)
- **containerd 2.x with config version 3.** Kubernetes v1.35 was the last release to support containerd 1.x. containerd 2.x uses `version = 3` and a new plugin path: `SystemdCgroup = true` goes under `[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runc.options]`. Old snippets with `[plugins."io.containerd.grpc.v1.cri"...]` belong to containerd 1.x (or version 2 config files). Ubuntu 24.04's own package is containerd 2.2.1, a branch that reached end-of-life on 2026-11-06, so the course installs Docker's `containerd.io` 2.4.x package instead, and checks that `cri` is not listed in `disabled_plugins`.
  Source: [Container runtimes](https://kubernetes.io/docs/setup/production-environment/container-runtimes/), [containerd releases and support matrix](https://github.com/containerd/containerd/blob/main/RELEASES.md) · Learn it in: [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **Do not hand-set the kubelet's cgroup driver.** Since v1.34 the kubelet detects the driver from a runtime that supports it (containerd 2.0+), and the `cgroupDriver` field is deprecated. The v1.38 plans go further: the field will be rejected unless a legacy gate is set.
  Source: [Kubernetes v1.34 release blog](https://kubernetes.io/blog/2025/08/27/kubernetes-v1-34-release/) · Learn it in: [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **Only `net.ipv4.ip_forward = 1` is an official prerequisite.** The `modprobe overlay br_netfilter` and `net.bridge.bridge-nf-call-iptables` block from older guides is no longer in the official doc; some CNIs or legacy guides still want it.
  Source: [Container runtimes — network configuration](https://kubernetes.io/docs/setup/production-environment/container-runtimes/) · Learn it in: [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **cgroup v1 nodes are refused.** Since v1.35 the kubelet's `failCgroupV1` defaults to `true`, so it will not start on cgroup v1 hosts (for example CentOS 7). Ubuntu 24.04 uses cgroup v2.
  Source: [Kubernetes v1.35 release blog](https://kubernetes.io/blog/2025/12/17/kubernetes-v1-35-release/) · Learn it in: [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)
- **etcd backups: `etcdctl` saves, `etcdutl` inspects and restores.** etcd v3.6.0 (May 2025) **removed** `etcdctl snapshot status` and `etcdctl snapshot restore`, and kubeadm 1.37 deploys etcd 3.7. Use `etcdctl snapshot save` (an online operation against the running server), then `etcdutl --write-out=table snapshot status` and `etcdutl --data-dir <new-dir> snapshot restore`. Some kubernetes.io pages still say these commands are only "slated for removal", which is out of date. On the exam, use whichever binary is provided, but expect `etcdutl`.
  Source: [etcd v3.6 changelog](https://github.com/etcd-io/etcd/blob/main/CHANGELOG/CHANGELOG-3.6.md), [Operating etcd clusters for Kubernetes](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/) · Learn it in: [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)

### Networking

- **ingress-nginx is retired; Gateway API is the way forward.** The community `kubernetes/ingress-nginx` controller had its final releases on 2026-03-19 and its repository is archived. Existing installs keep running, but get no fixes. The **Ingress API** is GA and frozen, **not** deprecated. Gateway API (latest v1.7.0) is installed as CRDs plus a controller; the course uses Envoy Gateway, and `ingress2gateway` helps migrate (review its output by hand: annotations are not copied). Do not confuse the retired controller with the actively maintained NGINX Gateway Fabric or F5's own NGINX Ingress Controller.
  Source: [Ingress NGINX retirement](https://kubernetes.io/blog/2025/11/11/ingress-nginx-retirement/), [Gateway API](https://gateway-api.sigs.k8s.io/guides/) · Learn it in: [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md), [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)
- **EndpointSlice replaces Endpoints.** v1 Endpoints has been deprecated since v1.33 and `kubectl get endpoints` prints a warning. Use `kubectl get endpointslice -l kubernetes.io/service-name=<svc>`.
  Source: [Endpoints deprecation blog](https://kubernetes.io/blog/2025/04/24/endpoints-deprecation/) · Learn it in: [1.06](../level-1-fundamentals/1.06-services-and-dns.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **kube-proxy: nftables GA, ipvs deprecated.** iptables is still the default mode; nftables is GA since v1.33; ipvs is deprecated since v1.35, disabled by default from v1.40 and removed in v1.43.
  Source: [Virtual IPs and service proxies](https://kubernetes.io/docs/reference/networking/virtual-ips/) · Learn it in: [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Service `.spec.externalIPs` is deprecated** (warnings since v1.36, removal planned for v1.43) because of CVE-2020-8554.
  Source: [Kubernetes v1.36 release blog](https://kubernetes.io/blog/2026/04/22/kubernetes-v1-36-release/) · Learn it in: [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md), [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **kind enforces NetworkPolicy out of the box** since kind v0.24.0 (its default CNI, kindnet, uses kube-network-policies). You do not need Calico on kind for policy labs. Plain Flannel, on the other hand, ignores NetworkPolicy.
  Source: [kind v0.24.0 release notes](https://github.com/kubernetes-sigs/kind/releases/tag/v0.24.0), [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/) · Learn it in: [0.05](../level-0-foundations/0.05-lab-setup.md), [2.12](../level-2-cka/2.12-network-policies.md)

### Workloads and kubectl

- **`kubectl autoscale --cpu=65%`.** `--cpu-percent` is deprecated since kubectl v1.34; the new `--cpu` and `--memory` flags take a percentage or a quantity. HPA YAML uses `autoscaling/v2`.
  Source: [kubectl autoscale](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_autoscale/) · Learn it in: [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **Native sidecar containers are GA** since v1.33: an init container with `restartPolicy: Always` starts before the app and keeps running beside it. Material that calls this alpha or beta is stale.
  Source: [Sidecar containers](https://kubernetes.io/docs/concepts/workloads/pods/sidecar-containers/) · Learn it in: [1.03](../level-1-fundamentals/1.03-pods.md), [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **In-place Pod resize is GA** since v1.35: change a running container's CPU and memory with `kubectl patch pod <p> --subresource resize --patch '...'` (kubectl v1.32 or newer).
  Source: [Resize CPU and memory resources assigned to containers](https://kubernetes.io/docs/tasks/configure-pod-container/resize-container-resources/) · Learn it in: [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md), [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **The `gitRepo` volume is gone.** Disabled by default in v1.33 and permanently disabled in v1.36. Use an init container (for example git-sync) that clones into an `emptyDir`.
  Source: [Kubernetes v1.36 release blog](https://kubernetes.io/blog/2026/04/22/kubernetes-v1-36-release/) · Learn it in: [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)
- **Static Pods may not reference Secrets or ConfigMaps.** Since v1.37 such manifests are rejected, and the opt-out gate is removed.
  Source: [Kubernetes v1.37 release blog](https://kubernetes.io/blog/2026/08/26/kubernetes-v1-37-release/) · Learn it in: [1.03](../level-1-fundamentals/1.03-pods.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **`kubectl run -f/--filename` is deprecated** in v1.37. Use `kubectl apply -f` or `kubectl create -f` for files; `kubectl run` is for quick single Pods.
  Source: [Kubernetes v1.37 release blog](https://kubernetes.io/blog/2026/08/26/kubernetes-v1-37-release/) · Learn it in: [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)

### Security tooling

- **KMS v2 is the recommended encryption-at-rest provider** (stable since v1.29; KMS v1 deprecated since v1.28). `aescbc` and `aesgcm` are "not recommended" by the docs but still appear in official how-tos and exam tasks, so learn their syntax with that caveat. `secretbox` is the better local-key option for labs.
  Source: [Encrypting confidential data at rest](https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/) · Learn it in: [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **ValidatingAdmissionPolicy is GA** since v1.30 (`admissionregistration.k8s.io/v1`). It runs CEL rules inside the API server, with no webhook to deploy, and is the modern built-in way to say "deny images tagged `:latest`" or "only allow our registry". ImagePolicyWebhook (`imagepolicy.k8s.io/v1alpha1`) still exists and is still exam-relevant, but treat it as legacy. MutatingAdmissionPolicy went stable in v1.36.
  Source: [Validating Admission Policy](https://kubernetes.io/docs/reference/access-authn-authz/validating-admission-policy/), [Kubernetes v1.36 release blog](https://kubernetes.io/blog/2026/04/22/kubernetes-v1-36-release/) · Learn it in: [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **Kyverno 1.20 removed the legacy `ClusterPolicy`/`Policy` (`kyverno.io/v1`) engine.** Current policies are CEL-based `ValidatingPolicy` and friends under `policies.kyverno.io/v1`. Old examples need rewriting, or a Kyverno version pin of 1.19 or older.
  Source: [Kyverno — migrating to CEL policies](https://kyverno.io/docs/guides/migration-to-cel/) · Learn it in: [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **Anonymous auth is configurable per endpoint** (stable since v1.34) through `AuthenticationConfiguration`, which is the safe way to satisfy the CIS check on kubeadm (see the p.19–20 entry).
  Source: [Authenticating — anonymous requests](https://kubernetes.io/docs/reference/access-authn-authz/authentication/#anonymous-requests) · Learn it in: [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **AppArmor uses a securityContext field.** `securityContext.appArmorProfile` arrived in v1.30 (with the AppArmor feature gates stable from v1.31). The old annotation `container.apparmor.security.beta.kubernetes.io/<container>` is deprecated; do not use it as the main method.
  Source: [Restrict a container's access to resources with AppArmor](https://kubernetes.io/docs/tutorials/security/apparmor/) · Learn it in: [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **Falco 0.44 removed the legacy eBPF probe**, the gVisor engine and gRPC output. The default driver is `modern_ebpf` (`kmod` is the other choice), the service is `falco-modern-bpf.service`, and custom rules go in `/etc/falco/falco_rules.local.yaml` or `/etc/falco/rules.d/`. Falco 0.43.0 also rotated the package signing key (new fingerprint `478B2FBBC75F4237B731DA4365106822B35B1B1F`), so old key-import steps must be refreshed.
  Source: [Falco changelog](https://github.com/falcosecurity/falco/blob/master/CHANGELOG.md), [Falco packages](https://falco.org/docs/setup/packages/) · Learn it in: [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **Trivy: pin versions and use the current syntax.** After the March 2026 supply-chain incident (see the p.28 entry), never install it with an unpinned `curl ... | sh`, and pin `aquasecurity/trivy-action` to a full commit SHA in CI. `trivy k8s cluster` and `trivy k8s all` are gone; the optional positional argument is now a kubeconfig context, as in `trivy k8s --report summary`.
  Source: [GHSA-69fq-xp46-6x23](https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23), [Trivy Kubernetes target](https://trivy.dev/latest/docs/target/kubernetes/) · Learn it in: [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **kube-bench needs `--benchmark cis-1.12` on Kubernetes 1.35+.** kube-bench v0.16.0 maps versions only up to 1.34, so on a 1.37 cluster pass the benchmark explicitly.
  Source: [kube-bench config mapping](https://github.com/aquasecurity/kube-bench/blob/main/cfg/config.yaml), [kube-bench flags](https://github.com/aquasecurity/kube-bench/blob/main/docs/flags-and-commands.md) · Learn it in: [3.01](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md)
- **cosign v3** defaults to the Sigstore bundle format; signing or verifying a blob needs `--bundle`, and keyless verification always needs `--certificate-identity` and `--certificate-oidc-issuer`. Blog posts with `COSIGN_EXPERIMENTAL=1` are from the v1/v2 era.
  Source: [cosign changelog](https://github.com/sigstore/cosign/blob/main/CHANGELOG.md), [Sigstore — verifying signatures](https://docs.sigstore.dev/cosign/verifying/verify/) · Learn it in: [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **gVisor moved to `github.com/gvisor/gvisor`** and needs containerd 2.0+ with a `version = 3` config (plugin ID `io.containerd.cri.v1.runtime`). Releases now ship as a tarball that includes a `gvisor-bin/` directory.
  Source: [gVisor containerd quick start](https://github.com/gvisor/gvisor/blob/master/g3doc/user_guide/containerd/quick_start.md) · Learn it in: [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)
- **Kubesec is low-activity; KubeLinter is its partner in the curriculum.** Both are named in the CKS v1.37 curriculum for static analysis, so learn both. Use the Kubesec v2 API (`kubesec/kubesec:v2`); v1 is deprecated.
  Source: [Kubesec](https://github.com/controlplaneio/kubesec), [KubeLinter](https://github.com/stackrox/kube-linter) · Learn it in: [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **metrics-server's `--kubelet-insecure-tls` is for labs only.** Its own FAQ says to avoid it in production. That is a useful CKS lesson: in production, get the kubelet serving certificates signed instead.
  Source: [metrics-server](https://github.com/kubernetes-sigs/metrics-server) · Learn it in: [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)

### Container images

The guide's image tags are frozen or end-of-life. The course pins these instead (never `:latest`):

| The guide used | The course uses | Why |
|---|---|---|
| `nginx:1.26` (also `1.25`, `1.27` in places) | `nginx:1.30` | The 1.26 and 1.27 tags were last pushed in 2025 and miss the 2026 nginx security fixes. Debian-based nginx images include `curl`. |
| `busybox:1.36` | `busybox:1.37` | 1.36 was dropped from the official library and is frozen. BusyBox has **no** `curl`: use `wget -qO-` and `nc -zv`. |
| `nginxinc/nginx-unprivileged:1.26` | `nginx/nginx-unprivileged:1.30` | The image moved to the `nginx/` namespace; the old one stopped receiving updates. It runs as UID 101 on port 8080 and writes to `/tmp`. |
| `gcr.io/distroless/static-debian12:nonroot` | `gcr.io/distroless/static-debian13:nonroot` | debian12 distroless images are deprecated and no longer built. UID 65532, no shell. |
| `golang:1.23-alpine` | `golang:1.27-alpine` | Go 1.23 has had no security fixes since August 2025. |

Source: [Docker official images library](https://github.com/docker-library/official-images/tree/master/library), [nginx-unprivileged](https://github.com/nginx/docker-nginx-unprivileged), [distroless](https://github.com/GoogleContainerTools/distroless), [Go releases](https://go.dev/doc/devel/release) · Learn it in: [0.03](../level-0-foundations/0.03-containers.md), [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md), [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)

### Exams

- **The exam flow changed.** Each task now tells you to `ssh` to a specific host. kubectl, the `k` alias, bash completion, `yq`, `curl`, `wget` and `man` exist only on those task hosts, not on the base machine; run `exit` to return to base after each task. If a task also shows a `kubectl config use-context` command, run that too. The remote desktop also offers the VSCodium editor (no extensions).
  Source: [CKA and CKAD tips](https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad), [CKS important instructions](https://docs.linuxfoundation.org/tc-docs/certification/important-instructions-cks) · Learn it in: [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [4.01](../level-4-beyond/4.01-exam-day-playbook.md)
- **The CKS prerequisite is a CKA you have "taken and passed"**, not an "Active CKA" as the guide's preface says. Since 2026-06-18, earning or renewing the CKS also renews a CKA you held before (the CARE program). Certifications earned on or after 2024-04-01 are valid for 2 years, not 3.
  Source: [CKA/CKAD/CKS FAQ](https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks), [CARE program](https://training.linuxfoundation.org/care-program/) · Learn it in: [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)
- **The CKA competencies changed on 2025-02-18.** The update added Helm and Kustomize, CRDs and operators, the CNI/CSI/CRI extension interfaces, workload autoscaling, Gateway API, highly available control planes and Pod admission. Question banks from before that date are incomplete.
  Source: [cncf/curriculum](https://github.com/cncf/curriculum) · Learn it in: [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **The CKS competencies changed on 2024-10-15.** Cluster Setup went from 10% to 15% and System Hardening from 15% to 10%. "Minimize use of, and access to, GUI elements" (the Dashboard) and "Setup appropriate OS level security domains" were removed, and image scanning is no longer a separate competency. Static analysis now names Kubesec and KubeLinter.
  Source: [CKS program changes](https://training.linuxfoundation.org/cks-program-changes/) · Learn it in: [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)
- **Allowed documentation.** CKA allows kubernetes.io/docs, kubernetes.io/blog, helm.sh/docs and, for CKA only, gateway-api.sigs.k8s.io, plus the links in each task's Quick Reference box. The CKS list is different and does **not** include the docs for Trivy, AppArmor, kube-bench, Kubesec, KubeLinter or gVisor, so learn their syntax by heart.
  Source: [Resources allowed during the exam](https://docs.linuxfoundation.org/tc-docs/certification/certification-resources-allowed) · Learn it in: [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)

### Lab environment

- **Play with Kubernetes is retired** (unavailable since 2026-03-01). Use [Killercoda](https://killercoda.com/) (`killercoda.com/cka`, `killercoda.com/cks`) for free browser labs.
- **kind v0.33.0** defaults to Kubernetes v1.37.0; its release notes ask you to pin the node image by `@sha256` digest in config files.
- **Multipass 1.17** (October 2026) deprecated its Hyper-V and VirtualBox drivers on Windows in favour of a new driver that also works on Windows Home. Tutorials that say you need Windows Pro or VirtualBox are out of date.

Source: [kind releases](https://github.com/kubernetes-sigs/kind/releases), [Multipass](https://canonical.com/multipass) · Learn it in: [0.05 — Lab setup](../level-0-foundations/0.05-lab-setup.md)

## Key takeaways

- The course targets **Kubernetes v1.37** and the **v1.37 CKA/CKS curricula**. Expect the exams to move to v1.38 in early 2027, and always check the Linux Foundation exam pages.
- Most of the guide's lab failures come from five things: the per-minor package repo, tools that are never installed (etcd tools, metrics-server, Trivy, Falco), files that are never created (ImagePolicyWebhook), line-wrapped commands, and single-node assumptions (hostPath, anti-affinity).
- Deprecated is not removed: `kubectl get endpoints`, `--cpu-percent` and the Ingress API still work, but learn the current form first.
- In security material, "it works" is not enough: `aescbc`, `--anonymous-auth=false` on kubeadm and unpinned scanner installs each carry a risk the guide does not mention.
- When a module shows **"Updated from the source guide:"**, the course version is the one to practise.

Back to the start: [00 — Welcome](../00-start-here/00-welcome.md)
