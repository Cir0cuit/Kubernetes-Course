# Appendix B — Glossary

This glossary collects the terms the course defines or uses, from Linux basics in Level 0 to the CKS tools in Level 3.
Each entry gives a short, plain definition and a link to the module that teaches it. When two links are given, the first
is where the term first appears and the second is where it is taught in depth.

How to use it:

- Look a word up when a module uses it before you remember what it means. Then go back to the linked module and read the
  section, because a one-line definition is a reminder, not a lesson.
- Terms are sorted A to Z word by word, ignoring case and punctuation, so "Pod template" comes before
  "PodDisruptionBudget". Command names such as `kubectl` and `etcdctl` are listed under their first letter.
- Version facts (for example "GA since v1.30") match the course's target, Kubernetes v1.37, as of November 2026.
- A module key with every module title is at the end of this page.

Jump to: [0–9](#numbers-and-symbols) · [A](#a) · [B](#b) · [C](#c) · [D](#d) · [E](#e) · [F](#f) · [G](#g) · [H](#h) ·
[I](#i) · [J](#j) · [K](#k) · [L](#l) · [M](#m) · [N](#n) · [O](#o) · [P](#p) · [Q](#q) · [R](#r) · [S](#s) · [T](#t) ·
[U](#u) · [V](#v) · [W](#w) · [X](#x) · [Y](#y) · [Z](#z) · [Module key](#module-key)

## Numbers and symbols

- **`$do` and `$now`**: shell variables you set yourself on each exam host: `export do="--dry-run=client -o yaml"` (generate
  YAML without creating anything) and `export now="--force --grace-period=0"` (delete a Pod immediately). You then type
  `k run web --image=nginx:1.30 $do`. → [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)
- **4C's of cloud native security**: a layered model of Kubernetes security: Cloud, Cluster, Container and Code. Each
  outer layer protects the inner ones, and you cannot make up for a weak outer layer from inside it. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)
- **169.254.169.254**: the link-local address of the cloud metadata service on most clouds. A Pod that can reach it may
  steal the node's cloud credentials, so the CKS teaches you to block it with a NetworkPolicy. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **409 Conflict**: the HTTP status the API server returns when you update an object with an outdated `resourceVersion`
  (someone changed it after you read it). See optimistic concurrency. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)

## A

- **A record / AAAA record**: DNS records that map a name to an IPv4 address (A) or an IPv6 address (AAAA). → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Absolute path / relative path**: an absolute path starts at the root directory (`/etc/kubernetes`); a relative path
  starts from your current directory (`manifests/pod.yaml`). → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Access mode**: how a PersistentVolume can be mounted: `ReadWriteOnce` (RWO, read-write by one node),
  `ReadOnlyMany` (ROX), `ReadWriteMany` (RWX) and `ReadWriteOncePod` (RWOP, one single Pod). A PV can bind a PVC if it
  offers every mode the PVC requests (it may offer more). → [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)
- **Adapter (pattern)**: a helper container in a Pod that converts the app's output into a standard format, for example
  turning a custom status page into Prometheus metrics. → [1.03](../level-1-fundamentals/1.03-pods.md)
- **Add-on**: an optional cluster component that runs as ordinary Pods, such as CoreDNS, a CNI plugin or
  metrics-server. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Admission control**: the API server stage that runs after authentication and authorization. Mutating admission can
  change a request; validating admission can reject it. It runs only on writes (create, update, delete), never on
  reads. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **Admission plugin (admission controller)**: a piece of admission logic compiled into kube-apiserver, such as
  `NamespaceLifecycle`, `LimitRanger`, `PodSecurity` or `NodeRestriction`. Extra ones are switched on with
  `--enable-admission-plugins`. → [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md), [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **Admission webhook**: an HTTPS service the API server calls during admission, registered with a
  `ValidatingWebhookConfiguration` or `MutatingWebhookConfiguration`. OPA Gatekeeper and Kyverno work this way. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md),
  [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **AdmissionConfiguration**: a config file passed to kube-apiserver with `--admission-control-config-file` that
  configures admission plugins, for example cluster-wide Pod Security defaults and exemptions, or the ImagePolicyWebhook
  backend. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md), [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **AES, CBC and GCM**: AES is the standard block cipher; CBC and GCM are two ways of using it. In an
  EncryptionConfiguration, `aescbc` is rated weak by the docs (padding-oracle risk) and `aesgcm` is not recommended
  unless keys rotate automatically. Both still work and appear in exam tasks. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **Aggregated ClusterRole**: a ClusterRole with an `aggregationRule`; the control plane fills its rules automatically
  from every ClusterRole that carries matching labels. The built-in `view`, `edit` and `admin` roles work this way.
  → [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **Aggregation layer**: lets kube-apiserver forward one API group to a separate server registered with an `APIService`
  object. metrics-server provides the Metrics API this way. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **agnhost**: a Kubernetes end-to-end test image with many small network tools (for example `netexec` and
  `serve-hostname`), handy for testing Services and NetworkPolicies. → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Alertmanager**: the Prometheus companion that groups, de-duplicates and routes alerts to chat, email or a pager.
  → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Alias (shell)**: a short name for a longer command, such as `alias k=kubectl`. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)
- **Allocatable**: a node's capacity minus what is reserved for the operating system and the kubelet. The scheduler
  places a Pod only where its requests still fit into allocatable. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **allowedRoutes**: a Gateway listener field that decides which namespaces' routes may attach to it.
  `namespaces.from` defaults to `Same`, so a route in another namespace is ignored until you set `All` or `Selector`.
  → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **allowPrivilegeEscalation**: a `securityContext` field. Set to `false`, it stops a process from gaining more privileges
  than its parent, for example through a setuid binary. Required by the Restricted Pod Security Standard. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **Alpha, beta and stable (GA)**: maturity levels of Kubernetes APIs and features. Alpha is experimental and off by
  default; beta is well tested but may still change; stable, also called GA (generally available), is supported long
  term. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Ambassador (pattern)**: a helper container that acts as a local proxy: the app talks to `localhost`, and the
  ambassador forwards to the right outside server. → [1.03](../level-1-fundamentals/1.03-pods.md)
- **Ambient mode (Istio)**: Istio's sidecar-less mode. A per-node ztunnel handles L4 mTLS, and optional waypoint proxies
  add L7 features. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **Annotation**: key-value metadata on an object for tools and people (build info, tool settings). Unlike labels,
  annotations are never used to select objects. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md)
- **Anonymous authentication**: requests with no credentials become user `system:anonymous`. Turning it off on the
  kubelet is a basic hardening step. On kube-apiserver, `--anonymous-auth=false` also breaks kubeadm's health probes; on
  v1.34+ you limit anonymous access to `/livez`, `/readyz` and `/healthz` with an AuthenticationConfiguration instead.
  → [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **API (Application Programming Interface)**: a defined way for programs to talk to another program. Kubernetes is
  controlled entirely through its REST API. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **API group**: a family of related resources, served under `/apis/<group>/<version>`, for example `apps` or
  `rbac.authorization.k8s.io`. The core group has an empty name and lives at `/api/v1`. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **API object**: one record stored by the API server, such as one Pod or one Service. It describes something you want to
  exist. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **API server**: see kube-apiserver.
- **APIService**: the object that registers an extra API served through the aggregation layer, such as
  `v1beta1.metrics.k8s.io`. → [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **AppArmor**: a Linux Security Module that limits what a program may do (files, network, capabilities) through
  path-based profiles. Profiles run in `enforce` or `complain` mode, are loaded on every node with `apparmor_parser`, and
  are selected in a Pod with `securityContext.appArmorProfile` (the old annotation is deprecated). → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **`apparmor_parser` and `aa-status`**: `apparmor_parser` loads or replaces an AppArmor profile in the kernel;
  `aa-status` lists the loaded profiles and their modes. → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **apt and `apt-mark hold`**: apt is the package manager of Debian and Ubuntu. `apt-mark hold` stops a package from being
  upgraded by accident, which you do for kubeadm, kubelet and kubectl. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **Argo CD**: a GitOps tool that keeps a cluster in sync with manifests stored in Git and shows drift in a web UI.
  → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Argo Rollouts and Flagger**: progressive-delivery controllers that automate canary and blue/green releases using
  metrics. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **ARP (Address Resolution Protocol)**: the protocol that finds the MAC address belonging to an IP address on the local
  network. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Assume breach**: the security mindset of designing as if an attacker is already inside, so each layer limits the
  damage. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)
- **Attack surface**: everything an attacker could reach or abuse: open ports, installed packages, users, API
  permissions. Hardening means making it smaller. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **Attestation**: a signed statement about an artifact (for example its SBOM or build provenance), attached to an image
  with cosign. → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **Audience (token)**: the `aud` claim that says which service a token is meant for. The API server rejects tokens issued
  for another audience. → [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)
- **Audit backend**: where kube-apiserver writes audit events: the log backend (a file, with rotation flags such as
  `--audit-log-maxage`) or the webhook backend (an HTTP endpoint). → [3.15](../level-3-cks/3.15-audit-logging.md)
- **Audit level**: how much an audit rule records: `None`, `Metadata` (who, what, when), `Request` (plus the request
  body) or `RequestResponse` (plus the response body). → [3.15](../level-3-cks/3.15-audit-logging.md)
- **Audit logging**: kube-apiserver's record of every request: who did what, to which object, when and from where.
  → [3.15](../level-3-cks/3.15-audit-logging.md)
- **Audit policy**: the file (`audit.k8s.io/v1` `Policy`) that decides what is logged and at which level. Rules are
  checked top to bottom and the first match wins, so you end with a catch-all rule. → [3.15](../level-3-cks/3.15-audit-logging.md)
- **Audit stage**: the point in a request's life when an event is written: `RequestReceived`, `ResponseStarted` (long
  requests only), `ResponseComplete` or `Panic`. Omitting `RequestReceived` gives one event per request. → [3.15](../level-3-cks/3.15-audit-logging.md)
- **Authentication (authn)**: proving who you are to the API server, with a client certificate, a bearer token, an OIDC
  token or another method. Kubernetes has no user objects; users exist only in credentials. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **AuthenticationConfiguration**: the structured authentication file passed with `--authentication-config`. It
  configures JWT (OIDC) issuers and anonymous-access rules. → [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **Authorization (authz)**: deciding whether an authenticated identity may perform a verb on a resource. kubeadm clusters
  run `--authorization-mode=Node,RBAC`. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **AuthorizationPolicy (Istio)**: an Istio object that allows or denies requests between workloads based on their mTLS
  identity, path or method. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **Auto mTLS (Istio)**: Istio's default behavior in which a client sidecar uses mTLS whenever the destination also
  has a sidecar, so meshed-to-meshed traffic is encrypted even before you set STRICT mode. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **Autocompletion**: shell completion for kubectl (`source <(kubectl completion bash)`), so Tab fills in commands, flags
  and object names. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)
- **automountServiceAccountToken**: a field on a ServiceAccount or Pod. Set to `false`, it stops the token from being
  mounted into Pods that never call the API. → [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)
- **Autoscaling**: changing capacity automatically: more Pods (HPA), bigger Pods (VPA) or more nodes (Cluster Autoscaler,
  Karpenter). → [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **AWK**: a text-processing tool that splits lines into fields, for example `awk '{print $1}'`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)

## B

- **Backoff (exponential back-off)**: the growing wait between retries. The kubelet waits longer after each crash before
  restarting a container (shown as `CrashLoopBackOff`), and image pulls back off the same way. → [1.03](../level-1-fundamentals/1.03-pods.md)
- **backoffLimit**: the number of retries a Job allows before it is marked failed. → [1.09](../level-1-fundamentals/1.09-workload-types.md)
- **Bare Pod**: a Pod that no controller manages. If it is deleted or its node dies, nothing recreates it. → [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **Base image**: the image named in a Dockerfile's `FROM` line, which your image is built on top of. Smaller base images
  mean fewer packages and fewer vulnerabilities. → [0.03](../level-0-foundations/0.03-containers.md), [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Base (Kustomize)**: the directory of shared manifests that overlays build on. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **base64**: an encoding that turns any bytes into plain text. Secrets store values as base64, which is encoding, not
  encryption: anyone can decode it. → [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md), [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **Baseline (Pod Security Standard)**: the middle Pod Security level. It blocks known privilege escalations (privileged
  containers, host namespaces, hostPath and others) without requiring app changes. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **bash**: the most common Linux shell, and the one used throughout the course. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Bastion host**: a single hardened machine that admins SSH into first, so nodes do not need to accept SSH from the
  internet. → [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **Bearer token**: a token sent in the `Authorization: Bearer <token>` HTTP header. Whoever holds it is treated as its
  owner, so it must be protected like a password. → [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **Behavioral analytics**: detecting attacks by watching what workloads do at runtime (processes, files, network) and
  flagging unusual behavior. Falco is the CKS tool for it. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **BestEffort**: the lowest QoS class, for Pods with no requests or limits at all. They are evicted first under node
  pressure. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **BGP (Border Gateway Protocol)**: the routing protocol that routers use to tell each other which networks they can
  reach. Calico uses it (TCP 179) to share Pod routes between nodes. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **`bind` and `escalate` verbs**: RBAC verbs on Roles and ClusterRoles. `bind` lets you create bindings to a role you do
  not hold yourself; `escalate` lets you edit a role to add permissions you do not hold. Both are privilege-escalation
  paths. → [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)
- **Bind mount**: mounting a directory from the host into a container. It ties the container to that one host's files.
  → [0.03](../level-0-foundations/0.03-containers.md)
- **Binding (scheduler)**: the last scheduling step, in which the scheduler writes the chosen node name into the Pod.
  → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.08](../level-2-cka/2.08-scheduling.md)
- **Block scalar**: a YAML multi-line string written with `|` (keep line breaks) or `>` (fold lines into one). → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **Blue/green deployment**: running the old (blue) and new (green) versions side by side and switching all traffic at
  once, usually by changing a Service selector. → [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md)
- **bom**: the Kubernetes project's SBOM generator (`kubernetes-sigs/bom`). It writes SPDX only and releases slowly, so
  the course uses Syft or Trivy first. → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **Bootstrap token**: a short-lived token that lets a new node authenticate to the API server once, to join the cluster
  (`kubeadm join --token ...`). → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **Borg**: Google's internal cluster manager, which inspired Kubernetes. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **BPF Type Format (BTF)**: a description of the kernel's internal data structures, published at
  `/sys/kernel/btf/vmlinux`. Falco's default `modern_ebpf` driver needs it. → [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **Bridge network**: Docker's default container network: a virtual switch on the host that connects containers.
  → [0.03](../level-0-foundations/0.03-containers.md)
- **Build context**: the directory you send to `docker build`; only files inside it can be copied into the image.
  → [0.03](../level-0-foundations/0.03-containers.md)
- **BuildKit secret mount**: a Dockerfile feature (`RUN --mount=type=secret`) that gives a build step a secret without
  storing it in any image layer. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Burstable**: the middle QoS class, for Pods where at least one container has a request or limit, but which do not meet
  the Guaranteed rules. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **BusyBox**: a tiny image with many basic Unix tools in one binary. It has no `curl`; use `wget -qO-` and `nc -zv`.
  → [0.03](../level-0-foundations/0.03-containers.md)

## C

- **CA (certificate authority)**: an entity that signs certificates. Clients trust a certificate if it chains up to a CA
  they trust. A kubeadm cluster runs its own private CAs. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **Calico**: a popular CNI plugin that enforces NetworkPolicy and can route Pod traffic with BGP or VXLAN. It is the
  course's CNI on the kubeadm VMs. → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Canary release**: sending a small share of traffic (for example 20%) to a new version, checking it, then increasing
  the share. Gateway API does this with weighted `backendRefs`. → [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Capabilities (Linux)**: root's powers split into about 40 separate privileges, such as `CAP_NET_ADMIN` or
  `CAP_SYS_ADMIN`. Containers should drop them all and add back only what they need. → [0.03](../level-0-foundations/0.03-containers.md), [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **CARE program**: a Linux Foundation rule (since mid-2026) under which passing or renewing the CKS also renews a CKA you
  hold. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)
- **CEL (Common Expression Language)**: a small, safe expression language used inside Kubernetes for validation rules in
  CRDs, ValidatingAdmissionPolicy, MutatingAdmissionPolicy and Kyverno policies. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md), [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **cert-manager**: an add-on that requests and renews TLS certificates automatically. Its objects are `Issuer`,
  `ClusterIssuer`, `Certificate` and `CertificateRequest`. → [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)
- **Certificate chain**: the path from a server or client certificate up through intermediate CAs to a trusted root CA.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Certificate (X.509)**: a signed document that binds a public key to an identity (subject, SANs) for a validity period.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **CertificateSigningRequest (CSR)**: the Kubernetes object you use to have the cluster CA sign a certificate, for
  example a new user's client certificate. An admin approves it with `kubectl certificate approve`. → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **Certified Kubernetes Software Conformance**: the CNCF program that certifies a distribution or managed service passes
  the official conformance tests, so the same manifests work on it. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **cgroup (control group)**: a Linux kernel feature that limits and accounts CPU, memory and other resources for a group
  of processes. Requests and limits become cgroup settings. → [0.03](../level-0-foundations/0.03-containers.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **cgroup driver**: how the kubelet and container runtime talk to cgroups. With systemd distributions you use the
  systemd driver (`SystemdCgroup = true` in containerd). → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **cgroup v1 / cgroup v2**: the two versions of cgroups. Kubernetes requires v2 by default since v1.35; the kubelet
  refuses to start on v1. → [0.03](../level-0-foundations/0.03-containers.md), [0.05](../level-0-foundations/0.05-lab-setup.md)
- **Chainguard Containers and Wolfi**: minimal, frequently rebuilt images (`cgr.dev/chainguard/...`) built on Wolfi, a
  Linux "undistro" made for containers. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Channel (Gateway API)**: the two Gateway API CRD bundles: `standard` (stable resources) and `experimental` (adds
  features still being tested). → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Chart (Helm)**: a package of templated Kubernetes manifests plus default values. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **Checksum**: a fingerprint of a file (for example SHA-512). Comparing it with the published value proves the download
  was not changed. You verify Kubernetes binaries with `sha512sum`. → [0.05](../level-0-foundations/0.05-lab-setup.md), [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)
- **chmod and permissions**: Linux file permissions give read (r), write (w) and execute (x) rights to the owner, the group
  and others; `chmod` changes them (for example `chmod 600 key.pem`). → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **CI pipeline / CI/CD**: continuous integration and continuous delivery: automated steps that build, test, scan and
  deploy code on every change. → [0.03](../level-0-foundations/0.03-containers.md), [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **CIDR**: notation for an IP range: an address plus a prefix length, such as `10.244.0.0/16`. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Cilium**: an eBPF-based CNI plugin that enforces NetworkPolicy and offers WireGuard or IPsec encryption between nodes.
  → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md), [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **CIS Kubernetes Benchmark**: a list of hardening recommendations for Kubernetes from the Center for Internet Security
  (CIS), checked automatically by kube-bench. → [3.01](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md)
- **CKA, CKAD, CKS, CKNE**: Linux Foundation performance-based exams: Certified Kubernetes Administrator, Application
  Developer, Security Specialist and Network Engineer. CKS requires a passed CKA. → [00](../00-start-here/00-welcome.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Client certificate**: a certificate a client presents to prove its identity. For the API server, the CN becomes the
  username and each O becomes a group. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **cloud-controller-manager**: the control-plane component that runs cloud-specific loops: node lifecycle, routes and
  LoadBalancer Services. Clusters on bare metal or kind usually have none. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **cloud-init**: the tool that configures a new VM on first boot (users, SSH keys, packages) from a config file. → [0.05](../level-0-foundations/0.05-lab-setup.md)
- **cloud-provider-kind**: a kind sub-project (described by its authors as alpha) that gives LoadBalancer Services a real
  IP on a kind cluster. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **Cluster**: a set of machines (nodes) run together by one Kubernetes control plane. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Cluster API**: a Kubernetes project that creates and upgrades whole clusters from Kubernetes objects. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Cluster Autoscaler**: a component that adds nodes when Pods cannot be scheduled and removes nodes that sit empty.
  → [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **Cluster domain**: the DNS suffix of cluster names, `cluster.local` by default. A Service gets
  `<service>.<namespace>.svc.cluster.local`. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **Cluster-scoped / namespaced**: namespaced objects (Pods, Services) live inside a namespace; cluster-scoped objects
  (Nodes, PersistentVolumes, ClusterRoles) do not. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md)
- **ClusterIP**: the default Service type, a stable virtual IP reachable only inside the cluster. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **ClusterNetworkPolicy**: a cluster-scoped policy for administrators with explicit allow, deny and pass actions, from
  the SIG Network network-policy-api project (beta, not built in). → [2.12](../level-2-cka/2.12-network-policies.md)
- **ClusterRole / ClusterRoleBinding**: a ClusterRole is a set of permissions that can cover cluster-scoped resources or
  all namespaces. A ClusterRoleBinding grants it cluster-wide; a RoleBinding can grant it in one namespace only.
  → [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **CN and O**: the Common Name and Organization fields of a certificate's subject. Kubernetes reads CN as the username and
  O as group names. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **CNAME record**: a DNS record that makes one name an alias of another. ExternalName Services return one. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md),
  [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **CNCF (Cloud Native Computing Foundation)**: the Linux Foundation body that hosts Kubernetes and many related
  projects, ranked by maturity as Sandbox, Incubating or Graduated. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **CNCF Landscape**: CNCF's interactive map of cloud native projects and products. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **CNI (Container Network Interface) and CNI plugin**: the standard for giving Pods network interfaces and IP
  addresses, and the plugin (Calico, Cilium, Flannel, kindnet) that implements it. Without a CNI plugin, nodes stay
  `NotReady`. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Command substitution**: running a command inside another with `$(...)`, for example `kill $(pgrep nginx)`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Complain mode**: an AppArmor mode that logs what a profile would block but allows it. Useful for building a profile.
  → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **Completed**: the status shown for a Pod whose containers all exited with code 0, as Job Pods do. It is not a
  failure. → [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **Conditions (Pod)**: checkpoints with a `True`/`False` status that the kubelet manages, such as `PodScheduled`,
  `Initialized`, `ContainersReady` and `Ready`. → [1.03](../level-1-fundamentals/1.03-pods.md)
- **ConfigMap**: an object that stores non-secret configuration as key-value pairs, consumed by Pods as environment
  variables or files. → [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md)
- **configMapGenerator**: a Kustomize feature that builds a ConfigMap from files or literals and adds a content hash to
  its name, so Pods restart when the content changes. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **Connection refused vs timed out**: "refused" means the host answered but nothing listens on that port; "timed out"
  means no answer came back at all, often a firewall, a NetworkPolicy or a wrong IP. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **conntrack (connection tracking)**: the kernel table that remembers each connection, so NAT and firewall decisions
  apply to all its packets. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **ConstraintTemplate and constraint (Gatekeeper)**: a ConstraintTemplate defines a reusable rule written in Rego; a
  constraint applies it to chosen resources with parameters. → [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **Container**: a normal Linux process isolated with namespaces and limited with cgroups, running from an image's
  filesystem. It shares the host's kernel. → [0.03](../level-0-foundations/0.03-containers.md)
- **Container engine**: the user-facing tool that builds and runs containers, such as Docker or Podman. → [0.03](../level-0-foundations/0.03-containers.md)
- **Container-optimized OS**: a minimal, often immutable node operating system built only to run containers, such as
  Bottlerocket, Flatcar Container Linux, Talos Linux, Fedora CoreOS or Google's Container-Optimized OS. → [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **Container plugin (Falco)**: the Falco plugin that asks the container runtime for metadata, so alerts include
  container, image, Pod and namespace names. → [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **Container runtime**: the software on each node that pulls images and runs containers. High-level runtimes
  (containerd, CRI-O) manage images and containers; low-level runtimes (runc) create the actual process. → [0.03](../level-0-foundations/0.03-containers.md),
  [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **Container Runtime Interface (CRI)**: the gRPC API the kubelet uses to talk to the container runtime
  (RuntimeService and ImageService). → [0.03](../level-0-foundations/0.03-containers.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **Container Storage Interface (CSI)**: the standard API storage vendors implement as a CSI driver so Kubernetes can
  provision, attach and mount their volumes. → [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)
- **containerd**: the high-level container runtime used by kubeadm clusters and kind. The course uses containerd 2.x
  with config version 3. → [0.03](../level-0-foundations/0.03-containers.md), [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **Context (kubeconfig)**: a named combination of cluster, user and default namespace. `kubectl config use-context`
  switches between them. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **Control loop**: a loop that compares desired state with actual state and acts to close the gap, again and again.
  → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Control plane**: the components that run the cluster: kube-apiserver, etcd, kube-scheduler, kube-controller-manager
  and, on clouds, cloud-controller-manager. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **Controller**: a program that watches objects and runs a control loop for them, for example the ReplicaSet controller
  keeping the right number of Pods. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Copy-on-write**: how image layers are shared: a container reads files from read-only layers and gets a private copy
  only when it changes a file. → [0.03](../level-0-foundations/0.03-containers.md)
- **cordon / uncordon**: `kubectl cordon` marks a node unschedulable so no new Pods land on it; `uncordon` allows
  scheduling again. → [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)
- **CoreDNS**: the cluster DNS server. It answers names such as `web.shop.svc.cluster.local` and is configured by the
  `coredns` ConfigMap (the Corefile). → [1.06](../level-1-fundamentals/1.06-services-and-dns.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Corefile**: CoreDNS's configuration file format, stored in the `coredns` ConfigMap in `kube-system`. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **cosign**: the Sigstore tool that signs and verifies container images and other artifacts, with a key pair or keyless
  (short-lived certificates). The course uses cosign v3. → [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md), [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **CPU throttling**: what happens when a container hits its CPU limit: it is slowed down, not killed. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md), [2.08](../level-2-cka/2.08-scheduling.md)
- **CrashLoopBackOff**: a Pod status meaning a container keeps exiting and the kubelet is waiting, with growing delays,
  before restarting it again. → [1.03](../level-1-fundamentals/1.03-pods.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **CreateContainerConfigError**: a Pod status meaning the kubelet cannot build the container's configuration, often
  because a referenced ConfigMap, Secret or key does not exist. → [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **CRI-O**: a high-level container runtime built only for Kubernetes, an alternative to containerd. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **crictl**: a CLI that talks to the container runtime through the CRI. You use it on a node when kubectl is not
  available or the API server is down. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **CronJob**: an object that creates a Job on a schedule written in cron syntax. → [1.09](../level-1-fundamentals/1.09-workload-types.md)
- **Crossplane**: a project that manages cloud resources (databases, buckets) as Kubernetes objects. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **CRUD**: Create, Read, Update, Delete, the four basic operations of an API. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **CSI driver**: the storage vendor's implementation of CSI, usually a controller plugin (Deployment) plus a node plugin
  (DaemonSet). → [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)
- **`curl`**: a command-line HTTP client used to test web servers and APIs. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Custom resource (CR)**: an object of a type added by a CustomResourceDefinition, such as a cert-manager
  `Certificate`. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **CustomResourceDefinition (CRD)**: an object that adds a new resource type to the API, with its own schema. Deleting a
  CRD deletes every custom resource of that type. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **CVE (Common Vulnerabilities and Exposures)**: the public ID for a known security flaw, such as CVE-2024-21626.
  Scanners like Trivy report CVEs per package. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **CycloneDX**: an SBOM format from OWASP, supported by Trivy and Syft. → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)

## D

- **Daemon**: a background process with no terminal, usually started by systemd, such as `sshd` or the kubelet. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **DaemonSet**: a workload that runs one copy of a Pod on every eligible node, used for log collectors, CNI agents and
  kube-proxy. → [1.09](../level-1-fundamentals/1.09-workload-types.md)
- **Data plane**: the part of a system that carries the actual traffic (for example the Envoy proxies), as opposed to the
  control plane that configures it. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Declarative / imperative**: imperative means giving commands step by step (`kubectl create`, `kubectl scale`);
  declarative means writing the desired end state in files and letting Kubernetes reach it (`kubectl apply -f`).
  → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **Declarative object configuration**: managing objects by applying files (`kubectl apply -f dir/`), the usual way in
  production and with Git. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **Default-deny policy**: a NetworkPolicy that selects all Pods (`podSelector: {}`) and allows nothing for ingress,
  egress or both. You then open only the traffic you need. → [2.12](../level-2-cka/2.12-network-policies.md)
- **Default gateway**: the router a machine sends packets to when no more specific route matches. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Default StorageClass**: the StorageClass used by PVCs that name none, marked with the
  `storageclass.kubernetes.io/is-default-class` annotation. On kind it is `standard` (local-path). → [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)
- **Defense in depth**: using several independent security layers, so one failure does not expose everything. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)
- **Deployment**: the workload for stateless apps. It manages ReplicaSets to keep a number of identical Pods running and
  to roll out new versions. → [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md)
- **Deprecated**: still works but is scheduled for removal; plan to move away from it. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Desired state / actual state**: what you asked for (`spec`) and what is really running (`status`). Controllers work to
  make actual match desired. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **DestinationRule (Istio)**: an Istio object that sets client-side traffic rules for a destination, including the TLS
  mode used to call it. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **`dig` and `nslookup`**: command-line tools that query DNS servers. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Digest**: the SHA-256 hash of an image manifest (`nginx@sha256:...`). Unlike a tag, a digest always points to exactly
  the same image. → [0.03](../level-0-foundations/0.03-containers.md), [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Disruption (voluntary / involuntary)**: a Pod going away. Voluntary disruptions are planned (drain, upgrade, eviction)
  and respect PodDisruptionBudgets; involuntary ones (hardware failure, kernel panic) do not. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)
- **Distribution (Kubernetes)**: a packaged Kubernetes product, such as k3s, RKE2, OpenShift or Talos. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Distroless**: images that contain only the app and its runtime libraries, with no shell or package manager, such as
  `gcr.io/distroless/static-debian13:nonroot` (UID 65532). → [0.03](../level-0-foundations/0.03-containers.md), [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **DNAT (destination NAT)**: rewriting a packet's destination address. kube-proxy uses it to send Service traffic to a
  real Pod IP. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **DNS (Domain Name System)**: the system that turns names into IP addresses. It uses UDP (and TCP) port 53. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **DNS tunneling**: hiding data inside DNS queries to sneak it out of a network. It is why egress rules that allow DNS
  should allow it only to CoreDNS. → [2.12](../level-2-cka/2.12-network-policies.md)
- **dnsPolicy**: the Pod field that chooses which DNS settings a Pod gets; the default `ClusterFirst` uses CoreDNS.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Docker**: the best-known container engine. It builds and runs containers on your computer; Kubernetes nodes run
  containerd instead. → [0.03](../level-0-foundations/0.03-containers.md)
- **Docker Compose**: a tool that runs a multi-container app on one machine from a YAML file. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [1.11](../level-1-fundamentals/1.11-project-deploy-a-real-app.md)
- **Docker Desktop / Docker Engine**: Docker Desktop is the desktop app for Windows and macOS; Docker Engine is the plain
  Linux daemon, which you can also run inside WSL2. → [0.05](../level-0-foundations/0.05-lab-setup.md)
- **Docker Hardened Images (DHI)**: minimal Debian- and Alpine-based images from Docker, free under Apache 2.0 since
  December 2025. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Dockerfile**: the text recipe for building an image: a base image (`FROM`), steps (`RUN`, `COPY`) and the default
  command (`ENTRYPOINT`, `CMD`). → [0.03](../level-0-foundations/0.03-containers.md)
- **dockershim**: the old adapter that let the kubelet use Docker. It was removed in Kubernetes 1.24. → [0.03](../level-0-foundations/0.03-containers.md)
- **Downward API**: a way to give a container facts about its own Pod (name, namespace, labels, resource limits) as
  environment variables or files. → [1.03](../level-1-fundamentals/1.03-pods.md)
- **drain**: `kubectl drain` cordons a node and evicts its Pods (respecting PodDisruptionBudgets) before maintenance.
  → [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)
- **Drift**: a difference between what should be and what is. Configuration drift means the live cluster differs from
  your files; runtime drift (Falco) means a running container's files no longer match its image. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **Driver (Falco)**: how Falco reads syscalls from the kernel: `modern_ebpf` (the default, built into the binary) or
  `kmod` (a kernel module). The legacy `ebpf` probe was removed in Falco 0.44. → [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **Drop-in (systemd)**: an extra `.conf` file in a `<unit>.d/` directory that overrides part of a unit file without
  editing it. The kubelet's kubeadm settings live in one. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **Dry run**: running a command without saving the result. `--dry-run=client -o yaml` prints a manifest you can edit;
  `--dry-run=server` also runs the server's validation and admission. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **Dual-stack**: giving Pods and Services both IPv4 and IPv6 addresses. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Dynamic provisioning**: creating a PersistentVolume automatically when a PVC asks for a StorageClass. → [1.08](../level-1-fundamentals/1.08-storage-basics.md),
  [2.13](../level-2-cka/2.13-storage.md)

## E

- **East-west / north-south traffic**: east-west is traffic between workloads inside the cluster; north-south enters or
  leaves the cluster. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **eBPF**: a Linux kernel feature that runs small, verified programs inside the kernel. Cilium uses it for networking and
  Falco for syscall capture. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md), [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **Edge-triggered / level-triggered**: an edge-triggered system reacts to single events; a level-triggered one reacts to
  the current state. Kubernetes controllers are level-triggered, so they catch up after missing events. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Egress / ingress (NetworkPolicy)**: egress is traffic leaving a Pod; ingress is traffic arriving at it. A policy
  lists them in `policyTypes`. Do not confuse this ingress with the Ingress object. → [2.12](../level-2-cka/2.12-network-policies.md)
- **EKS, GKE, AKS**: the managed Kubernetes services of AWS (Elastic Kubernetes Service), Google Cloud (Google Kubernetes
  Engine) and Azure (Azure Kubernetes Service). → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **emptyDir**: a volume that starts empty when a Pod starts and is deleted with the Pod. Containers in the Pod can share
  it; `medium: Memory` puts it in RAM (tmpfs). → [1.08](../level-1-fundamentals/1.08-storage-basics.md)
- **Encryption at rest**: encrypting data where it is stored. For Kubernetes it means Secrets are encrypted before
  kube-apiserver writes them to etcd. → [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md), [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **EncryptionConfiguration**: the kube-apiserver file (`--encryption-provider-config`) that lists which resources to
  encrypt and with which providers. The first provider encrypts new writes; all are tried for reads. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **Endpoint**: one backend address (Pod IP and port) behind a Service. A Service with no ready endpoints answers
  nothing. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **EndpointSlice**: the object that lists a Service's ready and not-ready backend IPs and ports. Find them with
  `kubectl get endpointslice -l kubernetes.io/service-name=<svc>`; the older Endpoints API is deprecated. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md),
  [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **endPort**: a NetworkPolicy field that opens a range of ports (`port` to `endPort`) instead of one. → [2.12](../level-2-cka/2.12-network-policies.md)
- **Envelope encryption**: encrypting data with a data encryption key (DEK) and then encrypting that DEK with a key
  encryption key (KEK) kept in an external KMS. KMS v2 works this way. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **Environment variable**: a named value a process inherits from its parent, such as `PATH` or `KUBECONFIG`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Envoy**: a high-performance layer-7 proxy used by Envoy Gateway and Istio. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md), [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **Envoy Gateway**: a Gateway API implementation built on Envoy; the course's lab implementation. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Ephemeral container**: a temporary container added to a running Pod with `kubectl debug`, usually to bring debugging
  tools into a distroless Pod. → [1.03](../level-1-fundamentals/1.03-pods.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **Ephemeral port**: the random high port a client uses for its side of a connection. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Ephemeral storage**: a node's local disk space used by containers' writable layers, logs and emptyDir volumes. It can
  have requests and limits too. → [1.08](../level-1-fundamentals/1.08-storage-basics.md)
- **etcd**: the distributed key-value store that holds all cluster state. Only kube-apiserver talks to it, on port 2379
  (members talk to each other on 2380). → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)
- **etcdctl / etcdutl**: etcd's tools. Use `etcdctl snapshot save` to take a backup, and `etcdutl snapshot status` and
  `etcdutl snapshot restore` for the rest (those etcdctl subcommands were removed in etcd 3.6). → [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)
- **Event**: a short-lived API object that records something that happened, such as a failed image pull or a scheduling
  failure. Read them with `kubectl describe` or `kubectl events`. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **Eviction**: removing a Pod from a node. The kubelet evicts Pods under node pressure (memory, disk, PIDs); drain uses
  the Eviction API. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **Eviction API**: the polite way to delete a Pod: it checks PodDisruptionBudgets first and refuses if the eviction would
  break one. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)
- **Eviction thresholds (hard)**: kubelet settings (`evictionHard`) such as `memory.available<100Mi` that trigger
  immediate eviction when crossed. If you set one, the others are not inherited, so always set the full list. → [2.14](../level-2-cka/2.14-troubleshooting-methodology.md),
  [2.15](../level-2-cka/2.15-troubleshooting-labs.md)
- **Exam Survival Protocol**: the source guide's name for its exam shell setup and per-task routine. The course updates
  it: today each task starts with `ssh` to the task's host, then any `kubectl config use-context` the task shows.
  → [0.05](../level-0-foundations/0.05-lab-setup.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)
- **Exec form / shell form**: two ways to write `CMD` and `ENTRYPOINT`. Exec form (`["nginx", "-g", "daemon off;"]`) runs
  the program directly so it receives signals; shell form runs it through `/bin/sh -c`. → [0.03](../level-0-foundations/0.03-containers.md)
- **Exemptions (Pod Security Admission)**: usernames, RuntimeClasses or namespaces that Pod Security Admission skips, set
  in an AdmissionConfiguration. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **Exit code**: the number a process returns when it ends: 0 means success, anything else is an error. 137 means killed
  by SIGKILL (often OOMKilled); 143 means stopped by SIGTERM. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **External etcd / stacked etcd**: stacked etcd runs on the control-plane nodes themselves (the kubeadm default);
  external etcd runs on separate machines. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **External Secrets Operator (ESO)**: an operator that copies secrets from an external store (Vault, cloud secret
  managers) into Kubernetes Secrets. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **ExternalName**: a Service type that returns a DNS CNAME to an outside name instead of proxying traffic. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md)

## F

- **Falco**: a CNCF runtime security tool that watches syscalls and raises alerts when they match rules, such as a shell
  in a container or a read of `/etc/shadow`. → [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **Falco rule, macro and list**: a rule has `rule`, `desc`, `condition`, `output` and `priority`; a macro is a reusable
  piece of condition; a list is a named set of values. Local rules go in `/etc/falco/falco_rules.local.yaml` or
  `/etc/falco/rules.d/`. → [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **falcosidekick**: an optional program that forwards Falco alerts to chat tools, SIEMs and webhooks. → [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **Feature gate**: a named on/off switch for an alpha or beta Kubernetes feature, set with `--feature-gates` on a
  component. → [1.03](../level-1-fundamentals/1.03-pods.md)
- **Field selector**: a filter on object fields such as `status.phase=Running` or `spec.nodeName=worker-1`
  (`kubectl get pods --field-selector ...`). Only some fields are supported. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md)
- **Filesystem Hierarchy Standard (FHS)**: the standard Linux directory layout: `/etc` for configuration, `/var/log` for
  logs, `/proc` for process information, and so on. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Filter and score (scheduler)**: the scheduler first filters out nodes that cannot run the Pod, then scores the rest
  and picks the highest. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.08](../level-2-cka/2.08-scheduling.md)
- **Finalizer**: a marker on an object that says "do not delete me until something has cleaned up". An object with a
  finalizer that nothing clears stays in `Terminating`. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md)
- **FinOps, OpenCost and Kubecost**: FinOps is the practice of managing cloud cost; OpenCost and Kubecost show what each
  namespace or workload costs. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Flannel**: a simple CNI plugin that gives Pods connectivity but does not enforce NetworkPolicy. → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Flapping**: scaling up and down too often. HPA's `behavior` settings and stabilization windows prevent it. → [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **Fluent Bit**: a lightweight log collector, often run as a DaemonSet to ship container logs. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Flux**: a GitOps toolkit that applies manifests from Git to a cluster continuously. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Force deletion**: `kubectl delete pod --force --grace-period=0` removes the Pod from the API immediately without
  waiting for the kubelet to confirm. Use it with care. → [1.03](../level-1-fundamentals/1.03-pods.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **FQDN (fully qualified domain name)**: a complete DNS name, such as `web.shop.svc.cluster.local.` (the final dot marks
  the root). → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **fsGroup**: a Pod `securityContext` field that sets the group owner of mounted volumes, so a non-root container can
  write to them. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **Fulcio and Rekor**: Sigstore services. Fulcio issues short-lived signing certificates for keyless signing; Rekor is
  the public transparency log that records signatures. → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)

## G

- **GA (generally available)**: see Alpha, beta and stable.
- **Garbage collector**: the controller that deletes objects whose owner is gone, following `metadata.ownerReferences`
  (a Deployment owns ReplicaSets, which own Pods). → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Gatekeeper (OPA Gatekeeper)**: a policy engine that runs Open Policy Agent rules (written in Rego) as an admission
  webhook and can also audit existing objects. → [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **Gateway**: a Gateway API object that represents a load balancer or proxy and its listeners (ports, protocols,
  hostnames, TLS). → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Gateway API**: the newer, role-oriented API for routing traffic into the cluster (GatewayClass, Gateway, HTTPRoute
  and more). It is installed as CRDs plus an implementation, and is the forward path after Ingress. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **GatewayClass**: a cluster-scoped Gateway API object that names which controller implements Gateways of that class.
  → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **GitOps**: managing clusters by storing the desired state in Git and having an agent (Argo CD, Flux) apply and
  reconcile it continuously. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Globbing**: shell filename patterns such as `*.yaml` or `pod-?.yaml`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Gofer**: see gVisor.
- **Governing Service**: the headless Service a StatefulSet names in `serviceName`, which gives each Pod a stable DNS
  name. You must create it yourself. → [1.09](../level-1-fundamentals/1.09-workload-types.md)
- **Graceful shutdown**: on deletion, the kubelet sends SIGTERM, waits up to `terminationGracePeriodSeconds` (30 seconds by
  default), then sends SIGKILL. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **Grafana**: a dashboard tool for metrics, logs and traces. Its stack includes Loki (logs) and Mimir (metrics); Thanos
  and Cortex are other long-term stores for Prometheus data. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **`grep` and `sed`**: `grep` prints lines that match a pattern; `sed` edits text in a stream, for example
  `sed -i 's/old/new/' file`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **gRPC**: a fast remote-procedure-call protocol built on HTTP/2 and protobuf. The CRI, etcd and KMS plugins use it.
  → [0.03](../level-0-foundations/0.03-containers.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **GRPCRoute**: a Gateway API route type for gRPC traffic. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Guaranteed**: the highest QoS class: every container has CPU and memory limits equal to its requests. These Pods are
  evicted last. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **gVisor (`runsc`)**: a sandboxed runtime that runs containers on its own user-space kernel (the Sentry), so the app
  does not call the host kernel directly. A helper process, the Gofer, handles file access for it. → [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)

## H

- **HA (high availability) control plane**: several control-plane nodes behind a load balancer, with an odd number of
  etcd members, so the cluster survives the loss of one. → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **hadolint**: a Dockerfile linter that flags bad practices such as unpinned versions. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Handler (RuntimeClass)**: the name of the runtime configured in containerd (for example `runsc`) that a RuntimeClass
  points to. → [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)
- **HBONE**: Istio ambient's tunnel protocol: mTLS over HTTP CONNECT on port 15008 between ztunnels. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **Headlamp**: a Kubernetes web UI from Kubernetes SIGs, the suggested replacement for the archived Kubernetes
  Dashboard. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **Headless Service**: a Service with `clusterIP: None`. DNS returns the individual Pod IPs instead of one virtual IP;
  StatefulSets use it for per-Pod names. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md), [1.09](../level-1-fundamentals/1.09-workload-types.md)
- **Health check**: a test a load balancer or the kubelet runs to decide whether a backend works. In Kubernetes these are
  probes. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **Helm**: the Kubernetes package manager. It installs charts as named releases, and can upgrade and roll them back. The
  course uses Helm 4. → [0.05](../level-0-foundations/0.05-lab-setup.md), [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **Helm hook**: a chart resource that runs at a point in the release life cycle, such as a migration Job before an
  upgrade. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **Heredoc**: a shell way to feed several lines to a command, such as `cat <<EOF > pod.yaml`, followed by the lines and a
  final `EOF`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **High-Speed kubectl Command Matrix**: the source guide's table of fast imperative commands, expanded in the course as
  an exam-day reference. → [2.16](../level-2-cka/2.16-cka-mock-exam.md), [4.01](../level-4-beyond/4.01-exam-day-playbook.md)
- **Homebrew**: the package manager used on macOS to install kubectl, kind and Helm. → [0.05](../level-0-foundations/0.05-lab-setup.md)
- **Horizontal scaling**: adding more copies (Pods or nodes) instead of making one bigger. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **HorizontalPodAutoscaler (HPA)**: an object (`autoscaling/v2`) that changes a workload's replica count based on
  metrics such as CPU use measured against requests. → [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **Host firewall**: a firewall on the node itself (for example ufw on Ubuntu) that limits which ports accept
  connections. → [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md), [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **Host header**: the HTTP header that names the site a client wants. Ingress and Gateway routes use it to pick a
  backend. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **hostNetwork**: a Pod field that puts the Pod in the node's network namespace, so it uses the node's interfaces and
  ports. Blocked by the Baseline Pod Security Standard. → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md), [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **hostPath**: a volume that mounts a file or directory from the node into the Pod. It is dangerous, because it can
  expose the node, and it ties data to one node. → [1.08](../level-1-fundamentals/1.08-storage-basics.md)
- **HSM (hardware security module)**: a device that stores keys so they cannot be copied out; often behind a KMS.
  → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **HSTS (HTTP Strict Transport Security)**: a response header that tells browsers to use only HTTPS for a site.
  → [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)
- **HTTP / HTTPS**: the web protocol, and HTTP over TLS. Status codes such as 200, 401, 403, 404 and 503 tell you what
  happened. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **HTTPRoute**: a Gateway API object that routes HTTP requests by hostname, path, headers or query parameters to backend
  Services, optionally with weights. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Hypervisor**: software that runs virtual machines, such as KVM, Hyper-V or VirtualBox. → [0.03](../level-0-foundations/0.03-containers.md), [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)

## I

- **IaC (infrastructure as code)**: describing infrastructure in files kept in Git and applied by tools, instead of
  clicking in web consoles. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md), [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **IAM (identity and access management)**: a cloud provider's system of users, roles and permissions. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **ICMP**: the protocol behind `ping` and many network error messages. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **ID token**: the signed JWT an OIDC identity provider issues after login, which kubectl sends to the API server.
  → [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **Idempotent**: doing it twice has the same result as doing it once. `kubectl apply` is idempotent;
  `kubectl create` is not. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **identity provider (encryption)**: the `identity: {}` entry in an EncryptionConfiguration, which stores data
  unencrypted. It belongs last, and only while you migrate. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **Image**: a read-only package of filesystem layers and settings (command, user, environment) that containers start
  from. → [0.03](../level-0-foundations/0.03-containers.md)
- **Image index (multi-architecture image)**: a list that points to one image manifest per platform (amd64, arm64), so
  the same tag works on every platform. → [0.03](../level-0-foundations/0.03-containers.md)
- **Image layers**: the read-only filesystem slices an image is built from, one per build step that changes files.
  → [0.03](../level-0-foundations/0.03-containers.md)
- **Image signing**: attaching a cryptographic signature to an image, so others can verify who built it and that it was
  not changed. → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **imagefs / nodefs**: the node filesystems the kubelet watches: imagefs holds images and container layers, nodefs holds
  the rest (logs, emptyDir volumes). Low free space triggers eviction. → [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **ImagePolicyWebhook**: an older admission plugin that asks an external service whether an image may run. With
  `defaultAllow: false` it fails closed when the service is down. Exam-relevant legacy. → [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **ImagePullBackOff / ErrImagePull**: Pod statuses meaning the image could not be pulled: a wrong name or tag, missing
  credentials or no network. → [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **imagePullPolicy**: when the kubelet pulls an image: `Always`, `IfNotPresent` or `Never`. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **imagePullSecrets**: a Pod or ServiceAccount field that names a Secret with registry credentials for private images.
  → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Immutable**: cannot be changed after creation. Immutable ConfigMaps and Secrets protect against accidental edits; an
  immutable container cannot change its own filesystem at runtime. → [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md), [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **Imperative commands / imperative object configuration**: imperative commands create objects from flags
  (`kubectl create deployment`); imperative object configuration uses files with commands such as `kubectl create -f` or
  `kubectl replace -f`. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **Impersonation**: acting as another user or group with `kubectl --as` and `--as-group`. It is handy for testing RBAC
  and dangerous to grant (the `impersonate` verb). → [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)
- **In-place Pod resize**: changing a running Pod's CPU and memory without recreating it, through the `resize`
  subresource (`kubectl patch --subresource resize`). Stable since v1.35. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md), [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **In-tree volume plugin**: a storage driver compiled into Kubernetes itself. The cloud in-tree plugins were migrated to
  CSI drivers and removed. → [2.13](../level-2-cka/2.13-storage.md)
- **Incubating / Graduated / Sandbox**: the three CNCF project maturity levels, from early (Sandbox) to proven
  (Graduated). → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Indexed Job**: a Job whose Pods each get a completion index (0, 1, 2 ...) so they can work on different parts of a
  task. → [1.09](../level-1-fundamentals/1.09-workload-types.md)
- **Ingress**: the stable `networking.k8s.io/v1` API for HTTP routing into the cluster by host and path. It is frozen but
  not deprecated, and it needs an Ingress controller. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Ingress controller / IngressClass**: the proxy that implements Ingress objects, and the object that names which
  controller handles an Ingress. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **ingress-nginx**: the community NGINX Ingress controller. It was retired and archived in March 2026 and gets no
  security fixes. Do not confuse it with NGINX Gateway Fabric. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **ingress2gateway**: a tool that converts Ingress objects into Gateway API objects. Review its output, because it does
  not carry over most annotations. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Init container**: a container in `initContainers` that runs to completion, one at a time and in order, before the app
  containers start. → [1.03](../level-1-fundamentals/1.03-pods.md)
- **Init system**: the first process (PID 1) on a Linux host, which starts and supervises everything else. On modern
  distributions it is systemd. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **inotify**: the kernel feature that tells programs when files change. kind clusters may need higher inotify limits.
  → [0.05](../level-0-foundations/0.05-lab-setup.md)
- **IP address / IPv4 / IPv6**: a machine's network address. IPv4 is four numbers (octets) like `10.0.0.5`; IPv6 is a
  longer hexadecimal address like `fd00::1`. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **IP-in-IP**: an encapsulation mode (used by Calico) that wraps a Pod packet inside another IP packet between nodes.
  → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **IPAM (IP address management)**: the part of a CNI plugin that hands out Pod IPs from the Pod CIDR. → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **IPsec**: a standard for encrypting IP traffic; Cilium can use it for node-to-node encryption. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **iptables**: the classic Linux packet-filter and NAT tool, built on Netfilter. kube-proxy's default mode programs it.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **ipvs mode**: a kube-proxy mode that uses the kernel's IP Virtual Server. Deprecated since v1.35; use iptables or
  nftables. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **IRSA, EKS Pod Identity and workload identity**: ways to give Pods cloud permissions tied to their ServiceAccount (AWS
  IRSA and EKS Pod Identity, Workload Identity Federation for GKE, Microsoft Entra Workload ID) instead of the node's
  credentials. → [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **Isolated / non-isolated Pod**: a Pod selected by at least one NetworkPolicy for a direction is isolated for that
  direction and accepts only what the policies allow; a non-isolated Pod accepts everything. → [2.12](../level-2-cka/2.12-network-policies.md)
- **Istio**: a service mesh that adds mTLS, traffic control and telemetry, with sidecar or ambient data planes. Its
  control plane is `istiod` and its CLI is `istioctl`. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)

## J

- **Job**: a workload that runs Pods until a set number finish successfully, for one-off tasks such as a database
  migration or a backup. → [1.09](../level-1-fundamentals/1.09-workload-types.md)
- **journal / `journalctl`**: systemd's central log store, and the command that reads it, for example
  `journalctl -u kubelet -f`. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **jq**: a command-line JSON processor, for example `kubectl get pods -o json | jq '.items[].metadata.name'`. → [0.01](../level-0-foundations/0.01-linux-command-line.md),
  [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **JSON**: a text data format of objects (`{}`), arrays (`[]`), strings, numbers, booleans and null. Kubernetes accepts
  JSON and YAML manifests. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **JSON Patch / JSON Merge Patch / strategic merge patch**: three ways to change part of an object. JSON Patch (RFC 6902)
  is a list of operations; JSON Merge Patch sends the fields to replace; strategic merge patch is Kubernetes-specific and
  merges lists by key (for example containers by `name`). → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **JSONPath**: a query language that picks fields out of JSON, used with `kubectl get -o jsonpath='{...}'`. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md),
  [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **JWT (JSON Web Token)**: a signed token with three base64url parts (header, claims, signature). ServiceAccount tokens
  and OIDC ID tokens are JWTs. → [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)

## K

- **`k` alias**: `alias k=kubectl`, used from Level 2 on and available on the exam hosts. → [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)
- **k3s, k3d, k0s, minikube**: other ways to run Kubernetes. k3s and k0s are lightweight distributions, k3d runs k3s in
  Docker, and minikube runs a local cluster. The course uses kind and kubeadm instead. → [0.05](../level-0-foundations/0.05-lab-setup.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **K8s**: short for Kubernetes (K, eight letters, s). → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Karpenter**: a node autoscaler that creates right-sized nodes directly for Pods that cannot be scheduled. → [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **Kata Containers**: a sandboxed runtime that runs each Pod inside a lightweight virtual machine with its own kernel,
  using a hypervisor such as KVM. `kata-agent` runs inside the VM; `kata-deploy` installs it on nodes. → [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)
- **KBOM**: a Kubernetes bill of materials: a CycloneDX inventory of a cluster's components (control-plane versions, node
  OS, kubelet), produced by Trivy. → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **KCNA / KCSA**: the Linux Foundation's multiple-choice associate exams: Kubernetes and Cloud Native Associate, and
  Kubernetes and Cloud Native Security Associate. Optional first steps, not required for CKA or CKS. → [00](../00-start-here/00-welcome.md), [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **KEK / DEK**: key encryption key and data encryption key in envelope encryption. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **Kernel module blacklisting**: stopping the kernel from loading modules a node does not need (for example rare network
  protocols) with `blacklist` or `install ... /bin/false` lines in `/etc/modprobe.d/`. → [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **Kernel parameters (sysctls)**: kernel settings under `/proc/sys`, changed with `sysctl`, such as
  `net.ipv4.ip_forward = 1`, which Kubernetes nodes need. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **Key pair (public / private key)**: two linked keys. The public key can be shared; the private key must stay secret.
  Data signed or encrypted with one is checked or decrypted with the other. Used by SSH and TLS. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **killer.sh / Killercoda**: killer.sh is the exam simulator (two sessions come with a standard registration, none with a SINGLE one); Killercoda
  offers free browser-based practice scenarios. → [00](../00-start-here/00-welcome.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)
- **kind (Kubernetes in Docker)**: a tool that runs a whole cluster as Docker containers, one per node. The course's
  local lab is a 3-node kind cluster named `course`. → [0.05](../level-0-foundations/0.05-lab-setup.md)
- **kindnet**: kind's default CNI plugin. It enforces NetworkPolicy since kind v0.24. → [0.05](../level-0-foundations/0.05-lab-setup.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **KMS, KMS plugin and KMS v2**: a key management service keeps encryption keys outside the cluster; a KMS plugin is the
  gRPC bridge kube-apiserver calls over a Unix socket. KMS v2 (stable since v1.29) is the recommended production
  provider for encryption at rest; KMS v1 is deprecated. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **kstatus**: a library that decides whether an object is "ready" (all replicas available, a Job completed), used by
  tools such as Helm 4. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **kube-apiserver**: the front door of the cluster. Every component and user talks to it over HTTPS (port 6443), it
  checks and stores objects in etcd, and it serves watches. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **kube-bench**: an Aqua Security tool that checks a node against the CIS Kubernetes Benchmark. On v1.35+ clusters pass
  `--benchmark cis-1.12` explicitly. → [3.01](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md)
- **kube-controller-manager**: the control-plane process that runs the built-in controllers (Deployment, ReplicaSet,
  Node, EndpointSlice, Job and many more). → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **kube-network-policies**: a small NetworkPolicy controller from the Kubernetes project, used by kindnet to enforce
  policies. → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **kube-prometheus-stack**: a Helm chart that installs Prometheus, Alertmanager, Grafana, kube-state-metrics and
  node-exporter together. kube-state-metrics turns object state into metrics; node-exporter exposes node metrics.
  → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **kube-proxy**: the node agent that makes Service virtual IPs work, by programming iptables (default) or nftables
  rules. Some CNIs (Cilium) can replace it. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **kube-scheduler**: the control-plane component that picks a node for each new Pod (filter, score, bind). → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md),
  [2.08](../level-2-cka/2.08-scheduling.md)
- **kube-system**: the namespace where control-plane Pods and cluster add-ons (CoreDNS, kube-proxy, the CNI) run.
  → [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **kubeadm**: the official tool that builds a cluster (`kubeadm init`, `kubeadm join`), upgrades it (`kubeadm upgrade`),
  renews certificates (`kubeadm certs`) and tears a node down (`kubeadm reset`). → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)
- **KubeCon + CloudNativeCon**: CNCF's main conferences. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **kubeconfig**: the file kubectl reads (by default `~/.kube/config`) that lists clusters, users (credentials) and
  contexts. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **kubectl**: the command-line client for the Kubernetes API. It turns your commands into REST calls. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **`kubectl auth can-i` / `kubectl auth whoami`**: `can-i` asks whether an identity may perform an action (add `--as` or
  `--list`); `whoami` shows who the API server thinks you are. → [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **`kubectl debug`**: adds an ephemeral container to a Pod, makes a debugging copy of a Pod, or starts a debugging Pod
  on a node. → [1.03](../level-1-fundamentals/1.03-pods.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **`kubectl explain`**: prints the documentation for any field of any resource, such as
  `kubectl explain pod.spec.containers.securityContext`. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **`kubectl port-forward`**: forwards a port on your computer to a Pod or Service in the cluster, for testing. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **`kubectl top`**: shows current CPU and memory use of nodes or Pods, read from metrics-server. → [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **kubelet**: the agent on every node. It registers the node, watches for Pods assigned to it, runs them through the
  container runtime, runs probes, mounts volumes and reports status. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **Kubelet image-credential verification**: a kubelet feature (beta and on by default since v1.35) that checks a
  Pod's pull credentials again before it may use an image another Pod already pulled. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **KubeletConfiguration**: the kubelet's config file (`/var/lib/kubelet/config.yaml` on kubeadm), which holds settings
  such as `authentication`, `authorization`, `readOnlyPort`, `staticPodPath` and eviction thresholds. → [2.15](../level-2-cka/2.15-troubleshooting-labs.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **KubeLinter**: a static-analysis tool that checks Kubernetes YAML and Helm charts for security and best-practice
  problems. Named in the CKS curriculum. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **kuberc**: an optional kubectl preferences file (`~/.kube/kuberc`, beta since v1.34) for aliases and default flags. It
  never contains credentials. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md)
- **Kubernetes**: an open source system that runs and manages containers across a cluster of machines, keeping them in
  the desired state you declare. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Kubernetes Dashboard**: the old official web UI. Its project is archived; Headlamp is the suggested replacement. An
  exposed dashboard with broad rights was a classic attack path. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **Kubernetes network model**: every Pod gets its own IP, and every Pod can reach every other Pod without NAT unless
  NetworkPolicies say otherwise. → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Kubesec**: a tool that scores Kubernetes manifests for security risks. It is in the CKS curriculum but low-activity;
  use v2. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Kubestronaut**: a CNCF title for people who hold CKA, CKAD, CKS, KCNA and KCSA at the same time. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Kustomize**: a template-free way to customize manifests: a base plus overlays with patches, name prefixes and
  generators. Built into kubectl (`kubectl apply -k`, `kubectl kustomize`). → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **KVM**: the Linux kernel's built-in hypervisor, which Kata Containers commonly uses. → [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)
- **KYAML**: a Kubernetes-specific, stricter style of YAML (flow style with `{}` and `[]`, double-quoted strings) that
  avoids indentation and type-guessing mistakes. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **Kyverno**: a Kubernetes-native policy engine. Version 1.20 runs only the new CEL-based types such as
  `ValidatingPolicy` (`policies.kyverno.io/v1`); the old `ClusterPolicy` no longer runs. → [3.13](../level-3-cks/3.13-admission-control-and-policy.md)

## L

- **L4 / L7 load balancing**: layer-4 balancing spreads TCP or UDP connections without reading them; layer-7 balancing
  reads HTTP and can route by host, path or header. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Lab notebook**: your own record of commands, errors and fixes as you work through labs; the course asks you to keep
  one. → [00](../00-start-here/00-welcome.md)
- **Label**: a key-value pair on an object (`app=web`) used to group and select objects. → [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md)
- **Label selector**: a query that matches labels. Equality-based selectors use `=` and `!=`; set-based ones use `in`,
  `notin` and `exists`. All conditions must match (AND). → [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md)
- **Layer (image)**: see Image layers.
- **Leader election / Lease**: with several copies of the scheduler or controller manager, only the leader works. It
  holds a Lease object (a lock with an expiry time) and renews it every few seconds. → [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **Least privilege**: give every user, Pod and process only the permissions it needs, nothing more. → [2.12](../level-2-cka/2.12-network-policies.md), [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)
- **Level-triggered**: see Edge-triggered / level-triggered.
- **LimitRange**: a namespaced object that sets default requests and limits for containers and minimum and maximum values.
  Its defaults only fill what is missing. → [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)
- **Limits / requests**: a request is the CPU and memory the scheduler reserves for a container; a limit is the most it may
  use. Over the CPU limit a container is throttled; over the memory limit it is OOMKilled. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md), [2.08](../level-2-cka/2.08-scheduling.md)
- **Link-local address**: an address valid only on the local network segment, such as `169.254.x.x`; cloud metadata
  services use one. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **Linkerd**: a lightweight service mesh that adds mTLS between meshed Pods automatically. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **Linux Foundation (LF)**: the non-profit that runs the CNCF and the CKA and CKS exams. → [00](../00-start-here/00-welcome.md), [4.01](../level-4-beyond/4.01-exam-day-playbook.md)
- **Linux Security Module (LSM)**: a kernel framework for extra access controls, such as AppArmor and SELinux. → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **Listener**: a Gateway entry that defines one port, protocol, optional hostname and TLS settings. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Liveness probe**: a check the kubelet runs on a container; if it fails repeatedly, the kubelet restarts the
  container. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **Load balancer**: something that spreads incoming traffic across several backends. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **LoadBalancer Service**: a Service type that asks the cloud (or a tool such as cloud-provider-kind) for an external
  load balancer. It is also a NodePort and ClusterIP Service. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **local-path-provisioner**: a simple dynamic provisioner that creates PersistentVolumes as directories on the node's
  disk; kind's default StorageClass uses it. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [1.08](../level-1-fundamentals/1.08-storage-basics.md)
- **Localhost profile**: a seccomp or AppArmor profile type that points to a profile file you placed on the node (for
  seccomp, under `/var/lib/kubelet/seccomp/`). → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **Longest prefix match**: the routing rule that the most specific matching route (longest prefix) wins. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Loopback**: the address a machine uses to talk to itself, `127.0.0.1` (`localhost`). → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)

## M

- **MAC address**: the hardware address of a network interface, used inside one local network. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Managed Kubernetes**: a cloud service (EKS, GKE, AKS) that runs the control plane for you; you manage workloads and
  usually the nodes. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md), [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Manifest (image)**: the JSON document that lists an image's config and layers; its hash is the image digest.
  → [0.03](../level-0-foundations/0.03-containers.md)
- **Manifest (Kubernetes)**: a YAML or JSON file that describes one or more objects with `apiVersion`, `kind`, `metadata`
  and `spec`. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **Manual scheduling**: placing a Pod on a node yourself by setting `spec.nodeName`, which bypasses the scheduler.
  → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.08](../level-2-cka/2.08-scheduling.md)
- **Masquerade (MASQUERADE)**: a form of SNAT that rewrites the source address to the outgoing interface's address, used
  when Pod traffic leaves the node. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **maxSurge / maxUnavailable**: rolling update settings: how many extra Pods may be created above the desired count, and
  how many may be unavailable during the update. → [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md)
- **Metadata (object)**: the `metadata` section of every object: name, namespace, labels, annotations, UID,
  `resourceVersion`, owner references and finalizers. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **Metadata service (cloud)**: an HTTP endpoint at `169.254.169.254` where a cloud VM can read its configuration and
  temporary credentials. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **Metrics API / metrics-server**: metrics-server collects CPU and memory use from every kubelet and serves the Metrics
  API (`metrics.k8s.io`), which `kubectl top` and the HPA use. On kind it needs `--kubelet-insecure-tls` (lab only).
  → [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **Microservices**: an architecture that splits an application into many small services that talk over the network.
  → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Millicores**: CPU in thousandths of a core: `500m` is half a core. → [1.03](../level-1-fundamentals/1.03-pods.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **Minor / patch version**: in `v1.37.3`, 37 is the minor version (new features, about three a year) and 3 is the patch
  (bug and security fixes). Upgrades go one minor at a time. → [00](../00-start-here/00-welcome.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)
- **Mirror Pod**: the read-only copy of a static Pod that the kubelet creates in the API so you can see it. Deleting it
  does not stop the static Pod. → [1.03](../level-1-fundamentals/1.03-pods.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **MITRE ATT&CK**: a public catalog of attacker tactics and techniques. Falco rules are tagged with it. → [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **MTU (maximum transmission unit)**: the largest packet a link carries. Overlay networks lower it, and a mismatch causes
  hard-to-find failures. → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Multi-stage build**: a Dockerfile with several `FROM` stages, where only the final, small stage becomes the image;
  build tools stay in the earlier stages. → [0.03](../level-0-foundations/0.03-containers.md), [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Multipass**: Canonical's tool for quickly creating Ubuntu VMs; one option for the course's three lab VMs. → [0.05](../level-0-foundations/0.05-lab-setup.md)
- **musl**: a small C library used by Alpine Linux instead of glibc; some programs behave differently with it. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **MutatingAdmissionPolicy**: a built-in way (GA since v1.36) to change objects during admission with CEL, without
  running a webhook. → [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **Mutual TLS (mTLS)**: TLS in which both sides present certificates, so each proves its identity to the other.
  Kubernetes components use it, and service meshes add it between Pods. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)

## N

- **Namespace (Kubernetes)**: a named scope inside a cluster that groups objects, keeps names unique per team or app, and
  anchors RBAC, quotas and policies. → [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md)
- **Namespace (Linux)**: a kernel feature that gives a process its own view of something: process IDs (pid), network,
  mounts, hostname (uts), IPC or users. Containers are built from namespaces. → [0.03](../level-0-foundations/0.03-containers.md)
- **Namespaced**: see Cluster-scoped / namespaced.
- **NamespaceLifecycle**: an admission plugin that rejects new objects in a namespace that is being deleted or does not
  exist. → [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **nano / vim**: terminal text editors. nano is simple; vim is modal (insert mode to type, `Esc` then `:wq` to save and
  quit) and is what you will mostly use on exam hosts. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **NAT (network address translation)**: rewriting addresses in packets as they pass a router, for example so many
  private machines share one public IP. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Native sidecar**: an init container with `restartPolicy: Always`. It starts before the app containers, keeps running
  next to them and stops after them. Stable since v1.33. → [1.03](../level-1-fundamentals/1.03-pods.md), [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **ndots:5**: a `resolv.conf` option in Pods: a name with fewer than five dots is tried with each search domain first.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **Netfilter**: the packet-filtering framework inside the Linux kernel that iptables and nftables configure. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Network interface**: a network connection of a machine, physical (`eth0`) or virtual (`veth`, `lo`). → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Network namespace**: a Linux namespace with its own interfaces, routes and firewall rules. Each Pod gets one.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **NetworkPolicy**: a namespaced object that controls which traffic may reach (ingress) or leave (egress) selected Pods.
  It is enforced by the CNI plugin, not by Kubernetes itself. → [2.12](../level-2-cka/2.12-network-policies.md)
- **nftables**: the modern successor to iptables. kube-proxy's nftables mode is GA, though iptables is still the default.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **NGINX Gateway Fabric**: an actively maintained Gateway API implementation from F5 NGINX, not to be confused with the
  retired ingress-nginx. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Node**: one machine (physical or virtual) in the cluster, running a kubelet, a container runtime and kube-proxy.
  Worker nodes run your apps; control-plane nodes run the control plane. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Node affinity**: rules in a Pod that require or prefer nodes with certain labels
  (`requiredDuringSchedulingIgnoredDuringExecution` and `preferred...`). → [2.08](../level-2-cka/2.08-scheduling.md)
- **Node authorizer**: the authorization mode (`Node`) that limits each kubelet to the objects of the Pods on its own
  node. It works together with the NodeRestriction admission plugin. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **Node conditions**: status flags on a node: `Ready`, `MemoryPressure`, `DiskPressure`, `PIDPressure` and
  `NetworkUnavailable`. → [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **NodeLocal DNSCache**: a DaemonSet that caches DNS answers on every node to cut CoreDNS load and latency. → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **nodeName / nodeSelector**: `nodeName` puts a Pod on one exact node and skips the scheduler; `nodeSelector` limits the
  Pod to nodes with matching labels. → [2.08](../level-2-cka/2.08-scheduling.md)
- **NodePort**: a Service type that opens the same port (30000–32767 by default) on every node and forwards it to the
  Service. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **NodeRestriction**: an admission plugin that stops a kubelet from changing other nodes or Pods not bound to it, and
  from setting protected node labels. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **Nonce**: a number used once, which makes the same plaintext encrypt to a different ciphertext each time. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **NoSchedule / PreferNoSchedule / NoExecute**: the three taint effects: do not schedule new Pods, try not to schedule
  them, or also evict running Pods that do not tolerate the taint. → [2.08](../level-2-cka/2.08-scheduling.md)
- **NXDOMAIN / SERVFAIL / NOERROR**: DNS response codes: the name does not exist, the server failed to answer, or
  success. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)

## O

- **Object**: see API object.
- **Observability**: understanding a system from its outputs: metrics, logs and traces. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **OCI 1.1 referrers**: a registry feature that stores signatures, SBOMs and attestations next to the image they
  describe. cosign v3 uses it by default. → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **OCI (Open Container Initiative)**: the body that sets the open standards for images (image spec), runtimes (runtime
  spec) and registries (distribution spec), so an image built with Docker runs on containerd. → [0.03](../level-0-foundations/0.03-containers.md)
- **OCI registry (Helm)**: Helm charts stored in a container registry and installed with `oci://` URLs. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **OCI runtime**: a low-level runtime that follows the OCI runtime spec, such as runc, `runsc` (gVisor) or Kata.
  → [0.03](../level-0-foundations/0.03-containers.md), [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)
- **OIDC (OpenID Connect)**: a login standard built on OAuth 2.0. The API server can accept ID tokens from an OIDC
  identity provider for human users. → [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **OOM killer / OOMKilled**: the kernel's out-of-memory killer ends a process that exceeds its memory limit. Kubernetes
  shows the container as `OOMKilled` with exit code 137. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **OpenAPI v3 schema**: the schema format that describes API fields. CRDs use it to validate custom resources, and
  `kubectl explain` reads it. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **OpenTelemetry (OTel)**: a CNCF standard and toolset for producing and collecting traces, metrics and logs. OTLP is its
  protocol; the OpenTelemetry Collector receives, processes and exports the data. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Operator**: a controller plus CRDs that encode how to run a specific application (for example a database), automating
  tasks a human operator would do. → [1.09](../level-1-fundamentals/1.09-workload-types.md), [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **Optimistic concurrency**: Kubernetes' way of handling simultaneous edits. Each object has a `resourceVersion`; an
  update based on an old version is refused with `409 Conflict`. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **Orchestrator**: software that runs and manages containers across many machines: placement, scaling, restarts and
  networking. Kubernetes is one. → [0.03](../level-0-foundations/0.03-containers.md)
- **OSI model**: the seven-layer model of networking. In practice you mostly use L3 (IP), L4 (TCP, UDP) and L7
  (HTTP). → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Overcommitment**: when the sum of limits on a node is larger than its capacity. It is normal and works as long as not
  every container uses its full limit at once. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **Overlay (Kustomize)**: a directory that points to a base and adds environment-specific changes. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **Overlay network / encapsulation**: Pod traffic between nodes wrapped inside node-to-node packets (VXLAN, IP-in-IP),
  so the underlying network does not need to know Pod IPs. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **overlayfs**: the Linux union filesystem that stacks image layers and a writable container layer into one view.
  → [0.03](../level-0-foundations/0.03-containers.md)
- **ownerReferences**: the metadata field that links an object to the object that created it, used by the garbage
  collector. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)

## P

- **Package / package manager / repository**: a package is installable software; the package manager (apt) installs and
  updates it from repositories, which for Kubernetes is `pkgs.k8s.io`, one repository per minor version. → [0.01](../level-0-foundations/0.01-linux-command-line.md),
  [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **pause container**: a tiny container that starts first in every Pod and holds the Pod's network namespace, so app
  containers can restart without losing the Pod IP. Also called the sandbox or infra container. → [1.03](../level-1-fundamentals/1.03-pods.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **PeerAuthentication (Istio)**: an Istio object that sets the mTLS mode a workload accepts: `PERMISSIVE` (mTLS and
  plaintext) or `STRICT` (mTLS only). → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **PEM**: the text format for certificates and keys, with `-----BEGIN CERTIFICATE-----` lines around base64 data.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Pending**: a Pod phase meaning the Pod was accepted but is not yet running, often because it cannot be scheduled
  (no resources, taints, affinity) or a PVC is not bound. → [1.03](../level-1-fundamentals/1.03-pods.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **Performance-based exam**: an exam where you do real tasks on live clusters instead of answering multiple-choice
  questions. CKA and CKS are performance-based. → [00](../00-start-here/00-welcome.md), [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)
- **PersistentVolume (PV)**: a cluster-scoped object that represents a piece of real storage (a disk, an NFS share, a
  cloud volume). → [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)
- **PersistentVolumeClaim (PVC)**: a namespaced request for storage of a size, access mode and StorageClass. It binds to
  one PV, and Pods mount the PVC. → [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)
- **Phase (Pod)**: the summary of a Pod's life: `Pending`, `Running`, `Succeeded`, `Failed` or `Unknown`. → [1.03](../level-1-fundamentals/1.03-pods.md)
- **PID namespace**: a Linux namespace with its own process numbering. A container in the host's PID namespace can see
  and signal every process on the node. → [0.03](../level-0-foundations/0.03-containers.md), [3.01](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md)
- **PID / PID 1**: a process ID. PID 1 is the first process: on a host it is the init system; in a container it is the
  main process, which must handle signals. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [0.03](../level-0-foundations/0.03-containers.md)
- **Pipe**: `|` sends one command's stdout to the next command's stdin, as in `kubectl get pods | grep web`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **pkgs.k8s.io**: the official Kubernetes package repositories, one per minor version (for example `/v1.37/`). You must
  change the repository line before upgrading to the next minor. → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)
- **PKI (public key infrastructure)**: the CAs, certificates and keys a cluster uses, stored under `/etc/kubernetes/pki`
  on kubeadm clusters. → [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **Platform engineering**: building an internal platform (often on Kubernetes) that gives developers self-service
  tools, with Backstage as a common portal. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Pod**: the smallest deployable unit in Kubernetes: one or more containers that share a network namespace (one IP)
  and volumes, and are always scheduled together on one node. → [1.03](../level-1-fundamentals/1.03-pods.md)
- **Pod affinity / Pod anti-affinity**: rules that place a Pod near (affinity) or away from (anti-affinity) other Pods
  with certain labels, within a topology domain set by `topologyKey`. → [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md), [2.08](../level-2-cka/2.08-scheduling.md)
- **Pod CIDR / Service CIDR**: the address range Pods get IPs from, and the separate range Service ClusterIPs come from.
  They must not overlap each other or the node network. → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Pod failure policy**: a Job field (`podFailurePolicy`) that reacts to exit codes and Pod conditions, for example to
  fail fast on a known bug or ignore disruptions. → [1.09](../level-1-fundamentals/1.09-workload-types.md)
- **Pod overhead**: extra CPU and memory a RuntimeClass declares for its sandbox (gVisor, Kata), added to the Pod's
  requests for scheduling and quotas. → [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)
- **Pod priority / PriorityClass**: a PriorityClass gives Pods a priority number. Higher-priority Pods are scheduled
  first and can preempt (evict) lower-priority ones when there is no room. → [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)
- **Pod sandbox**: the isolated environment the runtime creates for a Pod (namespaces and the pause container) before
  starting its containers. → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md), [2.14](../level-2-cka/2.14-troubleshooting-methodology.md)
- **Pod Security Admission (PSA)**: the built-in admission controller that enforces the Pod Security Standards. You set
  levels per namespace with labels such as `pod-security.kubernetes.io/enforce=restricted`, in three modes: `enforce`
  (reject), `audit` (log) and `warn` (warn the user), each with an optional `-version` label. Cluster-wide defaults and
  exemptions go in an AdmissionConfiguration. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **Pod Security Standards (PSS)**: three security levels for Pods: Privileged (no limits), Baseline (blocks known
  escalations) and Restricted (current hardening best practice). → [1.08](../level-1-fundamentals/1.08-storage-basics.md), [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **Pod template**: the Pod description inside a Deployment, Job, DaemonSet or StatefulSet that the controller uses to
  create Pods. → [1.03](../level-1-fundamentals/1.03-pods.md), [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md)
- **PodDisruptionBudget (PDB)**: a `policy/v1` object that says how many Pods matching a selector must stay available
  (`minAvailable`) or may be unavailable (`maxUnavailable`) during voluntary disruptions such as a drain. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md),
  [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)
- **Podman**: a daemonless container engine compatible with Docker's commands. → [0.03](../level-0-foundations/0.03-containers.md)
- **PodSecurityContext / SecurityContext**: the Pod-level and container-level `securityContext` sections; container
  settings override Pod settings. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **PodSecurityPolicy**: the old Pod security admission object, removed in v1.25 and replaced by Pod Security
  Admission. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **Policy as code**: writing security and compliance rules as versioned code (ValidatingAdmissionPolicy, Kyverno,
  Gatekeeper) instead of documents. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Port**: a number from 0 to 65535 that identifies a service on a machine, such as 443 for HTTPS. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **port / targetPort / nodePort**: in a Service, `port` is the Service's own port, `targetPort` is the container port it
  forwards to, and `nodePort` is the port opened on every node (NodePort type). → [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **pprof / profiling**: Go's built-in performance profiling endpoint. CIS recommends `--profiling=false` on control-plane
  components. → [3.01](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **Preemption**: evicting lower-priority Pods so a pending higher-priority Pod can be scheduled. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)
- **preStop hook**: a command or HTTP call the kubelet runs in a container before sending SIGTERM, often a short sleep so
  load balancers stop sending traffic first. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md), [1.11](../level-1-fundamentals/1.11-project-deploy-a-real-app.md)
- **Private addresses**: IP ranges reserved for internal networks: `10.0.0.0/8`, `172.16.0.0/12` and `192.168.0.0/16`.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Privileged (Pod Security Standard) / privileged container**: the Privileged level allows everything. A privileged
  container (`privileged: true`) has nearly all host powers and can take over the node. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **Probe**: a check the kubelet runs against a container: an HTTP GET, a TCP connect, a gRPC call or a command. See
  liveness, readiness and startup probes. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **Process**: a running program, with its own PID, owner, memory and open files. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Proctor / PSI Secure Browser**: the exam is watched by a remote proctor, and you take it in PSI's secure browser,
  which opens a remote Linux desktop. → [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [4.01](../level-4-beyond/4.01-exam-day-playbook.md)
- **Projected volume**: a volume that combines several sources (a ServiceAccount token, a ConfigMap, the Downward API)
  in one directory. Pods get their API token this way. → [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **Prometheus**: the CNCF monitoring system that scrapes metrics over HTTP, stores them as time series and evaluates
  alert rules. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **protobuf (Protocol Buffers)**: a compact binary data format. Kubernetes stores objects in etcd in it (values start
  with the bytes `k8s`), not as YAML or JSON. → [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **Provisioner**: the component that creates PersistentVolumes for a StorageClass, named in its `provisioner` field.
  → [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)
- **PTR record**: a DNS record for reverse lookup, from IP address to name. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Public-key cryptography**: encryption and signing with key pairs; the basis of TLS, SSH and certificates. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)

## Q

- **QoS class (quality of service)**: the class Kubernetes gives each Pod from its requests and limits: Guaranteed,
  Burstable or BestEffort. It decides eviction order under node pressure. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **Quick Reference box**: the box in each exam task that can contain extra allowed links. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [4.01](../level-4-beyond/4.01-exam-day-playbook.md)
- **Quorum**: a majority of etcd members (2 of 3, 3 of 5). Without quorum, etcd cannot accept writes, which is why
  clusters use an odd number of members. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)

## R

- **Raft**: the consensus algorithm etcd uses to keep its members consistent: a leader is elected, and a write counts as
  committed only when a majority has stored it. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)
- **RBAC (role-based access control)**: Kubernetes' main authorization system: Roles and ClusterRoles list allowed verbs
  on resources, and bindings grant them to users, groups or ServiceAccounts. RBAC only allows; there are no deny rules.
  → [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **RCE (remote code execution)**: a bug that lets an attacker run their own code inside your app. It is the usual first
  step of a Kubernetes attack path. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)
- **Readiness probe**: a check that decides whether a container is ready for traffic. A Pod that is not ready is removed
  from its Services' endpoints but is not restarted. → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **readOnlyPort**: the kubelet's old unauthenticated read-only port 10255. Hardening sets it to `0` (off). → [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **readOnlyRootFilesystem**: a container `securityContext` field that makes the image's filesystem read-only; give
  writable paths with emptyDir volumes. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md), [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **Reclaim policy**: what happens to a PV after its PVC is deleted: `Retain` (keep the data for an admin) or `Delete`
  (remove the storage). → [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)
- **Recommended labels**: the Kubernetes project's suggested label keys under the `app.kubernetes.io/` prefix, such as
  `app.kubernetes.io/name`, understood by Helm and many tools. → [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md)
- **Reconciliation loop**: see Control loop. Reconciliation is the act of making actual state match desired state.
  → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Recreate strategy**: a Deployment strategy that deletes all old Pods before creating new ones, causing downtime but
  never running two versions at once. → [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md)
- **Recursive resolver / authoritative server**: a recursive resolver looks names up on your behalf and caches the
  answers; an authoritative server holds the real records for a zone. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **ReferenceGrant**: a Gateway API object (`gateway.networking.k8s.io/v1beta1`) in the target namespace that allows a
  route or Gateway in another namespace to reference its Services or Secrets. → [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md)
- **Registry / repository / tag**: a registry stores images (`registry.k8s.io`, Docker Hub); a repository is one image
  name in it; a tag is a movable label such as `1.30`. The registry address is part of the full image name. → [0.03](../level-0-foundations/0.03-containers.md)
- **Regular expression**: a pattern language for matching text, used by `grep -E`, `sed` and `awk`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Release (Helm)**: one installed copy of a chart, with a name and a numbered revision history. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **ReplicaSet**: a controller object that keeps a set number of identical Pods running. You rarely create one directly;
  Deployments manage them. → [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md)
- **ReplicationController**: the legacy predecessor of ReplicaSet. → [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md)
- **resourceNames**: an RBAC rule field that limits the rule to named objects, such as one specific Secret. → [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **ResourceQuota**: a namespaced object that caps the total resources (CPU, memory, storage) and object counts in a
  namespace. → [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md)
- **resourceVersion**: see Optimistic concurrency.
- **REST API**: an HTTP API where every resource has a URL and you act on it with verbs (GET, POST, PUT, PATCH, DELETE).
  The Kubernetes API is a REST API, and kubectl is a REST client. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **Restart policy (`restartPolicy`)**: whether the kubelet restarts a Pod's containers when they exit: `Always` (the
  default), `OnFailure` or `Never`. → [1.03](../level-1-fundamentals/1.03-pods.md)
- **Restricted (Pod Security Standard)**: the strictest Pod Security level: non-root, no privilege escalation, all
  capabilities dropped (only `NET_BIND_SERVICE` may be added), a seccomp profile set and limited volume types.
  → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **Reverse proxy**: a server that receives client requests and forwards them to backend servers, such as an Ingress
  controller or Envoy. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Revision**: a numbered version: of a Deployment rollout (`kubectl rollout history`), of a Helm release, or of etcd's
  data. → [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md), [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **Role / RoleBinding**: a Role lists permissions inside one namespace; a RoleBinding grants a Role (or a ClusterRole)
  to subjects within its namespace. → [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **Rollout / rolling update**: replacing Pods with a new version gradually, a few at a time, so the app stays available.
  `kubectl rollout status|history|undo` manage it. → [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md)
- **root (user)**: the all-powerful Linux user with UID 0. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Router / routing table**: a router forwards packets between networks; the routing table lists which network goes
  through which gateway or interface (`ip route`). → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **runAsUser / runAsGroup / runAsNonRoot**: `securityContext` fields that set the process's UID and GID, and make the
  kubelet refuse to start a container that would run as root. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **runc**: the reference low-level OCI runtime that creates the container process. → [0.03](../level-0-foundations/0.03-containers.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **Runtime security**: detecting and responding to attacks while workloads run, as opposed to preventing them at build
  or deploy time. → [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **RuntimeClass**: an object that names a container runtime configuration (its `handler`), so a Pod can choose, for
  example, gVisor with `runtimeClassName: gvisor`. It can also add scheduling rules and Pod overhead. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md), [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)
- **RuntimeDefault / Unconfined**: seccomp profile types. RuntimeDefault is the container runtime's default filter, which
  blocks dozens of dangerous syscalls; Unconfined means no filter, and is the default unless the kubelet runs with
  `seccompDefault: true`. Privileged containers always run Unconfined. → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)

## S

- **SAN (Subject Alternative Name)**: the certificate field that lists every DNS name and IP the certificate is valid
  for. Clients check the hostname against the SANs, not the CN. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)
- **Sandboxed runtime**: a container runtime that adds a strong isolation layer between the container and the host
  kernel, such as gVisor (user-space kernel) or Kata Containers (lightweight VM). → [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)
- **SBOM (software bill of materials)**: a list of every package and version inside an image or project, in SPDX or
  CycloneDX format, used to find affected software when a new CVE appears. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **Scalar / mapping / sequence**: the three YAML building blocks: a single value, a set of key-value pairs, and a list.
  → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **Scheduling framework**: the plugin architecture of kube-scheduler. Each stage (PreFilter, Filter, Score, Reserve,
  Permit, Bind and others) is an extension point where plugins run. Scheduler profiles choose which plugins run.
  → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.08](../level-2-cka/2.08-scheduling.md)
- **scratch**: the empty base image, used for fully static binaries. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Sealed Secrets**: a tool that encrypts Secrets with a cluster-held key so the encrypted version can be stored safely
  in Git. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **Search domains**: suffixes the resolver tries after a short name (from `search` in `/etc/resolv.conf`), which is why
  `web` resolves inside a Pod. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **seccomp**: a kernel feature that filters the syscalls a process may make. In Kubernetes you set
  `securityContext.seccompProfile` to `RuntimeDefault`, `Localhost` or `Unconfined`. → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **seccompDefault**: a kubelet setting (GA since v1.27) that makes `RuntimeDefault` the default seccomp profile for every
  Pod on the node. → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **Secret**: an object for sensitive data such as passwords, tokens and TLS keys. Values are base64-encoded, not
  encrypted, unless you enable encryption at rest. Types include `Opaque`, `kubernetes.io/tls` and
  `kubernetes.io/dockerconfigjson`. → [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md), [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **secretbox**: an EncryptionConfiguration provider (XSalsa20 and Poly1305) rated stronger than aescbc by the docs; its
  key still sits on the control-plane host. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **Secrets Store CSI Driver**: a CSI driver that mounts secrets from an external store (Vault, cloud secret managers)
  directly into Pods as files. → [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md)
- **Security Profiles Operator**: a Kubernetes SIGs operator that installs and manages seccomp and AppArmor profiles on
  nodes. → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **securityContext**: the Pod and container fields that set Linux security options: user and group, privilege,
  capabilities, read-only root filesystem, seccomp and AppArmor profiles. → [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **Selector**: see Label selector.
- **Self-healing**: Kubernetes restarting failed containers, replacing Pods and rescheduling work from dead nodes without
  human help. → [0.03](../level-0-foundations/0.03-containers.md), [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Self-signed certificate**: a certificate signed by its own key instead of a CA. Clients do not trust it unless told
  to. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **SELinux**: a Linux Security Module that labels every process and file and controls access by label, used on Red Hat
  family systems. → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **Semantic versioning**: version numbers in the form MAJOR.MINOR.PATCH. → [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)
- **Sentry**: see gVisor.
- **Server-side apply**: `kubectl apply --server-side`: the API server merges your manifest into the live object and
  records which tool owns each field (field management). → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **Service**: a stable virtual IP and DNS name in front of a changing set of Pods chosen by a label selector, with load
  balancing between them. Types: ClusterIP, NodePort, LoadBalancer, ExternalName, plus headless. → [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **Service mesh**: an infrastructure layer (Istio, Linkerd) that handles traffic between services, adding mTLS,
  retries, routing and telemetry, usually through proxies. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **ServiceAccount**: an identity for processes in Pods. Each namespace has a `default` ServiceAccount, and Pods get a
  short-lived token for it automatically unless that is turned off. → [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)
- **ServiceAccount token (bound / projected)**: the JWT a Pod uses to call the API. Modern tokens come from the
  TokenRequest API: they expire (one hour by default, refreshed by the kubelet), name an audience and are bound to the
  Pod. Old Secret-based tokens never expired. → [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)
- **ServiceCIDR**: the API object that shows (and can extend) the IP range Services get ClusterIPs from. → [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Session affinity**: sending all requests from one client to the same backend, in Kubernetes with
  `sessionAffinity: ClientIP`. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **setuid / setgid / sticky bit**: special file permission bits. setuid runs a program as its file's owner (often root);
  setgid does the same for the group, or on a directory makes new files inherit its group; the sticky bit on a directory
  (like `/tmp`) lets only a file's owner delete it. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Shebang**: the first line of a script, such as `#!/bin/bash`, which names the interpreter. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Shell / shell script**: the shell is the program that reads and runs your commands (bash, zsh); a shell script is a
  file of commands it runs in order. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Shim**: a small process between containerd and each container (`containerd-shim-runc-v2`) that keeps the container
  running if containerd restarts. → [0.03](../level-0-foundations/0.03-containers.md)
- **Sidecar**: a helper container next to the app container in the same Pod, such as a log shipper or proxy. See native
  sidecar. → [1.03](../level-1-fundamentals/1.03-pods.md), [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **Signal / SIGTERM / SIGKILL**: a signal is a message the kernel delivers to a process. SIGTERM (15) asks a process to
  stop cleanly; SIGKILL (9) ends it at once and cannot be caught. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **SIGs (special interest groups)**: the groups that own areas of the Kubernetes project, such as SIG Network or SIG
  Auth. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Sigstore**: an open source project for signing software, made up of cosign, Fulcio and Rekor. → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **SLI, SLO and error budget**: a service level indicator is a measured value (such as the share of successful requests),
  an objective is the target for it, and the error budget is how much failure the target allows. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Smoke test**: a quick "does it work at all?" check, such as running an app and reaching it over the network
  right after building a cluster. → [0.05](../level-0-foundations/0.05-lab-setup.md)
- **Snapshot (etcd)**: a point-in-time backup file of etcd's data, taken with `etcdctl snapshot save` and restored with
  `etcdutl snapshot restore` into a new data directory. → [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)
- **SNAT (source NAT)**: rewriting a packet's source address, for example when Pod traffic leaves the node. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md),
  [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **SNI (Server Name Indication)**: the TLS extension in which the client says which hostname it wants, so one IP and port
  can serve many certificates. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)
- **Socket / Unix socket**: an endpoint for communication between processes. A Unix socket is a file-like endpoint on the
  local machine, such as `/run/containerd/containerd.sock`. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [1.11](../level-1-fundamentals/1.11-project-deploy-a-real-app.md)
- **Spaced repetition**: reviewing material at growing intervals so it moves into long-term memory. → [00](../00-start-here/00-welcome.md)
- **SPDX**: an SBOM format from the Linux Foundation. → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **SPIFFE, SPIFFE ID, SVID and SPIRE**: SPIFFE is a standard for workload identity; a SPIFFE ID names a workload
  (`spiffe://cluster.local/ns/shop/sa/web`); an SVID is the certificate that carries it; SPIRE is a system that issues
  them. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **SRV record**: a DNS record that gives the host and port for a named service. Kubernetes creates them for named
  Service ports. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **`ss`**: a tool that lists sockets; `ss -tulnp` shows which processes listen on which TCP and UDP ports. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md),
  [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **SSH (Secure Shell)**: the encrypted protocol for logging in to remote machines; `ssh` connects, `scp` copies files,
  and key pairs replace passwords. The host key fingerprint proves you reached the right server. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **SSRF (server-side request forgery)**: an attack that tricks a server into making requests for the attacker, for
  example to the cloud metadata service. → [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **Stacked etcd**: see External etcd / stacked etcd.
- **Startup probe**: a check for slow-starting containers. Liveness and readiness probes wait until it succeeds once.
  → [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **StatefulSet**: a workload for stateful apps that gives each Pod a stable name with an ordinal (`db-0`, `db-1`), a
  stable DNS name through its governing Service, and its own PVC from `volumeClaimTemplates`. → [1.09](../level-1-fundamentals/1.09-workload-types.md), [2.13](../level-2-cka/2.13-storage.md)
- **Static analysis**: checking code, Dockerfiles or manifests for problems without running them (Kubesec, KubeLinter,
  Trivy config, hadolint). → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Static Pod**: a Pod the kubelet runs directly from a manifest file in its `staticPodPath` (`/etc/kubernetes/manifests`
  on kubeadm). The control plane on kubeadm clusters runs this way. → [1.03](../level-1-fundamentals/1.03-pods.md), [2.01](../level-2-cka/2.01-cluster-architecture.md)
- **Static provisioning**: an admin creates PersistentVolumes by hand in advance, and PVCs bind to them. → [1.08](../level-1-fundamentals/1.08-storage-basics.md),
  [2.13](../level-2-cka/2.13-storage.md)
- **Status / spec**: `spec` is the desired state you write; `status` is the observed state that controllers write. Never
  put `status` in your own manifests. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **stdin / stdout / stderr**: a process's standard input, standard output and standard error streams. Container logs
  are what the app writes to stdout and stderr. `>` redirects stdout to a file; `2>` redirects stderr. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **StorageClass**: an object that describes a kind of storage (its provisioner and parameters) for dynamic
  provisioning. It also sets `reclaimPolicy`, `volumeBindingMode` and `allowVolumeExpansion`. → [1.08](../level-1-fundamentals/1.08-storage-basics.md), [2.13](../level-2-cka/2.13-storage.md)
- **Strategic merge patch**: see JSON Patch / JSON Merge Patch / strategic merge patch.
- **STRIDE**: a threat-modeling checklist: Spoofing, Tampering, Repudiation, Information disclosure, Denial of service and
  Elevation of privilege. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)
- **Subject / Issuer (certificate)**: the subject is who the certificate belongs to; the issuer is the CA that signed it.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **SubjectAccessReview**: an API request that asks "may this user do this?". The kubelet uses one when its
  authorization mode is `Webhook`, and `kubectl auth can-i` uses a related review. → [3.01](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **Subnet / netmask / prefix length**: a subnet is a block of IP addresses; the prefix length (`/24`) or netmask
  (`255.255.255.0`) says how many leading bits are the network part. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Subresource**: a part of a resource with its own API path and permissions, such as `pods/log`, `pods/exec`,
  `pods/eviction`, `deployments/scale` or `pods/resize`. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **Success policy**: a field for Indexed Jobs (`successPolicy`) that marks the Job successful when chosen indexes
  succeed, before all have finished. → [1.09](../level-1-fundamentals/1.09-workload-types.md)
- **sudo**: runs one command as root (or another user) after checking `/etc/sudoers`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Supply chain security**: protecting everything that goes into a running workload: base images, dependencies, build
  systems, registries and deployment, with tools such as SBOMs, scanning and signing. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md), [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **Swap**: disk space used as extra memory. kubeadm expects swap to be off unless you configure the kubelet's swap
  support. → [0.05](../level-0-foundations/0.05-lab-setup.md), [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **Syft**: Anchore's SBOM generator, the course's main SBOM tool alongside Trivy. → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **Symbolic link**: a file that points to another path (`ln -s target link`). → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Syscall (system call)**: a request from a program to the kernel, such as `open`, `read`, `connect` or `execve`.
  seccomp filters them and Falco watches them. → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md), [3.14](../level-3-cks/3.14-runtime-security-with-falco.md)
- **`system:masters`**: a group that bypasses RBAC completely. On kubeadm clusters only the emergency
  `/etc/kubernetes/super-admin.conf` credential is in it. → [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **systemd-resolved**: Ubuntu's local DNS stub resolver, listening on `127.0.0.53`. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **systemd / unit / `systemctl`**: systemd is the init system and service manager; a unit (such as `kubelet.service`)
  describes one service; `systemctl` starts, stops, enables and inspects units. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **SystemdCgroup**: the containerd setting (`SystemdCgroup = true`) that makes runc use the systemd cgroup driver, as
  kubeadm nodes require. → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md)
- **systrap**: gVisor's default way of catching syscalls, using seccomp traps. → [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)

## T

- **Tag**: a readable, movable label on an image, such as `nginx:1.30`. The same tag can later point to a different
  image, so security-sensitive work pins the digest. → [0.03](../level-0-foundations/0.03-containers.md), [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)
- **Taint / toleration**: a taint on a node repels Pods (`key=value:Effect`); a toleration on a Pod lets it ignore that
  taint. A toleration is permission, not attraction. The control-plane taint keeps ordinary Pods off control-plane
  nodes. → [0.05](../level-0-foundations/0.05-lab-setup.md), [2.08](../level-2-cka/2.08-scheduling.md)
- **TCP**: the reliable, connection-based transport protocol, which starts every connection with a three-way handshake
  (SYN, SYN-ACK, ACK). → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Terminal**: the window where you type shell commands. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Terminating**: the state of an object that is being deleted. A Pod waits for its grace period; a namespace or other
  object waits for its finalizers. → [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md)
- **Threat modeling**: thinking through who might attack a system, how, and what they could reach, to decide which
  defenses matter most. → [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md)
- **Throttling**: see CPU throttling.
- **Tigera operator**: the operator that installs and upgrades Calico (Tigera is the company behind Calico). → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md),
  [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **TLS passthrough**: a proxy forwards encrypted traffic without decrypting it, so the backend terminates TLS. → [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)
- **TLS Secret**: a Secret of type `kubernetes.io/tls` with `tls.crt` and `tls.key`, created with
  `kubectl create secret tls`. → [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)
- **TLS termination**: decrypting TLS at a proxy (an Ingress controller or Gateway) and forwarding plain or re-encrypted
  traffic to the backend. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)
- **TLS (Transport Layer Security)**: the protocol that encrypts connections and proves the server's identity with a
  certificate. HTTPS is HTTP over TLS. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **tmpfs**: a filesystem stored in RAM. Secret volumes and `emptyDir` with `medium: Memory` use it. → [0.03](../level-0-foundations/0.03-containers.md), [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md)
- **TokenRequest API**: the API that issues short-lived, audience-bound ServiceAccount tokens (`kubectl create token`).
  → [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md)
- **TokenReview**: an API request that asks the API server whether a token is valid and who it belongs to. The kubelet
  uses it for webhook authentication. → [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **TOML**: a configuration file format used by containerd (`/etc/containerd/config.toml`). → [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md)
- **Topology domain / topologyKey**: a group of nodes that share a label value, such as one zone
  (`topology.kubernetes.io/zone`) or one node (`kubernetes.io/hostname`). Affinity and spread rules work per domain.
  → [2.08](../level-2-cka/2.08-scheduling.md)
- **Topology spread constraints**: Pod rules that spread replicas evenly across topology domains, with `maxSkew` as the
  allowed imbalance. → [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md), [2.08](../level-2-cka/2.08-scheduling.md)
- **Traefik**: a reverse proxy and Ingress and Gateway API controller. → [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md)
- **Trivy**: Aqua Security's scanner for vulnerabilities in images and filesystems, misconfigurations in IaC and
  manifests, and running clusters; it also produces SBOMs. Always install a pinned version, after the 2026 supply-chain
  incident. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md), [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **TTL (time to live)**: how long a DNS answer may be cached; also the hop counter in an IP packet. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **Typha**: a Calico component that relays datastore updates to every `calico-node`, so they do not all load the API
  server. → [3.05](../level-3-cks/3.05-host-os-hardening.md)

## U

- **UDP**: the connectionless transport protocol: fast, no handshake, no delivery guarantee. DNS mostly uses it.
  → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **ufw (Uncomplicated Firewall)**: Ubuntu's simple front end for the host firewall. Allow SSH before you enable it.
  → [3.05](../level-3-cks/3.05-host-os-hardening.md)
- **UID / GID**: the numeric user ID and group ID the kernel uses for permissions. UID 0 is root. → [0.01](../level-0-foundations/0.01-linux-command-line.md), [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md)
- **umask**: the setting that removes permission bits from newly created files, for example `022`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Unconfined**: running without an AppArmor or seccomp profile. See RuntimeDefault / Unconfined. → [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md)
- **Union filesystem**: a filesystem that stacks several directories into one view; overlayfs is the one containers use.
  → [0.03](../level-0-foundations/0.03-containers.md)
- **USER (Dockerfile)**: the Dockerfile instruction that sets which user the container runs as. Use a numeric UID so
  Kubernetes can verify `runAsNonRoot`. → [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md)

## V

- **Vagrant / VirtualBox**: Vagrant creates VMs from a `Vagrantfile`; VirtualBox is a free hypervisor it can use. One
  option for the lab VMs. → [0.05](../level-0-foundations/0.05-lab-setup.md)
- **ValidatingAdmissionPolicy (VAP)**: built-in admission policies written in CEL (GA since v1.30), applied with a
  ValidatingAdmissionPolicyBinding. They reject bad objects without running a webhook, for example images tagged
  `:latest`. → [2.01](../level-2-cka/2.01-cluster-architecture.md), [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **ValidatingPolicy (Kyverno)**: Kyverno's CEL-based validation policy type (`policies.kyverno.io/v1`), which replaces
  the removed `ClusterPolicy`. → [3.13](../level-3-cks/3.13-admission-control-and-policy.md)
- **Values (Helm)**: the settings a chart's templates read, overridden with `--set` or `-f values.yaml`. → [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md)
- **Velero**: a backup tool that saves Kubernetes objects and volume data to object storage and restores them. → [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)
- **Verbs**: the actions in the Kubernetes API and RBAC: `get`, `list`, `watch`, `create`, `update`, `patch`,
  `delete`, `deletecollection`, plus special ones such as `impersonate`, `bind` and `escalate`. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md), [2.03](../level-2-cka/2.03-authentication-rbac.md)
- **Version skew policy**: the rules for which component versions may run together. For example, the kubelet may be up
  to three minor versions older than kube-apiserver but never newer, and you upgrade the control plane first.
  → [0.05](../level-0-foundations/0.05-lab-setup.md), [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)
- **VerticalPodAutoscaler (VPA)**: an add-on that recommends or sets container requests from observed usage. Its parts
  are the Recommender, the Updater and an admission controller. → [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md)
- **veth pair**: two virtual network interfaces joined like a cable; one end sits in the Pod's network namespace and the
  other on the node. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)
- **Virtual filesystem**: a filesystem the kernel generates in memory, such as `/proc` and `/sys`. → [0.01](../level-0-foundations/0.01-linux-command-line.md)
- **Virtual IP (VIP)**: an IP address that no single machine owns, such as a Service's ClusterIP, which exists only as
  kube-proxy rules. You cannot ping it. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md), [1.06](../level-1-fundamentals/1.06-services-and-dns.md)
- **Virtual machine (VM)**: a complete computer simulated by a hypervisor, with its own kernel. → [0.03](../level-0-foundations/0.03-containers.md), [0.05](../level-0-foundations/0.05-lab-setup.md)
- **Volume**: storage mounted into a Pod's containers. Some types last only as long as the Pod (emptyDir); others are
  persistent (PVCs). → [1.08](../level-1-fundamentals/1.08-storage-basics.md)
- **VolumeAttributesClass**: an object (GA since v1.34) that lets you change a volume's performance settings, such as
  IOPS, after creation, with CSI drivers that support it. → [2.13](../level-2-cka/2.13-storage.md)
- **volumeBindingMode**: a StorageClass field. `WaitForFirstConsumer` delays creating and binding the volume until a Pod
  that uses the PVC is scheduled, so the volume lands where the Pod runs; `Immediate` binds at once. → [2.13](../level-2-cka/2.13-storage.md)
- **volumeClaimTemplates**: the StatefulSet field that creates one PVC per Pod. Those PVCs are kept when Pods or the
  StatefulSet are deleted, by default. → [1.09](../level-1-fundamentals/1.09-workload-types.md), [2.13](../level-2-cka/2.13-storage.md)
- **VolumeSnapshot**: an object that takes a point-in-time copy of a PVC, with a CSI driver and snapshot controller that
  support it. → [2.13](../level-2-cka/2.13-storage.md)
- **VSCodium**: an editor available in the exam's remote desktop as an alternative to vim and nano. → [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md), [4.01](../level-4-beyond/4.01-exam-day-playbook.md)
- **Vulnerability**: a flaw that an attacker could exploit. Public ones get CVE IDs and severity ratings (LOW to
  CRITICAL). → [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md)
- **VXLAN**: an overlay protocol that wraps layer-2 frames in UDP (port 4789) to carry Pod traffic between nodes.
  → [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md), [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md)

## W

- **WAL (write-ahead log)**: etcd's log of changes, written before they are applied, so data survives a crash.
  → [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)
- **Watch**: a long-running API request that streams changes to objects as they happen. Controllers and kubelets use
  watches instead of polling. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Watch cache**: kube-apiserver's in-memory copy of recent objects that serves watches and lists without asking etcd
  every time. → [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md)
- **Waypoint proxy**: an optional Envoy proxy in Istio ambient mode that adds layer-7 features for a namespace or service.
  → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **Webhook (authentication and authorization)**: the API server or kubelet can ask an external HTTPS service to check a
  token or decide a request. The hardened kubelet uses `authorization.mode: Webhook`. → [2.03](../level-2-cka/2.03-authentication-rbac.md), [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md)
- **WireGuard**: a modern, simple VPN protocol. Cilium can use it to encrypt all Pod traffic between nodes. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **Wolfi**: see Chainguard Containers and Wolfi.
- **Worker node**: a node that runs application Pods, as opposed to a control-plane node. → [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md)
- **Workload resource**: an object that creates and manages Pods for you: Deployment, ReplicaSet, StatefulSet,
  DaemonSet, Job or CronJob. → [1.09](../level-1-fundamentals/1.09-workload-types.md)
- **WSL2 (Windows Subsystem for Linux 2)**: a real Linux kernel running inside Windows, used for the course's tools on
  Windows. → [0.05](../level-0-foundations/0.05-lab-setup.md)

## X

- **X.509**: the standard format of TLS certificates. → [0.02](../level-0-foundations/0.02-networking-fundamentals.md)
- **xDS**: the set of APIs Envoy proxies use to receive their configuration from a control plane such as istiod.
  → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)

## Y

- **YAML**: a human-friendly data format based on indentation, used for almost every Kubernetes manifest. Indent with
  spaces only, and put a space after every colon. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **YAML 1.1 vs 1.2**: Kubernetes parses manifests with YAML 1.1 rules, where unquoted values such as `yes`, `no`, `on`
  and `off` become booleans. Quote values that must be strings. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)
- **yq**: a YAML processor like jq. Two different programs share the name; the course means mikefarah/yq v4. → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md)

## Z

- **Zero trust**: never trusting traffic just because it comes from inside the network: deny by default and allow only
  what is verified and needed. → [2.12](../level-2-cka/2.12-network-policies.md), [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)
- **zsh**: an alternative shell, the default on macOS. → [0.05](../level-0-foundations/0.05-lab-setup.md)
- **ztunnel**: the per-node proxy (a DaemonSet) in Istio ambient mode that provides layer-4 mTLS for every Pod on the
  node. → [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md)

## Module key

| Module | Title |
|---|---|
| [00](../00-start-here/00-welcome.md) | Welcome: How This Course Works |
| [0.01](../level-0-foundations/0.01-linux-command-line.md) | The Linux Command Line |
| [0.02](../level-0-foundations/0.02-networking-fundamentals.md) | Networking Fundamentals |
| [0.03](../level-0-foundations/0.03-containers.md) | Containers |
| [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md) | YAML, JSON and APIs |
| [0.05](../level-0-foundations/0.05-lab-setup.md) | Setting Up Your Kubernetes Lab |
| [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md) | What Is Kubernetes? |
| [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md) | kubectl and Your First Cluster |
| [1.03](../level-1-fundamentals/1.03-pods.md) | Pods |
| [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md) | Labels, Selectors, Annotations and Namespaces |
| [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md) | Deployments and Rollouts |
| [1.06](../level-1-fundamentals/1.06-services-and-dns.md) | Services and DNS |
| [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md) | ConfigMaps and Secrets |
| [1.08](../level-1-fundamentals/1.08-storage-basics.md) | Storage Basics |
| [1.09](../level-1-fundamentals/1.09-workload-types.md) | Workload Types: Jobs, CronJobs, DaemonSets and StatefulSets |
| [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md) | Health, Resources and App Reliability |
| [1.11](../level-1-fundamentals/1.11-project-deploy-a-real-app.md) | Project: Deploy a Real App |
| [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) | The CKA Exam and Your Exam Shell |
| [2.01](../level-2-cka/2.01-cluster-architecture.md) | Cluster Architecture: Inside the Control Plane and the Nodes |
| [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md) | Building a Cluster with kubeadm |
| [2.03](../level-2-cka/2.03-authentication-rbac.md) | Authentication & RBAC |
| [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md) | Cluster Upgrades and Node Maintenance |
| [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md) | etcd Backup and Restore |
| [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md) | Helm, Kustomize, and CRDs |
| [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md) | Workloads, Configuration and Disruption Budgets |
| [2.08](../level-2-cka/2.08-scheduling.md) | Scheduling |
| [2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md) | Autoscaling & Solved Lab 2 |
| [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md) | Cluster Networking, Services & DNS |
| [2.11](../level-2-cka/2.11-ingress-and-gateway-api.md) | Ingress & Gateway API |
| [2.12](../level-2-cka/2.12-network-policies.md) | Network Policies |
| [2.13](../level-2-cka/2.13-storage.md) | Storage |
| [2.14](../level-2-cka/2.14-troubleshooting-methodology.md) | Troubleshooting Methodology |
| [2.15](../level-2-cka/2.15-troubleshooting-labs.md) | Troubleshooting Labs |
| [2.16](../level-2-cka/2.16-cka-mock-exam.md) | CKA Mock Exam |
| [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md) | The CKS Exam and the Security Mindset |
| [3.01](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md) | CIS Benchmarks and kube-bench |
| [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md) | Control Plane and Kubelet Hardening |
| [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md) | ServiceAccounts and RBAC Minimization |
| [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md) | Platform Binaries & Ingress TLS |
| [3.05](../level-3-cks/3.05-host-os-hardening.md) | Host OS Hardening |
| [3.06](../level-3-cks/3.06-apparmor-and-seccomp.md) | AppArmor, seccomp and Linux capabilities |
| [3.07](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md) | Sandboxed Runtimes: gVisor and Kata Containers |
| [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md) | Pod Security Standards and securityContext |
| [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md) | Secrets Encryption at Rest |
| [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md) | Pod-to-Pod Encryption: mTLS, Service Mesh and Cilium |
| [3.11](../level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md) | Minimal Images and Dockerfile Hardening |
| [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md) | Image Scanning, SBOMs and Image Signing |
| [3.13](../level-3-cks/3.13-admission-control-and-policy.md) | Admission Control and Policy |
| [3.14](../level-3-cks/3.14-runtime-security-with-falco.md) | Runtime security with Falco |
| [3.15](../level-3-cks/3.15-audit-logging.md) | Kubernetes API Audit Logging |
| [3.16](../level-3-cks/3.16-cks-mock-exam.md) | CKS Mock Exam |
| [4.01](../level-4-beyond/4.01-exam-day-playbook.md) | Exam-Day Playbook |
| [4.02](../level-4-beyond/4.02-study-roadmap.md) | Study Roadmap: From Zero to CKA and CKS |
| [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md) | Production Kubernetes and your career |
