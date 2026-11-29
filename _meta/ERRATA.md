# ERRATA — confirmed problems in the source PDF

Never reproduce the original; use the correction (or better_correction when given).


## p.2 — Local Practice Environment Architecture [minor]

**Original:**
```text
Single-container tools such as Kind or Minikube work well for Chapters 2, 3, and 4
```
**Problem:** Kind and Minikube are not 'single-container' tools. Kind runs each node as a separate container and supports multi-node clusters (control-plane plus workers in a config file), and Minikube supports multi-node with --nodes. Calling them single-container misleads beginners about what they can practise there, such as node affinity, drains and anti-affinity.

**Correction:**
```text
Lightweight local tools such as kind (each node runs as a container, and multi-node clusters are supported) or Minikube (with --nodes=2 or more) work well for Chapters 2, 3 and 4. Use a CNI that enforces NetworkPolicy, and install Gateway API CRDs plus a controller for Lab 3.
```

**Better correction (from verifier — prefer this):**
```text
Lightweight local tools work well for Chapters 2, 3 and 4. These are kind, which runs each node as a container and supports multi-node clusters through a config file with one control-plane and one or more worker nodes, and Minikube, started with `--nodes=2` or more. Both start with a single node by default, so create at least one worker for the node-affinity exercises in Lab 2, and install metrics-server for the HPA (`minikube addons enable metrics-server`; on kind, apply the metrics-server manifest). For Lab 3 you need NetworkPolicy enforcement. kind v0.24.0 and later enforce NetworkPolicy out of the box. On Minikube, start with an enforcing CNI such as `--cni=calico`. You also need the Gateway API CRDs plus a Gateway controller.
```

_Verifier notes:_ The PDF (page 2) says the labs need "a multi-node Linux Kubernetes cluster" and then sets "Single-container tools such as Kind or Minikube" against VMs, which suggests these tools cannot give you multiple nodes. The official docs do not support that. The kind configuration docs (kind.sigs.k8s.io/docs/user/configuration) say "The node is a container created by kind" and show a config with one control-plane node and three workers, plus multiple control-plane nodes for HA. The minikube multi-node tutorial documents `minikube start --nodes 2 -p multinode-demo`, available since v1.10.1. Minikube also runs on VM drivers, so "container" does not describe it in general. A defence is possible: by default each tool creates one node, which on the docker driver is one container. That only describes the default setup, though. Calling the tools "single-container" is still wrong, and it misleads readers about Lab 2 (node affinity across nodes). The proposed correction mostly holds, but its NetworkPolicy line is too vague. kind v0.24.0 release notes say: "Out-of-the-box support for network policy via sigs.k8s.io/kube-network-policies". So kind v0.24.0 and later already enforce NetworkPolicy without a CNI swap. On minikube you have to pick an enforcing CNI yourself (for example --cni=calico). Lab 3 ("Zero-Trust NetworkPolicy Isolation & Gateway API Canary Routing") does need Gateway API CRDs plus a controller, so that part is correct. Lab 2 includes HPA, which needs metrics-server on both tools; the correction leaves this out.

## p.2 — Preface - Local Practice Environment Architecture [missing-step]

**Original:**
```text
To execute all ten hands-on labs in this book, you need access to a multi-node Linux Kubernetes cluster with root privileges on both the control plane and worker nodes. Single-container tools such as Kind or Minikube work well for Chapters 2, 3, and 4, whereas full virtual machines (using Multipass, Vagrant with KVM/VirtualBox, or two Ubuntu 22.04/24.04 cloud instances bootstrapped via kubeadm) are required ...
```
**Problem:** The book never shows how to build the cluster, yet every lab hard-codes node names (cp-node, worker-1) and `ssh worker-1`. Two nodes are not enough: Capstone 1 needs two schedulable workers. The NetworkPolicy labs need a CNI that enforces policy, and the minikube default bridge CNI and Flannel do not. A beginner following the book has no cluster that matches the commands.

**Correction:**
```text
# Lab cluster used throughout the course: 1 control plane + 2 workers (Ubuntu 24.04, 2 vCPU / 4 GB each)
# Name the hosts exactly as the labs expect:
sudo hostnamectl set-hostname cp-node    # control plane
sudo hostnamectl set-hostname worker-1   # worker 1
sudo hostnamectl set-hostname worker-2   # worker 2
# Make 'ssh worker-1' work from cp-node: add the workers to /etc/hosts and set up SSH keys.
# On ALL nodes install containerd + kubeadm/kubelet/kubectl:
#   https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/
# On cp-node:
sudo kubeadm init --pod-network-cidr=192.168.0.0/16
mkdir -p ~/.kube && sudo cp /etc/kubernetes/admin.conf ~/.kube/config && sudo chown $(id -u):$(id -g) ~/.kube/config
# CNI that ENFORCES NetworkPolicy (Flannel does not):
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/calico.yaml
# Run the 'kubeadm join ...' line printed by kubeadm init on each worker, then verify:
kubectl get nodes -o wide     # cp-node, worker-1, worker-2 all Ready
# If your node names differ (kind: kind-worker, minikube: minikube-m02), replace worker-1 in every lab command.
# minikube for Ch.2-4 only with an enforcing CNI: minikube start --nodes 3 --cni=calico
```

**Better correction (from verifier — prefer this):**
```text
# Lab cluster used throughout the course: 1 control plane + 2 workers (Ubuntu 24.04, 2 vCPU / 4 GB RAM each)
# Two workers are required: Capstone 1 uses required podAntiAffinity with 2 replicas, and the control plane is tainted NoSchedule.
# 1) BEFORE installing anything, give each host the name the labs use:
sudo hostnamectl set-hostname cp-node    # control plane
sudo hostnamectl set-hostname worker-1   # worker 1
sudo hostnamectl set-hostname worker-2   # worker 2
# Add all three names and IPs to /etc/hosts on every node, and set up SSH keys from cp-node so 'ssh worker-1' works.
# 2) On ALL nodes: disable swap, install containerd + kubeadm/kubelet/kubectl (pkgs.k8s.io), following
#    https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/
#    (For the Capstone 1 upgrade drill, install the workers one minor version below the target.)
# 3) On cp-node (choose a pod CIDR that does NOT overlap your LAN/VM network; Calico picks up the kubeadm CIDR automatically):
sudo kubeadm init --pod-network-cidr=10.244.0.0/16
mkdir -p ~/.kube && sudo cp /etc/kubernetes/admin.conf ~/.kube/config && sudo chown $(id -u):$(id -g) ~/.kube/config
# 4) Install a CNI that ENFORCES NetworkPolicy (Flannel alone does not):
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/calico.yaml
# 5) Run the 'sudo kubeadm join ...' command printed by kubeadm init on worker-1 and worker-2, then verify:
kubectl get nodes -o wide     # cp-node, worker-1, worker-2 all Ready
# If your node names differ (kind: kind-worker, kind-worker2; minikube: minikube-m02, minikube-m03), substitute them in every lab command.
# minikube is fine for Ch. 2-4 only, and only with an enforcing CNI (its default CNI, kindnet, ignores NetworkPolicy):
#   minikube start --nodes 3 --cni=calico
```

_Verifier notes:_ I checked this against the book text I extracted, and the claim holds. Page 2 ("Local Practice Environment Architecture") only says to use "Multipass, Vagrant ... or two Ubuntu 22.04/24.04 cloud instances bootstrapped via kubeadm". A search of the whole book finds no `kubeadm init`, `kubeadm join`, `hostnamectl` or /etc/hosts step anywhere, so the book never shows how to build the cluster. The labs still hard-code the node names: `k drain cp-node` (around line 130), `k label node worker-1` (line 304), `ssh worker-1` in the kubelet break-fix lab (line 743), the kubelet-hardening lab (line 880) and the AppArmor lab (line 970, `nodeName: worker-1`), and Capstone 1 (lines 1529-1545).

Two machines are not enough. Capstone 1 makes Deployment `checkout` (2 replicas) use required podAntiAffinity with `topologyKey: kubernetes.io/hostname`. On a 1 control plane + 1 worker kubeadm cluster, the control plane carries the NoSchedule taint, so there is only one schedulable node and the second replica stays Pending. You need two schedulable workers.

The book's own section 3.3 says Flannel alone does not enforce NetworkPolicies. The minikube NetworkPolicy docs (minikube.sigs.k8s.io/docs/handbook/network_policy) say the default CNI, Kindnet, does not support NetworkPolicy, and recommend `minikube start --cni calico`. So the claim is right that a beginner has no cluster that matches the commands. One detail is off: the claim calls minikube's default CNI "bridge", but the docs name Kindnet. Neither one enforces policy, so this does not change the verdict.

The proposed correction is mostly right:
- The Calico v3.33.1 calico.yaml URL returns HTTP 200.
- minikube `--nodes 3 --cni=calico` is valid.
- The kind and minikube node names are right (kind-worker; minikube-m02).
- The kubeadm and kubeconfig steps are the standard ones.

It has three gaps:
1. It does not say to set the hostnames before `kubeadm init` and `kubeadm join`. The node name comes from the hostname, so renaming afterwards breaks the node names.
2. `--pod-network-cidr=192.168.0.0/16` often overlaps a home LAN or VirtualBox network (192.168.x.x). Calico's manifest install picks up a kubeadm pod CIDR other than 192.168.0.0/16 automatically, so 10.244.0.0/16 is a safer choice for beginners.
3. Capstone 1 needs the workers to start one minor version below the control plane so there is something to upgrade. This last point is a nice-to-have.

The better correction below fixes these gaps.

## p.3 — 1.3 Cluster Upgrades with kubeadm (also p.4 upgrade block, p.34-35 Capstone 1) [outdated]

**Original:**
```text
Kubernetes supports sequential minor version upgrades only (for example, 1.31.x to 1.32.x — never skip a minor release).
```
**Problem:** Version examples are outdated. As of Nov 2026 the CKA and CKS exams are based on Kubernetes v1.37 (training.linuxfoundation.org). v1.31 and v1.32 are end-of-life, and pkgs.k8s.io v1.31/v1.32 repos no longer receive patches. Every 1.32.0-1.1 / v1.32.0 reference teaches an EOL version.

**Correction:**
```text
Kubernetes supports upgrading one minor version at a time only (for example, 1.36.x to 1.37.x). Never skip a minor release. The CKA/CKS exams follow the newest Kubernetes minor release within about 4-8 weeks of its release (v1.37 as of late 2026), so practise on that version. Replace every 1.32.0-1.1 / v1.32.0 in the upgrade labs with your target version, e.g. 1.37.x-1.1 / v1.37.x.
```

**Better correction (from verifier — prefer this):**
```text
Kubernetes supports upgrading one minor version at a time only (for example, 1.36.x to 1.37.x). Skipping minor versions is unsupported. Upgrade the control plane before the workers, and upgrade kubeadm before kubelet and kubectl. The CKA/CKS exams move to the newest Kubernetes minor release within about 4-8 weeks of its release. In late 2026 that is v1.37, but check the current version on the Linux Foundation exam page before you practise. pkgs.k8s.io has a separate package repository for each minor version, so first point the repo at the target minor, for example: sudo sed -i 's#/v1.36/#/v1.37/#' /etc/apt/sources.list.d/kubernetes.list && sudo apt-get update. Then find the exact package version with apt-cache madison kubeadm and use the pattern from the official docs: kubeadm='1.37.x-*', kubeadm upgrade apply v1.37.x, kubelet='1.37.x-*' kubectl='1.37.x-*' (replace x with the latest patch). Apply the same changes to the version strings on page 4 and in Capstone Scenario 1 on pages 34-35.
```

_Verifier notes:_ I could not refute it. The sources support the claim that the version examples are out of date. The rule itself ("never skip a minor release") is still correct, so the problem is only the examples.

Evidence:
- The PDF's examples are out of date. Page 3 uses "1.31.x to 1.32.x". Page 4 and Capstone 1 (pp. 34-35) hard-code kubeadm/kubelet/kubectl=1.32.0-1.1 and `kubeadm upgrade apply v1.32.0`.
- The CKA and CKS pages on training.linuxfoundation.org both say "The exam is based on Kubernetes v1.37". The CKA page adds that the exam environment moves to the newest minor release "within approximately 4 to 8 weeks" of its release date.
- kubernetes.io/releases lists the maintained branches as 1.37 (1.37.2, 2026-10-13), 1.36 and 1.35.
  - 1.32 is end-of-life since 2026-02-28 (final patch 1.32.13).
  - 1.31 is end-of-life since 2025-11-11 (final patch 1.31.14).
  - End-of-life releases "do not receive security updates or bug fixes".
- The official kubeadm-upgrade page now covers 1.36.x to 1.37.x and says "Skipping MINOR versions when upgrading is unsupported."

Problems with the proposed correction:
1. It hard-codes the package revision "-1.1". The official docs use the pattern '1.37.x-*' and tell readers to find the latest patch with apt-cache madison. The revision is not guaranteed to be -1.1, so the pattern is safer.
2. It leaves out a required step. With pkgs.k8s.io, each minor version has its own repository. Before upgrading, the reader must point the repo at the target minor version (for example, change v1.36 to v1.37 in /etc/apt/sources.list.d/kubernetes.list). Without that, apt-get cannot find the 1.37 packages. The PDF's upgrade block (p. 4, pp. 34-35) also leaves this step out.
3. It pins v1.37 as a fixed fact. A newer minor release, v1.38, is expected around December 2026, so the exam version will move again. The text should tell readers to check the LF exam page.

## p.3 — 1.1 Control Plane and Worker Node Internals - kube-proxy [outdated]

**Original:**
```text
kube-proxy: Maintains Linux kernel iptables or IPVS packet-forwarding rules on every node so ClusterIP and NodePort Services route reliably to backend Pod IPs.
```
**Problem:** Outdated. The kube-proxy nftables mode is GA (v1.33) and is the recommended Linux mode. IPVS mode was deprecated in v1.35 (KEP-5495), and a Nov 2026 Kubernetes blog post schedules its removal. The text also leaves out that some CNIs (e.g. Cilium) replace kube-proxy entirely.

**Correction:**
```text
kube-proxy: Programs Service forwarding rules on every node (iptables mode by default, nftables mode GA since v1.33 and recommended on modern Linux kernels; IPVS mode is deprecated since v1.35) so ClusterIP and NodePort Services reach backend Pod IPs. Some CNIs, e.g. Cilium, can replace kube-proxy entirely.
```

**Better correction (from verifier — prefer this):**
```text
kube-proxy: Programs Service forwarding rules on every node so ClusterIP and NodePort Services reach backend Pod IPs. On Linux it supports three modes. iptables is the current default. nftables has been GA since v1.33, needs kernel 5.13 or later, is the recommended replacement for ipvs and is planned as the future default. ipvs has been deprecated since v1.35; it is disabled by default from v1.40 and removed in v1.43. Some CNIs, e.g. Cilium's kube-proxy replacement, can take over kube-proxy's job entirely.
```

_Verifier notes:_ I tried to refute the claim and could not. The official sources confirm it, so the original text is outdated.
(1) kubernetes.io/docs/reference/networking/virtual-ips (current docs, v1.37):
- Linux has three modes: iptables, ipvs and nftables.
- iptables is the current default, and "a future version of Kubernetes will change the default to nftables".
- "The ipvs proxy mode is deprecated. Support for ipvs mode will be disabled by default from Kubernetes v1.40 (you can re-enable it with the KubeProxyIPVS feature gate); ipvs mode will be fully removed in Kubernetes v1.43."
- nftables "is recommended as a replacement for ipvs" and needs kernel 5.13 or later.
(2) The official blog post 'Scheduling the removal of the kube-proxy IPVS backend' (kubernetes.io/blog/2026/11/16/ipvs-removal/) exists. It says the nftables backend "became GA in 1.33" and was meant to replace both iptables and ipvs.
(3) KEP-5495 'Deprecate ipvs mode in kube-proxy' has milestone v1.35, which matches the v1.35 deprecation.
(4) The Cilium point is correct: its kube-proxy replacement removes the need for kube-proxy.
The original text lists only iptables and IPVS, says nothing about nftables, and gives no deprecation notice. For a current CKA/CKS guide it is outdated, though not wrong about what kube-proxy does.
The proposed correction is accurate. Two small fixes improve it. Its phrase "recommended on modern Linux kernels" is a loose paraphrase: the docs recommend nftables as the replacement for ipvs, require kernel 5.13 or later, and name it the future default. The correction also leaves out the removal schedule from the official docs and blog.

## p.4 — 1.3 Cluster Upgrades with kubeadm - CONTROL PLANE UPGRADE SEQUENCE [breaks-lab]

**Original:**
```text
sudo apt-mark unhold kubeadm
sudo apt-get update && sudo apt-get install -y kubeadm=1.32.0-1.1
```
**Problem:** The pkgs.k8s.io apt repository is split by minor version (https://pkgs.k8s.io/core:/stable:/v1.31/deb/). A cluster installed from the v1.31 repo cannot see any 1.32.x package, so apt-get fails with "E: Version '1.32.0-1.1' for 'kubeadm' was not found". The step that switches the repo to the target minor is missing.

**Correction:**
```text
# pkgs.k8s.io has one repo per minor version: point apt at the target minor first
sudo sed -i 's|/v1.31/|/v1.32/|' /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
apt-cache madison kubeadm          # confirm 1.32.x-1.1 is listed
sudo apt-mark unhold kubeadm
sudo apt-get install -y kubeadm=1.32.0-1.1
sudo apt-mark hold kubeadm
```

**Better correction (from verifier — prefer this):**
```text
# pkgs.k8s.io has one repo per minor version: point apt at the target minor first.
# Do this on EVERY node (control plane and workers) before upgrading its packages.
# (If your repo file has a different name, edit that file instead.)
sudo sed -i 's|/v1.31/|/v1.32/|' /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
apt-cache madison kubeadm          # confirm 1.32.x-1.1 is listed
sudo apt-mark unhold kubeadm
sudo apt-get install -y kubeadm=1.32.0-1.1
sudo apt-mark hold kubeadm
```

_Verifier notes:_ I could not refute this. The official kubeadm upgrade guide (kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/) says that with the pkgs.k8s.io repositories "you need to enable the package repository for the desired Kubernetes minor release". It links to the "Changing the Kubernetes package repository" page. That page tells you to edit /etc/apt/sources.list.d/kubernetes.list and change the minor version in https://pkgs.k8s.io/core:/stable:/v1.XX/deb/ to the next minor release. It also says this step is needed only for minor upgrades, not for patch upgrades. Each pkgs.k8s.io repo publishes only one minor version. A node still pointed at /v1.31/ has no 1.32.x packages, so `apt-get install kubeadm=1.32.0-1.1` fails with "Version ... was not found". I extracted the text of PDF pages 3-5 and searched it for "repo", "pkgs", "sources.list" and "kubernetes.list". The only hits are the apt-mark and apt-get lines themselves; there is no repo-switch step. The erratum is real.

The proposed correction is technically right. The sed command rewrites the minor version in kubernetes.list, the docs recommend apt-cache madison, and the 1.32.0-1.1 version string matches the pkgs.k8s.io revision format. It leaves out two things:
1. The file name can differ on some systems, as the docs note.
2. Every node has to have its repo switched before kubelet/kubectl are upgraded there, including the other control-plane nodes and the workers. Otherwise the later `apt-get install kubelet=1.32.0-1.1 kubectl=1.32.0-1.1` steps fail the same way.

The better_correction below adds both points.

## p.4 — 1.3 Cluster Upgrades with kubeadm (also Capstone Scenario 1, pp. 34-35) [outdated]

**Original:**
```text
sudo kubeadm upgrade apply v1.32.0
```
**Problem:** Outdated target. On 2026-11-28 the supported minors are v1.35, v1.36 and v1.37 (v1.37 released 2026-08-26). v1.32 went end-of-life on 2026-02-28, and its packages and docs are no longer maintained. A course written today should practise a supported hop.

**Correction:**
```text
# Example for a current cluster (v1.36 -> v1.37); pick the exact patch from apt-cache madison
sudo sed -i 's|/v1.36/|/v1.37/|' /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update && apt-cache madison kubeadm
sudo apt-mark unhold kubeadm && sudo apt-get install -y kubeadm='1.37.x-*' && sudo apt-mark hold kubeadm
sudo kubeadm upgrade plan
sudo kubeadm upgrade apply v1.37.x
sudo apt-mark unhold kubelet kubectl && sudo apt-get install -y kubelet='1.37.x-*' kubectl='1.37.x-*' && sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload && sudo systemctl restart kubelet
```

**Better correction (from verifier — prefer this):**
```text
# CONTROL PLANE UPGRADE SEQUENCE (Debian/Ubuntu) - example hop v1.36 -> v1.37 (one minor at a time; skipping minors is unsupported)
# 1. Point the pkgs.k8s.io repo at the new minor (the repo is pinned to one minor version)
sudo sed -i 's|/v1.36/|/v1.37/|' /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update && apt-cache madison kubeadm      # pick the latest 1.37 patch, e.g. 1.37.2

# 2. Upgrade kubeadm, then plan and apply
sudo apt-mark unhold kubeadm && sudo apt-get update && sudo apt-get install -y kubeadm='1.37.x-*' && sudo apt-mark hold kubeadm
kubeadm version
sudo kubeadm upgrade plan
sudo kubeadm upgrade apply v1.37.x

# 3. Drain, upgrade kubelet/kubectl, restart, uncordon
k drain cp-node --ignore-daemonsets --delete-emptydir-data
sudo apt-mark unhold kubelet kubectl && sudo apt-get update && sudo apt-get install -y kubelet='1.37.x-*' kubectl='1.37.x-*' && sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload && sudo systemctl restart kubelet
k uncordon cp-node
# Replace x with the patch shown by apt-cache madison. Other control plane nodes and workers use 'sudo kubeadm upgrade node' instead of 'upgrade apply'.
```

_Verifier notes:_ I couldn't refute the claim. The official releases page (kubernetes.io/releases, checked 2026-11-28) lists 1.37 (1.37.2), 1.36 (1.36.6) and 1.35 (1.35.10) as the only active series. It lists 1.32 as end-of-life on 2026-02-28 (final patch 1.32.13). 1.33 and 1.34 are also EOL. So the PDF's `kubeadm upgrade apply v1.32.0` / `kubeadm=1.32.0-1.1` practises an upgrade to an unsupported release. It is also a .0 patch, while the docs say to use the latest patch. I didn't check the reviewer's "v1.37 released 2026-08-26" date because the releases page doesn't show GA dates, but the conclusion doesn't depend on it. The official kubeadm-upgrade task page now covers v1.36.x -> v1.37.x. Its sequence is: change the pkgs.k8s.io repository to the new minor, `apt-cache madison kubeadm`, upgrade kubeadm to '1.37.x-*', `kubeadm upgrade plan`, `kubeadm upgrade apply v1.37.x`, drain, upgrade kubelet/kubectl, `daemon-reload` plus restart kubelet, uncordon. The PDF (p.4) also leaves out the repository change. pkgs.k8s.io repos are tied to one minor version, so `apt-get install kubeadm=1.32.0-1.1` fails unless the repo already points at v1.32. That makes the erratum more serious. The proposed fix is mostly right and matches the docs' commands. It is incomplete in one way: it drops the drain and uncordon steps that the original block had. The docs say to drain before a minor kubelet upgrade, and they place the drain after `kubeadm upgrade apply` and before the kubelet upgrade. The fix also doesn't say that the sed assumes the official pkgs.k8s.io line, or that minor versions can't be skipped. One smaller point: `apt-get update` before `apt-mark unhold`/install is fine, but the docs repeat the update inside the install chain.

## p.6 — Solved Lab 1, Step 2 - Take Verified etcd Snapshot [missing-step]

**Original:**
```text
sudo ETCDCTL_API=3 etcdctl snapshot save /tmp/etcd-lab1.db \
```
**Problem:** Missing prerequisite. kubeadm runs etcd only as a container image, so neither etcdctl nor etcdutl is installed on the node and the command fails with 'command not found'. Ubuntu's etcd-client package is older and has no etcdutl, which Steps 2-3 need for snapshot status and restore.

**Correction:**
```text
# Install etcdctl + etcdutl matching the cluster's etcd version
ETCD_VER=$(sudo grep -oP 'etcd:\K[0-9.]+' /etc/kubernetes/manifests/etcd.yaml)
curl -fsSL https://github.com/etcd-io/etcd/releases/download/v${ETCD_VER}/etcd-v${ETCD_VER}-linux-amd64.tar.gz | tar xz -C /tmp
sudo install /tmp/etcd-v${ETCD_VER}-linux-amd64/etcdctl /tmp/etcd-v${ETCD_VER}-linux-amd64/etcdutl /usr/local/bin/
etcdctl version && etcdutl version
```

**Better correction (from verifier — prefer this):**
```text
# Prerequisite: kubeadm runs etcd only as a container, so install etcdctl + etcdutl on the control-plane node, matching the cluster's etcd version
ETCD_VER=$(sudo grep -oP 'image:.*etcd:\K[0-9.]+' /etc/kubernetes/manifests/etcd.yaml)
ARCH=$(dpkg --print-architecture)   # amd64 or arm64
curl -fsSL https://github.com/etcd-io/etcd/releases/download/v${ETCD_VER}/etcd-v${ETCD_VER}-linux-${ARCH}.tar.gz | tar xz -C /tmp
sudo install /tmp/etcd-v${ETCD_VER}-linux-${ARCH}/etcdctl /tmp/etcd-v${ETCD_VER}-linux-${ARCH}/etcdutl /usr/local/bin/
etcdctl version && etcdutl version
```

_Verifier notes:_ The erratum is real. I couldn't refute it.

1. **The guide never installs the tools.** I searched the whole PDF text. It never installs etcdctl or etcdutl, and it has no apt etcd-client step. The only installs are kubeadm, kubelet and kubectl (pinned to 1.32.0-1.1). Yet Lab 1 Steps 2-3 call etcdctl, then `etcdutl snapshot status` and `etcdutl snapshot restore`. The "Secrets in etcd" sections on pages 1094, 1152 and 1711 use etcdctl too.

2. **kubeadm doesn't put them on the node.** kubeadm runs etcd as a static Pod from the registry.k8s.io/etcd image. The kubernetes.io page "Operating etcd clusters for Kubernetes" only says that, depending on the task, "you will need the etcdctl tool or the etcdutl tool (you may need both)". It gives no install step and never says kubeadm puts them on the host. On a self-built kubeadm lab, which is what the guide's intro describes, running `etcdctl` gives "command not found". The CKA exam terminal has etcdctl pre-installed, but a student's own lab does not.

3. **Ubuntu's package doesn't fix it.** I checked packages.ubuntu.com:
   - 22.04 jammy: etcd-client 3.3.25
   - 24.04 noble: etcd-client 3.4.30
   - 26.04 resolute: etcd-client 3.5.x
   In noble and resolute the package only contains /usr/bin/etcdctl, with no etcdutl. Even the 26.04 package has no etcdutl, so "older and has no etcdutl" holds for the LTS releases students will use.

**The proposed correction works on x86-64 nodes:**
- The grep reads the image line `registry.k8s.io/etcd:3.5.16-0` and gets `3.5.16`. No other line in the manifest matches `etcd:<digit>`.
- The GitHub asset URL pattern resolves (HTTP 302 for v3.5.16).
- `install SRC SRC DIR` is valid.
- /usr/local/bin is on Ubuntu's sudo secure_path, so `sudo ETCDCTL_API=3 etcdctl` will find it.

Its one weakness is that it hardcodes `linux-amd64`. On arm64 lab VMs, such as Multipass or UTM on Apple Silicon, it installs binaries for the wrong CPU and they fail with "Exec format error". The better correction below detects the CPU type. A no-install fallback is `kubectl -n kube-system exec etcd-<node> -- etcdctl ...`, because the etcd image includes etcdctl and etcdutl.

## p.6 — Solved Lab 1, Step 2 (also Capstone Scenario 4 step 1, p. 38) [minor]

**Original:**
```text
grep -E "cert-file|key-file|trusted-ca-file|listen-client-urls"
/etc/kubernetes/manifests/etcd.yaml
```
**Problem:** kubeadm writes static Pod manifests with mode 0600 owned by root (Lab 6 itself enforces chmod 600). A normal user running grep gets 'Permission denied'. The same applies to the grep of kube-apiserver.yaml in Capstone 4. The command is also split across two lines without a backslash, so pasted as shown it runs grep with no file and then tries to run the manifest path as a command.

**Correction:**
```text
sudo grep -E "cert-file|key-file|trusted-ca-file|listen-client-urls" /etc/kubernetes/manifests/etcd.yaml

# Capstone 4:
sudo grep -E "anonymous-auth|enable-admission-plugins|encryption-provider-config|audit-log-path|audit-policy-file" /etc/kubernetes/manifests/kube-apiserver.yaml
```

_Verifier notes:_ The main claim holds up. In current kubeadm source (cmd/kubeadm/app/util/staticpod/utils.go, WriteStaticPodToDisk), the manifest directory is created with os.MkdirAll(manifestDir, 0700) and each manifest is written with os.WriteFile(filename, serialized, 0600). So /etc/kubernetes/manifests/etcd.yaml and kube-apiserver.yaml are readable only by root, and the 0700 directory blocks a normal user even before the file mode matters. A plain `grep` as a non-root user fails with 'Permission denied'.

The PDF backs this up in two ways:
- Page 6 uses `sudo` for every other command that touches the same files (sudo etcdctl, sudo cp of etcd.yaml, sudo sed -i on etcd.yaml, sudo crictl), so only the grep is missing it.
- The guide itself runs `sudo chmod 600 /etc/kubernetes/manifests/kube-apiserver.yaml` (CIS 1.1.1).

Capstone 4 on p. 38 has the same bare `grep -E ... /etc/kubernetes/manifests/kube-apiserver.yaml` with no sudo.

The line-break part of the claim is only partly true. On p. 38 the Capstone grep already ends in a backslash, and both the 'audit-\nlog-path' and 'etcd-\nlab1' breaks are cut mid-word. That points to soft wrapping in the PDF's code blocks, not a missing continuation in the source. Still, text copied from the PDF on page 6 keeps the break with no backslash, so putting the command on one line, as the correction does, is a harmless improvement.

The proposed correction is right. Both commands use `sudo grep -E` with the full pattern and the manifest path on one line, and the patterns match the real flag names: etcd's --cert-file, --key-file, --trusted-ca-file, --listen-client-urls (which also match the peer-* variants), and kube-apiserver's --anonymous-auth, --enable-admission-plugins, --encryption-provider-config, --audit-log-path, --audit-policy-file.

## p.6 — Solved Lab 1, Step 3 (same pattern in Lab 5 Part B p. 18, Lab 9 p. 29, Lab 10 p. 33) [minor]

**Original:**
```text
sudo sed -i 's|path: /var/lib/etcd$|path: /var/lib/etcd-lab1|g'
/etc/kubernetes/manifests/etcd.yaml
```
**Problem:** The sed expression itself is correct (case-sensitive 'path:' does not touch 'mountPath:', and '$' leaves '--data-dir' alone). But the PDF breaks the command across two lines with no backslash. Pasted as printed, sed gets no input file ('sed: no input files') and the shell then tries to run /etc/kubernetes/manifests/etcd.yaml. The same hard wraps break the kube-apiserver sed in Lab 5, the jsonpath/trivy loop in Lab 9 and the Falco output line in Lab 10.

**Correction:**
```text
sudo sed -i 's|path: /var/lib/etcd$|path: /var/lib/etcd-lab1|g' /etc/kubernetes/manifests/etcd.yaml
sudo grep -n 'etcd-lab1' /etc/kubernetes/manifests/etcd.yaml   # confirm only the hostPath changed
```

**Better correction (from verifier — prefer this):**
```text
sudo sed -i 's|path: /var/lib/etcd$|path: /var/lib/etcd-lab1|g' \
  /etc/kubernetes/manifests/etcd.yaml
sudo grep -n 'etcd-lab1' /etc/kubernetes/manifests/etcd.yaml   # expect only the etcd-data hostPath line
(The one-liner you proposed is equally correct. Fix the other labs the same way: put the whole command on one line, or end each line before the break with a trailing `\`. For example, p.18 should read `sudo sed -i 's/--enable-bootstrap-tken-auth/--enable-bootstrap-token-auth/g' \` followed by `  /etc/kubernetes/manifests/kube-apiserver.yaml`. Keep the jsonpath and trivy grep patterns on one line inside their quotes. Keep the Falco `output:` text indented under its key, or in quotes on the same line.)
```

_Verifier notes:_ I couldn't refute it. I checked the PDF directly with pdftotext (-layout and -raw) and pypdf. On page 6 the extracted text is "sudo sed -i 's|path: /var/lib/etcd$|path: /var/lib/etcd-lab1|g' \n/etc/kubernetes/manifests/etcd.yaml". So the file path is on its own line and there is no backslash to continue the command. The comment above it is split the same way ("/var/lib/etcd-\nlab1"), which shows the printed layout puts real line breaks into the code.

Running `sed -i 's|a|b|g'` with no file argument in GNU sed 4.9 prints "sed: no input files" and exits with code 4. The next line, /etc/kubernetes/manifests/etcd.yaml, would then run as a command and fail because the file is not executable. The manifest stays unchanged, so etcd never switches to the restored data directory and the lab quietly fails.

The same split appears in the other labs:
- p.18: the kube-apiserver sed has its file path on the next line. On the same page, `crictl inspect ... | grep -E` also has its pattern on the next line.
- p.29: the jsonpath strings break after "{range". The trivy `grep -iE` loses its pattern to the next line.
- p.33: the Falco output string starts at column 0, below its YAML key, in the layout extraction.

The reviewer is also right that the sed expression itself is fine. In a kubeadm etcd manifest, only the etcd-data volume's hostPath `path: /var/lib/etcd` matches the case-sensitive "path:" with the `$` anchor. `mountPath:` has a capital P, and `--data-dir=/var/lib/etcd` has no "path: " in it. The proposed one-line command is correct. The grep check after it would print only the changed hostPath line, which is a sensible confirmation.

The better_correction keeps the same fix and adds one practical point: write long commands with `\` continuations so a printed line break can't split them.

## p.10 — Solved Lab 2, Step 3 - Create the HPA and Verify Execution [missing-step]

**Original:**
```text
k autoscale deploy log-processor --cpu-percent=65 --min=2 --max=6
```
**Problem:** (1) Missing prerequisite: kubeadm does not install metrics-server, so 'k get hpa' shows <unknown>/65% forever and 'k top' fails. On kubeadm, metrics-server also needs --kubelet-insecure-tls because kubelet serving certificates are self-signed. (2) Current kubectl (v1.35+ reference) documents '--cpu=65%' and no longer lists --cpu-percent.

**Correction:**
```text
# Install metrics-server once per cluster (kubeadm: kubelet certs are self-signed)
k apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
k -n kube-system patch deploy metrics-server --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
k -n kube-system rollout status deploy/metrics-server
k top nodes

# Attach the HPA
k autoscale deploy log-processor --cpu=65% --min=2 --max=6
```

**Better correction (from verifier — prefer this):**
```text
# Prerequisite (self-built kubeadm cluster only; exam clusters already have metrics-server)
k get apiservice v1beta1.metrics.k8s.io 2>/dev/null || {
  k apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
  # LAB ONLY: kubeadm's kubelet serving certs are self-signed by default.
  # Production alternative: set serverTLSBootstrap: true in the kubelet config and approve the kubelet-serving CSRs.
  k -n kube-system patch deploy metrics-server --type=json \
    -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
  k -n kube-system rollout status deploy/metrics-server
}
k top nodes        # may take ~30-60 s before the first metrics show up

# Attach the HPA
k version --client                                             # check the kubectl version
k autoscale deploy log-processor --cpu=65% --min=2 --max=6     # kubectl v1.34 and newer
# k autoscale deploy log-processor --cpu-percent=65 --min=2 --max=6   # kubectl v1.33 and older (the PDF's v1.32); deprecated from v1.34 but still accepted

k get hpa log-processor -w    # TARGETS should change from <unknown>/65% to e.g. 1%/65% (older kubectl shows cpu: 1%/65%)
```

_Verifier notes:_ I tried to refute it and couldn't. Both parts hold, but the proposed fix breaks on the PDF's own kubectl version.

(1) Missing metrics-server is a real omission. Section 2.3 of the PDF says the HPA "queries metrics-server", and the 12-week roadmap has learners bootstrap their own kubeadm cluster. Yet metrics-server is installed nowhere in the PDF. I searched the full text: the only other mention is the HPA explanation itself. kubeadm installs only CoreDNS and kube-proxy, so on a self-built cluster `k get hpa log-processor` shows `<unknown>/65%` and `k top` fails with "Metrics API not available". The metrics-server README confirms both the install URL (releases/latest/download/components.yaml) and that kubelet serving certs must be signed by the cluster CA or metrics-server needs `--kubelet-insecure-tls`. kubeadm's default kubelet serving cert is self-signed unless `serverTLSBootstrap: true` is set. Exam environments usually come with metrics-server installed, but this lab is also meant to be run on the learner's own cluster.

(2) The flag claim is accurate but less serious than it sounds. The kubectl_autoscale reference on kubernetes.io (now v1.37) documents only `--cpu` (and `--memory`), with examples like `--cpu=80%`. In the kubectl source (master), `--cpu-percent` is still registered but carries `MarkDeprecated("cpu-percent", "Use --cpu with percentage or resource quantity format ...")`, so it still works with a warning. It is deprecated and hidden, not removed.

Problem with the proposed correction: `--cpu` is not in kubectl's release-1.32 or release-1.33 source and first appears in release-1.34. The PDF pins its clusters to v1.32.0 (`kubeadm upgrade apply v1.32.0`). On that kubectl, `--cpu=65%` fails with "unknown flag: --cpu", while `--cpu-percent=65` works. The fix has to be version-aware. It should also say that `--kubelet-insecure-tls` is for labs only (the README says "For testing purposes only"), mention the `serverTLSBootstrap` alternative, and allow time for the first metrics to arrive before `k top`.

## p.10 — 3.2 Ingress vs. Gateway API [missing-step]

**Original:**
```text
While legacy Ingress remains widely deployed, the Gateway API (gateway.networking.k8s.io/v1) is the modern standard tested heavily on the CKA exam.
```
**Problem:** (1) Gateway API is not built into Kubernetes. Its CRDs and a Gateway controller (e.g. Envoy Gateway, Istio, Cilium, NGINX Gateway Fabric) must be installed, otherwise Lab 3 Step 4 fails with 'no matches for kind HTTPRoute'. Beginners are never told this. (2) The text leaves out a key currency fact: the community ingress-nginx controller was retired in March 2026 (no further releases or security fixes), while the Ingress API itself remains GA but frozen. (3) 'tested heavily' overstates the exam content. The curriculum lists Gateway API as one competency in the 20% Services & Networking domain.

**Correction:**
```text
The Ingress API (networking.k8s.io/v1) is still GA but frozen, and the popular community ingress-nginx controller was retired in March 2026 (no more releases or security fixes). The Gateway API (gateway.networking.k8s.io/v1) is its successor and appears in the CKA curriculum under Services & Networking. Gateway API is NOT part of core Kubernetes. Before using it you must install its CRDs (kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/<version>/standard-install.yaml) and a Gateway controller that provides a GatewayClass.
```

**Better correction (from verifier — prefer this):**
```text
The Ingress API (networking.k8s.io/v1) is still GA and will not be removed, but it is frozen: Kubernetes recommends Gateway API for new work. The widely used community ingress-nginx controller was retired in March 2026, so it gets no more releases, bug fixes or security fixes. The Gateway API (gateway.networking.k8s.io/v1) is the successor. The CKA curriculum (Services & Networking, 20%) lists both "Use the Gateway API to manage Ingress traffic" and "Know how to use Ingress controllers and Ingress resources", so learn both. Gateway API is NOT part of core Kubernetes. Before you can create a Gateway or HTTPRoute, install its CRDs, for example `kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/<version>/standard-install.yaml` (check the current version at gateway-api.sigs.k8s.io). You also need a Gateway controller (for example Envoy Gateway, Istio, Cilium or NGINX Gateway Fabric) that provides a GatewayClass. Without the CRDs, kubectl reports "no matches for kind HTTPRoute". Without a controller, Gateways are never programmed.
```

_Verifier notes:_ I tried to refute all three points against official sources and could not.

Point 1, Gateway API is not built in: confirmed. The Gateway API guide (gateway-api.sigs.k8s.io/guides) says to install the CRDs by hand or install a Gateway controller, which often installs them for you. Kubernetes does not ship them. Without the CRDs, `kubectl apply` of an HTTPRoute fails with "no matches for kind". The PDF's Lab 3 (pages 10-11) only says "an existing Gateway prod-gw" and never mentions the CRDs or a controller.

Point 2, ingress-nginx retired and the Ingress API frozen: confirmed. The kubernetes.io blog post from 2025-11-11 on the Ingress NGINX retirement says best-effort maintenance continues until March 2026. After that there are no further releases, no bugfixes and no fixes for security vulnerabilities. The Ingress concept page (networking.k8s.io/v1) states: "The Kubernetes project recommends using Gateway instead of Ingress. The Ingress API has been frozen." It also says Ingress is generally available and there are no plans to remove it.

Point 3, "tested heavily" overstates it: confirmed. The current CNCF CKA_Curriculum_v1.37.pdf puts "Use the Gateway API to manage Ingress traffic" as one of six competencies in the 20% Services & Networking domain. The same domain also keeps "Know how to use Ingress controllers and Ingress resources". So Gateway API is tested, but not "heavily", and it has not replaced Ingress on the exam.

The proposed correction is largely accurate but has two gaps.
(a) The current official install command uses server-side apply: `kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/<version>/standard-install.yaml`. The current docs show v1.7.0. The correction leaves out `--server-side`.
(b) It drops the fact that Ingress controllers and resources are still a separate CKA competency. A reader could wrongly conclude that Ingress is no longer examinable.

## p.11 — Solved Lab 3 - Step 1: Deploy Test Workloads and Services / Step 3 Verify [missing-step]

**Original:**
```text
k run db --image=nginx:1.26 -l role=db -n shop
k expose pod db --port=80 -n shop
```
**Problem:** The scenario says all three Pods get Services, but only db is exposed. More importantly, there is no baseline test before the policies go on, so a learner whose CNI does not enforce NetworkPolicy (Flannel, minikube's default) sees frontend -> db succeed and cannot tell whether the YAML or the CNI is at fault. The lab also has no cleanup.

**Correction:**
```text
k create ns shop
k run frontend --image=nginx:1.26 -l role=frontend -n shop
k run api --image=nginx:1.26 -l role=api -n shop
k run db --image=nginx:1.26 -l role=db -n shop
for p in frontend api db; do k expose pod $p --port=80 -n shop; done
k wait --for=condition=Ready pod --all -n shop --timeout=90s
# Baseline BEFORE any policy: both must print HTTP/1.1 200 OK
k exec -n shop frontend -- curl -sI --max-time 3 http://db | head -1
k exec -n shop api -- curl -sI --max-time 3 http://db | head -1
# After Step 2, if frontend -> db STILL returns 200, your CNI does not enforce NetworkPolicy: install Calico.
# Cleanup when finished with Lab 3:  k delete ns shop
```

_Verifier notes:_ I could not refute it. I read page 11 of the PDF. The Lab 3 scenario says to "run three nginx Pods with Services on port 80: frontend, api, and db", but Step 1 runs `k expose pod db --port=80 -n shop` and nothing else. Only db gets a Service, so the steps contradict the stated scenario. Step 3 only curls http://db, so verification still works, but a learner following the scenario will see it does not match the steps. The other two points also hold. Step 3 has no baseline test before the policies are applied. Section 3.3 itself says "Flannel alone does not enforce NetworkPolicies", so on a CNI that does not enforce them, a learner who sees frontend -> db return 200 cannot tell whether the YAML or the CNI is at fault. The lab also never deletes namespace shop. The mismatch with the scenario is a factual error. The baseline and cleanup are teaching improvements, but they are well grounded.

I checked the proposed correction and it is correct. `k wait --for=condition=Ready pod --all -n shop --timeout=90s` is valid kubectl syntax. The `for` loop with the `k` alias works in an interactive bash shell. `curl -sI ... | head -1` prints the status line. Default-deny covers Ingress only, so egress to DNS stays open and http://db resolves. `k delete ns shop` cleans up everything. The nginx Debian image includes curl: the docker-nginx stable/debian Dockerfile installs curl in the final apt-get line next to the nginx packages and does not remove it. That makes `k exec ... -- curl` valid in these pods. It also means the original lab's own curl checks work. Advising Calico when frontend -> db still returns 200 is reasonable. Calling minikube's default CNI non-enforcing is a broad claim, but it is accurate for its default bridge setup.

## p.12 — Solved Lab 3, Step 3 - Verify Zero-Trust Enforcement [minor]

**Original:**
```text
k exec -n shop frontend -- curl -sI --max-time 3 http://db
# Expected: curl: (28) Connection timed out
```
**Problem:** '-s' (silent) suppresses curl's error messages, so this prints no 'curl: (28) ...' line. You only see kubectl's 'command terminated with exit code 28'. Adding -S shows the error, and the real message is 'Connection timed out after 3001 milliseconds'.

**Correction:**
```text
k exec -n shop frontend -- curl -sSI --max-time 3 http://db
# Expected: curl: (28) Connection timed out after 3001 milliseconds
# command terminated with exit code 28
```

**Better correction (from verifier — prefer this):**
```text
k exec -n shop frontend -- curl -sSI --max-time 3 http://db
# Expected (the number of milliseconds changes from run to run, about 3000):
# curl: (28) Connection timed out after 3001 milliseconds
# command terminated with exit code 28
```

_Verifier notes:_ The erratum is real. Page 12 of the PDF runs `curl -sI --max-time 3 http://db` and expects the output `curl: (28) Connection timed out`. The curl manual describes -s/--silent as "Do not show progress meter or error messages", and adding -S/--show-error makes curl print errors even with -s. I tested this with curl 8.23.0 against an address that drops traffic, using --max-time 3. With `curl -sI` nothing was printed and the exit code was 28. With `curl -sSI` it printed `curl: (28) Connection timed out after 3013 milliseconds` and the exit code was also 28. Through `kubectl exec`, the original command therefore shows only kubectl's own line, `command terminated with exit code 28`. A default-deny NetworkPolicy drops the SYN packets, so the timeout happens while connecting, and the "Connection timed out after N milliseconds" wording is right for that case. The proposed fix of adding -S is correct. The one problem is that it shows an exact "3001 milliseconds". The number changes from run to run (3001, 3002, 3013 and so on), so the expected output should show it as approximate.

## p.13 — 4.1 PersistentVolumes, Claims & Dynamic StorageClasses [wrong-fact]

**Original:**
```text
A PVC binds one-to-one with a PV whose capacity is greater than or equal to the request and whose accessModes and storageClassName match exactly.
```
**Problem:** accessModes do not need to match exactly. The PV must offer at least the modes the PVC requests (a superset is fine). Only storageClassName must be equal (and volumeMode, plus any selector). Telling beginners 'exactly' leads to wrong troubleshooting of Pending PVCs.

**Correction:**
```text
A PVC binds one-to-one with a PV whose capacity is greater than or equal to the request, whose storageClassName (and volumeMode) are the same, and whose accessModes include every mode the PVC requests.
```

**Better correction (from verifier — prefer this):**
```text
A PVC binds one-to-one with a PV whose capacity is greater than or equal to the request, whose storageClassName and volumeMode are the same as the PVC's, whose accessModes include every mode the PVC requests (the PV may offer more), and which matches the PVC's label selector if it has one.
```

_Verifier notes:_ The erratum is real. In Kubernetes source (kubernetes/component-helpers storage/volume/pv_helpers.go), CheckAccessModes builds a set from the PV's accessModes and checks that every mode the PVC asks for is in that set. That is a "contains" test, not an exact match, so a PV offering [ReadWriteOnce, ReadOnlyMany] can bind a PVC that requests only [ReadWriteOnce]. The PV index also searches every access-mode set that is a superset of the claim's modes. So the original "accessModes ... match exactly" is wrong, and a learner troubleshooting a Pending PVC could wrongly blame a mode mismatch.

The proposed correction is accurate:
- capacity must be at least the request (>=)
- storageClassName must be equal ("" binds only to PVs with no class)
- volumeMode must be the same (FindMatchingVolume rejects a mismatch)
- the PV's accessModes must include every mode the PVC requests

It leaves out the selector, and the node affinity of the selected node when binding is delayed. Those are optional additions, not errors. A slightly fuller wording is offered as better_correction.

## p.15 — Solved Lab 4, Step 1 - Create the PV and PVC (used by Step 2 writer/reader Pods) [breaks-lab]

**Original:**
```text
  hostPath:
    path: /mnt/archive
    type: DirectoryOrCreate
```
**Problem:** A hostPath PV is a directory on whichever node the Pod lands on, and the PV has no nodeAffinity. On a multi-node cluster the writer Pod and the reader Pod can be scheduled to different nodes. The reader then finds no /data/record.txt, 'cat' fails, the container exits, 'k wait --for=condition=Ready' times out, and the expected 'CKA-PERSISTENCE-OK' never appears. PV nodeAffinity is immutable after creation, so it must be in the manifest from the start.

**Correction:**
```text
  persistentVolumeReclaimPolicy: Retain
  storageClassName: local-static
  hostPath:
    path: /mnt/archive
    type: DirectoryOrCreate
  nodeAffinity:
    required:
      nodeSelectorTerms:
        - matchExpressions:
            - key: kubernetes.io/hostname
              operator: In
              values:
                - worker-1
```

**Better correction (from verifier — prefer this):**
```text
Before Step 1, add: `k get nodes` and pick a schedulable worker node, e.g. NODE=$(k get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}'). Then write the PV spec as:

  capacity:
    storage: 2Gi
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: local-static
  hostPath:
    path: /mnt/archive
    type: DirectoryOrCreate
  nodeAffinity:
    required:
      nodeSelectorTerms:
        - matchExpressions:
            - key: kubernetes.io/hostname
              operator: In
              values:
                - ${NODE}        # the real node name from `k get nodes`, not a fixed "worker-1"

Add the explanatory note: "hostPath data lives only on one node (kubernetes.io: 'for single node testing only; WILL NOT WORK in a multi-node cluster'). PV nodeAffinity makes the scheduler place every Pod that uses this PVC on that node, so writer-pod and reader-pod see the same directory." Optionally pin both Pods with nodeName: ${NODE} instead. Do not say nodeAffinity is immutable: the API server allows adding it to a PV that has none. Only changing an existing value is rejected, unless the alpha MutablePVNodeAffinity gate is on. For a production-style lab, a `local:` volume (which requires nodeAffinity) with a WaitForFirstConsumer StorageClass is the documented pattern.
```

_Verifier notes:_ I could not refute the core claim. The official docs back it. kubernetes.io/docs/concepts/storage/persistent-volumes lists HostPath as "for single node testing only; WILL NOT WORK in a multi-node cluster". The PV on page 15 is a plain hostPath with no nodeAffinity, and neither Pod has a nodeName or nodeSelector. In Step 2 (page 16) the writer Pod is deleted before the reader Pod is created. On a multi-node cluster the scheduler can put the reader on a different node, where DirectoryOrCreate makes a new empty /mnt/archive. The reader's command is `cat /data/record.txt && sleep 3600`, so cat fails and the container exits non-zero. The Pod goes into CrashLoopBackOff, `k wait --for=condition=Ready` times out, and the logs show "No such file" instead of CKA-PERSISTENCE-OK. The lab only works by luck, or on a single-node cluster.

Two parts of the reviewer's write-up are wrong, though.
(1) "PV nodeAffinity is immutable after creation, so it must be in the manifest from the start" is false. In kubernetes/kubernetes master, pkg/apis/core/validation/validation.go, ValidatePersistentVolumeUpdate only applies the immutability check when oldPv.Spec.NodeAffinity != nil. The code comment says "Allow setting NodeAffinity if oldPv NodeAffinity was not set". So nodeAffinity can be added to an existing PV that has none. Changing it once set is blocked, unless the MutablePVNodeAffinity feature gate is on (alpha, KEP-5381).
(2) The proposed correction hard-codes `worker-1`. That node name may not exist on the reader's cluster or on the exam cluster. If no node matches, the Pod stays Pending with a "volume node affinity conflict" and the lab still fails. Mechanically the fix is sound: the VolumeBinding scheduler plugin honours PV nodeAffinity, so both Pods land on the pinned node. But it needs a placeholder plus a step to find a real, schedulable worker name, and the false immutability rationale should be dropped.

## p.16 — Solved Lab 4 - Static PV/PVC Binding & Cross-Pod Persistence [breaks-lab]

**Original:**
```text
hostPath:
    path: /mnt/archive
    type: DirectoryOrCreate
```
**Problem:** A hostPath PV is node-local. The guide's lab environment is multi-node, and the PV has no nodeAffinity while the Pods have no nodeName/nodeSelector. reader-pod can therefore land on a different node from writer-pod, find an empty /mnt/archive there, and `cat /data/record.txt` fails. The lab's 'cross-pod persistence' result is not guaranteed, and the guide never explains that hostPath data does not follow Pods between nodes.

**Correction:**
```text
Add node pinning so both Pods use the same node's directory, e.g. add to the PV spec:
  nodeAffinity:
    required:
      nodeSelectorTerms:
      - matchExpressions:
        - key: kubernetes.io/hostname
          operator: In
          values: ["worker-1"]
Note: hostPath (and local) volumes store data on ONE node only. Use them for single-node labs; real clusters use a CSI-backed StorageClass.
```

_Verifier notes:_ I tried to refute the claim and could not. Pages 14-16 of the PDF show the PV pv-archive using hostPath /mnt/archive (DirectoryOrCreate) with no spec.nodeAffinity. Neither writer-pod nor reader-pod sets nodeName, nodeSelector or affinity. The guide's own Preface (line ~68 of the extracted text) says every lab needs "a multi-node Linux Kubernetes cluster with root privileges on both the control plane and worker nodes", and other labs use worker-1. The official Kubernetes docs (kubernetes/website content/en/docs/concepts/storage/persistent-volumes.md) list hostPath as "for single node testing only; WILL NOT WORK in a multi-node cluster; consider using local volume instead". A PV only limits where its Pods are scheduled through spec.nodeAffinity ("Pods that use a PV will only be scheduled to nodes that are selected by the node affinity"). ReadWriteOnce does not pin hostPath to a node either, because hostPath has no attach step. So when there are two or more schedulable workers, reader-pod can land on another node. DirectoryOrCreate then creates an empty /mnt/archive there, `cat` fails, and the expected output CKA-PERSISTENCE-OK is not guaranteed. The guide never explains this. The proposed fix is valid. The same doc page says spec.nodeAffinity can be set on a PV and limits which nodes its Pods are scheduled to, for any volume type, not only local volumes. worker-1 is the node name the guide uses elsewhere. The added note about one-node-only storage and CSI StorageClasses for real clusters is accurate. Pinning both Pods with nodeName: worker-1 would also work, but the PV-level fix is the cleaner one.

## p.17 — 5.1 Diagnostic Matrix - Service/DNS row (also Capstone 2, p.36) [outdated]

**Original:**
```text
k get endpoints <svc> (check selector vs Pod labels)
```
**Problem:** The v1 Endpoints API has been deprecated since Kubernetes v1.33 (KEP-4974). `kubectl get endpoints` now prints 'Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice'. Section 3.1 of the guide already names EndpointSlice as the mechanism, so this is inconsistent.

**Correction:**
```text
k get endpointslices -n <ns> -l kubernetes.io/service-name=<svc>   (check selector vs Pod labels; `k get endpoints` still works but is deprecated since v1.33)
```

_Verifier notes:_ I tried to refute it and could not; the official sources back every factual part of the claim. (1) The kubernetes.io Service concepts page now has a section titled "Endpoints (deprecated)" marked "Feature state: Deprecated since Kubernetes v1.33". It recommends "that all clients use the EndpointSlice API rather than Endpoints", because Endpoints has no dual-stack support, cannot express newer features such as trafficDistribution, and truncates long endpoint lists. (2) The official blog post at kubernetes.io/blog/2025/04/24/endpoints-deprecation/ gives the exact warning text: "Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice". The same post recommends `kubectl get endpointslice -l kubernetes.io/service-name=myservice`, because a Service can have zero or more slices whose names cannot be predicted. As of 2026-11 the CKA/CKS exam clusters run versions well past v1.33, so a learner running `k get endpoints` will see that warning. That makes the guide inconsistent with its own section 3.1. This is a minor erratum: the old command still works and is not removed, it is only deprecated and prints a warning. The proposed correction is valid kubectl syntax (`endpointslices` and `endpointslice` both resolve). It uses the official `kubernetes.io/service-name` label, keeps the "check selector vs Pod labels" hint, and says the old command still works but is deprecated. One optional improvement: for a Service with no selector or no matching Pods, the command returns no EndpointSlices or empty ones, which is exactly the symptom to diagnose. `k describe svc <svc>` is a quick cross-check because it still shows the Endpoints line.

## p.17 — 5.2 Common Control Plane & Kubelet Breakages - item 4 Certificate expiration [missing-step]

**Original:**
```text
renew if expired using sudo kubeadm certs renew all followed by restarting control plane Pods.
```
**Problem:** The book does not say how to restart the control plane Pods. They are static Pods, so `kubectl delete pod` only deletes the mirror object and does not restart them. It also leaves out that admin.conf is regenerated. After renewal, a learner's ~/.kube/config copy keeps the old, expired client certificate, and kubectl stays broken.

**Correction:**
```text
sudo kubeadm certs check-expiration
sudo kubeadm certs renew all
# Restart static Pods: move manifests out, wait for kubelet to stop them, move them back
sudo mkdir -p /tmp/manifests-off
sudo mv /etc/kubernetes/manifests/*.yaml /tmp/manifests-off/
sleep 20
sudo mv /tmp/manifests-off/*.yaml /etc/kubernetes/manifests/
watch -n2 'sudo crictl ps | grep -E "kube-apiserver|etcd|controller|scheduler"'
# Refresh your kubeconfig with the renewed admin certificate
sudo cp /etc/kubernetes/admin.conf ~/.kube/config && sudo chown $(id -u):$(id -g) ~/.kube/config
kubectl get nodes
```

**Better correction (from verifier — prefer this):**
```text
Certificate expiration (kubeadm-managed control plane; on HA clusters repeat on EVERY control-plane node):

sudo kubeadm certs check-expiration
sudo kubeadm certs renew all
# Static Pods are run by the kubelet, not the API server; kubectl delete pod only removes the mirror object.
# Restart them by moving the manifests out and back. /etc/kubernetes/manifests is mode 0700 (root only),
# so the glob must expand inside a root shell:
sudo mkdir -p /root/manifests-off
sudo sh -c 'mv /etc/kubernetes/manifests/*.yaml /root/manifests-off/'
sleep 20        # kubelet fileCheckFrequency (default 20s); it stops the Pods
sudo crictl ps | grep -E 'kube-apiserver|etcd|kube-controller|kube-scheduler'   # should print nothing
sudo sh -c 'mv /root/manifests-off/*.yaml /etc/kubernetes/manifests/'
watch -n2 "sudo crictl ps | grep -E 'kube-apiserver|etcd|kube-controller|kube-scheduler'"   # wait until all 4 are Running
# kubeadm also rewrote admin.conf with a new client certificate. A copy in ~/.kube/config still holds the old (expired) one:
sudo cp /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config
kubectl get nodes
sudo kubeadm certs check-expiration   # confirm the new expiry dates
```

_Verifier notes:_ Page 17 of the PDF says only: "renew if expired using sudo kubeadm certs renew all followed by restarting control plane Pods." The book doesn't say how to do the restart or that kubectl needs its kubeconfig refreshed. The official kubeadm-certs page (kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-certs/) confirms both gaps. On the restart, it says: "Static Pods are managed by the local kubelet and not by the API Server, thus kubectl cannot be used to delete and restart them. To restart a static Pod you can temporarily remove its manifest file from /etc/kubernetes/manifests/ and wait for 20 seconds (see the fileCheckFrequency ...)". On the kubeconfig, its section "Copying the administrator certificate (optional)" says that to update $HOME/.kube/config after renewing admin.conf you run `sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config` and `sudo chown $(id -u):$(id -g) $HOME/.kube/config`. A copied ~/.kube/config embeds the old client certificate. In the expired-certificate case that cert has already expired, so kubectl keeps failing until the file is replaced. A beginner who follows the book's line will not get a working cluster back, so this is a real, material omission and not just a style point.

The proposed correction has the right idea but contains a bug. kubeadm creates /etc/kubernetes/manifests with mode 0700 owned by root. The source confirms this: cmd/kubeadm/app/util/staticpod/utils.go calls `os.MkdirAll(manifestDir, 0700)`. In `sudo mv /etc/kubernetes/manifests/*.yaml /tmp/manifests-off/`, the unprivileged user's shell expands the glob before sudo runs. That user cannot list the directory, so the pattern stays literal and mv fails with "cannot stat '/etc/kubernetes/manifests/*.yaml'". The step that moves the files back works only because `sudo mkdir` leaves /tmp/manifests-off world-readable. Both globs must therefore run inside a root shell. Smaller points the correction misses:
- /tmp can be cleared on reboot, so it is a risky place to park the manifests.
- On an HA cluster, the renewal and restart must be done on every control-plane node.
- The kubelet's own client certificate is rotated by the kubelet and is not part of `certs renew all`.

## p.19 — 6.1 CIS hardening table / Solved Lab 6 Step 1 (p.20) [wrong-fact]

**Original:**
```text
--anonymous-auth=false | Rejects unauthenticated anonymous API calls.
```
**Problem:** On kubeadm clusters, kubelet runs the kube-apiserver liveness, readiness and startup probes as unauthenticated HTTPS GETs to /livez, /readyz and /healthz on port 6443. With --anonymous-auth=false those probes get 401, so they fail and the API server can enter a restart loop. Beginners following Lab 6 may break the cluster without knowing why. Since v1.34 the stable way is an AuthenticationConfiguration that allows anonymous access only to the health endpoints (KEP-4633). The --anonymous-auth flag cannot be set together with an `anonymous` block in that file.

**Correction:**
```text
--anonymous-auth=false rejects anonymous API calls, but on kubeadm clusters it also makes the apiserver's unauthenticated liveness/readiness probes return 401. Expect restarts unless you adjust the probes. On v1.34+ use this instead: pass --authentication-config=/etc/kubernetes/auth/authn.yaml (and remove --anonymous-auth) with:
apiVersion: apiserver.config.k8s.io/v1
kind: AuthenticationConfiguration
anonymous:
  enabled: true
  conditions:
  - path: /livez
  - path: /readyz
  - path: /healthz
Mount the file into the kube-apiserver static Pod with a hostPath volume. If an exam task explicitly asks for --anonymous-auth=false, set it and then confirm the kube-apiserver container stays Running.
```

_Verifier notes:_ I couldn't refute the claim; the evidence supports it. (1) The kubeadm kube-apiserver static Pod uses plain HTTPS httpGet probes with no credentials: liveness and startup on /livez, readiness on /readyz. With --anonymous-auth=false, the apiserver answers those requests with 401. Kubelet counts only HTTP 200-399 as a passed probe, so the startup and liveness probes fail and kubelet restarts the container over and over. This is a long-known side effect of CIS check 1.2.1 on kubeadm. One small error in the claim: kubeadm's probes don't hit /healthz, only /livez and /readyz. (2) The Authentication page on kubernetes.io (Anonymous requests > Anonymous authenticator configuration) says this feature is "Stable since Kubernetes v1.34", first available in v1.31, with the feature gate AnonymousAuthConfigurableEndpoints locked on. Its example matches the proposed YAML exactly: apiVersion apiserver.config.k8s.io/v1, kind AuthenticationConfiguration, anonymous.enabled true, and conditions for /livez, /readyz and /healthz. The page says that only those endpoints are then reachable anonymously. It also says: "If you set the anonymous field in the AuthenticationConfiguration file then you cannot set the --anonymous-auth command line option." So the claim's statement about the flag is correct. The proposed correction is also correct. It uses the right apiVersion and fields, removes the conflicting flag, mounts the file into the static Pod with a hostPath volume, and keeps the exam advice (set the flag if the task asks, then check the Pod stays Running). Two optional refinements: say the probes are on /livez and /readyz, plus the startup probe; and note that on v1.31-v1.33 the v1beta1/v1alpha1 config API and the feature gate apply. Neither changes whether the correction is right.

## p.19 — 6.2 Verifying Platform Binaries [missing-step]

**Original:**
```text
verify their cryptographic integrity using sha512sum against the official release hash. Any mismatch indicates tampering or corruption.
```
**Problem:** The book gives no command, does not say where the official hash is published, and does not say how to compare against it. A beginner cannot carry out this CKS task.

**Correction:**
```text
V=v1.32.0                                  # the version the binary claims to be
curl -LO https://dl.k8s.io/${V}/bin/linux/amd64/kubelet
curl -LO https://dl.k8s.io/${V}/bin/linux/amd64/kubelet.sha512
echo "$(cat kubelet.sha512)  kubelet" | sha512sum --check
# Expected: kubelet: OK   (FAILED = do not install/run this binary)
```

**Better correction (from verifier — prefer this):**
```text
The proposed correction works as written (tested: it prints "kubelet: OK"). A slightly more complete version:

V=v1.32.0          # the version the binary claims to be (kubelet --version / kubectl version --client)
ARCH=amd64
# Official hashes are published next to every binary on dl.k8s.io as <name>.sha256 and <name>.sha512
curl -LO "https://dl.k8s.io/release/${V}/bin/linux/${ARCH}/kubelet"
curl -LO "https://dl.k8s.io/release/${V}/bin/linux/${ARCH}/kubelet.sha512"
echo "$(cat kubelet.sha512)  kubelet" | sha512sum --check     # note: TWO spaces before the filename
# Expected: kubelet: OK   (FAILED = do not install or run this binary)

# To check a binary that is already installed (e.g. /usr/bin/kubelet), compare the two hashes:
sha512sum /usr/bin/kubelet
cat kubelet.sha512        # the two hex strings must be identical
```

_Verifier notes:_ I extracted page 19 with pdftotext. Section 6.2 says only to "verify their cryptographic integrity using sha512sum against the official release hash". It gives no command, does not say that the hashes are published next to each binary on dl.k8s.io as <binary>.sha256 and <binary>.sha512, and does not show how to compare them. The sentence is not factually wrong, but it is incomplete, and a beginner cannot carry out this CKS task from it. So the erratum is real, as a gap in instructions rather than a factual error. I could not refute it.

I checked the proposed correction against the live server:
- https://dl.k8s.io/v1.32.0/bin/linux/amd64/kubelet.sha512 returns HTTP 200.
- It holds the same hash as the canonical path https://dl.k8s.io/release/v1.32.0/bin/linux/amd64/kubelet.sha512.
- The file contains only the hex digest, with no filename, which is why the `echo "$(cat X.sha512)  X"` line is needed.
- This is the same pattern the official kubernetes.io "Install kubectl on Linux" page uses with sha256sum.

I ran the proposed commands end to end and got "kubelet: OK", so the correction works as written. Small improvements:
- Use the /release/ path the official docs use.
- Note that the check needs two spaces between the hash and the filename.
- Show how to compare a binary that is already installed.

## p.20 — Solved Lab 6, Step 1 - Harden kube-apiserver Manifest (also 6.1 table p. 19, Capstone 4 p. 38) [breaks-lab]

**Original:**
```text
#   - --anonymous-auth=false
```
**Problem:** On a kubeadm cluster, the kube-apiserver liveness, readiness and startup probes are unauthenticated httpGet calls to /livez and /readyz on :6443. With --anonymous-auth=false these probes get HTTP 401, so kubelet keeps killing kube-apiserver and the control plane flaps or never becomes Ready. Since v1.34 (AnonymousAuthConfigurableEndpoints is GA) the supported way is an AuthenticationConfiguration that allows anonymous requests only on the health endpoints. That file's 'anonymous' field cannot be combined with the --anonymous-auth flag.

**Correction:**
```text
sudo tee /etc/kubernetes/auth-config.yaml >/dev/null <<'EOF'
apiVersion: apiserver.config.k8s.io/v1
kind: AuthenticationConfiguration
anonymous:
  enabled: true
  conditions:
  - path: /livez
  - path: /readyz
  - path: /healthz
EOF
# In /etc/kubernetes/manifests/kube-apiserver.yaml (remove any --anonymous-auth flag):
#   spec.containers[0].command:
#   - --authentication-config=/etc/kubernetes/auth-config.yaml
#   - --profiling=false
#   spec.containers[0].volumeMounts:
#   - name: auth-config
#     mountPath: /etc/kubernetes/auth-config.yaml
#     readOnly: true
#   spec.volumes:
#   - name: auth-config
#     hostPath:
#       path: /etc/kubernetes/auth-config.yaml
#       type: File
# Verify: anonymous /api is refused, health endpoint still open
curl -sk https://127.0.0.1:6443/api/v1/namespaces | grep -E '"code": ?401'
curl -sk https://127.0.0.1:6443/livez   # ok
```

**Better correction (from verifier — prefer this):**
```text
sudo cp /etc/kubernetes/manifests/kube-apiserver.yaml /tmp/apiserver.bak
sudo tee /etc/kubernetes/auth-config.yaml >/dev/null <<'EOF'
apiVersion: apiserver.config.k8s.io/v1   # v1.34+; use apiserver.config.k8s.io/v1beta1 on v1.32-1.33
kind: AuthenticationConfiguration
anonymous:
  enabled: true
  conditions:
  - path: /livez
  - path: /readyz
  - path: /healthz
EOF
# Edit /etc/kubernetes/manifests/kube-apiserver.yaml. Do NOT add --anonymous-auth; it cannot be combined with the 'anonymous' field above.
#   spec.containers[0].command:
#   - --authentication-config=/etc/kubernetes/auth-config.yaml
#   - --authorization-mode=Node,RBAC
#   - --enable-admission-plugins=NodeRestriction
#   - --profiling=false
#   spec.containers[0].volumeMounts:
#   - name: auth-config
#     mountPath: /etc/kubernetes/auth-config.yaml
#     readOnly: true
#   spec.volumes:
#   - name: auth-config
#     hostPath:
#       path: /etc/kubernetes/auth-config.yaml
#       type: File
# Why not --anonymous-auth=false: kubeadm's liveness/readiness/startup probes are unauthenticated httpGet calls to /livez and /readyz; they would get 401 and kubelet would restart kube-apiserver in a loop.
sudo chmod 600 /etc/kubernetes/manifests/kube-apiserver.yaml
sudo crictl ps | grep kube-apiserver
curl -sk https://127.0.0.1:6443/api/v1/namespaces | grep -E '"code": ?401'   # anonymous refused
curl -sk https://127.0.0.1:6443/livez                                          # ok
```

_Verifier notes:_ I couldn't refute it. The erratum is real.

1) The kubeadm source (cmd/kubeadm/app/phases/controlplane/manifests.go) sets three kube-apiserver probes: liveness on /livez, readiness on /readyz and startup on /livez. All three are httpGet over HTTPS on the API server port, and none of them sends an auth header. A kubelet httpGet probe sends no credentials. With --anonymous-auth=false, the API server rejects those requests with 401 before RBAC is checked, so the binding of system:public-info-viewer never applies. Kubelet treats any status of 400 or above as a probe failure. The liveness and startup probes therefore fail and kubelet keeps restarting kube-apiserver, which is the crash loop the reviewer describes.

2) The kubernetes.io Authentication page, section "Anonymous authenticator configuration", says the feature is "Stable since Kubernetes v1.34", was first available in v1.31, and has the gate AnonymousAuthConfigurableEndpoints, which is now locked. It also says: "If you set the anonymous field in the AuthenticationConfiguration file then you cannot set the --anonymous-auth command line option." Its example uses apiVersion apiserver.config.k8s.io/v1 and anonymous.enabled: true with conditions /livez, /readyz and /healthz. It adds that only those endpoints are reachable anonymously and every other endpoint is not, even if authorization would allow it.

The proposed correction matches the official example and uses the correct flag, --authentication-config. Its hostPath mount and its 401 check against /api/v1/namespaces both work. It has two small gaps:
- Its flag list leaves out --authorization-mode=Node,RBAC and --enable-admission-plugins=NodeRestriction, which this lab also needs.
- It doesn't say that apiserver.config.k8s.io/v1 needs v1.34 or later. On v1.31 to v1.33 the file must use v1beta1, and on v1.31 the feature gate must also be turned on.

## p.20 — 6.3 Minimizing ServiceAccount & RBAC Exposure [wrong-fact]

**Original:**
```text
Restricting access to secrets, pods/exec, and roles/escalate.
```
**Problem:** 'roles/escalate' does not exist as a resource or subresource. `escalate` (and `bind`) are RBAC verbs on roles/clusterroles. `impersonate` is a separate verb on users/groups/serviceaccounts. A learner who writes resources: ["roles/escalate"] creates a rule that does nothing.

**Correction:**
```text
Restricting access to secrets, the pods/exec and pods/attach subresources, the escalate and bind verbs on roles/clusterroles, and the impersonate verb on users, groups and serviceaccounts.
```

_Verifier notes:_ I checked page 20, section 6.3. The last bullet does say "Restricting access to `secrets`, `pods/exec`, and `roles/escalate`." I could not refute the claim. The Kubernetes RBAC docs (kubernetes.io/docs/reference/access-authn-authz/rbac/, under "Privilege escalation prevention and bootstrapping") treat `escalate` and `bind` as verbs on the rbac.authorization.k8s.io resources `roles` and `clusterroles`. Their examples use `resources: ["roles"]` or `["clusterroles"]` with `verbs: ["escalate"]` or `["bind"]`. The rbac.authorization.k8s.io API group has no `roles/escalate` subresource. RBAC does not check resource names, so `resources: ["roles/escalate"]` would be accepted but would never match a real request, and the rule would do nothing. Writing it in the same `resource/subresource` form as `pods/exec` (a real subresource) makes the mistake more likely for learners. The access-authn docs also define `impersonate` as a verb on users, groups and serviceaccounts. The proposed correction is accurate. `pods/attach` is a real subresource and is just as dangerous as `pods/exec`. `escalate` and `bind` on roles and clusterroles, and `impersonate` on users, groups and serviceaccounts, are the escalation paths the Kubernetes RBAC good-practices page lists.

## p.20 — Solved Lab 6 - Step 1: Harden kube-apiserver Manifest [breaks-lab]

**Original:**
```text
# Edit /etc/kubernetes/manifests/kube-apiserver.yaml under spec.containers[0].command:
#   - --anonymous-auth=false
```
**Problem:** On kubeadm clusters, the kubelet probes kube-apiserver (/livez, /readyz) anonymously. With --anonymous-auth=false these probes get HTTP 401, the kubelet treats them as failures, and it restarts kube-apiserver over and over every few minutes. Disabling anonymous auth entirely also breaks `kubeadm join` token discovery, which reads kube-public/cluster-info anonymously. The step has no check that the API server stays up and no rollback.

**Correction:**
```text
sudo cp /etc/kubernetes/manifests/kube-apiserver.yaml /tmp/apiserver.bak
# Preferred (Kubernetes >= 1.34; 1.32-1.33 use apiVersion apiserver.config.k8s.io/v1beta1):
# allow anonymous ONLY on health endpoints
sudo mkdir -p /etc/kubernetes/auth
cat <<EOF | sudo tee /etc/kubernetes/auth/auth-config.yaml
apiVersion: apiserver.config.k8s.io/v1
kind: AuthenticationConfiguration
anonymous:
  enabled: true
  conditions:
  - path: /livez
  - path: /readyz
  - path: /healthz
EOF
# In kube-apiserver.yaml: REMOVE any --anonymous-auth flag (it cannot be combined with this file) and add
#   command:      - --authentication-config=/etc/kubernetes/auth/auth-config.yaml
#                 - --profiling=false
#                 - --authorization-mode=Node,RBAC
#                 - --enable-admission-plugins=NodeRestriction
#   volumeMounts: - {name: auth-config, mountPath: /etc/kubernetes/auth, readOnly: true}
#   volumes:      - {name: auth-config, hostPath: {path: /etc/kubernetes/auth, type: DirectoryOrCreate}}
# If a task explicitly demands --anonymous-auth=false, expect the probe restarts described above.
# Verify for 5 minutes that the API server is stable (RESTARTS/attempt count does not grow):
watch -n10 'sudo crictl ps -a --name kube-apiserver'
curl -sk https://127.0.0.1:6443/api/v1/namespaces | grep -o '"code": *40[13]'   # 401 = anonymous rejected
# ROLLBACK:
sudo cp /tmp/apiserver.bak /etc/kubernetes/manifests/kube-apiserver.yaml
```

_Verifier notes:_ I tried to refute the erratum and could not. Its main points hold up.
(1) kubeadm puts httpGet probes on the kube-apiserver static pod: livenessProbe on /livez, readinessProbe on /readyz and startupProbe on /livez, all over HTTPS on port 6443. The kubelet sends no credentials with these probes, so they reach the API server as anonymous requests. kubernetes.io (Authentication > Anonymous requests) says --anonymous-auth=false turns anonymous access off. After that the probes get 401, which is outside the 200-399 success range, and the kubelet keeps restarting the API server. The motivation section of KEP-4633 (anonymous auth configurable endpoints) names this exact health-check problem as the reason the feature exists.
(2) kubeadm token-based join discovery reads the kube-public/cluster-info ConfigMap anonymously. kubeadm grants this through an RBAC binding to system:anonymous, so turning anonymous auth off globally breaks token discovery. Only file-based discovery still works.
(3) The original step has no stability check and no rollback.
I checked the proposed correction against the kubernetes.io authentication page:
- AuthenticationConfiguration with anonymous.enabled=true and conditions on /livez, /readyz and /healthz is the documented example.
- The feature has been stable since v1.34 with apiVersion apiserver.config.k8s.io/v1. Before that it was alpha in v1.31 and beta in v1.32-1.33 using v1beta1.
- The page says --anonymous-auth cannot be set when the anonymous field is used, so the instruction to remove the flag is right.
- Static pods need the volume and volumeMount for the file, and the correction adds them.
- After the change the curl check against /api/v1/namespaces should return 401, because anonymous access is now limited to the health paths.
- The backup is kept outside the manifests directory, which is right because the kubelet would treat any manifest file there as a pod. The rollback is valid.
I found no errors in the correction.

## p.21 — Solved Lab 6, Step 3 - Disable Token Automount [missing-step]

**Original:**
```text
k patch sa audit-bot -n finance -p '{"automountServiceAccountToken": false}'
```
**Problem:** The scenario says the Pod mounts the token. Patching the ServiceAccount only affects Pods created afterwards, so the running Pod keeps its projected token until it is recreated. If the Pod spec sets automountServiceAccountToken: true explicitly, that overrides the SA setting. There is no step that recreates the Pod or verifies the mount is gone.

**Correction:**
```text
k patch sa audit-bot -n finance -p '{"automountServiceAccountToken": false}'
# Also set it on the workload and recreate the Pods (replace <deploy> with the owning Deployment)
k patch deploy <deploy> -n finance -p '{"spec":{"template":{"spec":{"automountServiceAccountToken":false}}}}'
k rollout status deploy/<deploy> -n finance
# Verify no token is mounted
k exec -n finance deploy/<deploy> -- ls /var/run/secrets/kubernetes.io/serviceaccount
# Expected: No such file or directory
```

**Better correction (from verifier — prefer this):**
```text
# Disable automatic token mounting on the ServiceAccount (affects only Pods created from now on)
k patch sa audit-bot -n finance -p '{"automountServiceAccountToken": false}'

# Find the running Pods that use audit-bot
k get pods -n finance -o jsonpath='{range .items[?(@.spec.serviceAccountName=="audit-bot")]}{.metadata.name}{"\t"}{.metadata.ownerReferences[0].kind}{"\n"}{end}'

# A) Pod owned by a Deployment: set the field in the Pod template too (the Pod spec wins over the SA), which rolls out new Pods
k patch deploy <deploy> -n finance -p '{"spec":{"template":{"spec":{"automountServiceAccountToken":false}}}}'
k rollout status deploy/<deploy> -n finance

# B) Bare Pod: the field can't be changed on a running Pod, so recreate it
k get pod <pod> -n finance -o yaml > /tmp/audit-bot-pod.yaml
# edit the file: set spec.automountServiceAccountToken: false; delete the kube-api-access-* volume and its volumeMount; delete status, uid, resourceVersion, creationTimestamp
k replace --force -f /tmp/audit-bot-pod.yaml

# Verify the token is no longer mounted (expect no output)
k get pod <new-pod> -n finance -o jsonpath='{.spec.containers[*].volumeMounts[*].mountPath}' | grep serviceaccount
# or, if the image has a shell:
k exec -n finance <new-pod> -- ls /var/run/secrets/kubernetes.io/serviceaccount
# Expected: ls: cannot access ...: No such file or directory
```

_Verifier notes:_ I couldn't refute this one. I read the text of page 21 and checked the official Kubernetes docs (kubernetes/website, configure-service-account.md, lines 73-100).

1. Finding (3) in the scenario says audit-bot's "Pod unnecessarily mounts its token". Step 3's only fix for that is `k patch sa audit-bot ... automountServiceAccountToken:false`.
2. The token volume is added by the ServiceAccount admission plugin only when a Pod is created. A Pod's volumes can't be changed afterwards. So changing the ServiceAccount does nothing to a Pod that is already running, and the token stays mounted until the Pod is recreated.
3. The docs say: "If both the ServiceAccount and the Pod's .spec specify automountServiceAccountToken, the Pod spec takes precedence." So if the Pod spec sets true, the ServiceAccount setting is overridden.
4. The guide's own section 6.3, just above the lab, says to set the field "on both the ServiceAccount and Pod spec". The lab skips the Pod spec.
5. The lab only checks RBAC with `auth can-i`. Nothing recreates the Pod or checks that the mount is gone.

So the erratum is correct.

The proposed correction is right for the Deployment case: patching the Pod template starts a rollout, and the exec/ls check works. But it assumes the Pod belongs to a Deployment, and the scenario only says "its Pod". It may be a bare Pod. In that case you can't patch the field in place: the Pod has to be exported, edited, deleted and created again. The correction also doesn't first find which Pods use audit-bot. A smaller point: the `ls` check needs a shell and `ls` in the image, so it fails on distroless images. Checking the Pod spec with jsonpath works on any image.

## p.21 — Solved Lab 6 - Step 3: Disable Token Automount [missing-step]

**Original:**
```text
# Disable automatic token mounting on the ServiceAccount
k patch sa audit-bot -n finance -p '{"automountServiceAccountToken": false}'
```
**Problem:** automountServiceAccountToken only applies when a Pod is created. The running audit-bot Pod keeps its mounted token, so the finding ("its Pod unnecessarily mounts its token") is still open after this step, and nothing checks it. Re-creating the Pod from `k get pod -o yaml` does not help either, because the export contains the kube-api-access projected volume explicitly.

**Correction:**
```text
k patch sa audit-bot -n finance -p '{"automountServiceAccountToken": false}'
# Recreate the workload so the setting takes effect
#   Deployment-owned:  k rollout restart deploy/<name> -n finance
#   Bare Pod:
k delete pod audit-bot -n finance
k run audit-bot --image=busybox:1.36 -n finance --overrides='{"spec":{"serviceAccountName":"audit-bot","automountServiceAccountToken":false}}' -- sleep 3600
k wait --for=condition=Ready pod/audit-bot -n finance --timeout=60s
k exec -n finance audit-bot -- ls /var/run/secrets/kubernetes.io/serviceaccount
# Expected: ls: ... No such file or directory
```

**Better correction (from verifier — prefer this):**
```text
# Disable automatic token mounting on the ServiceAccount (affects only Pods created from now on)
k patch sa audit-bot -n finance -p '{"automountServiceAccountToken": false}'
# The running Pod keeps its token until it is recreated. Find the Pod and what owns it:
k get pods -n finance -o custom-columns=NAME:.metadata.name,SA:.spec.serviceAccountName,OWNER:.metadata.ownerReferences[0].kind
#  Deployment-owned: also set it on the Pod template, then let the rollout replace the Pods
#    k patch deploy <name> -n finance -p '{"spec":{"template":{"spec":{"automountServiceAccountToken":false}}}}'
#    k rollout status deploy/<name> -n finance
#  Bare Pod: export it, then in pod.yaml delete the kube-api-access-* entry under spec.volumes
#  and its volumeMount in each container, set spec.automountServiceAccountToken: false,
#  and recreate the Pod from the edited file
k get pod <pod> -n finance -o yaml > pod.yaml
vi pod.yaml
k replace --force -f pod.yaml
# Verify that no token is mounted
k get pod <pod> -n finance -o jsonpath='{.spec.volumes[*].name}'   # no kube-api-access-*
k exec -n finance <pod> -- ls /var/run/secrets/kubernetes.io/serviceaccount
# Expected: ls: ... No such file or directory
```

_Verifier notes:_ The claim holds. On page 21, Lab 6 finding (3) says audit-bot's "Pod unnecessarily mounts its token", but Step 3 only patches the ServiceAccount and then runs `auth can-i` checks, which test RBAC and not the mount.

The official docs (kubernetes.io/docs/reference/access-authn-authz/service-accounts-admin/, "ServiceAccount admission controller") say the controller "acts synchronously to modify pods as they are created". It adds the token volume and volumeMount only if neither the ServiceAccount's nor the Pod's automountServiceAccountToken is false. Pods that already exist are not changed. Pod spec.volumes cannot be changed on a running Pod, so the running audit-bot Pod keeps its token until it is recreated.

The reviewer is also right about the export. `k get pod -o yaml` writes out the kube-api-access-xxxxx projected volume and its volumeMount explicitly. The admission controller does not remove existing volumes, so re-applying that file brings the token back unless they are stripped out.

The proposed correction has two flaws:
- It invents the Pod spec. It recreates the Pod with `k run ... --image=busybox:1.36 -- sleep 3600`, but the lab never gives the Pod's image or command, so this would replace the real workload with a different one.
- It does not first find out who owns the Pod (a Deployment or a bare Pod).

Its idea is right (recreate the Pod, then check that the token directory is gone), but it should keep the existing spec, remove the token volume, and then check.

## p.22 — 7.2 Kernel-Level Confinement: AppArmor & Seccomp [wrong-fact]

**Original:**
```text
Unconfined (default if unset—unsafe), RuntimeDefault (blocks ~44 dangerous syscalls such as reboot, kexec_load, and ptrace)
```
**Problem:** (1) ptrace is not blocked by the container runtime's default seccomp profile on kernels 4.8 and newer (the moby/containerd profile allows it with a minKernel 4.8 condition). Tracing other processes is prevented by the missing CAP_SYS_PTRACE capability, not by seccomp. (2) 'Unconfined is the default' is only true unless the kubelet's seccompDefault: true setting (GA since v1.27) is enabled, in which case RuntimeDefault becomes the node default.

**Correction:**
```text
Unconfined (the default when unset, unless the kubelet runs with seccompDefault: true, GA since v1.27, which makes RuntimeDefault the default), RuntimeDefault (the container runtime's default profile, which blocks dozens of dangerous syscalls such as kexec_load, init_module/delete_module, open_by_handle_at and keyctl, and reboot unless CAP_SYS_BOOT is granted)
```

**Better correction (from verifier — prefer this):**
```text
Unconfined (no seccomp filter. This is the default when no profile is set, unless the kubelet runs with seccompDefault: true, GA since v1.27, which makes RuntimeDefault the node default. Privileged containers always run Unconfined), RuntimeDefault (the container runtime's default profile, which denies around 44 of 300+ syscalls. kexec_load and keyctl are always denied. reboot, init_module/delete_module and open_by_handle_at are denied unless the container has CAP_SYS_BOOT, CAP_SYS_MODULE or CAP_DAC_READ_SEARCH respectively. ptrace is allowed on kernels 4.8 and newer, and tracing other processes is limited by the missing CAP_SYS_PTRACE capability, not by seccomp)
```

_Verifier notes:_ I tried to refute both points and could not.

(1) ptrace is not blocked. The moby default seccomp profile (github.com/moby/profiles, seccomp/default.json) allows ptrace, together with process_vm_readv and process_vm_writev, in an unconditional rule with minKernel "4.8". There is also a second rule for it gated on CAP_SYS_PTRACE. containerd's default profile copies this. Docker's own seccomp docs say ptrace is "blocked in Linux kernel versions before 4.8", so on any current node seccomp lets ptrace through. Tracing other processes is in practice stopped by the missing CAP_SYS_PTRACE capability. Calling ptrace a syscall that RuntimeDefault blocks is wrong. The rest of the original holds: kexec_load is not in any allow rule, so the default SCMP_ACT_ERRNO action denies it, and reboot is denied unless CAP_SYS_BOOT is granted.

(2) "Unconfined is the default" is incomplete. Kubernetes runs pods Unconfined only when no profile is set and the kubelet's seccompDefault is off. seccompDefault (KEP-2413) became GA in v1.27; when it is on, RuntimeDefault becomes the node default. Note: the copy of the kubernetes.io seccomp tutorial I fetched was cut off before that section and still called it beta, so the GA status comes from KEP-2413 and the v1.27 release, not that page. Privileged containers always run Unconfined.

Problems with the proposed correction: it is mostly right, but it is inconsistent. It notes that reboot depends on a capability, yet in the moby profile init_module, finit_module and delete_module are also allowed when CAP_SYS_MODULE is granted, and open_by_handle_at when CAP_DAC_READ_SEARCH is granted. Only kexec_load and keyctl are denied whatever capabilities the container has. Two smaller points: privileged containers always run Unconfined, whatever the setting, and the "around 44 syscalls" figure comes from Docker's documentation and is fine to keep as an approximation.

## p.24 — 8.2 Encrypting Secrets at Rest in etcd [outdated]

**Original:**
```text
Therefore, placing aescbc first and identity: {} second allows seamless migration ... after which every Secret in etcd is stored as AES-CBC ciphertext.
```
**Problem:** The guide presents aescbc as the recommended provider. The official Kubernetes docs (Encrypting Confidential Data at Rest) rate aescbc 'Weak' and say it is 'Not recommended due to CBC's vulnerability to padding oracle attacks. Key material accessible from control plane host.' The recommended option is KMS v2, stable since v1.29. aescbc is still fine for exam tasks that name it, but must not be taught as the best practice.

**Correction:**
```text
Exam tasks often ask for aescbc, so learn its syntax, but know its limits. The Kubernetes docs rate aescbc as Weak (CBC padding-oracle risk, key stored on the control-plane host) and do not recommend it. For production, use the kms v2 provider (stable since v1.29, AES-GCM data keys wrapped by an external KMS). secretbox is a stronger local-key alternative. Keep identity: {} last only during migration, then remove it once all Secrets have been rewritten.
```

**Better correction (from verifier — prefer this):**
```text
Keep the original sentence (it is accurate) and add: "aescbc is used here because CKS tasks and the official walkthrough use it, so learn its syntax, but know its limits. The Kubernetes docs (Encrypting Confidential Data at Rest) rate aescbc as Weak and do not recommend it: CBC is open to padding-oracle attacks, and the key sits in a file on the control-plane host. aesgcm is also not recommended unless keys are rotated automatically. For production, use the kms v2 provider (stable since v1.29; AES-GCM data keys wrapped by a key-encryption key held in an external KMS). secretbox (XSalsa20-Poly1305) is rated Strong and is the better local-key option, but the docs warn it may not pass strict compliance reviews. Keep identity: {} last only during migration. After every Secret has been rewritten (kubectl get secrets -A -o json | kubectl replace -f -), remove identity and restart each kube-apiserver so plaintext can no longer be read."
```

_Verifier notes:_ I checked the claim against the official docs and could not refute it. The PDF itself is only partly at fault: what it states is true, but it leaves out something important.

Official source: https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/ (fetched 2026-11-28). Its "Available providers" table says:
- aescbc: "Weak", "Not recommended due to CBC's vulnerability to padding oracle attacks. Key material accessible from control plane host."
- aesgcm: "Not recommended for use except when an automated key rotation scheme is implemented."
- kms v1: deprecated since v1.28.
- kms v2: "Strongest", "Fast", DEKs (AES-GCM) wrapped by KEKs in an external KMS, "A good choice if using a third party tool for key management. Available as stable from Kubernetes v1.29."
- secretbox (XSalsa20 and Poly1305): "Strong", "Faster", with the caveat "Uses relatively new encryption technologies that may not be considered acceptable in environments that require high levels of review. Key material accessible from control plane host."

The docs also say: "Once all Secrets in your cluster are encrypted, you can remove the identity part of the encryption configuration", with the line marked "# REMOVE THIS LINE". The section is "Prevent plain text retrieval".

What the PDF says (pages 24-25, from pdftotext): the sentence quoted from section 8.2 is technically correct. The first provider encrypts writes, all providers are tried on reads, and identity as the fallback allows migration. The docs' own walkthrough uses the same aescbc + identity pattern, so the sentence has no factual error.

The problem is an omission. Across the whole 39-page "Administration & Security" guide, aescbc is the only encryption provider taught: section 8.2, Lab 8, the prefix check and the summary table. kms, kms v2, secretbox and aesgcm never appear, there is no warning that the docs rate aescbc Weak and not recommended, and the guide never says to remove identity after the migration. So the reviewer's word "recommended" overstates it a little, since the PDF never uses that word. But teaching aescbc as the only method in a security guide, with no caveat, does present it as the approach to use. For a course aimed at beginners this is a real best-practice gap worth an erratum.

The proposed correction checks out: aescbc is rated Weak and not recommended, for the padding-oracle risk and the key sitting on the control-plane host. kms v2 has been stable since v1.29 and uses AES-GCM DEKs wrapped by an external KMS. secretbox is rated higher (Strong vs Weak). Removing identity after the rewrite matches the docs. Two small gaps: it drops the docs' own caveat on secretbox, and it does not say the original sentence is accurate as written. The better_correction adds both.

## p.24 — 8.1 Pod Security Standards (PSS) & Admission (PSA) [wrong-fact]

**Original:**
```text
Pod Security Admission is a built-in admission controller configured purely through namespace labels
```
**Problem:** Not purely through labels. PSA can also be configured cluster-wide with an AdmissionConfiguration file passed through --admission-control-config-file (PodSecurity plugin: defaults for enforce/audit/warn plus exemptions for usernames, runtimeClasses and namespaces). This is a documented CKS-relevant mechanism.

**Correction:**
```text
Pod Security Admission is a built-in admission controller (enabled by default since v1.25). Per-namespace levels are set with labels (pod-security.kubernetes.io/<mode>=<level>). Cluster-wide defaults and exemptions are set in an AdmissionConfiguration (plugin name PodSecurity) passed to kube-apiserver with --admission-control-config-file.
```

**Better correction (from verifier — prefer this):**
```text
Pod Security Admission is a built-in admission controller. It was on by default as beta from v1.23 and became stable (GA) in v1.25. Each namespace sets its own levels with labels: pod-security.kubernetes.io/<mode>=<level>, plus an optional <mode>-version label, where mode is enforce, audit or warn. Cluster-wide defaults (used when a namespace has no labels) and exemptions (by username, runtimeClass or namespace) are set in a separate file. That file is an AdmissionConfiguration with a plugin named PodSecurity whose configuration is a PodSecurityConfiguration (pod-security.admission.config.k8s.io/v1), and it is passed to kube-apiserver with --admission-control-config-file.
```

_Verifier notes:_ The claim holds up, so the erratum is real. The official page "Enforce Pod Security Standards by Configuring the Built-in Admission Controller" (kubernetes.io/docs/tasks/configure-pod-container/enforce-standards-admission-controller/) shows a second way to configure Pod Security Admission (PSA), beyond labels. It is an AdmissionConfiguration (apiserver.config.k8s.io/v1) with a plugin named PodSecurity. That plugin holds a PodSecurityConfiguration (pod-security.admission.config.k8s.io/v1, available from v1.25) with two parts: `defaults` (enforce/audit/warn and their -version fields, used when a namespace has no labels) and `exemptions` (usernames, runtimeClasses, namespaces). The file is passed to kube-apiserver with --admission-control-config-file. The PSA concept page says namespace labels set the per-namespace level, and adds: "Exemptions can be statically configured in the Admission Controller configuration." So "configured purely through namespace labels" is wrong. The proposed correction is right except for one detail. "Enabled by default since v1.25" is inaccurate: PSA was alpha in v1.22, beta and on by default in v1.23, and stable (GA) in v1.25. The docs page states this history itself.

## p.27 — Solved Lab 8, Step 4 - Deploy a fully compliant hardened Pod [breaks-lab]

**Original:**
```text
      volumeMounts:
        - name: cache
          mountPath: /var/cache/nginx
        - name: run
          mountPath: /var/run
```
**Problem:** nginxinc/nginx-unprivileged moves its pid file to /tmp/nginx.pid and all temp paths to /tmp (proxy_temp, client_temp, fastcgi_temp, uwsgi_temp, scgi_temp). With readOnlyRootFilesystem: true and no writable /tmp, nginx fails with 'open() "/tmp/nginx.pid" failed (30: Read-only file system)' and the Pod goes into CrashLoopBackOff instead of '1/1 Running'. The /var/cache/nginx and /var/run mounts are the ones the stock nginx image needs, not this image. (Capstone 3 mounts /tmp correctly.)

**Correction:**
```text
      volumeMounts:
        - name: tmp
          mountPath: /tmp
  volumes:
    - name: tmp
      emptyDir: {}
```

_Verifier notes:_ I could not refute the claim. The upstream nginx-unprivileged Dockerfile (github.com/nginx/docker-nginx-unprivileged, stable/debian/Dockerfile, around lines 141-143) changes nginx.conf so that:
- the pid file moves from /var/run/nginx.pid to /tmp/nginx.pid (`sed -i 's,\(/var\)\{0\,1\}/run/nginx.pid,/tmp/nginx.pid,'`);
- these lines are added to the http block: `proxy_temp_path /tmp/proxy_temp; client_body_temp_path /tmp/client_temp; fastcgi_temp_path /tmp/fastcgi_temp; uwsgi_temp_path /tmp/uwsgi_temp; scgi_temp_path /tmp/scgi_temp;`.

The image has no VOLUME for /tmp, so /tmp sits on the container's root filesystem. This Dockerfile change goes back years, well before 1.26 (released 2024), so the 1.26 tag works the same way. I could not fetch the 1.26 tag's Dockerfile because GitHub rate-limited me, so that version claim rests on the main-branch Dockerfile plus how long the change has been there.

On page 27 the Pod sets readOnlyRootFilesystem: true and mounts emptyDirs only at /var/cache/nginx and /var/run. Those are the paths the stock nginx image writes to, not the ones this image uses. /tmp stays read-only, so nginx cannot create its temp directories or its pid file. The container exits, the Pod goes into CrashLoopBackOff, and it never reaches the documented "1/1 Running".

One small inaccuracy in the claim: nginx creates its temp paths before it writes the pid file, so the first error is more likely `mkdir() "/tmp/proxy_temp" failed (30: Read-only file system)` than the pid-file error the reviewer quotes. Either way the Pod fails, and the substance of the claim stands.

The proposed correction (one emptyDir mounted at /tmp in place of the cache and run mounts) is correct:
- An emptyDir is world-writable, so runAsUser 10001 (not the image's built-in UID 101) can write to it.
- The image listens on 8080, so no extra capabilities are needed.
- The entrypoint scripts that try to edit /etc/nginx/conf.d only log and skip when it is read-only.
- The Pod already satisfies the restricted Pod Security profile.

It also matches how Capstone 3 mounts /tmp. No better correction is needed.

## p.27 — Solved Lab 8 Step 4 - pay-svc restricted Pod [breaks-lab]

**Original:**
```text
readOnlyRootFilesystem: true
...
        - name: cache
          mountPath: /var/cache/nginx
        - name: run
          mountPath: /var/run
```
**Problem:** The nginxinc/nginx-unprivileged image moves its PID file and all temp paths (client_body, proxy, fastcgi, uwsgi, scgi) to /tmp. With readOnlyRootFilesystem: true and no writable /tmp, nginx cannot create /tmp/nginx.pid and the Pod goes into CrashLoopBackOff instead of the expected '1/1 Running'. Capstone 3 on p.37 mounts /tmp correctly, so the two labs contradict each other.

**Correction:**
```text
      volumeMounts:
        - name: tmp
          mountPath: /tmp
  volumes:
    - name: tmp
      emptyDir: {}
# nginx-unprivileged writes its PID file and temp files to /tmp; /tmp must be writable when the root filesystem is read-only.
```

**Better correction (from verifier — prefer this):**
```text
    volumeMounts:
        - name: tmp
          mountPath: /tmp            # nginx-unprivileged writes /tmp/nginx.pid and /tmp/*_temp here
        - name: cache
          mountPath: /var/cache/nginx
        - name: run
          mountPath: /var/run
  volumes:
    - name: tmp
      emptyDir: {}
    - name: cache
      emptyDir: {}
    - name: run
      emptyDir: {}
# The nginxinc/nginx-unprivileged image moves its PID file and its client_body/proxy/fastcgi/uwsgi/scgi temp paths to /tmp. With readOnlyRootFilesystem: true, /tmp must be a writable volume or nginx exits at startup (CrashLoopBackOff). The /var/cache/nginx and /var/run mounts are optional for this image; mounting /tmp alone is enough, as Capstone 3 shows.
```

_Verifier notes:_ I couldn't refute this one, so the erratum is real.

1. **What page 27 actually has.** The pay-svc Pod uses `nginxinc/nginx-unprivileged:1.26` with `readOnlyRootFilesystem: true`. Its only writable emptyDir mounts are `/var/cache/nginx` and `/var/run`. Nothing is mounted at `/tmp`.

2. **What the image does.** I checked the official Dockerfile in the nginx/docker-nginx-unprivileged repo (stable/debian and mainline/debian). It rewrites the nginx config so that:
   - the PID file moves from `/var/run/nginx.pid` (or `/run/nginx.pid`) to `/tmp/nginx.pid`;
   - inside the `http` block it adds `proxy_temp_path /tmp/proxy_temp`, `client_body_temp_path /tmp/client_temp`, `fastcgi_temp_path /tmp/fastcgi_temp`, `uwsgi_temp_path /tmp/uwsgi_temp` and `scgi_temp_path /tmp/scgi_temp`;
   - `/etc/init.d/nginx` also uses `/tmp/nginx.pid`.
   This has been in the image's build for years, so it also applies to the 1.26 tag.

3. **Why the Pod fails.** nginx creates its temp directories and writes the PID file at startup. With `/tmp` on a read-only root filesystem, it exits with a "Read-only file system" error. The Pod goes into CrashLoopBackOff, not the "pay-svc 1/1 Running" the guide expects. The `/var/run` and `/var/cache/nginx` mounts don't help, because this image no longer writes to those paths.

4. **The contradiction is real.** Capstone 3 on page 37 uses the same image with `readOnlyRootFilesystem: true` but mounts an emptyDir (`tmp-vol`) at `/tmp`, so it's correct and page 27 isn't.

**The proposed correction works.** Mounting an emptyDir at `/tmp` covers the PID file and all five temp paths. emptyDir is writable by any user, so it works with `runAsUser: 10001` even though the image's default user is 101. The entrypoint scripts still run: the IPv6 script finds `/etc/nginx/conf.d/default.conf` read-only and skips itself, and the envsubst and worker-process scripts only act when templates or env vars are set. The fix still meets the Restricted Pod Security standard.

It's only unclear whether the `/tmp` mount replaces the existing mounts or goes alongside them. Either works, because `/var/cache/nginx` and `/var/run` aren't needed with this image. Capstone 3 proves that `/tmp` alone is enough. Keeping all three is the smallest change to the printed lab, so the improved correction below adds `/tmp` next to them.

## p.27 — Solved Lab 8 - Step 4: Deploy a Compliant Pod (pay-svc) [breaks-lab]

**Original:**
```text
        readOnlyRootFilesystem: true
...
      volumeMounts:
        - name: cache
          mountPath: /var/cache/nginx
        - name: run
          mountPath: /var/run
```
**Problem:** nginxinc/nginx-unprivileged writes its PID file and all temp paths to /tmp (its Dockerfile rewrites nginx.conf to /tmp/nginx.pid and /tmp/*_temp). /tmp is not mounted writable, so with readOnlyRootFilesystem nginx fails with "open() /tmp/nginx.pid failed (30: Read-only file system)". The Pod ends up in CrashLoopBackOff instead of the expected 1/1 Running.

**Correction:**
```text
apiVersion: v1
kind: Pod
metadata:
  name: pay-svc
  namespace: payments
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 10001
    seccompProfile:
      type: RuntimeDefault
  containers:
    - name: app
      image: nginxinc/nginx-unprivileged:1.26
      securityContext:
        allowPrivilegeEscalation: false
        readOnlyRootFilesystem: true
        capabilities:
          drop:
            - ALL
      volumeMounts:
        - name: tmp
          mountPath: /tmp
  volumes:
    - name: tmp
      emptyDir: {}
# Verify
k wait --for=condition=Ready pod/pay-svc -n payments --timeout=60s
k logs pay-svc -n payments | grep -i 'read-only' || echo 'no RO errors'
```

_Verifier notes:_ I couldn't refute the claim, so it stands. I checked the upstream Dockerfile for nginxinc/docker-nginx-unprivileged (stable/debian, lines 141-143). It runs sed to rewrite the PID path in nginx.conf to /tmp/nginx.pid, and it inserts proxy_temp_path, client_body_temp_path, fastcgi_temp_path, uwsgi_temp_path and scgi_temp_path, all pointing to /tmp/*_temp, into the http block. It also changes the init script's PIDFILE default to /tmp/nginx.pid. Page 27 of the PDF shows the full manifest, and it mounts emptyDirs only at /var/cache/nginx and /var/run. /tmp is never mounted, and readOnlyRootFilesystem is true. So nginx cannot create /tmp/nginx.pid or the /tmp/*_temp directories at startup, fails with "Read-only file system" and exits. The container goes into CrashLoopBackOff, not the "1/1 Running" the book expects. The /var/run and /var/cache/nginx mounts do no harm, but this image never uses them.

I also checked the proposed fix. A single emptyDir mounted at /tmp is enough. emptyDir is world-writable by default, so runAsUser 10001 works even though the image's own UID is 101. All the temp paths are overridden to /tmp, so nothing is written under /var/cache/nginx. The entrypoint script 10-listen-on-ipv6-by-default.sh exits 0 when it cannot write to default.conf (line 27: "can not modify ... (read-only file system?)"), so that doesn't stop startup either. The log files are symlinks to stdout and stderr, which is fine. The pod sets no readinessProbe, so it becomes Ready as soon as nginx is running, and the `k wait` and `k logs` checks should pass. The correction is valid as proposed. It could keep the original cache and run mounts too, but they aren't needed.

## p.28 — 9.2 Vulnerability Scanning & SBOM Generation (Trivy) [breaks-lab]

**Original:**
```text
trivy image --severity HIGH,CRITICAL --ignore-unfixed nginx:1.25
```
**Problem:** Trivy is never installed. Supply-chain safety point: on 19 March 2026 the Trivy release v0.69.4 (GitHub, deb and rpm) was a malicious build (GHSA-69fq-xp46-6x23), and the Docker Hub images 0.69.4, 0.69.5 and 0.69.6 were also compromised. A supply-chain chapter should not have learners install a scanner without checking its version. The first run also downloads the vulnerability database, which needs internet access and takes time. Without that warning the scan looks like it has hung.

**Correction:**
```text
sudo apt-get install -y wget gnupg
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | sudo tee /etc/apt/sources.list.d/trivy.list
sudo apt-get update && sudo apt-get install -y trivy
trivy --version        # must NOT be 0.69.4; never pull aquasec/trivy:0.69.4, 0.69.5 or 0.69.6
trivy image --download-db-only     # first-time DB download (needs internet)
trivy image --severity HIGH,CRITICAL --ignore-unfixed nginx:1.25
```

_Verifier notes:_ I could not refute it. Each part of the claim checks out.
(1) The PDF never installs Trivy. Searching the full text, Trivy appears only in section 9.2 (page 28), in Solved Lab 9 and in the milestone list. Nothing installs it and nothing checks its version.
(2) The official advisory GHSA-69fq-xp46-6x23 (github.com/aquasecurity/trivy/security/advisories, also filed as CVE-2026-33634) confirms the supply-chain facts. Trivy v0.69.4 was malicious on 2026-03-19 between 18:22 and about 21:42 UTC. It reached the GitHub release binaries, the deb/rpm packages, get.trivy.dev, and the GHCR, ECR Public and Docker Hub images (tags 0.69.4 and latest). Docker Hub alone also served malicious 0.69.5 and 0.69.6 on 2026-03-22/23. The safe versions are v0.69.2 and v0.69.3.
(3) On its first run Trivy downloads the vulnerability database, which needs internet access. The proposed warning about this is fair.
The proposed correction is correct. Its apt steps match the official installation.md in the aquasecurity/trivy repo: the key from aquasecurity.github.io/trivy-repo/deb/public.key, dearmored to /usr/share/keyrings/trivy.gpg, and the repo line 'deb [signed-by=...] https://aquasecurity.github.io/trivy-repo/deb generic main'. The only difference is that it uses tee instead of tee -a, which does not change the result. `trivy image --download-db-only` is a valid flag. The version-check comment is also accurate. In the real CKS exam Trivy is already installed, but a course aimed at beginners still needs the install step, so this does not weaken the erratum.

## p.29 — Solved Lab 9, Part B - Hardened Multi-Stage Distroless Dockerfile [outdated]

**Original:**
```text
FROM golang:1.23-alpine AS builder
```
**Problem:** Go 1.23 has been end-of-life since August 2025 and receives no security fixes, which is wrong for a supply-chain hardening lab. The golang image sets GOTOOLCHAIN=local, so any go.mod declaring 'go 1.24' or newer fails with 'go.mod requires go >= 1.24 (running go 1.23; GOTOOLCHAIN=local)'.

**Correction:**
```text
FROM golang:1.26-alpine AS builder
```

_Verifier notes:_ I tried to refute this and couldn't. Both parts of the claim check out against official sources.

1. **Go 1.23 is end-of-life.** go.dev/doc/devel/release says "Each major Go release is supported until there are two newer major releases." Go 1.23 came out on 2024-08-13 and its last patch was go1.23.12 on 2025-08-06. Go 1.25 came out on 2025-08-12, which was the second newer release, so 1.23 stopped getting fixes in August 2025. As of 2026-11-28 the supported releases are Go 1.27 (released 2026-08-19, latest go1.27.4) and Go 1.26 (released 2026-02-10, latest go1.26.11). Using an unsupported toolchain in a supply-chain hardening lab is a real problem.

2. **The official golang image refuses newer go.mod files.** The docker-library/golang Dockerfile-linux.template contains `ENV GOTOOLCHAIN=local`, with the comment "don't auto-upgrade the gotoolchain" and a link to issue #472. With that setting, Go 1.23 won't download a newer toolchain, so a go.mod that says `go 1.24` or later fails with "go.mod requires go >= 1.24 (running go 1.23.x; GOTOOLCHAIN=local)". The claim shortens the version in that message to "1.23", which is a cosmetic difference.

**The proposed fix is correct.** golang:1.26-alpine is a supported release and builds any go.mod up to 1.26. Go 1.26 stays supported until Go 1.28 ships, expected around February 2027. golang:1.27-alpine is newer and supported longer, but it isn't required, so the proposed fix stands as written. No better_correction is needed.

## p.29 — Solved Lab 9 Part B - Hardened Multi-Stage Distroless Dockerfile [outdated]

**Original:**
```text
FROM golang:1.23-alpine AS builder
...
FROM gcr.io/distroless/static-debian12:nonroot
```
**Problem:** In a supply-chain-security lab, the builder image is an end-of-life toolchain. Go 1.23 has received no security fixes since Go 1.25 shipped (Aug 2025), so a Trivy scan of this builder would flag it. Distroless also ships Debian 13 based images (static-debian13), and debian12 images are now the older line.

**Correction:**
```text
FROM golang:1.26-alpine AS builder   # use a currently supported Go release (the two newest minor versions)
...
FROM gcr.io/distroless/static-debian13:nonroot
```

_Verifier notes:_ The erratum holds up. I tried to refute it against official sources and could not.

Go:
- The release history at go.dev/doc/devel/release lists go1.23.0 on 2024-08-13, go1.25.0 on 2025-08-12, go1.26.0 on 2026-02-10 and go1.27.0 on 2026-08-19.
- Go's policy is: "Each major Go release is supported until there are two newer major releases."
- So Go 1.23 lost support when Go 1.25 shipped in August 2025. A builder image pinned to `golang:1.23-alpine` is an unsupported toolchain, and in a supply-chain-security lab that is a fair thing to flag.

Distroless:
- The GoogleContainerTools/distroless README says the images are based on Debian 13 (trixie).
- It lists `gcr.io/distroless/static-debian13` with tags latest, nonroot, debug and debug-nonroot.
- It names no debian12 images, says any other tags are deprecated and no longer updated, and says unversioned names now resolve to debian13.
- So `static-debian12` is the older line, as the erratum says.

The proposed correction:
- On 2026-11-28 the supported Go releases are 1.27 and 1.26. `golang:1.26-alpine` is therefore supported, and should stay so until Go 1.28 (expected around February 2027). Its comment, "use a currently supported Go release (the two newest minor versions)", is accurate.
- `gcr.io/distroless/static-debian13:nonroot` is a valid published image and tag.

The correction is right as written. `golang:1.27-alpine` would stay supported about six months longer, but that is optional, not a fix.

## p.29 — Solved Lab 9 - Part B: Hardened Multi-Stage Distroless Dockerfile [missing-step]

**Original:**
```text
FROM golang:1.23-alpine AS builder
...
ENTRYPOINT ["/api-server"]
EOF
```
**Problem:** The lab stops after writing the file. There is no build, no check that the result runs as non-root, and no rescan. kubeadm nodes have only containerd, with no docker or buildah, so the learner also needs to know where to build. golang:1.23 has been out of support since August 2025.

**Correction:**
```text
# Build on a machine with Docker or Podman (kubeadm nodes only have containerd)
# Use a currently supported Go image in the FROM line (see https://go.dev/doc/devel/release)
docker build -f Dockerfile.hardened -t api-server:hardened .
docker image inspect api-server:hardened --format '{{.Config.User}}'   # 65532:65532
docker run --rm --entrypoint sh api-server:hardened || echo 'no shell - as intended'
trivy image --severity HIGH,CRITICAL api-server:hardened
```

**Better correction (from verifier — prefer this):**
```text
# Use a supported Go toolchain. As of Nov 2026 that is 1.26 or 1.27 (see https://go.dev/doc/devel/release)
sed -i 's/^FROM golang:1.23-alpine AS builder/FROM golang:1.27-alpine AS builder/' Dockerfile.hardened

# Build on a workstation with Docker or Podman. kubeadm nodes only run containerd: crictl/ctr cannot build images.
# --platform matches the GOARCH=amd64 in the Dockerfile, even on an arm64 machine
docker build --platform linux/amd64 -f Dockerfile.hardened -t api-server:hardened .

# Verify the hardening
docker image inspect api-server:hardened --format '{{.Config.User}}'     # expect 65532:65532
docker run --rm --entrypoint sh api-server:hardened || echo 'no shell - as intended'
docker image ls api-server:hardened                                       # expect a few MB, not hundreds

# Rescan. The base image and the Go stdlib embedded in the binary should show no HIGH/CRITICAL findings
trivy image --severity HIGH,CRITICAL api-server:hardened

# Optional, without a registry: load the image into a node's containerd
docker save api-server:hardened | ssh <node> 'sudo ctr -n k8s.io images import -'
```

_Verifier notes:_ I tried to refute it and couldn't. Page 29, Part B ends at the heredoc EOF and the lab moves straight on to Part C. Nothing builds the image, checks that it runs as non-root without a shell, or rescans it, even though Part A of the same lab is a Trivy exercise. The facts in the claim are correct. (1) Go supports a major release until two newer ones are out (go.dev/doc/devel/release). Go 1.25 came out on 2025-08-12, which ended support for 1.23. On 2026-11-28 the supported lines are 1.26 (latest 1.26.11) and 1.27 (latest 1.27.4, released 2026-08-19). (2) Trivy reads the Go version embedded in a binary and reports standard-library CVEs against it (trivy.dev, Go coverage page). `-ldflags "-s -w"` strips symbol and DWARF data but not the build info, so a binary built with 1.23 shows the unfixed stdlib CVEs published since 1.23 went out of support. The 'hardened' image would therefore not scan clean in the lab's own Trivy check. (3) kubeadm does not install Docker or an image builder. Its usual runtime is containerd, and crictl and ctr cannot build Dockerfiles, so the learner does need to be told where to build. The proposed correction mostly works. `{{.Config.User}}` returns 65532:65532 because of the USER line. `docker run --entrypoint sh` fails with 'executable file not found', so the echo fires as intended. `trivy image` scans images in the local Docker daemon. Two gaps remain. It only links the Go release page instead of pinning a supported tag. And GOARCH=amd64 is hard-coded, so on an arm64 build host (for example Apple Silicon) the final image needs `--platform linux/amd64` to match. A note on getting the image onto a node without a registry would also help beginners.

## p.30 — Solved Lab 9, Part C - Fail-Closed ImagePolicyWebhook Configuration [missing-step]

**Original:**
```text
cat <<EOF | sudo tee /etc/kubernetes/epconfig/admission_config.yaml
```
**Problem:** (1) /etc/kubernetes/epconfig does not exist on a fresh kubeadm node, so tee fails with 'No such file or directory'. (2) The referenced /etc/kubernetes/epconfig/webhook_kubeconfig.yaml is never created. When ImagePolicyWebhook is enabled and that file is missing, kube-apiserver fails to start ('couldn't init admission plugin "ImagePolicyWebhook"'). If the kubeconfig exists but the backend is unreachable, defaultAllow: false rejects every Pod creation. A reachable webhook backend is required.

**Correction:**
```text
sudo mkdir -p /etc/kubernetes/epconfig
sudo tee /etc/kubernetes/epconfig/webhook_kubeconfig.yaml >/dev/null <<'EOF'
apiVersion: v1
kind: Config
clusters:
- name: image-checker
  cluster:
    certificate-authority: /etc/kubernetes/epconfig/webhook-ca.crt
    server: https://image-checker.example.internal:8443/image_policy
contexts:
- name: image-checker
  context:
    cluster: image-checker
    user: kube-apiserver
current-context: image-checker
users:
- name: kube-apiserver
  user:
    client-certificate: /etc/kubernetes/epconfig/apiserver-client.crt
    client-key: /etc/kubernetes/epconfig/apiserver-client.key
EOF
# then write admission_config.yaml as shown, and in kube-apiserver.yaml add:
#   - --enable-admission-plugins=NodeRestriction,ImagePolicyWebhook
#   - --admission-control-config-file=/etc/kubernetes/epconfig/admission_config.yaml
#   volumeMounts:  - {name: epconfig, mountPath: /etc/kubernetes/epconfig, readOnly: true}
#   volumes:       - {name: epconfig, hostPath: {path: /etc/kubernetes/epconfig, type: Directory}}
```

**Better correction (from verifier — prefer this):**
```text
sudo mkdir -p /etc/kubernetes/epconfig
# Prerequisite: a reachable ImagePolicy webhook backend (HTTPS) and its CA cert, plus a client cert/key the apiserver uses to authenticate to it, copied into /etc/kubernetes/epconfig/. (In the CKS exam these files are usually pre-provided; check with: ls /etc/kubernetes/epconfig.) The apiserver will NOT start if any file referenced below is missing.
sudo tee /etc/kubernetes/epconfig/webhook_kubeconfig.yaml >/dev/null <<'EOF'
apiVersion: v1
kind: Config
clusters:
- name: image-checker
  cluster:
    certificate-authority: /etc/kubernetes/epconfig/webhook-ca.crt
    server: https://image-checker.example.internal:8443/image_policy   # replace with the real backend URL
contexts:
- name: image-checker
  context:
    cluster: image-checker
    user: kube-apiserver
current-context: image-checker
users:
- name: kube-apiserver
  user:
    client-certificate: /etc/kubernetes/epconfig/apiserver-client.crt
    client-key: /etc/kubernetes/epconfig/apiserver-client.key
EOF
# then write admission_config.yaml exactly as shown in the lab, back up /etc/kubernetes/manifests/kube-apiserver.yaml to /tmp/, and in it add:
#   - --enable-admission-plugins=NodeRestriction,ImagePolicyWebhook
#   - --admission-control-config-file=/etc/kubernetes/epconfig/admission_config.yaml
#   volumeMounts:  - {name: epconfig, mountPath: /etc/kubernetes/epconfig, readOnly: true}
#   volumes:       - {name: epconfig, hostPath: {path: /etc/kubernetes/epconfig, type: Directory}}
# Note: with defaultAllow: false, if the backend is unreachable or returns an error, ALL Pod creates/updates are denied (fail-closed). Verify with: sudo crictl ps | grep kube-apiserver; then create a test pod.
```

_Verifier notes:_ I tried to refute this and could not. I read page 30 directly. Part C of Solved Lab 9 runs `cat <<EOF | sudo tee /etc/kubernetes/epconfig/admission_config.yaml` without creating the directory first. kubeadm does not create /etc/kubernetes/epconfig, so on a fresh node tee fails with "No such file or directory". Lab 10 on page 31 does run `sudo mkdir -p` before its tee, so the omission here is inconsistent with the rest of the book. The lab also points `kubeConfigFile` at /etc/kubernetes/epconfig/webhook_kubeconfig.yaml, but nothing in the lab creates that file.

The upstream source confirms what happens next. In plugin/pkg/admission/imagepolicy/admission.go, NewImagePolicyWebhook calls `webhook.LoadKubeconfig(whConfig.KubeConfigFile, nil)` and returns the error unchanged if loading fails. A failed plugin init stops kube-apiserver from starting. Once the file does load, `webhookError` with `defaultAllow: false` returns `admission.NewForbidden` whenever the backend call fails: a request error, a non-2xx status, or a response that cannot be decoded. So with no reachable backend, every Pod create or update is rejected. Both parts of the claim are correct.

One caveat: CKS exam and killer.sh tasks usually stage /etc/kubernetes/epconfig and the webhook kubeconfig in advance. The lab never states that precondition, though, and the course is aimed at beginners, so the commands as written fail on a self-built cluster.

The proposed correction is mostly right. It adds the missing mkdir, and its kubeconfig layout (cluster with certificate-authority and server, user with client-certificate and client-key) matches the kubernetes.io example; the extra context and current-context are harmless. The flags and the volumeMount and hostPath (type Directory) are correct. It is incomplete in two ways. First, kubeconfig loading checks that the referenced CA, client cert and key files exist, so the apiserver still won't start unless those files are present. Second, the image-checker URL is a placeholder, and a real reachable backend is required, or every Pod is denied. The better_correction below adds both points.

## p.30 — Solved Lab 9 - Part C: Fail-Closed ImagePolicyWebhook Configuration [breaks-lab]

**Original:**
```text
kubeConfigFile: /etc/kubernetes/epconfig/webhook_kubeconfig.yaml
...
# Ensure /etc/kubernetes/epconfig is mounted as a readOnly hostPath volume.
```
**Problem:** This step can take the cluster down. webhook_kubeconfig.yaml is never created, and kube-apiserver will not start with a missing kubeConfigFile. The volume and volumeMount YAML is not given, and the epconfig directory is never created (`tee` fails). There is no rollback. Even when configured correctly, defaultAllow: false with an unreachable webhook rejects EVERY new Pod in EVERY namespace, including kube-system (CoreDNS, DaemonSets). The book does not warn about this.

**Correction:**
```text
sudo mkdir -p /etc/kubernetes/epconfig
sudo cp /etc/kubernetes/manifests/kube-apiserver.yaml /tmp/apiserver-ipw.bak
# Webhook kubeconfig MUST exist before the API server restarts (lab version: no real backend)
cat <<EOF | sudo tee /etc/kubernetes/epconfig/webhook_kubeconfig.yaml
apiVersion: v1
kind: Config
clusters:
- name: image-checker
  cluster:
    insecure-skip-tls-verify: true        # lab only; real setups use certificate-authority
    server: https://127.0.0.1:1234/image_policy
contexts:
- name: image-checker
  context:
    cluster: image-checker
    user: api-server
current-context: image-checker
users:
- name: api-server
  user: {}
EOF
# (write admission_config.yaml as shown)
# kube-apiserver.yaml:
#   command:      - --enable-admission-plugins=NodeRestriction,ImagePolicyWebhook
#                 - --admission-control-config-file=/etc/kubernetes/epconfig/admission_config.yaml
#   volumeMounts: - {name: epconfig, mountPath: /etc/kubernetes/epconfig, readOnly: true}
#   volumes:      - {name: epconfig, hostPath: {path: /etc/kubernetes/epconfig, type: DirectoryOrCreate}}
watch -n2 'sudo crictl ps -a --name kube-apiserver'      # wait for Running
k run ipw-test --image=nginx:1.26        # Expected: Error from server (Forbidden) - webhook unreachable, fail-closed
# WARNING: while this is active NO new Pod can start anywhere in the cluster.
# ROLLBACK when done practising:
sudo cp /tmp/apiserver-ipw.bak /etc/kubernetes/manifests/kube-apiserver.yaml
```

_Verifier notes:_ I read page 30 of the PDF. Part C writes admission_config.yaml with `sudo tee` into /etc/kubernetes/epconfig/, but nothing earlier creates that directory. On a fresh node `tee` fails with "No such file or directory". The webhook_kubeconfig.yaml that the config points to is never written. The required hostPath volume and volumeMount appear only as a comment ("Ensure ... is mounted"), with no YAML. The kube-apiserver manifest is not backed up first, even though Lab 10 on the next page says to always back it up. There is no rollback.

I checked the upstream source, kubernetes/kubernetes plugin/pkg/admission/imagepolicy/admission.go:
- `NewImagePolicyWebhook` calls `webhook.LoadKubeconfig(KubeConfigFile)` and returns its error. That loader goes through clientcmd, which fails when the file is missing. The plugin then fails to initialise and kube-apiserver does not start. The static pod crash-loops and the API is down.
- `Validate` only skips non-pod resources and subresources other than ephemeralcontainers/dynamic. It has no exemption for namespaces, kube-system or mirror pods.
- When the webhook call fails and defaultAllow is false, `webhookError` returns `admission.NewForbidden`. So every new Pod in every namespace is rejected while the backend is unreachable, including CoreDNS and DaemonSet replacements. Pods that are already running are not affected.

The book gives no warning about this. Every part of the claim holds up.

The proposed correction is also correct:
- It creates the directory and backs up the manifest outside the manifests directory.
- It writes a valid webhook kubeconfig (clusters, contexts, current-context and users; insecure-skip-tls-verify is accepted).
- It uses the documented inline `configuration.imagePolicy` form of AdmissionConfiguration.
- It adds a readOnly volumeMount and a DirectoryOrCreate hostPath volume, waits for the apiserver, and expects Forbidden from the unreachable webhook.
- It includes the warning and a rollback by copying the backup back.

One small caveat: the reader should add ImagePolicyWebhook to the existing --enable-admission-plugins flag rather than add a second copy of the flag. That does not make the correction wrong.

## p.31 — Solved Lab 10, Part A - Audit policy [wrong-fact]

**Original:**
```text
  - level: RequestResponse
    namespaces: ["prod"]
    resources:
      - group: ""
        resources: ["pods", "configmaps"]
```
**Problem:** The scenario asks for ConfigMap and Pod mutations at RequestResponse. With no 'verbs', this rule also logs every get, list and watch on pods and configmaps in prod at RequestResponse, including full response bodies. That does not match the task and floods the log.

**Correction:**
```text
  - level: RequestResponse
    namespaces: ["prod"]
    verbs: ["create", "update", "patch", "delete", "deletecollection"]
    resources:
      - group: ""
        resources: ["pods", "configmaps"]
```

_Verifier notes:_ The erratum is real. On page 31, Lab 10 Part A asks for "ConfigMap and Pod mutations in namespace prod at RequestResponse level, and all other events at Metadata level." The book's rule leaves out `verbs`. The official audit.k8s.io/v1 API reference (kubernetes.io/docs/reference/config-api/apiserver-audit.v1/, PolicyRule) says: "verbs: The verbs that match this rule. An empty list implies every verb." So that rule also matches get, list and watch on pods and configmaps in prod. Rules are checked in order and the first match wins, so those reads are logged at RequestResponse, with full response bodies (for example whole pod lists and configmap data). They should fall through to the final Metadata rule instead. The policy therefore does not do what the task asks, and it makes the log much larger.

The proposed correction is right. It adds `verbs: ["create", "update", "patch", "delete", "deletecollection"]`. These are the standard kube-apiserver write verbs, and every one is valid in an audit PolicyRule. Reads on these resources then reach the final `- level: Metadata` catch-all, which is what the scenario requires. The Secrets rule stays first, so Secrets are still logged at Metadata only.

One optional detail: `resources: ["pods"]` matches only the pods resource and not its subresources. The same reference says "pods matches pods... pods/* matches all subresources of pods". So writes to pods/status, pods/eviction, pods/binding or pods/exec are not raised to RequestResponse. That is a common and acceptable reading of "Pod mutations" for the exam. To cover those writes as well, add "pods/*" to the resource list. This is not required, so the correction stands as proposed.

## p.33 — Solved Lab 10, Part B - Custom Falco Rule [breaks-lab]

**Original:**
```text
  output: >

ALERT_SHADOW,%evt.time,%user.uid,%container.id,%container.name,%proc.name,%fd.name
  priority: CRITICAL
EOF

# Validate syntax and restart Falco
sudo falco --validate /etc/falco/falco_rules.local.yaml
```
**Problem:** (1) As printed, the output string starts at column 0 under 'output: >', so the folded scalar is empty and the rules file is invalid YAML. (2) Validating falco_rules.local.yaml alone fails, because the macros it uses ('open_read', 'container') are defined in /etc/falco/falco_rules.yaml, which is not loaded. Falco reports an undefined macro. Both files must be passed to --validate.

**Correction:**
```text
cat <<'EOF' | sudo tee /etc/falco/falco_rules.local.yaml
- rule: Container Read Shadow File
  desc: Detect any container process attempting to read /etc/shadow
  condition: >
    open_read and container and fd.name = /etc/shadow
  output: >
    ALERT_SHADOW,%evt.time,%user.uid,%container.id,%container.name,%proc.name,%fd.name
  priority: CRITICAL
EOF

sudo falco -V /etc/falco/falco_rules.yaml -V /etc/falco/falco_rules.local.yaml
sudo systemctl restart falco
```

_Verifier notes:_ Both parts of the claim hold up.

(1) YAML layout. I rendered page 33 as an image. In the printed lab, the line "ALERT_SHADOW,%evt.time,...,%fd.name" sits at column 0, after a blank line under "  output: >". It is probably a line-wrap artifact, since the indented line was too long for the page. Either way, a reader who copies it gets invalid YAML. The folded scalar ends with no content, and a column-0 plain scalar then appears inside a block sequence whose items start with "- ". The YAML parser rejects this, so the rules file is broken as printed.

(2) Validating only the local file. Falco source, falcosecurity/falco master:
- userspace/engine/rule_loader_compiler.cpp collects unresolved macro references. It throws the error "Undefined macro '<name>' used in filter." (THROW(true, ...)), so this is an error, not a warning.
- userspace/falco/app/actions/validate_rules_files.cpp loads only the files given with -V/--validate, one after another, in the same engine.
- The help text in options.cpp says -V "can be passed multiple times to validate multiple files."

The local rule's condition uses the macros open_read and container, which are defined in /etc/falco/falco_rules.yaml. So `falco --validate /etc/falco/falco_rules.local.yaml` on its own fails with "Undefined macro 'open_read' used in filter." Passing falco_rules.yaml first and the local file second fixes this.

The proposed correction is correct. It indents the output string under "output: >", which makes the YAML valid. The quoted heredoc ('EOF') also stops the shell from expanding anything in the rule. It validates both files in order with -V, then restarts Falco.

## p.33 — Solved Lab 10, Part B - Identify owning Deployment [minor]

**Original:**
```text
k describe pod rogue-app-7b9d4f6c8-x2k9p -n prod | grep "Controlled By"
```
**Problem:** A Deployment Pod is controlled by its ReplicaSet, so this prints 'Controlled By: ReplicaSet/rogue-app-7b9d4f6c8', not the Deployment. The Deployment name is then guessed. To actually trace the owner you have to follow the ReplicaSet's ownerReference.

**Correction:**
```text
RS=$(k get pod rogue-app-7b9d4f6c8-x2k9p -n prod -o jsonpath='{.metadata.ownerReferences[0].name}')
DEPLOY=$(k get rs "$RS" -n prod -o jsonpath='{.metadata.ownerReferences[0].name}')
echo "$DEPLOY"
k scale deploy "$DEPLOY" --replicas=0 -n prod
```

**Better correction (from verifier — prefer this):**
```text
# The Pod's controller is a ReplicaSet; the ReplicaSet's controller is the Deployment
k describe pod rogue-app-7b9d4f6c8-x2k9p -n prod | grep "Controlled By"   # -> ReplicaSet/rogue-app-7b9d4f6c8
k describe rs rogue-app-7b9d4f6c8 -n prod | grep "Controlled By"          # -> Deployment/rogue-app

# Scriptable form (follows the controller ownerReference, not index 0)
RS=$(k get pod rogue-app-7b9d4f6c8-x2k9p -n prod -o jsonpath='{.metadata.ownerReferences[?(@.controller==true)].name}')
DEPLOY=$(k get rs "$RS" -n prod -o jsonpath='{.metadata.ownerReferences[?(@.controller==true)].name}')
echo "$DEPLOY"
k scale deploy "$DEPLOY" --replicas=0 -n prod
k get pods -n prod -l app=rogue-app
```

_Verifier notes:_ I could not refute this. Page 33 has the comment "From the control plane, identify owning Deployment and contain the breach", followed by `k describe pod rogue-app-7b9d4f6c8-x2k9p -n prod | grep "Controlled By"` and then `k scale deploy rogue-app --replicas=0 -n prod`.

**Why the claim holds**
- In kubectl's describe code (staging/src/k8s.io/kubectl/pkg/describe/describe.go), the "Controlled By" line is built from the pod's own controller reference (`metav1.GetControllerOf(pod)`) and printed as `Kind/Name`.
- The Kubernetes Deployment docs say a Deployment creates a ReplicaSet named `<deployment>-<pod-template-hash>`, and that ReplicaSet creates the Pods. So a Deployment's Pod has the ReplicaSet as its controller.
- The grep therefore prints `Controlled By:  ReplicaSet/rogue-app-7b9d4f6c8`, not the Deployment.
- The Deployment name `rogue-app` used in the scale command comes from the naming convention (remove the hash), not from the command shown. The step does not actually do what its comment promises, and it would mislead a learner when names do not follow the pattern.

**Severity:** low. In the normal case the convention gives the right Deployment name, so the scale command still works. It is a teaching error, not a broken command.

**Is the proposed correction right?** Yes, in practice. Reading the Pod's ownerReference gives the ReplicaSet, and reading the ReplicaSet's ownerReference gives the Deployment. One weakness: `ownerReferences[0]` assumes the controller is the first entry. It is safer to pick the entry where `controller==true`, which is what kubectl itself looks for. It also helps to keep the describe-based version, because that is the fastest option in the exam.

## p.33 — High-Speed kubectl Command Matrix - Expose Deployment as NodePort [minor]

**Original:**
```text
k expose deploy app --port=80 --target-port=8080 --type=NodePort
```
**Problem:** The 'app' Deployment created one row above runs nginx:1.26, which listens on 80. targetPort 8080 sends traffic to a port nothing listens on, so the Service gets endpoints but every connection is refused.

**Correction:**
```text
k expose deploy app --port=80 --target-port=80 --type=NodePort
```

_Verifier notes:_ I checked page 33 of the PDF. The row directly above the expose command is `k create deploy app --image=nginx:1.26 --replicas=3`. The stock nginx image listens on port 80 by default: its default.conf contains `listen 80`, and the image's Dockerfile has EXPOSE 80. Nothing in that deployment changes the port.

The kubectl reference for `kubectl expose` describes `--target-port` as the "Name or number for the port on the container that the service should direct traffic to". So `--target-port=8080` sends Service traffic to container port 8080, where nothing is listening.

The pods have no readiness probe, so they become Ready and show up as Service endpoints. kube-proxy forwards traffic to podIP:8080, and the pod's network stack answers with a TCP RST, which the client sees as connection refused. That matches the reviewer's description, so the erratum is real.

The proposed correction, `k expose deploy app --port=80 --target-port=80 --type=NodePort`, is correct. The kubectl docs also say the target port defaults to the value of `--port` when it is not given. That means `k expose deploy app --port=80 --type=NodePort` does the same thing and is shorter, but the explicit form is valid and arguably clearer for teaching.

## p.33 — Solved Lab 10 - Part B: Custom Falco Rule & Incident Containment [breaks-lab]

**Original:**
```text
# On the worker node where Falco runs, write the custom rule
cat <<EOF | sudo tee /etc/falco/falco_rules.local.yaml
...
sudo systemctl restart falco
...
sudo journalctl -u falco -f | grep ALERT_SHADOW
```
**Problem:** Falco is never installed. It only sees system calls on the node it runs on, so it must be installed on every worker or on whichever node runs the rogue Pod. The package installs falco-modern-bpf.service (or falco-kmod.service). `falco.service` exists only as an alias once that unit is enabled, so the commands fail on a fresh install. The lab never creates rogue-app in prod and never triggers the rule, so no alert ever appears. The tee also overwrites any existing local rules without warning.

**Correction:**
```text
# On EVERY worker node: install Falco with the modern eBPF driver
curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | sudo gpg --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" | sudo tee /etc/apt/sources.list.d/falcosecurity.list
sudo apt-get update -y
sudo env FALCO_DRIVER_CHOICE=modern_ebpf apt-get install -y falco
sudo systemctl enable --now falco-modern-bpf.service
sudo systemctl is-active falco-modern-bpf          # active
# Back up, write the rule (as shown), validate, restart
sudo cp /etc/falco/falco_rules.local.yaml /tmp/falco_rules.local.yaml.bak
sudo falco --validate /etc/falco/falco_rules.local.yaml
sudo systemctl restart falco-modern-bpf
# SETUP + trigger (from the control plane)
k create ns prod
k create deploy rogue-app --image=nginx:1.26 -n prod
k get pod -n prod -l app=rogue-app -o wide       # note NODE - watch Falco on THAT node
k exec -n prod deploy/rogue-app -- cat /etc/shadow
# On that node:
sudo journalctl -u falco-modern-bpf -f | grep ALERT_SHADOW
```

**Better correction (from verifier — prefer this):**
```text
# PREREQUISITE (lab only; the CKS exam gives you Falco already installed). Run on EVERY worker node:
curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | sudo gpg --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" | sudo tee /etc/apt/sources.list.d/falcosecurity.list
sudo apt-get update -y
sudo env FALCO_DRIVER_CHOICE=modern_ebpf apt-get install -y falco
sudo systemctl enable --now falco-modern-bpf.service   # no-op if the installer already enabled it; also creates the falco.service alias
sudo systemctl is-active falco-modern-bpf              # expect: active

# On every worker: back up, then write the rule (heredoc as shown in the original)
sudo cp /etc/falco/falco_rules.local.yaml /etc/falco/falco_rules.local.yaml.bak
cat <<EOF | sudo tee /etc/falco/falco_rules.local.yaml
...rule as shown...
EOF
# Validate WITH the default rules file, because open_read and container are macros defined there
sudo falco -V /etc/falco/falco_rules.yaml -V /etc/falco/falco_rules.local.yaml
sudo systemctl restart falco-modern-bpf

# SETUP + trigger (from the control plane)
k create ns prod
k create deploy rogue-app --image=nginx:1.26 -n prod
k rollout status deploy/rogue-app -n prod
k get pod -n prod -l app=rogue-app -o wide       # note NODE; watch Falco on THAT node
# On that node, in a second terminal, start watching first:
sudo journalctl -u falco-modern-bpf -f | grep ALERT_SHADOW
# Then trigger from the control plane:
k exec -n prod deploy/rogue-app -- cat /etc/shadow
# Continue with crictl inspect <container-id> on that node, then describe/scale from the control plane as in the original.
```

_Verifier notes:_ I checked the PDF text and the Falco documentation and source. Most of the claim holds.

From the PDF (pages 30-33):
- Nothing in the guide installs Falco. Section 10.1 only describes it, and Part B starts with "On the worker node where Falco runs".
- The guide never creates rogue-app or the prod namespace. "rogue" first appears in the sample alert output.
- The guide never reads /etc/shadow, so the rule can never fire and the shown alert never appears. A beginner cannot reproduce this "solved" lab. The real CKS exam gives you Falco already installed, but this course is for people practising from zero.

From falco.org/docs/setup/packages and scripts/systemd/falco-modern-bpf.service on GitHub:
- The package installs these units: falco-kmod.service, falco-modern-bpf.service, falco-custom.service, falco-kmod-inject.service and falcoctl-artifact-follow.service.
- Each driver unit has `Alias=falco.service` under [Install]. The docs say that enabling one of them "also creates a new alias/service called falco.service". So the claim about the alias is correct.
- The claim that the commands fail on a fresh install goes too far. After the dialog install, or with FALCO_DRIVER_CHOICE=kmod or modern_ebpf, the unit is enabled and `systemctl restart falco` works.
- The unit sets `StandardOutput=null`, so alerts reach the journal only through syslog_output, which is on by default. Using the real unit name is safer.
- The point about tee overwriting the file is minor, but true.

The proposed correction is mostly right:
- The repository key, keyring path and deb line match the official docs.
- `sudo env FALCO_DRIVER_CHOICE=modern_ebpf` is the documented variable, and the env form survives sudo.
- The unit names are correct.

It has one gap. It keeps `falco --validate /etc/falco/falco_rules.local.yaml` on its own. In Falco's options.cpp, -V "read[s] the contents of the specified <rules_file> file(s)" and "can be passed multiple times". The local rule uses the `open_read` and `container` macros, which are defined in /etc/falco/falco_rules.yaml. I expect validating the local file alone to fail with an undefined-macro error, but I did not run it. The better correction validates both files together. It also adds a check that the rule loaded, and notes that `enable --now` is redundant once FALCO_DRIVER_CHOICE has enabled the unit.

## p.34 — High-Speed kubectl Command Matrix - Find highest CPU Pod [missing-step]

**Original:**
```text
k top pods -A --sort-by=cpu
```
**Problem:** `kubectl top` needs metrics-server, which this book never installs. On a kubeadm cluster it returns "error: Metrics API not available".

**Correction:**
```text
# Requires metrics-server (see Lab 2 Step 3 prerequisite). Check first:
k get apiservice v1beta1.metrics.k8s.io     # AVAILABLE must be True
k top pods -A --sort-by=cpu
```

**Better correction (from verifier — prefer this):**
```text
# Prerequisite: kubectl top needs the Metrics API (metrics-server). kubeadm does NOT install it.
# The CKA/CKS exam clusters usually have it already; your own kubeadm lab needs it installed.
k get apiservice v1beta1.metrics.k8s.io      # AVAILABLE must be True
# If it is missing (kubectl top prints "error: Metrics API not available"), install it:
k apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
# kubeadm kubelets use self-signed serving certs. For a LAB ONLY, let metrics-server skip verification:
k -n kube-system patch deploy metrics-server --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
# (Production: set serverTLSBootstrap: true in the KubeletConfiguration and approve the CSRs with k certificate approve)
k -n kube-system rollout status deploy metrics-server
k top pods -A --sort-by=cpu
```

_Verifier notes:_ I could not refute this. Checked against the book itself:
- Searching the full extracted text found metrics-server mentioned once, in 2.3 "Autoscaling with HPA" (line 286). The book says the HPA "queries metrics-server" but gives no install step. Neither Solved Lab 2 nor the setup sections install it.
- The book's lab environment is a kubeadm cluster (line 72 and the 1.3 upgrade section).

Checked against official sources:
- kubectl source (kubernetes/kubectl pkg/cmd/top/top_pod.go): RunTopPod returns errors.New("Metrics API not available") when SupportedMetricsAPIVersionAvailable finds no metrics.k8s.io group among the server's API groups. The error the reviewer quotes is the real one.
- kubeadm does not deploy metrics-server. The kubeadm-certs page (kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-certs/) says the kubelet serving certificate kubeadm deploys is self-signed by default, so a connection from metrics-server to a kubelet "cannot be secured with TLS". On a plain kubeadm cluster, a stock metrics-server install therefore also needs signed kubelet serving certificates (serverTLSBootstrap: true plus CSR approval) or the lab-only --kubelet-insecure-tls flag. Without one of these it never becomes Available.

Caveat: the real CKA/CKS exam clusters usually have metrics-server installed already, so the command itself is fine there. The erratum is about a missing prerequisite in this book and its kubeadm labs, not a wrong command. The same gap breaks Lab 2's HPA (it would show <unknown>).

Problem with the proposed correction: the check command is correct (k get apiservice v1beta1.metrics.k8s.io, AVAILABLE=True). But it points to a "Lab 2 Step 3 prerequisite" that does not exist in the book. So it is not self-contained, and it does not say how to install metrics-server on kubeadm. A better correction is given below.

## p.35 — Capstone Scenario 1 - Step-by-Step Solution (worker upgrade) [breaks-lab]

**Original:**
```text
ssh worker-1
sudo apt-mark unhold kubeadm
sudo apt-get update && sudo apt-get install -y kubeadm=1.32.0-1.1
```
**Problem:** Same per-minor repo problem on the worker. The worker's /etc/apt/sources.list.d/kubernetes.list still points at the old minor, so kubeadm/kubelet/kubectl 1.32.0-1.1 cannot be found.

**Correction:**
```text
ssh worker-1
sudo sed -i 's|/v1.31/|/v1.32/|' /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
sudo apt-mark unhold kubeadm
sudo apt-get install -y kubeadm=1.32.0-1.1
sudo apt-mark hold kubeadm
sudo kubeadm upgrade node
```

_Verifier notes:_ I tried to refute the erratum and could not. Page 35 shows the worker-upgrade solution going straight to `apt-mark unhold kubeadm` and `apt-get install -y kubeadm=1.32.0-1.1`, with nothing that switches the package repository. The version string 1.32.0-1.1 uses the pkgs.k8s.io package format.

Two official kubernetes.io pages support the claim:

- "Upgrading Linux nodes" (tasks/administer-cluster/kubeadm/upgrading-linux-nodes) says: "If you're using the community-owned package repositories (pkgs.k8s.io), you need to enable the package repository for the desired Kubernetes minor release." This step comes before upgrading kubeadm on each node.
- "Changing the Kubernetes package repository" says "there's a dedicated package repository for each Kubernetes minor version." It tells the reader to edit /etc/apt/sources.list.d/kubernetes.list and change `https://pkgs.k8s.io/core:/stable:/v1.XX/deb/ /` to the next minor version.

So a worker still on the v1.31 repo cannot find kubeadm, kubelet or kubectl 1.32.0-1.1. Changing the repo on the control plane does not change it on the worker, because each node has its own sources file.

The proposed correction is correct:
- The sed pattern `/v1.31/` matches the documented line format.
- apt keeps one fixed keyring (signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg) for every version, so the key does not need replacing.
- `apt-get update` before installing, and `kubeadm upgrade node` afterwards, both match the docs.

One caveat: the docs say the file "could have a different name" on some systems, so the reader should check the name first. The existing kubelet/kubectl lines that follow stay valid once the repo is switched. A minor optional improvement, not needed for the fix: current docs upgrade kubectl together with kubeadm.

## p.35 — Capstone Scenario 1 - Patch Deployment checkout with required podAntiAffinity [breaks-lab]

**Original:**
```text
k patch deploy checkout --patch-file checkout-patch.yaml
k rollout status deploy/checkout
```
**Problem:** The patch triggers a rolling update. With 2 replicas the defaults give maxSurge=1 and maxUnavailable=0, so a third Pod is created. Under the required anti-affinity it needs a node that runs no app=checkout Pod. With two workers that both run an old Pod, the surge Pod stays Pending and 'rollout status' never finishes. On the book's own 2-node lab (1 tainted control plane + 1 worker) even the 2 final replicas cannot be placed. You need at least 2 schedulable workers and a strategy that removes an old Pod before adding a new one.

**Correction:**
```text
# Requires >= 2 schedulable worker nodes
cat <<EOF > checkout-patch.yaml
spec:
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 0
      maxUnavailable: 1
  template:
    spec:
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - labelSelector:
                matchLabels:
                  app: checkout
              topologyKey: kubernetes.io/hostname
EOF
k patch deploy checkout --patch-file checkout-patch.yaml
k rollout status deploy/checkout
k get pods -l app=checkout -o wide
```

_Verifier notes:_ I couldn't refute the erratum, so it stands. I extracted page 35 of the PDF. Step 4 of Capstone Scenario 1 adds only `template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution` (app=checkout, topologyKey kubernetes.io/hostname) to a 2-replica Deployment. It does not change the rollout strategy.

The checks below are reasoned from the documented behaviour on kubernetes.io; I did not fetch the pages again during this run.

1. **Default surge values.** The Deployment docs give RollingUpdate defaults of maxSurge=25% (rounded up) and maxUnavailable=25% (rounded down). With 2 replicas that is maxSurge=1 and maxUnavailable=0, so a third Pod must be created and become Ready before any old Pod is removed.

2. **Why the surge Pod cannot be placed.** A required anti-affinity term on the incoming Pod is checked against every Pod already on a node that matches the selector. The old Pods carry app=checkout even though they have no anti-affinity themselves.
   - With exactly two schedulable workers each running an old Pod, the surge Pod has nowhere to go and stays Pending.
   - The scenario's own drain may leave both old Pods on one worker. The surge Pod then lands on the freshly uncordoned worker-1, and one old Pod is scaled down. The second new Pod then finds both workers holding an app=checkout Pod, and the rollout stalls again.
   - At least three workers would be needed for the default strategy to finish.

3. **The book's own lab.** Its "Local Practice Environment" section suggests "two Ubuntu 22.04/24.04 cloud instances bootstrapped via kubeadm". That gives one control plane, which kubeadm taints NoSchedule, and one worker. So even the two final replicas cannot both be scheduled there.

One small inaccuracy in the claim: `rollout status` does not hang forever. It exits with an error once progressDeadlineSeconds (default 600s) is exceeded. The rollout still fails.

**The proposed correction is valid.**
- maxSurge=0 with maxUnavailable=1 is allowed, because only both being 0 is rejected.
- A strategic-merge patch of `spec.strategy` together with the template affinity is accepted.
- With two schedulable workers, each step deletes one old Pod before creating a new one. That leaves a hostname with no app=checkout Pod, so every new Pod can be scheduled.
- A new Pod may sit Pending briefly until the terminating old Pod is fully removed, because the scheduler still counts it for anti-affinity. It then schedules.
- The "Requires >= 2 schedulable worker nodes" comment is accurate.
- Trade-off: capacity drops to one replica during the rollout. That is unavoidable on two nodes with strict one-per-node spreading.

No better correction is needed.

## p.36 — Capstone Scenario 2, step 1-2 (also 5.1 Diagnostic Matrix p. 17) [outdated]

**Original:**
```text
k get endpoints billing-svc -n billing
```
**Problem:** The core v1 Endpoints API is deprecated since Kubernetes v1.33. kubectl prints 'Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice'. EndpointSlices are what kube-proxy actually consumes.

**Correction:**
```text
k get endpointslices -n billing -l kubernetes.io/service-name=billing-svc -o wide
```

**Better correction (from verifier — prefer this):**
```text
k get endpointslices -n billing -l kubernetes.io/service-name=billing-svc -o wide   # preferred; the legacy 'k get endpoints billing-svc -n billing' still works but prints a deprecation warning on v1.33+
```

_Verifier notes:_ I couldn't refute this. The official Kubernetes blog post "Kubernetes v1.33: Continuing the transition from Endpoints to EndpointSlices" (https://kubernetes.io/blog/2025/04/24/endpoints-deprecation/) supports each factual point. It says the core v1 Endpoints API is deprecated as of v1.33, and it shows the exact warning kubectl prints: "Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice". It also says new Service features are built only on EndpointSlices. kube-proxy has read EndpointSlices rather than Endpoints since roughly v1.19-v1.21.

The claim needs one qualification. This is a deprecation, not a removal. No removal date has been set, and `k get endpoints billing-svc -n billing` still works on current clusters; it just prints the warning. The original command is outdated rather than broken. Even so, a CKA/CKS guide written for 2026 exam versions (v1.34+) that teaches a deprecated API as its main diagnostic step is a real erratum.

The proposed correction is valid. The same blog post recommends the label selector `kubernetes.io/service-name=<svc>`, plural `endpointslices` is an accepted resource name, `-n` sets the namespace, and `-o wide` works on any `kubectl get`. It should also say that the old command still runs, because students will meet it in older material and on older clusters.

## p.37 — Capstone Scenario 3 - Step-by-Step Solution [wrong-fact]

**Original:**
```text
# 1. Export current Deployment and rewrite hardened spec
cat <<EOF | k apply -f -
```
**Problem:** The comment says export, but nothing is exported: a new spec is typed from scratch and applied over a live object whose spec is unknown. (a) If the existing selector differs from app: legacy-api, apply fails because spec.selector is immutable. (b) If the existing container has a different name, client-side apply merges containers by name, so the old root container with NET_ADMIN stays in the Pod alongside the new one. (c) The solution swaps the workload's image for nginx-unprivileged, which replaces the application instead of hardening it.

**Correction:**
```text
k get deploy legacy-api -n core -o yaml > legacy-api.yaml
cp legacy-api.yaml /tmp/legacy-api.bak.yaml
# Edit legacy-api.yaml, keeping the existing selector, labels, container name and image, and set:
#   spec.template.spec.automountServiceAccountToken: false
#   spec.template.spec.securityContext: {runAsNonRoot: true, runAsUser: 10001, seccompProfile: {type: RuntimeDefault}}
#   containers[*].securityContext: {allowPrivilegeEscalation: false, readOnlyRootFilesystem: true, privileged: false, capabilities: {drop: ["ALL"]}}   # remove add: [NET_ADMIN]
#   containers[*].volumeMounts: [{name: tmp-vol, mountPath: /tmp}]
#   volumes: [{name: tmp-vol, emptyDir: {}}]
k replace -f legacy-api.yaml
k rollout status deploy/legacy-api -n core
```

**Better correction (from verifier — prefer this):**
```text
# 1. Export the live Deployment, back it up, and harden it in place
k get deploy legacy-api -n core -o yaml > legacy-api.yaml
cp legacy-api.yaml /tmp/legacy-api.bak.yaml
# Edit legacy-api.yaml. Do NOT change spec.selector, template labels, container names or image.
#   spec.template.spec.automountServiceAccountToken: false
#   spec.template.spec.securityContext: {runAsNonRoot: true, runAsUser: 10001, seccompProfile: {type: RuntimeDefault}}
#   for every entry in containers[] and initContainers[]:
#     securityContext: {allowPrivilegeEscalation: false, readOnlyRootFilesystem: true, privileged: false, capabilities: {drop: ["ALL"]}}   # delete add: [NET_ADMIN]
#     volumeMounts: append {name: tmp-vol, mountPath: /tmp}
#   volumes: append {name: tmp-vol, emptyDir: {}}
#   remove anything the restricted profile forbids: hostNetwork/hostPID/hostIPC: true, hostPath volumes, hostPort
k replace -f legacy-api.yaml
k rollout status deploy/legacy-api -n core
# If the existing image cannot run as UID 10001 or with a read-only root FS, swap in a non-root build of the SAME application, not an unrelated image.
```

_Verifier notes:_ I extracted page 37 of the PDF. Step 1's comment reads "# 1. Export current Deployment and rewrite hardened spec", and the code under it is only a `cat <<EOF | k apply -f -` heredoc. That heredoc is a full Deployment typed from scratch: selector app: legacy-api, one container named "api", image nginxinc/nginx-unprivileged:1.26. Nothing is exported. The scenario text on page 36 never gives the live object's selector, container name or image, so the claim's main point holds: the comment says "export", and the solution blindly overwrites a live object whose spec is unknown.

Sub-claims:
(a) Correct. Under apps/v1, Deployment spec.selector is immutable. The kubernetes.io declarative-config page says an apply that changes the selector is rejected. If the live selector differs, step 1 fails.
(b) Only true in some cases. Client-side apply does a three-way merge and matches containers by name. If the original object was created with `kubectl apply`, a container that is in last-applied-configuration but missing from the new file is deleted, so the old root container would be removed. The old container stays alongside the new "api" one only when the live object has no last-applied annotation, for example when it was made with `kubectl create`. In that case the pod still has root and NET_ADMIN, it is rejected once restricted PSA is enforced, and the rollout stalls. The risk is real, but not unconditional as the reviewer states it.
(c) Correct as a criticism. The task is to harden legacy-api, and swapping in nginx-unprivileged replaces the workload rather than securing it.

The proposed correction is mostly sound. `get -o yaml` > edit > `kubectl replace` is the standard way to edit an object safely. Replace accepts the exported resourceVersion, metadata and status, and it keeps the selector, container names and image. The edits it lists meet the restricted Pod Security Standard: runAsNonRoot, a non-zero runAsUser, seccomp RuntimeDefault, allowPrivilegeEscalation false, capabilities drop ALL with no add, and emptyDir as an allowed volume type.

Gaps in the correction:
- During the edit it should also remove any other restricted-PSS violations in the live spec: hostNetwork, hostPID, hostIPC, hostPath volumes, hostPort, and privileged: true.
- It sets the pod-level settings but should also make sure every container, including initContainers, gets the container-level securityContext.
- Keeping the legacy image may not work with runAsUser 10001 and readOnlyRootFilesystem if the app needs root or writes outside /tmp. In that case a non-root build of the same app is needed, not a different application.
- Steps 2 and 3 (the PSA label and verification) stay as they are.

## p.38 — Capstone Scenario 4, step 4 - Verify fresh Secret writes are encrypted [wrong-fact]

**Original:**
```text
  --key=/etc/kubernetes/pki/etcd/server.key | strings | head -n 1
# Expected Prefix: k8s:enc:aescbc:v1:key1:
```
**Problem:** 'etcdctl get' prints the key on line 1 and the value on line 2. The first line from strings is '/registry/secrets/default/verify-enc', not the encryption prefix, so the check as written never shows the expected output.

**Correction:**
```text
sudo ETCDCTL_API=3 etcdctl get /registry/secrets/default/verify-enc --print-value-only \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key | head -c 23; echo
# Expected: k8s:enc:aescbc:v1:key1:
```

_Verifier notes:_ I could not refute it. In etcd's source (etcdctl/ctlv3/command/util.go, printKV), the default "simple" output of `etcdctl get` runs fmt.Println(key) before fmt.Println(value) unless --print-value-only is set. So the first line of output is the key, `/registry/secrets/default/verify-enc`, which is all printable text. Piping it through `strings | head -n 1` therefore always prints the key path and never the `k8s:enc:aescbc:v1:key1:` prefix the PDF promises. The kubernetes.io encrypt-data guide shows the same layout: in its sample hexdump the key path comes first and the `k8s:enc:aescbc:v1:` value follows. Earlier in the PDF (around text line 1156), this same check is done correctly with `hexdump -C | head -n 5`, which makes the capstone version inconsistent with the book itself.

The proposed fix is correct. `--print-value-only` is a real `etcdctl get` flag in get_command.go, valid with the default simple output format. The PDF's EncryptionConfiguration names the aescbc key `key1`, so the stored value starts with `k8s:enc:aescbc:v1:key1:`. That prefix is exactly 23 bytes (4+4+7+3+5), so `head -c 23; echo` prints exactly the expected text. `sudo ETCDCTL_API=3 etcdctl ...` is a valid way to set the variable. The fix also adds the missing trailing backslash after the etcdctl line, which the original lacks (line 81 of the extracted text). Without it the --cacert/--cert/--key lines would run as a separate command.

# Rejected errata claims (the PDF is correct here)

- p.13: `  parentRefs:
    - name: prod-gw` — Refuted. I checked the PDF context on pages 11 and 13 against the Gateway API spec.

1) What the spec says. In the Gateway API ParentReference, a missing `namespace` means the Route's own namespace. A listener's `allowedRoutes.namespaces.from` defaults to `Same`. The reviewer has both of these right
- p.7: `Each Pod must run two containers sharing an emptyDir volume ... and a sidecar container (sidecar, image busybox:1.36) st` — This is not an erratum. The reviewer has the facts about native sidecars right, but that does not make the guide wrong.

What the reviewer gets right: kubernetes.io/docs/concepts/workloads/pods/sidecar-containers/ says native sidecar containers are "Stable since Kubernetes v1.33". A native sidecar i
- p.20: `By default, every Pod mounts the namespace's default ServiceAccount JWT token at /var/run/secrets/kubernetes.io/servicea` — I could not confirm this erratum. I checked it against the official Kubernetes documentation: "Configure Service Accounts for Pods", "Managing Service Accounts", "Using RBAC Authorization" and the BoundServiceAccountTokenVolume feature, which became GA in v1.22.

Every factual claim in the original 
- p.3: `kube-scheduler: Watches for Pods with an empty spec.nodeName, runs filtering predicates (resources, taints, affinity) an` — I checked page 3 of the PDF. The scheduler line reads: "Watches for Pods with an empty spec.nodeName, runs filtering predicates (resources, taints, affinity) and scoring priorities, and writes a Binding object back to the API server." The behaviour it describes is correct. The reviewer is right on o
- p.13: `k apply -f shop-canary-route.yaml
k describe httproute shop-canary -n shop` — I read pages 11-13 of the PDF. The lab scenario on page 11 says the HTTPRoute is "attached to an existing Gateway prod-gw". That is the usual CKA exam framing: the environment already has the Gateway API CRDs, a controller, a GatewayClass and the Gateway. On that stated premise, Step 4 is correct.


- p.16: `k logs reader-pod
# Expected Output: CKA-PERSISTENCE-OK` — The Kubernetes facts in the claim are partly right, but the lab does not contain an error.

What is correct (kubernetes.io, Persistent Volumes, "Retain"): when the PVC is deleted, the PV stays and moves to Released. It "is not yet available for another claim because the previous claimant's data rema
- p.18: `# 3. Inspect and fix the wrong port (6444 -> 6443) in kubelet.conf
sudo grep server /etc/kubernetes/kubelet.conf
sudo se` — I checked the text of page 18 with pdftotext. The quoted Part A step 3 commands are correct. kubeadm's kubelet.conf has a `server: https://<ip>:6443` line, and the sed fixes the 6444 typo shown in the example log. Nothing in the original lines is technically wrong. The reviewer is asking for extra t
- p.19: `kube-bench run --targets master
kube-bench run --targets etcd
kube-bench run --targets node` — This is not an erratum. The three commands on page 19 are valid kube-bench syntax and are the standard way to run the CIS checks by target. The kube-bench docs use the same `run --targets <target>` form, and section 6.1 only says to use kube-bench to audit the control plane, etcd and worker nodes. T
- p.20: `Scenario: An audit reveals three vulnerabilities: (1) kube-apiserver permits anonymous authentication and enables profil` — Page 20 (Lab 6 scenario) and page 21 (steps 2-3) are technically correct on the premise the scenario sets: "An audit reveals three vulnerabilities" means the environment already contains them. That is how CKS-style tasks and killer.sh labs work. The reviewer's facts about a fresh cluster are true. k
- p.21: `sudo systemctl restart kubelet
sudo systemctl status kubelet --no-pager

# Verify port 10255 is no longer listening` — I read the page in the PDF (printed page 21 of 39, Solved Lab 6 Step 2). The step is technically correct. It backs up /var/lib/kubelet/config.yaml, sets authentication.anonymous.enabled=false, authentication.webhook.enabled=true, authorization.mode=Webhook and readOnlyPort=0, restarts the kubelet, r
- p.23: `apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata:
  name: gvisor
handler: runsc` — I don't think this is an erratum. The lab does what its scenario asks for, and nothing it contains is wrong.

On page 22 the scenario for Lab 7 asks only this: "Additionally, define a RuntimeClass named gvisor pointing to handler runsc." Steps 2 and 3 do exactly that, and nothing more:
- Step 2 appl
- p.24: `k exec confined-pod -- touch /tmp/exploit
# Expected Output: touch: /tmp/exploit: Permission denied` — The original step is correct for the lab as written, and the official Kubernetes AppArmor tutorial (kubernetes.io/docs/tutorials/security/apparmor, kubernetes/website content/en/docs/tutorials/security/apparmor.md) shows the same thing: `kubectl exec hello-apparmor -- touch /tmp/test` returns `touch
- p.25: `ENC_KEY=$(head -c 32 /dev/urandom | base64)

cat <<EOF | sudo tee /etc/kubernetes/enc/enc.yaml
...
            secret: $` — Page 25 (Lab 8, Steps 2-3) is correct as printed. `ENC_KEY=$(head -c 32 /dev/urandom | base64)` and the unquoted heredoc with `secret: ${ENC_KEY}` sit in the same code block. Run in one shell, they write a valid 44-character base64 secret for a 32-byte key. The official task page (kubernetes.io/docs
- p.29: `  trivy image --severity CRITICAL --quiet "$img" | grep -iE "openssl|libcrypto|Total:"
done

# Delete the vulnerable Pod` — I checked each of the three parts of the claim against the full PDF text (C:\Users\barti\Downloads\Mastering_Kubernetes_Administration___Security__CKA___CKS_Complete_Guide_.pdf, pages 27-30, and the whole document) and against real Trivy output. Two parts are wrong and the third does not make the la
- p.34: `k delete pod <name> -n <ns> $now` — Page 34 has a speed table titled "Exam Operation | Fastest Imperative Command". The row is labelled "Force delete stuck Pod", and the command given is `k delete pod <name> -n <ns> $now`. Here $now is the usual exam alias for `--force --grace-period=0`. That is exactly the kubectl syntax for forced d
- p.36: `          podSelector:
            matchLabels:
              tier: gateway
      ports:
        - protocol: TCP
       ` — I read page 36 of the PDF (pdftotext, pages 35-37). The task on page 35 states the precondition outright: the source Pods run "inside namespace edge (labeled env=edge)". The label is given, so nothing is left for the solution to check. The policy on page 36 matches that task and the official Network