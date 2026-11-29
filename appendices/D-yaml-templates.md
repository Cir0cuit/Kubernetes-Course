# Appendix D — YAML templates

> **Use it for:** a correct starting point when you write a manifest by hand · **Targets:** Kubernetes v1.37 (current exam
> version at the time of writing; check the LF exam page) · **Every block below is valid YAML** and uses the apiVersions
> served by v1.37 and image tags pinned in this course.

This appendix collects one commented, copy-ready template for every resource kind and configuration file the course uses.
Each template links back to the module that teaches it, so when a field puzzles you, follow the link instead of guessing.

The templates are references, not a replacement for generating YAML. From Level 2 on, the fastest correct start is still an
imperative command with `--dry-run=client -o yaml` (the `$do` variable from [module 2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md)).
Use these templates for the kinds `kubectl create` cannot generate (PersistentVolume, NetworkPolicy, HTTPRoute, audit
Policy and so on) and to check that a manifest you generated has every field you need.

## Contents

- [How to use these templates](#how-to-use-these-templates)
- [Namespaces and Pods](#namespaces-and-pods)
- [Workload controllers](#workload-controllers)
- [Services and EndpointSlices](#services-and-endpointslices)
- [Ingress and Gateway API](#ingress-and-gateway-api)
- [NetworkPolicy](#networkpolicy)
- [ConfigMaps and Secrets](#configmaps-and-secrets)
- [Storage](#storage)
- [Identity and RBAC](#identity-and-rbac)
- [Scheduling](#scheduling)
- [Scaling, budgets and guardrails](#scaling-budgets-and-guardrails)
- [Pod security](#pod-security)
- [Admission policy](#admission-policy)
- [Control-plane and node configuration files](#control-plane-and-node-configuration-files)
- [Cluster bootstrap: kubeadm and kind](#cluster-bootstrap-kubeadm-and-kind)
- [Extending Kubernetes and add-ons](#extending-kubernetes-and-add-ons)
- [Validate before you apply](#validate-before-you-apply)
- [Further reading](#further-reading)

## How to use these templates

**Conventions used in every template**

| Convention | Meaning |
|---|---|
| `namespace: demo` | A placeholder namespace. Create it first (`k create ns demo`) or change it. |
| `app: <name>` labels | The label that selectors match. Keep selector and template labels identical. |
| `# CHANGE ME` | A value that depends on your cluster (node name, IP, CIDR, hostname, key). |
| `<BASE64 OF 32 RANDOM BYTES>` | A placeholder you must replace before applying. The YAML parses, but the API server rejects it. |
| `# fragment` | Only part of a larger file (for example, the static Pod manifest of kube-apiserver). Merge it into the existing lists; do not apply it on its own. |

**Pinned images** (from the course's verified facts; never `:latest`):

| Image | Why it is used |
|---|---|
| `nginx:1.30` | Web server on port 80. Debian-based, includes `curl`. |
| `busybox:1.37` | Small shell for clients and jobs. No `curl`: use `wget -qO-` and `nc -zv`. |
| `nginx/nginx-unprivileged:1.30` | Non-root nginx: UID 101, port **8080**, needs a writable `/tmp` when the root filesystem is read-only. |
| `registry.k8s.io/e2e-test-images/agnhost:2.67.0` | Test backend (`netexec` on 8080) and connectivity checker. |
| `gcr.io/distroless/static-debian13:nonroot` | Minimal base for static binaries, UID 65532, no shell. |

**Generate first, then compare with the template**

```bash
# on your computer or the exam host (k = kubectl, do="--dry-run=client -o yaml")
k run web --image=nginx:1.30 --port=80 $do > pod.yaml
k create deployment web --image=nginx:1.30 --replicas=3 $do > deploy.yaml
k expose deployment web --port=80 --target-port=80 $do > svc.yaml
k create configmap app-config --from-literal=MODE=prod $do > cm.yaml
k create secret generic db --from-literal=password=s3cr3t $do > secret.yaml
k create job hello --image=busybox:1.37 $do -- echo hello > job.yaml
k create cronjob report --image=busybox:1.37 --schedule="0 2 * * *" $do -- date > cronjob.yaml
k create serviceaccount deployer $do > sa.yaml
k create role pod-reader --verb=get,list,watch --resource=pods $do > role.yaml
k create rolebinding pod-reader --role=pod-reader --serviceaccount=demo:deployer $do > rb.yaml
k create quota demo-quota --hard=pods=10,requests.cpu=2 $do > quota.yaml
k create pdb web --selector=app=web --min-available=2 $do > pdb.yaml
k create priorityclass high --value=100000 $do > pc.yaml
k create ingress web --rule="web.example.com/*=web:80" $do > ingress.yaml
k autoscale deployment web --min=2 --max=6 --cpu=70% $do > hpa.yaml
```

When you are unsure about a field, ask the API server instead of the internet: `k explain pod.spec.containers.securityContext`
or `k explain deployment.spec --recursive | less`.

## Namespaces and Pods

### Namespace

Taught in [1.04 — Labels, selectors and namespaces](../level-1-fundamentals/1.04-labels-selectors-namespaces.md). The Pod
Security labels are explained in [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md).

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: demo
  labels:
    team: platform                                    # your own labels, used by selectors and NetworkPolicies
    # The API server adds kubernetes.io/metadata.name: demo automatically (immutable, handy in namespaceSelectors).
    # Optional Pod Security Admission labels (module 3.08):
    pod-security.kubernetes.io/enforce: baseline      # reject Pods that break "baseline"
    pod-security.kubernetes.io/enforce-version: v1.37 # pin the rules to a minor version, or "latest"
    pod-security.kubernetes.io/warn: restricted       # warn clients about anything that breaks "restricted"
    pod-security.kubernetes.io/warn-version: v1.37
```

### Pod: the minimal form

Taught in [1.03 — Pods](../level-1-fundamentals/1.03-pods.md).

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: web
  namespace: demo
  labels:
    app: web                     # Services and NetworkPolicies find the Pod by this label
spec:
  containers:
  - name: nginx                  # unique inside the Pod; used by 'k logs web -c nginx'
    image: nginx:1.30            # always a pinned tag (or a @sha256 digest)
    ports:
    - containerPort: 80          # informational, but name it if probes or Services refer to it
      name: http
```

### Pod: the full single-container form

Probes and resources are taught in [1.10 — Health, resources and app reliability](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md);
environment variables and command/args in [1.03](../level-1-fundamentals/1.03-pods.md); ConfigMap and Secret consumption in
[1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md).

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: api
  namespace: demo
  labels:
    app: api
    tier: backend
  annotations:
    course.example.com/owner: "team-a"        # free-form metadata; selectors cannot use annotations
spec:
  restartPolicy: Always                       # Always (default) | OnFailure | Never
  terminationGracePeriodSeconds: 30           # time between SIGTERM and SIGKILL (default 30)
  containers:
  - name: api
    image: registry.k8s.io/e2e-test-images/agnhost:2.67.0
    command: ["/agnhost"]                     # replaces the image ENTRYPOINT
    args: ["netexec", "--http-port=8080"]     # replaces the image CMD
    imagePullPolicy: IfNotPresent             # default for a tagged image; Always for :latest or no tag
    ports:
    - name: http
      containerPort: 8080
    env:
    - name: MODE                              # a literal value
      value: "production"
    - name: LOG_LEVEL                         # one key from a ConfigMap
      valueFrom:
        configMapKeyRef:
          name: app-config
          key: LOG_LEVEL
          optional: true                      # start even if the key is missing
    - name: DB_PASSWORD                       # one key from a Secret
      valueFrom:
        secretKeyRef:
          name: db
          key: password
    - name: POD_IP                            # downward API: facts about the Pod itself
      valueFrom:
        fieldRef:
          fieldPath: status.podIP
    - name: MEMORY_LIMIT                      # downward API: the container's own limit
      valueFrom:
        resourceFieldRef:
          containerName: api
          resource: limits.memory
    envFrom:
    - configMapRef:
        name: app-config                      # every key becomes an env var
      prefix: CFG_                            # optional prefix for all of them
    resources:
      requests:                               # what the scheduler reserves; HPA percentages use these
        cpu: 100m
        memory: 64Mi
      limits:                                 # CPU over the limit is throttled; memory over it is OOMKilled (exit 137)
        cpu: 500m
        memory: 128Mi
    startupProbe:                             # holds back the other probes until the app has started
      httpGet:
        path: /healthz
        port: http
      failureThreshold: 30                    # 30 x 2 s = up to 60 s to start
      periodSeconds: 2
    readinessProbe:                           # failing = removed from Service endpoints, NOT restarted
      httpGet:
        path: /healthz
        port: http
      periodSeconds: 5
    livenessProbe:                            # failing = container restarted
      httpGet:
        path: /healthz
        port: http
      periodSeconds: 10
      failureThreshold: 3
    lifecycle:
      preStop:                                # runs before SIGTERM: give load balancers time to drop the Pod
        sleep:
          seconds: 5
    volumeMounts:
    - name: config
      mountPath: /etc/app                     # each ConfigMap key becomes a file here
      readOnly: true
    - name: scratch
      mountPath: /tmp
  volumes:
  - name: config
    configMap:
      name: app-config
  - name: scratch
    emptyDir:
      sizeLimit: 100Mi                        # the Pod is evicted if it writes more than this
```

> The `sleep` preStop action needs no shell inside the image. On a cluster older than v1.30 (where it became enabled by
> default), use `exec: {command: ["sh", "-c", "sleep 5"]}` instead.

### Pod: init container and native sidecar

Taught in [1.03 — Pods](../level-1-fundamentals/1.03-pods.md) and used in Solved Lab 2 of
[2.09](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md). A **native sidecar** is an init container with
`restartPolicy: Always`: it starts before the app, keeps running beside it, and stops after it (GA since v1.33).

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: app-with-sidecar
  namespace: demo
spec:
  initContainers:
  - name: wait-for-db                         # classic init container: must exit 0 before anything else starts
    image: busybox:1.37
    command: ["sh", "-c", "until nc -z db 5432; do echo waiting for db; sleep 2; done"]
  - name: log-shipper                         # native sidecar: restartPolicy Always makes it long-running
    image: busybox:1.37
    restartPolicy: Always
    command: ["sh", "-c", "tail -n+1 -F /var/log/app/app.log"]
    volumeMounts:
    - name: logs
      mountPath: /var/log/app
      readOnly: true
  containers:
  - name: app
    image: busybox:1.37
    command: ["sh", "-c", "while true; do date >> /var/log/app/app.log; sleep 5; done"]
    volumeMounts:
    - name: logs
      mountPath: /var/log/app
  volumes:
  - name: logs
    emptyDir: {}                              # shared by every container of the Pod, deleted with the Pod
```

### Static Pod

Taught in [2.01 — Cluster architecture](../level-2-cka/2.01-cluster-architecture.md). A static Pod is an ordinary Pod
manifest saved as a file in the kubelet's `staticPodPath` (`/etc/kubernetes/manifests` on kubeadm and kind nodes). The
kubelet runs it directly; the API server only shows a read-only mirror Pod named `<name>-<node>`.

```yaml
# Save as /etc/kubernetes/manifests/static-web.yaml on one node (on controlplane, or inside a kind node container).
apiVersion: v1
kind: Pod
metadata:
  name: static-web
  namespace: default
  labels:
    app: static-web
spec:
  containers:
  - name: nginx
    image: nginx:1.30
    ports:
    - containerPort: 80
  # Since v1.37 a static Pod that references a Secret or ConfigMap is rejected outright.
  # Use hostPath files instead, as the control-plane manifests do.
```

## Workload controllers

### ReplicaSet

Taught in [1.05 — Deployments and rollouts](../level-1-fundamentals/1.05-deployments-and-rollouts.md). You rarely write a
ReplicaSet yourself: a Deployment creates and replaces them for you.

```yaml
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: web-rs
  namespace: demo
spec:
  replicas: 3                    # the controller keeps exactly 3 matching Pods alive
  selector:
    matchLabels:
      app: web-rs                # must match template.metadata.labels; immutable
  template:                      # a Pod spec without apiVersion/kind
    metadata:
      labels:
        app: web-rs
    spec:
      containers:
      - name: nginx
        image: nginx:1.30
```

### Deployment

Taught in [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md) and, at admin level, in
[2.07 — Workloads, config and PDBs](../level-2-cka/2.07-workloads-config-and-pdb.md).

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: demo
  labels:
    app: web
spec:
  replicas: 3
  revisionHistoryLimit: 10       # old ReplicaSets kept for 'k rollout undo' (default 10)
  progressDeadlineSeconds: 600   # 'k rollout status' fails after this many seconds without progress
  minReadySeconds: 0             # a new Pod must stay Ready this long before it counts as available
  selector:
    matchLabels:
      app: web                   # immutable after creation
  strategy:
    type: RollingUpdate          # RollingUpdate (default) | Recreate (kill all, then start all)
    rollingUpdate:
      maxSurge: 1                # at most 1 Pod above 'replicas' during a rollout (default 25%)
      maxUnavailable: 0          # never drop below 'replicas' (default 25%); both 0 is rejected
  template:
    metadata:
      labels:
        app: web
      annotations:
        kubernetes.io/change-cause: "nginx 1.30"   # shown by 'k rollout history'
    spec:
      containers:
      - name: nginx
        image: nginx:1.30
        ports:
        - name: http
          containerPort: 80
        resources:
          requests:
            cpu: 50m
            memory: 32Mi
          limits:
            memory: 128Mi
        readinessProbe:
          httpGet:
            path: /
            port: http
          periodSeconds: 5
```

> With required pod anti-affinity (one Pod per node) and only as many nodes as replicas, the default surge cannot place
> the extra Pod and the rollout stalls. Use `maxSurge: 0` and `maxUnavailable: 1` in that case (Capstone 1, module
> [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md)).

### DaemonSet

Taught in [1.09 — Workload types](../level-1-fundamentals/1.09-workload-types.md).

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-agent
  namespace: demo
spec:
  selector:
    matchLabels:
      app: node-agent            # immutable after creation
  updateStrategy:
    type: RollingUpdate          # RollingUpdate (default) | OnDelete
    rollingUpdate:
      maxUnavailable: 1          # replace the Pod on one node at a time
  template:
    metadata:
      labels:
        app: node-agent
    spec:
      tolerations:               # also run on control-plane nodes (remove to skip them)
      - key: node-role.kubernetes.io/control-plane
        operator: Exists
        effect: NoSchedule
      containers:
      - name: agent
        image: busybox:1.37
        command: ["sh", "-c", "while true; do echo \"$NODE_NAME: $(ls /host/var/log/pods | wc -l) pod log dirs\"; sleep 30; done"]
        env:
        - name: NODE_NAME
          valueFrom:
            fieldRef:
              fieldPath: spec.nodeName
        resources:
          requests:
            cpu: 10m
            memory: 16Mi
          limits:
            memory: 32Mi
        volumeMounts:
        - name: pod-logs
          mountPath: /host/var/log/pods
          readOnly: true         # an agent only needs to read the node's logs
      volumes:
      - name: pod-logs
        hostPath:                # a node directory: powerful and risky (modules 1.08 and 3.08)
          path: /var/log/pods
          type: Directory
```

### StatefulSet with its headless Service

Taught in [1.09](../level-1-fundamentals/1.09-workload-types.md) and [2.13 — Storage](../level-2-cka/2.13-storage.md).

```yaml
apiVersion: v1
kind: Service
metadata:
  name: db
  namespace: demo
spec:
  clusterIP: None                # headless: DNS returns Pod IPs and gives each Pod a stable name
  selector:
    app: db
  ports:
  - name: http
    port: 80
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: db
  namespace: demo
spec:
  serviceName: db                # the headless Service above: Pods become db-0.db.demo.svc.cluster.local, ...
  replicas: 3
  selector:
    matchLabels:
      app: db
  podManagementPolicy: OrderedReady   # default: start 0,1,2 in order; Parallel starts all at once
  updateStrategy:
    type: RollingUpdate               # updates from the highest ordinal down
    rollingUpdate:
      partition: 0                    # only ordinals >= partition are updated (canary trick)
  persistentVolumeClaimRetentionPolicy:
    whenDeleted: Retain               # keep PVCs when the StatefulSet is deleted (default)
    whenScaled: Retain                # keep PVCs of scaled-down Pods (default)
  template:
    metadata:
      labels:
        app: db
    spec:
      terminationGracePeriodSeconds: 10
      containers:
      - name: nginx
        image: nginx:1.30
        ports:
        - name: http
          containerPort: 80
        volumeMounts:
        - name: data
          mountPath: /usr/share/nginx/html
  volumeClaimTemplates:               # one PVC per Pod: data-db-0, data-db-1, data-db-2
  - metadata:
      name: data
    spec:
      accessModes: ["ReadWriteOnce"]
      # storageClassName omitted: the default StorageClass is used ("standard" on kind)
      resources:
        requests:
          storage: 1Gi
```

### Job

Taught in [1.09](../level-1-fundamentals/1.09-workload-types.md).

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: migrate
  namespace: demo
spec:
  completions: 1                 # how many successful Pods the Job needs (default 1)
  parallelism: 1                 # how many Pods may run at the same time (default 1)
  backoffLimit: 4                # retries before the Job is marked Failed (default 6)
  activeDeadlineSeconds: 300     # hard time limit for the whole Job
  ttlSecondsAfterFinished: 3600  # delete the Job and its Pods an hour after it finishes
  podFailurePolicy:              # optional: decide per exit code / condition
    rules:
    - action: FailJob            # exit code 42 = a bug: stop retrying at once
      onExitCodes:
        containerName: migrate
        operator: In
        values: [42]
    - action: Ignore             # evictions and preemptions do not count against backoffLimit
      onPodConditions:
      - type: DisruptionTarget
  template:
    spec:
      restartPolicy: Never       # Never or OnFailure; Never is required with podFailurePolicy
      containers:
      - name: migrate
        image: busybox:1.37
        command: ["sh", "-c", "echo running migration; sleep 5; echo done"]
```

### CronJob

Taught in [1.09](../level-1-fundamentals/1.09-workload-types.md).

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: report                   # at most 52 characters
  namespace: demo
spec:
  schedule: "0 2 * * *"          # minute hour day-of-month month day-of-week (02:00 every day)
  timeZone: "Etc/UTC"            # IANA zone; without it the controller-manager's local zone is used
  concurrencyPolicy: Forbid      # Allow (default) | Forbid (skip if still running) | Replace
  startingDeadlineSeconds: 120   # skip a run that cannot start within 2 minutes of its slot
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 1
  suspend: false                 # true pauses future runs
  jobTemplate:                   # a Job spec without apiVersion/kind
    spec:
      backoffLimit: 1
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: report
            image: busybox:1.37
            command: ["sh", "-c", "date; echo building report"]
```

## Services and EndpointSlices

Taught in [1.06 — Services and DNS](../level-1-fundamentals/1.06-services-and-dns.md) and
[2.10 — Cluster networking, Services and DNS](../level-2-cka/2.10-cluster-networking-services-dns.md).

### ClusterIP, NodePort, LoadBalancer, ExternalName and headless

```yaml
apiVersion: v1
kind: Service
metadata:
  name: web
  namespace: demo
spec:
  type: ClusterIP                # the default: a virtual IP reachable only inside the cluster
  selector:
    app: web                     # Pods with this label become endpoints
  ports:
  - name: http                   # name every port when there is more than one
    protocol: TCP
    port: 80                     # the port clients use on the Service IP
    targetPort: http             # the container port (number or the port NAME from the Pod spec)
---
apiVersion: v1
kind: Service
metadata:
  name: web-nodeport
  namespace: demo
spec:
  type: NodePort                 # ClusterIP + the same port opened on every node
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
    nodePort: 30080              # 30000-32767; omit it to get a random one. The course kind config maps 30080 to your computer
---
apiVersion: v1
kind: Service
metadata:
  name: web-lb
  namespace: demo
spec:
  type: LoadBalancer             # NodePort + an external load balancer from the cloud provider
  externalTrafficPolicy: Local   # keep the client source IP; only nodes with a ready Pod get traffic
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
  # On kind, an external IP appears only while cloud-provider-kind is running (module 2.11).
  # Do not use spec.externalIPs: deprecated since v1.36 (CVE-2020-8554).
---
apiVersion: v1
kind: Service
metadata:
  name: docs
  namespace: demo
spec:
  type: ExternalName             # a DNS CNAME, no proxying and no selector
  externalName: kubernetes.io
---
apiVersion: v1
kind: Service
metadata:
  name: web-headless
  namespace: demo
spec:
  clusterIP: None                # headless: no virtual IP, DNS returns the ready Pod IPs
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
```

### Service without a selector plus a manual EndpointSlice

Use this pattern to give an external database a cluster DNS name. Inspect real endpoints with
`k get endpointslice -l kubernetes.io/service-name=<svc>` (the v1 Endpoints API is deprecated since v1.33).

```yaml
apiVersion: v1
kind: Service
metadata:
  name: legacy-db
  namespace: demo
spec:
  ports:                         # no selector: Kubernetes will not manage the endpoints
  - name: postgres
    port: 5432
    targetPort: 5432
---
apiVersion: discovery.k8s.io/v1
kind: EndpointSlice
metadata:
  name: legacy-db-1
  namespace: demo
  labels:
    kubernetes.io/service-name: legacy-db   # links the slice to the Service; required
    endpointslice.kubernetes.io/managed-by: cluster-admins   # anything except the controller's own name
addressType: IPv4
ports:
- name: postgres                 # must match the Service port name
  protocol: TCP
  port: 5432
endpoints:
- addresses:
  - "192.168.56.50"              # CHANGE ME: the external server's IP
  conditions:
    ready: true
```

## Ingress and Gateway API

Taught in [2.11 — Ingress and Gateway API](../level-2-cka/2.11-ingress-and-gateway-api.md); TLS termination in
[3.04 — Platform binaries and Ingress TLS](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md).

The community ingress-nginx controller was retired in March 2026 and its repository is archived. The **Ingress API**
itself is still GA (`networking.k8s.io/v1`) and frozen, not deprecated, so learn it controller-neutrally. The
**Gateway API** (v1.7.0, standard channel) is the forward path; the course runs it with Envoy Gateway v1.10.0.

### Ingress with TLS

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web
  namespace: demo                # Ingress, its TLS Secret and its backend Services share one namespace
  # Controller-specific annotations go here. They are NOT portable between controllers.
spec:
  ingressClassName: traefik      # CHANGE ME: a class that exists in your cluster (k get ingressclass)
  tls:
  - hosts:
    - web.example.com            # must match a rules[].host and the certificate's SAN
    secretName: web-tls          # Secret of type kubernetes.io/tls (keys tls.crt and tls.key)
  defaultBackend:                # optional: requests that match no rule
    service:
      name: web
      port:
        number: 80
  rules:
  - host: web.example.com
    http:
      paths:
      - path: /                  # Prefix "/" matches everything under this host
        pathType: Prefix         # Prefix | Exact | ImplementationSpecific
        backend:
          service:
            name: web
            port:
              number: 80         # or  name: http
      - path: /api
        pathType: Prefix         # matches /api and /api/..., not /apis
        backend:
          service:
            name: api
            port:
              number: 8080
```

### IngressClass

```yaml
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata:
  name: traefik
  annotations:
    ingressclass.kubernetes.io/is-default-class: "true"   # Ingresses without ingressClassName use this class
spec:
  controller: traefik.io/ingress-controller               # CHANGE ME: the string your controller documents
```

### GatewayClass

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: eg                       # cluster-scoped; Gateways refer to it in spec.gatewayClassName
spec:
  controllerName: gateway.envoyproxy.io/gatewayclass-controller   # must match the installed controller exactly
```

### Gateway with HTTP and HTTPS listeners

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: prod-gw
  namespace: infra
spec:
  gatewayClassName: eg
  listeners:
  - name: http                   # HTTPRoutes pick a listener with parentRefs[].sectionName
    protocol: HTTP
    port: 80
    hostname: "shop.example.com" # optional; without it the listener accepts any Host header
    allowedRoutes:
      namespaces:
        from: Same               # the DEFAULT: only Routes in namespace "infra" may attach
  - name: https
    protocol: HTTPS
    port: 443
    hostname: "shop.example.com"
    tls:
      mode: Terminate            # the Gateway decrypts TLS and forwards plain HTTP
      certificateRefs:
      - kind: Secret             # kubernetes.io/tls Secret in the Gateway's namespace
        name: shop-tls           # (a Secret in another namespace needs a ReferenceGrant there)
    allowedRoutes:
      namespaces:
        from: Selector           # All | Same | Selector
        selector:
          matchLabels:
            shared-gateway-access: "true"   # label the app namespaces that may attach
```

### HTTPRoute: path match, header match and weighted canary

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: shop
  namespace: shop                # labelled shared-gateway-access=true so the https listener accepts it
spec:
  parentRefs:
  - name: prod-gw
    namespace: infra             # cross-namespace parent: the listener's allowedRoutes must allow it
    sectionName: https           # attach to one listener only (omit to attach to all allowed listeners)
  hostnames:
  - "shop.example.com"
  rules:
  - matches:                     # rule 1: testers who send "x-canary: true" always get v2
    - path:
        type: PathPrefix
        value: /catalog
      headers:                   # inside ONE match item, path AND headers must both match
      - name: x-canary
        value: "true"
    backendRefs:
    - name: catalog-v2
      port: 80
  - matches:                     # rule 2: everyone else, split 80/20
    - path:
        type: PathPrefix         # PathPrefix | Exact | RegularExpression
        value: /catalog
    backendRefs:
    - name: catalog-v1           # a Service in the Route's namespace (kind defaults to Service)
      port: 80                   # the Service port
      weight: 80                 # weights are relative: 80 / (80 + 20)
    - name: catalog-v2
      port: 80
      weight: 20
```

### HTTPRoute: redirect HTTP to HTTPS

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: shop-http-redirect
  namespace: infra               # same namespace as the Gateway: the http listener allows only "Same"
spec:
  parentRefs:
  - name: prod-gw
    sectionName: http            # only the plain-HTTP listener
  hostnames:
  - "shop.example.com"
  rules:
  - filters:                     # no matches = every path; a redirect needs no backendRefs
    - type: RequestRedirect
      requestRedirect:
        scheme: https
        statusCode: 301          # 302 is the default
```

### ReferenceGrant

Needed when a Route points at a backend (or a Gateway at a Secret) in **another** namespace. It is created in the
**target** namespace. The course uses `v1beta1`, which every implementation serves.

```yaml
apiVersion: gateway.networking.k8s.io/v1beta1
kind: ReferenceGrant
metadata:
  name: allow-shop-routes
  namespace: inventory           # the namespace that OWNS the referenced Services
spec:
  from:                          # who may refer ...
  - group: gateway.networking.k8s.io
    kind: HTTPRoute
    namespace: shop
  to:                            # ... to what, in this namespace
  - group: ""                    # "" = core API group
    kind: Service
    # name: inventory            # optional: only this one Service
```

## NetworkPolicy

Taught in [2.12 — Network policies](../level-2-cka/2.12-network-policies.md); the metadata-blocking policy in
[3.05 — Host OS hardening](../level-3-cks/3.05-host-os-hardening.md); quarantine in
[3.14 — Runtime security with Falco](../level-3-cks/3.14-runtime-security-with-falco.md). Policies only work when the
CNI enforces them (kindnet since kind v0.24, Calico, Cilium; plain Flannel does not).

### Default deny, ingress and egress

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
  namespace: demo
spec:
  podSelector: {}                # every Pod in the namespace
  policyTypes:                   # list both: without "Egress" here, egress stays open
  - Ingress
  - Egress
  # no ingress/egress rules = nothing is allowed in either direction (DNS too)
```

### Allow DNS egress to CoreDNS

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns-egress
  namespace: demo
spec:
  podSelector: {}
  policyTypes:
  - Egress
  egress:
  - to:
    - namespaceSelector:         # ONE list item with two selectors = AND (CoreDNS Pods in kube-system)
        matchLabels:
          kubernetes.io/metadata.name: kube-system
      podSelector:
        matchLabels:
          k8s-app: kube-dns      # CoreDNS keeps the historical kube-dns label
    ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
```

### Allow one app to reach another (the AND/OR trap)

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: api-allow-frontend
  namespace: demo
spec:
  podSelector:
    matchLabels:
      app: api                   # the policy protects these Pods
  policyTypes:
  - Ingress
  ingress:
  - from:
    # AND: Pods labelled app=frontend that ALSO run in namespace "web" (one item, no dash before podSelector)
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: web
      podSelector:
        matchLabels:
          app: frontend
    # OR: a second item (its own dash) adds another allowed source: Pods labelled role=monitoring in "demo"
    - podSelector:
        matchLabels:
          role: monitoring
    ports:                       # applies to every source above
    - protocol: TCP
      port: 8080
    - protocol: TCP
      port: 9000
      endPort: 9100              # a port range 9000-9100
```

### Egress to everything except the cloud metadata endpoint

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-cloud-metadata
  namespace: demo
spec:
  podSelector: {}
  policyTypes:
  - Egress
  egress:
  - to:
    - ipBlock:                   # for cluster-EXTERNAL addresses
        cidr: 0.0.0.0/0
        except:
        - 169.254.169.254/32     # instance metadata service on most clouds
  - to:
    - namespaceSelector: {}      # all Pods in all namespaces (keeps DNS and in-cluster traffic working)
```

### Quarantine a compromised Pod

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: quarantine
  namespace: demo
spec:
  podSelector:
    matchLabels:
      quarantine: "true"         # k label pod <name> quarantine=true
  policyTypes:
  - Ingress
  - Egress                       # no rules: the labelled Pod can talk to nothing and nothing can reach it
```

## ConfigMaps and Secrets

Taught in [1.07 — ConfigMaps and Secrets](../level-1-fundamentals/1.07-configmaps-and-secrets.md). Encryption at rest
for Secrets is in [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md).

### ConfigMap

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
  namespace: demo
data:
  LOG_LEVEL: "info"              # values are always strings: quote numbers and booleans
  MAX_CONNECTIONS: "100"
  app.properties: |              # a whole file; mounted as /etc/app/app.properties
    greeting=hello
    color=blue
# immutable: true                # optional: no further changes allowed; delete and recreate to change
```

### Secret: generic, TLS and registry credentials

Remember: base64 is an encoding, not encryption. Anyone who can `get` the Secret can read it.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: db
  namespace: demo
type: Opaque                     # the default type
stringData:                      # plain text here; the API server stores it base64-encoded under data
  username: app
  password: "s3cr3t-CHANGE-ME"
# data:                          # alternative: values already base64-encoded (echo -n 's3cr3t' | base64)
#   password: czNjcjN0
---
apiVersion: v1
kind: Secret
metadata:
  name: web-tls
  namespace: demo
type: kubernetes.io/tls          # keys tls.crt and tls.key are required
stringData:                      # easier: k create secret tls web-tls --cert=tls.crt --key=tls.key
  tls.crt: |
    -----BEGIN CERTIFICATE-----
    CHANGE ME: paste the PEM certificate (and chain)
    -----END CERTIFICATE-----
  tls.key: |
    -----BEGIN PRIVATE KEY-----
    CHANGE ME: paste the PEM private key
    -----END PRIVATE KEY-----
---
apiVersion: v1
kind: Secret
metadata:
  name: regcred
  namespace: demo
type: kubernetes.io/dockerconfigjson   # referenced from spec.imagePullSecrets
stringData:                            # easier: k create secret docker-registry regcred --docker-server=... --docker-username=... --docker-password=...
  .dockerconfigjson: '{"auths":{"registry.example.com":{"username":"robot","password":"CHANGE-ME"}}}'
```

### Pod that consumes them (env, files and a pull secret)

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: config-demo
  namespace: demo
spec:
  imagePullSecrets:
  - name: regcred                # credentials for private registries
  containers:
  - name: app
    image: busybox:1.37
    command: ["sh", "-c", "env | sort; ls /etc/app /etc/secret; sleep 3600"]
    envFrom:
    - configMapRef:
        name: app-config         # every key becomes an env var
    - secretRef:
        name: db
    volumeMounts:
    - name: config
      mountPath: /etc/app        # mounted files follow ConfigMap changes (env vars do not)
      readOnly: true
    - name: secret
      mountPath: /etc/secret
      readOnly: true
  volumes:
  - name: config
    configMap:
      name: app-config
      items:                     # optional: only these keys, under these file names
      - key: app.properties
        path: app.properties
  - name: secret
    secret:
      secretName: db
      defaultMode: 0400          # file permissions (octal in YAML)
```

> A volume mounted with `subPath` never receives updates. Mount the whole directory when you need live config.

## Storage

Taught in [1.08 — Storage basics](../level-1-fundamentals/1.08-storage-basics.md) and
[2.13 — Storage](../level-2-cka/2.13-storage.md).

A PVC binds to a PV whose capacity is at least the request, whose `storageClassName` and `volumeMode` are the same,
whose `accessModes` include every mode the PVC asks for (the PV may offer more), and which matches the PVC's selector if
it has one.

### StorageClass

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: fast
  annotations:
    storageclass.kubernetes.io/is-default-class: "false"   # "true" makes it the default for PVCs without a class
provisioner: rancher.io/local-path          # CHANGE ME: your CSI driver (kind ships rancher.io/local-path)
reclaimPolicy: Delete                       # Delete (default) | Retain: what happens to the PV when the PVC is deleted
volumeBindingMode: WaitForFirstConsumer     # provision/bind only when a Pod is scheduled (needed for node-local storage)
allowVolumeExpansion: true                  # allow bigger PVC requests later (the driver must support resizing)
# parameters:                               # driver-specific settings, for example:
#   type: gp3
```

### PersistentVolume: hostPath pinned to one node

`hostPath` data lives on one node only. Without `nodeAffinity`, a second Pod can land on another node and find an empty
directory. Pick a real worker name first:

```bash
# on your computer / controlplane
k get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}'
```

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: pv-archive               # PVs are cluster-scoped: no namespace
spec:
  capacity:
    storage: 2Gi
  volumeMode: Filesystem         # Filesystem (default) | Block
  accessModes:
  - ReadWriteOnce                # RWO | ReadOnlyMany | ReadWriteMany | ReadWriteOncePod
  persistentVolumeReclaimPolicy: Retain   # keep the data after the PVC is deleted
  storageClassName: local-static # a PVC must ask for exactly this class
  hostPath:
    path: /mnt/archive
    type: DirectoryOrCreate
  nodeAffinity:                  # every Pod that uses this PV is scheduled to this node
    required:
      nodeSelectorTerms:
      - matchExpressions:
        - key: kubernetes.io/hostname
          operator: In
          values:
          - course-worker        # CHANGE ME: the node name from the command above (worker-1 on the VMs)
```

### PersistentVolume: local disk (the documented pattern for node-local storage)

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: local-wffc
provisioner: kubernetes.io/no-provisioner   # static PVs only
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Retain
---
apiVersion: v1
kind: PersistentVolume
metadata:
  name: local-ssd-worker2
spec:
  capacity:
    storage: 5Gi
  accessModes:
  - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: local-wffc
  local:
    path: /mnt/disks/ssd1        # must already exist on the node; local volumes never create it
  nodeAffinity:                  # REQUIRED for local volumes
    required:
      nodeSelectorTerms:
      - matchExpressions:
        - key: kubernetes.io/hostname
          operator: In
          values:
          - course-worker2       # CHANGE ME
```

### PersistentVolumeClaim and a Pod that mounts it

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: archive
  namespace: demo
spec:
  storageClassName: local-static # must equal the PV's class (omit the field to use the default StorageClass)
  accessModes:
  - ReadWriteOnce                # the PV must offer at least these modes
  volumeMode: Filesystem
  resources:
    requests:
      storage: 1Gi               # the PV must be at least this big; the PVC then gets the whole PV
  # volumeName: pv-archive       # optional: bind to one specific PV
---
apiVersion: v1
kind: Pod
metadata:
  name: writer
  namespace: demo
spec:
  containers:
  - name: app
    image: busybox:1.37
    command: ["sh", "-c", "echo CKA-PERSISTENCE-OK > /data/record.txt; sleep 3600"]
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: archive         # PVC in the same namespace as the Pod
```

## Identity and RBAC

Taught in [2.03 — Authentication and RBAC](../level-2-cka/2.03-authentication-rbac.md) and minimized for security in
[3.03 — ServiceAccounts and RBAC minimization](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md).

### ServiceAccount

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: deployer
  namespace: demo
automountServiceAccountToken: false   # Pods using this SA get no API token unless the Pod sets it to true
```

### Role and RoleBinding (namespaced permissions)

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deploy-mgr
  namespace: demo
rules:
- apiGroups: ["apps"]                 # "" = core group (pods, services, secrets ...); "apps" = deployments ...
  resources: ["deployments"]          # plural, lower-case
  verbs: ["get", "list", "watch", "create", "update", "patch"]
- apiGroups: [""]
  resources: ["pods", "pods/log"]     # a subresource must be listed on its own
  verbs: ["get", "list"]
- apiGroups: [""]
  resources: ["configmaps"]
  resourceNames: ["app-config"]       # only this object (cannot restrict "create"; list/watch need a name field selector)
  verbs: ["get", "update"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: deployer-deploy-mgr
  namespace: demo                     # the permissions apply in this namespace only
roleRef:                              # immutable: delete and recreate the binding to change it
  apiGroup: rbac.authorization.k8s.io
  kind: Role                          # Role, or a ClusterRole to reuse it inside this namespace only
  name: deploy-mgr
subjects:
- kind: ServiceAccount                # ServiceAccount subjects take no apiGroup
  name: deployer
  namespace: demo
- kind: User                          # the CN of a client certificate, or an OIDC username
  apiGroup: rbac.authorization.k8s.io
  name: jane
- kind: Group                         # the O of a client certificate, or an OIDC group
  apiGroup: rbac.authorization.k8s.io
  name: dev-team
```

### ClusterRole and ClusterRoleBinding (cluster-wide permissions)

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: node-reader                   # cluster-scoped: no namespace
rules:
- apiGroups: [""]
  resources: ["nodes"]                # cluster-scoped resources need a ClusterRole
  verbs: ["get", "list", "watch"]
- nonResourceURLs: ["/healthz", "/version"]   # non-resource URLs only work in a ClusterRole
  verbs: ["get"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: node-reader-ops
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole                   # a ClusterRoleBinding can only reference a ClusterRole
  name: node-reader
subjects:
- kind: ServiceAccount
  name: deployer
  namespace: demo                     # required for ServiceAccounts in a ClusterRoleBinding
```

> Never grant `*` verbs or resources, or the `escalate`, `bind` and `impersonate` verbs, unless you mean to hand out
> cluster-admin. Check the result with `k auth can-i --list --as=system:serviceaccount:demo:deployer -n demo`.

### Aggregated ClusterRole

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: ops-monitoring
aggregationRule:                      # the controller copies the rules of every matching ClusterRole here
  clusterRoleSelectors:
  - matchLabels:
      course.example.com/aggregate-to-ops-monitoring: "true"
# no "rules:" field: the control plane owns and overwrites it
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: ops-monitoring-workloads
  labels:
    course.example.com/aggregate-to-ops-monitoring: "true"
    rbac.authorization.k8s.io/aggregate-to-view: "true"   # also extend the built-in "view" role
rules:
- apiGroups: [""]
  resources: ["pods", "services"]
  verbs: ["get", "list", "watch"]
```

### Pod with a projected, audience-bound token

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: token-demo
  namespace: demo
spec:
  serviceAccountName: deployer
  automountServiceAccountToken: false # no default API token; the Pod field wins over the SA field
  containers:
  - name: app
    image: busybox:1.37
    command: ["sh", "-c", "sleep 3600"]
    volumeMounts:
    - name: vault-token
      mountPath: /var/run/secrets/tokens
      readOnly: true
  volumes:
  - name: vault-token
    projected:
      sources:
      - serviceAccountToken:
          path: vault-token           # file name in the mount
          audience: vault             # the "aud" claim; the Kubernetes API rejects this token
          expirationSeconds: 7200     # minimum 600; the kubelet refreshes it before it expires
```

### Long-lived ServiceAccount token Secret (legacy, avoid)

Only for a system that cannot request short-lived tokens (`k create token <sa>` does that). The token never expires.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: deployer-token
  namespace: demo
  annotations:
    kubernetes.io/service-account.name: deployer   # the ServiceAccount must already exist
type: kubernetes.io/service-account-token          # the control plane fills in token, ca.crt and namespace
```

### CertificateSigningRequest (a user certificate)

```yaml
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: jane                          # any name; the username comes from the CN inside the request
spec:
  request: CHANGE-ME                  # base64 of the whole PEM CSR on one line: base64 -w0 < jane.csr
  signerName: kubernetes.io/kube-apiserver-client   # the built-in signer for API client certificates
  expirationSeconds: 86400            # 1 day (minimum 600)
  usages:
  - client auth                       # required for this signer
```

Approve it with `k certificate approve jane`, then read `.status.certificate`.

## Scheduling

Taught in [2.08 — Scheduling](../level-2-cka/2.08-scheduling.md). All of these fields go into a Pod spec, or into
`spec.template.spec` of a Deployment as below.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: demo
spec:
  replicas: 3
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      # schedulerName: my-scheduler        # use a second scheduler instead of default-scheduler
      # nodeName: worker-1                 # bypass the scheduler completely (no filtering, no scoring)
      priorityClassName: shop-critical     # see PriorityClass below
      nodeSelector:                        # simplest form: the node must carry ALL these labels
        kubernetes.io/os: linux
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:   # hard rule
            nodeSelectorTerms:             # terms are ORed; expressions inside one term are ANDed
            - matchExpressions:
              - key: disktype
                operator: In               # In | NotIn | Exists | DoesNotExist | Gt | Lt
                values: ["ssd"]
          preferredDuringSchedulingIgnoredDuringExecution:  # soft rule, adds score
          - weight: 50                     # 1-100
            preference:
              matchExpressions:
              - key: topology.kubernetes.io/zone
                operator: In
                values: ["zone-a"]
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:   # at most one checkout Pod per node
          - labelSelector:
              matchLabels:
                app: checkout
            topologyKey: kubernetes.io/hostname   # "same node" = same value of this node label
        podAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:  # prefer nodes that already run a cache Pod
          - weight: 100
            podAffinityTerm:
              labelSelector:
                matchLabels:
                  app: cache
              topologyKey: kubernetes.io/hostname
      tolerations:
      - key: dedicated                     # matches the taint dedicated=shop:NoSchedule
        operator: Equal                    # Equal (needs value) | Exists (any value)
        value: shop
        effect: NoSchedule                 # NoSchedule | PreferNoSchedule | NoExecute
      - key: node.kubernetes.io/unreachable
        operator: Exists
        effect: NoExecute
        tolerationSeconds: 60              # stay 60 s on an unreachable node, then be evicted
      topologySpreadConstraints:
      - maxSkew: 1                         # Pod counts per zone may differ by at most 1
        topologyKey: topology.kubernetes.io/zone
        whenUnsatisfiable: ScheduleAnyway  # DoNotSchedule (hard) | ScheduleAnyway (soft)
        labelSelector:
          matchLabels:
            app: checkout
      containers:
      - name: app
        image: nginx:1.30
        resources:
          requests:                        # the scheduler only places a Pod where requests fit
            cpu: 100m
            memory: 64Mi
          limits:
            memory: 128Mi
```

> This template combines every mechanism for reference. With the required node affinity and anti-affinity above, you
> need three schedulable nodes labelled `disktype=ssd`; remove what your task does not ask for.

### KubeSchedulerConfiguration (a second scheduler)

```yaml
apiVersion: kubescheduler.config.k8s.io/v1
kind: KubeSchedulerConfiguration
profiles:
- schedulerName: my-scheduler       # Pods opt in with spec.schedulerName: my-scheduler
leaderElection:
  leaderElect: false                # one replica, so no leader election needed
```

## Scaling, budgets and guardrails

### HorizontalPodAutoscaler

Taught in [2.09 — Autoscaling and Solved Lab 2](../level-2-cka/2.09-autoscaling-and-solved-lab-2.md). Needs
metrics-server and CPU/memory **requests** on the target Pods.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: web
  namespace: demo
spec:
  scaleTargetRef:                     # the object whose scale subresource the HPA changes
    apiVersion: apps/v1
    kind: Deployment
    name: web
  minReplicas: 2
  maxReplicas: 6
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization             # percent of the summed CPU REQUESTS
        averageUtilization: 65
  - type: Resource
    resource:
      name: memory
      target:
        type: AverageValue            # an absolute value per Pod
        averageValue: 100Mi
  behavior:                           # optional tuning
    scaleUp:
      stabilizationWindowSeconds: 0   # react at once (default)
      policies:
      - type: Pods
        value: 2                      # add at most 2 Pods ...
        periodSeconds: 30             # ... per 30 seconds
    scaleDown:
      stabilizationWindowSeconds: 120 # wait for 2 minutes of lower load (default 300)
      policies:
      - type: Percent
        value: 50
        periodSeconds: 60
```

### PodDisruptionBudget

Taught in [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md) and with `drain` in
[2.07](../level-2-cka/2.07-workloads-config-and-pdb.md).

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: web
  namespace: demo
spec:
  minAvailable: 2                     # OR maxUnavailable: 1 (set only one of the two; numbers or "50%")
  selector:
    matchLabels:
      app: web                        # the Pods this budget protects
  unhealthyPodEvictionPolicy: AlwaysAllow   # let drain evict Pods that are not Ready anyway
```

> A PDB only limits **voluntary** evictions (drain, the Eviction API). With `minAvailable` equal to the replica count,
> `k drain` waits forever.

### LimitRange and ResourceQuota

Taught in [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md) and
[2.07](../level-2-cka/2.07-workloads-config-and-pdb.md).

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: demo-limits
  namespace: demo
spec:
  limits:
  - type: Container
    defaultRequest:                   # injected when a container sets no request
      cpu: 100m
      memory: 64Mi
    default:                          # injected when a container sets no limit
      cpu: 200m
      memory: 128Mi
    min:
      cpu: 50m
      memory: 32Mi
    max:
      cpu: "1"
      memory: 512Mi
  - type: PersistentVolumeClaim
    max:
      storage: 10Gi                   # no single PVC bigger than 10Gi
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: demo-quota
  namespace: demo
spec:
  hard:
    pods: "10"
    requests.cpu: "2"                 # sum over all Pods; Pods without requests are then REJECTED
    requests.memory: 2Gi              # (a LimitRange with defaults avoids that)
    limits.cpu: "4"
    limits.memory: 4Gi
    requests.storage: 20Gi            # sum of all PVC requests
    persistentvolumeclaims: "5"
    services.nodeports: "0"           # no NodePort Services in this namespace
    count/deployments.apps: "5"       # object count for any resource: count/<resource>.<group>
```

### PriorityClass

Taught in [2.07](../level-2-cka/2.07-workloads-config-and-pdb.md).

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: shop-critical                 # cluster-scoped
value: 1000000                        # higher wins; user classes up to 1000000000
globalDefault: false                  # true = used by Pods without priorityClassName (only one class may be default)
preemptionPolicy: PreemptLowerPriority   # default; "Never" = jump the queue but never evict anyone
description: "Customer-facing services that must run."
```

## Pod security

Taught in [3.08 — Pod Security Standards and securityContext](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md),
[3.06 — AppArmor and seccomp](../level-3-cks/3.06-apparmor-and-seccomp.md) and
[3.07 — Sandboxed runtimes](../level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md).

### Hardened Deployment that passes the "restricted" profile

`nginx/nginx-unprivileged` runs as UID 101 and listens on **8080**. With a read-only root filesystem it needs a
writable `/tmp`, because its pid file and temp directories live there.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: secure-web
  namespace: demo                     # e.g. labelled pod-security.kubernetes.io/enforce: restricted
spec:
  replicas: 2
  selector:
    matchLabels:
      app: secure-web
  template:
    metadata:
      labels:
        app: secure-web
    spec:
      automountServiceAccountToken: false   # no API token unless the app calls the API
      securityContext:                # ---- Pod level: applies to every container ----
        runAsNonRoot: true            # restricted: required (here or on every container)
        runAsUser: 101                # the image's own UID; must not be 0
        runAsGroup: 101
        fsGroup: 101                  # group owner of writable volumes
        seccompProfile:
          type: RuntimeDefault        # restricted: RuntimeDefault or Localhost
        # appArmorProfile:            # add on nodes with AppArmor enabled (e.g. Ubuntu VMs); Docker Desktop/WSL2
        #   type: RuntimeDefault      # kernels have no AppArmor. Replaces the deprecated container.apparmor... annotation
      containers:
      - name: web
        image: nginx/nginx-unprivileged:1.30
        ports:
        - name: http
          containerPort: 8080         # the image's nginx config listens on 8080 (not 80)
        securityContext:              # ---- container level ----
          allowPrivilegeEscalation: false   # restricted: required
          privileged: false
          readOnlyRootFilesystem: true      # not required by restricted, but makes the container immutable
          capabilities:
            drop: ["ALL"]             # restricted: required; only NET_BIND_SERVICE may be added back
        resources:
          requests:
            cpu: 50m
            memory: 32Mi
          limits:
            memory: 128Mi
        readinessProbe:
          httpGet:
            path: /
            port: http
        livenessProbe:
          httpGet:
            path: /
            port: http
        volumeMounts:
        - name: tmp
          mountPath: /tmp             # pid file and *_temp_path directories of nginx-unprivileged
      volumes:
      - name: tmp
        emptyDir:
          sizeLimit: 64Mi
---
apiVersion: v1
kind: Service
metadata:
  name: secure-web
  namespace: demo
spec:
  selector:
    app: secure-web
  ports:
  - port: 80                          # clients still use port 80 ...
    targetPort: 8080                  # ... the container listens on 8080
```

### Custom seccomp and AppArmor profiles

The profiles must exist on every node that can run the Pod: seccomp JSON under `/var/lib/kubelet/seccomp/`, AppArmor
profiles loaded with `apparmor_parser`.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: confined
  namespace: demo
spec:
  securityContext:
    appArmorProfile:
      type: Localhost                 # RuntimeDefault | Localhost | Unconfined
      localhostProfile: deny-write-profile   # the profile NAME as loaded in the kernel (aa-status)
  containers:
  - name: app
    image: busybox:1.37
    command: ["sh", "-c", "sleep 3600"]
    securityContext:
      seccompProfile:
        type: Localhost               # RuntimeDefault | Localhost | Unconfined
        localhostProfile: profiles/deny-mkdir.json   # RELATIVE to /var/lib/kubelet/seccomp
      capabilities:
        drop: ["ALL"]
        # add: ["NET_ADMIN"]          # add back only what the process really needs
```

### RuntimeClass and a sandboxed Pod

```yaml
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata:
  name: gvisor                        # cluster-scoped; Pods refer to it with runtimeClassName
handler: runsc                        # must match a runtime name in /etc/containerd/config.toml
scheduling:
  nodeSelector:
    sandbox: gvisor                   # merged into each Pod: only nodes with runsc installed
---
apiVersion: v1
kind: Pod
metadata:
  name: untrusted
  namespace: demo
spec:
  runtimeClassName: gvisor            # check inside the Pod with: dmesg (prints "Starting gVisor...")
  containers:
  - name: app
    image: nginx:1.30
```

## Admission policy

Taught in [3.13 — Admission control and policy](../level-3-cks/3.13-admission-control-and-policy.md), with a
ValidatingAdmissionPolicy example for RBAC in [3.03](../level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md) and
a registry allow-list in [3.12](../level-3-cks/3.12-image-scanning-sbom-and-signing.md).

### ValidatingAdmissionPolicy and its binding

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata:
  name: image-tag.course.io
spec:
  failurePolicy: Fail                 # if a CEL expression errors, reject (fail closed)
  matchConstraints:
    resourceRules:
    - apiGroups:   [""]
      apiVersions: ["v1"]
      operations:  ["CREATE", "UPDATE"]
      resources:   ["pods"]
  variables:
  - name: images                      # every container and init container image of the Pod
    expression: >-
      object.spec.containers.map(c, c.image) +
      (has(object.spec.initContainers) ? object.spec.initContainers.map(c, c.image) : [])
  validations:
  - expression: >-
      variables.images.all(i,
        i.contains('@sha256:') ||
        (i.matches(':[^/:]+$') && !i.endsWith(':latest')))
    messageExpression: >-
      'every image needs an explicit tag other than :latest, or a @sha256 digest. Got: '
      + variables.images.join(', ')
    reason: Forbidden
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata:
  name: image-tag-binding.course.io
spec:
  policyName: image-tag.course.io     # must match the policy name exactly; without a binding nothing happens
  validationActions: [Deny]           # Deny | Warn | Audit (start with [Warn, Audit] for a safe rollout)
  matchResources:
    namespaceSelector:
      matchLabels:
        admission.course.io/policy: enforced
```

### MutatingAdmissionPolicy and its binding (GA since v1.36)

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: MutatingAdmissionPolicy
metadata:
  name: pull-always.course.io
spec:
  failurePolicy: Fail
  reinvocationPolicy: Never
  matchConstraints:
    resourceRules:
    - apiGroups:   [""]
      apiVersions: ["v1"]
      operations:  ["CREATE"]
      resources:   ["pods"]
  mutations:
  - patchType: ApplyConfiguration     # server-side-apply style merge; containers are merged by name
    applyConfiguration:
      expression: >-
        Object{
          spec: Object.spec{
            containers: object.spec.containers.map(c,
              Object.spec.containers{ name: c.name, imagePullPolicy: "Always" })
          }
        }
---
apiVersion: admissionregistration.k8s.io/v1
kind: MutatingAdmissionPolicyBinding
metadata:
  name: pull-always-binding.course.io
spec:
  policyName: pull-always.course.io
  matchResources:
    namespaceSelector:
      matchLabels:
        admission.course.io/policy: enforced
```

### Kyverno ValidatingPolicy (Kyverno 1.20+)

Kyverno 1.20 removed the legacy `kyverno.io/v1` ClusterPolicy engine; write the CEL-based policy types instead.

```yaml
apiVersion: policies.kyverno.io/v1
kind: ValidatingPolicy
metadata:
  name: disallow-latest-tag
spec:
  validationActions: [Deny]           # Deny | Audit | Warn
  matchConstraints:
    resourceRules:
    - apiGroups:   [""]
      apiVersions: ["v1"]
      operations:  ["CREATE", "UPDATE"]
      resources:   ["pods"]
    namespaceSelector:
      matchLabels:
        admission.course.io/policy: enforced
  validations:
  - expression: "object.spec.containers.all(c, !c.image.endsWith(':latest'))"
    message: "Kyverno: the :latest tag is not allowed"
```

### OPA Gatekeeper ConstraintTemplate and constraint

```yaml
apiVersion: templates.gatekeeper.sh/v1
kind: ConstraintTemplate
metadata:
  name: k8sallowedrepos
spec:
  crd:
    spec:
      names:
        kind: K8sAllowedRepos         # the new constraint kind this template creates
      validation:
        openAPIV3Schema:
          type: object
          properties:
            repos:
              type: array
              items:
                type: string
  targets:
  - target: admission.k8s.gatekeeper.sh
    rego: |
      package k8sallowedrepos

      violation[{"msg": msg}] {
        container := input.review.object.spec.containers[_]
        not strings.any_prefix_match(container.image, input.parameters.repos)
        msg := sprintf("container <%v> uses a repo outside %v", [container.name, input.parameters.repos])
      }
---
apiVersion: constraints.gatekeeper.sh/v1beta1
kind: K8sAllowedRepos
metadata:
  name: shop-allowed-repos
spec:
  enforcementAction: deny             # deny | dryrun | warn
  match:
    kinds:
    - apiGroups: [""]
      kinds: ["Pod"]
    namespaces: ["shop"]
  parameters:
    repos:
    - "docker.io/library/"
    - "registry.k8s.io/"
```

## Control-plane and node configuration files

These are not objects you `kubectl apply`. They are files on the control-plane node that kube-apiserver or the kubelet
reads at start-up. Every file needs three things before the API server can use it: the file on the node, a flag in
`/etc/kubernetes/manifests/kube-apiserver.yaml`, and a `hostPath` volume plus `volumeMount` so the container can see it.
Back up the manifest to `/tmp/` first, never inside `/etc/kubernetes/manifests/`.

### EncryptionConfiguration

Taught in [3.09 — Secrets encryption at rest](../level-3-cks/3.09-secrets-encryption-at-rest.md). Save as
`/etc/kubernetes/enc/enc.yaml` (mode 600, owner root) and start kube-apiserver with
`--encryption-provider-config=/etc/kubernetes/enc/enc.yaml`. Generate a key with `head -c 32 /dev/urandom | base64`.

The first provider encrypts every new write; all listed providers can read. The Kubernetes docs mark `aescbc` and
`aesgcm` as "not recommended" (CBC padding-oracle risk; GCM only with automatic key rotation). `aescbc` is still what
exam tasks and the official how-to use, so know its syntax. `secretbox` is the better local-key choice, and **KMS v2**
is the recommended production provider.

```yaml
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
- resources:
  - secrets                           # plural resource names; add configmaps or "*.*" (quoted) if needed
  providers:
  - secretbox:                        # FIRST provider = used for every new write
      keys:
      - name: key2                    # FIRST key encrypts; every key can decrypt (key rotation)
        secret: <BASE64 OF 32 RANDOM BYTES>
  - aescbc:                           # still able to READ Secrets written with the older aescbc key
      keys:
      - name: key1
        secret: <BASE64 OF 32 RANDOM BYTES>
  - identity: {}                      # reads Secrets stored before encryption was on; remove after re-encrypting
```

Re-encrypt every existing Secret after a change: `k get secrets -A -o json | k replace -f -`.

KMS v2 variant (needs a KMS plugin listening on a UNIX socket that is mounted into the API server Pod):

```yaml
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
- resources:
  - secrets
  providers:
  - kms:
      apiVersion: v2                  # required; KMS v1 is deprecated
      name: my-kms                    # appears in the ciphertext prefix k8s:enc:kms:v2:my-kms:
      endpoint: unix:///var/run/kmsplugin/socket.sock
      timeout: 3s
  - identity: {}
```

### kube-apiserver static Pod fragment (encryption and audit)

```yaml
# fragment of /etc/kubernetes/manifests/kube-apiserver.yaml - merge into the EXISTING lists
apiVersion: v1
kind: Pod
metadata:
  name: kube-apiserver
  namespace: kube-system
spec:
  containers:
  - name: kube-apiserver
    command:
    - kube-apiserver
    # ... keep every existing flag ...
    - --encryption-provider-config=/etc/kubernetes/enc/enc.yaml   # path INSIDE the container
    - --audit-policy-file=/etc/kubernetes/audit/policy.yaml       # without it no audit events are written
    - --audit-log-path=/var/log/kubernetes/audit/audit.log        # enables the log backend
    - --audit-log-maxage=30                                       # days to keep rotated files
    - --audit-log-maxbackup=10                                    # number of rotated files to keep
    - --audit-log-maxsize=100                                     # MB before rotation
    volumeMounts:
    # ... keep every existing mount ...
    - name: enc
      mountPath: /etc/kubernetes/enc
      readOnly: true
    - name: audit-policy
      mountPath: /etc/kubernetes/audit/policy.yaml
      readOnly: true
    - name: audit-log
      mountPath: /var/log/kubernetes/audit
      readOnly: false                 # the API server writes here
  volumes:
  # ... keep every existing volume ...
  - name: enc
    hostPath:
      path: /etc/kubernetes/enc
      type: DirectoryOrCreate
  - name: audit-policy
    hostPath:
      path: /etc/kubernetes/audit/policy.yaml
      type: File                      # the file must already exist on the node
  - name: audit-log
    hostPath:
      path: /var/log/kubernetes/audit
      type: DirectoryOrCreate
```

> On a kubeadm cluster, also record the flags and mounts in the `kubeadm-config` ConfigMap (`apiServer.extraArgs` and
> `apiServer.extraVolumes`), or the next `kubeadm upgrade` regenerates the manifest without them.

### Audit Policy

Taught in [3.15 — Audit logging](../level-3-cks/3.15-audit-logging.md). Rules are checked top to bottom and the **first
match wins**, so put specific rules before general ones.

```yaml
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages:
- "RequestReceived"                   # log once when a request completes, not also when it arrives
rules:
# 1. Drop high-volume noise first.
- level: None
  users: ["system:kube-proxy"]
  verbs: ["watch"]
- level: None
  nonResourceURLs: ["/healthz*", "/livez*", "/readyz*", "/version"]
# 2. Secrets (and token-bearing objects): metadata only, never the body, anywhere in the cluster.
- level: Metadata
  resources:
  - group: ""                         # "" = core API group
    resources: ["secrets", "serviceaccounts/token"]
  - group: "authentication.k8s.io"
    resources: ["tokenreviews"]
# 3. Changes to Pods and ConfigMaps in prod: full request and response bodies.
- level: RequestResponse
  namespaces: ["prod"]
  verbs: ["create", "update", "patch", "delete", "deletecollection"]
  resources:
  - group: ""
    resources: ["pods", "configmaps"] # "pods" does not include subresources such as pods/exec
# 4. Who opened a shell or attached to a container: request level.
- level: Request
  resources:
  - group: ""
    resources: ["pods/exec", "pods/attach", "pods/portforward"]
# 5. Catch-all.
- level: Metadata
```

### AdmissionConfiguration: Pod Security defaults and ImagePolicyWebhook

Taught in [3.08](../level-3-cks/3.08-pod-security-standards-and-securitycontext.md) and
[3.13](../level-3-cks/3.13-admission-control-and-policy.md). kube-apiserver takes **one**
`--admission-control-config-file`, so every plugin's configuration goes into the same file. ImagePolicyWebhook must
also be added to `--enable-admission-plugins`; PodSecurity is enabled by default.

```yaml
# /etc/kubernetes/admission/admission-config.yaml
apiVersion: apiserver.config.k8s.io/v1
kind: AdmissionConfiguration
plugins:
- name: PodSecurity
  configuration:
    apiVersion: pod-security.admission.config.k8s.io/v1
    kind: PodSecurityConfiguration
    defaults:                         # used where a namespace has no pod-security.kubernetes.io/* label
      enforce: "baseline"
      enforce-version: "latest"
      audit: "restricted"
      audit-version: "latest"
      warn: "restricted"
      warn-version: "latest"
    exemptions:
      usernames: []
      runtimeClasses: []
      namespaces: ["kube-system"]
- name: ImagePolicyWebhook
  configuration:
    imagePolicy:
      kubeConfigFile: /etc/kubernetes/admission/webhook-kubeconfig.yaml   # path inside the container
      allowTTL: 50                    # seconds to cache an "allowed" answer
      denyTTL: 50                     # seconds to cache a "denied" answer
      retryBackoff: 500               # milliseconds between retries
      defaultAllow: false             # backend down or erroring = DENY (fail closed)
```

### Webhook kubeconfig (for ImagePolicyWebhook or an audit webhook)

```yaml
# /etc/kubernetes/admission/webhook-kubeconfig.yaml
apiVersion: v1
kind: Config
clusters:
- name: image-checker
  cluster:
    certificate-authority: /etc/kubernetes/admission/webhook-ca.crt   # CA that signed the backend's certificate
    server: https://image-checker.example.com:8443/image_policy       # must be https
contexts:
- name: image-checker
  context:
    cluster: image-checker
    user: api-server
current-context: image-checker
users:
- name: api-server                    # how kube-apiserver authenticates to the backend
  user:
    client-certificate: /etc/kubernetes/admission/apiserver-client.crt
    client-key: /etc/kubernetes/admission/apiserver-client.key
```

### AuthenticationConfiguration (restrict anonymous access)

Taught in [3.02 — Control-plane and kubelet hardening](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md).
Pass it with `--authentication-config=`; do not also set `--anonymous-auth`, or the API server refuses to start.

```yaml
apiVersion: apiserver.config.k8s.io/v1   # v1 needs Kubernetes v1.34+ (v1beta1 on v1.32-v1.33)
kind: AuthenticationConfiguration
anonymous:
  enabled: true                       # anonymous requests are allowed ONLY on these exact paths
  conditions:
  - path: /livez
  - path: /readyz
  - path: /healthz
```

### KubeletConfiguration (hardened fields)

Taught in [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md); seccomp default in
[3.06](../level-3-cks/3.06-apparmor-and-seccomp.md). Edit the existing keys of `/var/lib/kubelet/config.yaml` on each
node, then `sudo systemctl restart kubelet`. Command-line flags override this file.

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
authentication:
  anonymous:
    enabled: false                    # 401 for requests without credentials
  webhook:
    enabled: true                     # bearer tokens checked with the API server (TokenReview)
  x509:
    clientCAFile: /etc/kubernetes/pki/ca.crt
authorization:
  mode: Webhook                       # every request checked with SubjectAccessReview (never AlwaysAllow)
readOnlyPort: 0                       # no unauthenticated port 10255
rotateCertificates: true
protectKernelDefaults: true           # fail instead of changing kernel sysctls; set the sysctls the kubelet expects first (3.02)
seccompDefault: true                  # RuntimeDefault seccomp for every Pod without a profile
# Do not set cgroupDriver: containerd 2.x reports it over CRI (the field is deprecated since v1.34).
```

## Cluster bootstrap: kubeadm and kind

### kubeadm init configuration

Taught in [2.02 — Building a cluster with kubeadm](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md); hardening via
`kubeadm-config` in [3.02](../level-3-cks/3.02-control-plane-and-kubelet-hardening.md). Check it with
`sudo kubeadm config validate --config kubeadm-init.yaml`, then run `sudo kubeadm init --config kubeadm-init.yaml` on
controlplane. In `kubeadm.k8s.io/v1beta4`, every `extraArgs` is a **list** of `name`/`value` pairs (v1beta3 used a map).

```yaml
apiVersion: kubeadm.k8s.io/v1beta4
kind: InitConfiguration
localAPIEndpoint:
  advertiseAddress: "192.168.56.10"   # CHANGE ME: controlplane IP
  bindPort: 6443
nodeRegistration:
  name: controlplane
  criSocket: unix:///var/run/containerd/containerd.sock
  kubeletExtraArgs:
  - name: node-ip
    value: "192.168.56.10"            # CHANGE ME: same IP (matters on multi-NIC VMs)
---
apiVersion: kubeadm.k8s.io/v1beta4
kind: ClusterConfiguration
kubernetesVersion: v1.37.3            # CHANGE ME: match 'kubeadm version -o short'
clusterName: kubernetes
# controlPlaneEndpoint: "k8s-api:6443"  # a DNS name or LB address; required to add control planes later
networking:
  podSubnet: 10.244.0.0/16            # --pod-network-cidr; your CNI's pool must lie inside it
  serviceSubnet: 10.96.0.0/12
  dnsDomain: cluster.local
apiServer:
  certSANs:
  - controlplane
  extraArgs:
  - name: profiling
    value: "false"
  - name: encryption-provider-config
    value: /etc/kubernetes/enc/enc.yaml
  extraVolumes:
  - name: enc
    hostPath: /etc/kubernetes/enc
    mountPath: /etc/kubernetes/enc
    readOnly: true
    pathType: DirectoryOrCreate
controllerManager:
  extraArgs:
  - name: profiling
    value: "false"
scheduler:
  extraArgs:
  - name: profiling
    value: "false"
etcd:
  local:
    dataDir: /var/lib/etcd
---
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
failSwapOn: true                      # refuse to start with swap on (the default)
---
apiVersion: kubeproxy.config.k8s.io/v1alpha1
kind: KubeProxyConfiguration
mode: iptables                        # iptables (default) | nftables (GA since v1.33); ipvs is deprecated
```

> The encryption lines assume `/etc/kubernetes/enc/enc.yaml` already exists on controlplane. Leave them out for a first
> install.

### kubeadm join configuration (worker)

```yaml
apiVersion: kubeadm.k8s.io/v1beta4
kind: JoinConfiguration
discovery:
  bootstrapToken:
    apiServerEndpoint: "192.168.56.10:6443"   # CHANGE ME
    token: "abcdef.0123456789abcdef"          # CHANGE ME: from 'kubeadm token create --print-join-command'
    caCertHashes:
    - "sha256:CHANGE-ME"                      # CHANGE ME: hash of the cluster CA public key
nodeRegistration:
  name: worker-1                              # CHANGE ME
  kubeletExtraArgs:
  - name: node-ip
    value: "192.168.56.11"                    # CHANGE ME
```

### kind cluster: the course cluster

Taught in [0.05 — Lab setup](../level-0-foundations/0.05-lab-setup.md); the full file is
[labs/kind/course-cluster.yaml](../labs/kind/course-cluster.yaml). kind v0.33.0 requires the node image to be pinned by
digest.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
name: course                          # context becomes kind-course
nodes:
- role: control-plane
  image: kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
  extraPortMappings:                  # NodePort 30080 reachable as http://127.0.0.1:30080 on your computer
  - containerPort: 30080
    hostPort: 30080
    listenAddress: "127.0.0.1"
    protocol: TCP
- role: worker
  image: kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
- role: worker
  image: kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
```

### kind cluster: networking variants

Taught in [2.10](../level-2-cka/2.10-cluster-networking-services-dns.md) (installing a CNI yourself) and
[3.10 — Pod-to-pod mTLS and service mesh](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md) (Cilium).
Run only one kind cluster at a time on your computer.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
name: netlab
nodes:
- role: control-plane
  image: kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
- role: worker
  image: kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
networking:
  disableDefaultCNI: true             # no kindnet: nodes stay NotReady until you install Calico or Cilium
  podSubnet: 192.168.0.0/16           # Calico's default pool
  serviceSubnet: 10.96.0.0/16
  kubeProxyMode: nftables             # iptables (default) | nftables | none (for Cilium kube-proxy replacement)
```

## Extending Kubernetes and add-ons

### CustomResourceDefinition and a custom resource

Taught in [2.06 — Helm, Kustomize and CRDs](../level-2-cka/2.06-helm-kustomize-and-crds.md).

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: backupschedules.ops.example.com   # MUST be <plural>.<group>
spec:
  group: ops.example.com
  scope: Namespaced                       # Namespaced | Cluster
  names:
    plural: backupschedules
    singular: backupschedule
    kind: BackupSchedule
    shortNames: ["bks"]
  versions:
  - name: v1
    served: true
    storage: true                         # exactly one version is stored in etcd
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: ["schedule", "target"]
            properties:
              schedule:
                type: string
              target:
                type: string
                enum: ["etcd", "pvc", "namespace"]
              retentionDays:
                type: integer
                minimum: 1
                default: 14
    subresources:
      status: {}
    additionalPrinterColumns:
    - name: Target
      type: string
      jsonPath: .spec.target
---
apiVersion: ops.example.com/v1
kind: BackupSchedule
metadata:
  name: nightly-etcd
  namespace: demo
spec:
  schedule: "0 2 * * *"
  target: etcd
  retentionDays: 14
```

### Kustomization

Taught in [2.06](../level-2-cka/2.06-helm-kustomize-and-crds.md). Preview with `k kustomize <dir>`, apply with
`k apply -k <dir>`.

```yaml
# overlays/prod/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base                          # a directory that has its own kustomization.yaml
namespace: prod
namePrefix: prod-
labels:
- pairs:
    env: prod
  includeSelectors: false             # do not touch selectors (they are immutable on Deployments)
  includeTemplates: true              # but do label the Pod templates
images:
- name: nginx                         # change the image tag without a patch
  newTag: "1.30"
replicas:
- name: web                           # the BASE name, before namePrefix
  count: 3
configMapGenerator:
- name: web-config
  literals:
  - GREETING=hello from production    # the generated name gets a content hash suffix
patches:
- path: resources-patch.yaml          # strategic merge patch; target found from its kind and name
- target:
    kind: Deployment
    name: web
  patch: |-
    - op: add
      path: /spec/revisionHistoryLimit
      value: 5
```

### cert-manager Issuer and Certificate

Taught in [3.04](../level-3-cks/3.04-platform-binaries-and-ingress-tls.md). Requires cert-manager to be installed.

```yaml
apiVersion: cert-manager.io/v1
kind: Issuer
metadata:
  name: lab-ca
  namespace: demo                     # namespaced; a ClusterIssuer serves every namespace
spec:
  ca:
    secretName: lab-ca                # kubernetes.io/tls Secret holding the CA certificate and key
---
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: web
  namespace: demo
spec:
  secretName: web-tls                 # cert-manager creates and renews this Secret
  dnsNames:
  - web.example.com
  duration: 2160h                     # 90 days
  renewBefore: 360h                   # renew 15 days before expiry
  issuerRef:
    name: lab-ca
    kind: Issuer                      # Issuer | ClusterIssuer
```

### Istio PeerAuthentication (strict mTLS)

Taught in [3.10](../level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md).

```yaml
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
  namespace: istio-system             # the root namespace = mesh-wide; use an app namespace for one namespace
spec:
  mtls:
    mode: STRICT                      # UNSET | DISABLE | PERMISSIVE | STRICT
```

### Falco rule

Taught in [3.14 — Runtime security with Falco](../level-3-cks/3.14-runtime-security-with-falco.md). Save in
`/etc/falco/falco_rules.local.yaml` or a file under `/etc/falco/rules.d/`, then validate with
`sudo falco -V /etc/falco/falco_rules.yaml -V /etc/falco/falco_rules.local.yaml`.

```yaml
- list: shell_binaries_course         # a reusable list
  items: [bash, sh, zsh, dash]

- macro: in_course_container          # a reusable condition fragment
  condition: (container.id != host)

- rule: Container Read Shadow File
  desc: Detect any container process reading /etc/shadow
  condition: >
    open_read and container and fd.name = /etc/shadow
  output: >
    ALERT_SHADOW,%evt.time,%user.uid,%container.id,%container.name,%proc.name,%fd.name
  priority: CRITICAL                  # EMERGENCY ... DEBUG
  tags: [course, filesystem]

- rule: Shell Spawned In Container
  desc: A shell started inside a container
  condition: >
    spawned_process and in_course_container and proc.name in (shell_binaries_course)
  output: >
    Shell in container (user=%user.name container=%container.name pod=%k8s.pod.name ns=%k8s.ns.name cmd=%proc.cmdline)
  priority: WARNING
```

## Validate before you apply

Run these checks on any template you adapt. The first two need no cluster; the others ask the API server without
changing anything.

```bash
# on your computer: is it valid YAML at all? (prints nothing on success)
python3 -c 'import sys, yaml; list(yaml.safe_load_all(open(sys.argv[1])))' my.yaml

# on your computer: render a kustomization without applying it
k kustomize overlays/prod

# against a cluster: full server-side validation, admission included, nothing is stored
k apply --dry-run=server -f my.yaml

# against a cluster: what would change?
k diff -f my.yaml

# which fields exist, and which apiVersion does this cluster serve?
k explain networkpolicy.spec.egress
k api-resources | grep -i gateway
```

For the node-level files: `sudo kubeadm config validate --config kubeadm-init.yaml`, and after editing a static Pod
manifest, watch the component come back with `sudo crictl ps | grep kube-apiserver` and `sudo journalctl -u kubelet -f`.

## Further reading

- Kubernetes API reference (every kind and field): <https://kubernetes.io/docs/reference/kubernetes-api/>
- Workload resources: <https://kubernetes.io/docs/concepts/workloads/>
- Services, load balancing and networking: <https://kubernetes.io/docs/concepts/services-networking/>
- Gateway API reference: <https://gateway-api.sigs.k8s.io/reference/spec/>
- Storage: <https://kubernetes.io/docs/concepts/storage/>
- RBAC: <https://kubernetes.io/docs/reference/access-authn-authz/rbac/>
- Pod Security Standards: <https://kubernetes.io/docs/concepts/security/pod-security-standards/>
- Validating Admission Policy: <https://kubernetes.io/docs/reference/access-authn-authz/validating-admission-policy/>
- Encrypting data at rest: <https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/>
- Auditing: <https://kubernetes.io/docs/tasks/debug/debug-cluster/audit/>
- kubeadm configuration (v1beta4): <https://kubernetes.io/docs/reference/config-api/kubeadm-config.v1beta4/>
- Kubelet configuration (v1beta1): <https://kubernetes.io/docs/reference/config-api/kubelet-config.v1beta1/>
- kind configuration: <https://kind.sigs.k8s.io/docs/user/configuration/>

Next: [Appendix E — Errata and updates](E-errata-and-updates.md) · Back to the [course home](../README.md)
