# Appendix C — Troubleshooting Flowcharts

> **Level:** Intermediate (CKA) and up · **Use:** quick reference during practice and on call · **Exam weight:** Troubleshooting (30%), the largest CKA domain
> **Lab environment:** reference only. The kubectl checks work on kind ✅ and kubeadm VMs. The node and control-plane checks are written for the kubeadm VMs (`controlplane`, `worker-1`, `worker-2`) ⚠️; each chart says how to run them inside a kind node container.

This appendix turns the method from [2.14 — Troubleshooting methodology](../level-2-cka/2.14-troubleshooting-methodology.md) and the break-fix practice from [2.15 — Troubleshooting labs](../level-2-cka/2.15-troubleshooting-labs.md) into six decision charts:

1. [Pod not running](#1-pod-not-running) (Pending, ContainerCreating, ImagePullBackOff, CreateContainerConfigError, CrashLoopBackOff, OOMKilled)
2. [Service unreachable](#2-service-unreachable) (selectors, EndpointSlices, targetPort, NetworkPolicy, kube-proxy)
3. [Node NotReady](#3-node-notready) (kubelet, containerd, CNI, certificates, disk and memory pressure)
4. [API server down](#4-api-server-down) (static Pod manifest, etcd, certificates, crictl and journalctl)
5. [PVC Pending](#5-pvc-pending) (StorageClass, provisioner, access modes, node affinity of local and hostPath PVs)
6. [DNS failing](#6-dns-failing) (CoreDNS Pods, the kube-dns Service, resolv.conf, NetworkPolicy egress to port 53)

The charts are not a substitute for understanding. They are what you reach for when you are tired, stressed or short on time, and they keep you from skipping a check. If a box in a chart surprises you, read the linked module section first.

## How to use this appendix

**Start with the triage question, not with a chart.** A broken lower layer breaks everything above it, so the [where to start](#where-to-start) chart below asks the quick questions bottom-up: does the API answer, are the nodes Ready, are the Pods Running? The answer sends you to one of the six charts.

**Every check has an ID.** A box such as `P2: k describe pod` in a chart has a matching section (`### P2 — ...`) below that chart, with the exact commands and what to look for in their output. The letters are: **P** Pod, **S** Service, **N** node, **A** API server and control plane, **V** volume (PVC), **D** DNS.

**Placeholders.** Inside the charts, placeholders are written in capitals (`SVC`, `NS`, `NODE`) because Mermaid treats angle brackets as HTML. In the command blocks they are written `<svc>`, `<ns>`, `<pod>`, `<node>`, `<container>`: replace them, brackets included.

**Where commands run.** Every command block starts with a comment:

| Comment | Meaning on the kubeadm VMs | Meaning on kind |
|---|---|---|
| `# on your computer` | wherever `kubectl` works: your computer, `controlplane`, or the exam host the task told you to `ssh` to | your computer, context `kind-course` |
| `# on controlplane` | a root shell on the control-plane node (`ssh controlplane`, then `sudo -i`) | `docker exec -it course-control-plane bash` |
| `# on the broken node` | a root shell on the node named in the symptom (`ssh worker-1`, then `sudo -i`) | `docker exec -it course-worker bash` (or `course-worker2`) |
| `# inside the pod` | a shell opened with `k exec -it <pod> -- sh` | the same |

kind node images have no `sudo` and you are already root there, so type the node commands without it. On the VMs, either work in a `sudo -i` root shell (as this appendix assumes) or put `sudo` in front of each node command.

**About `k`.** `k` is the alias for `kubectl` set up in [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md). If your shell does not have it yet:

```bash
# on your computer (and on every exam host you ssh to)
alias k=kubectl
source <(kubectl completion bash)
complete -o default -F __start_kubectl k
```

**The six-step method still applies.** Observe the exact symptom, locate the layer, collect evidence, form one hypothesis, change one thing (back up files to `/root/` or `/tmp/` first, never inside `/etc/kubernetes/manifests/`), verify the end state. The charts cover steps 2 to 4; the fix and the verification are yours.

## Where to start

This is the opening sequence from [2.14 — The big picture](../level-2-cka/2.14-troubleshooting-methodology.md#the-big-picture), with each exit pointing at a chart in this appendix.

```mermaid
flowchart TD
    S(["Something is broken"]) --> Q1{"Does 'k get nodes' answer at all?"}
    Q1 -->|"No: refused, EOF, TLS timeout, x509, Unauthorized"| C4["Chart 4: API server down"]
    Q1 -->|"Yes"| Q2{"Is any node NotReady?"}
    Q2 -->|"Yes"| C3["Chart 3: Node NotReady"]
    Q2 -->|"No"| Q3{"Are the Pods Running and Ready?"}
    Q3 -->|"No, and a PVC is Pending"| C5["Chart 5: PVC Pending"]
    Q3 -->|"No"| C1["Chart 1: Pod not running"]
    Q3 -->|"Yes, but clients fail"| Q4{"What does the client print?"}
    Q4 -->|"Could not resolve host, bad address, NXDOMAIN"| C6["Chart 6: DNS failing"]
    Q4 -->|"Connection refused or a timeout"| C2["Chart 2: Service unreachable"]
```

The three questions as commands:

```bash
# on your computer
k get nodes                                                 # does kubectl work? are the nodes Ready?
k get pods -A | grep -v -E 'Running|Completed'              # everything that is not happy, cluster-wide
k get events -A --field-selector type=Warning --sort-by=.lastTimestamp | tail -20   # what went wrong recently
```

`grep -v -E 'Running|Completed'` also hides Pods that are `Running` but not Ready (`0/1`), so look at the `READY` and `RESTARTS` columns too. If the first command fails with `The connection to the server ... was refused`, go straight to [chart 4](#4-api-server-down).

## 1. Pod not running

A Pod that is not `Running` and `Ready` tells you why in three places: the `STATUS` column, the events at the bottom of `k describe pod`, and the logs of the previous container run. The chart is split in two, because the evidence is different. **Chart 1a** covers containers that **never started** (the scheduler, the image, the configuration or the volumes stopped them). **Chart 1b** covers containers that **started and then failed** (the process crashed, was killed, or never became Ready).

Deeper explanations: [2.14 — Layer 1: Application and Pod](../level-2-cka/2.14-troubleshooting-methodology.md#layer-1-application-and-pod). Practice: [2.15 — Scenario 4 (scheduler down)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-4--scheduler-down) and [Scenario 8 (image pull failures)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-8--image-pull-failures-and-pull-secrets).

### Chart 1a — The container never started

```mermaid
flowchart TD
    A(["Pod not Running"]) --> P1["P1: k get pod -o wide<br/>read STATUS, NODE, RESTARTS"]
    P1 --> Q{"What does STATUS say?"}
    Q -->|"Pending, NODE is none"| P2["P2: k describe pod<br/>read the FailedScheduling event"]
    P2 -->|"Insufficient cpu or memory"| F1["Lower the requests,<br/>or free or add capacity"]
    P2 -->|"didn't match node affinity/selector"| F2["Fix nodeSelector or affinity,<br/>or label a node if the task allows it"]
    P2 -->|"had untolerated taint"| F3["Add a toleration,<br/>or remove the taint if that is the intent"]
    P2 -->|"node(s) were unschedulable"| F4["k uncordon NODE"]
    P2 -->|"unbound immediate PersistentVolumeClaims"| G5["Go to chart 5: PVC Pending"]
    P2 -->|"no events at all"| G4["Scheduler down or wrong schedulerName:<br/>chart 4, check A9"]
    Q -->|"ContainerCreating for minutes"| P3["P3: k describe pod<br/>FailedMount, FailedCreatePodSandBox"]
    P3 -->|"FailedMount: configmap or secret not found"| F5["Create the object,<br/>or fix the volume reference"]
    P3 -->|"FailedMount or FailedAttachVolume on a PVC"| G5
    P3 -->|"FailedCreatePodSandBox: CNI error"| G3["Go to chart 3, check N6"]
    Q -->|"ErrImagePull, ImagePullBackOff"| P4["P4: k describe pod<br/>read the 'Failed to pull image' line"]
    P4 -->|"not found"| F6["Fix the image name or tag<br/>k set image"]
    P4 -->|"401, 403, pull access denied"| P5["P5: imagePullSecrets:<br/>does the secret exist in this namespace?"]
    P5 --> F7["Create the docker-registry secret,<br/>reference it in the Pod or ServiceAccount"]
    P4 -->|"i/o timeout, no such host"| P6["P6: crictl pull on that node"]
    P6 --> F8["Fix the node's DNS, proxy or firewall:<br/>chart 3"]
    P4 -->|"toomanyrequests"| F9["Registry rate limit:<br/>wait, authenticate, or use a mirror"]
    Q -->|"InvalidImageName"| F10["Fix the image string:<br/>no capitals, spaces or stray characters"]
    Q -->|"CreateContainerConfigError"| P7["P7: k describe pod<br/>configmap, secret or key not found"]
    P7 --> F11["Create the object or key,<br/>or fix the name in env or envFrom"]
    Q -->|"CreateContainerError, RunContainerError"| P8["P8: k describe pod<br/>command, workingDir, mount"]
    P8 --> F12["Fix the command or the image"]
    Q -->|"Crashing, OOMKilled, 0/1, Init, Completed, Evicted"| G1b["Go to chart 1b"]
```

### Chart 1b — The container started, then failed

```mermaid
flowchart TD
    A(["Container started, Pod still unhealthy"]) --> Q{"What does P1 show?"}
    Q -->|"CrashLoopBackOff or Error, RESTARTS climbing"| P9["P9: k logs --previous<br/>and Last State in k describe pod"]
    P9 -->|"Reason OOMKilled, exit 137"| P10["P10: compare the memory limit<br/>with real usage"]
    P10 --> F1["Raise limits.memory,<br/>or fix the memory leak"]
    P9 -->|"exit 1 or 2, an error in the logs"| F2["Fix the app's config:<br/>env vars, ConfigMap, arguments"]
    P9 -->|"exit 126 or 127"| F3["Fix command or args:<br/>binary missing or not executable"]
    P9 -->|"exit 0, but it is a Deployment"| F4["The command must stay in the foreground"]
    P9 -->|"events: Liveness probe failed"| P11["P11: compare the probe with<br/>the app's real port and path"]
    P11 --> F5["Fix port, path or initialDelaySeconds,<br/>or add a startupProbe"]
    Q -->|"OOMKilled"| P10
    Q -->|"Running, READY 0/1"| P11
    Q -->|"Init:0/1, Init:Error, Init:CrashLoopBackOff"| P12["P12: k logs POD -c INIT-CONTAINER"]
    P12 --> F6["Fix what the init container waits for,<br/>or its command"]
    Q -->|"Completed"| P13["P13: Job or one-shot Pod?"]
    P13 -->|"Yes"| F7["Not a failure: read the result with k logs"]
    P13 -->|"No, a long-running app"| F4
    Q -->|"Evicted"| G3["Node pressure: chart 3, check N8"]
    Q -->|"Unknown, or Terminating for minutes"| P14["P14: k get nodes, finalizers"]
    P14 -->|"node NotReady"| G3b["Go to chart 3"]
    P14 -->|"finalizer never removed"| F8["Fix the controller that owns the finalizer;<br/>force-delete only as a last resort"]
```

### P1 — Read the status, the node and the restart count

```bash
# on your computer
k get pod <pod> -n <ns> -o wide
k get pod <pod> -n <ns> -o custom-columns='NAME:.metadata.name,PHASE:.status.phase,WAIT:.status.containerStatuses[0].state.waiting.reason,LAST:.status.containerStatuses[0].lastState.terminated.reason,EXIT:.status.containerStatuses[0].lastState.terminated.exitCode'
```

- `NODE <none>`: the Pod was never scheduled. Go to P2.
- `STATUS` is computed by kubectl; the Pod **phase** and the container **state** underneath can disagree with it. A crash-looping Pod has phase `Running`.
- **A growing `RESTARTS` count is a crash loop, whatever `STATUS` says.** On v1.37 the column flips between `Error` (or `OOMKilled`) and `CrashLoopBackOff`.
- `LAST` and `EXIT` come from `lastState`: how the **previous** run ended. That is where crash causes hide.

### P2 — Why did the scheduler say no?

```bash
# on your computer
k describe pod <pod> -n <ns> | sed -n '/Events:/,$p'
k get nodes --show-labels                                            # labels for nodeSelector and affinity
k describe nodes | grep -E '^Name:|^Taints:'                         # every node's taints
k describe node <node> | sed -n '/Allocated resources/,/Events/p'    # requests vs allocatable
k get pod <pod> -n <ns> -o jsonpath='{.spec.schedulerName}{"\n"}'   # default-scheduler?
```

The `FailedScheduling` message is a tally: `0/3 nodes are available: 1 node(s) had untolerated taint(s), 2 Insufficient cpu.` Each node is rejected for one reason. The scheduler compares **requests** (not real usage) with each node's **allocatable** resources, so a node at 5% CPU usage can still reject a Pod.

| Message fragment | Fix |
|---|---|
| `Insufficient cpu` / `Insufficient memory` | Lower the requests, or free or add capacity |
| `didn't match Pod's node affinity/selector` | Fix the selector, or label a node if the task allows it |
| `had untolerated taint(s)` | Add a toleration, or remove the taint if that is the intent |
| `node(s) were unschedulable` | `k uncordon <node>` if the node should take work again |
| `pod has unbound immediate PersistentVolumeClaims` | [Chart 5](#5-pvc-pending) |
| `didn't match pod anti-affinity rules` | Relax the rule or add nodes |

**No events at all** after a minute means nobody tried to schedule the Pod: the kube-scheduler is down ([A9](#a9--kubectl-works-but-nothing-is-scheduled-or-created)) or `schedulerName` names a scheduler that does not exist.

Most Pod fields are immutable. For a Pod owned by a Deployment, fix the Deployment (`k edit deploy <name>`). For a bare Pod, export, fix and recreate it in one step:

```bash
# on your computer
k get pod <pod> -n <ns> -o yaml > /tmp/<pod>.yaml
vim /tmp/<pod>.yaml                     # fix the field
k replace --force -f /tmp/<pod>.yaml    # deletes the old Pod and creates the fixed one
```

### P3 — Stuck in ContainerCreating

```bash
# on your computer
k describe pod <pod> -n <ns> | sed -n '/Events:/,$p'   # FailedMount, FailedAttachVolume, FailedCreatePodSandBox
k get configmap,secret -n <ns>                          # does a referenced volume source exist?
k get pvc -n <ns>                                       # is the claim Bound?
```

- `FailedMount` with `configmap "x" not found` or `secret "x" not found`: a ConfigMap or Secret used as a **volume** is missing. Create it, or fix the name. (The same object missing in `env` gives `CreateContainerConfigError` instead, see P7.)
- `FailedMount` or `FailedAttachVolume` / `Multi-Attach error` on a PVC: a storage problem, see [chart 5](#5-pvc-pending).
- `FailedCreatePodSandBox` mentioning the network or CNI: the **Pod sandbox** (the network namespace and IP that the runtime sets up before any container starts) could not be created on that node. Check the node's CNI with [N6](#n6--is-the-cni-configured-on-the-node).

### P4 — Read the registry's answer

```bash
# on your computer
k describe pod <pod> -n <ns> | sed -n '/Events:/,$p' | grep -E 'Failed|BackOff'
k get pod <pod> -n <ns> -o jsonpath='{.spec.containers[*].image}{"\n"}'
```

The `sed` keeps only the events; without it `grep BackOff` also matches the `Reason: ImagePullBackOff` line higher up. Read the **end** of the `Failed to pull image` line:

| Message ends with | Cause | Next |
|---|---|---|
| `not found` | The tag or repository does not exist (typo) | Fix the image |
| `pull access denied`, `401 Unauthorized`, `403 Forbidden`, `failed to authorize` | Private image without working credentials | P5 |
| `dial tcp ...: i/o timeout`, `no such host` | The **node** cannot reach the registry | P6 |
| `toomanyrequests` | Registry rate limit (Docker Hub) | Wait, authenticate, or use a mirror |

The image is one of the few Pod fields you may change in place:

```bash
# on your computer
k set image pod/<pod> -n <ns> <container>=nginx:1.30                # bare Pod
k set image deployment/<deploy> -n <ns> <container>=nginx:1.30      # Deployment
k rollout status deployment/<deploy> -n <ns>
```

### P5 — Check the image pull secret

```bash
# on your computer
k get pod <pod> -n <ns> -o jsonpath='{.spec.imagePullSecrets}{"\n"}'     # which secret does the Pod name?
k get secret <secret> -n <ns>                                             # does it exist in THIS namespace?
k get events -n <ns> --field-selector reason=FailedToRetrieveImagePullSecret
```

Since v1.37 a missing pull secret shows up as a `FailedToRetrieveImagePullSecret` Warning event, but only when the pull also failed; older clusters log it only in the kubelet journal on the node (`journalctl -u kubelet --no-pager | grep 'pull secret'`). Create the secret in the Pod's namespace and restart the workload:

```bash
# on your computer
k -n <ns> create secret docker-registry regcred \
  --docker-server=<registry> \
  --docker-username=<user> \
  --docker-password='<token>'
k -n <ns> patch serviceaccount default -p '{"imagePullSecrets":[{"name":"regcred"}]}'   # optional: every new Pod of this SA gets it
k -n <ns> rollout restart deployment/<deploy>
```

When the message changes from `anonymous token` to `oauth token` (or `401` stays but the secret is now found), the kubelet **is** sending credentials; check that they are right.

### P6 — Can that node pull at all?

```bash
# on your computer
k get pod <pod> -n <ns> -o wide          # which node?
```

```bash
# on the broken node (the one from the NODE column)
crictl pull nginx:1.30
cat /etc/resolv.conf                     # the node's own DNS servers
```

If `crictl pull` fails with the same `i/o timeout` or `no such host`, the problem is the node's network, DNS, proxy or firewall, not Kubernetes. That is a Layer 3 problem: see [chart 3](#3-node-notready).

### P7 — CreateContainerConfigError: a missing reference

```bash
# on your computer
k describe pod <pod> -n <ns> | grep -E 'Error:|not found|couldn.t find key'
k get configmap <name> -n <ns> -o yaml       # does the object exist? does it have the key?
k get secret <name> -n <ns>
```

Typical messages: `Error: configmap "app-config" not found`, `secret "x" not found`, `couldn't find key db_host in ConfigMap <ns>/app-config`. The container never ran, so `k logs` shows nothing. Create the object or the key (or fix the name in the Pod spec). The kubelet retries on its own; the Pod starts without being recreated:

```bash
# on your computer
k create configmap app-config -n <ns> --from-literal=db_host=db.<ns>.svc.cluster.local
k get pod <pod> -n <ns> -w          # watch it turn Running; Ctrl+C to stop
```

### P8 — CreateContainerError or RunContainerError

```bash
# on your computer
k describe pod <pod> -n <ns> | sed -n '/Events:/,$p'
k get pod <pod> -n <ns> -o jsonpath='{.spec.containers[0].command}{" "}{.spec.containers[0].args}{"\n"}'
```

The runtime could not create or start the process: a `command` binary that is not in the image (`executable file not found in $PATH`), a bad `workingDir`, or a bad mount. Fix the command or pick the right image.

### P9 — Read the crashed run

```bash
# on your computer
k logs <pod> -n <ns> --previous                  # add -c <container> for multi-container Pods
k logs <pod> -n <ns>                             # if --previous says "unable to retrieve container logs"
k describe pod <pod> -n <ns> | sed -n '/State:/,/Restart Count/p'
```

`Started` and `Finished` in the same second means the process died immediately: configuration, not a slow leak. The exit code narrows it down:

| Exit code | Meaning | Usual cause |
|---|---|---|
| `0` | Success | The command finished; in a Deployment it must stay in the foreground |
| `1`, `2` | Application error | Bad config, missing env var. Read the logs |
| `126` | Command not executable | Permission bits, wrong-architecture binary |
| `127` | Command not found | Typo in `command`, binary missing in a minimal image |
| `137` | 128 + 9, SIGKILL | `OOMKilled` (check `Reason`), or killed after the grace period |
| `139` | 128 + 11, SIGSEGV | Segmentation fault in the app |
| `143` | 128 + 15, SIGTERM | Asked to stop (deletion, liveness restart) and obeyed |

> **Exam trap:** `unable to retrieve container logs ...` is printed on standard output and kubectl still exits 0. If a task says "save the crashed container's logs to a file", `cat` the file afterwards to make sure it holds logs, not that error.

When the image has no shell or the container keeps crashing, `kubectl debug` gets you inside: `k debug <pod> -n <ns> -it --copy-to=<pod>-debug --container=<container> -- sh` clones the Pod with a shell you control (delete the copy afterwards).

### P10 — OOMKilled: compare the limit with the real usage

```bash
# on your computer
k describe pod <pod> -n <ns> | sed -n '/Last State:/,/Restart Count/p;/Limits:/,/Requests:/p'
k top pod <pod> -n <ns> --containers          # needs metrics-server (2.09)
```

`Reason: OOMKilled` with `Exit Code: 137` means the kernel killed the container for crossing its own `limits.memory`. Raise the limit to what the app really needs, or fix the leak. For a Deployment, change the Deployment (`k edit deploy <deploy> -n <ns>`); a running Pod's resources can also be resized in place (GA since v1.35, see [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)).

Do not confuse this with `STATUS Evicted` and `The node was low on resource: memory`: that is the **node** running out of memory, a Layer 3 problem ([N8](#n8--is-the-node-under-disk-memory-or-pid-pressure)).

### P11 — Probes: is the app wrong, or the probe?

```bash
# on your computer
k describe pod <pod> -n <ns> | grep -E 'Liveness|Readiness|Startup|probe failed'
k get pod <pod> -n <ns> -o jsonpath='{.spec.containers[0].livenessProbe}{"\n"}{.spec.containers[0].readinessProbe}{"\n"}'
k get pod <pod> -n <ns> -o jsonpath='{.spec.containers[0].ports}{"\n"}'
```

- `Liveness probe failed` followed by `failed liveness probe, will be restarted`: the kubelet kills a container that may be perfectly healthy. Compare the probe's port and path with what the app serves, and give a slow app a `startupProbe` or a longer `initialDelaySeconds`.
- `Readiness probe failed` with `READY 0/1`: the container runs, but its endpoint is marked `ready: false` and the Service sends it no traffic ([chart 2](#2-service-unreachable)).

`containerPort` is documentation only. What counts is the port the process really listens on.

### P12 — An init container has not finished

```bash
# on your computer
k get pod <pod> -n <ns> -o jsonpath='{.spec.initContainers[*].name}{"\n"}'
k logs <pod> -n <ns> -c <init-container>
```

Init containers run one after another, and the app containers wait for all of them. `Init:0/1` that never moves usually means the init container waits for something that never comes (a Service name that does not resolve, a database that is not up). `Init:CrashLoopBackOff` means it crashes: read its logs like P9.

### P13 — Completed: success or bug?

```bash
# on your computer
k logs <pod> -n <ns>
k get pod <pod> -n <ns> -o jsonpath='{.metadata.ownerReferences[0].kind}{" "}{.spec.restartPolicy}{"\n"}'
```

`Completed` means every container exited 0. For a Job, a CronJob run or a Pod with `restartPolicy: Never`, that is success. For a Deployment's Pod it is a bug: the command finished instead of staying in the foreground (a `command:` that overrides the server process, or a script that starts a daemon in the background and exits).

### P14 — Unknown, Terminating or Evicted

```bash
# on your computer
k get nodes                                                          # is the Pod's node NotReady?
k get pod <pod> -n <ns> -o jsonpath='{.metadata.finalizers}{"\n"}'   # a finalizer that nobody removes?
k get events -n <ns> --field-selector reason=Evicted
```

- `Unknown`, or `Terminating` on a `NotReady` node: only the kubelet on that node can confirm the containers are gone. Fix the node ([chart 3](#3-node-notready)). About 5 minutes after a node goes `NotReady`, its Pods are evicted and recreated elsewhere.
- `Terminating` on a healthy node: a **finalizer** (a marker that blocks deletion until a controller has cleaned up) is never removed. Fix the controller.
- `Evicted`: the kubelet removed the Pod because the node was under pressure ([N8](#n8--is-the-node-under-disk-memory-or-pid-pressure)).

A force delete removes the API object without waiting for the kubelet. Use it only when you know the node is really gone; for a StatefulSet Pod it can give you two Pods with the same identity:

```bash
# on your computer
k delete pod <pod> -n <ns> --grace-period=0 --force
```

## 2. Service unreachable

You reach this chart when the backend Pods are `Running` and `Ready`, but clients still fail. A Service is a chain of links (name, ClusterIP, selector, EndpointSlice, kube-proxy rules, `targetPort`, NetworkPolicy, the app), and the fault sits in one link. The client's exact error tells you which part of the chain to open first: **refused** means something answered and rejected the connection, a **timeout** means packets were dropped silently.

Deeper explanations: [2.14 — Layer 2: Service and DNS](../level-2-cka/2.14-troubleshooting-methodology.md#layer-2-service-and-dns) and [2.10 — Troubleshooting Services and DNS](../level-2-cka/2.10-cluster-networking-services-dns.md#troubleshooting-services-and-dns). Practice: [2.15 — Scenario 6 (wrong Service selector)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-6--wrong-service-selector).

```mermaid
flowchart TD
    A(["Clients cannot reach a Service"]) --> S1["S1: test from a throwaway Pod<br/>wget -qO- -T 3 http://SVC.NS"]
    S1 --> Q{"What does the client print?"}
    Q -->|"bad address, Could not resolve host"| G6["Go to chart 6: DNS failing"]
    Q -->|"Connection refused"| S2["S2: k get svc -o wide<br/>right namespace, right port?"]
    S2 --> S3["S3: k get endpointslice<br/>-l kubernetes.io/service-name=SVC"]
    S3 -->|"ENDPOINTS unset, or all ready: false"| S4["S4: selector vs Pod labels,<br/>Pod readiness"]
    S4 -->|"selector matches no Pod"| F1["Fix the Service selector<br/>k patch svc"]
    S4 -->|"Pods match but are 0/1"| G1["Readiness probe failing:<br/>chart 1b, check P11"]
    S3 -->|"Pod IPs listed"| S5["S5: PORTS column vs the port<br/>the app really listens on"]
    S5 -->|"different"| F2["Fix targetPort"]
    S5 -->|"same"| S6["S6: connect to a Pod IP directly<br/>nc -zv -w 3 POD-IP PORT"]
    S6 -->|"Pod refuses too"| F3["The app is not listening on that port<br/>or address: fix the app or its config"]
    S6 -->|"Pod answers, Service does not"| S8["S8: kube-proxy on the client's node"]
    Q -->|"Timeout"| S7["S7: k get netpol -A<br/>does a policy select the client or the server?"]
    S7 -->|"yes"| F4["Add the missing allow rule:<br/>ingress on the server, egress on the client"]
    S7 -->|"no policy applies"| S6b["S6: Pod IP test from the same node<br/>and from another node"]
    S6b -->|"fails only across nodes"| G3["CNI between nodes:<br/>chart 3, check N6"]
    S6b -->|"Pod IP works, Service IP times out"| S8
    S8 --> F5["Restart kube-proxy on that node,<br/>fix its config or the CNI"]
```

### S1 — Reproduce the failure from inside the cluster

ClusterIPs and Pod IPs are not reachable from your computer. Test from a throwaway client Pod, ideally in the client's namespace (NetworkPolicies depend on it):

```bash
# on your computer
k run tmp -n <ns> --rm -it --restart=Never --image=busybox:1.37 -- wget -qO- -T 3 http://<svc>.<ns>
```

BusyBox has no `curl`: use `wget -qO-` (`-T 3` is a 3-second timeout) and `nc -zv`. Read the result:

| Client prints | Meaning | Next |
|---|---|---|
| `wget: bad address`, `Could not resolve host`, `NXDOMAIN` | DNS gave no answer for the name | [Chart 6](#6-dns-failing) |
| `can't connect to remote host (10.96.x.x): Connection refused` | The name resolved; something rejected the connection: no ready endpoints, or nothing listens on `targetPort` | S2 to S6 |
| `download timed out` (wget), `Connection timed out` | Packets were dropped: NetworkPolicy, broken CNI between nodes, firewall | S7 |
| HTTP `502` / `503` | A proxy or gateway in front had no healthy backend | The Gateway/Ingress backend, or the app |

A NetworkPolicy never answers "refused"; it drops packets, so a blocked connection always **times out**.

### S2 — Does the Service exist, where you think it does?

```bash
# on your computer
k get svc <svc> -n <ns> -o wide
k describe svc <svc> -n <ns> | grep -E 'Selector|Port|TargetPort|Endpoints'
```

Check the namespace, the `port` the client uses, the `targetPort` and the `Selector`. The `Endpoints:` line of `k describe svc` lists only **ready** endpoints, a quick cross-check for S3.

### S3 — Does the Service have ready endpoints?

```bash
# on your computer
k get endpointslice -n <ns> -l kubernetes.io/service-name=<svc>
k get endpointslice -n <ns> -l kubernetes.io/service-name=<svc> -o yaml | grep -E 'addresses|ready:|port:'
```

```text
NAME            ADDRESSTYPE   PORTS     ENDPOINTS   AGE
web-svc-6lz5n   IPv4          <unset>   <unset>     7m41s
```

`ENDPOINTS <unset>` means the selector picked no Pod. Slice names have a random suffix and one Service can have several slices, which is why you select them by the `kubernetes.io/service-name` label. A slice also lists Pods that are **not** Ready, with `ready: false`; kube-proxy sends them no traffic. With no ready endpoint, kube-proxy installs a reject rule, so the client gets an immediate `Connection refused`.

> **Updated from the source guide:** the guide's diagnostic matrix (p.17) uses `k get endpoints <svc>`. The v1 Endpoints API is deprecated since Kubernetes v1.33 and `kubectl get endpoints` now prints `Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice`. The old command still works; EndpointSlices are the current API.

### S4 — Does the selector match the Pods, and are they Ready?

```bash
# on your computer
k get svc <svc> -n <ns> -o jsonpath='{.spec.selector}{"\n"}'
k get pods -n <ns> --show-labels
k get pods -n <ns> -l <key>=<value>              # the Service's selector, typed by hand
```

`No resources found` for the selector proves the mismatch (for example the Service selects `app=front-end`, the Pods carry `app=frontend`). Fix the Service, not the Deployment, unless the task says otherwise:

```bash
# on your computer
k -n <ns> patch svc <svc> -p '{"spec":{"selector":{"app":"frontend"}}}'
k get endpointslice -n <ns> -l kubernetes.io/service-name=<svc>     # IPs appear within seconds
```

If the labels match but the Pods show `READY 0/1`, the readiness probe fails: go to [P11](#p11--probes-is-the-app-wrong-or-the-probe).

### S5 — Does targetPort match the port the app listens on?

The `PORTS` column of the EndpointSlice is the `targetPort` traffic is sent to. Compare it with the port the process **really** listens on, not with `containerPort` (which is documentation only). For the nginx image, read its config:

```bash
# on your computer
k -n <ns> exec deploy/<deploy> -- sh -c 'grep -hE "^ *listen" /etc/nginx/conf.d/*.conf'
k -n <ns> patch svc <svc> --type json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
```

Remember the images whose port differs from the usual one: `nginx/nginx-unprivileged` listens on `8080`, not `80`. After every fix, re-run the S1 test: in [2.15 Scenario 6](../level-2-cka/2.15-troubleshooting-labs.md#scenario-6--wrong-service-selector) the same `Connection refused` came first from the empty selector and then from the wrong `targetPort`.

### S6 — Bypass the Service: test a Pod IP directly

```bash
# on your computer
k get pods -n <ns> -l <key>=<value> -o wide          # Pod IPs and the nodes they run on
k run tmp -n <ns> --rm -it --restart=Never --image=busybox:1.37 -- nc -zv -w 3 <pod-ip> <port>
# the same test from a client on a chosen node (the Pod's own node, then a different one):
k run tmp -n <ns> --rm -it --restart=Never --image=busybox:1.37 --overrides='{"spec":{"nodeName":"<node>"}}' -- nc -zv -w 3 <pod-ip> <port>
```

This splits the chain in two:

- The Pod refuses too: the app does not listen on that port or address. Fix the app. (A timeout here points at a NetworkPolicy, S7.)
- The Pod answers, the Service does not: the fault is in the selector, the ports or kube-proxy (S8).
- A client on the Pod's own node works, a client on another node times out: Pod-to-Pod traffic between nodes is broken, which is the CNI ([N6](#n6--is-the-cni-configured-on-the-node)).

### S7 — Is a NetworkPolicy dropping the traffic?

```bash
# on your computer
k get netpol -A
k describe netpol <policy> -n <ns>
k get pods -n <ns> --show-labels               # which Pods do the policies' podSelectors pick?
k get ns --show-labels                         # namespaceSelectors match namespace labels
```

Once any policy selects a Pod for a direction (`Ingress` or `Egress`), everything not explicitly allowed in that direction is dropped. Check both ends: an **ingress** policy in the server's namespace, and an **egress** policy in the client's namespace (which also needs a DNS rule, see [D6](#d6--does-a-networkpolicy-block-egress-to-port-53)). Watch for the AND/OR trap: `namespaceSelector` and `podSelector` in the **same** list item mean AND, in two items mean OR ([2.12](../level-2-cka/2.12-network-policies.md#the-andor-trap)). Plain Flannel does not enforce NetworkPolicy at all; kindnet, Calico and Cilium do.

### S8 — Is kube-proxy healthy on the client's node?

kube-proxy, a DaemonSet on every node, turns Services and EndpointSlices into kernel rules. If it is down or stuck on one node, existing rules keep working but changes are not applied there, so Services fail only from Pods on that node.

```bash
# on your computer
k get pods -n kube-system -l k8s-app=kube-proxy -o wide
k logs -n kube-system -l k8s-app=kube-proxy --tail=20
k -n kube-system get configmap kube-proxy -o jsonpath='{.data.config\.conf}' | grep 'mode:'   # mode: "" means iptables
```

```bash
# on the broken node: are there rules for this Service?
iptables-save -t nat | grep '<ns>/<svc>'          # iptables mode
nft list table ip kube-proxy | grep '<ns>/<svc>'   # nftables mode
```

No rules for a Service that has ready endpoints means kube-proxy on that node is not doing its job. Read its logs, then restart only that node's kube-proxy Pod (the DaemonSet recreates it):

```bash
# on your computer
k -n kube-system delete pod -l k8s-app=kube-proxy --field-selector spec.nodeName=<node>
```

On kind, run the node commands from your computer as `docker exec course-worker iptables-save -t nat | grep '<ns>/<svc>'`. If the cluster runs Cilium with kube-proxy replacement, there is no kube-proxy and there are no `KUBE-*` chains; debug the Cilium agent instead. kube-proxy's ipvs mode is deprecated since v1.35; treat it as legacy.

## 3. Node NotReady

A node turns `NotReady` when its kubelet stops reporting (condition `Ready=Unknown`) or reports that something it depends on is broken (`Ready=False` with a message). The node lifecycle controller waits `--node-monitor-grace-period` (default 50 s) before it marks the node, so give a fresh failure a minute. About 5 minutes later the node's Pods are evicted and recreated elsewhere.

The first command decides almost everything: `Unknown` sends you to the kubelet, `False` tells you in its message what the kubelet is complaining about.

Deeper explanations: [2.14 — Layer 3: The worker node](../level-2-cka/2.14-troubleshooting-methodology.md#layer-3-the-worker-node). Practice: [2.15 — Solved Lab 5 Part A](../level-2-cka/2.15-troubleshooting-labs.md#part-a--step-by-step-worker-node-recovery), [Scenario 1 (broken kubelet config)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-1--broken-kubelet-config), [Scenario 7 (missing CNI)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-7--missing-cni-on-a-node) and [Scenario 9 (full disk)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-9--full-disk-diskpressure-and-evictions).

```mermaid
flowchart TD
    A(["Node NotReady, or Pods evicted from it"]) --> N1["N1: k describe node NODE<br/>read Conditions and Taints"]
    N1 --> Q{"What does the Ready condition say?"}
    Q -->|"Unknown: Kubelet stopped posting node status"| N2["N2: ssh NODE<br/>systemctl status kubelet"]
    N2 -->|"cannot ssh, host does not answer"| F1["Host down or network partition:<br/>console, power, cloud provider"]
    N2 -->|"inactive (dead), or disabled"| F2["systemctl enable --now kubelet"]
    N2 -->|"activating (auto-restart), status=1/FAILURE"| N3["N3: journalctl -u kubelet<br/>find the 'command failed' line"]
    N3 --> F3["Fix config.yaml, a missing file,<br/>swap or cgroup; restart the kubelet"]
    N2 -->|"active (running)"| N4["N4: journalctl -u kubelet<br/>what does it fail to reach?"]
    N4 -->|"connection refused, wrong host or port"| F4["Fix server: in /etc/kubernetes/kubelet.conf<br/>restart the kubelet"]
    N4 -->|"x509, certificate has expired"| N7["N7: kubelet client certificate<br/>and the node's clock"]
    N7 --> F5["Fix the clock, or renew the kubelet<br/>client certificate"]
    N4 -->|"every node fails the same way"| G4["The API server is the problem:<br/>chart 4"]
    Q -->|"False: container runtime is down"| N5["N5: systemctl status containerd<br/>journalctl -u containerd, crictl info"]
    N5 --> F6["Fix /etc/containerd/config.toml,<br/>restart containerd, then the kubelet"]
    Q -->|"False: cni plugin not initialized"| N6["N6: ls /etc/cni/net.d, /opt/cni/bin<br/>CNI agent Pod on this node"]
    N6 --> F7["Restart the CNI agent Pod,<br/>or install the CNI the task names"]
    Q -->|"True, but a pressure condition is True"| N8["N8: df -h, df -i, du, free -m"]
    N8 --> F8["Free space: crictl rmi --prune,<br/>journalctl --vacuum-size, old files"]
```

### N1 — Read the node's conditions and taints

```bash
# on your computer
k get nodes
k describe node <node> | sed -n '/Conditions:/,/Addresses:/p'
k describe node <node> | grep -A3 '^Taints'
```

| What you see | Meaning | Next |
|---|---|---|
| All conditions `Unknown`, message `Kubelet stopped posting node status.` | The control plane has not heard from the kubelet: it is stopped, crashing, or cannot reach the API server | N2 |
| `Ready False`, `container runtime is down` | The kubelet runs but cannot talk to containerd | N5 |
| `Ready False`, `container runtime network not ready ... cni plugin not initialized` | The kubelet runs; the CNI is not configured on this node | N6 |
| `Ready True`, but `DiskPressure`, `MemoryPressure` or `PIDPressure` is `True` | The node is short of a resource; it evicts Pods and gets a `NoSchedule` taint such as `node.kubernetes.io/disk-pressure` | N8 |

The taints tell the same story: `node.kubernetes.io/unreachable` (the kubelet is silent) or `node.kubernetes.io/not-ready` (the kubelet reports a problem).

### N2 — Is the kubelet running?

```bash
# on your computer (exam: the base host)
ssh <node>
sudo -i
```

```bash
# on the broken node
systemctl status kubelet --no-pager
systemctl is-enabled kubelet
```

| `systemctl status` shows | Meaning | Fix |
|---|---|---|
| `Active: inactive (dead)` | The kubelet was stopped | `systemctl enable --now kubelet` |
| `Loaded: ...; disabled;` | It will not start after a reboot (a favourite exam trap: "the node was rebooted and is NotReady") | `systemctl enable --now kubelet` |
| `Active: activating (auto-restart)` with `status=1/FAILURE` | It starts and dies within a second, again and again | N3 |
| `Active: active (running)` | It runs, but cannot do its job | N4 |

`systemctl enable --now` does both jobs: `start` alone leaves the trap for the next reboot, `enable` alone does not start it now. If you cannot `ssh` to the node at all, the host itself is down or unreachable, which is outside Kubernetes.

On kind, open the node with `docker exec -it course-worker bash`; the kubelet unit is `/etc/systemd/system/kubelet.service` with the drop-ins `10-kubeadm.conf` and `11-kind.conf`.

### N3 — Why does the kubelet exit?

```bash
# on the broken node
journalctl -u kubelet -n 80 --no-pager
journalctl -u kubelet -n 30 --no-pager | grep -E 'command failed|failed to run Kubelet'
systemctl cat kubelet                          # the unit plus every drop-in: where the real files are
```

The `command failed` line names the culprit, for example `failed to run Kubelet: open /etc/kubernetes/pki/ca.cert: no such file or directory`. Typical causes: a YAML error or a wrong path in `/var/lib/kubelet/config.yaml` (`clientCAFile`, `staticPodPath`, `containerRuntimeEndpoint`), an invalid flag in `/etc/default/kubelet` or `/var/lib/kubelet/kubeadm-flags.env`, swap turned on, or cgroup v1 (refused by default since v1.35). Compare the file with a healthy node, back it up, fix it, and restart:

```bash
# on the broken node
grep -n -E 'clientCAFile|staticPodPath|containerRuntimeEndpoint' /var/lib/kubelet/config.yaml
ls /etc/kubernetes/pki/                        # on a worker: only ca.crt
cp /var/lib/kubelet/config.yaml /root/kubelet-config.yaml.bak
vim /var/lib/kubelet/config.yaml
systemctl daemon-reload                        # needed only after editing a unit or drop-in; harmless otherwise
systemctl restart kubelet
systemctl is-active kubelet
```

### N4 — The kubelet runs: what can it not reach?

```bash
# on the broken node
journalctl -u kubelet --since "5 min ago" --no-pager | grep -iE 'refused|fail|x509' | tail -5
grep server: /etc/kubernetes/kubelet.conf
```

- `dial tcp 192.168.56.10:6444: connect: connection refused`: the kubelet dials the wrong port (or host). The API server listens on `6443`. The port lives in `/etc/kubernetes/kubelet.conf` (`server: https://<controlplane>:6443`); the client CA path (`/etc/kubernetes/pki/ca.crt`) lives in `/var/lib/kubelet/config.yaml`. Back up, fix, restart:

```bash
# on the broken node
cp /etc/kubernetes/kubelet.conf /root/kubelet.conf.bak
sed -i 's/:6444/:6443/g' /etc/kubernetes/kubelet.conf      # the colon keeps sed away from base64 blobs
systemctl restart kubelet
```

- `x509: certificate has expired or is not yet valid`: go to N7.
- `connection refused` towards the right address, on **every** node: the API server itself is down ([chart 4](#4-api-server-down)).

### N5 — Is containerd healthy?

```bash
# on the broken node
systemctl status containerd --no-pager
journalctl -u containerd -n 50 --no-pager
crictl info | head -20                    # can crictl reach the runtime at all?
crictl ps                                 # running containers on this node
cat /etc/crictl.yaml                      # runtime-endpoint: unix:///run/containerd/containerd.sock
```

A containerd that will not start usually has a broken `/etc/containerd/config.toml`. containerd 2.x uses config `version = 3` and the plugin path `[plugins.'io.containerd.cri.v1.runtime'...]`; a 1.x-style `io.containerd.grpc.v1.cri` block, or `cri` listed in `disabled_plugins`, breaks the CRI ([2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)). Fix the file, then restart both services:

```bash
# on the broken node
systemctl restart containerd
systemctl restart kubelet
```

### N6 — Is the CNI configured on the node?

```bash
# on your computer
k describe node <node> | grep -E '^  Ready' -A1                         # cni plugin not initialized?
k get pods -A -o wide --field-selector spec.nodeName=<node> | grep -E 'calico|cilium|kindnet'
k get ds -A | grep -E 'calico|cilium|kindnet'                           # DESIRED vs READY, NODE SELECTOR
```

```bash
# on the broken node, then on a healthy node to compare
ls -l /etc/cni/net.d/
ls /opt/cni/bin/ | head
```

containerd reads the CNI configuration from `/etc/cni/net.d/` and the plugin binaries from `/opt/cni/bin/`. The CNI's node agent (`calico-node` on the VMs, `kindnet` on kind) writes the configuration when it starts. An empty `/etc/cni/net.d/` with a running agent: restart the agent Pod on that node. No agent Pod on the node: find out why the DaemonSet does not run there (node selector, taint, image).

```bash
# on your computer
k -n calico-system delete pod -l k8s-app=calico-node --field-selector spec.nodeName=<node>   # kube-system if Calico was installed from manifests
```

Right after `kubeadm init` every node is `NotReady` with this message and CoreDNS is `Pending` until you install a CNI.

### N7 — Certificates and the clock

```bash
# on the broken node
openssl x509 -in /var/lib/kubelet/pki/kubelet-client-current.pem -noout -subject -enddate
grep rotateCertificates /var/lib/kubelet/config.yaml          # kubeadm sets true
date -u                                                       # compare with the control plane's clock
```

The kubelet's client certificate is rotated by the kubelet itself and is **not** renewed by `kubeadm certs renew all`. It can still expire, for example on a node that was switched off for a long time. A node clock that is far off produces `x509: certificate has expired or is not yet valid` with perfectly good certificates, so check the time first. For an expired kubelet client certificate on a kubeadm cluster, follow the official procedure in [Troubleshooting kubeadm — Kubelet client certificate rotation fails](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/troubleshooting-kubeadm/#kubelet-client-cert), or remove and rejoin the node.

### N8 — Is the node under disk, memory or PID pressure?

```bash
# on your computer
k describe node <node> | grep -E '^Taints|Pressure'
k get events -A --field-selector reason=Evicted
```

```bash
# on the broken node
df -h /var/lib/kubelet /var/lib/containerd     # nodefs and imagefs
df -i                                          # inodes: a disk can be "full" with free space left
du -xh --max-depth=2 /var 2>/dev/null | sort -h | tail -5    # who is eating the space?
free -m                                        # look at "available", not "free"
```

| Signal | Default hard eviction threshold | Condition and taint |
|---|---|---|
| `memory.available` | `< 100Mi` | `MemoryPressure`, `node.kubernetes.io/memory-pressure` |
| `nodefs.available` | `< 10%` | `DiskPressure`, `node.kubernetes.io/disk-pressure` |
| `nodefs.inodesFree` | `< 5%` | `DiskPressure` |
| `imagefs.available` | `< 15%` | `DiskPressure` |
| `pid.available` | no default | `PIDPressure`, `node.kubernetes.io/pid-pressure` |

Safe clean-ups: `crictl rmi --prune` (images no container uses), `journalctl --vacuum-size=200M` (the systemd journal), old files under `/var/log`, forgotten backups and core dumps. Never delete anything under `/var/lib/containerd` or `/var/lib/kubelet` by hand. After the fix the condition can take up to 5 minutes to clear (`evictionPressureTransitionPeriod`). Then remove the evicted Pod records with `k delete pod -n <ns> -l <key>=<value> --field-selector=status.phase!=Running`.

## 4. API server down

When the API server is down, every `kubectl` command fails before it reaches any object, so you cannot use `kubectl` to debug it. On a kubeadm cluster the API server, etcd, the scheduler and the controller manager are **static Pods**: the kubelet on the control-plane node runs whatever manifests it finds in `/etc/kubernetes/manifests/`. You work one level down, on the node, with `crictl` (the CRI client, which talks to containerd directly), `journalctl` and a text editor.

The chart also covers the two components whose failure leaves `kubectl` working but makes things "not happen": the scheduler and the controller manager (A9).

Deeper explanations: [2.14 — Layer 4: The control plane](../level-2-cka/2.14-troubleshooting-methodology.md#layer-4-the-control-plane). Practice: [2.15 — Solved Lab 5 Part B](../level-2-cka/2.15-troubleshooting-labs.md#part-b--step-by-step-control-plane-api-server-recovery), [Scenario 2 (flag points at a missing file)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-2--kube-apiserver-flag-points-at-a-missing-file), [Scenario 3 (etcd endpoint typo)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-3--etcd-endpoint-typo) and [Scenario 11 (certificate expiry drill)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-11--certificate-expiry-drill).

```mermaid
flowchart TD
    A(["kubectl fails for every command"]) --> A1["A1: k config view --minify<br/>right server, right host?"]
    A1 --> Q{"Which error?"}
    Q -->|"x509: certificate has expired"| A6["A6: kubeadm certs check-expiration"]
    Q -->|"Unauthorized"| A6
    A6 --> F1["kubeadm certs renew all, restart the static Pods,<br/>copy admin.conf to ~/.kube/config"]
    Q -->|"connection refused, EOF, TLS handshake timeout"| A2["A2: ssh controlplane, sudo -i<br/>crictl ps -a --name kube-apiserver"]
    A2 -->|"Exited, ATTEMPT climbing"| A3["A3: crictl logs CONTAINER-ID<br/>or the files in /var/log/pods"]
    A3 -->|"unknown flag"| F2["Fix the flag name in<br/>/etc/kubernetes/manifests/kube-apiserver.yaml"]
    A3 -->|"no such file or directory"| F3["Fix the path, or the hostPath<br/>volume and volumeMount for it"]
    A3 -->|"etcd, grpc, context deadline exceeded"| A4["A4: crictl ps -a --name etcd"]
    A4 -->|"etcd Running"| F4["Fix the etcd-servers URL: port 2379, not 2380,<br/>or the etcd-cafile, certfile, keyfile paths"]
    A4 -->|"etcd Exited"| A5["A5: crictl logs ETCD-ID<br/>data-dir, hostPath, disk full, certs"]
    A3 -->|"x509 or certificate errors"| A6
    A2 -->|"no new container at all"| A7["A7: journalctl -u kubelet<br/>Could not process manifest file"]
    A7 -->|"YAML error, with a line number"| F5["Fix the YAML in the manifest"]
    A7 -->|"the kubelet itself is not running"| G3["Chart 3, check N2,<br/>on controlplane"]
    A2 -->|"Running, but restarted every few minutes"| A8["A8: probes: Liveness probe failed<br/>in the kubelet journal"]
    A8 --> F6["Fix the probe or the flag that breaks it,<br/>for example anonymous-auth"]
    B(["kubectl works, but Pods stay Pending<br/>or no ReplicaSet appears"]) --> A9["A9: scheduler and controller manager<br/>k get pods -n kube-system -l component=..."]
    A9 --> A3
```

### A1 — Rule out your own client

```bash
# on your computer
k config current-context
k config view --minify | grep server
```

Are you on the right host, in the right context, pointing at the right address? If the address is right and the port refuses, the API server process is not listening: go to the control-plane node. The exact error narrows it down:

| kubectl prints | Meaning | Next |
|---|---|---|
| `The connection to the server <host>:6443 was refused` | Nothing listens on 6443 | A2 |
| `Unable to connect to the server: EOF`, `net/http: TLS handshake timeout` | The API server is restarting, hanging, or (on kind) the Docker port forward has no healthy backend | A2 |
| `x509: certificate has expired or is not yet valid` | The API server's **serving** certificate expired (or a clock is wrong) | A6 |
| `error: You must be logged in to the server (Unauthorized)` | The API server answers but rejects the **client** certificate in your kubeconfig, for example because it expired | A6 |

### A2 — Is the API server container running?

```bash
# on your computer (exam: the base host)
ssh controlplane
sudo -i
```

```bash
# on controlplane
ls -l /etc/kubernetes/manifests/                       # the four static Pod manifests
crictl ps -a --name kube-apiserver                     # -a shows exited containers too
crictl ps -a | grep -E 'kube-apiserver|etcd|kube-scheduler|kube-controller-manager'
```

Always use `crictl ps -a`: a crashing API server container lives for a second or two and then sits in `Exited`. Without `-a` you see nothing and conclude it does not exist.

| What `crictl ps -a` shows | Meaning | Next |
|---|---|---|
| `Exited`, again and again, with a growing `ATTEMPT` number | The manifest parses, but a flag or a file is wrong and the process exits | A3 |
| No new container for the component | The kubelet could not parse the manifest, or the kubelet itself is not running | A7 |
| `Running`, but it is restarted every few minutes | A probe keeps failing | A8 |

On kind: `docker exec -it course-control-plane bash`, then the same commands without `sudo`. From your computer a dead API server on kind shows `Unable to connect to the server: EOF`; inside the node, `kubectl --kubeconfig /etc/kubernetes/admin.conf get nodes` shows the usual `connection ... refused`.

### A3 — Read the crashed container's log

```bash
# on controlplane
crictl logs --tail=20 $(crictl ps -a --name kube-apiserver -q | head -1)    # the newest attempt
tail -20 /var/log/pods/kube-system_kube-apiserver-*/kube-apiserver/*.log      # the same text on disk
```

| Last log line | Cause | Fix |
|---|---|---|
| `Error: unknown flag: --enable-bootstrap-tken-auth` | A **flag name** is misspelled | Fix the name |
| `"command failed" err="open /etc/kubernetes/pki/apiserver.crtt: no such file or directory"` | A **path** in a flag value is wrong, or the file is not mounted into the container (no `hostPath` volume for its directory) | Fix the path, or add the volume and volumeMount |
| `dial tcp 127.0.0.1:2380 ... connection refused` then `etcd grpc connection not ready: context deadline exceeded` | The API server cannot reach etcd | A4 |
| `x509: ...` or `tls: ...` | Certificates | A6 |

Edit the manifest safely. Back up **outside** the manifests directory, because the kubelet tries to run every file in it, and a backup there becomes a second API server fighting for port 6443:

```bash
# on controlplane
cp /etc/kubernetes/manifests/kube-apiserver.yaml /root/kube-apiserver.yaml.bak
vim /etc/kubernetes/manifests/kube-apiserver.yaml
# or a targeted one-line fix, for example:
sed -i 's/--enable-bootstrap-tken-auth/--enable-bootstrap-token-auth/' /etc/kubernetes/manifests/kube-apiserver.yaml
```

The kubelet notices the change within seconds (it re-scans every 20 s, `fileCheckFrequency`) and starts a new container. Wait up to a minute and re-run `crictl ps -a --name kube-apiserver`; do not edit again in the meantime. A **new** exited container with a **different** message means a second problem. `kubectl delete pod` does not help here: deleting a static Pod's **mirror Pod** (the read-only copy the kubelet shows in the API) never restarts the real one.

> **Updated from the source guide:** in the guide's Solved Lab 5 Part B (p.18) the `sed` command is printed across two lines without a trailing `\`. Pasted as printed, `sed` gets no input file and the manifest stays broken. Keep such commands on one line, or end the first line with `\`.

### A4 — Is etcd itself healthy?

```bash
# on controlplane
crictl ps -a --name etcd                      # Running with ATTEMPT 0: etcd is fine
grep -E 'listen-(client|peer)-urls|etcd-servers' \
  /etc/kubernetes/manifests/etcd.yaml /etc/kubernetes/manifests/kube-apiserver.yaml
grep -E 'etcd-(cafile|certfile|keyfile)' /etc/kubernetes/manifests/kube-apiserver.yaml
```

Port **2379** is etcd's **client** port (the API server and `etcdctl` use it); **2380** is the **peer** port between etcd members. A healthy etcd plus a crash-looping API server almost always means the connection between them is wrong: `--etcd-servers`, or one of `--etcd-cafile`, `--etcd-certfile`, `--etcd-keyfile`. If `etcdctl` is installed, ask etcd directly (in a root shell; `sudo` from a normal shell would drop exported `ETCDCTL_*` variables):

```bash
# on controlplane
etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  endpoint health
```

```text
https://127.0.0.1:2379 is healthy: successfully committed proposal: took = 9.53ms
```

### A5 — etcd itself is crashing

```bash
# on controlplane
crictl logs --tail=20 $(crictl ps -a --name etcd -q | head -1)
grep -E 'data-dir' /etc/kubernetes/manifests/etcd.yaml
grep -A2 'name: etcd-data' /etc/kubernetes/manifests/etcd.yaml   # the hostPath volume behind the data dir
df -h /var/lib/etcd
```

Typical causes: after a restore, `--data-dir` and the `etcd-data` hostPath do not point at the same directory ([2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)); the disk is full (etcd stops accepting writes); or its certificates are wrong or expired.

### A6 — Certificates: check, renew, restart, refresh

```bash
# on controlplane
kubeadm certs check-expiration
openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -enddate
```

kubeadm signs the control-plane certificates for 1 year and the CAs for 10. Every `kubeadm upgrade` renews them, so clusters that are upgraded regularly rarely hit this. To renew (on an HA cluster, on **every** control-plane node), work in a root shell, because `/etc/kubernetes/manifests` is readable by root only and the `*` must be expanded by root:

```bash
# on controlplane (root shell, after sudo -i)
kubeadm certs renew all
mkdir -p /root/manifests-off
mv /etc/kubernetes/manifests/*.yaml /root/manifests-off/
until ! crictl ps | grep -qE 'kube-apiserver|etcd|kube-controller|kube-scheduler'; do sleep 2; done; echo stopped
mv /root/manifests-off/*.yaml /etc/kubernetes/manifests/
watch -n2 "crictl ps | grep -E 'kube-apiserver|etcd|kube-controller|kube-scheduler'"   # Ctrl+C when all 4 are Running
exit
```

`kubeadm certs renew all` also rewrote `/etc/kubernetes/admin.conf` with a new client certificate. Your `~/.kube/config` is an old copy; refresh it from your normal user's shell:

```bash
# on controlplane (as your normal user)
sudo cp /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config
k get nodes
sudo kubeadm certs check-expiration | grep -E 'admin.conf|apiserver '
```

> **Updated from the source guide:** the guide (p.17) says only "renew ... followed by restarting control plane Pods". Static Pods cannot be restarted with `kubectl delete pod`; you move the manifests out and back. Park them in `/root/`, not `/tmp/`, which a reboot can wipe. And refresh `~/.kube/config`, or `kubectl` keeps the old client certificate. On kind, refresh your computer's kubeconfig with `kind export kubeconfig --name course`.

### A7 — No container at all: read the kubelet's journal

```bash
# on controlplane
journalctl -u kubelet --since "5 min ago" --no-pager | grep -iE 'manifest|apiserver'
systemctl status kubelet --no-pager
```

```text
E1128 00:02:29.229889     803 file.go:186] "Could not process manifest file" err="/etc/kubernetes/manifests/kube-scheduler.yaml: couldn't parse as pod(yaml: line 3: could not find expected ':'), please check config file" path="/etc/kubernetes/manifests/kube-scheduler.yaml"
```

A YAML error (a lost colon, bad indentation) means the kubelet cannot even build the Pod, so no container appears and `crictl ps -a` shows only old attempts. The message names the file and the line. Check the indentation of the flag list with `grep -n -- '- --' /etc/kubernetes/manifests/kube-apiserver.yaml`. If the kubelet on `controlplane` is itself stopped or crashing, nothing in the manifests directory runs: fix it as in [N2](#n2--is-the-kubelet-running).

A journal line about a temporary file (`can't process config file "/etc/kubernetes/manifests/sedFO7z3e"`) is harmless noise left by `sed -i` or an editor.

### A8 — Running, but killed again and again

```bash
# on controlplane
crictl ps -a --name kube-apiserver                                    # ATTEMPT grows slowly
crictl inspect $(crictl ps -a --name kube-apiserver -q | head -1) | grep -E '"(exitCode|reason)"'
journalctl -u kubelet --since "15 min ago" --no-pager | grep -i probe | tail -5
grep -A8 -E 'livenessProbe|startupProbe' /etc/kubernetes/manifests/kube-apiserver.yaml | grep -E 'Probe|path|port'
```

kubeadm's API server probes are anonymous HTTPS requests to `/livez` and `/readyz` on port 6443. A change that makes them fail, such as `--anonymous-auth=false` without an `AuthenticationConfiguration` that allows anonymous access to the health endpoints, makes the kubelet kill the API server every few minutes. See [3.02 — The trap: `--anonymous-auth=false` on a kubeadm cluster](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md#the-trap---anonymous-authfalse-on-a-kubeadm-cluster).

### A9 — kubectl works, but nothing is scheduled or created

The missing behaviour names the broken component:

| Symptom | Component | Confirm with |
|---|---|---|
| New Pods stay `Pending` with **no events at all** (no `Scheduled`, no `FailedScheduling`) | kube-scheduler | `k get pods -n kube-system -l component=kube-scheduler` |
| `k create deployment` creates the Deployment but **no ReplicaSet and no Pods**; deleted Pods are not replaced; dead nodes never turn `NotReady` | kube-controller-manager | `k get pods -n kube-system -l component=kube-controller-manager` |

```bash
# on your computer
k get pods -n kube-system -l component=kube-scheduler
k get pods -n kube-system -l component=kube-controller-manager
k logs -n kube-system -l component=kube-scheduler --tail=3
k logs -n kube-system -l component=kube-controller-manager --tail=3
```

```bash
# on controlplane
grep -n '\.conf' /etc/kubernetes/manifests/kube-scheduler.yaml       # e.g. --kubeconfig=/etc/kubernetes/schedular.conf
grep -n '\.conf' /etc/kubernetes/manifests/kube-controller-manager.yaml
```

A typo such as `stat /etc/kubernetes/schedular.conf: no such file or directory` in the log points at the line to fix. If the Pod is missing from the list entirely, its manifest does not parse: A7. Fix the manifest as in A3; waiting Pods are scheduled as soon as the scheduler is back.

### Verify the control plane

```bash
# on controlplane
crictl ps | grep -E 'kube-apiserver|etcd|kube-scheduler|kube-controller-manager'   # all 4 Running
```

```bash
# on your computer
k get --raw /readyz                                  # prints: ok
k get --raw '/readyz?verbose' | grep -E '^\[-\]|etcd'  # failing checks are marked [-]
k get nodes
k get pods -n kube-system | grep -v Running          # only the header line when healthy
```

## 5. PVC Pending

A storage problem shows up in one of two places: the **PVC** stays `Pending`, or the **Pod** that uses it stays `Pending` or `ContainerCreating`. In both cases the events name the stage that failed: binding (the PV controller could not match a PV), provisioning (no provisioner created a volume), scheduling (no node fits both the Pod and the volume), or mounting.

Two things are normal and catch people out. A PVC in a `WaitForFirstConsumer` class stays `Pending` until a Pod uses it. And a `hostPath` PV binds without complaint even on a multi-node cluster, but its data lives on one node only.

Deeper explanations: [2.13 — Troubleshooting Pending PVCs and stuck Pods](../level-2-cka/2.13-storage.md#troubleshooting-pending-pvcs-and-stuck-pods) and [2.13 — `local` volumes](../level-2-cka/2.13-storage.md#local-volumes-node-local-storage-done-right). Practice: [2.15 — Scenario 10 (PVC stuck in Pending)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-10--pvc-stuck-in-pending).

```mermaid
flowchart TD
    A(["PVC Pending, or Pod Pending because of its PVC"]) --> V1["V1: k describe pvc PVC<br/>read the Events"]
    V1 -->|"waiting for first consumer"| V2{"Does a scheduled Pod use the PVC?"}
    V2 -->|"No"| F1["Normal for WaitForFirstConsumer:<br/>start a Pod that uses it, without nodeName"]
    V2 -->|"A Pod uses it, but is Pending"| V6["V6: k describe pod<br/>volume node affinity messages"]
    V1 -->|"storageclass ... not found"| V3["V3: k get storageclass"]
    V3 --> F2["Recreate the PVC with an existing class,<br/>or create the class"]
    V1 -->|"no persistent volumes available, no storage class is set"| V4["V4: compare PV and PVC:<br/>class, access modes, size, volumeMode, selector"]
    V1 -->|"no volume plugin matched: no-provisioner"| V4
    V1 -->|"Cannot bind to requested volume"| V4
    V4 --> F3["Create a matching PV,<br/>or recreate the PVC to fit the PV"]
    V1 -->|"Waiting for a volume to be created by the external provisioner"| V5["V5: provisioner Pods and logs"]
    V5 --> F4["Fix, start or install the provisioner"]
    V1 -->|"ProvisioningFailed: access mode not supported"| F5["Use a mode the backend supports,<br/>or a class that offers RWX"]
    V1 -->|"already bound to a different claim"| V7["V7: k get pv<br/>Released with an old claimRef?"]
    V7 --> F6["Remove spec.claimRef<br/>once the data may be reused"]
    V6 -->|"didn't match PersistentVolume's node affinity"| F7["PV pinned to a node that is cordoned, tainted,<br/>full or gone: fix the node or the Pod's constraints"]
    V6 -->|"didn't find available persistent volumes to bind"| F8["Create a local PV on a node<br/>where the Pod can run"]
    V6 -->|"FailedMount: path does not exist"| F9["Create the directory on that node"]
    B(["PVC Bound, but the data seems to vanish"]) --> V8["V8: hostPath PV without nodeAffinity?<br/>Pods on different nodes?"]
    V8 --> F10["Add nodeAffinity to the PV<br/>to pin it to one node"]
```

### V1 — Ask the claim why

```bash
# on your computer
k get pvc -n <ns>                                      # STATUS, VOLUME, STORAGECLASS
k describe pvc <pvc> -n <ns> | sed -n '/Events:/,$p'
k get pv                                               # candidates and their phase
k get sc                                               # classes, default, provisioner, binding mode
```

| Event message | Cause | Next |
|---|---|---|
| `waiting for first consumer to be created before binding` | `WaitForFirstConsumer` class, no Pod scheduled yet | V2 (not a fault) |
| `storageclass.storage.k8s.io "fast-ssd" not found` (`ProvisioningFailed`) | The named class does not exist and no PV matches | V3 |
| `no persistent volumes available for this claim and no storage class is set` | `storageClassName: ""` (static binding) and no PV fits | V4 |
| `no volume plugin matched name: kubernetes.io/no-provisioner` | Static-only class with `Immediate` binding and no PV fits | V4 |
| `Cannot bind to requested volume "pv-x": requested PV is too small` (or `incompatible accessMode`, `storageClassName does not match`) | `volumeName` points at a PV that does not fit | V4 |
| `Waiting for a volume to be created either by the external provisioner '...'`, repeated | The provisioner is not running | V5 |
| `failed to provision volume ... NodePath only supports ReadWriteOnce and ReadWriteOncePod (1.22+) access modes` | RWX requested from a backend that cannot do it (kind's local-path) | Use RWO, or an RWX-capable class (NFS, CephFS) |
| `volume "pv-x" already bound to a different claim.` | The PV is taken, or `Released` with an old `claimRef` | V7 |

### V2 — WaitForFirstConsumer: is there a consumer?

```bash
# on your computer
k get sc <class> -o jsonpath='{.volumeBindingMode}{"\n"}'
k get pods -n <ns> -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.spec.volumes[*].persistentVolumeClaim.claimName}{"\n"}{end}'
```

With `WaitForFirstConsumer` the scheduler picks a node for the Pod first, and only then is the volume provisioned (or a `local` PV chosen) on that node. If no Pod uses the claim yet, start one. **Do not use `nodeName`** in that Pod: it bypasses the scheduler, nothing selects a node for the volume, and the claim stays `Pending`. Use a `nodeSelector` on `kubernetes.io/hostname` instead. If a Pod uses the claim and is itself `Pending`, go to V6.

### V3 — Does the StorageClass exist?

```bash
# on your computer
k get storageclass
k get pvc <pvc> -n <ns> -o jsonpath='{.spec.storageClassName}{"\n"}'
```

A PVC's `spec` is immutable after creation (only `resources.requests` and `volumeAttributesClassName` can change, and only on a bound claim), so `k patch` or `k edit` of `storageClassName` is rejected. Delete the Pod that uses the claim first (a claim in use is protected by the `kubernetes.io/pvc-protection` finalizer and would hang in `Terminating`), then delete and recreate the claim:

```bash
# on your computer
k get pod <pod> -n <ns> -o yaml > ~/<pod>.yaml      # keep the Pod to recreate it unchanged
k delete pod <pod> -n <ns>
k delete pvc <pvc> -n <ns>
cat <<'YAML' | k apply -f -
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: <pvc>
  namespace: <ns>
spec:                          # no storageClassName = the default StorageClass
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 500Mi
YAML
k apply -f ~/<pod>.yaml
```

`storageClassName: ""` (an explicit empty string) means "no class, bind only to a pre-created PV". Leaving the field out means "use the default StorageClass", which an admission plugin fills in.

### V4 — Compare the claim with the volumes, field by field

```bash
# on your computer
k get pvc -n <ns> -o custom-columns='NAME:.metadata.name,CLASS:.spec.storageClassName,MODES:.spec.accessModes,SIZE:.spec.resources.requests.storage,VOLUME:.spec.volumeName'
k get pv -o custom-columns='NAME:.metadata.name,CLASS:.spec.storageClassName,MODES:.spec.accessModes,SIZE:.spec.capacity.storage,PHASE:.status.phase,CLAIM:.spec.claimRef.name'
k get pvc <pvc> -n <ns> -o yaml | grep -A12 '^spec:'      # volumeMode, selector, volumeName
```

The empty `Access Modes:` line in `k describe pvc` is the claim's **status** (what it got: nothing yet), not what it asked for; read the request in `spec`. A PV binds to a claim only if all of these hold:

- the **same** `storageClassName` (both `""` counts as the same);
- the PV offers **every** access mode the claim requests (a PV with more modes is fine);
- the PV's capacity is **at least** the requested size;
- the same `volumeMode` (`Filesystem` or `Block`), and the PV matches the claim's `selector` if it has one;
- the PV is `Available`, or pre-bound to exactly this claim.

> **Updated from the source guide:** the guide (p.13) says the access modes must "match exactly". They do not: the PV must offer at least the modes the claim requests, so a PV with `ReadWriteOnce` and `ReadOnlyMany` can bind a claim that asks only for `ReadWriteOnce`.

### V5 — Is the provisioner running?

```bash
# on your computer
k get sc <class> -o jsonpath='{.provisioner}{"\n"}'          # e.g. rancher.io/local-path on kind
k -n local-path-storage get pods                              # kind's provisioner
k get pods -A | grep -i -E 'provisioner|csi'                  # other provisioners and CSI drivers
k logs -n <provisioner-ns> <provisioner-pod> --tail=20
```

An event that stops at `ExternalProvisioning` (`Waiting for a volume to be created either by the external provisioner ...`) and repeats means nobody acts on the claim: the provisioner Pods are missing, crashing or cannot reach their backend. On a kubeadm cluster with no StorageClass at all, nothing can provision dynamically until you install a provisioner (or you create matching PVs by hand).

### V6 — The claim waits for a Pod that cannot be placed

```bash
# on your computer
k describe pod <pod> -n <ns> | sed -n '/Events:/,$p'
k get pv <pv> -o jsonpath='{.spec.nodeAffinity}{"\n"}'          # which node(s) is the volume pinned to?
k get nodes
k describe node <node> | grep -E '^Taints|Unschedulable'
```

| Pod event | Cause | Fix |
|---|---|---|
| `node(s) didn't match PersistentVolume's node affinity` | The PV (a `local` PV, or any PV with `nodeAffinity`) is pinned to a node that is cordoned, tainted, full or gone, or the Pod's own constraints exclude it | Uncordon or repair the node, or fix the Pod's nodeSelector, affinity or tolerations |
| `node(s) didn't find available persistent volumes to bind` | `WaitForFirstConsumer` with static PVs: no free PV sits on a node where the Pod can run | Create a PV on a node the Pod can use |
| `FailedMount` naming a path that does not exist | A `local` path, or a `hostPath` with `type: Directory`, is missing on that node | Create the directory on the node |
| `FailedAttachVolume` / `Multi-Attach error` | An RWO disk is still attached to another node (often after a node failure) | Wait for the detach, or remove the dead node's Pod once you are sure the node is down |

A `local` PV **must** have `nodeAffinity` (the API rejects it otherwise) and its path must already exist on the node; pair it with a `kubernetes.io/no-provisioner` StorageClass in `WaitForFirstConsumer` mode.

### V7 — A Released PV with an old claimRef

```bash
# on your computer
k get pv <pv> -o jsonpath='{.status.phase}{"  "}{.spec.claimRef.namespace}/{.spec.claimRef.name}{"\n"}'
k patch pv <pv> --type=json -p '[{"op":"remove","path":"/spec/claimRef"}]'    # only once the data may be reused
```

With reclaim policy `Retain`, a PV whose claim was deleted goes `Released` and keeps a `claimRef` to the old claim. No new claim can bind it until an administrator decides the data may be reused and removes the `claimRef`; the PV then goes back to `Available`.

### V8 — hostPath data that "disappears"

```bash
# on your computer
k get pv <pv> -o jsonpath='{.spec.hostPath.path}{"  "}{.spec.nodeAffinity}{"\n"}'
k get pods -n <ns> -o wide                                     # did the writer and the reader land on different nodes?
```

A `hostPath` PV is a directory on **whichever node the Pod lands on**. Without `nodeAffinity`, a second Pod can be scheduled to another node, where `type: DirectoryOrCreate` creates a new, empty directory: the claim is `Bound`, but the data is "gone" (it is still on the first node). The docs call hostPath "for single node testing only". Pin the PV to one node:

```bash
# on your computer
k patch pv <pv> -p '{"spec":{"nodeAffinity":{"required":{"nodeSelectorTerms":[{"matchExpressions":[{"key":"kubernetes.io/hostname","operator":"In","values":["<node>"]}]}]}}}}'
```

You can add `nodeAffinity` to a PV that has none; changing it once it is set is rejected. For real node-local storage, use a `local` PV instead; for anything shared, a CSI-backed StorageClass.

> **Updated from the source guide:** the guide's Solved Lab 4 (p.15–16) uses a hostPath PV with no `nodeAffinity` on a multi-node cluster, so the reader Pod can land on another node and find nothing. The corrected lab in [2.13](../level-2-cka/2.13-storage.md) pins the PV to one node.

## 6. DNS failing

Every Pod resolves names through CoreDNS: its `/etc/resolv.conf` names the ClusterIP of the `kube-dns` Service in `kube-system`, and that Service sends the queries to the CoreDNS Pods (label `k8s-app=kube-dns`; both names were kept for compatibility). A DNS failure is in one of those links, in a NetworkPolicy that blocks port 53, or in CoreDNS's own upstream.

Start by testing two names from the same client Pod: the cluster's own `kubernetes.default.svc.cluster.local` and the name that fails. The difference tells you whether DNS is broken or the name is wrong.

Deeper explanations: [2.14 — DNS debugging](../level-2-cka/2.14-troubleshooting-methodology.md#dns-debugging), [2.10 — CoreDNS: the cluster's DNS server](../level-2-cka/2.10-cluster-networking-services-dns.md#coredns-the-clusters-dns-server) and [2.12 — DNS: the egress rule everyone forgets](../level-2-cka/2.12-network-policies.md#dns-the-egress-rule-everyone-forgets). Practice: [2.15 — Scenario 5 (CoreDNS crash)](../level-2-cka/2.15-troubleshooting-labs.md#scenario-5--coredns-crash).

```mermaid
flowchart TD
    A(["A Pod cannot resolve a name"]) --> D1["D1: from a throwaway Pod, look up<br/>kubernetes.default.svc.cluster.local and your name"]
    D1 -->|"the cluster name resolves, yours does not"| D2["D2: k get svc -A<br/>right name, right namespace?"]
    D2 --> F1["Use SVC.NS or the full name:<br/>a short name works only in the same namespace"]
    D1 -->|"nothing resolves"| D3["D3: CoreDNS Pods<br/>k -n kube-system get pods -l k8s-app=kube-dns"]
    D3 -->|"CrashLoopBackOff"| D4["D4: CoreDNS logs and the Corefile"]
    D4 --> F2["Fix the coredns ConfigMap,<br/>rollout restart deployment coredns"]
    D3 -->|"Pending"| G3["No CNI, or nodes NotReady:<br/>chart 3"]
    D3 -->|"Running and Ready"| D5["D5: kube-dns Service<br/>and its EndpointSlice"]
    D5 -->|"no endpoints, or a changed selector or port"| F3["Fix the kube-dns Service"]
    D5 -->|"looks healthy"| D6["D6: NetworkPolicy in the client's namespace:<br/>is egress to port 53 allowed?"]
    D1 -->|"fails from one namespace only"| D6
    D6 -->|"egress policy without a DNS rule"| F4["Allow UDP and TCP 53 to<br/>kube-system, k8s-app=kube-dns"]
    D6 -->|"no policy blocks it"| D7["D7: /etc/resolv.conf in the Pod<br/>vs the kube-dns ClusterIP and clusterDNS"]
    D7 -->|"wrong nameserver or search list"| F5["Fix dnsPolicy or dnsConfig in the Pod,<br/>or clusterDNS in the kubelet config"]
    D7 -->|"correct"| G2["Packets lost on the way:<br/>kube-proxy (S8) or the CNI (N6)"]
    D1 -->|"cluster names work, external names fail"| D8["D8: the forward line in the Corefile<br/>and the node's upstream resolvers"]
```

### D1 — Test two names from a throwaway Pod

```bash
# on your computer
k run dnstest -n <ns> --rm -it --restart=Never --image=busybox:1.37 -- sh -c 'cat /etc/resolv.conf; nslookup kubernetes.default.svc.cluster.local; nslookup <svc>.<ns>.svc.cluster.local'
```

```text
search default.svc.cluster.local svc.cluster.local cluster.local
nameserver 10.96.0.10
options ndots:5
Server:		10.96.0.10
Address:	10.96.0.10:53

Name:	kubernetes.default.svc.cluster.local
Address: 10.96.0.1
```

Run the test in the **client's** namespace, so NetworkPolicies apply to it as they apply to the client. Then read the result:

| Result | Meaning | Next |
|---|---|---|
| The cluster name resolves, yours gives `NXDOMAIN` | DNS works; the name or namespace is wrong | D2 |
| `nslookup: write to '10.96.0.10': Connection refused` | The `kube-dns` Service has no ready backends | D3 |
| `connection timed out; no servers could be reached` | Queries are dropped: NetworkPolicy, kube-proxy or CNI | D6, then D7 |
| Works from one namespace, fails from another | A NetworkPolicy in the failing namespace blocks port 53 | D6 |
| Cluster names resolve, `github.com` does not | CoreDNS's upstream | D8 |

> **BusyBox quirk:** give BusyBox `nslookup` the **full name** (`<svc>.<ns>.svc.cluster.local`). With a short name such as `kubernetes.default` it can answer `NXDOMAIN` even when DNS is healthy, because this `nslookup` does not walk the `search` list. Do not "fix" a working CoreDNS because of it. `nicolaka/netshoot:v0.17` (needs a baseline or privileged namespace) or the `dnsutils` Pod from [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md) have full `dig` and `nslookup`.

### D2 — Is the name right?

```bash
# on your computer
k get svc -A | grep <svc>
```

A Service's DNS name is `<svc>.<ns>.svc.cluster.local`. The short name `<svc>` works only from Pods in the same namespace (through the `search` list); from anywhere else use `<svc>.<ns>` or the full name. A name that does not exist is answered `NXDOMAIN` at once; a blocked lookup takes seconds before it fails.

### D3 — Are the CoreDNS Pods Running and Ready?

```bash
# on your computer
k get pods -n kube-system -l k8s-app=kube-dns -o wide
k get deploy coredns -n kube-system
```

- `CrashLoopBackOff`: CoreDNS cannot start, usually because of its configuration. D4.
- `Pending`: CoreDNS cannot be scheduled or networked; right after `kubeadm init` this means no CNI is installed yet ([N6](#n6--is-the-cni-configured-on-the-node)). Otherwise read the Pod's events as in [P2](#p2--why-did-the-scheduler-say-no).
- `Running` and `1/1`: CoreDNS itself is fine. D5.

### D4 — Read the CoreDNS logs and the Corefile

```bash
# on your computer
k logs -n kube-system -l k8s-app=kube-dns --tail=20
k -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}' | cat -n
```

```text
/etc/coredns/Corefile:13 - Error during parsing: Unknown directive 'forwardd'
```

The Corefile is mounted from the ConfigMap `coredns` in `kube-system`, and the log names the line. Back up, fix, restart, verify:

```bash
# on your computer
k -n kube-system get configmap coredns -o yaml > ~/coredns-cm.bak.yaml
k -n kube-system edit configmap coredns            # fix the line, save, quit
k -n kube-system rollout restart deployment coredns
k -n kube-system rollout status deployment coredns
```

CoreDNS's `reload` plugin re-reads a changed Corefile, but if the new file is invalid it logs an error and **keeps running the old config**. A broken Corefile is a time bomb that goes off when the Pods restart, so after any change check the logs and do a test lookup. A log line with `Loop ... detected` means CoreDNS forwards to itself: the kubelet's `resolvConf` on that node points at a file that contains `127.0.0.53` (see D8).

### D5 — Does the kube-dns Service have endpoints?

```bash
# on your computer
k get svc -n kube-system kube-dns                         # usually 10.96.0.10, ports 53/UDP, 53/TCP, 9153/TCP
k get endpointslice -n kube-system -l kubernetes.io/service-name=kube-dns
k describe svc kube-dns -n kube-system | grep -E 'Selector|Endpoints'
```

The Service must select `k8s-app=kube-dns` and list the CoreDNS Pod IPs on port 53. An empty slice with Running CoreDNS Pods means the Service's selector or ports were changed: compare them with the Pod labels as in [S4](#s4--does-the-selector-match-the-pods-and-are-they-ready).

### D6 — Does a NetworkPolicy block egress to port 53?

```bash
# on your computer
k get netpol -n <ns>                                     # the CLIENT's namespace
k describe netpol <policy> -n <ns>                       # Policy Types: Egress? Which ports are allowed?
```

Once any policy selects the client Pod for `Egress`, its DNS queries are blocked like everything else, unless a rule allows them. The source guide's warning holds: whenever you restrict egress, explicitly allow **UDP and TCP** port 53 to the CoreDNS Pods. Add this policy next to the existing ones (policies are additive):

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns-egress
  namespace: <ns>
spec:
  podSelector: {}                         # every Pod in the namespace may resolve names
  policyTypes:
    - Egress
  egress:
    - to:
        - namespaceSelector:              # AND: the kube-system namespace ...
            matchLabels:
              kubernetes.io/metadata.name: kube-system
          podSelector:                    # ... and the CoreDNS Pods in it
            matchLabels:
              k8s-app: kube-dns
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
```

Telling a blocked lookup from a wrong name: with `curl --max-time 3`, a blocked lookup ends in `Resolving timed out`, a wrong name in an instant `Could not resolve host`.

### D7 — Does the Pod ask the right server?

```bash
# on your computer
k exec <pod> -n <ns> -- cat /etc/resolv.conf
k get pod <pod> -n <ns> -o jsonpath='{.spec.dnsPolicy}{"  "}{.spec.dnsConfig}{"\n"}'
k get svc -n kube-system kube-dns -o jsonpath='{.spec.clusterIP}{"\n"}'
```

```bash
# on the node that runs the Pod
grep -A1 -E 'clusterDNS|clusterDomain' /var/lib/kubelet/config.yaml
```

The kubelet writes `clusterDNS` (the `kube-dns` ClusterIP) and the `search` list into every container's `/etc/resolv.conf` for the default `dnsPolicy: ClusterFirst`. A `nameserver` that is not the `kube-dns` ClusterIP means either the Pod asked for something else (`dnsPolicy: Default` uses the node's resolver, so cluster names fail; `hostNetwork: true` Pods need `ClusterFirstWithHostNet`; `None` takes everything from `dnsConfig`), or the kubelet's `clusterDNS` on that node is wrong (fix the file, `systemctl restart kubelet`, recreate the Pod). If everything here is right and queries still time out, the packets are lost between the client and CoreDNS: check kube-proxy ([S8](#s8--is-kube-proxy-healthy-on-the-clients-node)) and the CNI ([N6](#n6--is-the-cni-configured-on-the-node)).

### D8 — External names fail, cluster names work

```bash
# on your computer
k -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}' | grep -n forward
k get pods -n kube-system -l k8s-app=kube-dns -o wide       # which nodes run CoreDNS?
```

```bash
# on a node that runs CoreDNS
grep resolvConf /var/lib/kubelet/config.yaml                # kubeadm: /run/systemd/resolve/resolv.conf on systemd-resolved hosts
cat /run/systemd/resolve/resolv.conf                        # the real upstream servers
```

CoreDNS forwards names outside the cluster to the resolvers in its node's resolver file (`forward . /etc/resolv.conf` inside the CoreDNS Pod, filled from the kubelet's `resolvConf`). If those upstream servers are wrong or unreachable from the node, external lookups fail while cluster names keep working. If `resolvConf` points at a file containing `127.0.0.53`, CoreDNS forwards to itself and its `loop` plugin stops it (`Loop ... detected`, CrashLoopBackOff).

## Common traps

| Trap | What goes wrong | Do instead |
|---|---|---|
| `crictl ps` without `-a` | A crash-looping control-plane container is `Exited` most of the time and you do not see it | `crictl ps -a --name <component>` |
| A backup file inside `/etc/kubernetes/manifests/` | The kubelet runs it as a second static Pod | Back up to `/root/` or `/tmp/` |
| `kubectl delete pod` on a static Pod | Deletes only the mirror Pod; the real one is untouched | Edit the manifest, or move it out and back |
| `systemctl start kubelet` only | The node breaks again after the next reboot | `systemctl enable --now kubelet` |
| Trusting `STATUS` | `CrashLoopBackOff` flips to `Error`; `0/1 Running` hides behind `Running` | Watch `RESTARTS` and `READY` |
| `k logs --previous > file` without checking | The file holds `unable to retrieve container logs` | `cat` the file afterwards |
| BusyBox `nslookup` with a short name | `NXDOMAIN` although DNS works | Use the full name `<svc>.<ns>.svc.cluster.local` |
| `k get endpoints` | Deprecated since v1.33, prints a warning | `k get endpointslice -l kubernetes.io/service-name=<svc>` |
| Editing a PVC's `storageClassName` | Rejected: the spec is immutable | Delete the Pod, then the PVC, then recreate both |
| Testing a Service from your computer | ClusterIPs are not reachable from outside | Test from a throwaway Pod in the client's namespace |
| Fixing two things at once | You do not know which change helped, or which broke something new | One change, then re-run the same test |

## Key takeaways

- Ask the triage questions bottom-up (API, nodes, Pods), then open the chart the answer points to.
- The exact error text is evidence: `refused` vs `timeout`, `Unknown` vs `False`, `not found` vs `403`, `Exited` vs no container at all.
- `k describe` events, `k logs --previous`, EndpointSlices and `k describe node` answer most Layer 1 to 3 questions; `crictl ps -a`, `crictl logs` and `journalctl -u kubelet` answer Layer 4.
- A missing event is evidence too: no `Scheduled` event means no scheduler, no ReplicaSet means no controller manager.
- Back up before you edit, change one thing, and re-run the original test until the symptom is gone.

## Further reading

- [Troubleshooting Applications](https://kubernetes.io/docs/tasks/debug/debug-application/), [Debug Pods](https://kubernetes.io/docs/tasks/debug/debug-application/debug-pods/) and [Debug Services](https://kubernetes.io/docs/tasks/debug/debug-application/debug-service/)
- [Debugging DNS Resolution](https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/)
- [Troubleshooting Clusters](https://kubernetes.io/docs/tasks/debug/debug-cluster/) and [Debugging Kubernetes nodes with crictl](https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/)
- [Troubleshooting kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/troubleshooting-kubeadm/)
- [Certificate Management with kubeadm](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-certs/)
- [Node-pressure Eviction](https://kubernetes.io/docs/concepts/scheduling-eviction/node-pressure-eviction/)
- [Persistent Volumes](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)
- [Pull an Image from a Private Registry](https://kubernetes.io/docs/tasks/configure-pod-container/pull-image-private-registry/)

Back to: [2.14 — Troubleshooting methodology](../level-2-cka/2.14-troubleshooting-methodology.md) · [2.15 — Troubleshooting labs](../level-2-cka/2.15-troubleshooting-labs.md)

