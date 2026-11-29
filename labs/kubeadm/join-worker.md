# Joining worker-1 and worker-2 to the cluster

This page is the last step of the kubeadm build. Module
[2.02 — Building a cluster with kubeadm](../../level-2-cka/2.02-building-a-cluster-with-kubeadm.md) explains
what happens inside `kubeadm join`; here you only find the exact steps.

**Prerequisites**

- `install-prereqs.sh` has finished on **all three** nodes (same Kubernetes minor on every node).
- `init-controlplane.sh` has finished on `controlplane` and `kubectl get nodes` there shows
  `controlplane   Ready`.
- The workers can reach `controlplane` on TCP port 6443 (the API server).

## Step 1 — get a join command

A **bootstrap token** is a short-lived password that lets a new machine introduce itself to the
cluster. `init-controlplane.sh` printed a ready-made command and saved it in
`/root/kubeadm-join-command.sh`. Tokens expire after 24 hours, so if you join later, create a new one:

```bash
# on controlplane
sudo kubeadm token create --print-join-command
```

Expected output (your IP, token and hash differ):

```text
kubeadm join 192.168.56.10:6443 --token 3x7k2p.lq9v0m8r1c4t6y2w --discovery-token-ca-cert-hash sha256:5f1c0d...e93a
```

The parts of that command:

| Part | Meaning |
|------|---------|
| `192.168.56.10:6443` | Where the API server listens (the controlplane IP; Multipass IPs look different). |
| `--token` | The bootstrap token. Anyone who has it can join a machine for 24 h, so treat it as a secret. |
| `--discovery-token-ca-cert-hash` | SHA-256 hash of the cluster CA public key. The worker checks it so it cannot be tricked into joining a fake control plane. |

## Step 2 — run it on each worker

Run the printed command **with sudo** on `worker-1`, then on `worker-2`:

```bash
# on worker-1   (then repeat on worker-2)
sudo kubeadm join 192.168.56.10:6443 --token <token> --discovery-token-ca-cert-hash sha256:<hash>
```

Expected output (end):

```text
This node has joined the cluster:
* Certificate signing request was sent to apiserver and a response was received.
* The Kubelet was informed of the new secure connection details.

Run 'kubectl get nodes' on the control-plane to see this node join the cluster.
```

### Shortcuts (same result, fewer windows)

From **controlplane**, using the SSH keys the VM scripts set up (`ssh worker-1` works without a
password, and the default user has password-less sudo):

```bash
# on controlplane
JOIN="$(sudo kubeadm token create --print-join-command)"
for w in worker-1 worker-2; do ssh "$w" "sudo $JOIN"; done
```

From **your computer** with Multipass (bash on Linux/macOS):

```bash
# on your computer
JOIN="$(multipass exec controlplane -- sudo kubeadm token create --print-join-command)"
for w in worker-1 worker-2; do multipass exec "$w" -- sudo $JOIN; done
```

The same in PowerShell on Windows:

```powershell
# on your computer (PowerShell)
$join = (multipass exec controlplane '--' sudo kubeadm token create --print-join-command).Trim()
foreach ($w in 'worker-1','worker-2') { multipass exec $w '--' sudo bash -c $join }
```

(`'--'` is quoted on purpose: PowerShell can swallow a bare `--`, and multipass needs it to know
where its own options end.)

From **your computer** with Vagrant (run inside `labs/vms/vagrant`):

```bash
# on your computer
JOIN="$(vagrant ssh controlplane -c 'sudo kubeadm token create --print-join-command' 2>/dev/null | tr -d '\r')"
for w in worker-1 worker-2; do vagrant ssh "$w" -c "sudo $JOIN"; done
```

## Step 3 — verify

```bash
# on controlplane
kubectl get nodes -o wide
```

Expected output after about a minute (shown for Vagrant; the right-hand columns are cut here and
show the Ubuntu 24.04 point release, its kernel and `containerd://2.4.x`):

```text
NAME           STATUS   ROLES           AGE   VERSION   INTERNAL-IP     EXTERNAL-IP   ...
controlplane   Ready    control-plane   12m   v1.37.3   192.168.56.10   <none>        ...
worker-1       Ready    <none>          70s   v1.37.3   192.168.56.11   <none>        ...
worker-2       Ready    <none>          65s   v1.37.3   192.168.56.12   <none>        ...
```

Check that every node runs a Calico agent and that Pods land on the workers:

```bash
# on controlplane
kubectl get pods -n calico-system -o wide          # one calico-node Pod per node, all Running
kubectl create deployment hello --image=nginx:1.30 --replicas=2
kubectl get pods -l app=hello -o wide              # NODE column: worker-1 / worker-2
kubectl delete deployment hello
```

Optional: give the workers a role label so `ROLES` is not `<none>` (purely cosmetic):

```bash
# on controlplane
kubectl label node worker-1 worker-2 node-role.kubernetes.io/worker=
```

## If it doesn't work

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `couldn't validate the identity of the API Server` / `token id ... is invalid` | Token expired (24 h) or mistyped | Create a new one: `sudo kubeadm token create --print-join-command`. |
| Join hangs at `[preflight] Running pre-flight checks` then times out | Worker cannot reach `controlplane:6443` (firewall, wrong IP) | From the worker: `nc -zv <controlplane-ip> 6443`. On cloud VMs open 6443 between the nodes. |
| `[ERROR FileAvailable--etc-kubernetes-kubelet.conf]: /etc/kubernetes/kubelet.conf already exists` | The node joined before (or a join half-failed) | On that worker: `sudo kubeadm reset -f`, then join again. On controlplane, remove the stale node: `kubectl delete node worker-1`. |
| `[WARNING Swap]: swap is supported for cgroup v2 only...` during preflight, then the join times out and `journalctl -u kubelet` shows `running with swap on is not supported` | Swap is on (kubeadm only warns; the kubelet refuses to start) | Re-run `install-prereqs.sh` (it turns swap off), or `sudo swapoff -a`; then `sudo kubeadm reset -f` and join again. |
| `[ERROR CRI]: container runtime is not running` | containerd config disables the CRI plugin | Re-run `install-prereqs.sh`; it regenerates `/etc/containerd/config.toml` when `cri` is disabled. |
| Worker stays `NotReady` | Calico not running on that node yet (image pull), or the node registered the wrong IP | `kubectl -n calico-system get pods -o wide`; `kubectl describe node worker-1`. On Vagrant check `INTERNAL-IP` is `192.168.56.x`, not `10.0.2.15` (see `labs/README.md`). |
| Two nodes show the same name | Cloned VMs with identical hostnames | Give each VM a unique hostname **before** joining; `kubeadm reset -f` and re-join. |
