# Labs — environments and files

> **What this is:** the lab infrastructure for the whole course: the cluster configs, VM builders and
> install scripts that the modules refer to, plus one folder of manifests per module (`labs/<module-id>/`).
> **Versions (Nov 2026):** Kubernetes v1.37 · kind v0.33.0 (node image v1.37.0) · containerd 2.4.x ·
> Calico v3.33.1 · Ubuntu 24.04 LTS · Multipass 1.17.x · Vagrant 2.4.9 + VirtualBox 7.2.
> Kubernetes v1.38 is due on 2026-12-16; the scripts take the minor version as a setting, so you can
> move to it later without rewriting anything.

This page is a reference. You do not read it top to bottom: find the environment a module asks for,
follow that section, and come back when something breaks. Module
[0.05 — Lab setup](../level-0-foundations/0.05-lab-setup.md) walks a complete beginner through
installing the tools and creating the first cluster; module
[2.02 — Building a cluster with kubeadm](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
explains every line of the kubeadm scripts below.

## Contents

- [Before you start](#before-you-start)
- [Which environment do I need?](#which-environment-do-i-need)
- [What is in this folder](#what-is-in-this-folder)
- [Hardware you need](#hardware-you-need)
- [Option A — kind on your computer](#option-a--kind-on-your-computer)
- [Option B — three VMs with Multipass](#option-b--three-vms-with-multipass)
- [Option C — three VMs with Vagrant and VirtualBox](#option-c--three-vms-with-vagrant-and-virtualbox)
- [Option D — three cloud VMs](#option-d--three-cloud-vms)
- [Building the kubeadm cluster on your VMs](#building-the-kubeadm-cluster-on-your-vms)
- [Other options: minikube and browser labs](#other-options-minikube-and-browser-labs)
- [Terminal setup and lab rules](#terminal-setup-and-lab-rules)
- [Updated from the source guide](#updated-from-the-source-guide)
- [Troubleshooting](#troubleshooting)
- [Cleaning up](#cleaning-up)
- [Check your understanding](#check-your-understanding)
- [Practice challenges](#practice-challenges)
- [Key takeaways](#key-takeaways)
- [Further reading](#further-reading)

## Before you start

- **What you should know:** the Linux shell from
  [0.01](../level-0-foundations/0.01-linux-command-line.md) (`cd`, `ls`, `sudo`, `ssh`) and what a
  container is from [0.03](../level-0-foundations/0.03-containers.md). If you have not built a
  cluster yet, do [0.05 — Lab setup](../level-0-foundations/0.05-lab-setup.md) first; it installs
  Docker, `kind` and `kubectl` and explains each step slowly.
- **A copy of this repository on your computer** (`git clone`, or download it as a ZIP and unpack it).
  Commands on this page use paths such as `labs/kind/course-cluster.yaml`, which are relative to the
  repository root, so `cd` into that folder first. Check that you are in the right place:

  ```bash
  # on your computer, in the repository root
  ls labs/kind
  ```

  ```text
  course-cluster.yaml  single-node.yaml
  ```

  If you see `No such file or directory`, you are in the wrong folder.

### Words used on this page

You meet all of these properly in later modules. Here is enough to follow this page:

| Term | Meaning in one sentence |
|---|---|
| **node** | One machine (real, virtual, or a container pretending to be one) that is part of the cluster. |
| **control plane** | The node(s) running the "brain" of the cluster: the API server, etcd (its database), the scheduler and the controller manager. Module [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md). |
| **worker** | A node that runs your applications' Pods. |
| **kubelet** | The agent on every node that starts and watches the containers of that node's Pods. |
| **kubeadm** | The official tool that turns plain Linux machines into a Kubernetes cluster ([2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)). kind uses it internally. |
| **CNI plugin** | The network plugin (Container Network Interface) that gives every Pod an IP address and connects Pods across nodes. kind uses **kindnet**; the VMs use **Calico**. Until it runs, nodes stay `NotReady`. |
| **NodePort** | A port in the range 30000–32767 that a Service opens on every node, so you can reach an app from outside the cluster ([1.06](../level-1-fundamentals/1.06-services-and-dns.md)). |
| **static Pod** | A Pod the kubelet starts directly from a YAML file in `/etc/kubernetes/manifests/`, without going through the API server. The control-plane components run this way ([2.01](../level-2-cka/2.01-cluster-architecture.md)). |
| **taint** | A mark on a node that keeps ordinary Pods away from it; the control-plane node normally carries one ([2.08](../level-2-cka/2.08-scheduling.md)). |
| **idempotent** | Safe to run again: a second run finishes the missing steps and changes nothing that is already done. |

## Which environment do I need?

The course uses two kinds of lab cluster. Think of them as a driving simulator and a real car: the
simulator (kind) starts in a minute and is perfect for practicing traffic rules, but to learn how the
engine is built and repaired you need the real thing (VMs you can log in to).

| | **kind cluster** "course" | **kubeadm cluster on 3 VMs** |
|---|---|---|
| What it is | Each Kubernetes node is a Docker container on your computer | Three Ubuntu 24.04 virtual machines `controlplane`, `worker-1`, `worker-2`, built with kubeadm |
| Start-up time | about 1 minute | 15–30 minutes the first time, then seconds (stop/start) |
| Good for | Everything that happens **through the Kubernetes API**: Pods, Deployments, Services, DNS, NetworkPolicy, storage, RBAC, Helm, Gateway API, Pod Security | Everything that happens **on the nodes themselves**: installing and upgrading the cluster, etcd restore, kubelet break-fix, CIS hardening, AppArmor, encryption at rest, audit logging, Falco |
| Used in | Level 0–1, most of Level 2, many Level 3 labs | Modules marked "kubeadm VMs required ⚠️" |

Each module states its environment in its header. Where a node-level step also works inside a kind
node container, the module adds a **"Doing this on kind"** note (`docker exec -it course-control-plane bash`
opens a shell in the kind control-plane node, which runs the kubelet under systemd and its static Pods
from `/etc/kubernetes/manifests`, like a kubeadm node).

Modules that need (or strongly prefer) the VMs:

| Module | Why VMs |
|---|---|
| [2.02 Building a cluster with kubeadm](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md) | You install containerd, kubeadm and Calico yourself. |
| [2.04 Cluster upgrades and node maintenance](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md) | `kubeadm upgrade` and apt package upgrades on real nodes (v1.36 → v1.37). |
| [2.05 etcd backup and restore](../level-2-cka/2.05-etcd-backup-and-restore.md) | Restoring etcd rewrites a static Pod manifest and its data directory. |
| [2.14](../level-2-cka/2.14-troubleshooting-methodology.md) / [2.15 Troubleshooting](../level-2-cka/2.15-troubleshooting-labs.md) | kubelet, containerd and control-plane break-fix drills (several also have kind versions). |
| [3.01 CIS benchmarks](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md), [3.02 Control plane hardening](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md), [3.05 Host OS hardening](../level-3-cks/3.05-host-os-hardening.md) | Editing kube-apiserver and kubelet configuration, host services and firewalls. |
| [3.06 AppArmor and seccomp](../level-3-cks/3.06-apparmor-and-seccomp.md), [3.07 gVisor and Kata](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md) | Kernel security modules and container runtime configuration on each node. |
| [3.09 Secrets encryption at rest](../level-3-cks/3.09-secrets-encryption-at-rest.md), [3.13 Admission control](../level-3-cks/3.13-admission-control-and-policy.md), [3.15 Audit logging](../level-3-cks/3.15-audit-logging.md) | API server flags, mounted config files and restarts of the static Pod. |
| [3.14 Runtime security with Falco](../level-3-cks/3.14-runtime-security-with-falco.md) | Falco watches the kernel's system calls on the node. |

No VMs? Most of those labs also run in the free browser environments listed under
[Other options](#other-options-minikube-and-browser-labs).

## What is in this folder

```text
labs/
├── README.md                     this page
├── .gitattributes                keeps Unix line endings for *.sh, *.yaml and the Vagrantfile
├── kind/
│   ├── course-cluster.yaml       kind: 1 control plane + 2 workers, name "course" (context kind-course)
│   └── single-node.yaml          kind: 1 node, name "single" (context kind-single)
├── vms/
│   ├── lab-node-setup.sh         helper installed in every VM: /etc/hosts names + SSH key exchange
│   ├── multipass/
│   │   ├── cloud-init.yaml       first-boot config for the VMs (tools, /etc/hosts handling)
│   │   ├── create-vms.sh         creates controlplane, worker-1, worker-2 (Linux/macOS host)
│   │   └── create-vms.ps1        the same for Windows (PowerShell)
│   └── vagrant/
│       └── Vagrantfile           the same 3 VMs on VirtualBox, private network 192.168.56.0/24
├── kubeadm/
│   ├── install-prereqs.sh        run on EVERY node: swap off, ip_forward, containerd 2.x, kubeadm/kubelet/kubectl
│   ├── init-controlplane.sh      run on controlplane: kubeadm init + Calico v3.33.1
│   └── join-worker.md            how to join worker-1 and worker-2, and verify
├── scripts/
│   ├── reset-kind.sh             delete + re-create a kind cluster from its config, wait until Ready
│   └── exam-shell-setup.sh       alias k, completion, $do / $now, ~/.vimrc (the exam terminal setup)
└── <module-id>/                  manifests and helper files of one module, e.g. labs/1.02/, labs/2.12/
```

**How to use the per-module folders:** a module that says "apply `labs/2.12/03-default-deny-egress.yaml`"
means the path from the repository root. Run the commands from the repository root (or adjust the
path). Every file in those folders is also printed inside its module, so you can type it instead —
typing YAML yourself is better practice for the exam.

**Where commands run:** every command block in this course starts with a comment that says where it
runs: `# on your computer`, `# on controlplane`, `# on worker-1`, `# inside the pod`.

## Hardware you need

| Setup | CPU | RAM | Free disk | Notes |
|---|---|---|---|---|
| kind "course" (3 nodes) | 4 cores | 8 GB in the machine (16 GB recommended) | 15 GB | The cluster itself uses about 4 GB, but Docker needs headroom: give Docker Desktop (or WSL2 on Windows) at least 6 GB, 8 GB if you can, as kind's WSL2 guide recommends. Module 0.05 shows where to set it. |
| kind "single" (1 node) | 2 cores | 4 GB | 10 GB | For quick tests only. |
| 3 VMs (Multipass or Vagrant) | 6 vCPU for the VMs + some for your OS | 12 GB for the VMs + ~4 GB for your OS = **16 GB of RAM** minimum | 60 GB | Short on RAM? Give the VMs 3 GB each (settings shown below). |
| 3 cloud VMs | — | — | — | 3 × (2 vCPU, 4 GB RAM, 20 GB disk). Stop them when you are not studying: you pay per hour. |

Your CPU must support hardware virtualization (Intel VT-x / AMD-V, enabled in the firmware) for any VM
or for WSL2. Module [0.00](../00-start-here/00-welcome.md) shows how to check.

## Option A — kind on your computer

**kind** ("Kubernetes in Docker") runs every Kubernetes node as a container. It is the tool the
Kubernetes project itself uses to test Kubernetes, and it gives you a real multi-node cluster in about a
minute. You need Docker (Docker Desktop on Windows/macOS, Docker Engine on Linux), `kind` v0.33.0 and
`kubectl` — module [0.05](../level-0-foundations/0.05-lab-setup.md) installs them. On Windows, run the
commands in a WSL2 terminal (recommended) or in PowerShell.

### Create the course cluster

The config file [`kind/course-cluster.yaml`](kind/course-cluster.yaml) describes 1 control-plane node
and 2 workers, pins the node image by digest (the kind v0.33.0 release notes require this) and
publishes NodePort 30080 on `127.0.0.1:30080`. That last part matters because on Windows and macOS
the node containers live inside Docker's own virtual machine, so your browser cannot reach them
directly; the mapping forwards port 30080 on your computer to port 30080 on the control-plane node, and
any Service you give NodePort 30080 becomes reachable at `http://127.0.0.1:30080`.

Module 0.05 creates the same cluster from [`0.05/kind-course.yaml`](0.05/kind-course.yaml). The two
files describe an identical cluster (same name, node image and port mapping) and differ only in their
comments, so use whichever one you already have. Do not create both: the second `kind create cluster`
fails because a cluster called `course` already exists.

```bash
# on your computer, from the repository root
kind create cluster --config labs/kind/course-cluster.yaml
```

Expected output:

```text
Creating cluster "course" ...
 ✓ Ensuring node image (kindest/node:v1.37.0) 🖼
 ✓ Preparing nodes 📦 📦 📦
 ✓ Writing configuration 📜
 ✓ Starting control-plane 🕹️
 ✓ Installing CNI 🔌
 ✓ Installing StorageClass 💾
 ✓ Joining worker nodes 🚜
Set kubectl context to "kind-course"
You can now use your cluster with:

kubectl cluster-info --context kind-course

Thanks for using kind! 😊
```

The last line is a random greeting that changes from run to run. The whole command takes about
30 seconds once the node image is downloaded (the first run downloads it, which takes a few minutes).

Verify. Without `--wait`, `kind create cluster` returns before the network plugin has started, so for
the first 20–30 seconds **all** nodes, the control plane included, can show `NotReady`. `kubectl wait`
blocks until they are Ready:

```bash
# on your computer
kubectl wait --for=condition=Ready nodes --all --timeout=180s
kubectl get nodes
```

```text
node/course-control-plane condition met
node/course-worker condition met
node/course-worker2 condition met
NAME                   STATUS   ROLES           AGE   VERSION
course-control-plane   Ready    control-plane   60s   v1.37.0
course-worker          Ready    <none>          45s   v1.37.0
course-worker2         Ready    <none>          45s   v1.37.0
```

Three `Ready` nodes and the `v1.37.0` version column prove the cluster is up. Your `AGE` values
differ. If `kubectl wait` times out, check `kubectl get pods -n kube-system`: the `kindnet-*` Pods (the
network plugin) must be `Running` before any node turns Ready.

### Reset the kind cluster

Many labs leave the cluster in a deliberately broken state. The fastest way back to a clean start is
to delete and re-create it. [`scripts/reset-kind.sh`](scripts/reset-kind.sh) does that, checks that
Docker and the tools are present, and waits until all nodes and CoreDNS are Ready:

```bash
# on your computer (Linux, macOS or WSL2), from the repository root
bash labs/scripts/reset-kind.sh            # asks before deleting
bash labs/scripts/reset-kind.sh --yes      # no question
bash labs/scripts/reset-kind.sh labs/kind/single-node.yaml   # the one-node cluster instead
```

Expected output (end):

```text
>> Waiting for all nodes to become Ready ...
node/course-control-plane condition met
node/course-worker condition met
node/course-worker2 condition met
pod/coredns-559f6c778d-5llgp condition met
pod/coredns-559f6c778d-lh69w condition met

NAME                   STATUS   ROLES           AGE   VERSION   INTERNAL-IP   EXTERNAL-IP   OS-IMAGE                       KERNEL-VERSION                              CONTAINER-RUNTIME
course-control-plane   Ready    control-plane   26s   v1.37.0   172.18.0.8    <none>        Debian GNU/Linux 13 (trixie)   6.18.58.1-microsoft-standard-WSL2 (amd64)   containerd://2.3.4
course-worker          Ready    <none>          13s   v1.37.0   172.18.0.5    <none>        Debian GNU/Linux 13 (trixie)   6.18.58.1-microsoft-standard-WSL2 (amd64)   containerd://2.3.4
course-worker2         Ready    <none>          13s   v1.37.0   172.18.0.6    <none>        Debian GNU/Linux 13 (trixie)   6.18.58.1-microsoft-standard-WSL2 (amd64)   containerd://2.3.4

Done. Cluster 'course' is Ready. Current context: kind-course
```

The whole reset takes under a minute. Your IP addresses, Pod name suffixes and `KERNEL-VERSION` differ
(that column shows the kernel of your Docker host: WSL2 on Windows, Docker Desktop's VM on macOS).

In Windows PowerShell (no bash), type the same steps yourself. There is no "are you sure?" question
here, so check that you really want to throw the cluster away first. `--wait 3m` makes kind wait up to
three minutes for the control plane to become Ready before it returns:

```powershell
# on your computer (PowerShell), from the repository root
kind delete cluster --name course
kind create cluster --config labs\kind\course-cluster.yaml --wait 3m
kubectl wait --for=condition=Ready nodes --all --timeout=180s
```

Expected output: `Deleting cluster "course" ...`, then the same `Creating cluster "course" ...` lines as
in [Create the course cluster](#create-the-course-cluster) (plus one or two lines saying that kind is waiting for the
control plane to become Ready), and finally three `node/... condition met` lines.

### The single-node cluster

[`kind/single-node.yaml`](kind/single-node.yaml) creates a one-node cluster called `single` (context
`kind-single`). With no workers, kind removes the control-plane taint, so your Pods run on that one
node. Use it for quick experiments, never for scheduling labs (they need two workers to choose
between). It has no host port mappings, so it can run next to `course` without fighting over port
30080. kind switches your current context to whichever cluster it created last, so switch back
explicitly:

```bash
# on your computer, from the repository root
kind create cluster --config labs/kind/single-node.yaml
kubectl config use-context kind-course      # back to the course cluster
kubectl config current-context
```

```text
...
Switched to context "kind-course".
kind-course
```

Use `kubectl config use-context kind-single` to go the other way.

### What kind cannot do

kind nodes are containers that share one kernel: your computer's (or WSL2's / Docker Desktop's Linux VM).
Anything that loads into that kernel — AppArmor profiles, Falco's system-call probe, gVisor — affects
all nodes at once and depends on how that kernel was built, so those labs are more realistic and less
fragile on the VMs. The same goes for anything that installs, upgrades or reboots a node.
kind's default CNI, **kindnet**, enforces NetworkPolicy since kind v0.24.0, so the NetworkPolicy labs
work on kind without installing Calico.

## Option B — three VMs with Multipass

**Multipass** (by Canonical, the company behind Ubuntu) creates Ubuntu VMs with one command. It is the
recommended VM tool for this course on Windows, macOS and Linux.

### 1. Install Multipass 1.17.1 or newer

```bash
# on your computer - Linux
sudo snap install multipass
# on your computer - macOS: download the installer from https://canonical.com/multipass/download/macos
```

On **Windows**, download and run the official `.msi` from
<https://canonical.com/multipass/download/windows>. Prefer it over package managers: at the time of
writing winget offers 1.17.0 (without the 1.17.1 security fix for file transfers, which our scripts
use) and Chocolatey is several versions behind. Multipass 1.17 uses a new Windows driver built on the
Host Compute System, so it also works on **Windows Home**; the Hyper-V and VirtualBox drivers are
deprecated. You need the "Virtual Machine Platform" Windows feature (WSL2 already turns it on).

```bash
# on your computer
multipass version
```

```text
multipass   1.17.2
multipassd  1.17.2
```

### 2. Create the VMs

The scripts launch `controlplane`, `worker-1` and `worker-2` (Ubuntu 24.04, 2 CPU, 4 GB RAM, 20 GB
disk) with [`cloud-init.yaml`](vms/multipass/cloud-init.yaml), copy the course scripts into each VM
under `~/labs/`, put all three names into every VM's `/etc/hosts`, and set up an SSH key so
`ssh worker-1` works from `controlplane` — exactly what the labs assume. Expect 5–15 minutes the first
time (image download).

```bash
# on your computer - Linux or macOS, from the repository root
bash labs/vms/multipass/create-vms.sh
# smaller VMs on a computer with 16 GB of RAM:
MEMORY=3G bash labs/vms/multipass/create-vms.sh
```

```powershell
# on your computer - Windows PowerShell, from the repository root
powershell -ExecutionPolicy Bypass -File labs\vms\multipass\create-vms.ps1
# smaller VMs:
powershell -ExecutionPolicy Bypass -File labs\vms\multipass\create-vms.ps1 -Memory 3G
```

Expected output (end; your IP addresses differ):

```text
>> All VMs are ready
Name                    State             IPv4             Image
controlplane            Running           172.24.118.5     Ubuntu 24.04 LTS
worker-1                Running           172.24.118.6     Ubuntu 24.04 LTS
worker-2                Running           172.24.118.7     Ubuntu 24.04 LTS
```

The scripts are safe to run again: running VMs are left alone, stopped VMs are started, and the
`/etc/hosts` and SSH steps are re-applied (useful if the IPs changed after a reboot of your computer).

### 3. Use the VMs

```bash
# on your computer
multipass shell controlplane        # interactive shell as user 'ubuntu' (password-less sudo)
multipass stop --all                # stop all VMs (keeps their disks)
multipass start --all               # start them again
```

```bash
# on controlplane
ssh worker-1 hostname               # prints: worker-1
ls ~/labs/kubeadm                   # init-controlplane.sh  install-prereqs.sh  join-worker.md
```

Continue with [Building the kubeadm cluster](#building-the-kubeadm-cluster-on-your-vms).

## Option C — three VMs with Vagrant and VirtualBox

**Vagrant** describes VMs in a text file (the `Vagrantfile`) and creates them with VirtualBox. Use it
if you already know Vagrant or Multipass does not work on your machine. Versions: Vagrant 2.4.9
(Business Source License — fine for learning and internal labs, but not open source) and VirtualBox 7.2.

Install both tools first (the comment lines below show how), then run the commands from the repository
root. `vagrant` looks for a file called `Vagrantfile` in the current folder, which is why you `cd` into
`labs/vms/vagrant` and run every later `vagrant` command from there.

```bash
# on your computer - Windows: winget install -e --id Hashicorp.Vagrant ; winget install -e --id Oracle.VirtualBox
# macOS/Linux: installers from https://developer.hashicorp.com/vagrant/install and https://www.virtualbox.org
cd labs/vms/vagrant
vagrant up                 # first run downloads the bento/ubuntu-24.04 box (about 1 GB)
vagrant status
```

Expected output of `vagrant status`:

```text
Current machine states:

controlplane              running (virtualbox)
worker-1                  running (virtualbox)
worker-2                  running (virtualbox)
```

The [`Vagrantfile`](vms/vagrant/Vagrantfile) gives every VM 2 CPUs and 4 GB RAM and a fixed address
on a private host-only network: `controlplane` 192.168.56.10, `worker-1` .11, `worker-2` .12. It shares
the repository's `labs/` folder as `/labs`, copies the course scripts to `~/labs/` (user `vagrant`),
fills `/etc/hosts`, sets up SSH from `controlplane`, and stores the node's private IP in
`/etc/lab/node-ip`.

**Why that last file matters.** VirtualBox gives each VM a first network card in NAT mode, and that
card has the **same** address (10.0.2.15) on every VM. If Kubernetes used it, all three nodes would
claim the same IP and traffic between nodes would fail. The kubeadm scripts read `/etc/lab/node-ip` and
use the 192.168.56.x address instead.

```bash
# on your computer, inside labs/vms/vagrant
vagrant ssh controlplane      # shell as user 'vagrant' (password-less sudo)
vagrant halt                  # stop all VMs
vagrant up                    # start them again (no re-provisioning)
vagrant provision             # re-run the provisioning steps (safe to repeat)
```

Smaller VMs: `LAB_MEMORY_MB=3072 vagrant up` (bash) or `$env:LAB_MEMORY_MB=3072; vagrant up` (PowerShell).

> **Windows note:** when Hyper-V, WSL2 or Docker Desktop is active, VirtualBox has to run on top of
> the Windows hypervisor, which is noticeably slower and occasionally unstable. If `vagrant up` hangs
> or the VMs are very slow, use Multipass (Option B) instead.

## Option D — three cloud VMs

Any cloud works: create **three Ubuntu 24.04 LTS instances** with 2 vCPU, 4 GB RAM and 20 GB disk,
in the same private network/subnet.

1. **Firewall / security group:** allow **all traffic between the three instances** (simplest and safe,
   because only they are in the group), and from the internet only SSH (TCP 22) from your own IP.
   For reference, the ports Kubernetes itself uses:

   | Node | Port(s) | Used by |
   |---|---|---|
   | controlplane | TCP 6443 | Kubernetes API server |
   | controlplane | TCP 2379–2380 | etcd |
   | all nodes | TCP 10250 | kubelet API |
   | controlplane | TCP 10259, 10257 | kube-scheduler, kube-controller-manager |
   | workers | TCP 10256 | kube-proxy health |
   | workers | TCP/UDP 30000–32767 | NodePort Services |

   Calico needs its own traffic between nodes as well, which "allow all between the nodes" covers.
2. **Hostnames first**, before any kubeadm command (the hostname becomes the node name):

   ```bash
   # on the first instance (then worker-1 / worker-2 on the others)
   sudo hostnamectl set-hostname controlplane
   ```

3. **Copy the `labs/` folder** to each instance so that it ends up as `~/labs` (`scp -r labs ubuntu@<ip>:`,
   or `git clone` this repository and then `cp -r <repository>/labs ~/labs`),
   then make the names resolvable and set up SSH, using the helper the VM scripts use:

   ```bash
   # on every instance (use the PRIVATE IPs, in the order controlplane, worker-1, worker-2)
   sudo install -m 0755 ~/labs/vms/lab-node-setup.sh /usr/local/sbin/lab-node-setup
   sudo lab-node-setup hosts 10.0.1.10 10.0.1.11 10.0.1.12
   # on controlplane: create a key and print it
   sudo lab-node-setup ssh-key
   # on worker-1 and worker-2: authorize the key printed on controlplane
   sudo lab-node-setup authorize-key "ssh-ed25519 AAAA... ubuntu@controlplane-k8s-course"
   ```

   What these lines do: `hosts` writes the three names and IPs into `/etc/hosts`, so `ssh worker-1`
   and the kubeadm scripts can use names instead of IPs; `ssh-key` creates a key pair on
   `controlplane` and prints its public half; `authorize-key` adds that public key to the workers, so
   `controlplane` can log in to them without a password. Check from `controlplane` with
   `ssh worker-1 hostname`, which must print `worker-1`.
4. Build the cluster as below, but initialize with always-on encapsulation. **Encapsulation** means
   Calico wraps each Pod-to-Pod packet inside an ordinary packet addressed from one node to another
   (VXLAN). It is needed because some clouds drop packets whose source address is not the instance's
   own, and a raw Pod IP is not (for example AWS's source/destination check):
   `sudo CALICO_ENCAPSULATION=VXLAN bash ~/labs/kubeadm/init-controlplane.sh`.

Stop (or delete) the instances when you finish a study session.

## Building the kubeadm cluster on your VMs

This is the short version for people who already did module
[2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md) — or who need a working cluster for a
Level 3 module. The first time, do it in 2.02 step by step and understand each part.

| Step | Where | Command | What happens |
|---|---|---|---|
| 1 | controlplane, worker-1, worker-2 | `sudo bash ~/labs/kubeadm/install-prereqs.sh` | swap off (the kubelet refuses to start with swap by default), `net.ipv4.ip_forward=1` (lets the node route Pod traffic), containerd 2.x (the container runtime) with `SystemdCgroup = true`, pkgs.k8s.io v1.37 repo, kubelet/kubeadm/kubectl installed and held (`apt-mark hold` stops a routine `apt upgrade` from changing the Kubernetes version behind your back) |
| 2 | controlplane | `sudo bash ~/labs/kubeadm/init-controlplane.sh` | `kubeadm init` with Pod CIDR 10.244.0.0/16 (the address range Pod IPs are taken from), a kubeconfig for you so `kubectl` works without sudo, Calico v3.33.1 installed by the Tigera operator (a program running inside the cluster that installs and manages Calico), prints the join command |
| 3 | worker-1, worker-2 | `sudo kubeadm join ...` (printed by step 2) | the workers join; see [`kubeadm/join-worker.md`](kubeadm/join-worker.md) |
| 4 | controlplane | `kubectl get nodes -o wide` | all three nodes `Ready` |

Useful settings (environment variables, put them between `sudo` and `bash`):

| Script | Setting | Default | Use it for |
|---|---|---|---|
| install-prereqs.sh | `K8S_MINOR` | `v1.37` (on a re-run: the installed minor) | `v1.36` to build an older cluster for the upgrade lab in 2.04 |
| install-prereqs.sh | `K8S_PATCH` | newest | an exact patch, e.g. `1.37.3` (sets the repository minor too) |
| install-prereqs.sh | `NODE_IP` | `/etc/lab/node-ip` if present, else automatic | VMs with several network cards |
| init-controlplane.sh | `POD_CIDR` | `10.244.0.0/16` | change it if your VMs' own network is inside 10.244.0.0/16 (the script checks) |
| init-controlplane.sh | `CALICO_ENCAPSULATION` | `VXLANCrossSubnet` | `VXLAN` on cloud VMs |
| init-controlplane.sh | `CALICO_VERSION` | `v3.33.1` | a newer Calico release |

Example — the 2.04 upgrade lab starts from a v1.36 cluster:

```bash
# on controlplane, worker-1 and worker-2
sudo K8S_MINOR=v1.36 bash ~/labs/kubeadm/install-prereqs.sh
```

Both scripts are **idempotent**: you can run them again after an error. `install-prereqs.sh` never
changes the version of Kubernetes packages that are already installed (that is an upgrade, done with
kubeadm), and `init-controlplane.sh` skips `kubeadm init` and every Calico step that is already done.
To start over completely: `sudo kubeadm reset -f` on every node (module 2.02 explains what else it
leaves behind), or delete and re-create the VMs.

Expected end of `init-controlplane.sh`:

```text
NAME                AVAILABLE   PROGRESSING   DEGRADED   SINCE
apiserver           True        False         False      40s
calico              True        False         False      55s
goldmane            True        False         False      45s
ippools             True        False         False      2m10s
kubeproxy-monitor   True        False         False      2m20s
whisker             True        False         False      35s
...
Control plane is ready. Run this on worker-1 and worker-2 (as root / with sudo):

  sudo kubeadm join 192.168.56.10:6443 --token 3x7k2p.lq9v0m8r1c4t6y2w --discovery-token-ca-cert-hash sha256:5f1c...
```

The table at the top is Calico's own health report (`kubectl get tigerastatus`). The exact list of
rows depends on the Calico version; what matters is `calico` with `AVAILABLE True`.

After step 3, verify the whole cluster (step 4). Your IP addresses, ages and patch version differ:

```bash
# on controlplane
kubectl get nodes -o wide
```

```text
NAME           STATUS   ROLES           AGE   VERSION   INTERNAL-IP     ...
controlplane   Ready    control-plane   12m   v1.37.3   192.168.56.10   ...
worker-1       Ready    <none>          3m    v1.37.3   192.168.56.11   ...
worker-2       Ready    <none>          2m    v1.37.3   192.168.56.12   ...
```

Two things to check: all three are `Ready`, and every node has a **different** `INTERNAL-IP`. Three
identical addresses (10.0.2.15) mean the kubelet picked VirtualBox's NAT card; see
[Troubleshooting](#troubleshooting). A worker that stays `NotReady` for more than about three minutes
usually means its Calico Pod is still pulling images: `kubectl -n calico-system get pods -o wide`.

## Other options: minikube and browser labs

**minikube** also runs multi-node clusters. Tell it the driver explicitly, and pick a CNI that enforces
NetworkPolicy, because minikube's default CNI does not:

```bash
# on your computer
minikube start --nodes 3 --cni=calico --driver=docker
minikube addons enable metrics-server     # needed for kubectl top and the HPA lab
kubectl get nodes                          # minikube, minikube-m02, minikube-m03
```

Two caveats: minikube's default host-path storage provisioner does not support multi-node clusters,
and its node names differ from the course's — replace `worker-1` with `minikube-m02` (and on kind with
`course-worker`) wherever a lab names a node.

**Browser labs (free, nothing to install):** [Killercoda](https://killercoda.com) runs real clusters in
your browser. Use <https://killercoda.com/cka> and <https://killercoda.com/cks>. Free sessions last
1 hour; the community CKA scenarios and the CKS scenarios are free, some course collections need a
paid plan. **Play with Kubernetes is retired** (unavailable since March 2026) — ignore older guides
that recommend it. The **killer.sh** exam simulator is the closest thing to the real exam; two sessions
come with most CKA/CKS exam registrations, but not with the "SINGLE" exam-only options — check what
yours includes (module 2.00). Save it for the end of your preparation.

## Terminal setup and lab rules

### The exam terminal setup

The source guide opens with the terminal setup that saves minutes in the exam. The script
[`scripts/exam-shell-setup.sh`](scripts/exam-shell-setup.sh) applies it for the current user
(idempotent; it is already copied to `~/labs/scripts/` on the course VMs):

The script lives in a different place on a VM and on your computer, so pick the block for where you are.
`source ~/.bashrc` reloads the file in your current shell, so the changes work without logging out:

```bash
# on any lab VM (controlplane, worker-1, worker-2)
bash ~/labs/scripts/exam-shell-setup.sh
source ~/.bashrc
```

```bash
# on your computer (bash or WSL2), from the repository root
bash labs/scripts/exam-shell-setup.sh
source ~/.bashrc
```

Verify: `type k` should print `k is aliased to 'kubectl'` (the quote style depends on your bash version), and
`echo $do` should print `--dry-run=client -o yaml`.

It adds the guide's lines to `~/.bashrc` (the completion line is wrapped in a check that `kubectl` is
installed, so a new shell never shows an error) and writes the guide's `~/.vimrc`:

```bash
# Enable kubectl auto-completion and bind the short alias 'k'
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k

# Fast imperative YAML generation and immediate deletion flags
export do="--dry-run=client -o yaml"
export now="--force --grace-period=0"
```

```text
set tabstop=2
set shiftwidth=2
set expandtab
set autoindent
set number
```

| Line | What it does |
|---|---|
| `source <(kubectl completion bash)` | Loads tab completion for kubectl commands, resource types and names. |
| `alias k=kubectl` + `complete -o default -F __start_kubectl k` | `k` types faster than `kubectl`; the `complete` line makes tab completion work for the alias too. |
| `export do=...` | `k create deploy web --image=nginx:1.30 $do > web.yaml` writes YAML instead of creating the object. |
| `export now=...` | `k delete pod web $now` deletes at once instead of waiting for the graceful shutdown (up to 30 s). Use it only on throw-away Pods. |
| `tabstop` / `shiftwidth` / `expandtab` | Tab key inserts two spaces — YAML does not allow tab characters. |
| `autoindent` / `number` | New lines keep the indentation; line numbers help you find the line an error message names. |

Tab completion also needs the **bash-completion** package (`sudo apt-get install -y bash-completion`
on Ubuntu). Without it, pressing Tab after `k` prints `_get_comp_words_by_ref: command not found`;
the script prints a `NOTE:` line when the package is missing. The alias and `$do`/`$now` work either way.

Module [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) explains how the current exam desktop
works (kubectl, the `k` alias and completion are pre-configured on the hosts each task tells you to
`ssh` into) and which of these lines you still type on exam day.

### Lab rules (the "exam survival protocol")

These habits come from the source guide and apply to every lab, not only the exam:

1. **Be on the right cluster before you change anything.** In the exam, each task tells you which host
   to `ssh` into (and sometimes a `kubectl config use-context` command): run exactly what the task
   shows, every time. In this course, check with `kubectl config current-context` (kind) or look at
   your prompt (`ubuntu@controlplane`, or `vagrant@controlplane` on Vagrant).
2. **Back up a static Pod manifest before you edit it — and never inside the manifests folder.** The
   kubelet reads **every** file in `/etc/kubernetes/manifests/` as a Pod manifest, whatever its name
   or extension (`.bak` included). A copy there has the same Pod name as the real file, and only one of
   them runs: in a test on Kubernetes v1.37 the kubelet switched to the copy, kept running it, and
   silently ignored the edit made to the real file until the copy was deleted. Copy to `/tmp/` or
   `/root/`:

   ```bash
   # on controlplane
   sudo cp /etc/kubernetes/manifests/kube-apiserver.yaml /tmp/kube-apiserver.yaml.bak
   ```

   Doing this on kind: you are already root inside the node container and it has no `sudo`, so run
   `docker exec course-control-plane cp /etc/kubernetes/manifests/kube-apiserver.yaml /tmp/kube-apiserver.yaml.bak`.

3. **Write down what you break.** Keep the lab notebook from module 0.00; note the symptom, the cause
   and the fix of every break-fix drill.

## Updated from the source guide

The source guide's "Local Practice Environment Architecture" (p.2) has three problems this folder
fixes:

- **kind and minikube are not "single-container" tools.** kind runs each node as its own container and
  builds multi-node clusters from a config file; minikube does the same with `--nodes`. Both start
  with one node by default, so the course config creates two workers — the node-affinity part of the
  guide's Lab 2 (taught in module [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)) needs
  them. Lab 2's HPA (the Horizontal Pod Autoscaler, which adds Pods under load) also needs
  metrics-server (module 2.09 installs it on kind with `--kubelet-insecure-tls`, which is for labs
  only). The guide's Lab 3 (modules [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md) and
  [2.12](../level-2-cka/2.12-network-policies.md)) needs NetworkPolicy enforcement (kind v0.24.0+ has
  it built in; on minikube use `--cni=calico`) and the Gateway API CRDs plus a Gateway controller
  (module 2.11 installs Envoy Gateway).
- **The guide never shows how to build its VM cluster**, yet every lab uses fixed node names and
  `ssh worker-1`. The Multipass/Vagrant scripts and `labs/kubeadm/` fill that gap.
- **Three VMs, not two.** The guide's Capstone 1 (module
  [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)) runs two replicas with required
  Pod anti-affinity (a rule that forbids two copies on the same node), and the control plane is
  tainted `NoSchedule`, so it needs **two schedulable workers**. The guide mentions Ubuntu
  22.04 or 24.04; this course standardizes on **24.04**.

Course conventions that differ from the guide's text, or from the older tutorials you will find when
you look up the steps the guide leaves out:

| Guide / older tutorials | This course | Why |
|---|---|---|
| node name `cp-node` | `controlplane` | course-wide naming; replace `cp-node` with `controlplane` in any command you copy from the guide |
| `kubeadm init --pod-network-cidr=192.168.0.0/16` (as in many tutorials) | `10.244.0.0/16` | 192.168.x.x overlaps home networks and VirtualBox's 192.168.56.0/24 |
| old prerequisite block with `modprobe br_netfilter` + `bridge-nf-call-iptables` | only `net.ipv4.ip_forward = 1` | the current Kubernetes docs require only IP forwarding; some CNIs or legacy setups still need the rest (commented in `install-prereqs.sh`) |
| containerd config `[plugins."io.containerd.grpc.v1.cri"...]` | `[plugins.'io.containerd.cri.v1.runtime'...]` | that is the containerd 2.x layout; Kubernetes 1.36+ no longer supports containerd 1.x |
| "run the context command at the top of every question" | `ssh` to the host the task names (+ any context command shown) | the current exam environment works per host |

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `$'\r': command not found` or `bad interpreter: /bin/bash^M` | The script has Windows (CRLF) line endings — the repository was checked out on Windows with automatic conversion. | The VM scripts already strip CRs when they copy files. For a file you run directly: `sed -i 's/\r$//' file.sh`. For good: `git config core.autocrlf input`, then re-checkout. `labs/.gitattributes` forces LF for new checkouts. |
| `kind create cluster` fails at `Preparing nodes` with `Bind for 127.0.0.1:30080 failed: port is already allocated` (or `address already in use`) | Another cluster, container or program uses host port 30080. | `kind get clusters` and delete the old one, or change `hostPort` in your copy of the config. |
| `ERROR: failed to create cluster: ... Cannot connect to the Docker daemon` | Docker is not running, or WSL integration is off for your distro. | Start Docker Desktop; in Settings → Resources → WSL integration, enable your distro. |
| kind nodes `NotReady` for minutes, Pods `Pending` | Too little memory for Docker. | Give Docker at least 6 GB, or use `single-node.yaml`. |
| NodePort not reachable from Windows | kind runs inside WSL2/Docker Desktop. | Use `http://127.0.0.1:30080` (mapped in the course config) or `kubectl port-forward --address=0.0.0.0 ...`. Note: `sessionAffinity: ClientIP` does not work on the stock WSL2 kernel. |
| `multipass launch` times out | Slow image download or slow first boot. | Run the create script again — it starts or skips VMs that exist. Check `multipass list`. |
| `multipass` on Windows: `launch failed: ... Virtual Machine Platform` | The Windows feature is off. | Enable "Virtual Machine Platform" (`wsl --install` does it), reboot. |
| `vagrant up` hangs at `SSH auth method: private key` | VirtualBox is running slowly on top of Hyper-V, or virtualization is off in the firmware. | Wait up to 5 minutes once; otherwise use Multipass. Check VT-x/AMD-V in the firmware. |
| Vagrant: `The IP address configured for the host-only network is not within the allowed ranges` | VirtualBox on Linux/macOS only allows 192.168.56.0/21 by default. | Keep the Vagrantfile's addresses, or list your range in `/etc/vbox/networks.conf`. |
| Vagrant: all nodes show `INTERNAL-IP 10.0.2.15` | The kubelet used the NAT card. | `cat /etc/lab/node-ip` must show the 192.168.56.x IP; re-run `vagrant provision`, then `sudo bash ~/labs/kubeadm/install-prereqs.sh` and `sudo systemctl restart kubelet` on each node. If the cluster was already built, rebuild it (`kubeadm reset -f`). |
| `install-prereqs.sh`: `this host uses cgroup v1` | Old OS image. | Use Ubuntu 24.04. The kubelet refuses cgroup v1 since Kubernetes v1.35. |
| `kubeadm init`: `[ERROR CRI]: container runtime is not running` | containerd's CRI plugin is disabled (the package's default config). | Re-run `install-prereqs.sh`; it regenerates `/etc/containerd/config.toml` in that case. |
| Nodes `NotReady`, `coredns` Pods `Pending` after `kubeadm init` | No CNI yet, or Calico still pulling images. | `kubectl get tigerastatus` and `kubectl -n calico-system get pods`; wait, or re-run `init-controlplane.sh`. |
| `init-controlplane.sh`: `node IP ... is inside POD_CIDR` | Your VM network overlaps 10.244.0.0/16. | `sudo kubeadm reset -f` if init already ran, then `sudo POD_CIDR=10.200.0.0/16 bash init-controlplane.sh`. |
| `kubeadm join`: token invalid | Tokens expire after 24 hours. | `sudo kubeadm token create --print-join-command` on controlplane. |
| `ssh worker-1` asks for a password | The key exchange step did not run (e.g. VMs created by hand). | Re-run the create script (Multipass) or `vagrant provision` (Vagrant). |
| VMs got new IPs after your computer rebooted | Multipass assigns addresses via DHCP. | Re-run the create script: it rewrites `/etc/hosts`. A kubeadm cluster whose API server IP changed must be rebuilt — keep your computer's VMs stopped, not deleted, between sessions. |

## Cleaning up

```bash
# on your computer
kind delete cluster --name course                          # kind course cluster
kind delete cluster --name single                          # kind single-node cluster
multipass delete --purge controlplane worker-1 worker-2    # Multipass VMs and their disks
```

```bash
# on your computer, inside labs/vms/vagrant
vagrant destroy -f                                         # Vagrant VMs
```

These commands delete for good: a deleted VM takes its kubeadm cluster with it, and you rebuild it in
15–30 minutes. Between study sessions, **stop** the VMs instead (`multipass stop --all`, `vagrant halt`).
Verify the clean-up with `kind get clusters` (prints `No kind clusters found.` when none are left),
`multipass list` or `vagrant status` (`not created` for each VM).

## Check your understanding

Answer each question in your notebook before you open the answer.

1. Your next module is 2.05 (etcd backup and restore). Which lab environment do you prepare, and why
   does the other one not fit as well?

   <details><summary>Answer</summary>

   The three kubeadm VMs. Restoring etcd means editing a static Pod manifest and its data directory on
   the control-plane node, which is node-level work. kind can imitate some of it inside the node
   container (2.05 has a kind note), but the VMs behave like the machines you meet in the exam and at
   work. Rule of thumb from the table at the top: through the API → kind; on the node itself → VMs.

   </details>

2. Right after `kind create cluster`, `kubectl get nodes` shows all three nodes `NotReady`, even the
   control plane. Is the cluster broken?

   <details><summary>Answer</summary>

   Not yet. Without `--wait`, kind returns before the network plugin (kindnet) is running, and a node
   stays `NotReady` until its CNI plugin works. Run
   `kubectl wait --for=condition=Ready nodes --all --timeout=180s`. Only if that times out, look at the
   `kindnet-*` Pods in `kube-system`, and check that Docker has enough memory.

   </details>

3. Before editing `kube-apiserver.yaml`, a classmate makes a backup with
   `sudo cp kube-apiserver.yaml kube-apiserver.yaml.bak` inside `/etc/kubernetes/manifests/`. What goes
   wrong?

   <details><summary>Answer</summary>

   The kubelet treats **every** file in that folder as a static Pod manifest, whatever the extension.
   The backup defines a Pod with the same name, only one of the two runs, and the kubelet may keep
   running the old copy while ignoring the edit. The change seems to have no effect. Keep backups in
   `/tmp/` or `/root/`, and delete the stray `.bak` file from the manifests folder.

   </details>

4. On the Vagrant VMs, `kubectl get nodes -o wide` shows `INTERNAL-IP 10.0.2.15` for all three nodes.
   Why is that a problem, and where does the fix start?

   <details><summary>Answer</summary>

   10.0.2.15 is the address of VirtualBox's NAT network card, and every VM has the same one. Three
   nodes claiming one IP cannot send Pod traffic to each other. The scripts avoid it by reading the
   private 192.168.56.x address from `/etc/lab/node-ip`: check that file, re-run `vagrant provision`,
   then `install-prereqs.sh` and a kubelet restart on each node, and rebuild the cluster with
   `kubeadm reset -f` if it was already initialized.

   </details>

5. You created the VMs on Monday and run the `kubeadm join` command that `init-controlplane.sh` printed
   on Wednesday. It fails with "token invalid". What do you do?

   <details><summary>Answer</summary>

   Bootstrap tokens expire after 24 hours. On `controlplane`, run
   `sudo kubeadm token create --print-join-command` and run the new command with `sudo` on each worker.

   </details>

6. A lab says `kubectl cordon worker-1`. What do you type on the kind course cluster, and what on a
   3-node minikube cluster?

   <details><summary>Answer</summary>

   kind: `kubectl cordon course-worker` (the second worker is `course-worker2`). minikube:
   `kubectl cordon minikube-m02`. Node names come from the tool that built the cluster, so replace
   `worker-1` everywhere; `kubectl get nodes` shows the names you have.

   </details>

7. Why does this course use the Pod CIDR `10.244.0.0/16` and not the `192.168.0.0/16` many tutorials
   use?

   <details><summary>Answer</summary>

   Pod IPs must not overlap with the networks the nodes themselves live on. `192.168.0.0/16` includes
   most home networks and VirtualBox's `192.168.56.0/24`, where the Vagrant VMs live, so packets for a
   Pod and for a real machine would be confused. `init-controlplane.sh` checks for an overlap and lets
   you pick another range with `POD_CIDR`.

   </details>

8. What does `k delete pod web $now` do, and why should you not use it on a database Pod?

   <details><summary>Answer</summary>

   `$now` expands to `--force --grace-period=0`: kubectl removes the Pod object at once instead of
   giving the container up to 30 seconds to shut down cleanly. A database may lose writes that were
   not yet saved. Use `$now` only on throw-away Pods, for example in the exam when you need to recreate
   a Pod quickly.

   </details>

## Practice challenges

### ★ Challenge 1: fresh course cluster

Delete and re-create the kind cluster `course` from the course config, without any question prompt.
Prove that the current context is `kind-course` and that three nodes are `Ready`.

<details><summary>Solution</summary>

```bash
# on your computer (Linux, macOS or WSL2), from the repository root
bash labs/scripts/reset-kind.sh --yes
kubectl config current-context
kubectl get nodes
```

```text
...
Done. Cluster 'course' is Ready. Current context: kind-course
kind-course
NAME                   STATUS   ROLES           AGE   VERSION
course-control-plane   Ready    control-plane   40s   v1.37.0
course-worker          Ready    <none>          25s   v1.37.0
course-worker2         Ready    <none>          25s   v1.37.0
```

In PowerShell, use the three commands from [Reset the kind cluster](#reset-the-kind-cluster) instead
of the script.

</details>

### ★★ Challenge 2: reach an app through the NodePort mapping

On the `course` cluster, run nginx (`nginx:1.30`) as a Deployment called `web`, expose it as a NodePort
Service on node port 30080, and load the nginx welcome page from your computer at
`http://127.0.0.1:30080`. Clean up afterwards.

<details><summary>Solution</summary>

`kubectl create deployment web` labels its Pods `app=web`, and `kubectl create service nodeport web`
selects exactly that label, so the Service finds the Pods. `--tcp=80:80` means Service port 80 → container
port 80, and `--node-port=30080` picks the port that the course config maps to your computer.

```bash
# on your computer
kubectl config use-context kind-course
kubectl create deployment web --image=nginx:1.30
kubectl create service nodeport web --tcp=80:80 --node-port=30080
kubectl rollout status deployment/web
curl -s http://127.0.0.1:30080 | grep title
```

```text
Switched to context "kind-course".
deployment.apps/web created
service/web created
deployment "web" successfully rolled out
<title>Welcome to nginx!</title>
```

If `curl` hangs or is refused, check `kubectl get svc web` (the `PORT(S)` column must show
`80:30080/TCP`) and that you created the cluster with the course config, which holds the port mapping.

Cleanup:

```bash
# on your computer
kubectl delete service web
kubectl delete deployment web
```

</details>

### ★★★ Challenge 3: a working three-node kubeadm cluster

Using Multipass (or Vagrant), build the three VMs and a kubeadm cluster with the course scripts. The
task is complete when, on `controlplane`, `ssh worker-2 hostname` prints `worker-2` without asking for a
password, and `kubectl get nodes -o wide` shows `controlplane`, `worker-1` and `worker-2` as `Ready`
with three different `INTERNAL-IP` addresses.

<details><summary>Solution</summary>

```bash
# on your computer - Linux or macOS, from the repository root (Windows: create-vms.ps1, see Option B)
bash labs/vms/multipass/create-vms.sh
multipass shell controlplane
```

```bash
# on controlplane
ssh worker-2 hostname                              # prints: worker-2
sudo bash ~/labs/kubeadm/install-prereqs.sh
ssh worker-1 'sudo bash ~/labs/kubeadm/install-prereqs.sh'
ssh worker-2 'sudo bash ~/labs/kubeadm/install-prereqs.sh'
sudo bash ~/labs/kubeadm/init-controlplane.sh      # prints the join command at the end
```

Run the printed `sudo kubeadm join ...` on `worker-1` and on `worker-2` (for example
`ssh worker-1 'sudo kubeadm join ...'`, pasting the whole printed command between the quotes; details in
[`kubeadm/join-worker.md`](kubeadm/join-worker.md)). Then verify:

```bash
# on controlplane
kubectl get nodes -o wide
```

The expected output is the one shown in
[Building the kubeadm cluster on your VMs](#building-the-kubeadm-cluster-on-your-vms). If a node shows
`10.0.2.15` (Vagrant) or stays `NotReady`, use the [Troubleshooting](#troubleshooting) table.

</details>

## Key takeaways

- Two lab environments: **kind** for everything done through the Kubernetes API, **three kubeadm VMs**
  for everything done on the nodes. Each module's header tells you which one it needs.
- The kind cluster is called `course` (context `kind-course`, nodes `course-control-plane`,
  `course-worker`, `course-worker2`); the VMs are `controlplane`, `worker-1`, `worker-2`. Replace node
  names when a lab was written for the other environment.
- Breaking things is part of the course. Reset kind with `labs/scripts/reset-kind.sh`; re-run the
  idempotent VM and kubeadm scripts after an error instead of starting over by hand.
- Always check which cluster you are on before you change anything (`kubectl config current-context`,
  or the prompt on a VM).
- Back up static Pod manifests to `/tmp/` or `/root/`, never inside `/etc/kubernetes/manifests/`.
- Nodes that are `NotReady` right after a build usually mean the CNI plugin is not running yet: wait,
  then look at its Pods.
- Stop VMs between sessions instead of deleting them; a changed IP or a deleted VM means rebuilding the
  cluster.

## Further reading

- kind — Quick Start and configuration: <https://kind.sigs.k8s.io/docs/user/quick-start/>,
  <https://kind.sigs.k8s.io/docs/user/configuration/>
- kind on WSL2: <https://kind.sigs.k8s.io/docs/user/using-wsl2/>
- Installing kubeadm: <https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/>
- Container runtimes (containerd, cgroup driver): <https://kubernetes.io/docs/setup/production-environment/container-runtimes/>
- Ports and protocols: <https://kubernetes.io/docs/reference/networking/ports-and-protocols/>
- Calico on-premises install (operator): <https://docs.tigera.io/calico/latest/getting-started/kubernetes/self-managed-onprem/onpremises>
- Multipass documentation: <https://documentation.ubuntu.com/multipass/latest/>
- Vagrant documentation: <https://developer.hashicorp.com/vagrant/docs>
- minikube multi-node: <https://minikube.sigs.k8s.io/docs/tutorials/multi_node/>

Next: [0.05 — Lab setup](../level-0-foundations/0.05-lab-setup.md) (first time here) or
[2.02 — Building a cluster with kubeadm](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md).

> **Lab check:** steps in "Option A — kind on your computer" (create the course cluster, verify, NodePort 30080 mapping, reset with reset-kind.sh and with the PowerShell commands, the single-node cluster, kindnet NetworkPolicy enforcement), "Terminal setup and lab rules" (exam-shell-setup.sh, static Pod manifest backup) and the port-30080 conflict row of "Troubleshooting" were executed on kind v0.33.0 / Kubernetes v1.37.0 on 2026-11-28; Options B–D (Multipass, Vagrant, cloud VMs), "Building the kubeadm cluster on your VMs" and minikube need VMs or other tools and were only checked statically.
