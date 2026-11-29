# Appendix A — kubectl Cheat Sheet

> **Level:** All levels (reference) · **Kubernetes:** v1.37 at the time of writing (check the current exam version on the Linux Foundation exam pages)
> **Lab environment:** kubectl commands work on kind on your computer ✅ · node commands (etcdctl/etcdutl, crictl, kubeadm, systemctl, journalctl, openssl on cluster PKI) need the kubeadm VMs ⚠️ or a kind node container

This appendix collects every command the course teaches, grouped by the job you are trying to do. Each entry has a command block, one line on what it does, and a link to the module that teaches it in depth. Use it to look things up while you practise, and as a revision list before the exam: if you cannot explain a line here, go back to the linked module.

How to read it:

- **`k` means `kubectl`.** From Level 2 on, the course uses the alias `k` (set up in [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)). Every `k` below works as `kubectl` if you have no alias.
- **`$do` and `$now`** are the two shell variables from the exam shell setup below: `$do` = `--dry-run=client -o yaml`, `$now` = `--force --grace-period=0`.
- **Placeholders** look like `<pod>`, `<ns>`, `<node>`. Replace them, including the angle brackets.
- **Where a command runs** is marked with a comment such as `# on controlplane` for node-level commands. Unmarked `k` commands run wherever your kubeconfig points (your computer in the labs, the task's SSH host in the exam).
- **Images** are pinned the way the course pins them: `nginx:1.30` (has `curl`) and `busybox:1.37` (has `wget` and `nc`, **no** `curl`).
- **No deprecated flags.** Where an older flag or command still floats around in guides and exam dumps, the current one is shown and the old one is named under "Replaced" so you recognize it.

## Contents

1. [Exam shell setup](#1-exam-shell-setup)
2. [Contexts, namespaces and kubeconfig](#2-contexts-namespaces-and-kubeconfig)
3. [Generating and creating objects imperatively](#3-generating-and-creating-objects-imperatively)
4. [Reading the cluster: get, describe, explain, API discovery](#4-reading-the-cluster-get-describe-explain-api-discovery)
5. [Output formatting: jsonpath, custom-columns, sort-by, selectors](#5-output-formatting-jsonpath-custom-columns-sort-by-selectors)
6. [Changing objects: edit, patch, set, label, annotate, replace](#6-changing-objects-edit-patch-set-label-annotate-replace)
7. [Declarative workflow: apply, diff, delete, wait](#7-declarative-workflow-apply-diff-delete-wait)
8. [Kustomize and Helm](#8-kustomize-and-helm)
9. [Rollouts](#9-rollouts)
10. [Scaling, autoscaling and in-place resize](#10-scaling-autoscaling-and-in-place-resize)
11. [Logs, exec, cp, port-forward and test Pods](#11-logs-exec-cp-port-forward-and-test-pods)
12. [Debugging with ephemeral containers and node debug Pods](#12-debugging-with-ephemeral-containers-and-node-debug-pods)
13. [Events, metrics and API health](#13-events-metrics-and-api-health)
14. [Services, DNS, NetworkPolicy and storage checks](#14-services-dns-networkpolicy-and-storage-checks)
15. [Node maintenance: cordon, drain, taint, labels](#15-node-maintenance-cordon-drain-taint-labels)
16. [Authentication, RBAC and ServiceAccounts](#16-authentication-rbac-and-serviceaccounts)
17. [Certificates and CertificateSigningRequests](#17-certificates-and-certificatesigningrequests)
18. [Security-related kubectl commands (CKS)](#18-security-related-kubectl-commands-cks)
19. [etcd: etcdctl and etcdutl](#19-etcd-etcdctl-and-etcdutl)
20. [Container runtime: crictl](#20-container-runtime-crictl)
21. [kubeadm: install, join, upgrade, certificates](#21-kubeadm-install-join-upgrade-certificates)
22. [kubelet and containerd: systemctl, journalctl, config files](#22-kubelet-and-containerd-systemctl-journalctl-config-files)
23. [openssl for Kubernetes certificates](#23-openssl-for-kubernetes-certificates)
24. [Static Pod manifests: safe editing](#24-static-pod-manifests-safe-editing)
25. [Replaced and deprecated commands](#25-replaced-and-deprecated-commands)
26. [Where the CKS tool commands live](#26-where-the-cks-tool-commands-live)

---

## 1. Exam shell setup

**The full shell setup** — [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#your-exam-shell-the-first-60-seconds)

```bash
# Enable kubectl auto-completion and bind the short alias 'k'
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k

# Fast imperative YAML generation and immediate deletion flags
export do="--dry-run=client -o yaml"
export now="--force --grace-period=0"

# Configure Vim for clean two-space YAML formatting
cat <<EOF > ~/.vimrc
set tabstop=2
set shiftwidth=2
set expandtab
set autoindent
set number
EOF
```

Completion plus the `k` alias, the two speed variables, and a vim that never inserts tab characters into YAML. On your own practice machines, add these lines to `~/.bashrc` once.

**The exam-host one-liner** — [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#making-it-stick-on-each-exam-host)

```bash
# on each exam host, right after ssh (about 5 seconds)
export do="--dry-run=client -o yaml" now="--force --grace-period=0"
```

Exam hosts already have `k` and completion; `$do` and `$now` are not pre-set, and a new ssh session loses them. Use `$do` unquoted: `"$do"` breaks it.

**Check that completion works** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md#autocompletion-and-shell-comfort), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)

```bash
type _init_completion                 # "is a function" = bash-completion is loaded
sudo apt-get install -y bash-completion   # only if the line above says "not found"
```

kubectl's bash completion needs the `bash-completion` package; without it Tab does nothing useful.

**vim settings without a .vimrc** — [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-vimrc)

```text
:set ts=2 sw=2 et ai nu
:set paste        " before pasting YAML from the docs; :set nopaste afterwards
:set list         " show tab characters as ^I when a YAML error makes no sense
```

The same five settings typed inside vim, plus the two habits that rescue pasted YAML.

**The per-task routine** — [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-full-per-task-routine), [4.01](../level-4-beyond/4.01-exam-day-playbook.md)

```bash
# on base, then on the task's host
ssh <host-named-in-the-task>
k config use-context <ctx>            # ONLY if the task shows such a line
k config current-context              # the context you are on
k get nodes                           # do these node names match the task?
# ... solve, verify ...
exit                                  # back to base
```

Read, position, generate, edit and apply, verify, leave. Changes on the wrong cluster score zero.

---

## 2. Contexts, namespaces and kubeconfig

**See and switch contexts** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#rule-1-always-be-on-the-right-cluster)

```bash
k config get-contexts                 # table of all contexts; * marks the current one
k config current-context              # just the name of the current one
k config use-context kind-course      # switch (writes current-context into the file)
```

A **context** is a saved triple of cluster, user and default namespace; `use-context` picks one.

**Set or check the default namespace** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#rule-1-always-be-on-the-right-cluster)

```bash
k config set-context --current --namespace=shop
k config view --minify -o jsonpath='{..namespace}'; echo   # empty output means "default"
k config set-context --current --namespace=default         # reset before the next task
```

Saves typing `-n` on every command. Reset it when you finish, because the next task may assume `default`.

**Inspect the kubeconfig** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)

```bash
k config view --minify                                       # only the current context, secrets redacted
k config view --minify -o jsonpath='{.clusters[0].cluster.server}'; echo
k config view --minify --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' | base64 -d > /tmp/cluster-ca.crt
```

`--minify` limits output to the current context; `--raw` shows the embedded certificate data instead of `DATA+OMITTED`.

**Build a context and a user by hand** — [2.03](../level-2-cka/2.03-authentication-rbac.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)

```bash
k config set-credentials jane --client-key=jane.key --client-certificate=jane.crt --embed-certs=true
k config set-credentials deployer --token="$TOKEN"
k config set-context jane@course --cluster=kind-course --user=jane
k config set-context drill --cluster=kind-course --user=kind-course --namespace=drill
k --context jane@course get pods                            # one command as another context
```

The three building blocks of a kubeconfig: credentials (user), cluster, and the context that ties them together.

**A separate kubeconfig file** — [2.03](../level-2-cka/2.03-authentication-rbac.md), [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)

```bash
KC=/tmp/pipeline.kubeconfig
k config set-cluster course --server="$SERVER" --certificate-authority=/tmp/cluster-ca.crt --embed-certs=true --kubeconfig=$KC
k config set-credentials pipeline --token="$(k create token pipeline -n cicd --duration=30m)" --kubeconfig=$KC
k config set-context pipeline@course --cluster=course --user=pipeline --namespace=team-a --kubeconfig=$KC
k config use-context pipeline@course --kubeconfig=$KC
k --kubeconfig=$KC auth whoami
k config view --minify --flatten --context kind-course > /tmp/course-shop.kubeconfig   # export one context
chmod 600 /tmp/course-shop.kubeconfig
```

Writes a self-contained kubeconfig without touching `~/.kube/config`; `--flatten` embeds every referenced file.

**Clean up contexts and users** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)

```bash
k config delete-context jane@course   # removes the entry, not the cluster
k config delete-user jane
k config rename-context old new
```

Removes kubeconfig entries only; nothing in the cluster changes.

**Use the admin kubeconfig on a control-plane node** — [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)

```bash
# on controlplane
sudo kubectl --kubeconfig /etc/kubernetes/admin.conf get nodes   # works even if ~/.kube/config is broken
export KUBECONFIG=/etc/kubernetes/admin.conf                     # as root, for the rest of the session
```

kubeadm writes `admin.conf` on every control-plane node; it is your way in when the user kubeconfig is missing or broken.

---

## 3. Generating and creating objects imperatively

From Level 2 on, `$do` (`--dry-run=client -o yaml`) is the default way to start a manifest: generate, redirect to a file, edit what the generator cannot express, then `k apply -f`.

**Pods** — [1.03](../level-1-fundamentals/1.03-pods.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-high-speed-kubectl-command-matrix)

```bash
k run web --image=nginx:1.30 --port=80 $do > pod.yaml
k run web --image=nginx:1.30 --port=80 --labels=app=web,tier=frontend --env=GREETING=hello
k run sleeper --image=busybox:1.37 $do -- sleep 3600 > /tmp/sleeper.yaml     # args after --
k run b --image=busybox:1.37 --restart=Never --command -- echo hello         # --command: replace ENTRYPOINT
k run rooty --image=busybox:1.37 --overrides='{"spec":{"securityContext":{"runAsNonRoot":true}}}' -- sleep 3600
```

`--port` only documents `containerPort`; everything after `--` becomes `args` (or `command` with `--command`); `--overrides` merges a JSON fragment into the Pod spec.

**Deployments** — [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-high-speed-kubectl-command-matrix)

```bash
k create deploy app --image=nginx:1.30 --replicas=3 $do > deploy.yaml
k create deploy web --image=nginx:1.30 --replicas=2 --port=80 -n shop
k create deploy report -n reports --image=busybox:1.37 $do -- sleep 36000 > report.yaml
```

The label `app=<name>` is added automatically and used as the selector. There is no `create daemonset`: generate a Deployment and change `kind` ([1.09](../level-1-fundamentals/1.09-workload-types.md)).

**Services** — [1.06](../level-1-fundamentals/1.06-services-and-dns.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-high-speed-kubectl-command-matrix)

```bash
k expose deploy app --port=80 --target-port=80 --type=NodePort
k expose deploy web --name=web2 --port=80 --target-port=8080 $do
k expose pod frontend --port=80 -n shop
k create service nodeport web3 --tcp=80:8080 --node-port=30081 $do
k create service clusterip web4 --clusterip="None" --tcp=8080:8080 $do     # headless
k expose deploy api --name=api-peers --cluster-ip=None --port=8080          # headless via expose
```

`expose` copies the selector from the object; `create service` uses `app=<name>` as the selector. `--target-port` must be the port the container listens on (nginx: 80); omitted, it defaults to `--port`.

**ConfigMaps** — [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)

```bash
k create configmap app-settings --from-literal=db_host=db.example.internal
k create configmap web-config --from-literal=APP_COLOR=blue --from-literal=APP_MODE=production -n shop
k create configmap web-content --from-file=index.html                  # key = file name
k create configmap web-content --from-file=home.html=index.html        # key = home.html
k create configmap nginx-conf --from-file=./conf.d/                    # one key per file
k create configmap app-env --from-env-file=app.env                     # one key per KEY=value line
```

`--from-file` puts the whole file under one key; `--from-env-file` splits a `KEY=value` file into many keys.

**Update a ConfigMap or Secret from the command line** — [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md), [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md)

```bash
k create cm report-cfg -n reports --from-literal=LOG_LEVEL=debug --from-literal=REGION=eu $do | k apply -f -
k create configmap web-content --from-file=index.html=index-v2.html $do | k replace -f -
```

`create` refuses to overwrite an existing object; generating with `$do` and piping into `apply` or `replace` updates it in place.

**Secrets** — [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md), [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md), [2.15](../level-2-cka/2.15-troubleshooting-labs.md)

```bash
k create secret generic web-secret --from-literal=DB_PASSWORD=s3cr3t -n shop
k create secret generic db-pass-file --from-file=password=password.txt
k create secret tls shop-tls --cert=tls.crt --key=tls.key -n shop
k create secret docker-registry regcred \
  --docker-server=registry.example.com \
  --docker-username=ci-bot \
  --docker-password='<token>'
```

`generic` for key/value data, `tls` for a certificate and key (`tls.crt`/`tls.key` keys), `docker-registry` for `imagePullSecrets`. The values are only base64-encoded, not encrypted.

**Jobs and CronJobs** — [1.09](../level-1-fundamentals/1.09-workload-types.md)

```bash
k create job hello --image=busybox:1.37 $do -- echo hello
k create cronjob backup --image=busybox:1.37 --schedule="0 2 * * *" $do -- sh -c 'echo backing up'
k create job report-now --from=cronjob/sales-report                     # run a CronJob once, now
```

Quote the schedule; `--from=cronjob/<name>` starts a one-off Job from the CronJob's template.

**Ingress** — [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md#the-imperative-shortcut-k-create-ingress)

```bash
k create ingress shop -n shop --class=cloud-provider-kind \
  --rule="shop.example.com/catalog*=catalog-v1:80,tls=shop-tls" \
  --rule="shop.example.com/healthz=catalog-v1:80" \
  $do
```

Rule format is `host/path=service:port[,tls[=secret]]`; a path ending in `*` becomes `pathType: Prefix`, without it `Exact`. Gateway API objects have no `create` shortcut: start from the docs YAML.

**Namespaces, quotas, PDBs, PriorityClasses** — [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)

```bash
k create ns shop
k create quota shop-quota -n shop --hard=pods=6,requests.cpu=2,requests.memory=1Gi,limits.cpu=4,limits.memory=2Gi
k create quota objects -n shop --hard=count/deployments.apps=5,count/secrets=10,services.nodeports=0
k create quota besteffort -n shop --hard=pods=2 --scopes=BestEffort
k create pdb web-pdb -n shop --selector=app=web --min-available=2
k create pdb api-pdb -n payments --selector=app=api --max-unavailable=1
k create priorityclass shop-critical --value=1000000 --description="customer-facing"
k create priorityclass shop-polite --value=500000 --preemption-policy=Never --description="no evictions"
```

`pdb` is the short name of `poddisruptionbudget`. LimitRanges have no `create` command: write the YAML ([1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)).

**RBAC objects and ServiceAccounts** — [2.03](../level-2-cka/2.03-authentication-rbac.md)

See [section 16](#16-authentication-rbac-and-serviceaccounts): `k create sa`, `role`, `clusterrole`, `rolebinding`, `clusterrolebinding`, `token`.

**HorizontalPodAutoscaler** — [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)

See [section 10](#10-scaling-autoscaling-and-in-place-resize): `k autoscale ... --cpu=65%`.

**Validate a manifest without creating it** — [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#do-generate-yaml-instead-of-writing-it)

```bash
k apply --dry-run=client -f pod.yaml        # local checks only
k apply --dry-run=server -f pod.yaml        # full API validation and admission, nothing stored
k run admission-demo --image=nginx:1.30 --dry-run=server -o yaml   # see what admission adds
```

`client` works offline and for namespaces that do not exist yet; `server` catches schema errors, quota and admission rejections.

---

## 4. Reading the cluster: get, describe, explain, API discovery

**List objects** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)

```bash
k get pods                            # current namespace
k get pods -n kube-system             # one namespace
k get pods -A                         # all namespaces
k get pods -o wide                    # + IP and node
k get pods -o wide -w                 # watch changes live (Ctrl+C to stop)
k get deploy,svc,cm -n shop           # several types at once
k get cm,secret,pvc,sa -n shop        # things "get all" does not show
```

`get all` lists only common workload types and Services, so never use it to prove a namespace is empty.

**Full object as YAML or JSON** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-full-per-task-routine)

```bash
k get deploy web -o yaml
k get deploy web -o yaml > web.yaml   # start editing from the live object
k get pod web -o json
k get pods -n kube-system -o name | head -3   # "pod/<name>" form, handy in scripts
```

`-o yaml` of an existing object is the second way (after `$do`) to get a manifest to edit.

**describe** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
k describe pod <pod>
k describe pod <pod> | sed -n '/Events:/,$p'        # only the Events section
k describe node <node> | grep -A5 -i taints
k describe rs <rs> | grep "Controlled By"           # follow ownership: Pod -> ReplicaSet -> Deployment
```

Human-readable state plus the recent Events: the first stop for any Pod that is not Running.

**explain: the schema, offline** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-high-speed-kubectl-command-matrix)

```bash
k explain pod.spec.containers.ports
k explain pod.spec.securityContext --recursive          # whole field tree
k explain pod.spec --recursive --max-depth=1             # one level only
k explain deployment --api-version=apps/v1               # a specific version
```

Field names, types and descriptions from the cluster you are connected to, including CRDs that publish a schema ([2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)). Faster than the docs for "what is that field called again?".

**API discovery** — [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)

```bash
k api-resources                                  # every type: short name, apiVersion, namespaced, kind
k api-resources --namespaced=false               # cluster-scoped types
k api-resources --api-group=gateway.networking.k8s.io
k api-versions                                   # every group/version the server serves
k get crds
k version                                        # client and server versions
k version --client
```

Finds short names (`cm`, `deploy`, `netpol`, `pdb`), the right `apiVersion` for YAML, and whether a type is namespaced.

**Who owns this Pod?** — [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)

```bash
RS=$(k get pod <pod> -n prod -o jsonpath='{.metadata.ownerReferences[?(@.controller==true)].name}')
DEPLOY=$(k get rs "$RS" -n prod -o jsonpath='{.metadata.ownerReferences[?(@.controller==true)].name}')
echo "$DEPLOY"
```

A Deployment's Pod is controlled by a ReplicaSet; follow the ReplicaSet's owner to reach the Deployment.

---

## 5. Output formatting: jsonpath, custom-columns, sort-by, selectors

**jsonpath: single values** — [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)

```bash
k get pod web -o jsonpath='{.status.podIP}{"\n"}'
k get pod web -o jsonpath='{.status.phase} {.status.podIP} {.status.qosClass}{"\n"}'
k get deploy web -o jsonpath='{.status.readyReplicas}/{.spec.replicas}{"\n"}'
k get deploy web -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
k get configmap web-config -o jsonpath='{.data.index\.html}'          # escape dots in keys
k get secret db-credentials -o jsonpath='{.data.PASSWORD}' | base64 -d; echo
```

Pick exact fields for verification and output files. Add `{"\n"}` (or `; echo`) so the prompt does not glue onto the value.

**jsonpath: lists, filters and range** — [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)

```bash
k get nodes -o jsonpath='{.items[*].metadata.name}{"\n"}'
k get nodes -o jsonpath='{.items[*].status.addresses[?(@.type=="InternalIP")].address}{"\n"}'
k get nodes -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.nodeInfo.kubeletVersion}{"\n"}{end}'
k get pods -A -o jsonpath='{range .items[*]}{.metadata.namespace}{"/"}{.metadata.name}{"\t"}{.spec.containers[*].image}{"\n"}{end}'
k get pods -n kube-system -o jsonpath='{range .items[*]}{range .spec.containers[*]}{.image}{"\n"}{end}{end}' | sort -u
k get pod web -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
```

`[*]` = every element, `[?(@.field=="x")]` = filter, `{range}...{end}` = one line per element.

**custom-columns** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-high-speed-kubectl-command-matrix), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)

```bash
k get pods -A -o custom-columns='NAMESPACE:.metadata.namespace,POD:.metadata.name,NODE:.spec.nodeName'
k get nodes -o custom-columns=NAME:.metadata.name,TAINTS:.spec.taints
k get nodes -o custom-columns=NODE:.metadata.name,PODCIDR:.spec.podCIDR
k -n kube-system get pods -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image
k get pods -o custom-columns=NAME:.metadata.name,PRIORITY:.spec.priority,CLASS:.spec.priorityClassName
k get pods -A -o custom-columns-file=labs/1.02/pod-columns.txt
```

A table with exactly the columns you choose: `HEADER:.json.path`, comma-separated, no spaces (or quote the whole argument).

**sort-by** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-high-speed-kubectl-command-matrix), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
k get pods -A --sort-by='.status.containerStatuses[0].restartCount'   # first container's restarts only
k get pods -A --sort-by=.metadata.creationTimestamp
k get pods -l app=spread -o wide --sort-by=.spec.nodeName
k get events -n <ns> --sort-by=.lastTimestamp                           # newest at the bottom
k top pods -A --sort-by=cpu                                             # descending; needs metrics-server
```

`--sort-by` takes a JSONPath and sorts ascending (except `k top`, which sorts descending by `cpu` or `memory`).

**Label selectors** — [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md)

```bash
k get pods --show-labels
k get pods -l app=web
k get pods -l 'tier in (web,backend)' -L tier,track     # -L adds label columns
k get ns -l team=shop -o name
k get nodes -L kubernetes.io/os,node-role.kubernetes.io/control-plane
```

`-l` filters by labels (equality or set-based); `-L` only shows a label as a column.

**Field selectors** — [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [2.08](../level-2-cka/2.08-scheduling.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
k get pods --field-selector status.phase=Running
k get pods -A --field-selector=status.phase=Pending
k get pods -A --field-selector spec.nodeName=course-worker -o wide
k get events -A --field-selector type=Warning
k get events --field-selector involvedObject.name=api
k get events -A --field-selector=reason=FailedScheduling
k get secrets -A --field-selector type=kubernetes.io/tls
```

Filters on a small set of server-supported fields (not arbitrary paths); combine with `-l` freely.

**Scripting helpers** — [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)

```bash
k top pods -n kube-system --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > /tmp/top-cpu.txt
POD=$(k get pods -l app=web -o jsonpath='{.items[0].metadata.name}')
k delete $(k get pods -l app=web -o name | head -n 1)
```

`--no-headers`, `-o name` and jsonpath turn kubectl output into clean input for files, variables and other commands.

---

## 6. Changing objects: edit, patch, set, label, annotate, replace

**edit** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)

```bash
k edit deploy web
k -n kube-system edit cm coredns
KUBE_EDITOR=nano k edit deploy web
```

Opens the live object in an editor and applies it on save. A running Pod allows only a few fields to change; for the rest use `replace --force` (below).

**patch: strategic merge, merge and JSON** — [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [1.06](../level-1-fundamentals/1.06-services-and-dns.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md), [1.09](../level-1-fundamentals/1.09-workload-types.md)

```bash
k patch service store -p '{"spec":{"selector":{"app":"store","version":"green"}}}'
k -n maint patch pdb web-pdb --type=merge -p '{"spec":{"minAvailable":3}}'
k -n svc-lab patch service web --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":9999}]'
k patch ds node-agent --type=json -p='[{"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"node-role.kubernetes.io/control-plane","operator":"Exists","effect":"NoSchedule"}]}]'
k patch pv pv-manual --type json -p '[{"op":"remove","path":"/spec/claimRef"}]'
```

The default type is strategic merge (lists merged by key), `--type=merge` replaces lists, `--type=json` applies exact `add`/`replace`/`remove` operations by path.

**Common one-line patches** — [1.09](../level-1-fundamentals/1.09-workload-types.md), [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md), [2.13](../level-2-cka/2.13-storage.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)

```bash
k patch cronjob sales-report -p '{"spec":{"suspend":true}}'                       # pause a CronJob
k patch job thumbnails -p '{"spec":{"suspend":true}}'
k patch configmap app-defaults-v2 --type merge -p '{"immutable":true}'
k patch pvc data -n shop -p '{"spec":{"resources":{"requests":{"storage":"20Gi"}}}}'   # expand a PVC
k patch storageclass standard -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
k patch sa audit-bot -n finance -p '{"automountServiceAccountToken": false}'
```

Patterns that come up again and again. PVC expansion works only if the StorageClass has `allowVolumeExpansion: true`.

**set: image, env, resources** — [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)

```bash
k set image deployment/web nginx=nginx:1.31            # <container>=<image>
k set image sts/web nginx=nginx:1.31
k set env deployment/web APP_COLOR=blue
k set resources deployment/web -c nginx --requests=cpu=50m,memory=32Mi
k -n shop set resources deploy api --requests=cpu=100m,memory=64Mi
```

Each one changes the Pod template, so a Deployment rolls out new Pods. The name before `=` in `set image` is the **container** name, not the image.

**label and annotate** — [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md)

```bash
k label pod cache track=stable
k label pod cache track=canary --overwrite          # change an existing value
k label pod cache track-                            # remove the label
k label pods -l tier=backend owner=team-b           # many objects at once
k label namespace inventory team=warehouse
k annotate pod api shop.example.com/owner="api-team@example.com"
k annotate deployment/web kubernetes.io/change-cause="upgrade to nginx 1.31" --overwrite
k annotate pod api shop.example.com/owner-
```

`key=value` adds, `--overwrite` changes, `key-` removes. `kubernetes.io/change-cause` is what `rollout history` shows.

**replace --force: recreate an object** — [1.03](../level-1-fundamentals/1.03-pods.md), [2.08](../level-2-cka/2.08-scheduling.md), [2.13](../level-2-cka/2.13-storage.md)

```bash
k get pod web -o yaml > /tmp/web.yaml               # 1. save the live Pod
vim /tmp/web.yaml                                   # 2. change the fields that cannot be edited live
k replace --force -f /tmp/web.yaml                  # 3. delete and recreate in one step
k get pvc shared -n storage-debug -o yaml | sed 's/ReadWriteMany/ReadWriteOnce/' | k replace --force -f -
```

For fields that cannot change on a live object (most of a Pod spec, a PVC's access modes): the object is deleted and created again.

---

## 7. Declarative workflow: apply, diff, delete, wait

**apply** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [0.01](../level-0-foundations/0.01-linux-command-line.md)

```bash
k apply -f web.yaml
k apply -f manifests/                    # every manifest in a directory
k apply -n practice -f shop-fixed.yaml
cat <<'EOF' | k apply -f -
apiVersion: v1
kind: Namespace
metadata:
  name: demo
EOF
```

Creates or updates objects to match the file; a heredoc piped into `-f -` avoids creating a file at all.

**Server-side apply for large CRD bundles** — [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)

```bash
k apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml
```

Gateway API CRDs must be applied with `--server-side`; the large bundles exceed the client-side annotation size limit.

Install the CRDs one way only: the Envoy Gateway Helm chart used in 2.11 already bundles them, so skip this line there (check with `k get crd gateways.gateway.networking.k8s.io`). The bundle's `safe-upgrades` ValidatingAdmissionPolicy rejects downgrades and experimental-over-standard installs, so a second install from a different source fails or mixes versions.

**create -f for CRDs that apply cannot handle** — [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)

```bash
k create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/v3_projectcalico_org.yaml   # CRDs first (1.34/1.35: v3_projectcalico_org-v1beta1.yaml)
k create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/tigera-operator.yaml
```

The Calico install docs use `kubectl create`, not `apply`, for these manifests: the CRDs are too large for client-side apply. On Kubernetes 1.36 and later, Calico 3.33 needs its CRD file (`v3_projectcalico_org.yaml`) before the operator; 2.02 step 9 has the full install.

**diff** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md)

```bash
k diff -f web.yaml                              # what would apply change?
k diff -f web.yaml > /dev/null && echo "NO DRIFT"
```

Shows a unified diff between the live object and the file. Exit code 0 means no difference, 1 means there is one.

**delete** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#now-delete-without-waiting)

```bash
k delete -f web.yaml
k delete pod -l app=web                         # by label
k delete pod web $now                           # --force --grace-period=0: immediate
k delete pod web --grace-period=0 --force       # the same, spelled out
k delete pod stubborn --wait=false              # return at once, deletion continues
k delete pod load --now                         # = --grace-period=1, still confirmed by the kubelet
k delete deployment legacy -n practice --cascade=orphan   # keep its ReplicaSets and Pods
k delete ns shop                                # deletes everything inside
```

`$now` removes the API object without waiting for the kubelet to confirm the containers stopped. Use it on throwaway Pods only, never as a reflex on StatefulSet Pods.

**wait** — [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [1.09](../level-1-fundamentals/1.09-workload-types.md), [2.13](../level-2-cka/2.13-storage.md)

```bash
k wait --for=condition=Ready pod/web --timeout=120s
k wait --for=condition=Ready nodes --all --timeout=120s
k wait --for=condition=Available deployment/web --timeout=60s
k wait --for=condition=complete job/db-migrate --timeout=120s
k wait --for=jsonpath='{.status.readyReplicas}'=6 deployment/web --timeout=120s
k wait --for=jsonpath='{.status.phase}'=Succeeded pod/greeter --timeout=60s
k wait --for=delete pod/ledger-1 pod/ledger-2 --timeout=60s
```

Blocks until a condition, a JSONPath value or deletion is reached, then exits 0 (or non-zero on timeout). Better than `sleep` in scripts and verification.

---

## 8. Kustomize and Helm

**Kustomize: render, diff, apply, delete** — [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)

```bash
k kustomize labs/2.06/kustomize/overlays/dev            # print the rendered YAML, change nothing
k diff -k labs/2.06/kustomize/overlays/prod
k apply -k labs/2.06/kustomize/overlays/dev
k delete -k labs/2.06/kustomize/overlays/dev
k apply -k .                                            # the directory holding kustomization.yaml
```

`-k <dir>` runs the built-in Kustomize on a directory with a `kustomization.yaml`; `k kustomize` only prints the result, so check it before applying.

**Helm: repositories and charts** — [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)

```bash
helm repo add podinfo https://stefanprodan.github.io/podinfo
helm repo update
helm repo list
helm search repo podinfo --versions
helm show values podinfo/podinfo --version 6.16.0 > podinfo-defaults.yaml
helm show chart oci://ghcr.io/stefanprodan/charts/podinfo --version 6.17.0
```

Find a chart, list its versions, and read its default values before you install it. OCI charts need no `repo add`.

**Helm: install, upgrade, roll back, remove** — [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)

```bash
helm install web podinfo/podinfo --version 6.16.0 \
  -n helm-lab --create-namespace \
  -f labs/2.06/helm/podinfo-values.yaml \
  --set replicaCount=3
helm upgrade web podinfo/podinfo --version 6.17.0 -n helm-lab \
  -f labs/2.06/helm/podinfo-values.yaml \
  --set replicaCount=3 --wait --timeout 3m
helm history web -n helm-lab
helm rollback web 1 -n helm-lab
helm uninstall web -n helm-lab
```

Pass the same `-f` values file on every upgrade, or the values from the earlier release are lost. `--reuse-values` keeps them but skips the new chart's defaults; `--reset-then-reuse-values` is safer across chart versions.

**Helm: inspect a release** — [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)

```bash
helm list -A
helm list -A --failed --pending
helm status web -n helm-lab
helm get values web -n helm-lab            # only your overrides
helm get values web -n helm-lab --all      # merged with the defaults
helm get manifest web -n helm-lab | grep '^kind:'
helm template web podinfo/podinfo --version 6.17.0 -n helm-lab -f my-values.yaml > rendered.yaml
```

`helm template` renders locally without installing; `get manifest` shows what a release really deployed.

---

## 9. Rollouts

**Watch, inspect and undo** — [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)

```bash
k rollout status deployment/web --timeout=180s      # waits; non-zero exit if it fails or times out
k rollout history deployment/web
k rollout history deployment/web --revision=2       # the Pod template of one revision
k rollout undo deployment/web                       # back to the previous revision
k rollout undo deployment/web --to-revision=1
```

Undo renumbers the restored revision as the newest one. Revisions exist only while their old ReplicaSets do (`revisionHistoryLimit`).

**Pause, batch changes, resume, restart** — [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md)

```bash
k rollout pause deployment/web
k set image deployment/web nginx=nginx:1.31
k set env deployment/web APP_COLOR=blue
k rollout resume deployment/web                     # one rollout for all changes
k rollout restart deployment catalog -n team-a      # new Pods, same spec (e.g. reload a ConfigMap env)
k rollout status statefulset/db --timeout=180s      # also works for StatefulSets and DaemonSets
```

Pause collects several changes into a single rollout; a paused Deployment cannot be rolled back until resumed. `restart` re-creates Pods without changing their spec.

**Record why a revision exists** — [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)

```bash
k annotate deploy/web kubernetes.io/change-cause="upgrade to nginx:1.31" --overwrite
```

Fills the `CHANGE-CAUSE` column of `rollout history`. (The old `--record` flag is deprecated; see [section 25](#25-replaced-and-deprecated-commands).)

---

## 10. Scaling, autoscaling and in-place resize

**Manual scaling** — [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [1.09](../level-1-fundamentals/1.09-workload-types.md)

```bash
k scale deployment/web --replicas=6
k scale deployment/web --replicas=4 --current-replicas=6    # only if it is currently 6
k scale sts web --replicas=3
k scale deploy rogue-app --replicas=0 -n prod               # stop a workload but keep it
```

Changes `spec.replicas` directly. An HPA on the same object will overwrite manual changes.

**metrics-server (needed by `k top` and HPA)** — [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)

```bash
k get apiservice v1beta1.metrics.k8s.io              # AVAILABLE must be True
k apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
k -n kube-system patch deployment metrics-server --type=json \
  -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
k -n kube-system rollout status deployment metrics-server
k wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=120s
```

kubeadm and kind do not install metrics-server. `--kubelet-insecure-tls` is for labs only: it skips verification of the kubelets' self-signed serving certificates (a CKS anti-pattern in production).

**HorizontalPodAutoscaler** — [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md), [2.16](../level-2-cka/2.16-cka-mock-exam.md)

```bash
k autoscale deploy log-processor --cpu=65% --min=2 --max=6
k autoscale deploy log-processor --cpu=65% --min=2 --max=6 $do > hpa.yaml   # then add behavior: etc.
k -n shop autoscale deploy api --name=api-hpa --cpu=70% --memory=80% --min=1 --max=4
k get hpa
k get hpa log-processor -o jsonpath='{.spec.minReplicas} {.spec.maxReplicas} {.spec.metrics[0].resource.target.averageUtilization}{"\n"}'
```

Creates an `autoscaling/v2` HPA. Utilization is a percentage of the Pods' **requests**, so containers without CPU requests show `<unknown>`. `--cpu-percent` is deprecated; use `--cpu=65%`.

**In-place Pod resize** — [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)

```bash
k patch pod resize-demo --subresource resize --patch \
  '{"spec":{"containers":[{"name":"app","resources":{"requests":{"cpu":"150m"},"limits":{"cpu":"300m"}}}]}}'
k get pod resize-demo -o jsonpath='{.status.containerStatuses[0].resources}{"\n"}'
```

Changes a running container's CPU or memory without recreating the Pod (GA since v1.35, kubectl v1.32+). A plain `patch`/`edit` of the Pod's resources is rejected; you must use `--subresource resize`.

---

## 11. Logs, exec, cp, port-forward and test Pods

**logs** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [1.03](../level-1-fundamentals/1.03-pods.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
k logs <pod>
k logs <pod> -c <container>                 # multi-container Pods
k logs <pod> --previous                     # the crashed instance (CrashLoopBackOff)
k logs <pod> -f                             # follow
k logs <pod> --tail=20 --timestamps
k logs <pod> --since=10m
k logs deploy/web                           # one Pod of the Deployment
k logs job/db-migrate
k logs -l app=web --prefix                  # all matching Pods, each line tagged
k logs -l app=frontend --all-containers
k -n kube-system logs -l k8s-app=kube-dns --tail=20      # CoreDNS
k -n kube-system logs -l component=kube-apiserver --tail=20
k logs api -n shop --previous --tail=5 > /tmp/api-crash.log
```

`--previous` is the one people forget: the current container of a crash-looping Pod has barely started, the reason is in the previous one.

**exec** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [1.06](../level-1-fundamentals/1.06-services-and-dns.md)

```bash
k exec <pod> -- nginx -v                         # one command
k exec -it <pod> -- sh                           # interactive shell
k exec -it <pod> -c <container> -- sh
k exec -it deploy/web -- bash
k exec deploy/web -- printenv APP_COLOR
k exec web -- curl -s -o /dev/null -w '%{http_code}\n' http://localhost:80
k -n svc-lab exec client -- cat /etc/resolv.conf
```

Everything after `--` runs inside the container. Distroless images have no shell: use `k debug` instead ([section 12](#12-debugging-with-ephemeral-containers-and-node-debug-pods)).

**cp** — not used in the course labs; see the [kubectl cp reference](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_cp/)

```bash
k cp /tmp/foo <pod>:/tmp/bar                         # local -> Pod
k cp /tmp/foo <pod>:/tmp/bar -c <container>
k cp <ns>/<pod>:/tmp/foo /tmp/bar                    # Pod -> local
```

Copies files through the API server. It needs the `tar` binary inside the container, so it fails on distroless and other minimal images.

**port-forward** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [1.06](../level-1-fundamentals/1.06-services-and-dns.md), [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)

```bash
k port-forward deploy/web 8080:80                    # localhost:8080 -> container port 80
k -n svc-lab port-forward svc/web 8888:80            # via a Service (picks one Pod)
k -n svc-lab port-forward svc/web :80                # random free local port
k port-forward deploy/web 8080:80 > /tmp/pf.log 2>&1 &   # in the background
k port-forward --address=0.0.0.0 deploy/web 8080:80  # reachable from Windows when kubectl runs in WSL (lab only)
```

A tunnel from your machine to one Pod through the API server: good for testing, not a way to expose an app. Format is `LOCAL:REMOTE`.

**Throwaway test Pods** — [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-high-speed-kubectl-command-matrix), [1.06](../level-1-fundamentals/1.06-services-and-dns.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
k run tmp --rm -it --restart=Never --image=busybox:1.37 -- sh
k run tmp --rm -i --restart=Never --image=busybox:1.37 -- wget -qO- -T 3 http://web.svc-lab/hostname
k run tmp --rm -i --restart=Never --image=busybox:1.37 -- nc -zv -w 3 db 5432
k run dnstest --rm -it --restart=Never --image=busybox:1.37 -- nslookup kubernetes.default.svc.cluster.local
k run tmp -n challenge --rm -i --restart=Never --image=nicolaka/netshoot:v0.17 -- curl -sk https://cluster-api.challenge/version
```

`--rm` only works with `-i`; with `--restart=Never` the container's exit code becomes kubectl's. busybox has `wget` and `nc` but **no** `curl`; netshoot has everything but needs a baseline or privileged namespace for some tools.

---

## 12. Debugging with ephemeral containers and node debug Pods

**Ephemeral debug container in a running Pod** — [1.03](../level-1-fundamentals/1.03-pods.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
k debug -it <pod> --image=busybox:1.37 --target=<container>      # share the target's process namespace
k debug -it <pod> --image=nicolaka/netshoot:v0.17                # network tools in the Pod's network namespace
k get pod <pod> -o jsonpath='{.spec.ephemeralContainers[0].name}{"\n"}'
```

An **ephemeral container** joins an existing Pod without restarting it, which is the way into distroless or crashing images. It cannot be removed: it stays in the Pod spec until the Pod is deleted.

**Debug a copy of the Pod** — [1.03](../level-1-fundamentals/1.03-pods.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
k debug <pod> -it --copy-to=<pod>-debug --container=<container> -- sh       # same Pod, different command
k debug <pod> -it --image=busybox:1.37 --share-processes --copy-to=<pod>-debug
k debug <pod> --copy-to=<pod>-debug --set-image=*=busybox:1.37             # swap every image
k debug crashy --copy-to=crashy-debug --container=app --attach=false -- sleep 3600
k delete pod <pod>-debug                                                    # clean up the copy
```

`--copy-to` creates a new, bare Pod you are free to change: useful when the original crashes too fast to exec into.

**Debug a node from kubectl** — [1.03](../level-1-fundamentals/1.03-pods.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [2.15](../level-2-cka/2.15-troubleshooting-labs.md), [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)

```bash
k debug node/worker-1 -it --image=busybox:1.37
# inside the debug Pod: the node's root filesystem is mounted at /host
chroot /host               # now you are "on" the node's filesystem
cat /var/lib/kubelet/config.yaml
exit
# back where kubectl runs: the debug Pod stays behind
k get pods | grep node-debugger
k delete pod <node-debugger-pod>
k debug node/worker-1 -it --profile=sysadmin --image=nicolaka/netshoot:v0.17 -- bash   # privileged, root on the host
```

Runs a Pod on the chosen node with host namespaces and `/host` mounted. The default `general` profile is not privileged; `--profile=sysadmin` is. It needs a working kubelet, so it does not help with a node that is down: ssh in instead.

**Debug profiles under Pod Security** — [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md), [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)

```bash
k debug -n payments pay-svc -it --image=busybox:1.37 --target=app --profile=restricted -- sh
```

In a namespace enforcing `restricted`, the default profile's added capabilities are rejected; `--profile=restricted` (with a non-root-capable image) passes.

---

## 13. Events, metrics and API health

**Events** — [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [1.03](../level-1-fundamentals/1.03-pods.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
k events                                         # current namespace, sorted by time
k events --for pod/crashy                        # one object
k events -n triage --types=Warning
k events -A --watch
k get events -A --field-selector type=Warning --sort-by=.lastTimestamp | tail -20
k get events -n shop --field-selector reason=FailedCreate          # quota and admission rejections
k get events -A --field-selector=reason=FailedScheduling
```

Events explain scheduling failures, image pulls, probe failures and quota rejections. They expire after about an hour, so look early.

**Resource usage: k top** — [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#the-high-speed-kubectl-command-matrix), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)

```bash
k top nodes
k top nodes --sort-by=cpu
k top pods -A --sort-by=cpu
k top pods -A --sort-by=memory | head -6
k top pod <pod> --containers                     # per container
k top pods -n kube-system --sum                  # add a total line
k get --raw /apis/metrics.k8s.io/v1beta1/nodes | head -c 300; echo
```

Needs metrics-server ([section 10](#10-scaling-autoscaling-and-in-place-resize)); otherwise it prints `error: Metrics API not available`. The numbers are recent averages, not limits.

**API server health** — [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)

```bash
k get --raw='/readyz?verbose' | tail -5
k get --raw='/livez?verbose' | tail -3
k get --raw='/readyz/etcd'
k get --raw /version
until k get --raw /readyz >/dev/null 2>&1; do sleep 3; done; echo "API server ready"
k -n kube-system get pods -l component=kube-scheduler
```

The `/readyz` and `/livez` endpoints show which internal checks (etcd, informers, admission) pass. The `until` loop is how you wait for an API server you just restarted.

**Node data through the API** — [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)

```bash
k get --raw "/api/v1/nodes/worker-1/proxy/logs/?query=kubelet&tailLines=50"   # node log query
k get --raw "/api/v1/nodes/worker-1/proxy/configz"                            # the kubelet's running config
```

Node log query is stable since v1.36 but works only when the kubelet sets `enableSystemLogQuery: true` (default `false`); HTML output means it is off. `configz` shows the live kubelet configuration, which is more reliable than the file on disk.

---

## 14. Services, DNS, NetworkPolicy and storage checks

**Does the Service have backends?** — [1.06](../level-1-fundamentals/1.06-services-and-dns.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
k get svc web -o wide                                            # selector and ports
k get endpointslice -l kubernetes.io/service-name=web            # the backends
k get endpointslices -n billing -l kubernetes.io/service-name=billing-svc -o wide
k get pods -l app=web --show-labels                              # does the selector match?
k get svc shop -n store -o jsonpath='{.spec.ports}'; echo        # port vs targetPort
```

No endpoints = selector mismatch or no Ready Pods; endpoints but refused connections = wrong `targetPort`. Use EndpointSlices; `k get endpoints` is deprecated.

**DNS** — [1.06](../level-1-fundamentals/1.06-services-and-dns.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
k run dnstest --rm -it --restart=Never --image=busybox:1.37 -- sh -c 'cat /etc/resolv.conf; nslookup kubernetes.default.svc.cluster.local'
k -n svc-lab exec client -- nslookup web
k -n svc-lab exec client -- dig +short web.svc-lab.svc.cluster.local
k -n kube-system get pods -l k8s-app=kube-dns
k -n kube-system logs -l k8s-app=kube-dns --tail=20
k -n kube-system edit cm coredns
```

Service names are `<svc>.<ns>.svc.cluster.local`. If lookups fail, check the CoreDNS Pods, the `kube-dns` Service's EndpointSlice and any egress NetworkPolicy blocking port 53 (UDP and TCP).

**NetworkPolicy** — [2.12](../level-2-cka/2.12-network-policies.md)

```bash
k get netpol -n shop
k describe netpol allow-api-to-db -n shop                        # how the API server parsed from/to
k exec -n shop api -- curl -sI --max-time 3 http://db | head -1  # nginx-based client
k exec -n jobs batch -- nc -zv -w 3 1.1.1.1 443                  # busybox-based client
k get ns --show-labels                                           # kubernetes.io/metadata.name for namespaceSelector
```

`describe netpol` shows whether two selectors are one peer (AND) or two peers (OR). Always test both the allowed and a denied path, with a timeout.

**Storage** — [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)

```bash
k get sc                                         # (default) marks the default StorageClass
k get pv
k get pvc -n <ns>
k get pvc data -n shop -w
k describe pvc <pvc> -n <ns> | sed -n '/Events:/,$p'   # why is it Pending?
k describe pvc <pvc> | grep -i "used by"
k get pv <pv> -o jsonpath='{.spec.persistentVolumeReclaimPolicy}{"\n"}'
```

A Pending PVC is explained in its Events: no matching PV, no StorageClass, or `WaitForFirstConsumer` waiting for a Pod.

---

## 15. Node maintenance: cordon, drain, taint, labels

**Cordon, drain, uncordon** — [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)

```bash
k cordon worker-2                                                    # no new Pods, existing ones stay
k drain worker-1 --ignore-daemonsets --delete-emptydir-data          # evict everything, cordon included
k drain worker-1 --ignore-daemonsets --delete-emptydir-data --force  # also delete bare Pods (nothing recreates them)
k drain worker-2 --ignore-daemonsets --delete-emptydir-data --timeout=45s   # give up if a PDB blocks
k uncordon worker-1
k get node worker-2 -o jsonpath='{.spec.unschedulable}{"\n"}'
```

Drain respects PodDisruptionBudgets: a drain that hangs is usually a PDB with `ALLOWED DISRUPTIONS 0`. Run drain and uncordon where kubectl works, not on the worker itself.

**Taints** — [2.08](../level-2-cka/2.08-scheduling.md), [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)

```bash
k taint nodes course-worker dedicated=gpu:NoSchedule
k taint nodes course-worker maintenance:NoExecute                    # evicts Pods without a toleration
k taint nodes course-worker dedicated=gpu:NoSchedule-                # remove one taint
k taint nodes course-worker dedicated-                               # remove every taint with this key
k taint nodes controlplane node-role.kubernetes.io/control-plane:NoSchedule-
k get nodes -o custom-columns=NAME:.metadata.name,TAINTS:.spec.taints
```

Effects: `NoSchedule`, `PreferNoSchedule`, `NoExecute`. A trailing `-` removes.

**Node labels for scheduling** — [2.08](../level-2-cka/2.08-scheduling.md), [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)

```bash
k label node course-worker2 disktype=ssd
k label node course-worker2 disktype=nvme --overwrite
k label node course-worker2 disktype-
k label node worker-1 worker-2 node-role.kubernetes.io/worker=     # cosmetic ROLES column
k get nodes -L disktype,topology.kubernetes.io/zone
```

Labels are what `nodeSelector` and node affinity match on.

**Where did my Pods land?** — [2.08](../level-2-cka/2.08-scheduling.md)

```bash
k get pods -l app=checkout -o custom-columns=POD:.metadata.name,NODE:.spec.nodeName
k describe pod <pod> | sed -n '/Events/,$p'       # "0/3 nodes are available: ..." explains Pending
```

The `FailedScheduling` event lists every reason a node was rejected (taints, affinity, resources).

---

## 16. Authentication, RBAC and ServiceAccounts

**Who am I?** — [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)

```bash
k auth whoami
k --context jane@course auth whoami -o jsonpath='{.status.userInfo.groups}{"\n"}'
sudo kubectl --kubeconfig /etc/kubernetes/kubelet.conf auth whoami    # on a node: the kubelet's identity
```

Prints the username and groups the API server sees for your credentials: the quickest check that a new kubeconfig works.

**Roles and ClusterRoles** — [2.03](../level-2-cka/2.03-authentication-rbac.md)

```bash
k create role pod-reader --verb=get,list,watch --resource=pods -n ops
k create role deploy-mgr --verb=get,list,create,update --resource=deployments.apps -n ops $do > role.yaml
k create role log-reader --verb=get --resource=pods,pods/log -n ops
k create role cm-editor --verb=get,update --resource=configmaps --resource-name=app-config -n ops
k create clusterrole node-reader --verb=get,list,watch --resource=nodes
k create clusterrole healthz-reader --verb=get --non-resource-url=/healthz,/livez,/readyz
k create clusterrole monitoring --aggregation-rule="rbac.example.com/aggregate-to-monitoring=true"
```

Write the resource with its API group when it has one (`deployments.apps`); subresources are `resource/subresource` (`pods/log`, `pods/exec`).

**Bindings: all three combinations** — [2.03](../level-2-cka/2.03-authentication-rbac.md)

```bash
k create rolebinding deployer-binding --role=deploy-mgr --serviceaccount=ops:deployer -n ops   # Role + RoleBinding
k create rolebinding jane-edit --clusterrole=edit --user=jane -n dev                           # ClusterRole + RoleBinding
k create rolebinding team-view --clusterrole=view --group=dev-team -n ops
k create clusterrolebinding jane-node-reader --clusterrole=node-reader --user=jane             # ClusterRole + ClusterRoleBinding
```

A RoleBinding grants rights in its own namespace only, even when it points to a ClusterRole. ServiceAccounts are written `<namespace>:<name>`.

**Test permissions with auth can-i** — [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)

```bash
k auth can-i create deployments -n ops
k auth can-i create deployments -n ops --as=system:serviceaccount:ops:deployer
k auth can-i list pods -n ops --as=jane --as-group=dev-team
k auth can-i get pods --subresource=log -n ops
k auth can-i create pods --subresource=exec -n finance --as=system:serviceaccount:finance:audit-bot
k auth can-i get /healthz                                    # non-resource URL
k auth can-i --list -n ops --as=system:serviceaccount:ops:deployer
k auth can-i delete pods -n ops --as=jane -q; echo $?        # quiet: exit code only
k auth can-i '*' '*'                                         # am I cluster-admin?
```

`--as` impersonates a user, `--as=system:serviceaccount:<ns>:<sa>` a ServiceAccount. Answers `yes`/`no`; always test what must be denied as well as what must be allowed.

**Find who has which rights** — [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)

```bash
k get rolebindings,clusterrolebindings -A -o wide | grep -w jane
k get clusterrolebindings -o wide | grep -w cluster-admin
k describe rolebinding deployer-binding -n ops
k get clusterrole view -o jsonpath='{.aggregationRule}{"\n"}'
k get clusterrole ops-monitoring -o jsonpath='{.rules[*].resources}{"\n"}'
```

`-o wide` adds the ROLE, USERS, GROUPS and SERVICEACCOUNTS columns, so one `grep` finds every binding of a subject.

**ServiceAccounts and tokens** — [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)

```bash
k create sa deployer -n ops
k create token deployer -n ops                        # short-lived token, about an hour by default
k create token deployer -n ops --duration=2h
k create token deployer -n ops --audience=vault
TOKEN=$(k create token deployer -n ops --duration=2h)
k patch sa audit-bot -n finance -p '{"automountServiceAccountToken": false}'
```

`create token` issues a bound, expiring token through the TokenRequest API; no long-lived Secret is created.

---

## 17. Certificates and CertificateSigningRequests

**Create a user with a client certificate** — [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)

```bash
openssl genrsa -out jane.key 3072
openssl req -new -key jane.key -out jane.csr -subj "/CN=jane/O=dev-team"   # CN = user, O = group
cat <<EOF | k apply -f -
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: jane
spec:
  request: $(base64 < jane.csr | tr -d '\n')
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages:
  - client auth
EOF
k get csr jane                                          # CONDITION: Pending
```

The heredoc must be unquoted (`<<EOF`) so `$(base64 ...)` is expanded. The `kube-apiserver-client` signer needs the `client auth` usage and never auto-approves.

**Approve, deny, download** — [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)

```bash
k get csr <name> -o jsonpath='{.spec.request}' | base64 -d | openssl req -noout -subject   # check before approving
k certificate approve jane
k certificate deny mallory
k get csr jane -o jsonpath='{.status.certificate}' | base64 -d > jane.crt
openssl x509 -in jane.crt -noout -subject -issuer -enddate
k config set-credentials jane --client-key=jane.key --client-certificate=jane.crt --embed-certs=true
k config set-context jane@course --cluster=kind-course --user=jane
k --context jane@course auth whoami
```

Approved CSRs are garbage-collected after one hour: download the certificate right away. Inspect the requested subject before approving, because an `O=` field grants group membership.

**kubelet serving certificates** — [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)

```bash
k get csr
k certificate approve csr-8k2xq csr-m7v4d csr-t9p2c
```

With `serverTLSBootstrap: true`, each kubelet requests its serving certificate through a CSR (signer `kubernetes.io/kubelet-serving`) that an admin must approve.

---

## 18. Security-related kubectl commands (CKS)

**Pod Security Admission labels** — [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md), [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)

```bash
k label --dry-run=server --overwrite ns core pod-security.kubernetes.io/enforce=restricted   # who would break?
k label --overwrite ns core pod-security.kubernetes.io/enforce=restricted
k label ns team-blue \
  pod-security.kubernetes.io/enforce=baseline \
  pod-security.kubernetes.io/enforce-version=v1.37 \
  pod-security.kubernetes.io/warn=restricted
k get ns --show-labels
```

The server-side dry run lists the existing Pods that would violate the new level before you enforce it. Modes: `enforce`, `audit`, `warn`.

**Secrets: read, decode, re-encrypt** — [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md), [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)

```bash
k get secret db-credentials -o jsonpath='{.data.PASSWORD}' | base64 -d; echo
k get secrets -A -o json | k replace -f -           # rewrite every Secret with the current encryption provider
```

base64 is encoding, not encryption. After enabling encryption at rest, existing Secrets stay in plaintext in etcd until they are rewritten.

**Find risky RBAC and ServiceAccount exposure** — [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md), [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)

```bash
k get clusterrolebindings -o wide | grep -w cluster-admin
k get rolebindings -A -o wide | grep -w ClusterRole/cluster-admin
k auth can-i list secrets -A --as=system:serviceaccount:finance:audit-bot
k auth can-i escalate roles -n rbac-demo --as=system:serviceaccount:rbac-demo:role-maker
k auth can-i impersonate serviceaccounts -n finance --as=system:serviceaccount:finance:audit-bot
k auth can-i get nodes/proxy --as=system:serviceaccount:monitoring:prometheus
```

Wildcards, `escalate`, `bind`, `impersonate`, `nodes/proxy` and `pods/exec` are the verbs and resources attackers look for first.

**Contain a compromised workload** — [3.14](../level-3-cks/3.14-runtime-security-with-falco.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)

```bash
k scale deploy rogue-app --replicas=0 -n prod        # stop it, keep the object for forensics
k cordon "$NODE"                                     # no new Pods on the affected node
```

Scale to zero rather than delete, isolate with a deny-all NetworkPolicy if the Pods must stay, and keep the evidence (`crictl inspect`, audit logs).

---

## 19. etcd: etcdctl and etcdutl

etcd 3.6 removed `etcdctl snapshot status` and `etcdctl snapshot restore`, and kubeadm for Kubernetes v1.37 runs etcd 3.7. Use **etcdctl** only to talk to the running server (`snapshot save`, `get`, `endpoint health`) and **etcdutl** for everything that works on files (`snapshot status`, `snapshot restore`). On the exam, use whichever binary is provided, but expect etcdutl.

**Install matching tools on your own kubeadm node** — [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)

```bash
# on controlplane: kubeadm runs etcd only as a container, so the tools are not on the host
ETCD_VER=$(sudo grep -oP 'image:.*etcd:\K[0-9.]+' /etc/kubernetes/manifests/etcd.yaml)
ARCH=$(dpkg --print-architecture)   # amd64 or arm64
curl -fsSL https://github.com/etcd-io/etcd/releases/download/v${ETCD_VER}/etcd-v${ETCD_VER}-linux-${ARCH}.tar.gz | tar xz -C /tmp
sudo install /tmp/etcd-v${ETCD_VER}-linux-${ARCH}/etcdctl /tmp/etcd-v${ETCD_VER}-linux-${ARCH}/etcdutl /usr/local/bin/
etcdctl version && etcdutl version
```

Installs client tools of the same version as the cluster's etcd. Ubuntu's `etcd-client` package is older and has no etcdutl.

**Find the certificate flags** — [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)

```bash
# on controlplane
sudo grep -E "cert-file|key-file|trusted-ca-file|listen-client-urls" /etc/kubernetes/manifests/etcd.yaml
```

Server `--trusted-ca-file` becomes etcdctl `--cacert`, `--cert-file` becomes `--cert`, `--key-file` becomes `--key`, and a `listen-client-urls` address becomes `--endpoints`. The manifest is root-only, hence `sudo`.

**Back up: snapshot save** — [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)

```bash
# on controlplane
sudo ETCDCTL_API=3 etcdctl snapshot save /tmp/etcd-lab1.db \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key
```

An online, client-side snapshot over mTLS. `ETCDCTL_API=3` is already the default in current etcdctl and harmless to keep.

**Verify the snapshot** — [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md), [2.16](../level-2-cka/2.16-cka-mock-exam.md)

```bash
sudo etcdutl --write-out=table snapshot status /tmp/etcd-lab1.db
```

Shows hash, revision, key count and size. A snapshot you have not verified is not a backup.

**Restore into a new directory and switch etcd to it** — [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md#switching-the-static-pod-to-the-restored-directory)

```bash
# on controlplane
sudo etcdutl snapshot restore /tmp/etcd-lab1.db --data-dir=/var/lib/etcd-lab1    # dir must not exist yet
sudo cp /etc/kubernetes/manifests/etcd.yaml /tmp/etcd.yaml.bak                   # back up OUTSIDE the manifests dir
sudo sed -i 's|path: /var/lib/etcd$|path: /var/lib/etcd-lab1|g' \
  /etc/kubernetes/manifests/etcd.yaml
sudo grep -n 'etcd-lab1' /etc/kubernetes/manifests/etcd.yaml                     # expect only the etcd-data hostPath line
watch crictl ps                                                                  # etcd and kube-apiserver come back
k -n kube-system edit configmap kubeadm-config                                   # set etcd.local.dataDir to the new dir too
```

Never restore over the live `/var/lib/etcd`. Changing only the `etcd-data` hostPath makes the kubelet recreate etcd on the restored data; updating `kubeadm-config` stops the next `kubeadm upgrade` from switching back.

**Health, members and keys** — [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md), [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)

```bash
# on controlplane
ETCD_FLAGS="--endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key"
sudo etcdctl $ETCD_FLAGS endpoint health
sudo etcdctl $ETCD_FLAGS member list -w table
sudo etcdctl $ETCD_FLAGS get /registry/pods/default/sentinel --keys-only
sudo etcdctl $ETCD_FLAGS get /registry/secrets/default/api-token | hexdump -C   # k8s:enc:... = encrypted at rest
```

Kubernetes stores objects under `/registry/<resource>/<namespace>/<name>`. A plaintext Secret shows its values in the hexdump; an encrypted one starts with `k8s:enc:<provider>:v1:`.

**No tools on the host: run them inside the etcd Pod** — [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)

```bash
k -n kube-system exec etcd-controlplane -- etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /var/lib/etcd/no-tools.db
k -n kube-system exec etcd-controlplane -- etcdutl snapshot status /var/lib/etcd/no-tools.db -w table
```

The etcd image ships both tools. Paths are container paths, so write into the data volume and move the file out on the node.

---

## 20. Container runtime: crictl

`crictl` talks to containerd through the CRI socket, so it works when the API server is down. Run it as root on the node.

**List containers, Pods and images** — [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
# on the node, as root
crictl ps                                          # running containers
crictl ps -a                                       # including exited ones (crash evidence)
crictl ps --name kube-apiserver                    # filter by container name (regex)
crictl ps --name 'kube-|etcd'
crictl ps -q --name kube-apiserver                 # IDs only, for scripts
crictl pods
crictl pods --namespace sandbox-lab
crictl images
crictl info | head -20                             # runtime status and config
crictl version
```

The first place to look when control-plane static Pods are restarting or kubectl hangs.

**Logs and details of a container** — [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [2.15](../level-2-cka/2.15-troubleshooting-labs.md)

```bash
crictl logs <container-id>
crictl logs --tail=20 $(crictl ps -a --name kube-apiserver -q | head -1)
crictl inspect <container-id> | grep -E '"(exitCode|reason|logPath)"'
ls /var/log/pods/                                  # the same logs as files
```

When the API server will not start, `crictl ps -a` plus `crictl logs` of the newest exited container shows the exact flag or YAML error.

**Map a container ID to its Pod** — [3.14](../level-3-cks/3.14-runtime-security-with-falco.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)

```bash
crictl inspect a9f4c21e88b1 | grep -E '"io.kubernetes.pod.name"|"io.kubernetes.pod.namespace"'
```

Falco and audit findings name a container ID; these labels give you the Pod and namespace to act on with kubectl.

**Wait for a static Pod to stop or start** — [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#rule-2-never-leave-backups-inside-etckubernetesmanifests)

```bash
watch crictl ps                                    # new CREATED time = restarted
watch -n2 'crictl ps --name "etcd|kube-apiserver"'
while crictl ps -q --name kube-apiserver | grep -q .; do sleep 2; done   # until it is gone
```

After editing a static Pod manifest, watch the container come back instead of guessing.

**Images on the node** — [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
crictl pull nginx:1.30
crictl rmi --prune                                 # remove unused images (frees disk)
```

Tests registry access from the node itself and frees disk space under image-pressure.

**On kind** — [2.01](../level-2-cka/2.01-cluster-architecture.md)

```bash
# on your computer
docker exec course-control-plane crictl ps --name kube-apiserver
docker exec -it course-control-plane bash          # a shell "on" the kind node
```

kind nodes are containers running kubelet, containerd and crictl, so most node commands work through `docker exec`.

---

## 21. kubeadm: install, join, upgrade, certificates

**Initialize and join** — [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)

```bash
# on controlplane
kubeadm config print init-defaults                 # starting point for a config file
kubeadm config validate --config kubeadm-init-config.yaml
kubeadm config images pull --config kubeadm-init-config.yaml
sudo kubeadm init --config kubeadm-init-config.yaml | tee ~/kubeadm-init.log
kubeadm token create --print-join-command          # a fresh join line (tokens expire after 24 h)
kubeadm token list
# on worker-1
sudo kubeadm join <controlplane-ip>:6443 --token <token> --discovery-token-ca-cert-hash sha256:<hash>
```

`init` builds the control plane; `token create --print-join-command` prints a complete, current `kubeadm join` line so you never hand-assemble the hash.

**Read the cluster's kubeadm configuration** — [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)

```bash
k -n kube-system get cm kubeadm-config -o jsonpath='{.data.ClusterConfiguration}' | grep -E 'controlPlaneEndpoint|kubernetesVersion'
```

kubeadm keeps its cluster configuration in this ConfigMap and reuses it on upgrade.

**Reset a node** — [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)

```bash
# on the node to reset
sudo kubeadm reset -f
sudo rm -rf /etc/cni/net.d
```

Undoes `init` or `join` on that node. Drain and delete the Node object first if the cluster keeps running.

**Upgrade the first control plane** — [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)

```bash
# on controlplane: switch the package repo to the next minor (only when crossing a minor)
cat /etc/apt/sources.list.d/kubernetes.list
sudo sed -i 's#/v1.36/#/v1.37/#' /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
sudo apt-cache madison kubeadm | head -3           # pick the newest 1.37.x
sudo apt-mark unhold kubeadm && \
sudo apt-get install -y kubeadm='1.37.3-*' && \
sudo apt-mark hold kubeadm
kubeadm version -o short
sudo kubeadm upgrade plan
sudo kubeadm upgrade apply v1.37.3
k drain controlplane --ignore-daemonsets --delete-emptydir-data
sudo apt-mark unhold kubelet kubectl && \
sudo apt-get install -y kubelet='1.37.3-*' kubectl='1.37.3-*' && \
sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload && sudo systemctl restart kubelet
k uncordon controlplane
```

pkgs.k8s.io has one repository per minor, so the new minor never appears in `madison` until you edit `kubernetes.list`. One minor at a time; `upgrade plan` prints the exact `apply` line to copy.

**Upgrade a worker (or another control plane)** — [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)

```bash
# on controlplane
k drain worker-1 --ignore-daemonsets --delete-emptydir-data
# on worker-1
sudo sed -i 's#/v1.36/#/v1.37/#' /etc/apt/sources.list.d/kubernetes.list
sudo apt-mark unhold kubeadm && \
sudo apt-get update && sudo apt-get install -y kubeadm='1.37.3-*' && \
sudo apt-mark hold kubeadm
sudo kubeadm upgrade node                         # not "upgrade apply"
sudo apt-mark unhold kubelet kubectl && \
sudo apt-get install -y kubelet='1.37.3-*' kubectl='1.37.3-*' && \
sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload && sudo systemctl restart kubelet
# on controlplane
k uncordon worker-1
```

Additional control-plane nodes also use `kubeadm upgrade node`. Watch the prompt: running worker steps on the wrong host is the classic mistake.

**Certificates** — [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md), [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [2.15](../level-2-cka/2.15-troubleshooting-labs.md) (scenario 11)

```bash
# on controlplane (every control-plane node in an HA cluster)
sudo kubeadm certs check-expiration
sudo kubeadm certs renew all                      # or one: sudo kubeadm certs renew apiserver
# restart the control-plane static Pods so every component loads the new files
sudo mkdir -p /root/manifests-parked
sudo sh -c 'mv /etc/kubernetes/manifests/*.yaml /root/manifests-parked/'
while sudo crictl ps -q --name 'kube-apiserver|etcd|kube-scheduler|kube-controller-manager' | grep -q .; do sleep 2; done
sudo sh -c 'mv /root/manifests-parked/*.yaml /etc/kubernetes/manifests/'
# admin.conf now holds a new client certificate; your copy still has the old one
sudo cp /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config
kubectl get nodes
```

kubeadm certificates last one year and are renewed automatically by `kubeadm upgrade`. After a manual renew, restart the static Pods by moving the manifests out and back; `k delete pod` only removes the mirror object and does not restart them. Both `mv` globs run inside `sudo sh -c` because `/etc/kubernetes/manifests` is mode `0700`: with plain `sudo mv .../*.yaml` your own shell expands the `*`, cannot list the directory, and `mv` fails with `cannot stat`. Finally refresh `~/.kube/config`, or `kubectl` keeps presenting the old (in the expiry case, already expired) client certificate.

---

## 22. kubelet and containerd: systemctl, journalctl, config files

**Service state** — [0.01](../level-0-foundations/0.01-linux-command-line.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [2.15](../level-2-cka/2.15-troubleshooting-labs.md)

```bash
# on the node
sudo systemctl status kubelet --no-pager
sudo systemctl is-active kubelet; sudo systemctl is-enabled kubelet
sudo systemctl status containerd --no-pager
sudo systemctl enable --now kubelet               # start now AND on every boot
sudo systemctl daemon-reload && sudo systemctl restart kubelet   # after changing unit files or packages
```

A `NotReady` node usually means a stopped, disabled or crash-looping kubelet. `enable --now` fixes "works until the next reboot".

**Logs** — [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [2.15](../level-2-cka/2.15-troubleshooting-labs.md)

```bash
sudo journalctl -u kubelet -n 80 --no-pager
sudo journalctl -u kubelet --since "10 min ago" --no-pager
sudo journalctl -u kubelet -f
sudo journalctl -u kubelet --no-pager | grep -E ' (E|F)[0-9]{4} ' | tail -20     # errors and fatals only
sudo journalctl -u kubelet -n 30 --no-pager | grep -E 'command failed|failed to run Kubelet'
sudo journalctl -u containerd -n 50 --no-pager
```

The kubelet is a systemd service, so its logs are in the journal. klog lines start with a severity letter: `E` error, `F` fatal.

**Config files to know** — [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)

```bash
# on the node
grep -E 'staticPodPath|containerRuntimeEndpoint' /var/lib/kubelet/config.yaml   # KubeletConfiguration
cat /var/lib/kubelet/kubeadm-flags.env                                           # extra kubelet flags from kubeadm
cat /usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf                    # how systemd starts the kubelet
sudo grep -E 'server:|client-' /etc/kubernetes/kubelet.conf                     # kubelet's kubeconfig: API address, client cert
containerd config dump | grep -E 'SystemdCgroup|disabled_plugins'                # effective containerd config
cp /var/lib/kubelet/config.yaml /root/kubelet-config.yaml.bak                    # back up before editing
```

Broken-kubelet tasks are almost always a typo in one of these files. Back up, fix, then `systemctl restart kubelet`.

**Node resources** — [2.14](../level-2-cka/2.14-troubleshooting-methodology.md), [2.15](../level-2-cka/2.15-troubleshooting-labs.md)

```bash
df -h / /var
df -h /var/lib/kubelet /var/lib/containerd
free -m
k describe node <node> | grep -A8 Conditions       # MemoryPressure, DiskPressure, PIDPressure
```

Disk or memory pressure makes the kubelet evict Pods and taint the node.

---

## 23. openssl for Kubernetes certificates

**Read a certificate** — [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)

```bash
# on controlplane
sudo openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -subject -issuer -dates -ext subjectAltName
sudo openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -enddate
sudo openssl x509 -in /var/lib/kubelet/pki/kubelet-client-current.pem -noout -subject -enddate
sudo openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -text | grep -A2 Validity
```

Subject (CN = user, O = group), issuer, validity dates and SANs: everything you need to debug "x509" errors.

**The certificate a server is really using** — [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)

```bash
echo | openssl s_client -connect 127.0.0.1:6443 2>/dev/null | openssl x509 -noout -serial -enddate
echo | openssl s_client -connect 192.168.56.11:10250 2>/dev/null | openssl x509 -noout -issuer   # kubelet
```

Compares what the running process serves with the file on disk, which proves whether a renewed certificate was loaded.

**Keys and certificate signing requests** — [2.03](../level-2-cka/2.03-authentication-rbac.md), [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md), [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)

```bash
openssl genrsa -out jane.key 3072
openssl req -new -key jane.key -out jane.csr -subj "/CN=jane/O=dev-team"
openssl req -in jane.csr -noout -subject
# self-signed certificate for a lab Ingress/Gateway
openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
  -keyout /tmp/shop-tls.key -out /tmp/shop-tls.crt \
  -subj "/CN=shop.example.com" -addext "subjectAltName=DNS:shop.example.com"
# lab CA, then a server certificate signed by it
openssl req -x509 -newkey rsa:2048 -nodes -days 30 -keyout ca.key -out ca.crt -subj "/CN=Course Lab CA"
openssl req -newkey rsa:2048 -nodes -keyout tls.key -out tls.csr -subj "/CN=secure.example.com"
openssl x509 -req -in tls.csr -CA ca.crt -CAkey ca.key -CAcreateserial -days 30 -out tls.crt -extfile san.ext
```

User certificates for Kubernetes are signed through a CSR object ([section 17](#17-certificates-and-certificatesigningrequests)); self-signed and lab-CA certificates are for Ingress and Gateway TLS labs.

**Check a certificate against its CA and key** — [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)

```bash
openssl verify -CAfile ca.crt tls.crt
diff <(openssl x509 -in tls.crt -noout -pubkey) <(openssl pkey -in tls.key -pubout) && echo "key matches"
openssl s_client -connect 127.0.0.1:8443 -servername secure.example.com -CAfile ca.crt </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

Confirms the chain, the key pair and the certificate an endpoint presents for a given SNI name.

**Certificates stored in Kubernetes** — [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)

```bash
k -n operator-lab get secret demo-tls -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -noout -subject -enddate
k get csr <name> -o jsonpath='{.spec.request}' | base64 -d | openssl req -noout -subject
```

Kubernetes stores PEM data base64-encoded; decode it, then pipe it into openssl.

**Join hash from the cluster CA** — [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)

```bash
# on controlplane
openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt | openssl rsa -pubin -outform der 2>/dev/null | \
  openssl dgst -sha256 -hex | sed 's/^.* //'
```

Computes the `--discovery-token-ca-cert-hash` value by hand; `kubeadm token create --print-join-command` is faster.

---

## 24. Static Pod manifests: safe editing

**Find and edit static Pods** — [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md#rule-2-never-leave-backups-inside-etckubernetesmanifests)

```bash
# on the node, as root (sudo -i)
grep staticPodPath /var/lib/kubelet/config.yaml           # usually /etc/kubernetes/manifests
ls /etc/kubernetes/manifests/
cp /etc/kubernetes/manifests/kube-apiserver.yaml /root/kube-apiserver.yaml.bak   # backup OUTSIDE the directory
vim /etc/kubernetes/manifests/kube-apiserver.yaml
watch crictl ps                                            # wait for the new container
until k get --raw /readyz >/dev/null 2>&1; do sleep 3; done; echo ready
cp /root/kube-apiserver.yaml.bak /etc/kubernetes/manifests/kube-apiserver.yaml   # roll back if it never returns
```

The kubelet runs **every** file in the manifests directory, whatever its extension, so a backup left there can silently replace your edited Pod.

**Generate a new static Pod** — [2.01](../level-2-cka/2.01-cluster-architecture.md)

```bash
k run static-busybox --image=busybox:1.37 --restart=Never --dry-run=client -o yaml -- sleep 1000 > /tmp/static-busybox.yaml
# copy the file into the staticPodPath of the target node; the mirror Pod appears as static-busybox-<node>
```

Static Pods are created by the kubelet from a file, not through the API; their API object is a read-only mirror. Since v1.37 they may not reference Secrets or ConfigMaps.

---

## 25. Replaced and deprecated commands

Older guides, the source PDF and exam dumps still show these. Recognize them, use the right column.

| Old or deprecated | Use instead | Why | Module |
|---|---|---|---|
| `etcdctl snapshot status <file>` | `etcdutl --write-out=table snapshot status <file>` | Removed from etcdctl in etcd 3.6 | [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md) |
| `etcdctl snapshot restore <file> ...` | `etcdutl snapshot restore <file> --data-dir=<new-dir>` | Removed from etcdctl in etcd 3.6 | [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md) |
| `k autoscale ... --cpu-percent=65` | `k autoscale ... --cpu=65%` (and `--memory=80%`) | `--cpu-percent` deprecated since v1.34 | [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md) |
| `k get endpoints <svc>` | `k get endpointslice -l kubernetes.io/service-name=<svc>` | v1 Endpoints deprecated since v1.33 (prints a warning) | [1.06](../level-1-fundamentals/1.06-services-and-dns.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md) |
| `k run ... -f <file>` | `k apply -f <file>` | `kubectl run --filename/-f` deprecated in v1.37 | [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md) |
| `k set image ... --record` | `k annotate deploy/<name> kubernetes.io/change-cause="..." --overwrite` | `--record` is deprecated | [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md) |
| `k run ... --rm --restart=Never -- ...` without `-i` | `k run ... --rm -it --restart=Never -- ...` | `--rm` requires an attached session | [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) |
| `apt.kubernetes.io` repository | `pkgs.k8s.io/core:/stable:/v1.XX/deb/` (one repo per minor) | Legacy repo frozen since 2023-09-13 | [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md) |
| `ingress-nginx` as the default Ingress controller | Gateway API (Envoy Gateway in the labs); Ingress API itself is still GA | ingress-nginx retired and archived in March 2026 | [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md) |
| `container.apparmor.security.beta.kubernetes.io/*` annotation | `securityContext.appArmorProfile` | Annotation deprecated; field since v1.30 | [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md) |
| `trivy k8s --report summary cluster` / `trivy k8s all` | `trivy k8s --report summary` | The positional argument is now an optional kubeconfig context | [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md) |

---

## 26. Where the CKS tool commands live

The CKS tools are not kubectl commands, and several of their docs are not on the exam's allowed list, so learn their syntax in the modules that teach them:

| Tool | What it does | Module |
|---|---|---|
| kube-bench | CIS Benchmark checks for nodes and control plane (pass `--benchmark cis-1.12` explicitly on v1.35+) | [3.01](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md) |
| sha512sum | Verify platform binaries against official checksums | [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md) |
| ss, ufw, systemctl | Shrink the node attack surface | [3.05](../level-3-cks/3.05-host-os-hardening.md) |
| aa-status, apparmor_parser | Load and check AppArmor profiles | [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md) |
| runsc, RuntimeClass | gVisor sandboxed runtime | [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md) |
| istioctl, cilium | Pod-to-pod mTLS and encryption | [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md) |
| kubesec, kube-linter, hadolint | Static analysis of manifests and Dockerfiles | [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md) |
| trivy, syft, cosign | Image scanning, SBOMs, signing and verification | [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md) |
| falco | Runtime threat detection | [3.14](../level-3-cks/3.14-runtime-security-with-falco.md) |
| jq on audit logs | Investigate API activity | [3.15](../level-3-cks/3.15-audit-logging.md) |

---

## Further reading

- [kubectl Quick Reference](https://kubernetes.io/docs/reference/kubectl/quick-reference/)
- [kubectl command reference](https://kubernetes.io/docs/reference/kubectl/generated/)
- [JSONPath Support](https://kubernetes.io/docs/reference/kubectl/jsonpath/)
- [Operating etcd clusters for Kubernetes](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/)
- [Upgrading kubeadm clusters](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/)
- [Certificate Management with kubeadm](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-certs/)
- [Debugging Kubernetes nodes with crictl](https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/)

Back to: [Welcome and course overview](../00-start-here/00-welcome.md) · Exam-day version of the command matrix: [2.16 — CKA mock exam](../level-2-cka/2.16-cka-mock-exam.md) and [4.01 — Exam-day playbook](../level-4-beyond/4.01-exam-day-playbook.md)
