# Kubernetes: Zero to CKA & CKS

A complete, hands-on Kubernetes course that takes you from "I have never used a container" to passing the
**Certified Kubernetes Administrator (CKA)** exam, then the **Certified Kubernetes Security Specialist (CKS)**
exam, and to being useful from day one as a junior platform or DevOps engineer.

> **Targets:** Kubernetes v1.37 (latest patch v1.37.3) · CKA and CKS curricula v1.37 · tool versions as of
> 2026-11-28. v1.38 is due on 2026-12-16; see [Versions this course targets](#versions-this-course-targets).
> **Start here:** [0.00 — Welcome: How This Course Works](00-start-here/00-welcome.md)
> **Prefer a PDF?** The whole course is also an ebook, as one file or five volumes: see
> [Markdown or PDF](#markdown-or-pdf).

## Contents

- [Who this course is for](#who-this-course-is-for)
- [What you will be able to do](#what-you-will-be-able-to-do)
- [Your first step](#your-first-step)
- [Markdown or PDF](#markdown-or-pdf)
- [Learning paths](#learning-paths)
- [How the course is organized](#how-the-course-is-organized)
- [Table of contents](#table-of-contents)
  - [Start here](#start-here)
  - [Level 0 — Foundations](#level-0--foundations)
  - [Level 1 — Kubernetes Fundamentals](#level-1--kubernetes-fundamentals)
  - [Level 2 — Kubernetes Administration (CKA)](#level-2--kubernetes-administration-cka)
  - [Level 3 — Kubernetes Security (CKS)](#level-3--kubernetes-security-cks)
  - [Level 4 — Exam strategy and beyond](#level-4--exam-strategy-and-beyond)
  - [Appendices](#appendices)
  - [Labs](#labs)
- [Lab environments](#lab-environments)
- [Versions this course targets](#versions-this-course-targets)
- [The exams and their domain weights](#the-exams-and-their-domain-weights)
- [How this course relates to the source guide](#how-this-course-relates-to-the-source-guide)
- [How to study](#how-to-study)
- [Repository layout](#repository-layout)
- [License](#license)

## Who this course is for

The course is written for one main reader: someone who has finished an IT-focused secondary school or a
similar program. You know what an operating system, an IP address, a port and a terminal are. You may have
used Linux a little and written some code. You have **not** used containers or Kubernetes. If that is you,
start at the beginning and skip nothing.

It also works for readers who already know part of the material:

| You are… | Where you will probably start |
|---|---|
| A complete beginner | [0.01 — The Linux Command Line](level-0-foundations/0.01-linux-command-line.md) |
| A developer or ops person who "knows Docker" | A self-check of 0.01–0.04, then [0.05 — Lab setup](level-0-foundations/0.05-lab-setup.md), then Level 1 at speed |
| Already deploying apps to Kubernetes, aiming at the CKA | [2.00 — The CKA Exam and Your Exam Shell](level-2-cka/2.00-cka-exam-and-shell-setup.md) |
| An administrator who has passed the CKA, aiming at the CKS | [3.00 — The CKS Exam and the Security Mindset](level-3-cks/3.00-cks-exam-and-security-mindset.md) |

Do not trust this table alone. The 15-question self-assessment in
[0.00](00-start-here/00-welcome.md#self-assessment-where-should-you-start) checks what you actually know and
tells you where to start.

## What you will be able to do

| After… | You will be able to… |
|---|---|
| Level 0 | Work comfortably in a Linux shell (files, permissions, processes, systemd, `vim`), reason about IP addresses, ports, DNS and TLS, build and run a container image, read and write YAML, and run a 3-node Kubernetes cluster on your computer with kind. |
| Level 1 | Deploy, expose, configure, scale, update, roll back and debug real applications with `kubectl` and YAML manifests, including a multi-tier app with a database. |
| Level 2 | Build a multi-node cluster with kubeadm, manage access with RBAC, upgrade a cluster, back up and restore etcd, install components with Helm and Kustomize, configure scheduling, autoscaling, networking, Gateway API, NetworkPolicies and storage, and troubleshoot broken nodes and control planes under time pressure. You are ready to sit the CKA. |
| Level 3 | Audit a cluster against the CIS Benchmark, harden the API server and kubelet, minimize RBAC and ServiceAccount exposure, confine containers with AppArmor, seccomp and sandboxed runtimes, enforce Pod Security Standards, encrypt Secrets at rest, scan and sign images, write admission policies, detect attacks at runtime with Falco, and investigate incidents with audit logs. You are ready to sit the CKS. |
| Level 4 | Run exam day calmly with a tested per-task workflow, follow a week-by-week study plan, and know what production Kubernetes work involves beyond the exams. |

## Your first step

Open **[0.00 — Welcome: How This Course Works](00-start-here/00-welcome.md)** and do it fully, whatever your
experience. In about two hours it:

1. explains how every module is built and the conventions used everywhere (where each command runs, lab names,
   pinned versions),
2. runs a pre-flight check of your computer and tells you which lab tier it can handle,
3. gives you the 15-question self-assessment that routes you to your starting module,
4. sets up the lab notebook you keep for the rest of the course
   ([template](labs/0.00/notebook-template.md), [self-assessment scorecard](labs/0.00/self-assessment-scorecard.md)).

## Markdown or PDF

The course comes in two formats with the same text. The Markdown files in this repository are the source;
the PDF ebook is built from them (how: [`ebook/README.md`](ebook/README.md)).

| PDF | Contents | Pages | Size |
|---|---|---|---|
| **[Single-file edition](ebook/Kubernetes-Zero-to-CKA-and-CKS.pdf)** | The whole course | 2,391 | 19.5 MB |
| [Vol. 1 — Start here & Foundations](ebook/volumes/Kubernetes-Zero-to-CKA-and-CKS-Vol1-Start-here-and-Foundations.pdf) | How to use this book, 0.00, Level 0 (0.01–0.05) | 254 | 2.0 MB |
| [Vol. 2 — Kubernetes Fundamentals](ebook/volumes/Kubernetes-Zero-to-CKA-and-CKS-Vol2-Kubernetes-Fundamentals.pdf) | Level 1 (1.01–1.11) | 435 | 3.3 MB |
| [Vol. 3 — Administration — CKA](ebook/volumes/Kubernetes-Zero-to-CKA-and-CKS-Vol3-Administration-CKA.pdf) | Level 2 (2.00–2.16) | 730 | 5.8 MB |
| [Vol. 4 — Security — CKS](ebook/volumes/Kubernetes-Zero-to-CKA-and-CKS-Vol4-Security-CKS.pdf) | Level 3 (3.00–3.16) | 683 | 5.6 MB |
| [Vol. 5 — Exam strategy, beyond & appendices](ebook/volumes/Kubernetes-Zero-to-CKA-and-CKS-Vol5-Exam-strategy-beyond-and-appendices.pdf) | Level 4 (4.01–4.03), Appendices A–E, the labs index as Appendix F | 318 | 2.9 MB |

Every PDF is A4, with a cover, a table of contents with clickable page numbers and PDF bookmarks for every
part, chapter and section. Take the single file to search the whole course at once; take the volumes to carry
only the level you are working on, or when a 2,400-page file is slow on your tablet or e-reader.

What is different between the two formats:

| | Markdown (on GitHub or in an editor) | PDF |
|---|---|---|
| **Answers and solutions** | Hidden in collapsed "Answer" and "Solution" blocks; you click to open one | Printed in a green box right under the question, always visible. To answer before you look (see [How to study](#how-to-study)), cover the box before you read on |
| **Diagrams** | Drawn by GitHub's Mermaid renderer when you open the page | Drawn in advance as vector graphics. A few large flowcharts (mainly Appendix C) print with small text; zoom in on screen, where they stay sharp |
| **Links between modules** | Open the other module | In the single file, jump to the chapter or section. In a volume, a link to another volume is printed as a reference, for example "Vol. 3, ch. 2.12 — Network Policies" |
| **Lab files** | Links to `labs/` open the file | Printed as a path, for example `labs/2.12/01-default-deny.yaml`. The files are in this repository; every one is also printed in its module, so you can type it |
| **Copying commands** | Each code block has a copy button; the copied text is exact | Lines longer than the page wrap, and text copied across such a wrap contains a line break. Check before you paste, or type the command, which is better practice anyway |
| **This README** | This page, with the module tables | The front of the book, "How to use this book", keeps this page's sections; the book's table of contents replaces the module tables |
| **Labs index** | [`labs/README.md`](labs/README.md) | Appendix F — Lab environments |
| **Updates** | Always the current text | A snapshot of the Markdown, built on 2026-11-29. When the Markdown changes, rebuild with `python -I ebook/build.py --only all` |
| **Best for** | Studying at the computer next to your terminal | Reading offline, on a tablet or e-reader, and printing |

## Learning paths

There are three main ways through the course. Module 0.00 describes each one in detail
([Learning paths](00-start-here/00-welcome.md#learning-paths)); pick one after the self-assessment, not before.

```mermaid
flowchart TD
    W["0.00 Welcome<br/>pre-flight + self-assessment"] --> P1["Path 1: Complete beginner<br/>Level 0 → 1 → 2 → CKA → 3 → CKS"]
    W --> P2["Path 2: Knows Docker<br/>self-check 0.01–0.04, do 0.05,<br/>Level 1 at speed → 2 → 3"]
    W --> P3["Path 3: Admin going for CKS<br/>VMs from 0.05/2.02, refresh 2.00/2.03/2.05/2.12,<br/>then 3.00 → 3.16"]
```

| Path | Who it is for | Route | Rough total |
|---|---|---|---|
| **Path 1 — Complete beginner** | You have never built a container or used `kubectl`. | Everything in order: Level 0 (0.01–0.05), Level 1 (1.01–1.11; the 1.11 capstone is your gate into Level 2), Level 2 (2.00–2.16), read 4.01 and sit the CKA, then Level 3 (3.00–3.16), re-read 4.01 and sit the CKS. Keep 4.02 open as your progress checklist from day one. | 195–260 h |
| **Path 2 — Knows Docker** | You build and run containers; maybe you have run `kubectl get pods`. | Answer the "Check your understanding" questions of 0.01–0.04 and do any module where you miss more than two; do 0.05 fully; do Level 1 at speed but do every lab and challenge (1.11 is mandatory); then Levels 2 and 3 as in Path 1. | 160–220 h |
| **Path 3 — Already an administrator, going for the CKS** | You have passed the CKA. | Build the three kubeadm VMs ([0.05](level-0-foundations/0.05-lab-setup.md), [2.02](level-2-cka/2.02-building-a-cluster-with-kubeadm.md)); refresh [2.00](level-2-cka/2.00-cka-exam-and-shell-setup.md), [2.03](level-2-cka/2.03-authentication-rbac.md), [2.05](level-2-cka/2.05-etcd-backup-and-restore.md) and [2.12](level-2-cka/2.12-network-policies.md); then 3.00 to 3.16 in order. | 70–100 h |

Strong in everything but no CKA yet? Take the [CKA mock exam (2.16)](level-2-cka/2.16-cka-mock-exam.md) cold
under the 2-hour timer, then work through the Level 2 modules of the domains where you lost points.

## How the course is organized

The course has four learning levels, numbered 0 to 3, followed by Level 4 on exam strategy and what comes
after. Module numbers tell you where you are: `2.05` is Level 2, module 5.

| Part | Modules | Audience | Main lab environment | Leads to | Estimated hours |
|---|---|---|---|---|---|
| **Start here** | 0.00 | Everyone | Your computer, no cluster yet | Your starting module | ~2 h |
| **Level 0 — Foundations** | 0.01–0.05 (5) | Beginner | Your computer; kind from 0.05 | Ready for Kubernetes | 20–30 h |
| **Level 1 — Kubernetes Fundamentals** | 1.01–1.11 (11) | Beginner → Intermediate | kind on your computer | Confident Kubernetes user | 35–50 h |
| **Level 2 — Kubernetes Administration (CKA)** | 2.00–2.16 (17) | Intermediate | kind + three kubeadm VMs | CKA exam | 70–90 h |
| **Level 3 — Kubernetes Security (CKS)** | 3.00–3.16 (17) | Advanced | Three kubeadm VMs + kind | CKS exam | 60–80 h |
| **Level 4 — Exam strategy and beyond** | 4.01–4.03 (3) | Everyone | kind (some drills need the VMs) | Exam day, career | 8–12 h |
| **Appendices** | A–E | Reference | — | Cheat sheet, glossary, flowcharts, templates, errata | — |

Every module follows the same layout: a header box (level, time, exam weight, lab environment), *What you will
learn*, *Before you start*, *The big picture*, concept sections, a hands-on lab with expected output and
"If it doesn't work" hints, an *Exam corner* (Levels 2–3), *Common mistakes*, *Check your understanding* with
hidden answers, graded practice challenges (★ to ★★★) with full solutions, *Key takeaways*, and official
*Further reading*. Each module ends with a link to the next one.

## Table of contents

Level, time and exam weight in the tables below are copied from each module's header box. "Exam weight"
names the CKA or CKS domain the module serves; "foundation" means it prepares you for several domains
without belonging to one. In the "Lab" column, **kind** means the module runs entirely on the kind cluster on
your computer, and **VMs** means some or all of it needs the three kubeadm VMs; the module header says exactly
which steps.

### Start here

| Module | Level | Time | Exam weight | Lab |
|---|---|---|---|---|
| [0.00 — Welcome: How This Course Works](00-start-here/00-welcome.md) | Beginner | ~2 h | foundation | your computer, no cluster |

### Level 0 — Foundations

| Module | Level | Time | Exam weight | Lab |
|---|---|---|---|---|
| [0.01 — The Linux Command Line](level-0-foundations/0.01-linux-command-line.md) | Beginner | ~6 h | foundation (every CKA and CKS task happens in a Linux shell) | Ubuntu 24.04 shell (WSL2, Linux, or a VM) |
| [0.02 — Networking Fundamentals](level-0-foundations/0.02-networking-fundamentals.md) | Beginner | ~6 h | foundation (underpins CKA Services & Networking 20% and Troubleshooting 30%) | Linux shell; Killercoda on macOS |
| [0.03 — Containers](level-0-foundations/0.03-containers.md) | Beginner | ~5 h | foundation | Docker or Podman |
| [0.04 — YAML, JSON and APIs](level-0-foundations/0.04-yaml-json-and-apis.md) | Beginner | ~4 h | foundation | Docker, then kind |
| [0.05 — Setting Up Your Kubernetes Lab](level-0-foundations/0.05-lab-setup.md) | Beginner | ~3–4 h | foundation | kind (Part A), VMs (Part B) |

### Level 1 — Kubernetes Fundamentals

| Module | Level | Time | Exam weight | Lab |
|---|---|---|---|---|
| [1.01 — What Is Kubernetes?](level-1-fundamentals/1.01-what-is-kubernetes.md) | Beginner | ~3 h | foundation (CKA Cluster Architecture, Installation & Configuration 25%) | kind |
| [1.02 — kubectl and Your First Cluster](level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md) | Beginner | ~3 h | foundation (every task is solved with kubectl) | kind |
| [1.03 — Pods](level-1-fundamentals/1.03-pods.md) | Beginner | ~5 h | foundation (CKA Troubleshooting 30%) | kind |
| [1.04 — Labels, Selectors, Annotations and Namespaces](level-1-fundamentals/1.04-labels-selectors-namespaces.md) | Beginner | ~3 h | foundation (all domains; quotas return in 2.07) | kind |
| [1.05 — Deployments and Rollouts](level-1-fundamentals/1.05-deployments-and-rollouts.md) | Beginner | ~4 h | foundation (CKA Workloads & Scheduling 15%) | kind |
| [1.06 — Services and DNS](level-1-fundamentals/1.06-services-and-dns.md) | Beginner | ~3.5 h | foundation (CKA Services & Networking 20%, Troubleshooting 30%) | kind |
| [1.07 — ConfigMaps and Secrets](level-1-fundamentals/1.07-configmaps-and-secrets.md) | Beginner | ~3.5 h | foundation (CKA Workloads & Scheduling 15%, CKS Minimize Microservice Vulnerabilities 20%) | kind |
| [1.08 — Storage Basics](level-1-fundamentals/1.08-storage-basics.md) | Beginner | ~3 h | foundation (CKA Storage 10%) | kind |
| [1.09 — Workload Types: Jobs, CronJobs, DaemonSets and StatefulSets](level-1-fundamentals/1.09-workload-types.md) | Beginner | ~4 h | foundation (CKA Workloads & Scheduling 15%) | kind |
| [1.10 — Health, Resources and App Reliability](level-1-fundamentals/1.10-health-resources-and-app-reliability.md) | Beginner | ~5 h | foundation (CKA Workloads & Scheduling 15%, Troubleshooting 30%) | kind |
| [1.11 — Project: Deploy a Real App](level-1-fundamentals/1.11-project-deploy-a-real-app.md) | Beginner | ~4–5 h | foundation (practice for Workloads & Scheduling, Services & Networking, Storage, Troubleshooting) | kind |

### Level 2 — Kubernetes Administration (CKA)

| Module | Level | Time | Exam weight | Lab |
|---|---|---|---|---|
| [2.00 — The CKA Exam and Your Exam Shell](level-2-cka/2.00-cka-exam-and-shell-setup.md) | Intermediate (CKA) | ~4 h | foundation (every CKA and CKS task) | kind; VMs for one challenge |
| [2.01 — Cluster Architecture: Inside the Control Plane and the Nodes](level-2-cka/2.01-cluster-architecture.md) | Intermediate (CKA) | ~5 h | Cluster Architecture, Installation & Configuration 25% (+ Troubleshooting 30%) | kind; VMs optional |
| [2.02 — Building a Cluster with kubeadm](level-2-cka/2.02-building-a-cluster-with-kubeadm.md) | Intermediate (CKA) | ~5 h | Cluster Architecture, Installation & Configuration 25% | VMs |
| [2.03 — Authentication & RBAC](level-2-cka/2.03-authentication-rbac.md) | Intermediate (CKA) | ~4.5 h | Cluster Architecture, Installation & Configuration 25% (+ CKS Cluster Hardening 15%) | kind |
| [2.04 — Cluster Upgrades and Node Maintenance](level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md) | Intermediate (CKA) | ~6 h | Cluster Architecture, Installation & Configuration 25% (+ CKS Cluster Hardening 15%) | VMs for the upgrade; kind for drain and certificates |
| [2.05 — etcd Backup and Restore](level-2-cka/2.05-etcd-backup-and-restore.md) | Intermediate (CKA) | ~4 h | Cluster Architecture, Installation & Configuration 25% (+ Troubleshooting 30%) | VMs; kind path given |
| [2.06 — Helm, Kustomize, and CRDs](level-2-cka/2.06-helm-kustomize-and-crds.md) | Intermediate (CKA) | ~5 h | Cluster Architecture, Installation & Configuration 25% | kind |
| [2.07 — Workloads, Configuration and Disruption Budgets](level-2-cka/2.07-workloads-config-and-pdb.md) | Intermediate (CKA) | ~5 h | Workloads & Scheduling 15% | kind |
| [2.08 — Scheduling](level-2-cka/2.08-scheduling.md) | Intermediate (CKA) | ~5 h | Workloads & Scheduling 15% (+ Troubleshooting 30%) | kind |
| [2.09 — Autoscaling & Solved Lab 2](level-2-cka/2.09-autoscaling-and-solved-lab-2.md) | Intermediate (CKA) | ~4 h | Workloads & Scheduling 15% | kind |
| [2.10 — Cluster Networking, Services & DNS](level-2-cka/2.10-cluster-networking-services-dns.md) | Intermediate (CKA) | ~6 h | Services & Networking 20% (+ Troubleshooting 30%) | kind; VMs optional |
| [2.11 — Ingress & Gateway API](level-2-cka/2.11-ingress-and-gateway-api.md) | Intermediate (CKA) | ~5 h | Services & Networking 20% (+ CKS Cluster Setup 15%) | kind |
| [2.12 — Network Policies](level-2-cka/2.12-network-policies.md) | Intermediate (CKA) | ~5 h | Services & Networking 20% (+ CKS Cluster Setup 15%) | kind |
| [2.13 — Storage](level-2-cka/2.13-storage.md) | Intermediate (CKA) | ~6 h | Storage 10% (+ Troubleshooting 30%) | kind |
| [2.14 — Troubleshooting Methodology](level-2-cka/2.14-troubleshooting-methodology.md) | Intermediate (CKA) | ~6 h | Troubleshooting 30% | kind; VMs optional |
| [2.15 — Troubleshooting Labs](level-2-cka/2.15-troubleshooting-labs.md) | Intermediate (CKA) | ~8 h | Troubleshooting 30% | VMs; kind variants for almost every scenario |
| [2.16 — CKA Mock Exam](level-2-cka/2.16-cka-mock-exam.md) | Intermediate (CKA) | ~5 h | all five CKA domains | VMs; partial kind run described |

### Level 3 — Kubernetes Security (CKS)

| Module | Level | Time | Exam weight | Lab |
|---|---|---|---|---|
| [3.00 — The CKS Exam and the Security Mindset](level-3-cks/3.00-cks-exam-and-security-mindset.md) | Advanced (CKS) | ~5 h | foundation (all six CKS domains) | kind; VMs for one optional step |
| [3.01 — CIS Benchmarks and kube-bench](level-3-cks/3.01-cis-benchmarks-and-kube-bench.md) | Advanced (CKS) | ~3.5 h | Cluster Setup 15% | VMs; kind works too |
| [3.02 — Control Plane and Kubelet Hardening](level-3-cks/3.02-control-plane-and-kubelet-hardening.md) | Advanced (CKS) | ~5 h | Cluster Setup 15%, Cluster Hardening 15% | VMs; kind notes given |
| [3.03 — ServiceAccounts and RBAC Minimization](level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md) | Advanced (CKS) | ~4 h | Cluster Hardening 15% | kind |
| [3.04 — Platform Binaries & Ingress TLS](level-3-cks/3.04-platform-binaries-and-ingress-tls.md) | Advanced (CKS) | ~4.5 h | Cluster Setup 15% (+ Cluster Hardening 15%) | kind |
| [3.05 — Host OS Hardening](level-3-cks/3.05-host-os-hardening.md) | Advanced (CKS) | ~5 h | System Hardening 10% (+ Cluster Setup 15%) | VMs (lab 1), kind (lab 2) |
| [3.06 — AppArmor, seccomp and Linux capabilities](level-3-cks/3.06-apparmor-and-seccomp.md) | Advanced (CKS) | ~5 h | System Hardening 10% (+ Minimize Microservice Vulnerabilities 20%) | VMs for AppArmor; kind for seccomp |
| [3.07 — Sandboxed Runtimes: gVisor and Kata Containers](level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md) | Advanced (CKS) | ~3 h | Minimize Microservice Vulnerabilities 20% | VMs; kind works too |
| [3.08 — Pod Security Standards and securityContext](level-3-cks/3.08-pod-security-standards-and-securitycontext.md) | Advanced (CKS) | ~5 h | Minimize Microservice Vulnerabilities 20% (+ Monitoring, Logging and Runtime Security 20%) | kind; VMs for part D |
| [3.09 — Secrets Encryption at Rest](level-3-cks/3.09-secrets-encryption-at-rest.md) | Advanced (CKS) | ~4.5 h | Minimize Microservice Vulnerabilities 20% | VMs; kind notes given |
| [3.10 — Pod-to-Pod Encryption: mTLS, Service Mesh and Cilium](level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md) | Advanced (CKS) | ~4 h | Minimize Microservice Vulnerabilities 20% | kind |
| [3.11 — Minimal Images and Dockerfile Hardening](level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md) | Advanced (CKS) | ~4 h | Supply Chain Security 20% | kind + Docker or Podman |
| [3.12 — Image Scanning, SBOMs and Image Signing](level-3-cks/3.12-image-scanning-sbom-and-signing.md) | Advanced (CKS) | ~4 h | Supply Chain Security 20% | kind + Docker |
| [3.13 — Admission Control and Policy](level-3-cks/3.13-admission-control-and-policy.md) | Advanced (CKS) | ~4.5 h | Supply Chain Security 20% (+ Minimize Microservice Vulnerabilities 20%) | VMs (lab A), kind (lab B) |
| [3.14 — Runtime security with Falco](level-3-cks/3.14-runtime-security-with-falco.md) | Advanced (CKS) | ~5 h | Monitoring, Logging and Runtime Security 20% | VMs (lab A), kind (lab B) |
| [3.15 — Kubernetes API Audit Logging](level-3-cks/3.15-audit-logging.md) | Advanced (CKS) | ~4 h | Monitoring, Logging and Runtime Security 20% | VMs; kind notes given |
| [3.16 — CKS Mock Exam](level-3-cks/3.16-cks-mock-exam.md) | Advanced (CKS) | ~6 h | all six CKS domains | VMs; partial kind run described |

### Level 4 — Exam strategy and beyond

| Module | Level | Time | Exam weight | Lab |
|---|---|---|---|---|
| [4.01 — Exam-Day Playbook](level-4-beyond/4.01-exam-day-playbook.md) | Intermediate (CKA) / Advanced (CKS) | ~5 h | foundation (every CKA and CKS task) | kind; VMs for two challenges |
| [4.02 — Study Roadmap: From Zero to CKA and CKS](level-4-beyond/4.02-study-roadmap.md) | Beginner to Advanced | ~2 h (plans run 6–24 weeks) | foundation (maps domain weights onto your weeks) | kind; VMs for two drills |
| [4.03 — Production Kubernetes and your career](level-4-beyond/4.03-production-kubernetes-and-career.md) | Advanced (beyond the exams) | ~8 h | not on the CKA or CKS | kind |

### Appendices

Reference material to keep open while you study and practise.

| Appendix | Use it for |
|---|---|
| [A — kubectl cheat sheet](appendices/A-kubectl-cheat-sheet.md) | Every kubectl command used in the course, grouped by task, plus the node-level commands (etcd, crictl, kubeadm, systemctl, journalctl) |
| [B — Glossary](appendices/B-glossary.md) | Every term used in the course, A–Z, with a one-line definition and the module that teaches it |
| [C — Troubleshooting flowcharts](appendices/C-troubleshooting-flowcharts.md) | Pod not running, Service unreachable, node NotReady, API server down, PVC pending, DNS failing |
| [D — YAML templates](appendices/D-yaml-templates.md) | Copy-ready, commented templates for every resource used in the course, valid for Kubernetes v1.37 |
| [E — Errata and updates](appendices/E-errata-and-updates.md) | What the course corrects or updates relative to the source guide, and the Kubernetes version it targets |

### Labs

Lab files live in [`labs/`](labs/README.md). Start with the **[labs index](labs/README.md)**, which explains
both lab environments, the hardware they need, and how to build, reset and clean them up. The reusable pieces:

| File | What it does |
|---|---|
| [`labs/kind/course-cluster.yaml`](labs/kind/course-cluster.yaml) | The kind cluster `course`: 1 control plane + 2 workers, node image pinned by digest, NodePort 30080 mapped to your computer |
| [`labs/kind/single-node.yaml`](labs/kind/single-node.yaml) | A throw-away 1-node kind cluster `single` for quick experiments |
| [`labs/vms/multipass/create-vms.sh`](labs/vms/multipass/create-vms.sh) / [`create-vms.ps1`](labs/vms/multipass/create-vms.ps1) | Create the VMs `controlplane`, `worker-1`, `worker-2` with Multipass (Linux/macOS / Windows) |
| [`labs/vms/vagrant/Vagrantfile`](labs/vms/vagrant/Vagrantfile) | The same three VMs with Vagrant and VirtualBox |
| [`labs/kubeadm/install-prereqs.sh`](labs/kubeadm/install-prereqs.sh) | On every VM: swap off, IP forwarding, containerd 2.x, kubeadm/kubelet/kubectl from pkgs.k8s.io |
| [`labs/kubeadm/init-controlplane.sh`](labs/kubeadm/init-controlplane.sh) | On `controlplane`: `kubeadm init` and Calico |
| [`labs/kubeadm/join-worker.md`](labs/kubeadm/join-worker.md) | How to join the workers and verify the cluster |
| [`labs/scripts/reset-kind.sh`](labs/scripts/reset-kind.sh) | Delete and re-create a kind cluster after a break-fix lab |
| [`labs/scripts/exam-shell-setup.sh`](labs/scripts/exam-shell-setup.sh) | The exam terminal setup: completion, alias `k`, `$do`, `$now`, `~/.vimrc` |

Every module that uses files has its own folder, named after the module number: `labs/0.00/` to
`labs/4.03/` (for example `labs/2.12/` for Network Policies). Every file there is also printed inside its
module, so you can type it instead, which is better practice.

## Lab environments

You learn Kubernetes by doing, so every module has a hands-on lab. The course uses two kinds of lab cluster.
Think of them as a driving simulator and a real car: the simulator (kind) starts in a minute and is perfect for
practising the rules of the road, but to learn how the engine is built and repaired you need the real thing.

| | **kind cluster `course`** | **kubeadm cluster on three VMs** |
|---|---|---|
| What it is | **kind** ("Kubernetes in Docker") runs each node as a container on your computer: 1 control plane + 2 workers, context `kind-course` | Three Ubuntu 24.04 virtual machines named `controlplane`, `worker-1`, `worker-2`, built with **kubeadm**, the official cluster installer |
| Built in | [0.05](level-0-foundations/0.05-lab-setup.md) Part A | VMs in [0.05](level-0-foundations/0.05-lab-setup.md) Part B, cluster in [2.02](level-2-cka/2.02-building-a-cluster-with-kubeadm.md) |
| Start-up time | about 1 minute | 15–30 minutes the first time, then seconds (stop/start) |
| Good for | Everything done **through the Kubernetes API**: Pods, Deployments, Services, DNS, NetworkPolicy, storage, RBAC, Helm, Gateway API, Pod Security | Everything done **on the nodes themselves**: installing and upgrading the cluster, etcd restore, kubelet break-fix, CIS hardening, AppArmor, encryption at rest, audit logging, Falco |
| Used in | Levels 0–1, most of Level 2, many Level 3 labs | Modules marked "VMs" in the tables above |
| Hardware | 4 cores, 8 GB RAM (16 GB recommended), 15 GB free disk | 16 GB of RAM at minimum (12 GB for the VMs), 60 GB free disk; or three cloud VMs |

Practical rules:

- **Each module's header says which environment it needs.** When a node-level step also works inside a kind
  node container, the module adds a "Doing this on kind" note (`docker exec -it course-control-plane bash`).
- **Run one environment at a time.** You never need kind and the VMs together, and running several clusters at
  once can exhaust your computer's memory.
- **Every command block says where it runs**: `# on your computer`, `# on controlplane`, `# on worker-1`,
  `# inside the pod`. On Windows, "on your computer" means your WSL2 Ubuntu terminal unless a step says PowerShell.
- **No VMs, or a Chromebook?** The free browser labs on Killercoda ([CKA](https://killercoda.com/cka),
  [CKS](https://killercoda.com/cks); free sessions last one hour) cover most node-level steps. Play with
  Kubernetes is retired; ignore older guides that recommend it.

The full setup, troubleshooting table and clean-up commands are in the [labs index](labs/README.md).

## Versions this course targets

Everything was written and checked against these versions, collected on 2026-11-28:

| Component | Version in this course |
|---|---|
| Kubernetes | **v1.37** (latest patch v1.37.3); upgrade labs go v1.36 → v1.37 |
| CKA and CKS exams | based on Kubernetes v1.37; curricula `CKA_Curriculum_v1.37.pdf` and `CKS_Curriculum v1.37.pdf` |
| kind | v0.33.0 (node image v1.37.0, pinned by digest) |
| kubectl, kubeadm, kubelet | v1.37 from the per-minor pkgs.k8s.io repository |
| Container runtime | containerd 2.x (config version 3, `SystemdCgroup = true`) |
| CNI | kindnet on kind (enforces NetworkPolicy since kind v0.24.0); Calico v3.33.1 on the VMs; Cilium 1.20.5 as the alternative |
| etcd | 3.7 (as deployed by kubeadm 1.37): `etcdctl snapshot save`, `etcdutl snapshot status` and `restore` |
| Helm | 4.x |
| Gateway API | v1.7.0 (standard channel) with Envoy Gateway v1.10.0 |
| Lab VMs | Ubuntu 24.04 LTS, Multipass 1.17.x or Vagrant 2.4.9 + VirtualBox 7.2 |
| Security tools (Level 3) | Trivy v0.76.x, Falco 0.45.x, kube-bench v0.16.0, cosign v3, syft, Kubesec v2, KubeLinter, Kyverno 1.20, Gatekeeper v3.23, gVisor, Istio 1.32 |
| Container images | always pinned, never `:latest`: for example `nginx:1.30`, `busybox:1.37` |

Kubernetes ships a new minor version about three times a year. **v1.38 is planned for 2026-12-16**, and the Linux
Foundation usually moves the CKA and CKS to a new minor version 4–8 weeks after its release, so expect v1.38
exams in early 2027. The course is written to stay useful across that change: modules say "v1.37 at the time of
writing" and show you how to check the current version yourself, for example:

```bash
# on your computer
curl -L -s https://dl.k8s.io/release/stable.txt
```

```text
v1.37.3
```

Your output shows the newest stable release on the day you run it. Before booking an exam, check the Kubernetes
version on the Linux Foundation's exam page.

## The exams and their domain weights

Both exams are run by the Linux Foundation (LF) with the CNCF. They are **performance-based**: no multiple-choice
questions, only tasks solved on live clusters in a remote desktop, under a 2-hour timer that never pauses.

| | CKA | CKS |
|---|---|---|
| Full name | Certified Kubernetes Administrator | Certified Kubernetes Security Specialist |
| Duration and tasks | 2 hours, 15–20 tasks | 2 hours, 15–20 tasks |
| Passing score (LF FAQ) | 66% | 67% |
| Prerequisite | None | Must have taken and passed the CKA (it does not have to still be valid) |
| Kubernetes version | v1.37 at the time of writing | v1.37 at the time of writing |
| Validity | 2 years | 2 years |
| Covered by | Level 2 (Levels 0–1 as foundation) | Level 3 |

Each exam is split into **domains** with fixed weights, which tell you roughly what share of the points comes from
each area. Use them to decide where to spend your practice time.

| CKA domain (v1.37) | Weight | Main modules |
|---|---|---|
| Troubleshooting | 30% | [2.14](level-2-cka/2.14-troubleshooting-methodology.md), [2.15](level-2-cka/2.15-troubleshooting-labs.md) |
| Cluster Architecture, Installation & Configuration | 25% | [2.01](level-2-cka/2.01-cluster-architecture.md) to [2.06](level-2-cka/2.06-helm-kustomize-and-crds.md) |
| Services & Networking | 20% | [2.10](level-2-cka/2.10-cluster-networking-services-dns.md), [2.11](level-2-cka/2.11-ingress-and-gateway-api.md), [2.12](level-2-cka/2.12-network-policies.md) |
| Workloads & Scheduling | 15% | [2.07](level-2-cka/2.07-workloads-config-and-pdb.md), [2.08](level-2-cka/2.08-scheduling.md), [2.09](level-2-cka/2.09-autoscaling-and-solved-lab-2.md) |
| Storage | 10% | [2.13](level-2-cka/2.13-storage.md) |

| CKS domain (v1.37) | Weight | Main modules |
|---|---|---|
| Cluster Setup | 15% | [3.01](level-3-cks/3.01-cis-benchmarks-and-kube-bench.md), [3.02](level-3-cks/3.02-control-plane-and-kubelet-hardening.md), [3.04](level-3-cks/3.04-platform-binaries-and-ingress-tls.md), [3.05](level-3-cks/3.05-host-os-hardening.md), [2.12](level-2-cka/2.12-network-policies.md) |
| Cluster Hardening | 15% | [3.02](level-3-cks/3.02-control-plane-and-kubelet-hardening.md), [3.03](level-3-cks/3.03-serviceaccounts-and-rbac-minimization.md), [2.04](level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md) |
| System Hardening | 10% | [3.05](level-3-cks/3.05-host-os-hardening.md), [3.06](level-3-cks/3.06-apparmor-and-seccomp.md) |
| Minimize Microservice Vulnerabilities | 20% | [3.07](level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md), [3.08](level-3-cks/3.08-pod-security-standards-and-securitycontext.md), [3.09](level-3-cks/3.09-secrets-encryption-at-rest.md), [3.10](level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md) |
| Supply Chain Security | 20% | [3.11](level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md), [3.12](level-3-cks/3.12-image-scanning-sbom-and-signing.md), [3.13](level-3-cks/3.13-admission-control-and-policy.md) |
| Monitoring, Logging and Runtime Security | 20% | [3.14](level-3-cks/3.14-runtime-security-with-falco.md), [3.15](level-3-cks/3.15-audit-logging.md) |

The official curriculum files are in the [cncf/curriculum](https://github.com/cncf/curriculum) repository. The
CKA PDF spells one domain "Servicing and Networking"; the LF web page says "Services & Networking", which is what
this course uses. Prices, bundles and what each registration includes (a retake and two killer.sh simulator
sessions, except for "SINGLE" registrations) change often; as of November 2026 the exam alone costs $445. Check
the [CKA page](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/) and the
[CKS page](https://training.linuxfoundation.org/certification/certified-kubernetes-security-specialist/) before you
buy. Modules [2.00](level-2-cka/2.00-cka-exam-and-shell-setup.md) and
[3.00](level-3-cks/3.00-cks-exam-and-security-mindset.md) go through every competency, the exam desktop and the
allowed documentation.

## How this course relates to the source guide

This course is built from the 39-page study guide *Mastering Kubernetes Administration & Security — CKA & CKS
Complete Guide*. The guide is the backbone of Levels 2–4: every concept and command, its 10 Solved Labs, its 4
Capstone Scenarios, the High-Speed kubectl Command Matrix and the 12-Week Study Roadmap appear in the course,
expanded with explanations, expected output, troubleshooting hints and practice questions. Levels 0 and 1 are
new: the guide assumes you already know Linux, containers and everyday Kubernetes, and this course teaches them.

| Source guide (pages) | Course modules |
|---|---|
| Preface: exam blueprint, shell workflow, lab environment (p.1–2) | [2.00](level-2-cka/2.00-cka-exam-and-shell-setup.md), [0.05](level-0-foundations/0.05-lab-setup.md), [labs index](labs/README.md) |
| Ch. 1 Cluster architecture, RBAC, upgrades, etcd, Helm and Kustomize + Solved Lab 1 (p.2–6) | [2.01](level-2-cka/2.01-cluster-architecture.md) to [2.06](level-2-cka/2.06-helm-kustomize-and-crds.md) |
| Ch. 2 Workloads, scheduling, autoscaling + Solved Lab 2 (p.7–10) | [2.07](level-2-cka/2.07-workloads-config-and-pdb.md), [2.08](level-2-cka/2.08-scheduling.md), [2.09](level-2-cka/2.09-autoscaling-and-solved-lab-2.md) |
| Ch. 3 Networking, Ingress and Gateway API, NetworkPolicies + Solved Lab 3 (p.10–13) | [2.10](level-2-cka/2.10-cluster-networking-services-dns.md), [2.11](level-2-cka/2.11-ingress-and-gateway-api.md), [2.12](level-2-cka/2.12-network-policies.md) |
| Ch. 4 Storage + Solved Lab 4 (p.13–16) | [2.13](level-2-cka/2.13-storage.md) |
| Ch. 5 Troubleshooting + Solved Lab 5 (p.17–18) | [2.14](level-2-cka/2.14-troubleshooting-methodology.md), [2.15](level-2-cka/2.15-troubleshooting-labs.md) |
| Ch. 6 Cluster setup and hardening + Solved Lab 6 (p.19–21) | [3.01](level-3-cks/3.01-cis-benchmarks-and-kube-bench.md) to [3.04](level-3-cks/3.04-platform-binaries-and-ingress-tls.md) |
| Ch. 7 System hardening + Solved Lab 7 (p.21–24) | [3.05](level-3-cks/3.05-host-os-hardening.md), [3.06](level-3-cks/3.06-apparmor-and-seccomp.md), [3.07](level-3-cks/3.07-sandboxed-runtimes-gvisor-kata.md) |
| Ch. 8 Microservice vulnerabilities + Solved Lab 8 (p.24–27) | [3.08](level-3-cks/3.08-pod-security-standards-and-securitycontext.md), [3.09](level-3-cks/3.09-secrets-encryption-at-rest.md), [3.10](level-3-cks/3.10-pod-to-pod-mtls-and-service-mesh.md) |
| Ch. 9 Supply chain security + Solved Lab 9 (p.28–30) | [3.11](level-3-cks/3.11-minimal-images-and-dockerfile-hardening.md), [3.12](level-3-cks/3.12-image-scanning-sbom-and-signing.md), [3.13](level-3-cks/3.13-admission-control-and-policy.md) |
| Ch. 10 Monitoring, logging, runtime security + Solved Lab 10 (p.30–33) | [3.14](level-3-cks/3.14-runtime-security-with-falco.md), [3.15](level-3-cks/3.15-audit-logging.md) |
| High-Speed kubectl Command Matrix (p.33–34) | [2.16](level-2-cka/2.16-cka-mock-exam.md), [4.01](level-4-beyond/4.01-exam-day-playbook.md) |
| Capstone Scenarios 1–4 (p.34–38) | [2.04](level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md), [2.12](level-2-cka/2.12-network-policies.md), [3.08](level-3-cks/3.08-pod-security-standards-and-securitycontext.md), [3.09](level-3-cks/3.09-secrets-encryption-at-rest.md); also in the mock exams [2.16](level-2-cka/2.16-cka-mock-exam.md) and [3.16](level-3-cks/3.16-cks-mock-exam.md) |
| 12-Week Study Roadmap (p.38–39) | [4.02](level-4-beyond/4.02-study-roadmap.md) |

**The course corrects the guide.** Every page of the guide was checked against current official documentation,
and confirmed errors were fixed instead of copied: steps that break a lab, wrong facts, outdated versions and
missing steps. Some examples:

- The guide's upgrade examples use end-of-life versions (1.31/1.32). The course upgrades v1.36 → v1.37 and
  switches the per-minor pkgs.k8s.io repository before looking for the new packages.
- etcd 3.6 removed `etcdctl snapshot status` and `snapshot restore`. The course uses `etcdutl` for both.
- The community ingress-nginx controller was retired in March 2026. The course teaches Ingress
  controller-neutrally and Gateway API (with a controller you install) as the way forward.
- The guide teaches `aescbc` as its only encryption provider, with no caveat; the Kubernetes docs rate it Weak
  and do not recommend it. The course teaches its syntax for the exam and KMS v2 for production.
- The guide calls kind and Minikube "single-container tools" and lists an "active CKA" as the CKS prerequisite.
  Both are wrong (see [0.00](00-start-here/00-welcome.md)).

Wherever a correction changes a step, the module marks it with a note that starts with
**"Updated from the source guide:"**, so you know why the course differs if you compare the two. The guide also
calls its control-plane machine `cp-node`; this course calls it `controlplane`. The full list of corrections and updates is in
[Appendix E — Errata and updates](appendices/E-errata-and-updates.md).

## How to study

The CKA and CKS do not test whether you have *read* about Kubernetes. They test whether you can *do* things on a
live cluster, quickly, under a timer that never pauses. The habits below build that skill; module 0.00 explains
each one in [How to study](00-start-here/00-welcome.md#how-to-study).

1. **Type commands, do not paste them.** Your hands learn the syntax, you notice details such as
   `--dry-run=client`, and every typo gives you a real error message to read.
2. **Keep a lab notebook.** For every session, write down the goal, every surprise, and every error with its
   cause and fix. Over weeks it becomes your own troubleshooting guide. Start from the
   [notebook template](labs/0.00/notebook-template.md).
3. **Use spaced repetition.** Turn each module's *Key takeaways* and commands into flashcards and review them for
   ten minutes before you start new material.
4. **Answer before you look.** Every question and challenge hides its answer; commit to yours first. A few days
   after finishing a module, redo its lab from memory with the module closed.
5. **Break things on purpose.** Troubleshooting is 30% of the CKA. When a lab works, break it and fix it from the
   symptoms alone; [2.15](level-2-cka/2.15-troubleshooting-labs.md) is built around this.
6. **Learn the official docs.** In the exam you may open only a short list of documentation sites, mainly
   kubernetes.io. Every module's *Further reading* links official pages only, so you learn where things live.

**Plan in weeks, measure in milestones.** [4.02 — Study Roadmap](level-4-beyond/4.02-study-roadmap.md) turns the
hours above into a week-by-week plan with a progress checklist for every module. Typical schedules:

| Schedule | Weekly effort | Length | Who it fits |
|---|---|---|---|
| Standard | 12–15 h | 18 weeks: a 6-week pre-track for Levels 0–1, then the guide's 12-week CKA → CKS roadmap | Full-time students, or anyone with long evenings free |
| Part-time | 8–10 h | 24 weeks | Learners with a job or a full school timetable |
| Fast track | 15–20 h | 6 weeks, Levels 2–3 only | Experienced administrators |

A good moment to buy the CKA is when you start Level 2. Book the exam date once you finish the
[2.16 mock exam](level-2-cka/2.16-cka-mock-exam.md) comfortably inside 2 hours, and do the same with the
[3.16 mock exam](level-3-cks/3.16-cks-mock-exam.md) before the CKS. Re-read the
[exam-day playbook](level-4-beyond/4.01-exam-day-playbook.md) in the week before each exam.

## Repository layout

```text
README.md                  this page
00-start-here/             0.00 Welcome: how the course works, self-assessment, learning paths
level-0-foundations/       0.01-0.05  Linux, networking, containers, YAML, lab setup
level-1-fundamentals/      1.01-1.11  Kubernetes for users, ending with a real multi-tier app
level-2-cka/               2.00-2.16  cluster administration, ending with a CKA mock exam
level-3-cks/               3.00-3.16  cluster security, ending with a CKS mock exam
level-4-beyond/            4.01-4.03  exam day, study roadmap, production and career
appendices/                A-E        cheat sheet, glossary, flowcharts, YAML templates, errata
labs/                      lab environments (kind, VMs, kubeadm, scripts) and one folder per module
ebook/                     the PDF editions (single file and volumes/) and the script that builds them
_meta/                     authoring material: style guide, syllabus, verified facts, errata list
LICENSE                    CC BY-NC-SA 4.0 for the course text and ebooks
LICENSE-CODE               MIT for the code and configuration
```

## License

The course has two licenses, one for its text and one for its code.

| What | License | In short |
|---|---|---|
| **Course text and ebooks:** the modules, appendices, this README, the files in `_meta/` and the PDFs in `ebook/` | [CC BY-NC-SA 4.0](LICENSE) | You may read, copy, share, translate and adapt it for any **non-commercial** purpose: personal study, a study group, teaching at a school. You must credit the course, link to the license and say what you changed, and anything you build from it must use the same license. You may **not** sell it or anything made from it, or use it in a paid product, course or service. *Note that any attempt to resell this course will lead to an immediate DMCA takedown and public shaming wherever the author can reach.* |
| **Code and configuration:** everything in `labs/` (manifests, scripts, Dockerfiles, Go programs), the build tooling in `ebook/` (`build.py`, `filters/`, `template/`, `tools/`), and the code blocks inside the modules | [MIT](LICENSE-CODE) | Use it anywhere, also commercially, as long as you keep the copyright notice |

`ebook/template/syntaxes/PowerShell.sublime-syntax` comes from the
[SublimeText/PowerShell](https://github.com/SublimeText/PowerShell) package (via
[bat](https://github.com/sharkdp/bat)) and stays under its own MIT license.

For any commercial use of the course text, ask first: open an issue in this repository.

Ready? Start with [0.00 — Welcome: How This Course Works](00-start-here/00-welcome.md).
