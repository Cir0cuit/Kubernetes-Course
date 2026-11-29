# FACTS — verified research (2026-11-28)

These facts override memory. Each was verified against the cited source.


## Kubernetes release status (as of 2026-11-28), CKA/CKS exam version, kubeadm install/upgrade on Ubuntu 24.04 via pkgs.k8s.io, and deprecations/removals a 2026 course must reflect

- [verified] Latest stable Kubernetes release is v1.37.3 (dl.k8s.io/release/stable.txt returns v1.37.3; GitHub release v1.37.3 published 2026-11-25T14:55Z). Same-day patches: v1.36.7 and v1.35.11. latest.txt returns v1.38.0-beta.0. — <https://dl.k8s.io/release/stable.txt>
- [verified] Kubernetes v1.37.0 ('Garhwal') was released 2026-08-26 (GitHub release published 2026-08-26T16:29Z). 67 enhancements: 16 Stable, the rest Beta/Alpha. — <https://kubernetes.io/blog/2026/08/26/kubernetes-v1-37-release/>
- [verified] Supported minor branches: 1.37 (EOL 2027-10-28, maintenance mode from 2027-08-28), 1.36 (EOL 2027-06-28, maintenance 2027-04-28), 1.35 (EOL 2027-02-28, maintenance 2026-12-28). 1.34 reached EOL 2026-10-27 (final patch 1.34.13); 1.33 EOL 2026-06-28 (1.33.13). — <https://kubernetes.io/releases/>
- [verified] The kubernetes.io/releases table still lists 1.37.2 / 1.36.6 / 1.35.10 (2026-10-13) as latest because the page lags; the packages repo and dl.k8s.io already ship 1.37.3 / 1.36.7 / 1.35.11 (November 2026 patch, target date Nov 25 2026). The page's 'Released' dates are target dates: GitHub shows v1.37.2 published 2026-10-28, not 2026-10-13. — <https://kubernetes.io/releases/patch-releases/>
- [verified] Release cadence: 3 minor releases per year (1.33 on 2025-04-23, 1.34 on 2025-08-27, 1.35 on 2025-12-17, 1.36 on 2026-04-22, 1.37 on 2026-08-26). The project maintains the 3 most recent minors. Patch releases come monthly. Each minor gets about 14 months of support: 12 months standard, then 2 months of maintenance mode (CVE and critical fixes only). Maintenance and EOL dates fall on the 28th of the month. — <https://kubernetes.io/releases/patch-releases/>
- [verified] Upcoming patch dates: December 2026 (cherry-pick deadline Dec 4, target Dec 8), January 2027 (Jan 12), February 2027 (Feb 9). Next patches: 1.37.4, 1.36.8, 1.35.12. — <https://kubernetes.io/releases/patch-releases/>
- [verified] Next minor: Kubernetes v1.38.0 is planned for Wednesday 16 December 2026. Code/Test Freeze was 17 Nov 2026 and Docs Freeze is 4 Dec 2026. The current prerelease is v1.38.0-beta.0 (2026-11-06). — <https://github.com/kubernetes/sig-release/tree/master/releases/release-1.38>
- [verified] The CKA exam is 'based on Kubernetes v1.37'. It lasts 2 hours. Domains: Troubleshooting 30%, Cluster Architecture/Installation & Configuration 25%, Services & Networking 20%, Workloads & Scheduling 15%, Storage 10%. LF policy: the exam environment is aligned with the newest K8s minor within about 4-8 weeks of its release. The passing score is not stated on the page. — <https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/>
- [verified] The CKS exam is 'based on Kubernetes v1.37'. It lasts 2 hours and requires a passed CKA. Domains: Cluster Setup 15%, Cluster Hardening 15%, System Hardening 10%, Minimize Microservice Vulnerabilities 20%, Supply Chain Security 20%, Monitoring/Logging/Runtime Security 20%. — <https://training.linuxfoundation.org/certification/certified-kubernetes-security-specialist/>
- [verified] The cncf/curriculum repo has CKA_Curriculum_v1.37.pdf (added 2026-10-15) and 'CKS_Curriculum v1.37.pdf' (added 2026-11-03). The LF CKA page still links an older CKA_Curriculum_v1.35.pdf. — <https://github.com/cncf/curriculum>
- [verified] pkgs.k8s.io deb package version format is '<k8s version>-1.1', for example kubeadm 1.37.0-1.1 through 1.37.3-1.1 and 1.36.7-1.1. There is one exception: the 1.36.2 packages were rebuilt as 1.36.2-2.1. Docs use the wildcard form kubeadm='1.37.x-*'. The v1.37 repo also has kubernetes-cni 1.9.1-1.1 and cri-tools 1.37.0-1.1. — <https://pkgs.k8s.io/core:/stable:/v1.37/deb/Packages>
- [verified] pkgs.k8s.io has a separate repository for each Kubernetes minor version (URL https://pkgs.k8s.io/core:/stable:/v1.37/deb/). To move to a new minor you must edit /etc/apt/sources.list.d/kubernetes.list to the next minor BEFORE apt-cache madison/apt-get install. This is not needed for patch upgrades within one minor. The legacy apt.kubernetes.io / yum.kubernetes.io repos were deprecated and frozen on 2023-09-13. The same signing key is used for all minors. — <https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/change-package-repository/>
- [verified] The v1.38 stable repo is not published yet (https://pkgs.k8s.io/core:/stable:/v1.38/deb/Packages returns 403). Prereleases are in core:/prerelease:/v1.38 (1.38.0~beta.0-1.1). — <https://pkgs.k8s.io/core:/prerelease:/v1.38/deb/Packages>
- [verified] Official Debian/Ubuntu install for v1.37 (exact commands): apt-get install -y apt-transport-https ca-certificates curl gpg; curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.37/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg; echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.37/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list; apt-get install -y kubelet kubeadm kubectl; apt-mark hold kubelet kubeadm kubectl; (optional) systemctl enable --now kubelet. /etc/apt/keyrings already exists on Ubuntu 22.04+ and Debian 12+. — <https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/>
- [verified] kubeadm prerequisites: 2 GB+ RAM, 2+ CPUs on control plane, unique hostname/MAC/product_uuid. The kubelet fails to start if swap is detected by default. Either disable swap (swapoff -a plus remove it from /etc/fstab) or tolerate it with failSwapOn: false. Workloads still get no swap unless swapBehavior is set to something other than the default NoSwap. — <https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/>
- [verified] Required ports. Control plane: TCP 6443 (API server), 2379-2380 (etcd), 10250 (kubelet), 10259 (kube-scheduler), 10257 (kube-controller-manager). Workers: 10250, 10256 (kube-proxy), 30000-32767 TCP/UDP (NodePort). — <https://kubernetes.io/docs/reference/networking/ports-and-protocols/>
- [verified] The current container-runtimes doc only requires IPv4 forwarding: /etc/sysctl.d/k8s.conf containing 'net.ipv4.ip_forward = 1', then 'sudo sysctl --system' and verify with 'sysctl net.ipv4.ip_forward'. The doc no longer includes the br_netfilter/overlay modprobe or the net.bridge.bridge-nf-call-iptables sysctls. It says some CNIs may need extra sysctls or modules. — <https://kubernetes.io/docs/setup/production-environment/container-runtimes/>
- [verified] containerd systemd cgroup config in /etc/containerd/config.toml. containerd 2.x: [plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runc.options] SystemdCgroup = true. containerd 1.x: [plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runc.options] SystemdCgroup = true. Restart with 'sudo systemctl restart containerd'. Packaged containerd may list 'cri' in disabled_plugins; remove it, or regenerate with 'containerd config default > /etc/containerd/config.toml'. To override the sandbox image (config version 3): [plugins.'io.containerd.cri.v1.images'.pinned_images] sandbox = 'registry.k8s.io/pause:3.10'. Socket: unix:///var/run/containerd/containerd.sock. — <https://kubernetes.io/docs/setup/production-environment/container-runtimes/>
- [verified] kubeadm v1.37.3 sets KubeletConfiguration cgroupDriver to 'systemd' when it is empty. The kubelet's own default is cgroupfs. With a runtime that implements the RuntimeConfig CRI RPC (containerd 2.0+, CRI-O 1.28+), the kubelet auto-detects the driver. That detection went GA in v1.34, and the kubelet cgroupDriver field / --cgroup-driver flag were deprecated in v1.34. — <https://raw.githubusercontent.com/kubernetes/kubernetes/v1.37.3/cmd/kubeadm/app/componentconfigs/kubelet.go>
- [verified] containerd's Kubernetes support matrix recommends containerd 2.4.0+ or 2.3.0+ for K8s 1.37, and 2.3.0+ or 2.2.0+ for 1.36. containerd 1.7 reached EOL on 2026-09-30, 2.2 on 2026-11-06, and 2.1 on 2026-07-03. 2.3 is LTS until 2028-04-30, 2.4 is active until 2027-05-16, and 2.5 is planned for 2027-01-06. K8s v1.35 was the last release to support containerd 1.x. — <https://github.com/containerd/containerd/blob/main/RELEASES.md>
- [verified] Ubuntu 24.04 (noble) archive: containerd 1.7.12-0ubuntu4 in the noble release pocket and 2.2.1-0ubuntu1~24.04.4 in noble-updates (main). Docker's apt repo (download.docker.com, noble) ships containerd.io 2.4.2-4~ubuntu.24.04~noble. A fully updated Ubuntu 24.04 therefore gets containerd 2.2.1, which is outside containerd's recommended list for K8s 1.37 (2.3+/2.4+), and the 2.2 branch is EOL since 2026-11-06. — <http://archive.ubuntu.com/ubuntu/dists/noble-updates/main/binary-amd64/Packages.gz>
- [verified] cgroup v1: since v1.35 the kubelet's failCgroupV1 defaults to true, so the kubelet fails on cgroup v1 nodes unless 'failCgroupV1: false' is set in KubeletConfiguration (kubelet.config.k8s.io/v1beta1). The override still exists in 1.37 and 1.38, but removal is planned (KEP-5573). Ubuntu 24.04 uses cgroup v2 by default. — <https://kubernetes.io/blog/2026/08/26/kubernetes-v1-37-release/>
- [verified] kubeadm upgrade procedure (1.36.x -> 1.37.x; skipping minors unsupported). 1) Switch the apt repo URL to v1.37. 2) sudo apt update && sudo apt-cache madison kubeadm. 3) apt-mark unhold kubeadm && apt-get install -y kubeadm='1.37.x-*' && apt-mark hold kubeadm. 4) kubeadm version. 5) sudo kubeadm upgrade plan. 6) sudo kubeadm upgrade apply v1.37.x on the first control plane; other control planes run 'sudo kubeadm upgrade node'. 7) Upgrade the CNI manually. 8) kubectl drain <node> --ignore-daemonsets. 9) apt-mark unhold kubelet kubectl && apt-get install -y kubelet='1.37.x-*' kubectl='1.37.x-*' && apt-mark hold kubelet kubectl. 10) sudo systemctl daemon-reload && sudo systemctl restart kubelet. 11) kubectl uncordon <node>. Workers: upgrade kubeadm+kubectl, run 'sudo kubeadm upgrade node', drain, upgrade kubelet, restart, uncordon. Swap must be disabled. kubeadm upgrade renews its certificates automatically (opt out with --certificate-renewal=false). Backups go to /etc/kubernetes/tmp/kubeadm-backup-etcd-* and kubeadm-backup-manifests-*. Recover with 'kubeadm upgrade apply --force'. — <https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/>
- [verified] Version skew: kubelet and kube-proxy may be up to 3 minors older than kube-apiserver but never newer. kube-controller-manager, scheduler and cloud-controller-manager may be up to 1 minor older. kubectl is supported within ±1 minor of the apiserver. HA apiservers must be within 1 minor of each other. — <https://kubernetes.io/releases/version-skew-policy/>
- [verified] kubeadm v1.37.3 defaults: etcd 3.7.0-0 (DefaultEtcdVersion), CoreDNS v1.14.6, pause 3.10.2, MinExternalEtcdVersion 3.5.24-0. Latest etcd releases: v3.7.4 and v3.6.17 (both 2026-11-18). — <https://raw.githubusercontent.com/kubernetes/kubernetes/v1.37.3/cmd/kubeadm/app/constants/constants.go>
- [verified] etcd v3.6.0 (2025-05-15) REMOVED 'etcdctl snapshot status' and 'etcdctl snapshot restore' (PR #13809). Use etcdutl instead: 'etcdutl --write-out=table snapshot status snapshot.db' and 'etcdutl --data-dir <dir> snapshot restore snapshot.db'. 'etcdctl snapshot save' (an online, client-side operation) is still in etcdctl. Kubernetes docs still say these commands are 'deprecated since v3.5.x and slated for removal from etcd v3.6'. That wording is outdated: they are removed in 3.6+, and kubeadm 1.37 runs etcd 3.7. — <https://github.com/etcd-io/etcd/blob/main/CHANGELOG/CHANGELOG-3.6.md>
- [verified] K8s etcd backup command: ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=<ca> --cert=<cert> --key=<key> snapshot save <file>. After restoring to a new data dir, point /etc/kubernetes/manifests/etcd.yaml volumes.hostPath.path for 'etcd-data' at it. On kubeadm clusters, also set etcd.local.dataDir in the kubeadm-config ConfigMap, otherwise the next kubeadm upgrade reverts to the old dir. — <https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/>
- [verified] v1 Endpoints API deprecated in v1.33 (KEP-4974). The API server returns 'Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice' on 'kubectl get endpoints'. Replacement: 'kubectl get endpointslice -l kubernetes.io/service-name=<svc>'. A Service can have multiple EndpointSlices (per IP family, per port set, >100 endpoints). The Endpoints type will probably never be fully removed, but users should migrate. — <https://kubernetes.io/blog/2025/04/24/endpoints-deprecation/>
- [verified] kubectl autoscale: --cpu-percent is deprecated (MarkDeprecated present in v1.34.0 source, absent in v1.33.0). Message: "Use --cpu with percentage or resource quantity format (e.g., '70%' for utilization or '500m' for milliCPU)." New flags --cpu and --memory accept a percentage or a quantity, e.g. 'kubectl autoscale deployment foo --min=2 --max=10 --cpu=80%' or '--cpu=500m --memory=200Mi'. --cpu-percent and --cpu are mutually exclusive. kubectl tries autoscaling/v2 first. — <https://github.com/kubernetes/kubernetes/blob/v1.37.3/staging/src/k8s.io/kubectl/pkg/cmd/autoscale/autoscale.go>
- [verified] Native sidecar containers (an initContainer with restartPolicy: Always) are Stable in v1.33. The SidecarContainers feature gate is GA and locked on from 1.33 (alpha 1.28, beta 1.29-1.32). — <https://kubernetes.io/blog/2025/04/23/kubernetes-v1-33-release/>
- [verified] In-place Pod resize (KEP-1287) is GA in v1.35. InPlacePodVerticalScaling gate: alpha 1.27-1.32, beta 1.33-1.34, stable/locked 1.35. Use 'kubectl patch pod <p> --subresource resize --patch ...' (kubectl >= v1.32 required). Status shows the PodResizePending / PodResizeInProgress conditions. resizePolicy[].restartPolicy is NotRequired (default) or RestartContainer. In v1.37, scheduler preemption for in-place resize (InPlacePodVerticalScalingSchedulerPreemption) and memory-backed emptyDir resize (InPlacePodVerticalScalingMemoryBackedVolumes) are new alpha features. — <https://kubernetes.io/docs/tasks/configure-pod-container/resize-container-resources/>
- [verified] No built-in API versions stopped being served in 1.33-1.37. The last served-API removal in the Deprecated API Migration Guide is v1.32 (flowcontrol.apiserver.k8s.io/v1beta3 -> v1). — <https://kubernetes.io/docs/reference/using-api/deprecation-guide/>
- [verified] v1.33 removals and deprecations: Endpoints API deprecated. Node .status.nodeInfo.kubeProxyVersion removed. In-tree gitRepo volume driver disabled by default (opt-in gate GitRepoVolumeDriver). Windows hostNetwork pods removed. Sidecars GA. — <https://kubernetes.io/blog/2025/04/23/kubernetes-v1-33-release/>
- [verified] v1.34 deprecations: kubelet cgroupDriver config field and --cgroup-driver deprecated (auto-detect via CRI is GA). containerd 1.x support ends after v1.35. Service trafficDistribution 'PreferClose' deprecated in favour of PreferSameZone/PreferSameNode. — <https://kubernetes.io/blog/2025/08/27/kubernetes-v1-34-release/>
- [verified] v1.35 deprecations: cgroup v1 support removed by default (failCgroupV1=true). kube-proxy ipvs mode deprecated (use nftables). Last release supporting containerd 1.x. Ingress NGINX retirement announced (best-effort maintenance until March 2026, then archived; migrate to Gateway API). In-place pod resize GA. — <https://kubernetes.io/blog/2025/12/17/kubernetes-v1-35-release/>
- [verified] The kubernetes/ingress-nginx GitHub repo is archived (last push 2026-03-23; last releases helm-chart-4.15.1 / 4.14.5 on 2026-03-19). Gateway API latest release is v1.7.0 (2026-10-29). — <https://github.com/kubernetes/ingress-nginx>
- [verified] v1.36 changes: Service .spec.externalIPs deprecated (warnings from v1.36, removal planned v1.43, KEP-5707, CVE-2020-8554). The gitRepo volume plugin is permanently disabled and cannot be re-enabled. Graduations to stable include User Namespaces in pods, MutatingAdmissionPolicy, Node log query, fine-grained kubelet API authorization, and OCI image volume source. — <https://kubernetes.io/blog/2026/04/22/kubernetes-v1-36-release/>
- [verified] v1.37 deprecations and removals. 'kubectl run --filename/-f' deprecated (#138671). Static Pods referencing Secrets/ConfigMaps now strictly rejected and the PreventStaticPodAPIReferences gate removed. kube-proxy ipvs mode logs a warning; it is expected to be disabled by default in v1.40 and removed in v1.43 (KEP-5495). kube-dns retired, with no new packages expected after v1.40 (use CoreDNS). VolumeCapacityPriority folded into StorageCapacityScoring. Check proxy mode with: kubectl -n kube-system get configmap kube-proxy -o jsonpath='{.data.config\.conf}' | grep 'mode:' — <https://kubernetes.io/blog/2026/08/26/kubernetes-v1-37-release/>
- [verified] v1.37 notable GA features: KYAML output ('kubectl get -o kyaml'), metrics.k8s.io v1 (v1beta1 still served), SELinuxMount/SELinuxChangePolicy (enabled by default; set seLinuxChangePolicy: Recursive to keep the old behaviour), ClusterTrustBundles, Pod Certificates, Storage Version Migrator (storagemigration.k8s.io/v1), configurable HPA tolerance. Beta: HPA scale-to-zero (minReplicas: 0, object/external metrics only, on by default), MemoryQoS (cgroup v2), gang scheduling. — <https://kubernetes.io/blog/2026/08/26/kubernetes-v1-37-release/>
- [likely] Planned for v1.38 (sneak peek, may change). KUBECTL_REMOTE_COMMAND_WEBSOCKETS and KUBECTL_PORT_FORWARD_WEBSOCKETS env vars removed. kuberc graduates to kubectl.config.k8s.io/v1 without the 'name' allowlist alias. The kubelet requires the runtime to report its cgroup driver via the RuntimeConfig RPC: the cgroupDriver field is rejected unless the LegacyCgroupDriverFallback gate is set, and kubeadm stops setting cgroupDriver: systemd. Pod-level resources go GA. Admission webhooks no longer see TokenReview/SubjectAccessReview etc. (ExcludeAdmissionWebhookVirtualResources, on since v1.37). — <https://kubernetes.io/blog/2026/11/23/kubernetes-v1-38-sneak-peek/>

### Commands

- **Load kernel/sysctl prerequisite: enable IPv4 forwarding (only step in current official doc)**

```bash
cat <<EOF | sudo tee /etc/sysctl.d/k8s.conf
net.ipv4.ip_forward = 1
EOF
sudo sysctl --system
sysctl net.ipv4.ip_forward
```
- **Disable swap (temporary + persistent; edit /etc/fstab to remove swap entries)**

```bash
sudo swapoff -a
sudo sed -i '/\sswap\s/ s/^/#/' /etc/fstab
```
- **Configure containerd 2.x systemd cgroup driver (the TOML block must end up in /etc/containerd/config.toml)**

```bash
sudo mkdir -p /etc/containerd
containerd config default | sudo tee /etc/containerd/config.toml
# ensure under [plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runc.options]:  SystemdCgroup = true
# ensure 'cri' is NOT in disabled_plugins
sudo systemctl restart containerd
```
- **Install kubeadm/kubelet/kubectl v1.37 from pkgs.k8s.io on Ubuntu 24.04**

```bash
sudo apt-get update
sudo apt-get install -y apt-transport-https ca-certificates curl gpg
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.37/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.37/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
sudo apt-get install -y kubelet kubeadm kubectl
sudo apt-mark hold kubelet kubeadm kubectl
sudo systemctl enable --now kubelet
```
- **Pin an exact package version (format <ver>-1.1)**

```bash
sudo apt-get install -y kubelet=1.37.3-1.1 kubeadm=1.37.3-1.1 kubectl=1.37.3-1.1
```
- **Switch apt repo to the next minor before a minor upgrade (example 1.36 -> 1.37)**

```bash
sudo sed -i 's#/v1.36/#/v1.37/#' /etc/apt/sources.list.d/kubernetes.list
cat /etc/apt/sources.list.d/kubernetes.list
sudo apt update && sudo apt-cache madison kubeadm
```
- **Upgrade first control plane node (replace x with patch)**

```bash
sudo apt-mark unhold kubeadm && sudo apt-get update && sudo apt-get install -y kubeadm='1.37.x-*' && sudo apt-mark hold kubeadm
kubeadm version
sudo kubeadm upgrade plan
sudo kubeadm upgrade apply v1.37.x
kubectl drain <node> --ignore-daemonsets
sudo apt-mark unhold kubelet kubectl && sudo apt-get update && sudo apt-get install -y kubelet='1.37.x-*' kubectl='1.37.x-*' && sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload && sudo systemctl restart kubelet
kubectl uncordon <node>
```
- **Upgrade additional control plane nodes and workers (after kubeadm package upgrade)**

```bash
sudo kubeadm upgrade node
```
- **etcd snapshot save (still etcdctl)**

```bash
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key snapshot save /backup/snapshot.db
```
- **etcd snapshot verify and restore (etcdutl; etcdctl variants removed in etcd 3.6)**

```bash
etcdutl --write-out=table snapshot status /backup/snapshot.db
etcdutl --data-dir /var/lib/etcd-restore snapshot restore /backup/snapshot.db
```
- **Inspect Service backends the non-deprecated way**

```bash
kubectl get endpointslice -l kubernetes.io/service-name=myservice
```
- **Create HPA with current flags (--cpu-percent deprecated since 1.34)**

```bash
kubectl autoscale deployment foo --min=2 --max=10 --cpu=80%
kubectl autoscale deployment bar --min=2 --max=8 --cpu=60% --memory=70%
```
- **In-place pod resize (GA 1.35, kubectl >= 1.32)**

```bash
kubectl patch pod resize-demo -n qos-example --subresource resize --patch '{"spec":{"containers":[{"name":"pause", "resources":{"requests":{"cpu":"800m"}, "limits":{"cpu":"800m"}}}]}}'
```
- **Check kube-proxy mode (ipvs deprecated)**

```bash
kubectl -n kube-system get configmap kube-proxy -o jsonpath='{.data.config\.conf}' | grep 'mode:'
```
- **Check latest stable version markers**

```bash
curl -sL https://dl.k8s.io/release/stable.txt; curl -sL https://dl.k8s.io/release/stable-1.37.txt
```

### Warnings for authors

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

## Current CKA (Certified Kubernetes Administrator) exam: curriculum v1.37, logistics, PSI/ExamUI environment and exam-day rules (verified 2026-11-28)

- [verified] The current official CKA curriculum file is CKA_Curriculum_v1.37.pdf in github.com/cncf/curriculum, added in commit b3c8508b 'Add CKA_Curriculum_v1.37.pdf and cleanup' on 2026-10-15 (merged via PR #108). Earlier: CKA v1.35 added 2026-03-03 (commit 008b73c0), CKA v1.34 added 2025-10-28 (commit 12981bc4). Older versions sit in old-versions/ (CKA_Curriculum_v1.19 ... v1.35, plus 'CKA_Curriculum Coming Soon Q1 2025.pdf'). — <https://github.com/cncf/curriculum>
- [verified] The competency text of CKA curriculum v1.37 is word-for-word identical to v1.35 (whitespace-normalised text compare of both PDFs). The last real change to the competency list was the 2025-02-18 revision; version bumps since then only track the Kubernetes minor version. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKA_Curriculum_v1.37.pdf>
- [verified] README convention: 'The document major and minor version (e.g., the 1 and 8 in 1.8.0) match the version of Kubernetes. The patch version ... represents any iterations in the documentation for that version of Kubernetes.' The curriculum is licensed CC-BY 4.0+. — <https://github.com/cncf/curriculum/blob/master/README.md>
- [verified] Domain 'Storage' is 10%. Competencies, verbatim: 'Implement storage classes and dynamic volume provisioning'; 'Configure volume types, access modes and reclaim policies'; 'Manage persistent volumes and persistent volume claims'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKA_Curriculum_v1.37.pdf>
- [verified] Domain 'Troubleshooting' is 30%. Competencies, verbatim: 'Troubleshoot clusters and nodes'; 'Troubleshoot cluster components'; 'Monitor cluster and application resource usage'; 'Manage and evaluate container output streams'; 'Troubleshoot services and networking'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKA_Curriculum_v1.37.pdf>
- [verified] Domain 'Workloads and Scheduling' is 15%. Competencies, verbatim: 'Understand application deployments and how to perform rolling update and rollbacks'; 'Use ConfigMaps and Secrets to configure applications'; 'Configure workload autoscaling'; 'Understand the primitives used to create robust, self-healing, application deployments'; 'Configure Pod admission and scheduling (limits, node affinity, etc.)'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKA_Curriculum_v1.37.pdf>
- [verified] Domain 'Cluster Architecture, Installation and Configuration' is 25%. Competencies, verbatim: 'Manage role based access control (RBAC)'; 'Prepare underlying infrastructure for installing a Kubernetes cluster'; 'Create and manage Kubernetes clusters using kubeadm'; 'Manage the lifecycle of Kubernetes clusters'; 'Implement and configure a highly-available control plane'; 'Use Helm and Kustomize to install cluster components'; 'Understand extension interfaces (CNI, CSI, CRI, etc.)'; 'Understand CRDs, install and configure operators'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKA_Curriculum_v1.37.pdf>
- [verified] Domain 'Servicing and Networking' (the PDF really spells it 'Servicing'; the LF web page calls it 'Services & Networking') is 20%. Competencies, verbatim: 'Understand connectivity between Pods'; 'Define and enforce Network Policies'; 'Use ClusterIP, NodePort, LoadBalancer service types and endpoints'; 'Use the Gateway API to manage Ingress traffic'; 'Know how to use Ingress controllers and Ingress resources'; 'Understand and use CoreDNS'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKA_Curriculum_v1.37.pdf>
- [verified] The current CKA competency set took effect 'Tuesday, February 18, 2025 00:00 UTC'. Domains and weights did not change; the competencies within them were added to, removed and reworded. 'The only date that matters is the date you sit for the exam.' The page metadata gives a publish date of 2024-08-28. No later CKA competency change has been announced for 2025-2026. — <https://training.linuxfoundation.org/certified-kubernetes-administrator-cka-program-changes/>
- [verified] Exam format: online, proctored, performance-based tasks solved from a command line running Kubernetes. 15-20 performance-based tasks in 2 hours. No prerequisites. LF lists the level as Intermediate. — <https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad>
- [verified] Passing score: CKA 66% or above, CKAD 66%, CKS 67%. Exams are scored automatically and results are emailed within 24 hours. LF does not report per-item performance. There may be more than one way to do a task; any path that produces the correct result is accepted unless the task says otherwise. — <https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks>
- [verified] Price on the LF CKA page: exam only $445 USD; exam plus THRIVE-ONE Annual Subscription $625; exam plus Kubernetes Fundamentals (LFS258) $645. The registration includes one retake ('Two exam attempts'), 12 months to schedule and take the exam, and two killer.sh simulator attempts. The certification is valid for 2 years. — <https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/>
- [verified] Retake policy: 'One (1) retake per Exam purchase will be granted in the event that a passing score is not achieved'. The retake must be taken within 12 months of the original purchase, or before a corporate subscription expires, whichever comes first. SINGLE / SINGLE-ATTEMPT purchases get only one attempt. A no-show forfeits the fees and the retake. — <https://docs.linuxfoundation.org/tc-docs/certification/exam-terms-of-service>
- [verified] Killer.sh simulator: 'two simulation attempts (per exam registration). Each attempt grants 36 hours of access starting from the time of activation. The simulation will provide graded results.' Simulator access is NOT included in CKA-SINGLE, CKAD-SINGLE or CKS-SINGLE registrations. You open it from the Exam Simulator button in the LF Exam Preparation Checklist. — <https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks>
- [verified] Killer.sh FAQ: the CKA simulator has 17 + 17 questions across two sets (CKA-A and CKA-B) and runs Kubernetes 1.37. It costs 39.99 USD when bought separately. The interface is 'very similar' to the real exam but not identical: the real exam uses the PSI Secure Browser and restricts Firefox to allowed URLs; the simulator does not. — <https://killer.sh/faq>
- [verified] Certification validity: CKA, CKAD and CKS are valid for 2 years (24 months from the pass date). CKA and CKAD earned before April 1, 2024 are valid for 3 years. To renew, retake and pass the same exam before it expires; the renewal lasts 2 years from the new pass date. — <https://docs.linuxfoundation.org/tc-docs/certification/lf-handbook2/certificates-and-certification>
- [verified] CARE program (Certification Advancement & Recertification Experience) started 2026-01-01. Earning or recertifying CKS on or after 2026-06-18 automatically renews CKA, aligning the CKA expiry with the new CKS expiry; CKS also renews KCSA and KCNA. You must have held CKA before (current or expired). Renewals are not retroactive. — <https://training.linuxfoundation.org/care-program/>
- [verified] Kubernetes version in the exam: 'The CKA environment is currently running Kubernetes v1.37'. The environment is aligned with the newest K8s minor version 'within approximately 4 to 8 weeks of the K8s release date'. — <https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad>
- [verified] Kubernetes release dates from GitHub releases: v1.35.0 on 2025-12-17, v1.36.0 on 2026-04-22, v1.37.0 on 2026-08-26. v1.38.0-beta.0 came out 2026-11-06. SIG Release plans v1.38.0 for Wednesday 16 December 2026, so the exam will likely move to 1.38 around mid-January to mid-February 2027. — <https://github.com/kubernetes/sig-release/blob/master/releases/release-1.38/README.md>
- [verified] Supported Kubernetes minor versions on 2026-11-28: 1.37 (latest patch 1.37.2, EOL 2027-10-28), 1.36 (1.36.6, EOL 2027-06-28), 1.35 (1.35.10, EOL 2027-02-28). All three latest patches were released 2026-10-13. — <https://kubernetes.io/releases/>
- [verified] Allowed documentation for CKA and CKAD: https://kubernetes.io/docs (the site search is allowed, 'but you must not open external search results'); https://kubernetes.io/blog/; https://helm.sh/docs; task-specific documentation linked in the 'Quick Reference' box; and, for CKA only, Gateway API docs at https://gateway-api.sigs.k8s.io. Translations are allowed, but the English version is recommended. Documents under /usr/share, man pages and distribution packages are also permitted. — <https://docs.linuxfoundation.org/tc-docs/certification/certification-resources-allowed>
- [verified] Exam environment: every task must be done on a designated host. An infobox gives the 'ssh <nodename>' command. Nested ssh is not supported. Run 'exit' to return to the base system (hostname 'base'). 'sudo -i' gives elevated privileges. You must NOT reboot the base node. The SSH hosts come with 'kubectl with k alias and Bash autocompletion', 'yq', 'curl and wget', and 'man'; the base host has none of these tools. jq and tmux are not listed. — <https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad>
- [verified] Keyboard in the remote desktop: in the Terminal, copy is Ctrl+Shift+C and paste is Ctrl+Shift+V (or use the right-click menu); in other desktop apps, Ctrl+C and Ctrl+V. Use Ctrl+Alt+W instead of Ctrl+W, which closes the Chrome tab. CTRL+ALT+K locates the cursor. The INSERT key is prohibited, so press 'i' in vim to enter insert mode. A Virtual Keyboard desktop icon is there for special characters on international keyboards. — <https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad>
- [verified] ExamUI (CKA, CKAD, CKS, LFCS, ICA): a Content Panel on the left plus a Remote Desktop with a Terminal Emulator, Firefox (for the allowed resources, with the Simple Translate extension), a Virtual Keyboard, and the VSCodium editor, whose integrated terminal may be used (installing extensions is prohibited). The timer starts after the ExamUI Tour ends or is hidden. Alerts appear at 30, 15 and 5 minutes left. The timer cannot be paused, and lost time cannot be added back after a disconnect. A 'Reset Desktop' button is available. End the exam with 'End Exam', then 'End Session'. — <https://docs.linuxfoundation.org/tc-docs/certification/lf-handbook2/exam-user-interface/examui-performance-based-exams>
- [verified] Proctoring: PSI 'Bridge' platform with the PSI Secure Browser, which is downloaded at exam launch. Run the system check at https://syscheck.bridge.psiexams.com/. Requirements: one active monitor only (dual monitors not supported); LF recommends a 15-inch or larger screen at 1080p; a movable webcam; a microphone; reliable internet (wired preferred); HTTPS access to *.s3.amazonaws.com; WebRTC allowed. A virtual machine cannot be used. Avoid work-provided devices. Admin rights are needed to install apps and stop processes. — <https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks>
- [verified] Scheduling: 12 months from registration to schedule and take the exam (and the retake). Time slots can be booked up to 90 days ahead. A 24-hour lead time is needed for VM preparation, so the earliest booking is the next day. You can cancel or reschedule until 24 hours before the start time; after that, no changes are possible. — <https://docs.linuxfoundation.org/tc-docs/certification/lf-handbook2/scheduling-or-rescheduling-an-exam>
- [verified] Check-in: 'Take Exam' in My Portal opens up to 30 minutes before the scheduled time. You must start no later than 30 minutes after the scheduled time, or you are marked a no-show (no refund, no reschedule). The self check-in covers agreement screens, an ID photo, a selfie, and a live room scan by the Check-in Specialist, whose wait 'SHOULD NOT EXCEED 15 minutes' (use LIVE CHAT). The verified name cannot be changed once launch starts. The PSI Remote Testing Tutorial takes about 30 minutes and is available up to 150 minutes before the reservation. — <https://docs.linuxfoundation.org/tc-docs/certification/lf-handbook2/taking-the-exam>
- [verified] ID: a valid, unexpired, original physical government ID with name, photo and signature (biometric IDs without a signature are accepted). The first and last name must exactly match the verified name in the checklist. Candidates aged 16-18 may test if a parent or guardian submits the Parental Release form at least 2 weeks in advance and is present at check-in. — <https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad>
- [verified] Room and conduct rules: private, walled, quiet, well-lit room with the door closed; no one else present; clear desk, nothing under the desk, no papers on the walls; no public spaces. No eating, gum or drinks other than clear liquid in a label-free clear bottle or glass. Do not read questions aloud or leave the camera view without permission. No earbuds or wearables. No writing on anything outside the exam console. Pausing for a break does not stop the timer. — <https://docs.linuxfoundation.org/tc-docs/certification/lf-handbook2/exam-rules-and-policies>
- [verified] Languages: CKA tasks are available in English, Japanese and Simplified Chinese. The task language can be switched in the Content Panel; proctor communication and the terminal stay in English. Japanese-only and Chinese-only registrations also exist. — <https://docs.linuxfoundation.org/tc-docs/certification/lf-handbook2/language>
- [verified] Rescoring: a candidate who fails can request a paid rescore within 2 days of receiving the score report. The fee is refunded if the result changes to Pass. — <https://docs.linuxfoundation.org/tc-docs/certification/lf-handbook2/exam-scoring-and-notification/exam-results-no-pass>
- [verified] CKS requires that the candidate has 'taken and passed' the CKA exam before attempting CKS. — <https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks>

### Commands

- **Exam-host shell: move to the task's designated host (shown in the task infobox), then go back to base when done. Nested ssh is not supported.**

```bash
ssh <nodename>
# ... solve task ...
exit
```
- **Get root on an exam host**

```bash
sudo -i
```
- **Pre-exam PSI system check (run on the computer you will test from)**

```bash
Open https://syscheck.bridge.psiexams.com/ in Chrome
```
- **Fallback exam launch if the Take Exam button fails**

```bash
Open https://test-takers.psiexams.com/linux/manage and log in with your LF account
```
- **Download the official CKA curriculum PDF to cite in the course**

```bash
curl -sSLO https://raw.githubusercontent.com/cncf/curriculum/master/CKA_Curriculum_v1.37.pdf
```

### Warnings for authors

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

## Current CKS (Certified Kubernetes Security Specialist) exam: curriculum, domains, logistics, allowed docs, 2024-2026 changes, plus KCNA/KCSA entry-level certs (as of 2026-11-28)

- [verified] The CKS exam currently runs Kubernetes v1.37. The LF CKS page says 'Software Version: Kubernetes v1.37', and the CKS Important Instructions say 'The CKS environment is currently running Kubernetes v1.37.' — <https://docs.linuxfoundation.org/tc-docs/certification/important-instructions-cks>
- [verified] The LF says the CKS exam environment moves to the newest K8s minor version 'within approximately 4 to 8 weeks of the K8s release date'. — <https://training.linuxfoundation.org/certification/certified-kubernetes-security-specialist/>
- [verified] Kubernetes 1.37 is the newest supported minor. Latest patch is 1.37.2 (2026-10-13), and EOL is 2027-10-28. 1.36 (latest 1.36.6, EOL 2027-06-28) and 1.35 (latest 1.35.10, EOL 2027-02-28) are also supported. 1.38 is in planning. — <https://kubernetes.io/releases/>
- [likely] v1.37.0 GitHub release is dated 26 Aug. The page did not show the year, but 2026 follows from 1.37.2 shipping on 2026-10-13. — <https://github.com/kubernetes/kubernetes/releases/tag/v1.37.0>
- [verified] The official curriculum repo is github.com/cncf/curriculum. The current file is 'CKS_Curriculum v1.37.pdf' (the filename contains a space), added in commit 'Add CKS 1.37' on 2026-11-03. Older PDFs (v1.19 to v1.34) are in old-versions/. The README says the major.minor in the version number matches the Kubernetes version, and the patch number marks document revisions. — <https://github.com/cncf/curriculum>
- [verified] The CKS v1.37 PDF is byte-identical to the v1.34 PDF (same MD5, e36c7fc3f626496aaaee706262475fbd), and its embedded LastModified date is 2025-04-08. The competencies have therefore not changed between v1.34 and v1.37. The LF CKS page still links 'CKS_Curriculum v1.34.pdf'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKS_Curriculum%20v1.37.pdf>
- [verified] Domain 1, Cluster Setup, 15% (verbatim from v1.37 PDF): 'Use Network security policies to restrict cluster level access'; 'Use CIS benchmark to review the security configuration of Kubernetes components (etcd, kubelet, kubedns, kubeapi)'; 'Properly set up Ingress objects with TLS'; 'Protect node metadata and endpoints'; 'Verify platform binaries before deploying'. The LF web page words the third bullet as 'Properly set up Ingress with TLS'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKS_Curriculum%20v1.37.pdf>
- [verified] Domain 2, Cluster Hardening, 15% (verbatim): 'Use Role Based Access Controls to minimize exposure'; 'Exercise caution in using service accounts e.g. disable defaults, minimize permissions on newly created ones'; 'Restrict access to Kubernetes API'; 'Upgrade Kubernetes to avoid vulnerabilities'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKS_Curriculum%20v1.37.pdf>
- [verified] Domain 3, System Hardening, 10% (verbatim): 'Minimize host OS footprint (reduce attack surface)'; 'Using least-privilege identity and access management'; 'Minimize external access to the network'; 'Appropriately use kernel hardening tools such as AppArmor, seccomp'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKS_Curriculum%20v1.37.pdf>
- [verified] Domain 4, Minimize Microservice Vulnerabilities, 20% (verbatim): 'Use appropriate pod security standards'; 'Manage kubernetes secrets'; 'Understand and implement isolation techniques (multi-tenancy, sandboxed containers, etc.)'; 'Implement Pod-to-Pod encryption (Cilium, Istio)'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKS_Curriculum%20v1.37.pdf>
- [verified] Domain 5, Supply Chain Security, 20% (verbatim): 'Minimize base image footprint'; 'Understand your supply chain (e.g. SBOM, CI/CD, artifact repositories)'; 'Secure your supply chain (permitted registries, sign and validate artifacts, etc.)'; 'Perform static analysis of user workloads and container images (e.g. Kubesec, KubeLinter)'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKS_Curriculum%20v1.37.pdf>
- [verified] Domain 6, Monitoring, Logging and Runtime Security, 20% (verbatim): 'Perform behavioral analytics to detect malicious activities'; 'Detect threats within physical infrastructure, apps, networks, data, users and workloads'; 'Investigate and identify phases of attack and bad actors within the environment'; 'Ensure immutability of containers at runtime'; 'Use Kubernetes audit logs to monitor access'. — <https://raw.githubusercontent.com/cncf/curriculum/master/CKS_Curriculum%20v1.37.pdf>
- [verified] A curriculum change took effect 2024-10-15 00:00 UTC; the change was first announced for 2024-09-12. Domain names stayed the same, weights changed and competencies were added, removed or reworded. The rule is set by the exam date, so any exam or retake taken on or after 2024-10-15 uses the new curriculum. — <https://training.linuxfoundation.org/cks-program-changes/>
- [verified] Comparing the pre-Oct-2024 curriculum (v1.29 PDF) with the current one: Cluster Setup went from 10% to 15% and System Hardening from 15% to 10%; the other four domains kept their weights. Removed: 'Minimize use of, and access to, GUI elements', 'Setup appropriate OS level security domains', 'Scan images for known vulnerabilities' (as a separate bullet), 'Use container runtime sandboxes in multi-tenant environments (e.g. gvisor, kata containers)' (replaced by the generic isolation bullet) and 'Implement pod to pod encryption by use of mTLS' (now names Cilium, Istio). 'Ingress objects with security control' became 'with TLS'. 'Update Kubernetes frequently' became 'Upgrade Kubernetes to avoid vulnerabilities'. 'Minimize IAM roles' became 'Using least-privilege identity and access management'. New bullets: 'Use appropriate pod security standards' and 'Understand your supply chain (e.g. SBOM, CI/CD, artifact repositories)'. Static analysis now names Kubesec and KubeLinter. — <https://raw.githubusercontent.com/cncf/curriculum/master/old-versions/CKS_Curriculum_%20v1.29.pdf>
- [verified] Exam format: an online, proctored, performance-based test that requires solving multiple tasks from a command line running Kubernetes. It lasts 2 hours and has 15-20 performance-based tasks. — <https://docs.linuxfoundation.org/tc-docs/certification/important-instructions-cks>
- [verified] Passing score: CKS 67%; CKA and CKAD 66%. FAQ wording: 'For the CKS Exam, a score of 67% or above must be earned to pass.' The score report is emailed within 24 hours. — <https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks>
- [verified] Prices on the LF page: $445 for the exam only; $625 for the exam plus a THRIVE-ONE Annual Subscription; $645 for the exam plus the LFS260 course. Every registration includes one retake and gives 12 months to schedule and take the exam. — <https://training.linuxfoundation.org/certification/certified-kubernetes-security-specialist/>
- [verified] Validity is 2 years. Passing the exam again before expiry renews it for 2 more years from the pass date. — <https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks>
- [verified] Prerequisite (exact current wording): 'CKS candidates must have taken and passed the Certified Kubernetes Administrator (CKA) exam prior to attempting the CKS exam.' The current text does NOT require the CKA to be active. — <https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks>
- [verified] The CARE program started 2026-01-01. A CKS earned or recertified on or after 2026-06-18 automatically renews a previously earned CKA, even an expired one, but never grants a CKA the candidate never held. A CKS earned or recertified on or after 2026-01-01 also renews a previously earned KCSA. CKA or CKAD renews KCNA. One CKS can therefore renew up to three certs: KCSA, CKA and KCNA. — <https://training.linuxfoundation.org/care-program/>
- [verified] The killer.sh simulator gives two attempts per exam registration, and each attempt gives 36 hours of access from activation. It is opened from the 'Preparing for the Exam' section of the Exam Preparation Checklist on My Portal. It is NOT included in CKS-SINGLE registrations. — <https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks>
- [verified] Resources allowed in the CKS exam, using the VM browser only: https://kubernetes.io/docs/ (its search is allowed, but you must not open external search results), https://kubernetes.io/blog/, https://falco.org/docs/, https://kubernetes-sigs.github.io/bom/cli-reference/, https://etcd.io/docs/, https://kubernetes.github.io/ingress-nginx/user-guide/nginx-configuration/, https://docs.cilium.io/, https://istio.io/latest/docs/, plus task-specific docs given in each task's Quick Reference box. Trivy, AppArmor, kube-bench, Kubesec and KubeLinter docs are NOT on the list. — <https://docs.linuxfoundation.org/tc-docs/certification/certification-resources-allowed>
- [verified] For comparison, CKA allows kubernetes.io/docs, kubernetes.io/blog, helm.sh/docs, gateway-api.sigs.k8s.io and Quick Reference links. CKAD allows kubernetes.io/docs, kubernetes.io/blog, helm.sh/docs and Quick Reference links. No outside resources are allowed in multiple-choice exams (KCNA, KCSA). — <https://docs.linuxfoundation.org/tc-docs/certification/certification-resources-allowed>
- [verified] CKS exam environment: each task names a host, which you reach with 'ssh <nodename>'. Nested ssh is not supported, and you must return to the base node after each task. 'sudo -i' gives root. kubectl with the 'k' alias and bash autocompletion, yq, curl, wget and man are preinstalled on the task hosts. The base node (hostname 'base') has none of these tools and must NOT be rebooted. In the terminal, copy is Ctrl+Shift+C and paste is Ctrl+Shift+V. Use Ctrl+Alt+W, not Ctrl+W, to avoid closing the Chrome tab. The INSERT key is blocked, so press 'i' in vim. Ctrl+Alt+K locates the cursor. Tasks are available in English, Simplified Chinese and Japanese. — <https://docs.linuxfoundation.org/tc-docs/certification/important-instructions-cks>
- [verified] KCNA: an online, proctored, multiple-choice exam of 90 minutes. It costs $250 for the exam only, $299 with the LFS250 course or $495 with THRIVE-ONE. It includes one retake, is valid for 2 years and has no prerequisites. Experience level is 'Beginner' ('Your Kubernetes & cloud native career path starts here'). Domains: Kubernetes Fundamentals 44%, Container Orchestration 28%, Cloud Native Application Delivery 16%, Cloud Native Architecture 12%. — <https://training.linuxfoundation.org/certification/kubernetes-cloud-native-associate/>
- [verified] KCSA: an online, proctored, multiple-choice exam of 90 minutes. It costs $250 for the exam only or $495 with THRIVE-ONE. It includes one retake, gives 12 months of eligibility, is valid for 2 years and has no prerequisites. The LF calls it a 'pre-professional certification' and 'the perfect first step', and its 'What comes next' section points to LFCS or CKA. Domains: Overview of Cloud Native Security 14%; Kubernetes Cluster Component Security 22%; Kubernetes Security Fundamentals 22%; Kubernetes Threat Model 16%; Platform Security 16%; Compliance and Security Frameworks 10%. — <https://training.linuxfoundation.org/certification/kubernetes-and-cloud-native-security-associate-kcsa/>
- [verified] Ingress NGINX (kubernetes/ingress-nginx) was retired on 2026-03-24 and gets no further releases, bugfixes or security fixes. Gateway API is the recommended replacement, and Ingress2Gateway 1.0 was released 2026-03-20. Its configuration docs are still on the CKS allowed-resources list, and the curriculum still says 'Properly set up Ingress objects with TLS'. — <https://kubernetes.io/blog/2025/11/11/ingress-nginx-retirement/>

### Commands

- **Download the current official CKS curriculum PDF (filename has a space)**

```bash
curl -L -o CKS_Curriculum_v1.37.pdf "https://raw.githubusercontent.com/cncf/curriculum/master/CKS_Curriculum%20v1.37.pdf"
```
- **Download the pre-Oct-2024 CKS curriculum to compare old and new versions**

```bash
curl -L -o CKS_v1.29.pdf "https://raw.githubusercontent.com/cncf/curriculum/master/old-versions/CKS_Curriculum_%20v1.29.pdf"
```
- **Become root on an exam task host (from the CKS Important Instructions)**

```bash
ssh <nodename> && sudo -i
```

### Warnings for authors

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

## Local Kubernetes lab environments for learners (Windows 11 and Linux/macOS): kind, minikube, Docker Desktop Kubernetes, WSL2, Multipass, Vagrant+VirtualBox, k3d/k3s, Killercoda, killer.sh, Play with Kubernetes, metrics-server on kind. Researched 2026-11-28.

- [verified] Current upstream Kubernetes stable is v1.37.3 (dl.k8s.io/release/stable.txt). Patch releases v1.37.3, v1.36.7 and v1.35.11 shipped 2025-11-25... correction: 2026-11-25. v1.38.0-beta.0 was published 2026-11-06, so v1.38 is not GA yet. — <https://dl.k8s.io/release/stable.txt>
- [verified] kind latest release is v0.33.0, published 2026-08-26. Its default node image is kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5. It also has pre-built images for v1.36.4, v1.35.8 and v1.34.11. The release notes say you MUST pin the @sha256 digest to get an image built for this release. Images are amd64 and arm64 and must match the host platform. — <https://github.com/kubernetes-sigs/kind/releases/tag/v0.33.0>
- [verified] Previous kind releases: v0.32.0 (2026-06-02, default v1.36.1), v0.31.0 (2025-12-18, v1.35.0), v0.30.0 (2025-08-27, v1.34.0), v0.29.0 (2025-05-21, v1.33.1). — <https://github.com/kubernetes-sigs/kind/releases>
- [verified] kind's default CNI (kindnetd) enforces NetworkPolicy out of the box since kind v0.24.0 (published 2024-08-15). It does this through sigs.k8s.io/kube-network-policies. The current kindnetd main.go imports sigs.k8s.io/kube-network-policies/pkg/networkpolicy and runs a NetworkPolicy controller. Older blog posts that say 'kind does not support NetworkPolicy, install Calico' are outdated. — <https://github.com/kubernetes-sigs/kind/releases/tag/v0.24.0>
- [verified] kube-network-policies (the engine embedded in kindnet) latest is v1.1.3, published 2026-11-02. — <https://github.com/kubernetes-sigs/kube-network-policies/releases>
- [verified] To disable kind's default CNI, set networking.disableDefaultCNI: true in a config with apiVersion kind.x-k8s.io/v1alpha4 and kind: Cluster. The kind maintainers call this a 'power user' feature and say kind 'does not offer support for any third-party CNI'. Default podSubnet is 10.244.0.0/16. The docs give default serviceSubnet as 10.96.0.0/16, though the example uses 10.96.0.0/12. kubeProxyMode can be iptables (default), nftables (Kubernetes v1.31+), ipvs or none. — <https://kind.sigs.k8s.io/docs/user/configuration/>
- [verified] kind install on Windows: `winget install Kubernetes.kind` (winget has 0.33.0), `choco install kind` (Chocolatey has 0.33.0), or `scoop bucket add main` then `scoop install main/kind` (Scoop has 0.33.0). Manual: `curl.exe -Lo kind-windows-amd64.exe https://kind.sigs.k8s.io/dl/v0.33.0/kind-windows-amd64`. Package managers are community-maintained, not maintained by kind. — <https://kind.sigs.k8s.io/docs/user/quick-start/>
- [verified] kind needs Docker, Podman or nerdctl. Select one with KIND_EXPERIMENTAL_PROVIDER=docker|podman|nerdctl. Docker Desktop on Windows/macOS needs at least 6GB RAM for building node images, 8GB recommended. — <https://kind.sigs.k8s.io/docs/user/quick-start/>
- [verified] kind on WSL2 has a known issue: Services with sessionAffinity: ClientIP do not work, because the stock WSL2 kernel lacks the xt_recent module. Fixing it needs a custom kernel set via .wslconfig `[wsl2] kernel=`. To reach a NodePort from Windows, use extraPortMappings (example containerPort/hostPort 30000) or `kubectl port-forward --address=0.0.0.0`. The page recommends at least 8GB memory. — <https://kind.sigs.k8s.io/docs/user/using-wsl2/>
- [verified] minikube latest is v1.39.0, published 2026-09-02 (GitHub API timestamp; the release page shows 2026-09-01). Its default Kubernetes is v1.37.0. The default container runtime is now containerd, a Traefik ingress addon was added, Helm 4 is in the ISO, and VirtualBox on Apple Silicon needs VBox 7.1+. Previous: v1.38.1 (2026-02-19), v1.38.0 (2026-01-29). — <https://github.com/kubernetes/minikube/releases>
- [verified] minikube requires 2+ CPUs, 2GB free memory, 20GB free disk, and a container or VM manager. Windows install: `winget install Kubernetes.minikube` (winget has 1.39.0), `choco install minikube`, or the .exe from https://github.com/kubernetes/minikube/releases/latest/download/minikube-windows-amd64.exe. Scoop main/minikube is 1.39.0. — <https://minikube.sigs.k8s.io/docs/start/>
- [verified] minikube drivers marked preferred: Linux = docker, kvm2. macOS = docker, vfkit. Windows = hyperv, docker. Others: Linux virtualbox/qemu/none/podman(experimental)/ssh. macOS virtualbox/parallels/vmware/qemu/podman(exp)/krunkit(exp)/ssh. Windows virtualbox/vmware/qemu(exp)/podman(exp)/ssh. — <https://minikube.sigs.k8s.io/docs/drivers/>
- [verified] minikube multi-node: `minikube start --nodes 2 -p multinode-demo`. Caveat from the docs: 'Default host-path volume provisioner doesn't support multi-node clusters'. Use the CSI Hostpath Driver addon instead. — <https://minikube.sigs.k8s.io/docs/tutorials/multi_node/>
- [likely] minikube ships a metrics-server addon (manifests in deploy/addons/metrics-server in the minikube repo). Enable it with `minikube addons enable metrics-server`. The addons handbook page does not list it among its 16 'maintained' addons. — <https://github.com/kubernetes/minikube/tree/master/deploy/addons/metrics-server>
- [verified] Docker Desktop built-in Kubernetes has two provisioners. kubeadm: single node, version set by Docker Desktop, works with the Docker or containerd image store. kind: multi-node, you choose the Kubernetes version and node count (changeable later via 'Edit cluster'), works ONLY with the containerd image store, supports ECI. Enable it in Dashboard > Kubernetes > Create cluster. The kubectl context is `docker-desktop`. On Linux, kubectl is not bundled. — <https://docs.docker.com/desktop/use-desktop/kubernetes/>
- [verified] Docker Desktop 4.38 introduced kind-based multi-node Kubernetes (blog dated 2025-02-05). The current Docker Desktop version is 4.100.1, dated 2026-11-23. winget id Docker.DockerDesktop and choco docker-desktop are both 4.100.1. — <https://www.docker.com/blog/docker-desktop-4-38/>
- [verified] WSL install: in an admin PowerShell run `wsl --install`, then reboot. It installs Ubuntu by default. Other commands: `wsl --list --online`, `wsl --install -d <Distro>`, and `wsl --install --web-download -d <Distro>` if the install hangs at 0.0%. Also `wsl -l -v`, `wsl --set-default-version 2`, `wsl --set-version <Distro> 2` and `wsl --update --pre-release`. Requires Windows 10 2004 (build 19041+) or Windows 11. New installs default to WSL 2. — <https://learn.microsoft.com/en-us/windows/wsl/install>
- [verified] Canonical Multipass is actively maintained. Latest v1.17.2 (2026-11-18), v1.17.1 (2026-11-13, fixes a file-transfer vulnerability), v1.17.0 (2026-10-19). 1.16.5 (2026-11-13) is a backport line. — <https://github.com/canonical/multipass/releases>
- [verified] Multipass 1.17.0 changed the default Windows driver to one built on the Host Compute System (HCS) APIs that works on all Windows editions including Home. The Hyper-V and VirtualBox drivers on Windows are deprecated. Hyper-V VMs have a migration path; VirtualBox instances have 'no automatic migration path foreseen'. LXD and libvirt drivers were removed. On macOS, QEMU is the default and the Apple Virtualization driver is in preview (`multipass set local.driver=applevz`). Docs say Windows 10/11 Home/Pro/Enterprise, minimum 1809, Virtual Machine Platform feature enabled, network set to Private, admin to install. macOS 14+. — <https://github.com/canonical/multipass/releases/tag/v1.17.0>
- [verified] Multipass install: Linux `sudo snap install multipass`. Windows: the official .msi from canonical.com/multipass/download/windows. winget id Canonical.Multipass exists but is at 1.17.0, behind 1.17.2. Chocolatey 'multipass' is stale at 1.15.0. Canonical says other package managers are 'not officially supported'. — <https://canonical.com/multipass/docs//latest/how-to-guides/install-multipass/>
- [verified] Vagrant latest stable is 2.4.9, released 2025-08-21 per releases.hashicorp.com API and checkpoint. GitHub releases since then are only 2.4.10.dev pre-releases (latest 2026-06-01). winget Hashicorp.Vagrant and choco vagrant are 2.4.9. — <https://checkpoint-api.hashicorp.com/v1/check/vagrant>
- [verified] Vagrant licensing: released versions 2.4.3 and later (including 2.4.9) are under the Business Source License 1.1. The v2.4.9 LICENSE names HashiCorp as Licensor, and the Additional Use Grant permits production use except offering it to third parties hosted or embedded to compete with HashiCorp's paid versions. Learning and internal use are fine. HashiCorp moved to BSL in August 2023 (FAQ posted 2023-08-10). On 2026-11-02 the main branch LICENSE was reverted to MIT ('Reverts the license update returning to the MIT license'; copyright now 'IBM Corp. 2026'), but no stable release with MIT exists yet. — <https://github.com/hashicorp/vagrant/commit/ab4fc5e3>
- [verified] VirtualBox: winget Oracle.VirtualBox and choco virtualbox are both at 7.2.22. — <https://community.chocolatey.org/packages/virtualbox>
- [verified] k3d latest is v5.9.0, published 2026-06-02 (previous stable v5.8.3, 2025-02-15). The v5.9.0 notes include 'Update the hardcoded k3s version from 1.21 to 1.32', so the default k3s is likely 1.32 unless --image is passed. k3d v5 requires Docker >= v20.10.5. Install: `brew install k3d`, `choco install k3d` (5.9.0), `scoop install k3d` (5.9.0), `winget install k3d.k3d` (winget has 5.9.0, not listed on k3d.io), or the script `curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash` (pin with TAG=v5.9.0). — <https://github.com/k3d-io/k3d/releases>
- [verified] k3d cluster create flags: -s/--servers, -a/--agents, -p/--port [HOST:][HOSTPORT:]CONTAINERPORT[/PROTOCOL][@NODEFILTER] (e.g. -p 8080:80@agent:0), -i/--image, --k3s-arg ARG@NODEFILTER (e.g. --k3s-arg "--disable=traefik@server:0"), --api-port [HOST:]HOSTPORT. — <https://k3d.io/stable/usage/commands/k3d_cluster_create/>
- [verified] k3s latest stable is v1.37.2+k3s1 (2026-11-03), also v1.36.6+k3s1. RCs v1.37.3-rc1+k3s1, v1.36.7-rc1+k3s1 and v1.35.11-rc1+k3s1 were published 2026-11-25. Install the server with `curl -sfL https://get.k3s.io | sh -`. Join an agent with `curl -sfL https://get.k3s.io | K3S_URL=https://myserver:6443 K3S_TOKEN=mynodetoken sh -`. Token: /var/lib/rancher/k3s/server/node-token. Kubeconfig: /etc/rancher/k3s/k3s.yaml. — <https://docs.k3s.io/quick-start>
- [verified] k3s packaged addons: coredns, traefik, local-storage, metrics-server, plus the embedded servicelb. Disable any of them with --disable=<name>. The default CNI is Flannel (vxlan backend). For Calico/Cilium, start with --flannel-backend=none and --disable-network-policy. — <https://docs.k3s.io/installation/packaged-components>
- [verified] metrics-server latest is v0.9.1 (2026-10-29); Helm chart 3.14.0 (2026-08-19). Compatibility: 0.9.x supports Kubernetes 1.34+, 0.8.x 1.31+, 0.7.x 1.27+. Install: `kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml`. Helm: `helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/` then `helm upgrade --install metrics-server metrics-server/metrics-server`. — <https://github.com/kubernetes-sigs/metrics-server>
- [verified] On kind (and other clusters whose kubelet serving certs are not signed by the cluster CA), metrics-server needs the --kubelet-insecure-tls flag, described as 'Do not verify the CA of serving certificates presented by Kubelets. For testing purposes only.' metrics-server's own test chart values use `args: [--kubelet-insecure-tls]`. Its FAQ says not to use this flag in production. — <https://github.com/kubernetes-sigs/metrics-server/blob/master/test/chart-values.yaml>
- [verified] Calico on kind (Calico 3.33 docs): use a kind config with disableDefaultCNI: true and podSubnet: 192.168.0.0/16. Apply the CRDs first. On Kubernetes 1.36+ use manifests/v3_projectcalico_org.yaml; on 1.34/1.35 use v3_projectcalico_org-v1beta1.yaml. Then apply tigera-operator.yaml and custom-resources.yaml, all from raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/. The latest Calico release is v3.33.1 (2026-11-16). — <https://docs.tigera.io/calico/latest/getting-started/kubernetes/kind>
- [verified] Cilium on kind (stable docs, Cilium 1.20.5, released 2026-11-17): use a kind config with disableDefaultCNI: true. Run `docker pull quay.io/cilium/cilium:v1.20.5` and `kind load docker-image quay.io/cilium/cilium:v1.20.5`. Then `helm install cilium cilium/cilium --version 1.20.5 --namespace kube-system --set image.pullPolicy=IfNotPresent --set ipam.mode=kubernetes`. Verify with `cilium status --wait` and `cilium connectivity test`. cilium-cli latest is v0.20.3 (2026-11-12), winget id Cilium.CiliumCLI. — <https://docs.cilium.io/en/stable/installation/kind/>
- [verified] kubectl on Windows: `winget install -e --id Kubernetes.kubectl` (winget 1.37.3), `choco install kubernetes-cli` (choco 1.37.2), `scoop install kubectl` (1.37.3), or `curl.exe -LO "https://dl.k8s.io/release/v1.37.0/bin/windows/amd64/kubectl.exe"`. Version skew: kubectl works within one minor version of the cluster (a v1.37 client supports v1.36 to v1.38 control planes). — <https://kubernetes.io/docs/tasks/tools/install-kubectl-windows/>
- [verified] Helm on Windows: winget Helm.Helm is 4.3.2 and scoop main/helm is 4.3.2. Chocolatey kubernetes-helm lags at 4.1.4. Helm 4 is the current major line. — <https://github.com/ScoopInstaller/Main/blob/master/bucket/helm.json>
- [verified] killer.sh: two simulator sessions are included with every Linux Foundation CKA, CKS or CKAD exam purchase. Each session is accessible for 36 hours after activation; the time is wall-clock, not usage-based. A session can be restarted, which fully resets the environment. The simulators run Kubernetes 1.37. Activate via the Exam Simulator button in the LF Exam Preparation Checklist. Bought separately, each costs USD 39.99 for two sessions (A and B). Each simulator has 17 scenarios with solutions. — <https://killer.sh/faq>
- [verified] Killercoda: free browser-based Kubernetes playgrounds and certification scenario collections for CKA, CKAD, CKS, CKNE, CNPE, ICA and LFCS. killercoda.com/cks has free CKS scenarios by Kim Wüstkamp covering NetworkPolicies, RBAC, Pod Security Admission, AppArmor, seccomp, image policies, Falco, audit logging, kube-bench and Trivy. The 'Exam Remote Desktop' needs PLUS. killercoda.com/cka lists Kim Wüstkamp's CKA Scenario Course (needs COURSE membership) plus free community scenarios by Chad M. Crowell, Sachin H R and Alexis Carbillet. The old URL killercoda.com/killer-shell-cka now shows 'Moved'. PLUS gives 'up to 4 hours instead of just one' per scenario and up to 3 concurrent scenarios, so FREE sessions are 1 hour. — <https://killercoda.com/pricing>
- [verified] Play with Kubernetes (labs.play-with-k8s.com) is retired. The site shows the notice 'Play with Kubernetes will be unavailable starting March 1, 2026' and points users to Docker Docs. The page still returns HTTP 200, but do not recommend it. — <https://labs.play-with-k8s.com/>

### Commands

- **Windows 11: install WSL2 + Ubuntu (admin PowerShell, then reboot)**

```bash
wsl --install
# later / alternatives
wsl --list --online
wsl --install -d Ubuntu-24.04
wsl -l -v
wsl --update
```
- **Windows 11: install learner toolchain with winget (all IDs verified with `winget show` on 2026-11-28)**

```bash
winget install -e --id Docker.DockerDesktop
winget install -e --id Kubernetes.kubectl
winget install -e --id Kubernetes.kind
winget install -e --id Kubernetes.minikube
winget install -e --id Helm.Helm
winget install -e --id k3d.k3d
winget install -e --id Canonical.Multipass
winget install -e --id Hashicorp.Vagrant
winget install -e --id Oracle.VirtualBox
winget install -e --id Cilium.CiliumCLI
```
- **Windows: Chocolatey and Scoop alternatives**

```bash
choco install kind kubernetes-cli minikube k3d kubernetes-helm
scoop bucket add main
scoop install main/kind main/kubectl main/minikube main/k3d main/helm
```
- **Linux: install kind v0.33.0 binary**

```bash
[ $(uname -m) = x86_64 ] && curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.33.0/kind-linux-amd64
[ $(uname -m) = aarch64 ] && curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.33.0/kind-linux-arm64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind
```
- **macOS: install kind / minikube / k3d**

```bash
brew install kind minikube k3d kubectl helm
```
- **Linux: install kubectl matching current stable**

```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
kubectl version --client
```
- **kind: 3-node CKA-style cluster (kindnet CNI, which enforces NetworkPolicy since v0.24.0), pinned to the v0.33.0 node image digest**

```bash
cat > kind-3node.yaml <<'EOF'
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
  image: kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
  extraPortMappings:
  - containerPort: 30080
    hostPort: 30080
    listenAddress: "127.0.0.1"
    protocol: TCP
- role: worker
  image: kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
- role: worker
  image: kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
EOF
kind create cluster --name cka --config kind-3node.yaml
kubectl cluster-info --context kind-cka
kubectl get nodes -o wide
kind get clusters
kind delete cluster --name cka
```
- **kind: cluster without default CNI (to practise installing Calico)**

```bash
cat > kind-calico.yaml <<'EOF'
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
- role: worker
- role: worker
networking:
  disableDefaultCNI: true
  podSubnet: 192.168.0.0/16
EOF
kind create cluster --config kind-calico.yaml --name dev
# Kubernetes 1.36+ CRDs:
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/v3_projectcalico_org.yaml
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/tigera-operator.yaml
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/custom-resources.yaml
watch kubectl get pods -l k8s-app=calico-node -A
```
- **kind: install Cilium instead of kindnet**

```bash
# kind config with networking.disableDefaultCNI: true, then:
kind create cluster --config=kind-config.yaml
docker pull quay.io/cilium/cilium:v1.20.5
kind load docker-image quay.io/cilium/cilium:v1.20.5
helm repo add cilium https://helm.cilium.io/
helm install cilium cilium/cilium --version 1.20.5 --namespace kube-system --set image.pullPolicy=IfNotPresent --set ipam.mode=kubernetes
cilium status --wait
cilium connectivity test
```
- **metrics-server on kind: install, then add --kubelet-insecure-tls (lab only)**

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl -n kube-system patch deployment metrics-server --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
kubectl -n kube-system rollout status deployment metrics-server
kubectl top nodes
kubectl top pods -A
```
- **metrics-server on kind via Helm (chart 3.14.0; matches metrics-server's own test values)**

```bash
helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/
helm upgrade --install metrics-server metrics-server/metrics-server -n kube-system --set 'args={--kubelet-insecure-tls}'
```
- **kind: load a locally built image into cluster nodes**

```bash
kind load docker-image my-app:latest --name cka
```
- **minikube: install on Linux and start multi-node with metrics-server**

```bash
curl -LO https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube && rm minikube-linux-amd64
minikube start --nodes 2 -p multinode-demo --driver=docker
kubectl get nodes
minikube status -p multinode-demo
minikube addons enable metrics-server -p multinode-demo
minikube dashboard -p multinode-demo
```
- **minikube on Windows with Hyper-V driver (Pro/Enterprise) or Docker driver**

```bash
winget install Kubernetes.minikube
minikube start --driver=hyperv
# or
minikube start --driver=docker
```
- **Docker Desktop: switch kubectl to built-in cluster after enabling Kubernetes (Dashboard > Kubernetes > Create cluster > kind, choose version + node count)**

```bash
kubectl config use-context docker-desktop
kubectl get nodes
```
- **k3d: multi-node k3s-in-Docker cluster with port mapping and Traefik disabled**

```bash
curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v5.9.0 bash
k3d cluster create lab --servers 1 --agents 2 -p 8080:80@agent:0 --k3s-arg "--disable=traefik@server:0"
k3d kubeconfig merge lab --kubeconfig-switch-context
kubectl get nodes
```
- **k3s: single server + agent join on Linux VMs**

```bash
curl -sfL https://get.k3s.io | sh -
sudo cat /var/lib/rancher/k3s/server/node-token
# on agent:
curl -sfL https://get.k3s.io | K3S_URL=https://myserver:6443 K3S_TOKEN=<token> sh -
sudo k3s kubectl get nodes   # kubeconfig: /etc/rancher/k3s/k3s.yaml
```
- **k3s: bring-your-own CNI (Calico/Cilium) for NetworkPolicy labs**

```bash
curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="--flannel-backend=none --disable-network-policy" sh -
```
- **Multipass: install and create Ubuntu VMs for a kubeadm (CKA) lab**

```bash
# Linux
sudo snap install multipass
# Windows: .msi from https://canonical.com/multipass/download/windows (or winget install Canonical.Multipass)
multipass launch --name cp1 --cpus 2 --memory 4G --disk 20G
multipass launch --name w1 --cpus 2 --memory 2G --disk 20G
multipass list
multipass shell cp1
```

### Warnings for authors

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

## Kubernetes networking ecosystem (as of 2026-11-28): Gateway API, Gateway implementations on kind, ingress-nginx retirement and ingress2gateway, CNIs (Calico, Cilium, Flannel), CoreDNS, NodePort, kube-proxy nftables

- [verified] The latest Gateway API release is v1.7.0, published 2026-10-29. Earlier releases: v1.6.3 (2026-10-06), v1.6.2 (2026-09-03), v1.6.1 (2026-07-16), v1.6.0 (2026-06-29), v1.5.0 (2026-02-27), v1.4.0 (2025-10-06), v1.1.0 (2024-05-09), v1.0.0 (2023-10-31). — <https://github.com/kubernetes-sigs/gateway-api/releases>
- [verified] Standard-channel install: kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml. Experimental channel: the same command with experimental-install.yaml. — <https://gateway-api.sigs.k8s.io/guides/>
- [verified] The v1.7.0 standard-install.yaml (bundle-version v1.7.0, channel standard) contains these CRDs and versions. GatewayClass, Gateway and HTTPRoute: v1 is served and stored, and v1beta1 is still served. GRPCRoute: v1 only. ReferenceGrant: v1 and v1beta1 are both served, and the storage version is still v1beta1. BackendTLSPolicy: v1 is served and stored, and v1alpha3 is not served (deprecated). TLSRoute: v1 is served and stored, and v1alpha2 and v1alpha3 are not served. TCPRoute and UDPRoute: v1 is served and stored, and v1alpha2 is not served. ListenerSet: v1. The group for all of them is gateway.networking.k8s.io. — <https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml>
- [verified] GA timeline: Gateway, GatewayClass and HTTPRoute went GA (v1) in v1.0.0 (2023-10-31). GRPCRoute went GA (v1, standard channel) in v1.1.0 (2024-05-09). BackendTLSPolicy moved to Standard (GA) in v1.4.0 (2025-10-06). TLSRoute and ListenerSet graduated to Standard as v1 in v1.5.0 (2026-02-27). TCPRoute and UDPRoute graduated to GA in v1.6.0 (2026-06-29), where v1alpha2 is deprecated. — <https://github.com/kubernetes-sigs/gateway-api/releases>
- [verified] Changes in v1.7.0: HTTPRoute retries (GEP-1731) moved to Standard; BackendTLSPolicy SANs and TLS options became Standard; TLSRouteMixedMode became Standard; name uniqueness for HTTPRoute and GRPCRoute rules is now validated. New experimental features include pre-routing filters (GEP-5224), TelemetryPolicy (GEP-4768) and ClusterTrustBundle in caCertificateRefs (GEP-5075). Envoy Gateway is now listed as Conformant. — <https://github.com/kubernetes-sigs/gateway-api/releases/tag/v1.7.0>
- [verified] The v1.7.0 standard bundle also installs a ValidatingAdmissionPolicy named safe-upgrades.gateway.networking.k8s.io. By default it blocks installing experimental CRDs over standard ones, and it blocks downgrading to bundle versions v1.0 through v1.6. — <https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml>
- [verified] In a Gateway listener, allowedRoutes.namespaces defaults to {from: Same}, so only Routes in the Gateway's own namespace can attach. The allowed values of from are All, Selector and Same, and Selector requires a selector. The ListenerSet-related allowedListeners.namespaces.from field instead defaults to None and also accepts All, Selector and Same. — <https://raw.githubusercontent.com/kubernetes-sigs/gateway-api/v1.7.0/apis/v1/gateway_types.go>
- [verified] To attach to a Gateway in another namespace, an HTTPRoute sets parentRefs: [{name: shared-gateway, namespace: infra-ns}]. Both sides must agree: the Gateway listener must allow the Route's namespace, for example allowedRoutes.namespaces.from: Selector with selector.matchLabels shared-gateway-access: "true", or from: All. ReferenceGrant is used for cross-namespace backendRefs and Secret refs, not for parentRefs. — <https://gateway-api.sigs.k8s.io/guides/multiple-ns/>
- [verified] Envoy Gateway latest is v1.10.0 (2026-11-06); the v1.9.4 patch is from 2026-11-17. Install it with: helm install eg oci://docker.io/envoyproxy/gateway-helm --version v1.10.0 -n envoy-gateway-system --create-namespace. This also installs the Gateway API CRDs. Then run kubectl wait --timeout=5m -n envoy-gateway-system deployment/envoy-gateway --for=condition=Available, followed by kubectl apply -f https://github.com/envoyproxy/gateway/releases/download/v1.10.0/quickstart.yaml -n default. Without a LoadBalancer, port-forward the envoy service (8888:80) and run curl --header 'Host: www.example.com' http://localhost:8888/get. — <https://gateway.envoyproxy.io/docs/tasks/quickstart/>
- [verified] NGINX Gateway Fabric latest is v2.9.1 (2026-11-23). Install the CRDs with: kubectl kustomize "https://github.com/nginx/nginx-gateway-fabric/config/crd/gateway-api/standard?ref=v2.9.1" | kubectl apply -f -. Then: helm install ngf oci://ghcr.io/nginx/charts/nginx-gateway-fabric --create-namespace -n nginx-gateway --set nginx.service.type=NodePort. Then: kubectl wait --timeout=5m -n nginx-gateway deployment/ngf-nginx-gateway-fabric --for=condition=Available. — <https://docs.nginx.com/nginx-gateway-fabric/install/helm/>
- [verified] Istio latest is 1.32.0 (2026-11-09). Download it with: curl -L https://istio.io/downloadIstio | sh - ; cd istio-1.32.0 ; export PATH=$PWD/bin:$PATH. Install the Gateway API CRDs if they are missing: kubectl get crd gateways.gateway.networking.k8s.io &> /dev/null || { kubectl kustomize "github.com/kubernetes-sigs/gateway-api/config/crd?ref=v1.6.1" | kubectl apply -f -; }. Then install Istio: istioctl install -f @samples/bookinfo/demo-profile-no-gateways.yaml@ -y. — <https://istio.io/latest/docs/setup/additional-setup/getting-started/>
- [verified] Cilium latest stable is v1.20.5 (2026-11-17); v1.19.11 and v1.18.17 were released the same day, and v1.21.0-pre.4 is a prerelease. Cilium's Gateway API support requires kubeProxyReplacement=true and l7Proxy=true (the default). Before enabling it, install the GatewayClass, Gateway, HTTPRoute, GRPCRoute, BackendTLSPolicy, ReferenceGrant and TLSRoute CRDs; the docs pin Gateway API v1.6.3. Then run: helm upgrade cilium cilium/cilium --version 1.20.5 --namespace kube-system --reuse-values --set kubeProxyReplacement=true --set gatewayAPI.enabled=true, then restart the cilium-operator deployment and the cilium daemonset. — <https://docs.cilium.io/en/stable/network/servicemesh/gateway-api/gateway-api/>
- [verified] cloud-provider-kind latest is v0.12.0 (2026-10-02). It provides type: LoadBalancer Services for kind, and it also implements Gateway and HTTPRoute with GatewayClass cloud-provider-kind (conformance-tested). Install with go install sigs.k8s.io/cloud-provider-kind@latest or brew install cloud-provider-kind. Choose the Gateway API channel with --gateway-channel standard|experimental|disabled (default standard). It must stay running: use sudo on macOS and WSL2, and an Administrator shell on Windows. The README describes it as 'still in very alpha state'. — <https://raw.githubusercontent.com/kubernetes-sigs/cloud-provider-kind/main/README.md>
- [verified] ingress-nginx was retired. The announcement (2025-11-11) said best-effort maintenance would end in March 2026, after which there would be no releases, bugfixes or security fixes, and the repositories would become read-only. Existing deployments keep working, and the Helm charts and images remain available. The final releases were controller-v1.15.1, v1.14.5 and v1.13.9 and helm-chart-4.15.1, all on 2026-03-19. The GitHub repo kubernetes/ingress-nginx is now archived (archived: true, last push 2026-03-23). To check whether a cluster uses it: kubectl get pods --all-namespaces --selector app.kubernetes.io/name=ingress-nginx. — <https://kubernetes.io/blog/2025/11/11/ingress-nginx-retirement/>
- [verified] The Kubernetes Ingress docs say: 'The Kubernetes project recommends using Gateway instead of Ingress. The Ingress API has been frozen.' Ingress itself stays GA (networking.k8s.io/v1, stable since v1.19), and there are no plans to remove it. — <https://kubernetes.io/docs/concepts/services-networking/ingress/>
- [verified] ingress2gateway reached 1.0.0 on 2026-03-20 (blog 'Announcing Ingress2Gateway 1.0'); the latest is v1.2.0 (2026-07-07). Install with go install github.com/kubernetes-sigs/ingress2gateway@v1.0.0 (README example), brew install ingress2gateway, or a release binary. Usage: ingress2gateway print --providers=ingress-nginx [-A] [--input-file=ingress.yaml] [-n ns] [-o yaml|json|kyaml] [--emitter=standard|envoy-gateway|kgateway|nginx|agentgateway|airlock-microgateway|gce] [--allow-experimental-gw-api]. Providers: apisix, cilium, ingress-nginx, istio, gce, kong, nginx, openapi, traefik. Annotations are not copied. — <https://raw.githubusercontent.com/kubernetes-sigs/ingress2gateway/main/README.md>
- [verified] Calico latest on GitHub is v3.33.1 (2026-11-16), but the docs quickstart pins v3.33.0. Operator install: kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/tigera-operator.yaml, then kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/custom-resources.yaml, then watch kubectl get tigerastatus. The kind guide first installs CRDs: v3_projectcalico_org.yaml for Kubernetes 1.36 or later, v3_projectcalico_org-v1beta1.yaml for 1.34 and 1.35. The single-manifest alternative is manifests/calico.yaml. Use kubectl create rather than apply because the CRDs are large. — <https://docs.tigera.io/calico/latest/getting-started/kubernetes/kind>
- [verified] The kind config for Calico uses networking: {disableDefaultCNI: true, podSubnet: 192.168.0.0/16} with nodes control-plane, worker and worker. Create the cluster with kind create cluster --config values.yaml --name dev, and verify with kubectl get pods -l k8s-app=calico-node -A. — <https://docs.tigera.io/calico/latest/getting-started/kubernetes/kind>
- [verified] Cilium on kind: set networking.disableDefaultCNI: true, then run helm repo add cilium https://helm.cilium.io/, then docker pull quay.io/cilium/cilium:v1.20.5 && kind load docker-image quay.io/cilium/cilium:v1.20.5, then helm install cilium cilium/cilium --version 1.20.5 --namespace kube-system --set image.pullPolicy=IfNotPresent --set ipam.mode=kubernetes, then cilium status --wait. With the CLI on kubeadm or generic clusters: cilium install --version 1.20.5; cilium status --wait; cilium connectivity test. — <https://docs.cilium.io/en/stable/installation/kind/>
- [verified] Flannel latest is v0.28.11 (2026-11-19). The README says 'the flanneld binary does not natively enforce Network Policies'. Policy enforcement needs the Helm option netpol.enabled (which deploys kube-network-policies) or Calico/Cilium. Install with kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml. The default pod CIDR is 10.244.0.0/16; for any other CIDR, edit the manifest. — <https://raw.githubusercontent.com/flannel-io/flannel/master/README.md>
- [verified] The Kubernetes docs say network policies are implemented by the network plugin, and 'Creating a NetworkPolicy resource without a controller that implements it will have no effect.' — <https://kubernetes.io/docs/concepts/services-networking/network-policies/>
- [verified] kind's default CNI, kindnetd, has enforced NetworkPolicy out of the box via sigs.k8s.io/kube-network-policies since kind v0.24.0 (2024-08-15). kind latest is v0.33.0 (2026-08-26), with default node image kindest/node:v1.37.0. kind config networking.kubeProxyMode accepts iptables (default), nftables (Kubernetes v1.31+), ipvs or none. — <https://github.com/kubernetes-sigs/kind/releases/tag/v0.24.0>
- [verified] CoreDNS runs as the Service kube-dns in kube-system (ClusterIP, ports 53/UDP and 53/TCP). Its pods are named coredns-* and carry the label k8s-app=kube-dns; both names are kept for backward compatibility with kube-dns. Debug with kubectl get pods -n kube-system -l k8s-app=kube-dns; kubectl apply -f https://k8s.io/examples/admin/dns/dnsutils.yaml; kubectl exec -it dnsutils -- nslookup kubernetes.default. — <https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/>
- [verified] The default NodePort range is 30000-32767, set with the kube-apiserver flag --service-node-port-range. With the default range, the static band is 30000-30085 and the dynamic band is 30086-32767. — <https://kubernetes.io/docs/concepts/services-networking/service/>
- [verified] kube-proxy nftables mode (feature gate NFTablesProxyMode) was alpha in 1.29-1.30, beta (on by default) in 1.31-1.32, and GA (stable, locked) in v1.33. It is Linux-only and needs kernel 5.13 or newer. The default mode is still iptables (via --proxy-mode or mode in the config); the docs say a future version will change the default to nftables. Localhost NodePorts in nftables mode need the alpha gate KubeProxyNFTablesLocalhostNodePorts (added in 1.37) plus --nodeport-addresses primary,localhost. — <https://kubernetes.io/docs/reference/networking/virtual-ips/>
- [verified] The ipvs proxy mode has been deprecated since v1.35. It will be disabled by default from v1.40 (it can be re-enabled with the KubeProxyIPVS feature gate) and removed in v1.43. — <https://kubernetes.io/docs/reference/networking/virtual-ips/>
- [verified] The CKA curriculum v1.37 gives Services & Networking 20% of the exam, with these items: connectivity between Pods; define and enforce NetworkPolicies; ClusterIP, NodePort and LoadBalancer services and endpoints; use the Gateway API to manage Ingress traffic; know Ingress controllers and Ingress resources; understand and use CoreDNS. The other domains are Troubleshooting 30%, Cluster Architecture, Installation & Configuration 25%, Workloads & Scheduling 15% and Storage 10%. — <https://github.com/cncf/curriculum/blob/master/CKA_Curriculum_v1.37.pdf>

### Commands

- **Install Gateway API v1.7.0 standard-channel CRDs**

```bash
kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml
```
- **Install Gateway API v1.7.0 experimental-channel CRDs**

```bash
kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/experimental-install.yaml
```
- **Install Envoy Gateway (includes CRDs) and the quickstart**

```bash
helm install eg oci://docker.io/envoyproxy/gateway-helm --version v1.10.0 -n envoy-gateway-system --create-namespace && kubectl wait --timeout=5m -n envoy-gateway-system deployment/envoy-gateway --for=condition=Available && kubectl apply -f https://github.com/envoyproxy/gateway/releases/download/v1.10.0/quickstart.yaml -n default
```
- **Test Envoy Gateway on kind without a LoadBalancer**

```bash
export ENVOY_SERVICE=$(kubectl get svc -n envoy-gateway-system --selector=gateway.envoyproxy.io/owning-gateway-namespace=default,gateway.envoyproxy.io/owning-gateway-name=eg -o jsonpath='{.items[0].metadata.name}'); kubectl -n envoy-gateway-system port-forward service/${ENVOY_SERVICE} 8888:80 & curl --verbose --header "Host: www.example.com" http://localhost:8888/get
```
- **Install NGINX Gateway Fabric with NodePort (kind-friendly)**

```bash
kubectl kustomize "https://github.com/nginx/nginx-gateway-fabric/config/crd/gateway-api/standard?ref=v2.9.1" | kubectl apply -f - && helm install ngf oci://ghcr.io/nginx/charts/nginx-gateway-fabric --create-namespace -n nginx-gateway --set nginx.service.type=NodePort && kubectl wait --timeout=5m -n nginx-gateway deployment/ngf-nginx-gateway-fabric --for=condition=Available
```
- **Install Istio 1.32 with Gateway API CRDs**

```bash
curl -L https://istio.io/downloadIstio | sh - && cd istio-1.32.0 && export PATH=$PWD/bin:$PATH && (kubectl get crd gateways.gateway.networking.k8s.io &> /dev/null || { kubectl kustomize "github.com/kubernetes-sigs/gateway-api/config/crd?ref=v1.6.1" | kubectl apply -f -; }) && istioctl install -f @samples/bookinfo/demo-profile-no-gateways.yaml@ -y
```
- **Run cloud-provider-kind (LoadBalancer and Gateway for kind; GatewayClass cloud-provider-kind)**

```bash
go install sigs.k8s.io/cloud-provider-kind@latest && kubectl label node kind-control-plane node.kubernetes.io/exclude-from-external-load-balancers- && sudo cloud-provider-kind --gateway-channel standard
```
- **Check whether a cluster runs ingress-nginx**

```bash
kubectl get pods --all-namespaces --selector app.kubernetes.io/name=ingress-nginx
```
- **Convert ingress-nginx Ingresses to Gateway API**

```bash
brew install ingress2gateway   # or: go install github.com/kubernetes-sigs/ingress2gateway@v1.0.0
ingress2gateway print --providers=ingress-nginx -A --emitter=standard > gwapi.yaml
```
- **Create a kind cluster without the default CNI (for Calico)**

```bash
cat > values.yaml <<'EOF'
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
- role: worker
- role: worker
networking:
  disableDefaultCNI: true
  podSubnet: 192.168.0.0/16
EOF
kind create cluster --config values.yaml --name dev
```
- **Install Calico 3.33.0 with the operator (on Kubernetes 1.36+ the CRDs come first)**

```bash
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/v3_projectcalico_org.yaml && kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/tigera-operator.yaml && kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/custom-resources.yaml && watch kubectl get tigerastatus
```
- **Install Cilium 1.20.5 on kind with Helm**

```bash
helm repo add cilium https://helm.cilium.io/ && docker pull quay.io/cilium/cilium:v1.20.5 && kind load docker-image quay.io/cilium/cilium:v1.20.5 && helm install cilium cilium/cilium --version 1.20.5 --namespace kube-system --set image.pullPolicy=IfNotPresent --set ipam.mode=kubernetes && cilium status --wait
```
- **Install Cilium on kubeadm or generic clusters with the CLI**

```bash
cilium install --version 1.20.5 && cilium status --wait && cilium connectivity test
```
- **Enable the Cilium Gateway API controller**

```bash
helm upgrade cilium cilium/cilium --version 1.20.5 --namespace kube-system --reuse-values --set kubeProxyReplacement=true --set gatewayAPI.enabled=true && kubectl -n kube-system rollout restart deployment/cilium-operator && kubectl -n kube-system rollout restart ds/cilium
```
- **Install Flannel (does not enforce NetworkPolicy on its own)**

```bash
kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml
```
- **Debug CoreDNS**

```bash
kubectl get pods -n kube-system -l k8s-app=kube-dns && kubectl get svc -n kube-system kube-dns && kubectl apply -f https://k8s.io/examples/admin/dns/dnsutils.yaml && kubectl exec -it dnsutils -- nslookup kubernetes.default
```
- **kind cluster with kube-proxy in nftables mode**

```bash
cat > kind-nft.yaml <<'EOF'
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
networking:
  kubeProxyMode: "nftables"
EOF
kind create cluster --config kind-nft.yaml
```
- **Cross-namespace HTTPRoute parentRef (the Gateway listener must also allow it)**

```bash
# HTTPRoute in store-ns
spec:
  parentRefs:
  - name: shared-gateway
    namespace: infra-ns
# Gateway listener in infra-ns
  listeners:
  - name: http
    protocol: HTTP
    port: 80
    allowedRoutes:
      namespaces:
        from: Selector   # default is Same
        selector:
          matchLabels:
            shared-gateway-access: "true"
```

### Warnings for authors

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

## CKS-relevant security tooling (state as of 2026-11-28): kube-bench, Trivy, Falco, AppArmor, seccomp, gVisor, Kata, Kubesec/KubeLinter, SBOM tools (syft, bom, trivy), cosign, PSA, encryption at rest, audit, ImagePolicyWebhook/VAP/Kyverno/Gatekeeper, Cilium/Istio pod-to-pod encryption

- [verified] Current Kubernetes stable is v1.37.3 (dl.k8s.io/release/stable.txt). v1.37.0 was released 2026-08-26 and v1.36.0 on 2026-04-22. — <https://dl.k8s.io/release/stable.txt>
- [verified] The current CNCF CKS curriculum file is 'CKS_Curriculum v1.37.pdf', committed 2026-11-03. Domains: Cluster Setup 15%, Cluster Hardening 15%, System Hardening 10%, Minimize Microservice Vulnerabilities 20%, Supply Chain Security 20%, Monitoring/Logging/Runtime Security 20%. It names AppArmor and seccomp, pod-to-pod encryption with Cilium and Istio, SBOMs, signing and validating artifacts, and static analysis with Kubesec and KubeLinter. — <https://github.com/cncf/curriculum>
- [verified] kube-bench latest release is v0.16.0 (2026-08-05). Earlier releases: v0.15.6 (2026-06-01) and v0.15.5 (2026-05-20). The project is actively maintained. — <https://github.com/aquasecurity/kube-bench/releases>
- [verified] kube-bench as a Job: the repo root has job.yaml (batch/v1 Job, image docker.io/aquasec/kube-bench:v0.16.0, command ["kube-bench"], hostPID: true, restartPolicy: Never, read-only hostPath mounts of /var/lib/etcd, /var/lib/kubelet, /etc/kubernetes, /etc/systemd, /etc/cni/net.d, /opt/cni/bin and others). Run it with: kubectl apply -f job.yaml; kubectl get pods; kubectl logs kube-bench-<pod-name>. Managed-cluster variants: job-eks.yaml, job-eks-stig.yaml, job-gke.yaml, job-ack.yaml, job-tkgi.yaml. — <https://github.com/aquasecurity/kube-bench/blob/main/docs/running.md>
- [verified] kube-bench flags: 'kube-bench run --targets master,node,etcd,policies' (targets: master, node, controlplane, etcd, policies; with no targets they are auto-detected). '--benchmark cis-1.x' and '--version 1.x' select the benchmark, and setting both is an error. '-c/--check "1.1.1,1.2.1"' runs specific checks. '--json' and '--outputfile' control output. Configs live in /opt/kube-bench/cfg/. Docker form: docker run --pid=host -v /etc:/etc:ro -v /var:/var:ro -t docker.io/aquasec/kube-bench:latest — <https://github.com/aquasecurity/kube-bench/blob/main/docs/flags-and-commands.md>
- [verified] kube-bench v0.16.0 cfg/config.yaml maps Kubernetes versions to CIS benchmarks: 1.29-1.31 to cis-1.11 and 1.32-1.34 to cis-1.12. There is no mapping for 1.35, 1.36 or 1.37. Shipped benchmark dirs include cis-1.10, cis-1.11, cis-1.12, eks-1.8.0, gke-1.9.0, aks-1.8, rke2-cis-1.9 and k3s-cis-1.9. — <https://raw.githubusercontent.com/aquasecurity/kube-bench/v0.16.0/cfg/config.yaml>
- [verified] Trivy latest release is v0.76.2 (2026-11-05). Earlier: v0.76.0 (2026-10-14), v0.75.0 (2026-10-01), v0.74.0 (2026-08-14). The project is actively maintained. — <https://github.com/aquasecurity/trivy/releases>
- [verified] Trivy supply-chain incident, CVE-2026-33634 / GHSA-69fq-xp46-6x23 (Critical, CWE-506, published 2026-03-21). A malicious trivy v0.69.4 binary was distributed through GitHub, deb and rpm from 2026-03-19 18:22 to about 21:42 UTC. Malicious images: tags 0.69.4 and latest on GHCR, ECR Public and Docker Hub, plus 0.69.5 and 0.69.6 on Docker Hub only (2026-03-22 15:43 to 2026-03-23 about 01:40 UTC). trivy-action tags 0.0.1-0.34.2 and all setup-trivy tags v0.2.0-v0.2.6 were force-pushed to malicious commits. Known-safe versions then: trivy v0.69.2/v0.69.3, trivy-action v0.35.0, setup-trivy v0.2.6. Remediation: rotate every secret the affected pipelines could reach, look for 'tpcp-docs-' repos, and pin Actions to full commit SHAs. The original trivy-action tags were deleted and re-published with a 'v' prefix. — <https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23>
- [verified] The March 2026 Trivy compromise followed an earlier late-February 2026 incident. A misconfigured pull_request_target GitHub Actions workflow leaked a privileged token. Aqua disclosed it on 2026-03-01, but the credential rotation was not complete. Aqua's blog also says a malicious binary run outside CI may leave ~/.config/systemd/user/sysmon.py. — <https://www.aquasec.com/blog/trivy-supply-chain-attack-what-you-need-to-know>
- [likely] Third-party reporting says the February 2026 'hackerbot-claw' attack deleted the Trivy GitHub releases v0.27.0 through v0.69.1. Consistent with this, the GitHub releases API today lists no releases between v0.26.0 (2022-04-15) and v0.69.2 (2026-03-01). — <https://thehackernews.com/2026/03/trivy-security-scanner-github-actions.html>
- [verified] Trivy subcommands (docs moved to docs/guide/references/configuration/cli/): 'trivy image [flags] IMAGE_NAME' (e.g. trivy image --severity HIGH,CRITICAL --ignore-unfixed alpine:3.15; trivy image --input ruby-3.1.tar); 'trivy config [flags] DIR'; 'trivy sbom [flags] SBOM_PATH' (scanners vuln,license); 'trivy kubernetes|k8s [flags] [CONTEXT]' (e.g. trivy k8s --report summary; trivy k8s --include-namespaces kube-system --report summary; trivy k8s kind-kind --report summary). The 'cluster'/'all' positional args are gone; the positional is a kubeconfig context. Image --format values: table, json, template, sarif, cyclonedx, spdx, spdx-json, github, cosign-vuln. Image --scanners: vuln, misconfig, secret, license, crypto (default vuln,secret). Other flags: --exit-code, -s/--severity. — <https://github.com/aquasecurity/trivy/tree/main/docs/guide/references/configuration/cli>
- [verified] Built-in compliance specs for trivy k8s: k8s-nsa-1.0, k8s-cis-1.23, eks-cis-1.4, rke2-cis-1.24, k8s-pss-baseline-0.1, k8s-pss-restricted-0.1. Other k8s flags: --disable-node-collector, --skip-images, --exclude-namespaces, --include-namespaces. A KBOM is generated with 'trivy k8s --format cyclonedx --output mykbom.cdx.json'. — <https://trivy.dev/latest/docs/target/kubernetes/>
- [verified] Trivy apt install: wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null; echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | sudo tee -a /etc/apt/sources.list.d/trivy.list; sudo apt-get update; sudo apt-get install trivy — <https://github.com/aquasecurity/trivy/blob/main/docs/getting-started/installation.md>
- [verified] Falco latest is 0.45.2 (2026-10-29). Earlier: 0.45.1 (2026-10-19), 0.45.0 (2026-09-21), 0.44.0 (2026-05-26), 0.43.0 (2026-01-28). The falcosecurity/falco Helm chart is 9.2.2 (appVersion 0.45.2, 2026-10-30). — <https://github.com/falcosecurity/falco/releases>
- [verified] Falco 0.43.0 deprecated the legacy eBPF probe, the gVisor engine and gRPC output. Falco 0.44.0 removed all three as breaking changes ('chore!: drop legacy BPF probe' #3796, 'drop gVisor engine support' #3797, 'drop gRPC output and server support' #3798). The only drivers left are modern_ebpf and kmod. Default falco.yaml in 0.45.2: engine.kind: modern_ebpf. — <https://github.com/falcosecurity/falco/blob/master/CHANGELOG.md>
- [verified] Falco 0.43.0 rotated the GPG key that signs DEB/RPM packages and re-signed all packages. New key fingerprint: 478B2FBBC75F4237B731DA4365106822B35B1B1F. Old imported keys need refreshing. — <https://github.com/falcosecurity/falco/blob/master/CHANGELOG.md>
- [verified] Falco apt install on Debian/Ubuntu: curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | sudo gpg --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg; echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" | sudo tee -a /etc/apt/sources.list.d/falcosecurity.list; sudo apt-get update -y; (kmod only) sudo apt install -y dkms make linux-headers-$(uname -r); sudo apt-get install -y falco. Environment variables: FALCO_FRONTEND=noninteractive, FALCO_DRIVER_CHOICE=kmod|modern_ebpf|none, FALCOCTL_ENABLED=no (disables automatic rule updates), FALCOCTL_DRIVER_VERSION. — <https://falco.org/docs/setup/packages/>
- [verified] Falco systemd units: falco-modern-bpf.service (modern eBPF), falco-kmod.service (kernel module), falco-kmod-inject.service (injects the module, then exits), falco-custom.service (template), falcoctl-artifact-follow.service (rules auto-update), and falco.service (an alias created when one of these is enabled). falco-bpf.service is not listed, since the legacy eBPF probe was removed. Example: sudo systemctl status falco-modern-bpf; sudo journalctl -fu falco-modern-bpf. — <https://falco.org/docs/setup/packages/>
- [verified] Default rules_files in /etc/falco/falco.yaml (0.45.2): /etc/falco/falco_rules.yaml, /etc/falco/falco_rules.local.yaml, /etc/falco/rules.d. config_files: /etc/falco/config.d. Put custom rules and overrides in falco_rules.local.yaml or rules.d/; falco_rules.yaml is overwritten by updates. — <https://raw.githubusercontent.com/falcosecurity/falco/0.45.2/falco.yaml>
- [verified] Falco CLI in 0.45.2: '-V, --validate <rules_file>' validates rules files and exits (repeatable). '--dry-run' loads config and rules without processing events. '-r <rules_file>' loads a rules file or directory. '-L' lists all rules, '-l <rule>' describes one rule, '--list' lists fields, '-o key=val' overrides config, '--support' prints JSON support info, '-c <path>' selects the config file. Example: sudo falco -V /etc/falco/falco_rules.local.yaml — <https://github.com/falcosecurity/falco/blob/0.45.2/userspace/falco/app/options.cpp>
- [verified] Falco Helm: helm repo add falcosecurity https://falcosecurity.github.io/charts; helm repo update; helm install falco falcosecurity/falco --create-namespace --namespace falco [--set driver.kind=modern_ebpf|kmod]. The chart default is driver.kind: auto, and the only options are kmod and modern_ebpf. Custom rules: helm install falco -f custom-rules.yaml falcosecurity/falco — <https://github.com/falcosecurity/charts/blob/master/charts/falco/README.md>
- [verified] AppArmor is set with securityContext.appArmorProfile at pod or container level. The container value overrides the pod value. type is RuntimeDefault, Localhost or Unconfined. localhostProfile is required if and only if type is Localhost. The annotation container.apparmor.security.beta.kubernetes.io/<container> was the API before v1.30 and is deprecated. Load profiles on every node with 'sudo apparmor_parser -q <profile>' and list them with 'sudo cat /sys/kernel/security/apparmor/profiles'. Verify with 'kubectl exec <pod> -- cat /proc/1/attr/current'. A missing profile gives a kubelet error: 'apparmor profile not found'. — <https://kubernetes.io/docs/tutorials/security/apparmor/>
- [verified] AppArmor GA versioning: the v1.30 release blog lists 'AppArmor support' (KEP-24) under 'Graduated to stable'. The removed-feature-gates table, however, lists AppArmor as Beta 1.4-1.30 and Stable 1.31-1.32, and AppArmorFields as Beta 1.30 and Stable 1.31-1.32, with both gates removed in 1.32. The appArmorProfile field arrived in v1.30. — <https://kubernetes.io/docs/reference/command-line-tools-reference/feature-gates-removed/>
- [verified] seccomp has been stable since v1.19. seccompProfile.type is Unconfined, RuntimeDefault or Localhost. For Localhost, localhostProfile is a path relative to the kubelet seccomp root /var/lib/kubelet/seccomp (e.g. localhostProfile: profiles/audit.json → /var/lib/kubelet/seccomp/profiles/audit.json). A missing profile fails the container with CreateContainerError. Privileged containers always run Unconfined. Example profile actions: SCMP_ACT_LOG, SCMP_ACT_ERRNO. — <https://kubernetes.io/docs/reference/node/seccomp/>
- [verified] Using RuntimeDefault as the default seccomp profile for all workloads has been stable since v1.27. Enable it per node with the kubelet flag --seccomp-default or 'seccompDefault: true' in KubeletConfiguration (kubelet.config.k8s.io/v1beta1). — <https://kubernetes.io/docs/tutorials/security/seccomp/>
- [verified] Pod Security Admission has been stable since v1.25. Namespace labels: pod-security.kubernetes.io/<MODE>: <LEVEL> and pod-security.kubernetes.io/<MODE>-version: <VERSION>. MODE is enforce, audit or warn. LEVEL is privileged, baseline or restricted. VERSION is 'latest' or a minor version such as v1.37. Enforce applies only to Pods, while audit and warn also apply to workload resources. Cluster defaults go in AdmissionConfiguration (apiserver.config.k8s.io/v1) with plugin PodSecurity and configuration apiVersion pod-security.admission.config.k8s.io/v1, kind PodSecurityConfiguration, defaults {enforce, enforce-version, audit, audit-version, warn, warn-version} and exemptions {usernames, runtimeClasses, namespaces}. — <https://kubernetes.io/docs/concepts/security/pod-security-admission/>
- [verified] EncryptionConfiguration (apiVersion apiserver.config.k8s.io/v1, kind EncryptionConfiguration) is passed with kube-apiserver --encryption-provider-config. Official provider guidance: identity gives no encryption and is the default. aescbc is 'Not recommended due to CBC's vulnerability to padding oracle attacks'. aesgcm is 'Not recommended for use except when an automated key rotation scheme is implemented'. secretbox (XSalsa20+Poly1305) is Strong but 'may not be considered acceptable in environments that require high levels of review'. kms v1 has been deprecated since v1.28. kms v2 is rated 'Strongest', stable since v1.29, and is the recommended choice. The first provider in the list encrypts; the others can only decrypt. — <https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/>
- [verified] Encryption-at-rest how-to: generate a key with 'head -c 32 /dev/urandom | base64'. Mount /etc/kubernetes/enc into the kube-apiserver static pod and add --encryption-provider-config=/etc/kubernetes/enc/enc.yaml. Verify with 'ETCDCTL_API=3 etcdctl --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key get /registry/secrets/default/secret1 | hexdump -C', which should show the prefix k8s:enc:aescbc:v1:. Re-encrypt existing data with 'kubectl get secrets --all-namespaces -o json | kubectl replace -f -'. — <https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/>
- [verified] Audit: the policy uses apiVersion audit.k8s.io/v1, kind Policy, optional omitStages (e.g. RequestReceived) and an ordered rules list where the first match wins. Levels: None, Metadata, Request, RequestResponse. kube-apiserver flags: --audit-policy-file (no events are logged if omitted), --audit-log-path, --audit-log-maxage, --audit-log-maxbackup, --audit-log-maxsize, --audit-webhook-config-file. In a static pod, mount the policy file (hostPath type File, readOnly) and the log dir /var/log/kubernetes/audit/. — <https://kubernetes.io/docs/tasks/debug/debug-cluster/audit/>
- [verified] ImagePolicyWebhook admission plugin is disabled by default. Enable it with --enable-admission-plugins=...,ImagePolicyWebhook and --admission-control-config-file pointing to an AdmissionConfiguration (apiserver.config.k8s.io/v1) with plugin name ImagePolicyWebhook and either 'path:' or inline 'configuration: imagePolicy: {kubeConfigFile, allowTTL: 50, denyTTL: 50, retryBackoff: 500, defaultAllow: true}'. In the kubeconfig, the backend server must be https. It uses the imagepolicy.k8s.io/v1alpha1 ImageReview API, which needs --runtime-config=imagepolicy.k8s.io/v1alpha1=true. Set defaultAllow: false for fail-closed. — <https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/#imagepolicywebhook>
- [verified] ValidatingAdmissionPolicy has been stable since v1.30 with apiVersion admissionregistration.k8s.io/v1. The kinds are ValidatingAdmissionPolicy (spec.failurePolicy, matchConstraints.resourceRules, validations[].expression in CEL) and ValidatingAdmissionPolicyBinding (spec.policyName, validationActions [Deny|Warn|Audit], matchResources). Example expression: object.spec.replicas <= 5. — <https://kubernetes.io/docs/reference/access-authn-authz/validating-admission-policy/>
- [verified] Kyverno latest is v1.20.0 (2026-11-12). The current policy types are ValidatingPolicy, MutatingPolicy, GeneratingPolicy, DeletingPolicy and ImageValidatingPolicy, plus Namespaced variants, all under apiVersion policies.kyverno.io/v1. ClusterPolicy, Policy, CleanupPolicy and the legacy kyverno.io PolicyException were deprecated in v1.19 and scheduled for removal in v1.20. The v1.20.0 notes include 'remove legacy policy execution from admission binaries', '...background controller' and '...reports controller'. — <https://kyverno.io/docs/guides/migration-to-cel/>
- [verified] OPA Gatekeeper latest stable is v3.23.1 (2026-08-27); v3.24.0-rc.0 is a pre-release (2026-11-21). Install: kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml, or helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts && helm install gatekeeper/gatekeeper --name-template=gatekeeper --namespace gatekeeper-system --create-namespace. APIs: ConstraintTemplate templates.gatekeeper.sh/v1; constraints constraints.gatekeeper.sh/v1beta1. — <https://github.com/open-policy-agent/gatekeeper/releases>
- [verified] gVisor's GitHub repo moved from google/gvisor to github.com/gvisor/gvisor (301 redirect). Releases are date-tagged: latest release-20261123.1 (2026-11-26). It requires Linux 5.6+ on x86_64 or ARM64. apt install: curl -fsSL https://gvisor.dev/archive.key | sudo gpg --dearmor -o /usr/share/keyrings/gvisor-archive-keyring.gpg; echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/gvisor-archive-keyring.gpg] https://storage.googleapis.com/gvisor/releases release main" | sudo tee /etc/apt/sources.list.d/gvisor.list; sudo apt-get update && sudo apt-get install -y runsc — <https://github.com/gvisor/gvisor/blob/master/g3doc/user_guide/install.md>
- [verified] Since 2026-07, gVisor ships as a tarball (gvisor.tar.zstd from https://storage.googleapis.com/gvisor/releases/release/latest/${ARCH}) containing runsc, containerd-shim-runsc-v1 and a gvisor-bin/ sidecar directory that must stay next to runsc. The old practice of downloading just the runsc and containerd-shim-runsc-v1 binaries is legacy, and runsc's auto-download fallback was to be dropped at the end of September 2026. Manual install: wget ${URL}/gvisor.tar.zstd ${URL}/gvisor.tar.zstd.sha512; sha512sum -c gvisor.tar.zstd.sha512; sudo tar --zstd -xf gvisor.tar.zstd -C /usr/local/bin — <https://github.com/gvisor/gvisor/blob/master/g3doc/user_guide/install.md>
- [verified] gVisor with containerd needs containerd 2.0 or later (1.x is EOL per the doc). /etc/containerd/config.toml: version = 3; [plugins."io.containerd.cri.v1.runtime".containerd.runtimes.runsc] runtime_type = "io.containerd.runsc.v1". containerd 2.x still accepts version = 2 files that use the plugin ID io.containerd.grpc.v1.cri. Then run sudo systemctl restart containerd. In Kubernetes, use RuntimeClass (node.k8s.io/v1, stable since v1.20) with handler: runsc, and set pod spec.runtimeClassName. Verify inside the pod with dmesg ('Starting gVisor...'). — <https://github.com/gvisor/gvisor/blob/master/g3doc/user_guide/containerd/quick_start.md>
- [verified] Kata Containers latest is 4.4.0 (2026-11-17); the 4.x line is current. Install on Kubernetes with the kata-deploy Helm chart at oci://ghcr.io/kata-containers/kata-deploy-charts/kata-deploy (pick a version with --version X.Y.Z). It creates one RuntimeClass per enabled shim. Defaults are qemu, qemu-runtime-rs, clh, clh-runtime-rs, clh-azure*, dragonball, giving RuntimeClasses such as kata-qemu, kata-clh and kata-dragonball. kata-clh and kata-dragonball are amd64 only. Firecracker, TEE and GPU shims are opt-in via values files. — <https://github.com/kata-containers/kata-containers/blob/main/docs/helm-configuration.md>
- [verified] Kubesec latest is v2.15.0 (2026-10-08), released after a gap of almost 2 years from v2.14.2 (2024-11-22). The v2.15.0 changelog is a single 'maintenance' PR merge, and the repo's last push was 2026-10-08. The repo is not archived. The v1 API is deprecated. Usage: kubesec scan pod.yaml; docker run -i kubesec/kubesec:v2 scan /dev/stdin < pod.yaml; hosted API https://v2.kubesec.io/scan; go install github.com/controlplaneio/kubesec/v2@latest; --format json|table|template; --kubernetes-version. — <https://github.com/controlplaneio/kubesec>
- [verified] KubeLinter (also named in the CKS v1.37 curriculum) latest is v0.8.3 (2026-03-10); the repo is not archived. Install: go install golang.stackrox.io/kube-linter/cmd/kube-linter@latest or brew install kube-linter. Usage: kube-linter lint pod.yaml — <https://github.com/stackrox/kube-linter>
- [verified] Syft latest is v1.57.2 (2026-11-16) and is very active. Install: curl -sSfL https://get.anchore.io/syft | sudo sh -s -- -b /usr/local/bin. Usage: syft alpine:latest; syft <image> -o cyclonedx-json; syft <image> -o spdx-json=./spdx.json -o cyclonedx-json=./cdx.json — <https://github.com/anchore/syft>
- [verified] kubernetes-sigs/bom latest is v0.8.0 (2026-09-22). Release history: v0.7.1 2025-09-26, v0.6.0 2024-01-17. It is alive but releases slowly; repo last pushed 2026-11-27, not archived. It is incubating in the Linux Foundation ACT TAC. Install: go install sigs.k8s.io/bom/cmd/bom@latest. Generate: bom generate -n http://example.com/ --output kube-apiserver.spdx.json --image registry.k8s.io/kube-apiserver:v1.34.0 (--format json|tag-value|spdx3-json [experimental]). Inspect: bom document outline sbom.spdx.json; bom document query sbom.spdx.json 'purl:pkg:golang/github.com/*' — <https://github.com/kubernetes-sigs/bom>
- [verified] Trivy SBOM: generate with trivy image --format cyclonedx --output result.cdx <image> or --format spdx-json. Scan an existing SBOM with 'trivy sbom /path/to/report.cdx', which also accepts CycloneDX in-toto attestations (.cdx.intoto.jsonl). — <https://github.com/aquasecurity/trivy/blob/main/docs/guide/references/configuration/cli/trivy_sbom.md>
- [verified] Cosign latest is v3.1.6 (2026-11-25); the v2 line is still patched (v2.6.5 on 2026-08-06). v3.0.1 was the first published v3 release (2025-10-08, since v3.0.0 was never published due to a CI failure). v3 makes the new features default: the protobuf Sigstore bundle format, trusted-root and signing-config (service URLs fetched from TUF), and signatures stored as OCI 1.1 referring artifacts. In v3, --bundle (output file) is required when signing blobs. — <https://github.com/sigstore/cosign/blob/main/CHANGELOG.md>
- [verified] Cosign commands: cosign generate-key-pair (creates cosign.key/cosign.pub); cosign sign --key cosign.key $IMAGE; cosign verify --key cosign.pub $IMAGE. Keyless: cosign sign $IMAGE; cosign verify <image> --certificate-identity=name@example.com --certificate-oidc-issuer=https://accounts.example.com (GitHub: https://github.com/login/oauth, Google: https://accounts.google.com). Blob: cosign verify-blob <file> --bundle artifact.sigstore.json --certificate-identity=... --certificate-oidc-issuer=... KMS keys: --key awskms://..., azurekms://..., env://VAR. — <https://docs.sigstore.dev/cosign/verifying/verify/>
- [verified] Istio latest is 1.32.0 (2026-11-09); 1.31.4 and 1.30.8 are patched. PeerAuthentication apiVersion is security.istio.io/v1. Mesh-wide strict mTLS: kind PeerAuthentication, metadata {name: default, namespace: istio-system (the root namespace)}, spec.mtls.mode: STRICT, with no selector. Modes: UNSET, DISABLE, PERMISSIVE, STRICT. — <https://istio.io/latest/docs/reference/config/security/peer_authentication/>
- [verified] Cilium latest stable is v1.20.5 (2026-11-17), with v1.19.11 and v1.18.17 also maintained. WireGuard: cilium install --version 1.20.5 --set encryption.enabled=true --set encryption.type=wireguard, or the same flags via helm install cilium cilium/cilium --namespace kube-system. Node-to-node encryption (beta) adds --set encryption.nodeEncryption=true. Verify with kubectl -n kube-system exec -ti ds/cilium -- cilium-dbg status | grep Encryption (interface cilium_wg0, UDP 51871). Requires Linux 5.6+ (CONFIG_WIREGUARD). — <https://docs.cilium.io/en/stable/security/network/encryption-wireguard/>
- [likely] Cilium mutual authentication (SPIFFE/SPIRE) is still Beta in the stable docs (1.20.x). Enable it with helm --set authentication.enabled=true --set authentication.mutual.spire.enabled=true --set authentication.mutual.spire.install.enabled=true, then restart cilium-operator and ds/cilium. Policies opt in with CiliumNetworkPolicy authentication.mode: required. The mode syntax comes from the linked example page, which was not fetched. — <https://docs.cilium.io/en/stable/network/servicemesh/mutual-authentication/mutual-authentication/>

### Commands

- **Run kube-bench as a Job and read results**

```bash
kubectl apply -f https://raw.githubusercontent.com/aquasecurity/kube-bench/v0.16.0/job.yaml && kubectl wait --for=condition=complete job/kube-bench --timeout=120s && kubectl logs job/kube-bench
```
- **Run kube-bench binary for specific CIS sections / checks**

```bash
sudo kube-bench run --targets master,node,etcd,policies
sudo kube-bench --check="1.2.1,1.2.2"
sudo kube-bench --benchmark cis-1.12 --json --outputfile kb.json
```
- **Install Trivy from the official apt repo**

```bash
sudo apt-get install wget gnupg
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | sudo tee -a /etc/apt/sources.list.d/trivy.list
sudo apt-get update && sudo apt-get install trivy
```
- **Trivy image, config, SBOM and cluster scans**

```bash
trivy image --severity HIGH,CRITICAL --ignore-unfixed nginx:1.27
trivy image --format cyclonedx --output nginx.cdx.json nginx:1.27
trivy sbom nginx.cdx.json
trivy config ./manifests/
trivy k8s --report summary
trivy k8s --include-namespaces kube-system --report summary
trivy k8s --compliance=k8s-pss-restricted-0.1 --report summary
```
- **Install Falco on Ubuntu with modern eBPF, non-interactive**

```bash
curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | sudo gpg --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" | sudo tee -a /etc/apt/sources.list.d/falcosecurity.list
sudo apt-get update -y
sudo FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf FALCOCTL_ENABLED=no apt-get install -y falco
sudo systemctl status falco-modern-bpf
sudo journalctl -fu falco-modern-bpf
```
- **Validate and reload custom Falco rules**

```bash
sudo vi /etc/falco/falco_rules.local.yaml
sudo falco -V /etc/falco/falco_rules.local.yaml
sudo falco --dry-run
sudo falco -L | head
sudo systemctl restart falco-modern-bpf
```
- **Install Falco via Helm**

```bash
helm repo add falcosecurity https://falcosecurity.github.io/charts
helm repo update
helm install falco falcosecurity/falco --create-namespace --namespace falco --set driver.kind=modern_ebpf
kubectl get pods -n falco -o wide
```
- **Load and verify an AppArmor profile on a node, then check in pod**

```bash
sudo apparmor_parser -q /etc/apparmor.d/k8s-apparmor-example-deny-write
sudo cat /sys/kernel/security/apparmor/profiles | grep k8s-apparmor
cat /sys/module/apparmor/parameters/enabled
kubectl exec hello-apparmor -- cat /proc/1/attr/current
```
- **Place a Localhost seccomp profile and enable RuntimeDefault defaulting on kubelet**

```bash
sudo mkdir -p /var/lib/kubelet/seccomp/profiles && sudo cp audit.json /var/lib/kubelet/seccomp/profiles/
# pod: securityContext.seccompProfile: {type: Localhost, localhostProfile: profiles/audit.json}
# /var/lib/kubelet/config.yaml: seccompDefault: true
sudo systemctl restart kubelet
```
- **Pod Security Admission labels on a namespace**

```bash
kubectl label --overwrite ns team-a pod-security.kubernetes.io/enforce=restricted pod-security.kubernetes.io/enforce-version=latest pod-security.kubernetes.io/warn=restricted pod-security.kubernetes.io/audit=restricted
```
- **Encryption at rest: key, verify in etcd, rewrite existing secrets**

```bash
head -c 32 /dev/urandom | base64
# kube-apiserver: --encryption-provider-config=/etc/kubernetes/enc/enc.yaml (+ hostPath mount /etc/kubernetes/enc)
ETCDCTL_API=3 etcdctl --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key get /registry/secrets/default/secret1 | hexdump -C
kubectl get secrets --all-namespaces -o json | kubectl replace -f -
```
- **Enable API server auditing (static pod flags)**

```bash
- --audit-policy-file=/etc/kubernetes/audit-policy.yaml
- --audit-log-path=/var/log/kubernetes/audit/audit.log
- --audit-log-maxage=30
- --audit-log-maxbackup=10
- --audit-log-maxsize=100
```
- **Enable ImagePolicyWebhook (kube-apiserver flags)**

```bash
- --enable-admission-plugins=NodeRestriction,ImagePolicyWebhook
- --admission-control-config-file=/etc/kubernetes/admission/admission-config.yaml
# admission-config.yaml: apiVersion: apiserver.config.k8s.io/v1, kind: AdmissionConfiguration, plugins: [{name: ImagePolicyWebhook, configuration: {imagePolicy: {kubeConfigFile: /etc/kubernetes/admission/kubeconf, allowTTL: 50, denyTTL: 50, retryBackoff: 500, defaultAllow: false}}}]
```
- **Install gVisor (apt) and configure containerd 2.x runtime handler**

```bash
curl -fsSL https://gvisor.dev/archive.key | sudo gpg --dearmor -o /usr/share/keyrings/gvisor-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/gvisor-archive-keyring.gpg] https://storage.googleapis.com/gvisor/releases release main" | sudo tee /etc/apt/sources.list.d/gvisor.list > /dev/null
sudo apt-get update && sudo apt-get install -y runsc
# /etc/containerd/config.toml (version = 3):
# [plugins."io.containerd.cri.v1.runtime".containerd.runtimes.runsc]
#   runtime_type = "io.containerd.runsc.v1"
sudo systemctl restart containerd
# RuntimeClass: apiVersion: node.k8s.io/v1, kind: RuntimeClass, metadata.name: gvisor, handler: runsc
kubectl exec <pod> -- dmesg
```
- **Install Kata Containers via kata-deploy Helm chart**

```bash
helm show values --version X.Y.Z oci://ghcr.io/kata-containers/kata-deploy-charts/kata-deploy
helm install kata-deploy oci://ghcr.io/kata-containers/kata-deploy-charts/kata-deploy --version X.Y.Z --namespace kube-system
kubectl get runtimeclass
```
- **Static analysis of manifests**

```bash
kubesec scan pod.yaml
docker run -i kubesec/kubesec:v2 scan /dev/stdin < pod.yaml
kube-linter lint pod.yaml
```
- **Generate SBOMs with syft and bom**

```bash
curl -sSfL https://get.anchore.io/syft | sudo sh -s -- -b /usr/local/bin
syft nginx:1.27 -o spdx-json=./nginx.spdx.json -o cyclonedx-json=./nginx.cdx.json
go install sigs.k8s.io/bom/cmd/bom@latest
bom generate -n http://example.com/ --output kube-apiserver.spdx.json --image registry.k8s.io/kube-apiserver:v1.34.0
bom document outline kube-apiserver.spdx.json
```
- **Sign and verify an image with cosign (key-based and keyless)**

```bash
cosign generate-key-pair
cosign sign --key cosign.key registry.example.com/app@sha256:<digest>
cosign verify --key cosign.pub registry.example.com/app@sha256:<digest>
cosign verify registry.example.com/app@sha256:<digest> --certificate-identity=name@example.com --certificate-oidc-issuer=https://github.com/login/oauth
```
- **Mesh-wide strict mTLS in Istio**

```bash
kubectl apply -f - <<EOF
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
  namespace: istio-system
spec:
  mtls:
    mode: STRICT
EOF
```
- **Cilium WireGuard transparent encryption**

```bash
cilium install --version 1.20.5 --set encryption.enabled=true --set encryption.type=wireguard
kubectl -n kube-system exec -ti ds/cilium -- cilium-dbg status | grep Encryption
```
- **Install OPA Gatekeeper**

```bash
helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts
helm install gatekeeper/gatekeeper --name-template=gatekeeper --namespace gatekeeper-system --create-namespace
```

### Warnings for authors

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

## Container image facts for hands-on labs (nginx, nginx-unprivileged, busybox, distroless, golang, agnhost, netshoot, kubectl run --rm)

- [verified] Current nginx releases (nginx.org, news of 2026-11-23): stable = 1.30.8, mainline = 1.31.10. Legacy branches listed: 1.28.3, 1.26.3, 1.24.0 and older. 1.30.8/1.31.10 fix CVE-2026-132779 (ssl_early_data CPU). The 2026-11-18 releases 1.30.7/1.31.9 fixed 10 CVEs. The 2026-10-14 releases 1.30.6/1.31.7 fixed 5 more. — <https://nginx.org/>
- [verified] Official Docker image library/nginx currently publishes only 1.31.10 (mainline: tags 1.31.10, mainline, 1, 1.31, latest, trixie and their -trixie/-perl/-otel/-alpine/-alpine-slim/-alpine3.24 variants) and 1.30.8 (stable: 1.30.8, stable, 1.30 plus variants). No 1.26, 1.27, 1.28 or 1.29 tags appear in the official-images library file. — <https://raw.githubusercontent.com/docker-library/official-images/master/library/nginx>
- [verified] The tags nginx:1.27 and nginx:1.26 still exist on Docker Hub but are frozen. nginx:1.27 was last pushed 2025-06-11 and nginx:1.26 was last pushed 2025-04-08. They lack all 2026 security fixes, so labs should not pin them. Use nginx:1.30 (stable) or nginx:1.31 / nginx:mainline. — <https://hub.docker.com/v2/repositories/library/nginx/tags/1.27>
- [verified] The official nginx Debian images DO include curl. In the final apt-get install, curl is listed explicitly next to $nginxPackages and gettext-base, and it is not purged. This holds for current stable 1.30.8 and mainline 1.31.10 (FROM debian:trixie-slim). It also held for 1.27.5 and 1.26.2 (both FROM debian:bookworm-slim). So `kubectl exec <nginx-pod> -- curl -s localhost` works on nginx:1.26, nginx:1.27, nginx:stable and nginx:latest (Debian variants). — <https://raw.githubusercontent.com/nginx/docker-nginx/master/stable/debian/Dockerfile>
- [verified] nginx:*-alpine (non-slim) includes curl. Its last step is `apk add --no-cache curl ca-certificates`, and it is built FROM nginx:1.31.10-alpine-slim. nginx:*-alpine-slim does NOT include curl. On x86_64/aarch64 curl is never installed, and on other arches it is removed with .build-deps. — <https://raw.githubusercontent.com/nginx/docker-nginx/master/mainline/alpine/Dockerfile>
- [verified] Official nginx image: creates group/user nginx with GID/UID 101 (`groupadd --system --gid 101 nginx`). Also `EXPOSE 80`, `STOPSIGNAL SIGQUIT`, ENTRYPOINT ["/docker-entrypoint.sh"] and CMD ["nginx","-g","daemon off;"]. Logs are symlinked: `ln -sf /dev/stdout /var/log/nginx/access.log` (error log to /dev/stderr). The master runs as root and workers run as `user nginx;`. — <https://raw.githubusercontent.com/nginx/docker-nginx/master/stable/debian/Dockerfile>
- [likely] The official nginx package nginx.conf has `user  nginx;`, `pid        /run/nginx.pid;` and `error_log  /var/log/nginx/error.log notice;`. The pid file is in /run (it was /var/run/nginx.pid before 1.27.5). For a readOnlyRootFilesystem lab with the OFFICIAL nginx image, writable emptyDirs are needed at /var/cache/nginx (temp dirs) and /run (pid). Mounting at /run is safer than /var/run because on Debian /var/run is a symlink to /run. — <https://raw.githubusercontent.com/nginx/pkg-oss/master/debian/debian/nginx.conf>
- [verified] The nginx entrypoint script 10-listen-on-ipv6-by-default.sh tolerates a read-only root filesystem. It runs `touch /etc/nginx/conf.d/default.conf 2>/dev/null || { entrypoint_log "$ME: info: can not modify /etc/nginx/conf.d/default.conf (read-only file system?)"; exit 0; }`, so the container still starts and only logs an info line. — <https://raw.githubusercontent.com/nginx/docker-nginx/master/entrypoint/10-listen-on-ipv6-by-default.sh>
- [verified] The nginx-unprivileged Docker Hub repo MOVED from nginxinc/nginx-unprivileged to nginx/nginx-unprivileged. The README says to use the old nginxinc link only for releases before 1.31.7 (mainline) and 1.30.6 (stable). nginxinc/nginx-unprivileged tags were last updated 2026-10-19, while nginx/nginx-unprivileged was updated 2026-11-23 (1.31.10, 182 tags; 1.30-alpine also active). Other registries: ghcr.io/nginx/nginx-unprivileged, quay.io/nginx/nginx-unprivileged and public.ecr.aws (gallery.ecr.aws/nginx/nginx-unprivileged). — <https://github.com/nginx/docker-nginx-unprivileged>
- [verified] nginx-unprivileged runs as UID 101. The Dockerfile has `ARG UID=101` and `ARG GID=101`, then `USER $UID` (numeric). The image listens on 8080 (`EXPOSE 8080`, and sed changes `listen 80;` to `listen 8080;` in /etc/nginx/conf.d/default.conf). The `user nginx;` line is deleted from nginx.conf. `STOPSIGNAL SIGQUIT`. Base images are debian:trixie-slim and alpine:3.24. Versions: 1.30.8 stable, 1.31.10 mainline. — <https://raw.githubusercontent.com/nginx/docker-nginx-unprivileged/main/stable/debian/Dockerfile>
- [verified] nginx-unprivileged writes its pid file to /tmp/nginx.pid. All temp paths are moved to /tmp: client_body_temp_path /tmp/client_temp, proxy_temp_path /tmp/proxy_temp_path, fastcgi_temp_path /tmp/fastcgi_temp, uwsgi_temp_path /tmp/uwsgi_temp and scgi_temp_path /tmp/scgi_temp. The README's troubleshooting error is `mkdir() "/var/cache/nginx/client_temp" failed (30: Read-only file system)`. — <https://raw.githubusercontent.com/nginx/docker-nginx-unprivileged/main/README.md>
- [likely] CONSEQUENCE: with readOnlyRootFilesystem: true, nginx-unprivileged needs a writable /tmp (emptyDir). Mounting emptyDirs only at /var/cache/nginx and /var/run is NOT enough, because the pid file and all *_temp_path directories are under /tmp. Minimal working set: an emptyDir at /tmp. Adding /var/cache/nginx is optional but harmless. — <https://raw.githubusercontent.com/nginx/docker-nginx-unprivileged/main/mainline/debian/Dockerfile>
- [likely] Arbitrary UIDs (for example runAsUser: 10001) work with nginx-unprivileged in an OpenShift-style setup. The Dockerfile runs `chown -R $UID:0` and `chmod -R g+w` on /var/cache/nginx and /etc/nginx, so group 0 can write. Kubernetes sets the primary GID to 0 when runAsGroup is omitted. /tmp is not chowned by the Dockerfile and relies on base-image /tmp (1777) or an emptyDir. The README itself does not mention OpenShift or arbitrary UIDs; it documents rebuilding with `--build-arg UID=<UID> --build-arg GID=<GID>`. — <https://raw.githubusercontent.com/nginx/docker-nginx-unprivileged/main/stable/debian/Dockerfile>
- [verified] Kubernetes security-context docs: "If this field [runAsGroup] is omitted, the primary group ID of the containers will be root(0)." With fsGroup set, volume files get that group and processes join it as a supplementary group. readOnlyRootFilesystem "Mounts the container's root filesystem as read-only." — <https://kubernetes.io/docs/tasks/configure-pod-container/security-context/>
- [verified] nginx-unprivileged Debian images keep curl (explicit final install with gettext-base). The Alpine variant does not install curl on x86_64/aarch64; it uses wget for the signing key. — <https://raw.githubusercontent.com/nginx/docker-nginx-unprivileged/main/stable/debian/Dockerfile>
- [verified] busybox tags in the official library: 1.38.0 / 1.38 / 1 / unstable / latest (glibc default; -glibc, -musl and -uclibc variants) and 1.37.0 / 1.37 (+variants). busybox:1.36 is no longer in the library file. Its tag still exists on Hub, last pushed 2026-03-24, so it is frozen. — <https://raw.githubusercontent.com/docker-library/official-images/master/library/busybox>
- [verified] busybox.net release history: 1.38.0 on 13 May 2026 (labelled unstable), 1.37.0 on 27 September 2024 (unstable), 1.36.1 on 19 May 2023 (stable). — <https://busybox.net/>
- [verified] BusyBox provides wget, nc, nslookup, ping and telnet applets and has NO curl applet. BusyBox wget usage is `wget [-c|--continue] [-s|--spider] [-q|--quiet] [-O|--output-document file] [--header 'header: value'] [-Y|--proxy on/off] [-P DIR] [-U|--user-agent agent] url`. The lab idiom is `wget -qO- http://svc:port`. Recent BusyBox builds also support -T timeout, but the fetched (older) doc page does not list it. — <https://busybox.net/downloads/BusyBox.html>
- [verified] distroless: debian12 images are deprecated and no longer built. base/config.bzl now has BASE_DISTROS = ["debian13"]. In gcr.io/distroless/static-debian12 the latest/nonroot manifests were last uploaded 2026-08-21 and are tagged `deprecated-public-image-<digest>`. Debian 13 images went GA on 2025-12-08, and the announcement asked users to move off debian12 before the EOL in SUPPORT_POLICY.md. — <https://raw.githubusercontent.com/GoogleContainerTools/distroless/main/base/config.bzl>
- [verified] gcr.io/distroless/static-debian13 offers the tags latest, nonroot, debug and debug-nonroot for amd64, arm64, arm, s390x, ppc64le and riscv64. Its latest/nonroot were last pushed 2026-11-22. The unversioned gcr.io/distroless/static:nonroot (and :latest) now resolve to the SAME digests as static-debian13 (nonroot sha256:8ce6dd87e982..., latest sha256:4c2cd1dee442...). — <https://gcr.io/v2/distroless/static-debian13/tags/list>
- [verified] distroless static-debian13:nonroot image config: "User": "65532", "WorkingDir": "/home/nonroot", Env PATH=... and SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt. static contains ca-certificates, an /etc/passwd entry, a /tmp directory and tzdata. It has no shell (use the :debug tags for a busybox shell). — <https://gcr.io/v2/distroless/static-debian13/manifests/nonroot>
- [verified] distroless SUPPORT_POLICY: debian13 static/base/base-nossl/cc are supported until Debian 14 release day + 1 year, and java/node/python until Debian 14 release day + 3 months. — <https://raw.githubusercontent.com/GoogleContainerTools/distroless/main/SUPPORT_POLICY.md>
- [verified] golang official image: latest Go is 1.27.4, with tags 1.27.4-alpine3.24, 1.27-alpine3.24, 1-alpine3.24, alpine3.24, 1.27.4-alpine, 1.27-alpine, 1-alpine, alpine (and -alpine3.23, -trixie, -bookworm variants). The second supported line is 1.26.11 (1.26-alpine, 1.26.11-alpine3.24, ...). For a pinned multi-stage build use `FROM golang:1.27-alpine3.24`. — <https://raw.githubusercontent.com/docker-library/official-images/master/library/golang>
- [verified] agnhost: the current version is 2.67.0 (test/images/agnhost/VERSION on master). registry.k8s.io/e2e-test-images/agnhost has tags up to 2.67.0 (…2.65.0, 2.66.0, 2.66.1, 2.67.0). The agnhost README examples still reference the old 2.40 tag. — <https://raw.githubusercontent.com/kubernetes/kubernetes/master/test/images/agnhost/VERSION>
- [verified] agnhost netexec defaults are --http-port 8080, --udp-port 8081 (-1 disables) and --sctp-port -1 (SCTP only if passed). HTTP endpoints include /hostname, /clientip, /dial, /healthz and /serverport. serve-hostname defaults to port 9376. Other subcommands: connect (`/agnhost connect --timeout=<d> --protocol=tcp <host>:<port>`, errors prefixed UNKNOWN/TIMEOUT/DNS/REFUSED/OTHER), dns-server-list, dns-suffix, etc-hosts, pause, liveness (healthy 10s then unhealthy), porter and nettest. — <https://raw.githubusercontent.com/kubernetes/kubernetes/master/test/images/agnhost/netexec/netexec.go>
- [verified] nicolaka/netshoot: the latest tag is v0.17 (git tag 2026-11-23; Hub tags v0.17, latest, v0.17-debian, latest-debian pushed 2026-11-23). Earlier: v0.16 2026-07-01, v0.15 2026-01-07, v0.14 2025-06-23. It is also published as ghcr.io/nicolaka/netshoot. There are no GitHub Releases, only tags. Tools include curl, dig/nslookup/host (bind-tools), drill, tcpdump, tshark, termshark, iperf/iperf3, mtr, nmap, netcat, socat, iproute2, iptables, ipvsadm, conntrack-tools, nftables, grpcurl, httpie, openssl, strace and ctop. — <https://github.com/nicolaka/netshoot/tags>
- [verified] netshoot README Kubernetes usage: `kubectl run tmp-shell --rm -i --tty --image nicolaka/netshoot`. Host network: `kubectl run tmp-shell --rm -i --tty --overrides='{"spec": {"hostNetwork": true}}' --image nicolaka/netshoot`. Ephemeral container: `kubectl debug <pod> -it --image=nicolaka/netshoot`. Sidecar: `kubectl exec -it <pod> -c netshoot -- zsh`. — <https://github.com/nicolaka/netshoot>
- [verified] kubectl run flags. `--rm`: "If true, delete the pod after it exits. Only valid when attaching to the container, e.g. with '--attach' or with '-i/--stdin'." `--restart` default "Always" (legal values Always, OnFailure, Never). `--attach` defaults to false unless -i/--stdin is set, in which case it is true; "With '--restart=Never' the exit code of the container process is returned." `-i/--stdin` keeps stdin open and `-t/--tty` allocates a TTY. `--pod-running-timeout` default 1m0s. `--dry-run` takes none|server|client. `--expose` requires --port and creates a ClusterIP Service. `--command` puts the trailing args into `command` instead of `args`. — <https://kubernetes.io/docs/reference/kubectl/generated/kubectl_run/>
- [verified] The current Kubernetes docs version is v1.37 (pkgs.k8s.io core:/stable:/v1.37 apt repo). Its kubectl skew note: a v1.37 client works with v1.36, v1.37 and v1.38 control planes. — <https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/>

### Commands

- **Throwaway BusyBox client that tests a Service with wget (BusyBox has no curl). The pod is deleted on exit and the exit code is propagated.**

```bash
kubectl run tmp --image=busybox:1.37 --restart=Never --rm -it -- wget -qO- http://my-svc.default.svc.cluster.local:80
```
- **Throwaway BusyBox DNS check**

```bash
kubectl run dnstest --image=busybox:1.37 --restart=Never --rm -it -- nslookup kubernetes.default
```
- **Interactive network-debug shell with the full toolset (curl, dig, tcpdump)**

```bash
kubectl run tmp-shell --rm -i --tty --image nicolaka/netshoot:v0.17
```
- **Attach netshoot as an ephemeral debug container to a running pod (useful for distroless pods without a shell)**

```bash
kubectl debug <pod> -it --image=nicolaka/netshoot:v0.17
```
- **Echo/backend test server: agnhost netexec on 8080 (/hostname, /clientip)**

```bash
kubectl run backend --image=registry.k8s.io/e2e-test-images/agnhost:2.67.0 --port=8080 -- netexec --http-port=8080
```
- **TCP connectivity probe from an agnhost pod (good for NetworkPolicy labs; prints TIMEOUT/REFUSED/DNS)**

```bash
kubectl exec test-agnhost -- /agnhost connect --timeout=3s --protocol=tcp my-svc:80
```
- **curl from inside an official nginx pod (Debian or -alpine variants include curl; -alpine-slim does not)**

```bash
kubectl exec deploy/web -- curl -s http://localhost
```
- **Read-only-root nginx-unprivileged pod (CKS lab). /tmp MUST be writable because the pid and temp dirs live there.**

```bash
cat <<'EOF' | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: web-ro
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 10001
    seccompProfile:
      type: RuntimeDefault
  containers:
  - name: nginx
    image: nginx/nginx-unprivileged:1.30-alpine
    ports:
    - containerPort: 8080
    securityContext:
      allowPrivilegeEscalation: false
      readOnlyRootFilesystem: true
      capabilities:
        drop: ["ALL"]
    volumeMounts:
    - name: tmp
      mountPath: /tmp
    - name: cache
      mountPath: /var/cache/nginx
  volumes:
  - name: tmp
    emptyDir: {}
  - name: cache
    emptyDir: {}
EOF
```
- **Read-only-root OFFICIAL nginx (runs as root master, listens on 80). Needs writable /var/cache/nginx and /run.**

```bash
# volumeMounts: { name: cache, mountPath: /var/cache/nginx } and { name: run, mountPath: /run }, both emptyDir: {} ; securityContext.readOnlyRootFilesystem: true ; image: nginx:1.30
```
- **Multi-stage Go build to distroless nonroot (UID 65532)**

```bash
FROM golang:1.27-alpine3.24 AS build
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 go build -o /app .
FROM gcr.io/distroless/static-debian13:nonroot
COPY --from=build /app /app
USER 65532:65532
ENTRYPOINT ["/app"]
```
- **Check which UID an image runs as / list registry tags (verification helper for authors)**

```bash
curl -s https://registry.k8s.io/v2/e2e-test-images/agnhost/tags/list ; curl -s https://hub.docker.com/v2/repositories/library/nginx/tags/1.30
```

### Warnings for authors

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