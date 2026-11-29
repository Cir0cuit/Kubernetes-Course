# SYLLABUS — Kubernetes: Zero to CKA & CKS

Repository root: `C:\Users\barti\Cir0cuit\Kubernetes-Course`. Paths below are relative to it.
"PDF p." = page numbers in the source PDF.

## Start here
- `README.md` — course home (written last).
- `00-start-here/00-welcome.md` — who this is for, what you will be able to do, how the course is organized, the 4 levels,
  learning paths (Complete beginner / Knows Docker / Already admin → CKS), a 15-question self-assessment that routes the
  learner to a starting module, how to study (spaced repetition, lab notebook, typing commands not copy-pasting), time
  budget, what hardware you need.

## Level 0 — Foundations ("how to start", Beginner)
- `level-0-foundations/0.01-linux-command-line.md` — shell, filesystem hierarchy (/etc, /var, /var/log, /proc), users &
  sudo, permissions & chmod, processes & signals, systemd & journalctl, package managers (apt), editing with vim and
  nano (vim survival kit: insert, :wq, visual mode indent, .vimrc settings used in the exam), pipes/grep/sed/awk/jq basics,
  ssh & scp & keys, environment variables, heredocs (`cat <<EOF`). Everything later modules rely on.
- `level-0-foundations/0.02-networking-fundamentals.md` — IP addressing & CIDR, subnets, ports & protocols (TCP/UDP),
  DNS (A/AAAA/CNAME/SRV, resolv.conf, search domains), NAT, routing basics, HTTP/HTTPS & status codes, TLS & certificates
  & CAs (X.509, CN/O fields, mutual TLS), load balancing, iptables concept, tools: ip, ss, curl, dig/nslookup, ping, nc.
- `level-0-foundations/0.03-containers.md` — what a container is (namespaces, cgroups, union filesystems), images vs
  containers, registries & tags & digests, Dockerfile basics, build/run/exec/logs with Docker (or Podman), port mapping,
  volumes, multi-stage builds intro, OCI & container runtimes (runc, containerd, CRI), why orchestration is needed.
  Hands-on: containerize a tiny web app.
- `level-0-foundations/0.04-yaml-json-and-apis.md` — YAML syntax (maps, lists, indentation, multi-doc `---`, block
  scalars, common errors), JSON, REST APIs & verbs, how a Kubernetes manifest is structured (apiVersion, kind, metadata,
  spec, status), JSONPath basics.
- `level-0-foundations/0.05-lab-setup.md` — set up the lab: Windows 11 (WSL2 + Docker Desktop or Docker Engine in WSL),
  macOS, Linux; install kubectl, kind, helm; create a 3-node kind cluster from a config file; verify; plus browser
  alternatives (Killercoda). Then the "full lab" for Levels 2–3: 3 Ubuntu 24.04 VMs (controlplane, worker-1, worker-2)
  with Multipass or Vagrant/VirtualBox or cloud VMs — only the VM creation here; kubeadm install is in 2.02.

## Level 1 — Kubernetes Fundamentals (Beginner → Intermediate)
- `level-1-fundamentals/1.01-what-is-kubernetes.md` — history, problems it solves, declarative desired state &
  reconciliation loops, architecture overview (control plane vs nodes, every component in one sentence; deep dive in
  2.01), API objects, distributions & managed offerings (EKS/GKE/AKS), CNCF landscape, certifications path
  (KCNA → CKA → CKS etc.).
- `level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md` — kubeconfig, contexts & namespaces, kubectl get/describe/
  apply/create/delete/edit/logs/exec/explain, output formats (-o wide/yaml/json/jsonpath/custom-columns), imperative vs
  declarative, `--dry-run=client -o yaml`, `kubectl explain`, autocompletion. Hands-on tour on kind.
- `level-1-fundamentals/1.03-pods.md` — pod anatomy, lifecycle & phases, restartPolicy, multi-container pods, init
  containers, native sidecars, env vars, command/args vs ENTRYPOINT/CMD, debugging pods (logs, exec, describe, events,
  `kubectl debug`), static pods teaser.
- `level-1-fundamentals/1.04-labels-selectors-namespaces.md` — labels, selectors (equality/set-based), annotations,
  namespaces, resource quotas & LimitRanges intro, field selectors.
- `level-1-fundamentals/1.05-deployments-and-rollouts.md` — ReplicaSets, Deployments, rolling update (maxSurge,
  maxUnavailable), rollout status/history/undo, scaling, recreate strategy, revision history, blue/green & canary ideas.
- `level-1-fundamentals/1.06-services-and-dns.md` — why Services, ClusterIP/NodePort/LoadBalancer/ExternalName/headless,
  selectors & EndpointSlices, port vs targetPort vs nodePort, CoreDNS names, testing from a debug pod, port-forward.
- `level-1-fundamentals/1.07-configmaps-and-secrets.md` — create from literal/file/env-file, consume as env/envFrom/volume,
  updates & propagation, Secret types, base64 is not encryption (teaser for CKS), immutable ConfigMaps.
- `level-1-fundamentals/1.08-storage-basics.md` — ephemeral vs persistent, emptyDir, hostPath (and why it is dangerous),
  PV/PVC/StorageClass concept, default StorageClass in kind (local-path), dynamic provisioning demo.
- `level-1-fundamentals/1.09-workload-types.md` — Jobs, CronJobs, DaemonSets, StatefulSets (with headless service),
  when to use which.
- `level-1-fundamentals/1.10-health-resources-and-app-reliability.md` — liveness/readiness/startup probes, requests &
  limits, QoS classes, OOMKilled, CPU throttling, graceful shutdown, PodDisruptionBudget intro.
- `level-1-fundamentals/1.11-project-deploy-a-real-app.md` — capstone for Level 1: deploy a multi-tier app (frontend +
  API + database/redis) with Deployments, a StatefulSet, Services, ConfigMap/Secret, probes, resources, PVC; debug two
  injected bugs; full solution.

## Level 2 — Kubernetes Administration (CKA)  — PDF p.1–18, 33–35, 38
- `level-2-cka/2.00-cka-exam-and-shell-setup.md` — PDF Preface p.1–2: CKA exam format & current curriculum (weights from
  FACTS), registration, killer.sh, allowed docs, the exam desktop; terminal setup (completion, alias k, `$do`, `$now`,
  .vimrc), context switching "exam survival protocol", how to bookmark docs, time management strategy.
- `level-2-cka/2.01-cluster-architecture.md` — PDF 1.1 p.2–3: each component in depth (kube-apiserver request flow:
  authn → authz → mutating admission → validation → validating admission → etcd; etcd/Raft, ports 2379/2380; scheduler
  filtering/scoring/binding; controller-manager loops; cloud-controller-manager; kubelet; kube-proxy modes iptables/IPVS/
  nftables; container runtime & CRI; crictl), static pods & staticPodPath, ports table, PKI layout under
  /etc/kubernetes/pki, kubeconfig files under /etc/kubernetes.
- `level-2-cka/2.02-building-a-cluster-with-kubeadm.md` — full multi-node install on Ubuntu 24.04 VMs: prerequisites
  (swap, kernel modules, sysctl), containerd + SystemdCgroup, pkgs.k8s.io repo, kubeadm/kubelet/kubectl + apt-mark hold,
  `kubeadm init` with pod CIDR, kubeconfig, CNI install (Calico or Cilium — FACTS), join workers, verify; kubeadm config
  files; HA control plane overview (stacked vs external etcd); kubeadm reset. Also how kind does the same under the hood.
- `level-2-cka/2.03-authentication-rbac.md` — PDF 1.2 p.3: authentication methods (X.509 client certs, SA tokens, OIDC),
  creating a user with CertificateSigningRequest + kubeconfig, Roles/ClusterRoles/bindings (all 3 combos), aggregated
  ClusterRoles, default roles (view/edit/admin/cluster-admin), ServiceAccounts & projected tokens, `kubectl auth can-i`
  with --as and --list, `kubectl auth whoami`. Lab 1 part A (PDF p.5).
- `level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md` — PDF 1.3 p.3–4 + Capstone 1 p.34–35: version skew policy,
  drain/cordon/uncordon, changing the pkgs.k8s.io minor repo, control plane upgrade (plan/apply), additional control
  planes, worker upgrade (`kubeadm upgrade node`), certificate renewal (`kubeadm certs check-expiration/renew`), rollback
  thinking. Full lab.
- `level-2-cka/2.05-etcd-backup-and-restore.md` — PDF 1.4 p.4 + Lab 1 part B p.5–6: etcd basics, finding cert flags in
  the manifest, etcdctl snapshot save, etcdutl snapshot status/restore, restore into new data dir + manifest hostPath
  change, verifying, the exam trap, kind equivalent. Full Lab 1 (both parts) step by step.
- `level-2-cka/2.06-helm-kustomize-and-crds.md` — PDF 1.5 p.4: Helm (repo add/update, search, show values, install with
  --set/-f, upgrade, rollback, history, uninstall, template), Kustomize (base/overlays, patches, namePrefix,
  configMapGenerator, `kubectl apply -k`, `kubectl kustomize`), CRDs & custom resources & operators (`k get crds`,
  `k explain`), extension points overview.
- `level-2-cka/2.07-workloads-config-and-pdb.md` — PDF 2.1 p.7: Deployments & rollouts at admin level, ConfigMap/Secret
  injection patterns, PodDisruptionBudgets with drain, resource quotas/LimitRanges for admins, PriorityClasses &
  preemption.
- `level-2-cka/2.08-scheduling.md` — PDF 2.2 p.7: scheduler workflow, nodeName, nodeSelector, node affinity (required/
  preferred, operators), pod affinity/anti-affinity & topologyKey, taints & tolerations (3 effects, control-plane taint),
  topologySpreadConstraints, requests/limits impact on scheduling, CPU vs memory enforcement (throttling vs OOMKilled exit
  137), manual scheduling, multiple schedulers overview.
- `level-2-cka/2.09-autoscaling-and-solved-lab-2.md` — PDF 2.3 p.7–10: metrics-server install (kind flag), kubectl top,
  HPA v2 (autoscaling/v2 YAML with behavior), why requests are required, VPA & cluster autoscaler overview, in-place
  resize if GA. Full Solved Lab 2 (sidecar logging pattern + node affinity + HPA) step by step, corrected per errata,
  including a load generator to watch scaling.
- `level-2-cka/2.10-cluster-networking-services-dns.md` — PDF 3.1 p.10: Kubernetes network model, CNI plugins
  (Calico, Cilium, Flannel — which enforce NetworkPolicy), pod-to-pod across nodes, kube-proxy & Services internals,
  EndpointSlices, all Service types incl. headless, CoreDNS config & troubleshooting, DNS names for services and pods.
- `level-2-cka/2.11-ingress-and-gateway-api.md` — PDF 3.2 p.10 + Lab 3 step 4 p.13: Ingress resource & controllers
  (status of ingress-nginx per FACTS), TLS on Ingress, Gateway API roles (GatewayClass/Gateway/HTTPRoute), installing CRDs
  and an implementation on kind, listeners & allowedRoutes, cross-namespace parentRefs, path/header matching, weighted
  canary (80/20) with verification, ReferenceGrant, migrating Ingress → Gateway.
- `level-2-cka/2.12-network-policies.md` — PDF 3.3 p.11–12 + Lab 3 steps 1–3 + Capstone 2 p.35–36: default allow,
  default-deny ingress/egress, the AND/OR trap with side-by-side YAML, namespaceSelector with
  kubernetes.io/metadata.name, DNS egress rule, ipBlock, ports & endPort, testing methodology, full Solved Lab 3 and
  Capstone 2 (broken selector + cross-namespace policy).
- `level-2-cka/2.13-storage.md` — PDF 4.1 p.13–16 + Lab 4: volumes, PV/PVC binding rules, access modes table (RWO, ROX,
  RWX, RWOP), reclaim policies, StorageClasses & CSI, volumeBindingMode WaitForFirstConsumer, volume expansion,
  StatefulSet volumeClaimTemplates, troubleshooting Pending PVCs. Full Solved Lab 4 corrected (hostPath PV node pinning).
- `level-2-cka/2.14-troubleshooting-methodology.md` — PDF 5.1–5.2 p.17: the 4-layer triage matrix expanded, pod
  failure states (Pending, CrashLoopBackOff, ImagePullBackOff, CreateContainerConfigError, OOMKilled, Completed), events,
  logs --previous, service/DNS debugging, node debugging (kubelet, containerd, journalctl, disk/memory pressure),
  control-plane debugging with crictl, certificate expiry, cluster-wide logging & monitoring (`kubectl top`, events).
- `level-2-cka/2.15-troubleshooting-labs.md` — PDF Lab 5 p.17–18 + at least 8 further break-fix scenarios (broken
  kubelet config, wrong apiserver flag, etcd endpoint typo, scheduler down, CoreDNS crash, wrong service selector,
  missing CNI, full disk / image pull secret, PVC pending), each with a "break it" script, symptoms, diagnosis path and
  fix. Where possible give kind-compatible break scripts.
- `level-2-cka/2.16-cka-mock-exam.md` — a full timed mock exam: 16–17 tasks across all CKA domains weighted like the real
  exam, including PDF Capstones 1 and 2, with point values, a 2-hour timer plan, and full solutions + verification in
  <details>. Plus the PDF "High-Speed kubectl Command Matrix" p.33–34 expanded as the exam-day reference.

## Level 3 — Kubernetes Security (CKS)  — PDF p.19–33, 36–39
- `level-3-cks/3.00-cks-exam-and-security-mindset.md` — CKS format & current curriculum (FACTS), the 4C's of cloud native
  security, threat modelling for Kubernetes (attack paths: exposed dashboard, RCE in pod → SA token → API, privileged pod
  → node escape, supply chain), defense in depth map of every CKS topic to the module that covers it, CKS lab tools
  install list.
- `level-3-cks/3.01-cis-benchmarks-and-kube-bench.md` — PDF 6.1 p.19: CIS Benchmark structure, running kube-bench
  (binary and Job), reading results, the hardening table (apiserver, kubelet, etcd) explained flag by flag, file
  permission checks.
- `level-3-cks/3.02-control-plane-and-kubelet-hardening.md` — PDF 6.1/6.3 + Solved Lab 6 p.20–21: apiserver flags
  (anonymous-auth, authorization-mode, NodeRestriction, profiling), kubelet config hardening (anonymous, webhook authz,
  readOnlyPort), protecting etcd, restricting API access (network, `--bind-address`), dashboard risk. Full Lab 6.
- `level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md` — PDF 6.3 p.20: default SA token mounting & what an
  attacker can do with it (demo), automountServiceAccountToken, bound/projected tokens, wildcard and escalate/bind/
  impersonate verbs, auditing cluster-admin bindings, tools to find risky RBAC, certificate API & user hygiene.
- `level-3-cks/3.04-platform-binaries-and-ingress-tls.md` — PDF 6.2 p.19: verifying binaries with sha512sum against
  official checksums (and signatures with cosign if available), upgrade hygiene, TLS secrets, TLS termination on
  Ingress/Gateway, redirect HTTP→HTTPS, cert-manager overview.
- `level-3-cks/3.05-host-os-hardening.md` — PDF 7.1 p.21–22: minimizing the node attack surface (ss -tulnp, disabling
  services, purging packages, users/sudoers, SSH hardening), kernel modules blacklisting, minimal OS images, IAM/cloud
  metadata protection (block 169.254.169.254 with NetworkPolicy), host-level firewalls (ufw).
- `level-3-cks/3.06-apparmor-and-seccomp.md` — PDF 7.2 + Solved Lab 7 p.22–24: LSMs, AppArmor profiles (modes,
  syntax, aa-status, apparmor_parser, loading on every node), `securityContext.appArmorProfile`, seccomp modes, writing a
  Localhost profile under /var/lib/kubelet/seccomp, kubelet seccompDefault, verifying (/proc/1/status), Linux
  capabilities. Full Lab 7 parts 1–3.
- `level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md` — PDF 7.3 p.22–23: shared-kernel risk, gVisor architecture,
  installing runsc and configuring containerd, RuntimeClass with handler, scheduling (nodeSelector in RuntimeClass),
  verifying with dmesg, Kata Containers overview.
- `level-3-cks/3.08-pod-security-standards-and-securitycontext.md` — PDF 8.1 p.24 + Lab 8 step 4 p.27 + Capstone 3 p.36–37:
  securityContext fields in depth (runAsUser/Group, runAsNonRoot, fsGroup, readOnlyRootFilesystem,
  allowPrivilegeEscalation, capabilities, privileged), PSS levels, PSA modes & labels & version pinning, exemptions,
  AdmissionConfiguration defaults, migrating a namespace, full Capstone 3 (harden legacy-api) corrected.
- `level-3-cks/3.09-secrets-encryption-at-rest.md` — PDF 8.2 + Lab 8 steps 1–3 p.24–26 + Capstone 4 p.38: why base64
  is not encryption, reading secrets straight from etcd, EncryptionConfiguration (providers & order, aescbc vs aesgcm vs
  secretbox vs KMS v2 — FACTS recommendation), wiring into kube-apiserver (flag + volume + mount), re-encrypting all
  secrets, key rotation, verifying ciphertext prefix, external secret managers (Vault, External Secrets Operator,
  Sealed Secrets) overview.
- `level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md` — PDF 8.3 p.25: why east-west encryption, mTLS concepts,
  Istio (PeerAuthentication STRICT) and Cilium (WireGuard/IPsec transparent encryption, mutual auth) with install and
  verification on kind where possible; Linkerd mention.
- `level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md` — PDF 9.1 + Lab 9 part B p.28–29: base image choice
  (distroless, scratch, alpine, chainguard/wolfi if verified), multi-stage builds, non-root USER, digest pinning, image
  pull policy, private registries & imagePullSecrets, static analysis of Dockerfiles and manifests (trivy config,
  kubesec if alive, hadolint if alive).
- `level-3-cks/3.12-image-scanning-sbom-and-signing.md` — PDF 9.2 + Lab 9 part A p.28–29: Trivy install & image/
  config/k8s scanning with severity filters, scanning every image in a namespace (the loop), SBOM generation (SPDX,
  CycloneDX) with trivy/syft/bom, image signing & verification with cosign, allow-listing registries.
- `level-3-cks/3.13-admission-control-and-policy.md` — PDF 9.3 + Lab 9 part C p.28–30: admission chain, enabling
  admission plugins, ImagePolicyWebhook (AdmissionConfiguration, kubeconfig, fail-closed defaultAllow:false, mounts),
  ValidatingAdmissionPolicy with CEL (e.g. deny :latest, require registry), OPA Gatekeeper and Kyverno overview,
  troubleshooting an apiserver that won't start after admission changes.
- `level-3-cks/3.14-runtime-security-with-falco.md` — PDF 10.1–10.2 + Lab 10 part B p.30, 33: syscalls & runtime
  detection, Falco install (package & helm, drivers), rule anatomy (rule/desc/condition/output/priority), macros & lists,
  overriding rules, output fields, writing the /etc/shadow rule, finding container → pod → deployment with crictl, incident
  containment (scale to zero, NetworkPolicy isolation, cordon), container immutability at runtime
  (readOnlyRootFilesystem + emptyDir), behavioural analytics.
- `level-3-cks/3.15-audit-logging.md` — PDF 10.3 + Lab 10 part A p.31–32: audit stages & levels, policy rule ordering
  (first match wins), writing a policy (Secrets at Metadata, etc.), log backend flags & rotation, webhook backend,
  apiserver flag + mounts, reading logs with jq, investigating an incident from audit logs. Full Lab 10 part A.
- `level-3-cks/3.16-cks-mock-exam.md` — full timed CKS mock exam: 15–16 tasks weighted like the real exam, including PDF
  Capstones 3 and 4, with full solutions and verification.

## Level 4 — Exam strategy & beyond
- `level-4-beyond/4.01-exam-day-playbook.md` — booking, ID, room check, PSI desktop, copy/paste quirks, vim/tmux in exam,
  per-question workflow (context → read → imperative → verify), flagging questions, time budget, the expanded command
  matrix (PDF p.33–34), docs search tips, after the exam, retake strategy.
- `level-4-beyond/4.02-study-roadmap.md` — the PDF 12-week CKA→CKS roadmap p.38–39 extended with a beginner pre-track
  (weeks −6 to 0 for Levels 0–1), a weekly schedule with module links and measurable milestones, a progress checklist
  for every module, and alternate plans (fast-track 6 weeks for experienced admins, part-time 24 weeks).
- `level-4-beyond/4.03-production-kubernetes-and-career.md` — what the exams don't cover: observability (Prometheus,
  Grafana, OpenTelemetry, logging stacks), GitOps (Argo CD/Flux), managed Kubernetes (EKS/GKE/AKS), multi-cluster,
  backup (Velero), cost, policy-as-code, platform engineering; career path, portfolio projects, next certs (KCSA, CKAD,
  cloud certs), communities.

## Appendices
- `appendices/A-kubectl-cheat-sheet.md` — exhaustive by task.
- `appendices/B-glossary.md` — every term used in the course, A–Z, one-line definitions + link to the module.
- `appendices/C-troubleshooting-flowcharts.md` — Mermaid flowcharts: pod not running, service unreachable, node
  NotReady, apiserver down, PVC pending, DNS failing.
- `appendices/D-yaml-templates.md` — copy-ready, commented templates for every resource used in the course.
- `appendices/E-errata-and-updates.md` — what this course corrects or updates relative to the source PDF (from the
  verified errata list), and the Kubernetes version this course targets.
- `labs/` — `labs/README.md` index + reusable files: kind cluster configs (`labs/kind/`), VM provisioning
  (`labs/vms/` multipass cloud-init + Vagrantfile), kubeadm install script (`labs/kubeadm/`), and per-module manifests
  under `labs/<module-id>/` when a module refers to files.
