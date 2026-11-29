# KEY DECISIONS — read fully before writing (course-wide conventions)

## Versions this course targets (as of 2026-11-28)
- Kubernetes: written and tested against **v1.37** (latest patch v1.37.3; v1.38 due 2026-12-16). CKA and CKS exams currently
  run v1.37. Write version-neutral where practical ("v1.37 at the time of writing — check the LF exam page") and show how
  to look up the current version (`curl -L -s https://dl.k8s.io/release/stable.txt`).
- Package versions: `1.37.3-1.1` format; use the docs' wildcard form `kubeadm='1.37.x-*'` in upgrade labs, and ALWAYS
  change `/etc/apt/sources.list.d/kubernetes.list` to the next minor before `apt-cache madison` when crossing a minor.
  Upgrade labs go v1.36 → v1.37.
- containerd 2.x (Docker's `containerd.io` 2.4.x package or upstream), config version 3, `SystemdCgroup = true` under
  `[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runc.options]`; do not hand-set kubelet cgroupDriver.
  Sysctl: only `net.ipv4.ip_forward = 1` is officially required (br_netfilter/overlay = "some CNIs/legacy guides").
- etcd: kubeadm 1.37 ships etcd 3.7 → `etcdctl snapshot save` for backup, `etcdutl snapshot status|restore` for the rest.
- kind v0.33.0 (node image v1.37.0, pin by digest per its release notes when giving a config), Helm 4.x, kubectl v1.37.
- CNI on kubeadm VMs: Calico v3.33.1 (operator install; use `kubectl create`). On kind: default kindnet (enforces
  NetworkPolicy since kind v0.24). Cilium 1.20.5 as the alternative.
- Gateway API v1.7.0 (standard channel; apply CRDs with `--server-side`). Implementation in labs: **Envoy Gateway v1.10.0**
  (`helm install eg oci://docker.io/envoyproxy/gateway-helm --version v1.10.0 -n envoy-gateway-system --create-namespace`,
  bundles CRDs — install CRDs one way only), reach it on kind with `kubectl port-forward` to the generated envoy service.
  ReferenceGrant: `gateway.networking.k8s.io/v1beta1`. Listener `allowedRoutes.namespaces.from` defaults to `Same`.
- ingress-nginx is RETIRED (archived March 2026). Ingress API itself is GA and frozen, not deprecated. Teach Ingress
  concepts controller-neutrally; teach Gateway API as the forward path.
- metrics-server on kind needs `--kubelet-insecure-tls` (lab only; mention it's a CKS anti-pattern in production).
- Security tools: Trivy v0.76.x (never `curl | sh` unpinned; mention the 2026 trivy supply-chain incident from FACTS),
  Falco 0.45.x (driver modern_ebpf default; legacy `ebpf` driver removed in 0.44; rules in /etc/falco/falco_rules.local.yaml
  or /etc/falco/rules.d/), kube-bench v0.16.0 (pass `--benchmark cis-1.12` explicitly on 1.35+), cosign v3, syft,
  Kubesec v2 (low activity) + KubeLinter (both in CKS curriculum), Kyverno 1.20 (CEL ValidatingPolicy — legacy
  ClusterPolicy removed), Gatekeeper v3.23, gVisor (github.com/gvisor/gvisor, containerd 2.x config), Istio 1.32,
  ValidatingAdmissionPolicy (GA 1.30) as the modern built-in policy; ImagePolicyWebhook = exam-relevant legacy.
- Encryption at rest: KMS v2 is the recommended production provider; aescbc/aesgcm are "not recommended" by the docs but
  still fine for learning and still appear in official how-tos. Say this explicitly. Prefer `secretbox` or aescbc in labs
  with that caveat.

## Images (pin these; never :latest)
- `nginx:1.30` (Debian-based, includes curl), `busybox:1.37` (NO curl — use `wget -qO-` / `nc -zv`),
  `nginx/nginx-unprivileged:1.30` (UID 101, port 8080, needs writable `/tmp` emptyDir when readOnlyRootFilesystem),
  `gcr.io/distroless/static-debian13:nonroot` (UID 65532), `golang:1.25-alpine` or newer per FACTS,
  `nicolaka/netshoot:v0.17` (debugging; needs baseline/privileged namespace), `registry.k8s.io/e2e-test-images/agnhost:2.67`,
  `redis:8` / `postgres:18` only if FACTS confirms; otherwise check Docker Hub before using.
- `kubectl run tmp --rm -it --restart=Never --image=busybox:1.37 -- sh` (the --rm needs -i).

## Lab environments & naming
- Level 0–1: kind on the learner's computer (3-node config: 1 control-plane + 2 workers, cluster name `course`,
  context `kind-course`). Windows learners use WSL2 + Docker Desktop (or Docker Engine inside WSL).
- Level 2–3 node-level labs: 3 Ubuntu 24.04 VMs named `controlplane`, `worker-1`, `worker-2` (Multipass 1.17+ or
  Vagrant/VirtualBox, or cloud VMs). Give a "Doing this on kind" note when the step works inside a kind node container
  (`docker exec -it course-control-plane bash`; kind nodes run kubelet under systemd and static pods in
  /etc/kubernetes/manifests). Free browser alternative: Killercoda (killercoda.com/cka, killercoda.com/cks).
  Play with Kubernetes is retired — never mention it as available.
- Use `kubectl get endpointslice -l kubernetes.io/service-name=<svc>` (Endpoints is deprecated-with-warning since 1.33).
- `kubectl autoscale ... --cpu=65%` (the `--cpu-percent` flag is deprecated since 1.34). HPA YAML: autoscaling/v2.
- Native sidecars (init container with `restartPolicy: Always`) GA since 1.33; in-place pod resize GA since 1.35
  (`kubectl patch --subresource resize`). kube-proxy: iptables default, nftables GA, ipvs deprecated.

## Exam facts (from FACTS; do not hard-code a passing score as official unless FACTS cites it)
- CKA weights: Troubleshooting 30, Cluster Architecture/Installation & Configuration 25, Services & Networking 20,
  Workloads & Scheduling 15, Storage 10. CKS: Cluster Setup 15, Cluster Hardening 15, System Hardening 10,
  Minimize Microservice Vulnerabilities 20, Supply Chain Security 20, Monitoring/Logging/Runtime Security 20.
- 2 hours, 15–20 tasks, remote desktop; current exam flow: each task tells you to `ssh` to a specific host where kubectl,
  `k` alias and completion exist — still also run any `kubectl config use-context` the task shows. Allowed docs: see FACTS.
- Validity 2 years. CKS requires having passed CKA. Prices change — link the LF page with "as of Nov 2026".

## Source-PDF mapping
- Every PDF concept/lab/capstone must appear, corrected per ERRATA.md. Mention in a short note "Updated from the source
  guide:" when a correction materially changes a step (so learners comparing with the PDF understand why).

## Author warnings collected by research (verbatim)

- v1.38.0 is planned for 2026-12-16, less than 3 weeks away. LF typically moves CKA/CKS to the new minor 4-8 weeks after a release, so v1.38 exams likely start around Jan-Feb 2027. Write version-neutral text (e.g. '1.XX.y-1.1', 'v1.37 at time of writing') and tell learners to check the LF exam page.
- v1.38 will make the kubelet require the CRI RuntimeConfig RPC for the cgroup driver: the cgroupDriver field is rejected unless LegacyCgroupDriverFallback is set, and kubeadm stops setting cgroupDriver: systemd. Install chapters should use containerd 2.x and not hand-set cgroupDriver in KubeletConfiguration. Source: the v1.38 sneak peek, which may change.
- Do NOT teach the old 'modprobe overlay/br_netfilter + net.bridge.bridge-nf-call-iptables' block as an official requirement. The current kubernetes.io container-runtimes page only requires net.ipv4.ip_forward=1. If the source PDF has the old block, mark it as 'often needed by some CNIs / legacy guides'.
- Ubuntu 24.04 apt gives containerd 2.2.1 (noble-updates; the noble release pocket is 1.7.12). containerd 2.2 went EOL on 2026-11-06 and is not in containerd's recommended list for K8s 1.37 (2.3+/2.4+). Docker's repo ships containerd.io 2.4.2. Recommend Docker's containerd.io or upstream binaries, and explain the 'cri' disabled_plugins pitfall of packaged configs.
- containerd 1.x (including 1.7.x from older guides) is unsupported from K8s 1.36. Any containerd config using the 1.x plugin path [plugins."io.containerd.grpc.v1.cri"...] is wrong for containerd 2.x, which uses [plugins.'io.containerd.cri.v1.runtime'...] with config version 3.
- etcdctl 'snapshot status' and 'snapshot restore' were REMOVED in etcd v3.6.0 (2025-05-15), and kubeadm 1.37 deploys etcd 3.7.0. Teach etcdutl for status/restore and etcdctl only for 'snapshot save'. kubernetes.io still says 'slated for removal from v3.6', which is outdated. On the exam, use whichever binary is provided, but expect etcdutl.
- 'kubectl get endpoints' now prints a deprecation warning (v1.33+). Teach EndpointSlice first ('kubectl get endpointslice -l kubernetes.io/service-name=<svc>'), and mention Endpoints only as legacy.
- 'kubectl autoscale --cpu-percent' has been deprecated since v1.34. Use '--cpu=80%' (and '--memory'). Older PDFs and exam dumps use --cpu-percent.
- 'kubectl run -f/--filename' is deprecated in v1.37.
- kube-proxy ipvs mode is deprecated (v1.35), expected to be disabled by default in v1.40 and removed in v1.43. Teach nftables/iptables and present ipvs as legacy.
- cgroup v1: the kubelet refuses to start on cgroup v1 by default since v1.35 (failCgroupV1: true). Any lab on old distros (CentOS 7, Ubuntu 20.04 with v1) will fail.
- The gitRepo volume is permanently disabled since v1.36. Remove any gitRepo examples and use an initContainer with git-sync instead.
- Service .spec.externalIPs is deprecated since v1.36 (removal planned v1.43, CVE-2020-8554). This is relevant to the CKS networking/security chapters.
- Ingress NGINX (kubernetes/ingress-nginx) has been retired and its repo archived (March 2026). Ingress examples should note this and teach Gateway API (latest v1.7.0, 2026-10-29) as the forward path. The Ingress API object itself is still served.
- Static Pods may no longer reference Secrets/ConfigMaps (rejected since v1.37, opt-out gate removed).
- Native sidecars (initContainers with restartPolicy: Always) have been GA since v1.33. In-place pod resize has been GA since v1.35 and uses 'kubectl patch --subresource resize' (kubectl >= 1.32). Older material calling these alpha/beta is stale.
- pkgs.k8s.io repos are per-minor. Upgrade labs MUST edit /etc/apt/sources.list.d/kubernetes.list (e.g. /v1.36/ -> /v1.37/) before 'apt-cache madison kubeadm', or the new minor will not appear. The legacy apt.kubernetes.io repo has been frozen since 2023-09-13. Package versions look like 1.37.3-1.1 (one-off exception: 1.36.2-2.1), so use the wildcard 'kubeadm=1.37.x-*' form from the docs.
- kubernetes.io/releases currently lags: it shows 1.37.2 as latest, while 1.37.3 / 1.36.7 / 1.35.11 were released 2026-11-25 (dl.k8s.io stable.txt and pkgs.k8s.io). The 'Released' column shows target dates. Cite dl.k8s.io or GitHub for exact dates.
- The LF CKA page still links CKA_Curriculum_v1.35.pdf, but cncf/curriculum has CKA_Curriculum_v1.37.pdf (2026-10-15) and 'CKS_Curriculum v1.37.pdf' (2026-11-03). Link the GitHub repo.
- No CKA/CKS passing score is stated on the LF pages fetched. Do not hard-code a passing percentage without another source.
- Not fully verified: whether the default config from 'containerd config default' in containerd 2.4 contains an explicit 'SystemdCgroup = false' line for sed to flip. Tell learners to check the file after editing.


- Kubernetes v1.38.0 is planned for 2026-12-16 (SIG Release). LF moves the exam to a new minor version within about 4-8 weeks, so the exam and curriculum will likely become v1.38 in roughly January-February 2027. Write 'current exam version: check docs.linuxfoundation.org FAQ' rather than hard-coding 1.37 everywhere.
- The LF CKA product page still links to CKA_Curriculum_v1.35.pdf, while GitHub has v1.37. Their competency text is identical, so this is a stale link, not a content change. Cite the GitHub file.
- The official PDF names the networking domain 'Servicing and Networking' (a typo carried over); the LF web page says 'Services & Networking'. Use 'Services & Networking' in the course and mention the PDF wording once.
- Many older prep materials predate the 2025-02-18 competency change. That change added Helm and Kustomize, CRDs and operators, CNI/CSI/CRI extension interfaces, workload autoscaling, Gateway API, HA control plane and Pod admission. Do not reuse pre-2025 question banks without checking them.
- The pre-2025 exam had tasks starting with 'kubectl config use-context'. The current environment instead makes you ssh to a designated host per task, and kubectl, the k alias, autocompletion, yq, curl, wget and man exist only on those SSH hosts, not on 'base'. Do not teach the old context-switch-only workflow as the exam flow.
- Do not promise jq, tmux, or a pre-set 'alias k' plus 'export do=...' setup on base. Only the tools listed for SSH hosts are documented. Students may set their own aliases (e.g. export do='--dry-run=client -o yaml') in each host's shell.
- Allowed docs for CKA include https://gateway-api.sigs.k8s.io (CKA only) and helm.sh/docs. Do not tell students that github.com or discuss.kubernetes.io are allowed; they are not on the list.
- CKA-SINGLE registrations do NOT include the killer.sh simulator or a retake. State this when advising students on what to buy.
- Prices ($445 exam only; bundles $625 and $645) change often and LF runs frequent discounts. Present them as of 2026-11-28 and link the LF page.
- The CARE program (CKS earned or recertified on or after 2026-06-18 renews CKA) is new. Older guides that say 'CKA must be renewed by retaking CKA' are incomplete.
- Certification validity is 2 years for anything earned on or after 2024-04-01 (3 years only for CKA/CKAD earned earlier). Old guides citing 3 years are outdated.
- The exam has 15-20 tasks in 120 minutes and the timer never pauses (not for breaks, not for disconnects). Teach time management: skip and flag heavy tasks, partial work may earn partial credit (LF does not document partial credit explicitly, so mark that as unverified).
- VSCodium is now available in the exam remote desktop as an alternative editor and terminal (no extensions). Older guides mention only vim/nano in the terminal.
- Weightings in some 2026 third-party blogs (e.g. sailor.sh) conflict with the official PDF. Use only the 10/30/15/25/20 split from cncf/curriculum.


- Sources disagree on domain weights. The cncf/curriculum cks/README.md (last changed 2025-11-28) still shows the OLD pre-Oct-2024 weights (Cluster Setup 10%, System Hardening 15%). The official PDF and the LF page show Cluster Setup 15%, Cluster Hardening 15%, System Hardening 10% and 20% each for the other three. Use the PDF/LF weights.
- Trivy, AppArmor, kube-bench, Kubesec, KubeLinter and gVisor docs are NOT in the CKS allowed-resources list. Many third-party guides say otherwise. Teach the syntax of these tools so students do not rely on looking it up. They may only get links through the task's Quick Reference box.
- 'Scan images for known vulnerabilities' is no longer a separate competency since 2024-10-15. Trivy still fits under the static analysis and supply-chain bullets, but do not call it explicitly required. Kubesec and KubeLinter are the tools the curriculum names.
- 'Minimize use of, and access to, GUI elements' (Kubernetes Dashboard) and 'Setup appropriate OS level security domains' were removed in 2024. If the source PDF teaches them as CKS objectives, mark that material as background or legacy.
- The prerequisite wording is now 'taken and passed the CKA'. It does not require an active CKA, so do not tell learners the CKA must still be valid. Since 2026-06-18 the CARE program also re-validates a held CKA when someone passes CKS.
- The exam is on Kubernetes v1.37, but the competency text has been unchanged since the v1.34 PDF (the files are byte-identical). Check every apiVersion and feature-gate state against the 1.37 docs, not against older blog posts.
- Ingress NGINX was retired 2026-03-24, yet the CKS curriculum and allowed-doc list still reference it. Teach Ingress with TLS in a controller-neutral way and mention Gateway API (the CKA list already includes gateway-api.sigs.k8s.io).
- CKS-SINGLE registrations do not include killer.sh. Tell learners which bundle they need if they want the simulator.
- Prices ($445 CKS, $250 KCNA/KCSA) are as fetched on 2026-11-28 and change often. Give the date or link to the LF page instead of hard-coding them.
- Do not present KCSA as a stepping stone the LF requires before CKS. The LF points KCSA to LFCS/CKA next, and CKS requires a passed CKA. KCNA (Beginner) then KCSA are reasonable optional first steps on a beginner roadmap.
- Number of tasks (15-20) and the passing score (67%) come from the LF Important Instructions and FAQ, not from the curriculum PDF.


- Do not tell learners that kind needs Calico for NetworkPolicy. kindnet has enforced NetworkPolicy since kind v0.24.0 (2024-08-15) through kube-network-policies. Calico/Cilium on kind is optional (to practise CNI installs, or for Cilium/Calico-specific policy CRDs). kind officially does not support third-party CNIs.
- kind v0.33.0 release notes say you must pin the @sha256 digest of kindest/node images. Tag-only references (kindest/node:v1.37.0) may pull an image not built for that kind release.
- Play with Kubernetes (labs.play-with-k8s.com) is retired; its own notice says it is unavailable from 2026-03-01. Drop it from the course and use Killercoda (free, 1-hour sessions) instead.
- Multipass 1.17 (2026-10-19) deprecated the Hyper-V and VirtualBox drivers on Windows in favour of an HCS-based driver that also works on Windows Home. Older tutorials saying 'Multipass needs Hyper-V/Pro or VirtualBox on Home' are outdated. VirtualBox-backed instances have no automatic migration.
- Chocolatey 'multipass' is stale (1.15.0 vs upstream 1.17.2) and Chocolatey 'kubernetes-helm' lags (4.1.4 vs 4.3.2). Prefer winget or the official installers on Windows. winget Canonical.Multipass is at 1.17.0, missing the 1.17.1 file-transfer security fix, so recommend the official .msi.
- Vagrant: the last stable release is 2.4.9 (2025-08-21). Versions 2.4.3+ ship under BSL 1.1 (production use allowed unless it competes with HashiCorp/IBM's paid offerings; learning and internal labs are fine). The main branch was reverted to MIT on 2026-11-02, but no MIT release exists yet. Re-check before publishing and do not call Vagrant 'open source' for 2.4.x.
- minikube docs list no default driver per OS, only 'preferred' ones. Tell learners to pass --driver explicitly (docker, or hyperv on Windows Pro). The default host-path provisioner does not support multi-node minikube clusters.
- Docker Desktop's kind provisioner needs the containerd image store (the Docker image store only works with kubeadm). kubeadm mode is single-node, with its Kubernetes version fixed by Docker Desktop.
- --kubelet-insecure-tls on metrics-server is for labs only. metrics-server's FAQ says to avoid it in production, which is a good CKS teaching point (contrast with --kubelet-certificate-authority).
- kind on WSL2: Services with sessionAffinity: ClientIP do not work on the stock WSL2 kernel (no xt_recent). Exposing NodePorts to Windows needs extraPortMappings or kubectl port-forward --address=0.0.0.0.
- k3s is not kubeadm. It bundles Traefik, ServiceLB, local-path storage, metrics-server and Flannel, with different file paths (/etc/rancher/k3s/k3s.yaml, /var/lib/rancher/k3s). Good for beginners, but CKA cluster-lifecycle tasks (kubeadm init/join/upgrade, static pod manifests in /etc/kubernetes/manifests, etcd backup) need kubeadm on VMs (Multipass/Vagrant) or the Killercoda/killer.sh environments.
- k3d's default k3s version is not documented. The v5.9.0 notes only show the hardcoded fallback updated to 1.32. Tell learners to pass --image rancher/k3s:<tag> to match the exam's Kubernetes minor.
- killer.sh simulators run Kubernetes 1.37 as of 2026-11-28, and kind v0.33.0 / minikube v1.39.0 default to 1.37.0. Upstream stable is v1.37.3 and v1.38 is in beta (v1.38.0-beta.0, 2026-11-06). Check the CKA/CKS exam version at training.linuxfoundation.org before publishing; it was not fetched in this research.
- The killercoda.com/killer-shell-cka URL now shows 'Moved'. Link to killercoda.com/cka and killercoda.com/cks instead. The CKA Scenario Course on Killercoda needs a COURSE membership, but community CKA scenarios and the CKS scenarios are free (the CKS Exam Remote Desktop needs PLUS).
- The Calico kind guide uses v3.33.0 URLs, while the newest Calico is v3.33.1 (2026-11-16). For Kubernetes 1.34/1.35, the CRD file is v3_projectcalico_org-v1beta1.yaml instead.
- The kubectl patch command for metrics-server is not quoted from an official page. It was built from the documented flag and the JSON-patch path of the upstream components.yaml (first container args). The Helm `args` variant matches metrics-server's own test/chart-values.yaml. Test both on a fresh kind cluster before publishing.


- ingress-nginx (kubernetes/ingress-nginx) is RETIRED. Its repo was archived after its final releases on 2026-03-19 (controller v1.15.1, chart 4.15.1), and it gets no security fixes. Do not teach it as the default Ingress controller. If the source PDF uses it, rewrite those labs to use Gateway API (Envoy Gateway, NGINX Gateway Fabric or cloud-provider-kind) and keep at most one short 'legacy Ingress' exercise. The CKA v1.37 curriculum still lists 'Ingress controllers and Ingress resources' alongside 'Use the Gateway API to manage Ingress traffic', so both must be covered.
- The Ingress API is frozen but still GA (networking.k8s.io/v1) and will not be removed. Do not tell students that Ingress is deprecated.
- Do not confuse NGINX Gateway Fabric (nginx/nginx-gateway-fabric, F5-maintained, active, v2.9.1) or F5's nginx/kubernetes-ingress controller with the retired community kubernetes/ingress-nginx.
- A Gateway listener's allowedRoutes.namespaces.from defaults to Same. A cross-namespace HTTPRoute fails to attach until the listener uses All or Selector. Fetching the multiple-ns guide gave a misleading summary ('if omitted, all Routes can use the Gateway'); the v1.7.0 Go source and CRD default show {from: Same}. Teach Same as the default.
- ReferenceGrant is still stored as v1beta1 in the v1.7.0 bundle, and v1 is also served. Use apiVersion gateway.networking.k8s.io/v1beta1 for ReferenceGrant in examples to be safe with every implementation; use gateway.networking.k8s.io/v1 for everything else, including GRPCRoute, BackendTLSPolicy, TLSRoute, TCPRoute, UDPRoute and ListenerSet.
- Old manifests break. BackendTLSPolicy v1alpha3, TLSRoute v1alpha2/v1alpha3 and TCPRoute/UDPRoute v1alpha2 are no longer served in the v1.7.0 standard bundle, so any PDF example that uses those versions must be updated to v1.
- Implementations pin different Gateway API CRD versions: Istio docs use v1.6.1, Cilium docs v1.6.3, the upstream release is v1.7.0, and Envoy Gateway's Helm chart bundles its own. The v1.7.0 safe-upgrades ValidatingAdmissionPolicy blocks downgrades to v1.0-v1.6 and blocks experimental-over-standard installs. In each lab, install the CRDs only once and in one way.
- Always pass --server-side when applying Gateway API CRDs. The experimental bundle is too large for client-side apply ('metadata.annotations: Too long').
- Calico version drift: GitHub latest is v3.33.1 (2026-11-16) while the docs quickstart pins v3.33.0. On Kubernetes 1.36+ the Calico 3.33 kind guide installs v3_projectcalico_org.yaml CRDs before the operator. Use 'kubectl create', not 'apply'.
- Flannel does not enforce NetworkPolicy (README: 'flanneld binary does not natively enforce Network Policies'). Without Calico, Cilium or the netpol add-on, NetworkPolicy labs will silently allow everything. kind's default kindnetd, however, has enforced NetworkPolicy since kind v0.24.0, so NetworkPolicy labs work on stock kind v0.24+.
- kube-proxy nftables mode has been GA since v1.33, but iptables is still the default in v1.37. ipvs mode has been deprecated since v1.35 and will be removed in v1.43. Do not teach ipvs as a recommended mode.
- Cilium Gateway API requires kubeProxyReplacement=true and a LoadBalancer (or host network mode). On kind, pair it with cloud-provider-kind or use hostNetwork mode.
- cloud-provider-kind describes itself as 'still in very alpha state'. On Windows it must run from an Administrator shell, and on macOS/WSL2 with sudo; services are reached through localhost port mapping on those platforms.
- ingress2gateway does not copy Ingress annotations and supports only common provider-specific annotations, so students must review its output by hand. Latest is v1.2.0; the README install example pins @v1.0.0.
- Current versions (2026-11-28): Gateway API v1.7.0; Envoy Gateway v1.10.0; NGINX Gateway Fabric v2.9.1; Istio 1.32.0; Cilium 1.20.5; Calico 3.33.1 (docs 3.33.0); Flannel v0.28.11; cloud-provider-kind v0.12.0; kind v0.33.0 (node image v1.37.0); ingress2gateway v1.2.0. None is stale; all released within the last 2 months except ingress2gateway (July 2026).


- TRIVY SUPPLY CHAIN: Never teach 'curl install.sh | sh' or 'aquasecurity/trivy-action@<tag>' without pinning. In the CI chapter, pin trivy-action to a full commit SHA (v0.35.0 or later) and pin images by digest, and name CVE-2026-33634 / GHSA-69fq-xp46-6x23 as a real-world lesson. Mark trivy v0.69.4 and Docker Hub tags 0.69.5/0.69.6 as malicious, and tell learners to rotate secrets if those ever ran. The GitHub Releases page no longer lists v0.27.0-v0.69.1 (third-party sources say the Feb 2026 attacker deleted them), so older pinned release download URLs may 404.
- FALCO: Any source text that uses the legacy eBPF probe (driver kind 'ebpf', FALCO_DRIVER_CHOICE=ebpf, falco-bpf.service), the gVisor engine or gRPC output is outdated. These were deprecated in 0.43.0 and removed in 0.44.0 (2026-05-26). Use modern_ebpf (the default) or kmod. The packages' GPG key was rotated in 0.43.0 (new fingerprint 478B2FBBC75F4237B731DA4365106822B35B1B1F), so old key-import steps must be refreshed. The falcosecurity/charts README has a typo ('driver.kind=modern_bpf' in prose, and a missing backslash in the kmod example); copy only the commands given here.
- KUBE-BENCH: v0.16.0 maps Kubernetes only up to 1.34 (cis-1.12). On 1.35-1.37 clusters, auto-detection has no mapping, so teach '--benchmark cis-1.12' explicitly. What kube-bench does with an unmapped version was not tested; say so.
- APPARMOR: Don't say AppArmor was simply 'GA in 1.30'. The appArmorProfile field arrived in v1.30 and the v1.30 release blog lists AppArmor support as graduated to stable, but the feature-gate table shows AppArmor/AppArmorFields as Stable from 1.31 (gates removed in 1.32). Say 'field introduced in 1.30; annotation container.apparmor.security.beta.kubernetes.io/* deprecated; use securityContext.appArmorProfile'. Don't teach the annotation as the primary method.
- ENCRYPTION AT REST: Official docs now label aescbc 'Not recommended' (CBC padding oracle) and aesgcm 'Not recommended' unless keys are rotated automatically. KMS v2 (stable since 1.29) is the recommended provider, and KMS v1 has been deprecated since 1.28. If the source PDF calls aescbc 'recommended', correct it. aescbc still works and still appears in the official how-to examples, so it is fine for exam-style labs, but the course must state the caveat.
- gVISOR: The repo moved to github.com/gvisor/gvisor. Releases now ship a tarball with a gvisor-bin/ directory, and the old download of just the 'runsc' and 'containerd-shim-runsc-v1' binaries is legacy (auto-download fallback dropped end of Sept 2026). The quick start requires containerd >= 2.0 and uses config 'version = 3' with plugin ID io.containerd.cri.v1.runtime. Old 'io.containerd.grpc.v1.cri' snippets work only in version = 2 files. Check which containerd version the course's lab nodes run.
- KYVERNO: ClusterPolicy/Policy (kyverno.io/v1) were deprecated in v1.19, and v1.20.0 (2026-11-12) removed legacy policy execution. Teach the CEL-based ValidatingPolicy (policies.kyverno.io/v1). Any PDF example using 'kind: ClusterPolicy' won't work on Kyverno 1.20 and needs a version pin (<=1.19) or rewriting.
- KUBESEC: It is effectively in maintenance mode: v2.15.0 (2026-10-08) came after nearly 2 years with no release, and its changelog is a single maintenance merge. It is still in the CKS v1.37 curriculum alongside KubeLinter (v0.8.3, 2026-03-10), so cover both but call Kubesec low-activity. The Kubesec v1 API is deprecated; use v2 / kubesec/kubesec:v2.
- BOM: kubernetes-sigs/bom is alive but releases slowly: v0.6.0 (2024-01) → v0.7.0 (2025-09) → v0.8.0 (2026-09-22). Prefer syft (v1.57.2) or trivy as the primary SBOM tool and present bom as the Kubernetes-project tool. bom outputs SPDX only (json, tag-value, experimental spdx3-json).
- COSIGN: v3 (first published as v3.0.1 on 2025-10-08; latest v3.1.6 on 2026-11-25) defaults to the new protobuf bundle format, trusted-root/signing-config, and OCI 1.1 referrer storage. verify-blob examples need '--bundle'. Blog posts that use v2-era '--output-signature/--output-certificate' blob flags or COSIGN_EXPERIMENTAL=1 are outdated. Keyless verification must always pass --certificate-identity and --certificate-oidc-issuer.
- TRIVY K8S SYNTAX: Older material uses 'trivy k8s --report summary cluster' or 'trivy k8s all'. The positional is now an optional kubeconfig CONTEXT. Use 'trivy k8s --report summary' and '--include-namespaces'. The upstream docs page itself uses both --exclude-namespace and --exclude-namespaces; the CLI reference says --exclude-namespaces.
- CILIUM MUTUAL AUTH: Still Beta in the 1.20 docs and needs SPIRE. Present WireGuard (encryption.type=wireguard) as the main Cilium pod-to-pod encryption method for CKS. The CiliumNetworkPolicy 'authentication.mode: required' syntax was not checked against the docs; mark it unverified or check the example page before publishing.
- ImagePolicyWebhook still exists but is old (imagepolicy.k8s.io/v1alpha1). For new designs, teach ValidatingAdmissionPolicy (admissionregistration.k8s.io/v1, GA 1.30) and Kyverno/Gatekeeper, and keep ImagePolicyWebhook as an exam-relevant legacy topic (defaultAllow: false = fail closed).
- Version numbers above were collected 2026-11-28 (Trivy v0.76.2, Falco 0.45.2 / chart 9.2.2, kube-bench v0.16.0, cosign v3.1.6, syft v1.57.2, Kyverno v1.20.0, Gatekeeper v3.23.1, gVisor release-20261123.1, Kata 4.4.0, Istio 1.32.0, Cilium 1.20.5, K8s v1.37.3). Each lesson should show learners how to check the current version instead of hard-coding these.


- Do NOT pin nginx:1.26 or nginx:1.27 in labs. Those tags are frozen (last pushed 2025-04-08 and 2025-06-11) and miss more than 15 nginx CVEs fixed in 2026. Use nginx:1.30 (stable, currently 1.30.8) or nginx:1.31 (mainline, 1.31.10). The curl answer is the same either way: Debian-based nginx images (1.26, 1.27, 1.30, 1.31, stable, latest) include curl, and nginx:*-alpine includes curl, but nginx:*-alpine-slim does NOT.
- nginx-unprivileged changed Docker Hub namespace. Write `nginx/nginx-unprivileged:<tag>` (or ghcr.io/nginx/nginx-unprivileged). The old `nginxinc/nginx-unprivileged` stopped receiving updates (last push 2026-10-19; README says to use it only for releases before 1.31.7/1.30.6). If the source PDF uses nginxinc/..., update it.
- If the source PDF's readOnlyRootFilesystem example for nginx-unprivileged mounts emptyDirs only at /var/cache/nginx and /var/run, it is WRONG for that image. Its pid file is /tmp/nginx.pid and all *_temp_path dirs are under /tmp, so /tmp must be an emptyDir. The /var/cache/nginx + /var/run(/run) pattern applies to the OFFICIAL nginx image, which listens on 80 and needs root for the master (user nginx; workers UID 101). Prefer mounting /run over /var/run. That /var/run is a symlink to /run in Debian is unverified here.
- nginx-unprivileged default UID is 101 and its port is 8080. Container port, Service targetPort and probes must use 8080, not 80. Arbitrary UIDs (e.g. runAsUser: 10001) should work because /etc/nginx and /var/cache/nginx are owned by $UID:0 with g+w, and Kubernetes defaults the primary GID to 0 when runAsGroup is omitted. This was derived from the Dockerfile and not executed on a cluster, so test it before publishing. Setting runAsGroup to a non-zero value removes the group-0 write access to /var/cache/nginx, which is harmless if /tmp is the only write target.
- BusyBox has NO curl. Use `wget -qO- URL` (or `wget --spider`) and `nc -zv host port` in busybox-based lab steps. Current tags are busybox:1.38 / busybox:latest (1.38.0, 2026-05-13) and busybox:1.37. busybox:1.36 has been dropped from the official library and is frozen (last push 2026-03-24). Prefer busybox:1.37 or 1.38 in new material.
- Distroless debian12 is deprecated: gcr.io/distroless/static-debian12 latest/nonroot were last pushed 2026-08-21 and are tagged `deprecated-public-image-*`. Use gcr.io/distroless/static-debian13:nonroot (UID 65532, workdir /home/nonroot; verified from the image config). Unversioned gcr.io/distroless/static:nonroot now points to the debian13 build.
- agnhost README examples still say agnhost:2.40 and `--generator=run-pod/v1`. The --generator flag no longer exists in kubectl, so do not copy it. Current agnhost is 2.67.0.
- `kubectl run --rm` only works with attach (-i/--stdin or --attach). Without -i the flag errors out, so always teach `--rm -it --restart=Never`. With --restart=Never the container exit code becomes kubectl's exit code, which is useful in scripts and exam checks. If the pod never reaches Running within --pod-running-timeout (default 1m0s, e.g. ImagePullBackOff), the command times out.
- Not verified: the exact nginx error text when /tmp is read-only (expected `open() "/tmp/nginx.pid" failed (30: Read-only file system)`). It is inferred, not fetched. Also not verified: that emptyDir is created world-writable (0777) by kubelet.
- netshoot has no GitHub Releases, only tags. Pin `nicolaka/netshoot:v0.17` (2026-11-23) rather than :latest in reproducible labs. The image is large and runs tools that may need NET_ADMIN/NET_RAW (tcpdump), which conflicts with Pod Security 'restricted'. Run it in a namespace labelled baseline/privileged for debugging labs.
