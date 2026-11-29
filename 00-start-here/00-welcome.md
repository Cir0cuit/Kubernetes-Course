# 0.00 — Welcome: How This Course Works

> **Level:** Beginner · **Time:** ~2 h (about 1 h reading, 1 h pre-flight lab and self-assessment) · **Exam weight:** foundation
> **Lab environment:** your own computer only, no cluster yet ✅ (apart from creating your notebook folder, every command in this module only reads information; you install tools in [0.05](../level-0-foundations/0.05-lab-setup.md))

## What you will learn

- You will be able to explain who this course is for and what you will be able to do after each level.
- You will be able to name the four learning levels (0–3), the closing Level 4, and which certification each part prepares you for.
- You will be able to pick one of three learning paths and name your starting module, based on a 15-question self-assessment.
- You will be able to describe the study habits this course is built around, above all spaced repetition, a lab notebook, and typing commands instead of pasting them.
- You will be able to estimate how many hours and weeks your path will take, and turn that into a weekly schedule.
- You will be able to check your computer's OS, CPU architecture, CPU count, RAM, free disk and hardware virtualization from the command line, and decide which lab tier it supports.
- You will be able to set up a lab notebook you will use in every module from now on.

## Before you start

- No earlier module. This is the first page of the course.
- You need a computer running Windows 10/11, macOS or Linux, where you can open a terminal. You do not need administrator rights for this module.
- You do not need a Kubernetes cluster, Docker, or anything else installed yet. The lab here only reads information about your machine.
- If you downloaded or cloned this course repository, the helper files for this module are in [`labs/0.00/`](../labs/0.00/). If you are reading on the web, you can follow every step by typing the commands shown.

## The big picture

A **container** is a program packed together with everything it needs to run (its libraries and settings), started in an isolated box on a shared machine, so it behaves the same on your computer as on a server. You will build your first one in [0.03](../level-0-foundations/0.03-containers.md).

**Kubernetes** is an open-source system that runs and manages containers across a group of machines. You tell it what you want running ("three copies of this web server, reachable on port 80"), and it keeps that true, even when machines fail or programs crash. The group of machines it manages is called a **cluster**.

Learning to run Kubernetes is a lot like learning to drive *and* to maintain the car you drive. Before your first lesson you learn the road rules and what is under the hood (Level 0). Then you drive on a quiet practice lot, where mistakes are cheap (Level 1, on a small cluster on your computer). Next you become the mechanic who can build, repair and upgrade the car, which is what the **CKA** (Certified Kubernetes Administrator) exam tests (Level 2). After that you learn to make the car hard to steal or tamper with, which is what the **CKS** (Certified Kubernetes Security Specialist) exam tests (Level 3). Finally you get a plan for test day and for life after the exams (Level 4).

```mermaid
flowchart LR
    W["0.00 Welcome<br/>self-assessment"] --> L0
    subgraph L0["Level 0: Foundations"]
        direction TB
        A1["Linux, networking,<br/>containers, YAML"] --> A2["0.05 Lab setup"]
    end
    subgraph L1["Level 1: Kubernetes Fundamentals"]
        B1["Pods, Deployments, Services,<br/>config, storage, probes"]
    end
    subgraph L2["Level 2: Administration (CKA)"]
        C1["kubeadm, RBAC, upgrades, etcd,<br/>networking, storage, troubleshooting"]
    end
    subgraph L3["Level 3: Security (CKS)"]
        D1["hardening, PSS, secrets, supply chain,<br/>runtime security, audit logs"]
    end
    subgraph L4["Level 4: Exam strategy and beyond"]
        E1["exam-day playbook, roadmap,<br/>production and career"]
    end
    L0 --> L1 --> L2 --> X1(("CKA<br/>exam")) --> L3 --> X2(("CKS<br/>exam"))
    L4 -.->|"read before each exam"| X1
    L4 -.-> X2
```

The self-assessment in this module tells you where on that line to start. Some readers start at 0.01, some at 2.00, some at 3.00.

### A few words you will meet on this page

This page talks about the tools of the course before you have used any of them. You only need a rough idea of each for now; every one is taught properly in its own module.

| Term | What it means (for now) | Taught in |
|------|-------------------------|-----------|
| **Node** | One machine (physical, virtual, or a container pretending to be one) in a Kubernetes cluster. | [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md) |
| **kubectl** | The command-line program you use to talk to a Kubernetes cluster. | [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md) |
| **Docker** (Docker Desktop, Docker Engine) | The most common program for building and running containers on your own computer. Docker Desktop is the app for Windows and macOS; Docker Engine is the program on its own, without the desktop app. | [0.03](../level-0-foundations/0.03-containers.md), [0.05](../level-0-foundations/0.05-lab-setup.md) |
| **kind** | "Kubernetes in Docker": a tool that runs each node of a small practice cluster as a container on your computer. | [0.05](../level-0-foundations/0.05-lab-setup.md) |
| **Virtual machine (VM)** | A complete simulated computer, with its own operating system, running inside your real one. | [0.05](../level-0-foundations/0.05-lab-setup.md) |
| **kubeadm** | The official tool for building a Kubernetes cluster on real or virtual machines, the way the CKA exam expects. | [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md) |
| **WSL2** | Windows Subsystem for Linux: a real Linux running inside Windows. Windows learners do most of the course there. | [0.05](../level-0-foundations/0.05-lab-setup.md) |

Further down, the tables of what you will learn and the self-assessment use many more terms you may not know yet (etcd, RBAC, Helm, NetworkPolicy and so on). That is expected: they are a preview, not a requirement. If you want a one-line definition right away, look the term up in the [glossary (Appendix B)](../appendices/B-glossary.md).

## Who this course is for

The course was written with one main reader in mind: someone who finished an IT-focused secondary school or a similar program, is around 19 years old, and knows what an operating system, an IP address, a port and a terminal are. You may have used Linux a little and written some code. You have **not** used containers or Kubernetes. If that is you, start at the beginning and do not skip anything.

The course also serves readers who already know part of the material. This table shows the main reader in the first row and the others below:

| You are… | What you already know | Where you will probably start |
|----------|----------------------|-------------------------------|
| A complete beginner | Basic computer and terminal use | [0.01 — Linux command line](../level-0-foundations/0.01-linux-command-line.md) |
| A developer or ops person who "knows Docker" | Containers, maybe some `kubectl` | A quick self-check of 0.01–0.04, then [0.05 — Lab setup](../level-0-foundations/0.05-lab-setup.md), then Level 1 at speed |
| An intermediate learner aiming at CKA | You deploy apps to Kubernetes already | [2.00 — CKA exam and shell setup](../level-2-cka/2.00-cka-exam-and-shell-setup.md) |
| An administrator who passed the CKA | You run clusters and want the CKS | [3.00 — CKS exam and security mindset](../level-3-cks/3.00-cks-exam-and-security-mindset.md) |

Do not trust the table alone. The 15-question self-assessment later in this module checks what you actually know.

### What you will be able to do

| After… | You will be able to… |
|--------|---------------------|
| Level 0 | Work comfortably in a Linux shell (files, permissions, processes, systemd, `vim`), reason about IP addresses, ports, DNS and TLS, build and run a container image, read and write YAML, and run a 3-node Kubernetes cluster on your computer with kind. |
| Level 1 | Deploy, expose, configure, scale, update, roll back and debug real applications on Kubernetes using `kubectl` and YAML manifests, including a multi-tier app with a database. |
| Level 2 | Build a multi-node cluster with kubeadm, manage access with RBAC, upgrade a cluster, back up and restore etcd, install components with Helm and Kustomize, configure scheduling, autoscaling, networking, Gateway API, NetworkPolicies and storage, and troubleshoot broken nodes and control planes under time pressure. You will be ready to sit the CKA. |
| Level 3 | Audit a cluster against the CIS Benchmark, harden the API server and kubelet, minimize RBAC and ServiceAccount exposure, confine containers with AppArmor, seccomp and sandboxed runtimes, enforce Pod Security Standards, encrypt Secrets at rest, scan and sign images, write admission policies, detect attacks at runtime with Falco, and investigate incidents with audit logs. You will be ready to sit the CKS. |
| Level 4 | Run exam day calmly with a tested per-task workflow, follow a week-by-week study roadmap, and know what production Kubernetes work involves beyond the exams. |

A realistic goal at the end: pass the CKA, then the CKS, and be useful from day one as a junior platform or DevOps engineer.

## How the course is organized

### The four levels and the closing part

The course has four learning levels, numbered 0 to 3, followed by Level 4, which covers exam strategy and what comes after. Module numbers tell you where you are: `2.05` is Level 2, module 5.

| Part | Modules | Audience | Main lab environment | Leads to |
|------|---------|----------|----------------------|----------|
| **Level 0 — Foundations** | 0.01–0.05 (5 modules) | Beginner | Your computer; kind from 0.05 | Ready for Kubernetes |
| **Level 1 — Kubernetes Fundamentals** | 1.01–1.11 (11 modules) | Beginner → Intermediate | kind on your computer | Confident Kubernetes user |
| **Level 2 — Kubernetes Administration (CKA)** | 2.00–2.16 (17 modules) | Intermediate | kind + three kubeadm VMs | CKA exam |
| **Level 3 — Kubernetes Security (CKS)** | 3.00–3.16 (17 modules) | Advanced | Three kubeadm VMs + kind | CKS exam |
| **Level 4 — Exam strategy & beyond** | 4.01–4.03 (3 modules) | Everyone | — | Exam day, career |
| **Appendices** | A–E | Reference | — | Cheat sheet, glossary, flowcharts, templates, errata |

Here is what each level contains, so you know what is coming:

- **Level 0** fills the gaps that block most beginners later: [the Linux command line](../level-0-foundations/0.01-linux-command-line.md), [networking fundamentals](../level-0-foundations/0.02-networking-fundamentals.md), [containers](../level-0-foundations/0.03-containers.md), [YAML, JSON and APIs](../level-0-foundations/0.04-yaml-json-and-apis.md), and [lab setup](../level-0-foundations/0.05-lab-setup.md).
- **Level 1** starts with [what Kubernetes is](../level-1-fundamentals/1.01-what-is-kubernetes.md) and [your first cluster](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md), works through pods, labels, Deployments, Services, configuration, storage, workload types and health checks, and ends with a capstone: [deploying a real multi-tier app](../level-1-fundamentals/1.11-project-deploy-a-real-app.md).
- **Level 2** follows the CKA curriculum domain by domain, from [cluster architecture](../level-2-cka/2.01-cluster-architecture.md) and [building a cluster with kubeadm](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md) to [troubleshooting labs](../level-2-cka/2.15-troubleshooting-labs.md) and a full [timed CKA mock exam](../level-2-cka/2.16-cka-mock-exam.md).
- **Level 3** follows the CKS curriculum the same way, from [CIS Benchmarks](../level-3-cks/3.01-cis-benchmarks-and-kube-bench.md) to [audit logging](../level-3-cks/3.15-audit-logging.md) and a [timed CKS mock exam](../level-3-cks/3.16-cks-mock-exam.md).
- **Level 4** is the [exam-day playbook](../level-4-beyond/4.01-exam-day-playbook.md), the [study roadmap](../level-4-beyond/4.02-study-roadmap.md) with a progress checklist for every module, and [production Kubernetes and career](../level-4-beyond/4.03-production-kubernetes-and-career.md).
- **Appendices**: [kubectl cheat sheet](../appendices/A-kubectl-cheat-sheet.md), [glossary](../appendices/B-glossary.md), [troubleshooting flowcharts](../appendices/C-troubleshooting-flowcharts.md), [YAML templates](../appendices/D-yaml-templates.md), and [errata and updates](../appendices/E-errata-and-updates.md).

### How every module is built

Every module follows the same layout, so you always know where to look:

| Section | What it gives you | How to use it |
|---------|-------------------|---------------|
| Header box | Level, time estimate, exam weight, lab environment | Check the lab environment line before you start, so you have the right cluster running. |
| What you will learn | Measurable objectives | Read them first; check them off at the end. |
| Before you start | Prerequisite modules and the lab state you need | If a prerequisite is unfamiliar, go back first. |
| The big picture | Plain explanation, an analogy, a diagram | Read it twice if the topic is new. |
| Concept sections | The deep material, with tables and commented YAML | Read with a terminal open; try things as you go. |
| Hands-on lab | Numbered steps with expected output and "If it doesn't work" hints | Type every command. Compare your output to the expected output. |
| Exam corner | Traps, speed tricks, which docs page to open (Levels 2–3 only) | Re-read in the week before the exam. |
| Common mistakes | Symptom → cause → fix | Come back here when you are stuck. |
| Check your understanding | 6–10 questions, answers hidden | Answer in your head or notebook *before* opening the answer. |
| Practice challenges | Exam-style tasks graded ★ / ★★ / ★★★ with full solutions | Solve them without looking at the module. |
| Key takeaways | 5–8 bullets | Turn them into flashcards. |
| Further reading | Official documentation only | Practise finding things in the docs you may use in the exam. |

Answers and solutions are hidden inside collapsible blocks like this one:

<details><summary>Answer</summary>

On GitHub and most Markdown viewers, clicking the "Answer" line opens the block. Commit to an answer before you click. Recalling an answer on your own, even a wrong one, does much more for your memory than reading the right one.

</details>

### Conventions used in every module

**Where a command runs.** Every lab command block starts with a comment saying where to type it:

```bash
# on your computer
kubectl get nodes

# on controlplane
sudo crictl ps

# on worker-1
sudo systemctl status kubelet

# inside the pod
cat /etc/resolv.conf
```

On Windows, "on your computer" means inside your WSL2 Ubuntu terminal unless the step explicitly says PowerShell. Module 0.05 sets this up.

**Lab names.** Levels 0–1 use a 3-node kind cluster (one control-plane node plus two workers, each running as a container on your computer) named `course`. A kubectl **context** is the saved name kubectl uses to pick which cluster to talk to; kind names it after the cluster, so yours is called `kind-course`. Levels 2–3 add three Ubuntu 24.04 virtual machines named `controlplane`, `worker-1` and `worker-2`, built with kubeadm. When a node-level step also works inside a kind node container, the module adds a "Doing this on kind" note.

**Environment markers.** The header box of every module says whether kind is enough (✅) or whether you need the kubeadm VMs (⚠️), and for which steps. If you cannot run VMs, the free browser labs on [Killercoda](https://killercoda.com/cka) cover most of those steps.

**`kubectl` and `k`.** Levels 0–1 always write the full `kubectl`. From [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) on, modules use the alias `k`, because the exam hosts provide it and it saves thousands of keystrokes. Each module reminds you of this on first use.

**Pinned versions.** Container images always have a fixed tag, such as `nginx:1.30` or `busybox:1.37`, never `:latest`. A pinned tag gives you the same result next month as today, which is also what you want in production.

**Versions and dates.** The course is written and tested against Kubernetes **v1.37** (latest patch v1.37.3 at the time of writing, November 2026). In a version such as `v1.37.3`, the middle number is the **minor version** (new features) and the last number is the **patch** (bug and security fixes). Kubernetes ships a new minor version about three times a year, and v1.38 is planned for 16 December 2026. Tool versions are given "as of 2026-11-28", and modules show you how to check the current version yourself. You will do that in this module's lab.

**Corrections to the source guide.** Levels 2–4 are built on the study guide *Mastering Kubernetes Administration & Security — CKA & CKS Complete Guide*: its chapters, its 10 Solved Labs, its 4 Capstone Scenarios, its High-Speed kubectl Command Matrix and its 12-Week Study Roadmap all appear in this course, expanded and explained. Where that guide is wrong or outdated, the course uses the corrected version and marks the spot with a short note that starts with **"Updated from the source guide:"**, so that if you compare the two you know why they differ. The full list is in [Appendix E](../appendices/E-errata-and-updates.md). Two examples from the guide's first two pages:

> **Updated from the source guide:** the guide lists the CKS prerequisite as an "Active CKA". The current Linux Foundation wording is that CKS candidates must have "taken and passed" the CKA exam. Your CKA does not have to still be valid when you take the CKS.

> **Updated from the source guide:** the guide calls kind and Minikube "single-container tools". They are not. kind runs each node as its own container and supports multi-node clusters through a config file, and Minikube supports several nodes with `--nodes`. Both start with one node by default, which is why this course gives you a ready-made 3-node kind config in 0.05.

The guide also names its control-plane machine `cp-node`; this course calls it `controlplane`. Substitute the name if you work from the guide directly.

## The certifications at a glance

The exams this course prepares you for are run by the **Linux Foundation** (LF) together with the **CNCF** (Cloud Native Computing Foundation, the organization that hosts Kubernetes). Both CKA and CKS are **performance-based**: there are no multiple-choice questions. You get a remote Linux desktop with real clusters and solve tasks at the command line while a proctor watches through your webcam.

| | CKA | CKS |
|---|-----|-----|
| Full name | Certified Kubernetes Administrator | Certified Kubernetes Security Specialist |
| Format | Online, proctored, tasks solved on live clusters | Same |
| Duration | 2 hours, 15–20 tasks | 2 hours, 15–20 tasks |
| Passing score | 66% | 67% |
| Prerequisite | None | Must have taken and passed the CKA |
| Kubernetes version | v1.37 at the time of writing | v1.37 at the time of writing |
| Validity | 2 years | 2 years |
| Price (as of 2026-11-28) | $445 exam only; bundles cost more | $445 exam only; bundles cost more |
| Included | One retake and two killer.sh simulator sessions, **except** "SINGLE" registrations, which include neither | Same |
| Course coverage | Level 2 (+ Levels 0–1 as foundation) | Level 3 |

**killer.sh** is an exam simulator: a practice environment that looks and works much like the real exam (very similar, though not identical). Each of the two included sessions gives you 36 hours of access from the moment you activate it, so save them for the final weeks before your exam.

The LF moves the exam to each new Kubernetes minor version within about 4–8 weeks of its release, so expect the exams to switch to v1.38 in early 2027. Prices and discounts change often. Always check the [CKA page](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/) and [CKS page](https://training.linuxfoundation.org/certification/certified-kubernetes-security-specialist/) before you buy.

Each exam is split into **domains** with fixed weights. The weight tells you roughly what share of the points comes from that area, so it should shape where you spend your practice time:

| CKA domain | Weight | | CKS domain | Weight |
|------------|--------|-|------------|--------|
| Troubleshooting | 30% | | Minimize Microservice Vulnerabilities | 20% |
| Cluster Architecture, Installation & Configuration | 25% | | Supply Chain Security | 20% |
| Services & Networking | 20% | | Monitoring, Logging & Runtime Security | 20% |
| Workloads & Scheduling | 15% | | Cluster Setup | 15% |
| Storage | 10% | | Cluster Hardening | 15% |
| | | | System Hardening | 10% |

The official curriculum files live in the [cncf/curriculum](https://github.com/cncf/curriculum) repository. (The CKA PDF spells one domain "Servicing and Networking"; the LF web page says "Services & Networking", which is what this course uses.) Modules [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) and [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md) go through every competency in detail.

Two optional, easier certifications sometimes come up:

- **KCNA** (Kubernetes and Cloud Native Associate) is a 90-minute multiple-choice exam at beginner level. It is a reasonable confidence check after Level 1, but it is not required for anything.
- **KCSA** (Kubernetes and Cloud Native Security Associate) is a 90-minute multiple-choice security exam. It is also optional. The LF does **not** require it before the CKS; the CKS only requires a passed CKA.

One more detail that older guides miss: since mid-2026 the LF's CARE program renews a CKA you have held before when you pass or renew the CKS. Module [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md) covers certification planning in more depth.

> **Updated from the source guide:** the guide's "Exam Survival Protocol" tells you to run `kubectl config use-context` at the start of every task. In the current exam, each task instead tells you to `ssh` to a specific host, where `kubectl`, the `k` alias and completion are ready. You still run any `use-context` command a task shows you. Module [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) teaches the current workflow.

## Learning paths

There are three main ways through the course. Pick one after the self-assessment in the next section, not before.

```mermaid
flowchart TD
    S["Self-assessment<br/>(next section)"] --> Q1{"Block A<br/>4 or more?"}
    Q1 -- no --> P1["Path 1: Complete beginner<br/>start at 0.01"]
    Q1 -- yes --> Q2{"Block B<br/>4 or more?"}
    Q2 -- no --> P2["Path 2: Knows Docker<br/>0.05, then Level 1 at speed"]
    Q2 -- yes --> Q3{"Block C 4 or more<br/>AND CKA passed?"}
    Q3 -- no --> P2b["CKA candidate: Level 2<br/>(see the routing table)"]
    Q3 -- yes --> P3["Path 3: Admin to CKS<br/>start at 3.00"]
```

### Path 1 — Complete beginner

You have never built a container or used `kubectl`. Do everything, in order:

1. Level 0: [0.01](../level-0-foundations/0.01-linux-command-line.md) → [0.02](../level-0-foundations/0.02-networking-fundamentals.md) → [0.03](../level-0-foundations/0.03-containers.md) → [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md) → [0.05](../level-0-foundations/0.05-lab-setup.md). Do not skip Linux and networking. In Level 2 you will edit files with `vim` over `ssh`, read `journalctl` output and debug DNS, and those skills come from here.
2. Level 1: [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md) through [1.11](../level-1-fundamentals/1.11-project-deploy-a-real-app.md). The 1.11 capstone is your gate: if you can finish it without the solution, you are ready for Level 2.
3. Level 2: [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) through [2.16](../level-2-cka/2.16-cka-mock-exam.md), then read [4.01](../level-4-beyond/4.01-exam-day-playbook.md) and sit the CKA.
4. Level 3: [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md) through [3.16](../level-3-cks/3.16-cks-mock-exam.md), re-read 4.01, and sit the CKS.
5. Keep [4.02 — Study roadmap](../level-4-beyond/4.02-study-roadmap.md) open from day one as your progress checklist, and read [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md) at the end.

### Path 2 — Knows Docker

You build and run containers at work or in projects, and maybe you have run `kubectl get pods`. You do not need to read Level 0 in full, but you do need its lab setup, and you must be honest about gaps:

1. For each of 0.01–0.04, answer that module's "Check your understanding" questions. If you miss more than two in a module, do the whole module. Linux (0.01) is the one most "Docker people" find they need.
2. Do [0.05 — Lab setup](../level-0-foundations/0.05-lab-setup.md) fully. Everyone needs the same kind cluster so that the labs match.
3. Do Level 1 at speed: skim the prose you already know, but **do every hands-on lab and every practice challenge**. The capstone [1.11](../level-1-fundamentals/1.11-project-deploy-a-real-app.md) is mandatory.
4. Continue with Level 2 and Level 3 as in Path 1.

If you scored 4 or more in Block B as well, you can start at [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) after building the VMs in 0.05. Do the 1.11 capstone first as a test. If it takes you more than about three hours, go back and do Level 1 at speed.

### Path 3 — Already an administrator, going for the CKS

You have passed the CKA. The CKS builds directly on CKA skills, and the exam will not wait while you look up how to edit a static pod manifest.

1. Make sure you have the three kubeadm VMs from [0.05](../level-0-foundations/0.05-lab-setup.md) and [2.02](../level-2-cka/2.02-building-a-cluster-with-kubeadm.md). Most CKS labs change the API server, the kubelet or the node OS, so kind is not enough for them.
2. Refresh [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) (shell setup), [2.03](../level-2-cka/2.03-authentication-rbac.md) (RBAC), [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md) (etcd) and [2.12](../level-2-cka/2.12-network-policies.md) (NetworkPolicies). CKS tasks assume all four.
3. Work through [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md) to [3.16](../level-3-cks/3.16-cks-mock-exam.md) in order.

If you scored 4 or more in Block C but have **not** passed the CKA yet, you are not on Path 3 yet. Take the [CKA mock exam (2.16)](../level-2-cka/2.16-cka-mock-exam.md) cold, under the 2-hour timer. The domains where you lose points tell you which Level 2 modules to work through before you book the CKA.

## Self-assessment: where should you start?

Fifteen questions in three blocks of five. **Block A** checks the foundations (Linux, networking, containers, YAML). **Block B** checks everyday Kubernetes use. **Block C** checks CKA-level administration.

How to score yourself honestly:

- Answer each question in your notebook or on paper **before** opening the answer.
- Give yourself 1 point only if you answered without looking anything up **and** your answer matches the explanation. "I think so", half-right and lucky guesses score 0.
- Do not worry about a low score. The point is to find your starting module, not to pass a test. Blocks B and C will be hard for most readers, and that is expected.

A printable scorecard is in [`labs/0.00/self-assessment-scorecard.md`](../labs/0.00/self-assessment-scorecard.md).

### Block A — Foundations

**Q1.** On a Linux server that uses systemd, which command shows the last 50 log lines of the `kubelet` service?

- a) `cat /var/log/kubelet`
- b) `journalctl -u kubelet -n 50`
- c) `systemctl logs kubelet`
- d) `tail -50 /etc/kubelet`

<details><summary>Answer</summary>

**b.** `journalctl` reads the systemd journal; `-u kubelet` filters to one unit (service) and `-n 50` limits the output to the last 50 lines. There is no `systemctl logs` subcommand, and services managed by systemd usually log to the journal rather than to a file under `/var/log`. `systemctl status kubelet` also shows a few recent lines, but not 50. Review: [0.01](../level-0-foundations/0.01-linux-command-line.md).

</details>

**Q2.** `ls -l` prints `-rw-r----- 1 root ssl-cert 1679 Nov 20 10:02 key.pem`. Can a user `alice`, who is not in the `ssl-cert` group, read the file? What changes after `sudo chmod 600 key.pem`?

<details><summary>Answer</summary>

**No.** The permission string splits into owner `rw-`, group `r--` and others `---`. `alice` is neither the owner (`root`) nor in the group (`ssl-cert`), so she falls under "others", who have no permissions. After `chmod 600` (owner `rw-` = 4+2 = 6, group 0, others 0), members of `ssl-cert` also lose read access, and only `root` can read and write the file. Private keys in `/etc/kubernetes/pki` follow this pattern. Review: [0.01](../level-0-foundations/0.01-linux-command-line.md).

</details>

**Q3.** A cluster's pod network is `10.244.0.0/16`. How many IP addresses does that range contain, and is `10.245.0.7` inside it?

<details><summary>Answer</summary>

**65,536 addresses, and no.** `/16` means the first 16 bits (the first two numbers, `10.244`) are fixed and the remaining 16 bits vary, giving 2^16 = 65,536 addresses from `10.244.0.0` to `10.244.255.255`. `10.245.0.7` has a different second number, so it is outside. Pod and Service ranges that overlap your home network are a classic cause of broken clusters. Review: [0.02](../level-0-foundations/0.02-networking-fundamentals.md).

</details>

**Q4.** What does `docker run -d -p 8080:80 nginx:1.30` do? Which port do you open in your browser, and what is the difference between `nginx:1.30` and the thing that is now running?

<details><summary>Answer</summary>

It starts a new **container** in the background (`-d`, detached) from the **image** `nginx:1.30`, and forwards port **8080 on your computer** to port **80 inside the container** (`-p HOST:CONTAINER`). You browse to `http://localhost:8080`. The image is the read-only template (files plus metadata); the container is one running instance of it, with its own writable layer and processes. You can start many containers from one image. Review: [0.03](../level-0-foundations/0.03-containers.md).

</details>

**Q5.** Spot the bug. `kubectl apply` rejects this manifest. Why?

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  containers:
    name: web
    image: nginx:1.30
```

<details><summary>Answer</summary>

`containers` must be a **list** (a YAML sequence), but here it is a **map**. Each list item starts with `- `. The fix:

```yaml
spec:
  containers:
  - name: web          # the dash starts list item number one
    image: nginx:1.30
```

The YAML itself is valid; it has the wrong shape for a Pod, so the API refuses it. Telling maps and lists apart at a glance is the most useful YAML skill for the exams. Review: [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md).

</details>

### Block B — Kubernetes user

**Q6.** A Deployment named `web` has `replicas: 3`. You delete one of its pods with `kubectl delete pod`. What happens? What would happen to a pod you had created directly with `kubectl run`?

<details><summary>Answer</summary>

The Deployment's **ReplicaSet** notices that only 2 of the desired 3 pods exist and creates a new one within seconds, with a new name. That is the reconciliation loop at work: the cluster keeps pulling the actual state back to the desired state. A pod created directly with `kubectl run` has no controller watching it, so once deleted it is gone for good. Review: [1.03](../level-1-fundamentals/1.03-pods.md), [1.05](../level-1-fundamentals/1.05-deployments-and-rollouts.md).

</details>

**Q7.** Service `web` has `selector: {app: web}`. The pods you want it to reach are labeled `app: frontend`. What does `kubectl get endpointslice -l kubernetes.io/service-name=web` show, and what happens when a client connects to the Service?

<details><summary>Answer</summary>

The EndpointSlice has **no endpoints**, because no pod carries the label `app: web`. The Service still has its ClusterIP and DNS name, but nothing is behind it, so connections fail (typically "connection refused" or a timeout, depending on the setup). Fix either the Service selector or the pod labels so that they match. "The Service has no endpoints" is one of the most common troubleshooting findings on the CKA. Review: [1.04](../level-1-fundamentals/1.04-labels-selectors-namespaces.md), [1.06](../level-1-fundamentals/1.06-services-and-dns.md).

</details>

**Q8.** Write one command that **prints** the YAML for a Deployment named `api` with image `nginx:1.30` and 3 replicas, **without creating it**.

<details><summary>Answer</summary>

```bash
kubectl create deployment api --image=nginx:1.30 --replicas=3 --dry-run=client -o yaml
```

`--dry-run=client` builds the object locally without sending it to the cluster, and `-o yaml` prints it. Redirect it to a file (`> api.yaml`), edit it, then run `kubectl apply -f api.yaml`. This is the standard way to start a manifest in the exam, because typing YAML from scratch is slow and error-prone. Review: [1.02](../level-1-fundamentals/1.02-kubectl-and-your-first-cluster.md).

</details>

**Q9.** True or false: Kubernetes Secrets are encrypted by default, because their values are base64-encoded.

<details><summary>Answer</summary>

**False.** base64 is an **encoding** that anyone can reverse with `base64 -d`; it is not encryption. By default, Secrets are stored unencrypted in **etcd**, the cluster's database. Encryption at rest has to be configured on the API server, which is a CKS topic. Access to Secrets is controlled with RBAC. Review: [1.07](../level-1-fundamentals/1.07-configmaps-and-secrets.md); deep dive in [3.09](../level-3-cks/3.09-secrets-encryption-at-rest.md).

</details>

**Q10.** A pod's status is `CrashLoopBackOff`. Name the two commands you would run first and what each one tells you.

<details><summary>Answer</summary>

```bash
kubectl describe pod <name>        # events, Last State, Reason (e.g. Error, OOMKilled), Exit Code, restart count
kubectl logs <name> --previous     # the output of the container instance that just crashed
```

`CrashLoopBackOff` means the container starts, exits, and Kubernetes waits longer and longer before restarting it. `describe` tells you **how** it died (exit code 137 together with `OOMKilled` means the memory limit was hit; exit code 1 usually means an application error). The logs of the previous instance usually tell you **why**. Plain `kubectl logs` may show the new, still-starting instance, with nothing useful in it yet. Review: [1.03](../level-1-fundamentals/1.03-pods.md), [1.10](../level-1-fundamentals/1.10-health-resources-and-app-reliability.md).

</details>

### Block C — Administrator (CKA level)

**Q11.** On a kubeadm control-plane node, `kube-apiserver` runs as a pod, but there is no Deployment for it. Where is it defined, and which component starts it?

<details><summary>Answer</summary>

It is a **static pod**, defined in `/etc/kubernetes/manifests/kube-apiserver.yaml`. The **kubelet** on that node watches that directory (its `staticPodPath`) and runs every manifest it finds there, without involving the scheduler. Edit the file and the kubelet restarts the API server. That is also why backups of these files must go to `/tmp/` or `/root/`, never into the manifests directory itself. Review: [2.01](../level-2-cka/2.01-cluster-architecture.md).

</details>

**Q12.** Which tool and subcommand take an etcd snapshot, and which tool restores it on etcd 3.6 or newer?

<details><summary>Answer</summary>

`etcdctl snapshot save <file>`, with `--endpoints`, `--cacert`, `--cert` and `--key` pointing at the etcd certificates (you copy the paths from the etcd static pod manifest). For status and restore, use **`etcdutl`**: `etcdutl snapshot status <file>` and `etcdutl snapshot restore <file> --data-dir <new-dir>`. The `etcdctl snapshot status` and `snapshot restore` subcommands were removed in etcd v3.6.0, and kubeadm 1.37 deploys etcd 3.7. Many older guides and question banks still show the removed commands. Review: [2.05](../level-2-cka/2.05-etcd-backup-and-restore.md).

</details>

**Q13.** You must upgrade a kubeadm cluster with one control plane and two workers from v1.36 to v1.37. Put these steps in the right order:

- (a) `sudo kubeadm upgrade apply v1.37.x` on the control plane
- (b) change the pkgs.k8s.io apt repository from `v1.36` to `v1.37` and run `apt-get update`
- (c) on each worker, one at a time: upgrade the `kubeadm` package, `sudo kubeadm upgrade node`, drain it, upgrade `kubelet` and `kubectl`, restart the kubelet, uncordon
- (d) upgrade the `kubeadm` package on the control plane and run `sudo kubeadm upgrade plan`
- (e) drain the control plane, upgrade `kubelet` and `kubectl` there, restart the kubelet, uncordon

<details><summary>Answer</summary>

**b → d → a → e → c.** The control plane always goes first. Inside (c), the order follows the official kubeadm upgrade guide: the new `kubeadm` and `kubeadm upgrade node` first, then drain just before the kubelet itself is replaced. The Kubernetes package repositories are split by minor version, so without (b) the new version does not appear in `apt-cache madison` at all, and (b) has to be repeated on every worker before its own upgrade. Upgrading the kubelets first would break the version skew policy, under which a kubelet must never be newer than the API server. Review: [2.04](../level-2-cka/2.04-cluster-upgrades-and-node-maintenance.md).

</details>

**Q14.** Write a command that checks whether the ServiceAccount `app` in namespace `dev` may list Secrets in `dev`. Then explain the difference between a Role and a ClusterRole.

<details><summary>Answer</summary>

```bash
kubectl auth can-i list secrets -n dev --as=system:serviceaccount:dev:app
```

It prints `yes` or `no`. A **Role** grants permissions inside one namespace. A **ClusterRole** is not namespaced: bound with a ClusterRoleBinding, it grants its permissions across the whole cluster (including cluster-scoped resources such as nodes); bound with a RoleBinding, it grants them only inside that RoleBinding's namespace, which lets you reuse one role definition in many namespaces. Review: [2.03](../level-2-cka/2.03-authentication-rbac.md).

</details>

**Q15.** What does this policy do, and when would it silently do nothing?

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny
  namespace: prod
spec:
  podSelector: {}
  policyTypes:
  - Ingress
```

<details><summary>Answer</summary>

`podSelector: {}` selects **every pod in `prod`**, and `policyTypes: [Ingress]` with no `ingress` rules allows no incoming traffic. Result: all **incoming** connections to pods in `prod` are blocked; **outgoing** traffic is not affected, because Egress is not listed. The policy does nothing if the cluster's network plugin (CNI) does not enforce NetworkPolicy. Flannel alone does not, while Calico, Cilium and kind's default kindnet (since kind v0.24.0) do. Kubernetes accepts the object either way, so nothing warns you. Review: [2.12](../level-2-cka/2.12-network-policies.md).

</details>

### Find your starting module

Add up each block separately (each block is out of 5), then use the first row that matches:

| Your result | Path | Start at |
|-------------|------|----------|
| Block A is 3 or less | Path 1 — Complete beginner | [0.01 — Linux command line](../level-0-foundations/0.01-linux-command-line.md) |
| Block A 4+, Block B 3 or less | Path 2 — Knows Docker | Self-check 0.01–0.04, then [0.05](../level-0-foundations/0.05-lab-setup.md), then [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md) |
| Blocks A and B 4+, Block C 3 or less | Path 2, starting at Level 2 | [0.05](../level-0-foundations/0.05-lab-setup.md) (kind and VMs), capstone [1.11](../level-1-fundamentals/1.11-project-deploy-a-real-app.md) as a test, then [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md) |
| All blocks 4+, CKA **not** passed | CKA candidate | Mock exam [2.16](../level-2-cka/2.16-cka-mock-exam.md) cold, then the Level 2 modules for your weakest domains |
| All blocks 4+, CKA passed | Path 3 — Admin to CKS | [3.00 — CKS exam and security mindset](../level-3-cks/3.00-cks-exam-and-security-mindset.md) |

Then, for **every question you scored 0 on**, add the module named in its answer to a "review list" in your notebook, even if your path skips that level. A 0 on Q1 is a reason to read 0.01 even if you start in Level 2.

Retake the assessment when you finish each level. Questions you could not answer today should become easy, which is a good sign that the study habits below are working.

## How to study

The CKA and CKS do not test whether you have *read* about Kubernetes. They test whether you can *do* things on a live cluster, quickly, under a timer that never pauses. Your study method has to build that kind of skill, which is why the course is built around a few habits. None of them is complicated, but skipping them is the most common reason people who "read everything" still fail.

### Habit 1: type commands, do not paste them

Every command in this course is meant to be typed by you, at least the first time you meet it.

Why it matters:

- **Your hands learn the syntax.** `kubectl create deployment api --image=nginx:1.30 --replicas=3 --dry-run=client -o yaml` feels long the first time. After you have typed it twenty times, it comes out without thinking, and that speed is what buys you time in the exam.
- **You notice details.** When you paste, you never notice that it is `--dry-run=client`, not `--dry-run`, or that a flag has two dashes. When you type, you do.
- **Mistakes become lessons.** A typo gives you a real error message to read, and reading error messages is half of troubleshooting, which is 30% of the CKA.

Two sensible exceptions: long download URLs, and big manifests that a module explicitly marks as "copy this file". Even then, read every line before you run it. Never paste a command you could not explain.

In the exam, copy and paste do work, but differently from your computer: in the terminal it is **Ctrl+Shift+C** and **Ctrl+Shift+V**. You will practise this in [2.00](../level-2-cka/2.00-cka-exam-and-shell-setup.md).

### Habit 2: keep a lab notebook

A **lab notebook** is a set of plain-text notes in which you record, for every study session, what you did, what broke, and how you fixed it. Keep it as Markdown files in one folder (you create it in this module's lab). A template is in [`labs/0.00/notebook-template.md`](../labs/0.00/notebook-template.md).

What goes in it:

- The **goal** of the session in one sentence.
- Every command that surprised you, with what you expected and what happened.
- Every **error**: the exact error text, the cause, and the fix. Over weeks this becomes your personal troubleshooting guide, written in your own words, for exactly the mistakes you tend to make.
- New terms, in your own words. Each one becomes a flashcard (Habit 3).
- Where to pick up next time, so the next session starts in two minutes instead of twenty.

Engineers keep notes like this in real jobs, too, in incident reports and runbooks. If you know git, make the notebook folder a repository and commit after every session. That gives you a visible streak, and your notebook can later become part of your portfolio (see [4.03](../level-4-beyond/4.03-production-kubernetes-and-career.md)).

### Habit 3: spaced repetition

**Spaced repetition** means reviewing a fact just before you would forget it, at growing intervals: for example after 1 day, then 3 days, a week, two weeks, a month. Each successful recall pushes the next review further out. Ten focused minutes a day of this beats a three-hour cram on Sunday.

How to use it in this course:

- At the end of each module, turn the **Key takeaways** and the terms from your notebook into flashcards. Good cards are small and specific: "Where are static pod manifests on a kubeadm node?" rather than "Explain static pods".
- Make cards for **commands** too: front "Print YAML for a Deployment without creating it", back the command.
- Use any tool that schedules reviews for you. [Anki](https://apps.ankiweb.net/) is a widely used flashcard app whose desktop version is free and open source; a paper box with sections for "today", "in 3 days", "next week" and so on (the Leitner system) works as well.
- Review your cards **before** starting new material in each session.

### Habit 4: test yourself before you look

Every module ends with questions and challenges whose answers are hidden. Always answer first, in your head or in the notebook, and only then open the answer. Recalling something, even imperfectly, strengthens memory far more than re-reading it.

The strongest version of this: a few days after finishing a module, redo its lab **from memory**, with the module closed. Whatever you cannot do, go back and read again. That gap is exactly what the exam would have found.

### Habit 5: break things on purpose

Troubleshooting is the largest CKA domain (30%). The only way to get good at it is to see many broken clusters. When a lab works, break it: change a label, mistype an image, stop the kubelet, add a wrong flag to the API server. Then fix it, using only the symptoms. Levels 2–3 have whole modules of break-fix scenarios ([2.15](../level-2-cka/2.15-troubleshooting-labs.md) is the main one), but you can start doing this in Level 1. Breaking things on your own lab cluster is safe, and doing it a lot is what makes you good at fixing them.

### Habit 6: learn your way around the official docs

During the exam you may open a short list of documentation sites in the exam browser, mainly [kubernetes.io/docs](https://kubernetes.io/docs/home/), plus [helm.sh/docs](https://helm.sh/docs/) and the [Gateway API docs](https://gateway-api.sigs.k8s.io/) for the CKA, and a few security project sites for the CKS. Sites such as GitHub or Stack Overflow are **not** allowed. So, while you study, look things up on kubernetes.io first, and notice where useful pages live. Every module's "Further reading" section links only official pages for this reason.

### A sample week

Here is one way to fit the habits into roughly 10 hours a week. Adjust the days, not the ingredients.

| Day | Session | What you do |
|-----|---------|-------------|
| Mon | 2 h | Flashcards (10 min), new module: read and type along with the concept sections |
| Tue | 20 min | Flashcards only |
| Wed | 2.5 h | Flashcards, the module's hands-on lab, notebook entry |
| Thu | 20 min | Flashcards only |
| Fri | 2 h | Flashcards, "Check your understanding" and practice challenges |
| Sat | 2.5 h | Redo last week's lab from memory, break-fix practice, write new cards |
| Sun | — | Rest. Memory consolidates when you are not studying. |

## Time budget

These are estimates for a learner working through the material carefully, including labs and practice challenges. Your own speed depends on what you already know and how much time you spend debugging, which is time well spent.

| Part | Modules | Estimated hours |
|------|---------|-----------------|
| Level 0 — Foundations | 5 | 20–30 h (less if you already use Linux daily) |
| Level 1 — Fundamentals | 11 | 35–50 h |
| Level 2 — CKA | 17 | 70–90 h, including the mock exam and simulator practice |
| Level 3 — CKS | 17 | 60–80 h, including the mock exam |
| Level 4 — Exam strategy & beyond | 3 | 12–16 h |

Totals per path:

| Path | Roughly |
|------|---------|
| Path 1 — Complete beginner, through CKS | 200–265 h |
| Path 2 — Knows Docker, through CKS | 160–220 h |
| Path 3 — Admin to CKS | 70–100 h |

Turning hours into weeks gives three typical schedules. Module [4.02 — Study roadmap](../level-4-beyond/4.02-study-roadmap.md) turns each one into a week-by-week plan with milestones:

| Schedule | Weekly effort | Length | Who it fits |
|----------|---------------|--------|-------------|
| Standard | 12–15 h | 18 weeks: a 6-week pre-track for Levels 0–1, then the source guide's 12-week CKA → CKS roadmap (CKA after week 6 of it, CKS after week 12) | Full-time students, or anyone with long evenings free |
| Part-time | 8–10 h | 24 weeks | Learners with a job or a full school timetable |
| Fast track | 15–20 h | 6 weeks, Levels 2–3 only | Experienced administrators who already do most of Level 2 at work |

Three practical points about timing:

- **Plan in weeks, measure in milestones.** "Finished 1.11 without looking at the solution" tells you more than "studied 40 hours".
- **Consistency beats intensity.** Five sessions a week with a few days' break in between is much better for memory than one 10-hour Saturday.
- **Buy the exam at the right time.** A registration gives you 12 months to schedule and take the exam (including the retake), and you can book a slot at most 90 days ahead. A good moment to buy the CKA is when you start Level 2. Book the actual date once you finish the [2.16 mock exam](../level-2-cka/2.16-cka-mock-exam.md) comfortably inside the 2 hours.

## What hardware you need

Kubernetes is several programs working together, and a practice cluster needs real memory. What you can run locally decides **where** you do each lab, not **whether** you can do the course: everything has a browser or cloud fallback.

Two terms in the table below need a word first. **"Logical CPUs"** counts what the operating system sees, which is usually twice the number of physical cores on CPUs with hyper-threading or SMT. **Hardware virtualization** (Intel VT-x, AMD-V, or the virtualization extensions on Apple silicon) is a CPU feature that lets your computer run virtual machines efficiently. On some Windows PCs it is switched off in the firmware (BIOS/UEFI) settings and has to be enabled once.

### The three lab tiers

| | Tier 3 — Browser only | Tier 2 — kind on your computer | Tier 1 — Full local lab |
|---|---|---|---|
| RAM | Any | 8 GB | 16 GB or more |
| Logical CPUs | Any | 4 | 8 or more |
| Free disk | Little | 40 GB | 100 GB |
| Hardware virtualization | Not needed | Needed (Docker Desktop and WSL2 use it) | Needed |
| Levels 0–1 | Killercoda playgrounds | kind ✅ | kind ✅ |
| Levels 2–3 node-level labs ⚠️ | Killercoda, or cloud VMs | Killercoda, or cloud VMs | Three local VMs |
| Comfort | You depend on 1-hour free sessions | Most labs run locally | Everything runs locally |

These thresholds are this course's recommendations, built from the official numbers: Docker Desktop on Windows needs 8 GB of system RAM; kind's documentation recommends at least 8 GB of memory, both for Docker Desktop and when running under WSL2; and kubeadm needs at least 2 GB of RAM and 2 CPUs on a control-plane machine. The pre-flight lab below tells you which tier your machine is in. Your machine is in a tier only if it meets **every** row of that column. If one number falls short (for example 12 GB of RAM with 8 CPUs), plan with the lower tier: kind runs comfortably, but three VMs plus your desktop will be tight.

### The virtual machines for Levels 2–3

Levels 2 and 3 include labs that kind cannot fully reproduce: installing a cluster with kubeadm, upgrading it, restoring etcd, breaking and fixing the kubelet, CIS hardening, AppArmor, encryption at rest, audit logging and Falco. These labs use three Ubuntu 24.04 VMs. Approximate sizes (module [0.05](../level-0-foundations/0.05-lab-setup.md) gives the exact commands):

| VM | vCPU | RAM | Disk |
|----|------|-----|------|
| `controlplane` | 2 | 4 GB | 20 GB |
| `worker-1` | 2 | 2–4 GB | 20 GB |
| `worker-2` | 2 | 2–4 GB | 20 GB |

That is 8–12 GB of RAM for the VMs alone, which is why Tier 1 asks for 16 GB. You do not run kind and the VMs at the same time. Two workers are needed, not one: several labs (for example spreading copies of an app across different nodes, or draining one worker while the other keeps the apps running) need two workers that can run applications, because the control-plane node does not run normal workloads by default.

### Notes per operating system

**Windows 11 (or Windows 10).** You will run Linux tools inside WSL2 (Windows Subsystem for Linux), which runs a real Linux kernel in a lightweight VM. WSL2 needs Windows 10 version 2004 or later, or Windows 11. Things to know before 0.05:

- Docker's current requirements page for **Docker Desktop** lists Windows 11 Pro, Enterprise or Education version 23H2 (build 22631) or later (or Windows 10 22H2, build 19045), 8 GB of RAM, and hardware virtualization enabled in the firmware. Docker Desktop is free for personal use, education and small businesses (fewer than 250 employees and less than $10 million in annual revenue).
- On **Windows 11 Home**, or if you prefer not to use Docker Desktop, you can install Docker Engine directly inside your WSL2 Ubuntu. Module 0.05 shows both options.
- By default WSL2 may use up to **50% of your RAM**. On a computer with 16 GB of RAM that is 8 GB for all of Linux, including kind. You can change this in the WSL Settings app or in `%UserProfile%\.wslconfig`; 0.05 explains when to.
- For the VMs, the course's main option is **Multipass**, Canonical's tool for creating Ubuntu VMs with one command (0.05 also covers Vagrant with VirtualBox, and cloud VMs). Multipass 1.17 and later uses a new Windows driver that works on every Windows edition, including Home.

**macOS.** Docker Desktop supports the current major macOS release and the two before it, on both Apple silicon and Intel Macs. kind's node images are published for both `amd64` (Intel/AMD) and `arm64` (Apple silicon), so kind works on any recent Mac. Multipass, which needs macOS 14 or later, runs the Ubuntu VMs. An 8 GB Mac is a Tier 2 machine: fine for Levels 0–1, tight for three VMs.

**Linux.** The easiest platform for this course. Docker Engine runs natively, so kind needs no extra VM layer, and Multipass installs with `snap`. Use a current, 64-bit distribution.

**Chromebooks, tablets, very old computers.** Use Tier 3: [Killercoda](https://killercoda.com/) in the browser (free sessions last 1 hour), plus three small cloud VMs from any provider for the node-level labs. If you rent cloud VMs, stop them when you are not studying and set a billing alert. Old tutorials sometimes recommend "Play with Kubernetes"; that service has been retired and is no longer available.

### Hardware for the exam itself

You take the exams at home, on your own computer, through the secure browser of PSI, the company that runs the online proctoring for the Linux Foundation. You do not need a powerful machine, but you do need, according to the Linux Foundation: one active monitor (no dual screens; 15 inches or more at 1080p recommended), a webcam you can move for the room scan, a microphone, a reliable internet connection (wired preferred), and administrator rights to install and close programs. The exam cannot be taken from inside a virtual machine, and the LF advises against work-provided computers, which often block the secure browser. You can run PSI's official system check at any time; [4.01](../level-4-beyond/4.01-exam-day-playbook.md) walks through exam-day preparation.

## Hands-on lab: Pre-flight check and your lab notebook

**Scenario.** Before installing anything, you need to know what your computer can do, so that module 0.05 sets up the right lab for you and you do not lose an evening to a cluster that cannot fit in memory. In this lab you check your operating system, CPU architecture, CPU count, RAM, free disk and hardware virtualization using only built-in commands, look up the current Kubernetes version the same way the course does, decide your lab tier, and create the lab notebook you will use for the rest of the course. Nothing is installed, and the notebook folder is the only thing the lab creates.

Each step has three variants. Use the one for your system:

- **Windows:** open the **Terminal** app (or **Windows PowerShell** from the Start menu). Commands run in PowerShell.
- **macOS:** open **Terminal** (Applications → Utilities). Your shell is `zsh`.
- **Linux:** open your terminal emulator. Your shell is usually `bash`.

If you already use WSL2 on Windows, still run the Windows variant: inside WSL2 you only see the WSL virtual machine, not your whole computer.

Remember Habit 1: type the commands.

### Step 1: Identify your operating system and CPU architecture

**What and why.** Docker Desktop and WSL2 have minimum OS versions, and every download in 0.05 comes in an `amd64` (Intel/AMD, also called `x86_64`) or `arm64` (Apple silicon and other ARM computers, also called `aarch64`) build. Downloading the wrong one gives a confusing "exec format error" later.

Windows:

```powershell
# on your computer (PowerShell)
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, BuildNumber, OSArchitecture
$env:PROCESSOR_ARCHITECTURE
```

Expected output (your values will differ):

```text
Caption                  BuildNumber OSArchitecture
-------                  ----------- --------------
Microsoft Windows 11 Pro 26100       64-bit

AMD64
```

macOS:

```bash
# on your computer
sw_vers
uname -m
```

Expected output:

```text
ProductName:		macOS
ProductVersion:		26.1
BuildVersion:		25B78
arm64
```

Linux:

```bash
# on your computer
grep PRETTY_NAME /etc/os-release
uname -m
```

Expected output:

```text
PRETTY_NAME="Ubuntu 24.04.3 LTS"
x86_64
```

Write down: OS name and version, and architecture (`AMD64`/`x86_64` = **amd64**; `arm64`/`aarch64` = **arm64**).

**If it doesn't work:** on Windows, if `Get-CimInstance` is "not recognized", you are probably in the old Command Prompt (`cmd.exe`); type `powershell` and press Enter, then try again. On Windows, a build number below 22631 does not meet Docker Desktop's current minimum for Windows 11; run Windows Update before 0.05, or plan to use Docker Engine inside WSL2.

### Step 2: Count CPUs and RAM

**What and why.** RAM is the resource that decides your tier. A 3-node kind cluster with a few apps uses several gigabytes, and the Level 2–3 VMs need 8–12 GB on their own.

Windows:

```powershell
# on your computer (PowerShell)
Get-CimInstance Win32_ComputerSystem | Select-Object NumberOfLogicalProcessors, TotalPhysicalMemory
[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
```

Expected output:

```text
NumberOfLogicalProcessors TotalPhysicalMemory
------------------------- -------------------
                        8         17005420544

16
```

The first command prints RAM in bytes; the second converts it to gigabytes (`1GB` is a PowerShell shorthand for 1,073,741,824 bytes).

macOS:

```bash
# on your computer
sysctl -n hw.ncpu
echo $(( $(sysctl -n hw.memsize) / 1024 / 1024 / 1024 ))
```

Expected output:

```text
8
16
```

Linux:

```bash
# on your computer
nproc
free -h
```

Expected output:

```text
8
               total        used        free      shared  buff/cache   available
Mem:            15Gi       3.1Gi       8.2Gi       120Mi       4.2Gi        12Gi
Swap:          4.0Gi          0B       4.0Gi
```

`free -h` shows `15Gi` on a "16 GB" machine. That is normal: part of the memory is reserved by the firmware, the kernel and integrated graphics, so the operating system never sees the full amount (`Gi` means 2^30 bytes, the same unit RAM sizes are sold in). Count it as 16 GB.

**If it doesn't work:** you can also read these numbers from the graphical tools: Task Manager → Performance on Windows, Apple menu → About This Mac on macOS, or your system settings on Linux.

### Step 3: Check free disk space

**What and why.** Container images, kind node images and VM disks add up quickly: plan for about 40 GB free for Tier 2 and 100 GB for Tier 1.

Windows:

```powershell
# on your computer (PowerShell)
Get-PSDrive C
```

Expected output (look at the `Free (GB)` column):

```text
Name           Used (GB)     Free (GB) Provider      Root               CurrentLocation
----           ---------     --------- --------      ----               ---------------
C                 310.52        165.91 FileSystem    C:\                     Users\alex
```

macOS and Linux:

```bash
# on your computer
df -h ~
```

Expected output (look at the `Avail` column):

```text
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme0n1p2  468G  121G  324G  28% /
```

On macOS the columns are named slightly differently (`Size Used Avail Capacity ...`), but `Avail` is there too.

**If it doesn't work:** if free space is below 40 GB, clean up before 0.05, or plan to keep VM disks on an external SSD.

### Step 4: Check hardware virtualization

**What and why.** WSL2, Docker Desktop, Multipass and VirtualBox all need the CPU's virtualization feature. If it is switched off, they fail with errors that do not always say so clearly.

Windows:

```powershell
# on your computer (PowerShell)
Get-CimInstance Win32_ComputerSystem | Select-Object HypervisorPresent
Get-CimInstance Win32_Processor | Select-Object Name, VirtualizationFirmwareEnabled
```

Expected output, either of these two cases means "yes":

```text
HypervisorPresent
-----------------
             True

Name                                       VirtualizationFirmwareEnabled
----                                       -----------------------------
Intel(R) Core(TM) i7-1260P                                         False
```

```text
HypervisorPresent
-----------------
            False

Name                                       VirtualizationFirmwareEnabled
----                                       -----------------------------
Intel(R) Core(TM) i7-1260P                                          True
```

How to read it: if `HypervisorPresent` is `True`, a hypervisor (for example WSL2 or Hyper-V) is already running, so virtualization is enabled. In that case Windows reports `VirtualizationFirmwareEnabled` as `False` even though it is on, which confuses many people. If `HypervisorPresent` is `False`, then `VirtualizationFirmwareEnabled` must be `True`. If **both** are `False`, virtualization is switched off in the firmware.

macOS:

```bash
# on your computer
sysctl kern.hv_support
```

Expected output (`1` means supported):

```text
kern.hv_support: 1
```

Linux:

```bash
# on your computer
grep -cE '(vmx|svm)' /proc/cpuinfo
ls -l /dev/kvm
```

Expected output (any number above 0 is good; `vmx` is Intel's CPU flag, `svm` is AMD's; `/dev/kvm` is the kernel's virtualization device):

```text
8
crw-rw----+ 1 root kvm 10, 232 Nov 28 09:14 /dev/kvm
```

**If it doesn't work:** on Windows with both values `False`, restart into the firmware setup (Settings → System → Recovery → Advanced startup → Restart now → Troubleshoot → Advanced options → UEFI Firmware Settings) and enable the option usually called "Intel Virtualization Technology", "VT-x", "SVM Mode" or "AMD-V". The exact menu differs per manufacturer, so search your computer model's manual. On Linux, `0` together with "No such file or directory" for `/dev/kvm` means the same, or that your Linux itself runs inside a VM without nested virtualization. On ARM-based Linux machines the `grep` prints 0 even when virtualization works, so rely on `/dev/kvm`.

### Step 5 (Windows only): Check whether WSL is already installed

**What and why.** You will install WSL2 in 0.05. Checking now tells you whether that step is an install or an update.

```powershell
# on your computer (PowerShell)
wsl --version
```

Expected output if WSL is installed (versions will differ):

```text
WSL version: 2.6.1.0
Kernel version: 6.6.87.2-1
WSLg version: 1.0.66
MSRDC version: 1.2.6074
Direct3D version: 1.611.1-81528511
DXCore version: 10.0.26100.1-240331-1435.ge-release
Windows version: 10.0.26100.4652
```

**If it doesn't work:** if you see a help text or an error instead of version numbers, WSL is either not installed or is an old built-in version. Both are fine for now; 0.05 installs or updates it with `wsl --install` or `wsl --update`. Do not run those commands yet.

### Step 6: Look up the current Kubernetes version

**What and why.** Kubernetes moves fast, and this course tells you how to check facts yourself instead of trusting any page, including this one. The Kubernetes project publishes the newest stable version as a one-line text file.

Windows (note the `.exe`: in Windows PowerShell, plain `curl` is an alias for a different command):

```powershell
# on your computer (PowerShell)
curl.exe -L -s https://dl.k8s.io/release/stable.txt
```

macOS and Linux:

```bash
# on your computer
curl -L -s https://dl.k8s.io/release/stable.txt
```

Expected output (at the time of writing):

```text
v1.37.3
```

`-L` follows redirects, and `-s` hides the progress bar. A different patch number (for example `v1.37.4`) only means a bug-fix release has come out since. If the minor number is higher (`v1.38.0` or later), a new minor version has shipped since this course was written. The labs still work, because the course pins its versions; check the [CKA page](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/) to see which version the exam currently runs.

**If it doesn't work:** "Could not resolve host" means no internet connection or DNS trouble; check your network. On Linux, if `curl` is missing, install it with your package manager (`sudo apt install curl` on Ubuntu/Debian).

### Step 7 (optional): Run the pre-flight script to double-check

**What and why.** If you cloned or downloaded this course repository, two small read-only scripts in `labs/0.00/` repeat steps 1–4 in one go and suggest a tier. Running them is a good cross-check of what you found by hand. Read a script before you run it; it is short.

Windows (from the course folder):

```powershell
# on your computer (PowerShell), in the course repository folder
powershell -ExecutionPolicy Bypass -File .\labs\0.00\preflight.ps1
```

macOS or Linux:

```bash
# on your computer, in the course repository folder
bash labs/0.00/preflight.sh
```

On Windows, use the PowerShell script, not `preflight.sh` inside WSL2: like the manual steps, it must see your whole computer, and WSL2 only shows the WSL virtual machine (question 8 below shows what that looks like).

The comment above each command says "in the course repository folder": change into that folder first with `cd`, for example `cd ~/Kubernetes-Course` or `cd $HOME\Downloads\Kubernetes-Course`, using wherever you cloned or unpacked the course.

Expected output (example for a Windows computer with 16 GB of RAM):

```text
== Kubernetes course pre-flight check ==
OS:                  Microsoft Windows 11 Home (build 26100)
CPU architecture:    AMD64
Logical CPUs:        8
RAM (GB):            15
Free disk on C:      165 GB
Virtualization:      yes
WSL:                 old inbox version or not set up (run: wsl --install)
docker command:      no (installed in module 0.05)

Suggested lab tier:  Tier 1 - full local lab: kind for Levels 0-1 and three local VMs for Levels 2-3
```

The script rounds RAM down, so a 16 GB machine reports 15; the tier rules take that into account. Windows 10 (2004 and later) and Windows 11 ship a built-in `wsl.exe` even before WSL is set up, so on a machine without WSL the script prints "old inbox version or not set up" rather than "not installed"; both mean you install WSL in 0.05. `-ExecutionPolicy Bypass` applies only to this one run: Windows PowerShell refuses to run script files by default on most PCs, and this flag lets this one file run without changing your system settings.

**If it doesn't work:** if the script reports a different tier than you expected, trust your hand-written numbers from steps 1–4 and compare them with the tier table. If `bash` reports `$'\r': command not found`, the file got Windows line endings (for example from a git setting); run `sed -i 's/\r$//' labs/0.00/preflight.sh` (on macOS: `sed -i '' 's/\r$//' labs/0.00/preflight.sh`) and try again.

### Step 8: Create your lab notebook

**What and why.** From now on, every module's lab ends with a notebook entry. Create the folder and the first entry now, with this module's results in it.

Windows:

```powershell
# on your computer (PowerShell)
New-Item -ItemType Directory -Force -Path "$HOME\k8s-notebook"
notepad "$HOME\k8s-notebook\00-welcome.md"
```

Expected output of the first command (Notepad then asks whether to create the new file; click **Yes**):

```text
    Directory: C:\Users\alex

Mode                 LastWriteTime         Length Name
----                 -------------         ------ ----
d-----        11/28/2026  10:15 AM                k8s-notebook
```

macOS and Linux:

```bash
# on your computer
mkdir -p ~/k8s-notebook
nano ~/k8s-notebook/00-welcome.md
```

`nano` is a simple terminal editor: type your text, press **Ctrl+O** then **Enter** to save, and **Ctrl+X** to exit. (You will learn `vim`, the editor you will use most in the exams, in 0.01.)

Type this content into the file, filling in your own values:

```markdown
# 0.00 Welcome — pre-flight results

Date: 2026-11-28

## My machine
- OS / build: Windows 11 Home, build 26100
- Architecture: amd64
- Logical CPUs: 8
- RAM: 16 GB
- Free disk: 165 GB
- Virtualization: yes
- WSL (Windows): not installed
- Current Kubernetes stable: v1.37.3

## My lab tier
Tier 1 (kind for Levels 0-1, three local VMs for Levels 2-3)

## Self-assessment
- Block A: _/5   Block B: _/5   Block C: _/5   CKA passed: no
- Path: _
- Starting module: _
- Review list: _

## My schedule
- Hours per week: _
- Study days and times: _
- Target: finish Level _ by _
```

Windows users: keeping the notebook in your Windows home folder means you can also reach it from WSL2 later, at `/mnt/c/Users/<your-name>/k8s-notebook`.

**If it doesn't work:** if `nano` is missing on Linux, use any editor you like (`gedit`, `kate`, VS Code). On macOS, `nano` may be a different program named `pico`; it works the same way for this.

### Step 9: Take the self-assessment and fill in the rest

**What and why.** Your hardware decides *where* you study; the self-assessment decides *what* you study first. Go back to the [self-assessment](#self-assessment-where-should-you-start), answer all 15 questions honestly, and complete the "Self-assessment" and "My schedule" sections of your notebook entry, using the routing table and the [time budget](#time-budget).

There is no command for this step. It takes about 30 minutes.

### Verification

Print your notebook entry and check it against the list below.

Windows:

```powershell
# on your computer (PowerShell)
Get-Content "$HOME\k8s-notebook\00-welcome.md"
```

macOS and Linux:

```bash
# on your computer
cat ~/k8s-notebook/00-welcome.md
```

Expected output: your file, with **no** `_` placeholders left. The lab is complete when the entry contains all of these:

- [ ] OS, architecture, CPUs, RAM, free disk and virtualization status
- [ ] The current Kubernetes stable version you looked up
- [ ] Your lab tier, which matches the tier table for your numbers
- [ ] Your three block scores, your path and your starting module
- [ ] A review list (or "none") and a weekly schedule with concrete days and times

### Cleanup

Nothing to clean up: apart from creating your notebook, every command in this lab only read information. Keep the `k8s-notebook` folder; you will add to it in every module.

## Common mistakes

| Symptom | Cause | Fix |
|---------|-------|-----|
| In Level 2 you spend 20 minutes editing one file over `ssh`, or cannot read `journalctl` output. | Level 0 skipped because Kubernetes looked more exciting than Linux. | Go back to [0.01](../level-0-foundations/0.01-linux-command-line.md), especially the vim survival kit. It is never too late, and it pays back within a week. |
| You "read everything", but in a mock exam you cannot produce commands from memory. | Passive study: pasting commands, reading answers before trying. | Type every command (Habit 1), answer before opening `<details>` (Habit 4), and redo labs with the module closed. |
| Commands from a blog or older guide fail or warn: `etcdctl snapshot restore` is unknown, `kubectl autoscale --cpu-percent` prints a deprecation warning, ingress-nginx install steps point to an archived project. | Outdated material. Kubernetes ships about three minor versions a year, the CKA competencies changed in February 2025, and the CKS ones in October 2024. | Check the date of anything you read. Prefer kubernetes.io and this course, which marks its corrections with "Updated from the source guide:". |
| Your computer freezes, kind pods stay `Pending`, or cluster creation is extremely slow. | Not enough memory: running kind and the VMs at the same time, or WSL2 limited to 50% of RAM. | Run one lab environment at a time. Follow your tier. On Windows, adjust WSL2's memory as shown in 0.05. |
| WSL2, Docker Desktop or Multipass refuses to start, mentioning virtualization. | Hardware virtualization is disabled in the firmware. | Enable VT-x / AMD-V / SVM in the UEFI settings (lab step 4), then reboot. |
| The exam date arrives, simulator scores are low, and you panic. | The exam was booked by calendar instead of by milestone. | Reschedule; this is possible until 24 hours before the start time. Book only after you finish the mock exam inside the time limit. |
| Weeks pass with little progress. | No fixed study slots; sessions too long and too rare to sustain. | Put short sessions in your calendar, end every session with "Next session starts with…" in the notebook, and review flashcards daily. |
| `kubectl: command not found` after this module. | Not a mistake: nothing is installed yet. | Install the tools in [0.05](../level-0-foundations/0.05-lab-setup.md). |

## Check your understanding

**1.** Which lab environment does the course use as primary for restoring an etcd snapshot, and why is the kind cluster on your computer not the primary choice?

<details><summary>Answer</summary>

The kubeadm VMs (`controlplane`, `worker-1`, `worker-2`), marked ⚠️ in the module header. An etcd restore changes files on the control-plane node and its static pod manifests, which is how real clusters and the exam work. kind nodes are containers whose setup differs in places, so the course treats kind as a secondary option and gives a "Doing this on kind" note where the same steps work inside the kind node container. Killercoda's browser labs are the fallback when you cannot run VMs.

</details>

**2.** True or false: you need a CKA that is still valid (not expired) on the day you take the CKS.

<details><summary>Answer</summary>

**False.** The current Linux Foundation rule is that CKS candidates must have **taken and passed** the CKA. An expired CKA still counts. The source guide's "Active CKA" is outdated, and the course marks it with an "Updated from the source guide" note.

</details>

**3.** What happens, over a few weeks, if you copy and paste every command in the labs instead of typing it?

<details><summary>Answer</summary>

The labs still "work", so it feels like progress, but you build almost no recall: you will not remember flag names (`--dry-run=client`, `--previous`, `-o yaml`), you will not notice small details, and you get fewer error messages to learn from. In the exam you have to produce commands quickly from memory, so the gap shows up exactly when it matters most.

</details>

**4.** A learner has Windows 11 Home, 8 GB RAM, 4 logical CPUs, 60 GB free disk and virtualization enabled. Which tier is this, and name two things they should plan for.

<details><summary>Answer</summary>

**Tier 2** (8 GB RAM, 4 CPUs, 40 GB+ free, virtualization on). Things to plan for:

- Docker's current Docker Desktop requirements list Windows 11 Pro, Enterprise or Education, so on Home they should install **Docker Engine inside WSL2** (0.05 shows how).
- WSL2 gets 50% of RAM by default, which is only 4 GB here. That is tight for a 3-node kind cluster, so they may raise it in the WSL settings (0.05 explains how), keeping enough memory for Windows itself.
- The node-level labs in Levels 2–3 need **Killercoda** or **cloud VMs**, because three local VMs (8–12 GB) do not fit.

</details>

**5.** Spot the problems in this study plan: "Monday: read modules 2.01–2.05 (6 hours). Saturday: read 2.06–2.16 (8 hours). Next Monday: book the CKA for Wednesday."

<details><summary>Answer</summary>

- It is reading only: no labs, no typing, no practice challenges.
- Two very long sessions instead of several shorter ones, and no flashcard reviews in between, so most of it will be forgotten.
- No mock exam before booking: the date is chosen by calendar, not by a milestone such as "finished 2.16 within 2 hours".
- Sixteen modules in one week, 14 hours in total, is far below the 70–90 hours the course estimates for Level 2.

</details>

**6.** Which CKA domain carries the most weight, and which study habit trains it most directly?

<details><summary>Answer</summary>

**Troubleshooting, 30%.** Habit 5, breaking things on purpose and fixing them from the symptoms, trains it most directly. The notebook (Habit 2) helps too, because it collects your fixes in your own words.

</details>

**7.** Why does the course always write `nginx:1.30` instead of `nginx` or `nginx:latest`?

<details><summary>Answer</summary>

A pinned tag gives the same image today and next month, so the labs and their expected output stay reproducible. `latest` (which is also what you get with no tag) changes whenever a new release is pushed, so a lab could break or behave differently without any change on your side. Pinning versions is also good production practice and a security topic in Level 3.

</details>

**8.** You run `preflight.sh` inside WSL2 on a Windows computer with 16 GB of RAM and it reports `RAM (GB): 7`. Is your computer broken?

<details><summary>Answer</summary>

No. Inside WSL2 you see the WSL virtual machine, which by default gets 50% of the Windows RAM, and the script rounds down. Run `preflight.ps1` in PowerShell (or the Windows variant of lab step 2) to see the real total.

</details>

**9.** Which of these sites may you open in the exam browser during the CKA: `kubernetes.io/docs`, `helm.sh/docs`, `github.com`, `gateway-api.sigs.k8s.io`?

<details><summary>Answer</summary>

`kubernetes.io/docs`, `helm.sh/docs` and `gateway-api.sigs.k8s.io` (the last one for the CKA only). **Not** `github.com`. The kubernetes.io blog and the task-specific links in each task's Quick Reference box are also allowed. That is why the course trains you to find things on kubernetes.io.

</details>

## Practice challenges

### ★ Challenge 1: Build your weekly schedule

Using your path, the [time budget](#time-budget) and your real week, write a schedule into your notebook: hours per week, fixed days and times, the number of weeks your path will take, and the date you expect to finish Level 0 (or your starting level).

<details><summary>Solution</summary>

Worked example for Path 1 at 10 hours per week:

- Total: 200–265 hours, so 20–27 weeks for the whole path to CKS.
- Level 0: 20–30 hours, so 2–3 weeks. Starting 1 December, Level 0 ends around mid-December.
- Slots: Mon 18:00–20:00, Wed 18:00–20:30, Fri 18:00–20:00, Sat 10:00–12:30, plus 20 minutes of flashcards on Tue and Thu.

Verification: your notebook entry contains a number of hours per week, concrete days and times, a total number of weeks consistent with the time budget table, and a target date for your first level. Put the slots in the calendar you actually use, with reminders. A schedule that lives only in the notebook is easy to ignore.

</details>

### ★★ Challenge 2: Route three learners

Use the routing table to give each learner a path and a starting module, plus their review list.

- **Maya** scored A = 5, B = 2, C = 0. She writes Dockerfiles at her internship.
- **Tom** scored A = 3 (missed Q3 and Q5), B = 4, C = 1. He uses `kubectl` at work but has never studied networking.
- **Priya** scored A = 5, B = 5, C = 5. She passed the CKA in 2023; her certificate has expired.

<details><summary>Solution</summary>

- **Maya:** Path 2, Knows Docker. Self-check 0.01–0.04 through their "Check your understanding" sections, do [0.05](../level-0-foundations/0.05-lab-setup.md), then start [1.01](../level-1-fundamentals/1.01-what-is-kubernetes.md). Her review list is the modules from every 0 in Blocks B and C; most of them will be covered by Levels 1 and 2 anyway.
- **Tom:** the first matching row is "Block A is 3 or less", so Path 1, starting at [0.01](../level-0-foundations/0.01-linux-command-line.md). His review list includes [0.02](../level-0-foundations/0.02-networking-fundamentals.md) (Q3) and [0.04](../level-0-foundations/0.04-yaml-json-and-apis.md) (Q5). Because he scored 4 in Block B, it is reasonable for him to move through Level 1 at Path 2 speed (every lab, skim known prose) once Level 0 is done. The routing table sets the start, and his results then set the pace.
- **Priya:** Path 3, starting at [3.00](../level-3-cks/3.00-cks-exam-and-security-mindset.md). The CKS requires a CKA that was **taken and passed**; it does not have to be valid. Under the CARE program, passing the CKS will also renew her CKA. She should first build the VMs (0.05 and 2.02) and refresh 2.00, 2.03, 2.05 and 2.12, since the exam has moved on several Kubernetes versions since 2023.

</details>

### ★★ Challenge 3: Your first ten flashcards

Write ten flashcards from this module (at least three of them about commands), add them to your flashcard tool or paper box, and schedule the first two reviews.

<details><summary>Solution</summary>

Example set:

1. Front: How long is the CKA, and how many tasks? Back: 2 hours, 15–20 performance-based tasks.
2. Front: CKA and CKS passing scores? Back: 66% and 67%.
3. Front: Biggest CKA domain? Back: Troubleshooting, 30%.
4. Front: Prerequisite for the CKS? Back: having taken and passed the CKA (it may be expired).
5. Front: Command to print the newest stable Kubernetes version? Back: `curl -L -s https://dl.k8s.io/release/stable.txt` (`curl.exe` in Windows PowerShell).
6. Front: Windows: is virtualization on? Back: `Get-CimInstance Win32_ComputerSystem | Select-Object HypervisorPresent`; if False, check `VirtualizationFirmwareEnabled` on `Win32_Processor`.
7. Front: Linux: count CPUs and show RAM? Back: `nproc`, `free -h`.
8. Front: What share of the Windows RAM does WSL2 get by default? Back: 50%.
9. Front: Names of the Level 2–3 VMs? Back: `controlplane`, `worker-1`, `worker-2`.
10. Front: Three habits the course is built on? Back: typing instead of pasting, a lab notebook, spaced repetition (plus testing yourself, breaking things, learning the docs).

Verification: the cards exist in your tool, and the first review is due tomorrow and the second in about three days. If you use Anki, its scheduler sets the intervals automatically.

</details>

### ★★★ Challenge 4: A lab plan for constrained hardware

A friend has an Apple silicon MacBook Air with 8 GB RAM and 50 GB free disk. They passed Block A and want the CKA in about four months, studying roughly 8 hours a week. Write a complete lab plan: their tier, where they will do each kind of lab in Levels 0–2, how they will cover the labs that need kubeadm VMs, and the risks to watch for.

<details><summary>Solution</summary>

**Tier:** Tier 2 (8 GB RAM, 8 logical CPUs on most models, 40 GB+ free, `kern.hv_support: 1`). Three local VMs (8–12 GB of RAM) will not fit.

**Plan:**

| Labs | Where | Notes |
|------|-------|-------|
| Level 0 (0.01–0.04) | macOS terminal; a Linux shell via Killercoda's Ubuntu playground or one small Multipass VM | Linux practice needs a real Linux shell; macOS commands differ in places. |
| 0.05 and Levels 1–2 cluster-level labs | kind on Docker Desktop (arm64 node images exist) | Give Docker Desktop around 4–5 GB of memory; close browsers with many tabs while labs run. |
| Level 2 node-level labs: kubeadm install (2.02), upgrades (2.04), etcd restore (2.05), kubelet and control-plane break-fix (2.14–2.15) | Three small cloud VMs, or Killercoda scenarios | Use the "Doing this on kind" notes where they exist (for example 2.05). Killercoda free sessions last 1 hour, so split long labs into parts. Stop cloud VMs after every session and set a billing alert. |
| Final weeks | killer.sh (two sessions come with most exam registrations) plus the 2.16 mock | Activate killer.sh only when you can block out the time: each session lasts 36 hours from activation. |

**Time:** about 4 months is roughly 17 weeks; at 8 h/week that is about 135 hours. Path 2 up to the CKA (part of Level 0, Level 1 at speed, Level 2) takes roughly 100–135 hours, so the plan is feasible but has no slack. Suggest 9–10 h/week, or accept a slightly later exam date.

**Risks to watch:** memory pressure (one environment at a time), disk filling up with images (clean up regularly, keep 40 GB free), cloud costs (stop VMs), and losing work in 1-hour browser sessions (keep every manifest in the notebook folder).

Verification: the plan names a tier, gives a location for every lab type, names a concrete option for the kubeadm VM labs, and checks the hours against the time budget.

</details>

## Key takeaways

- The course runs from zero to CKA to CKS in four learning levels (0 Foundations, 1 Fundamentals, 2 CKA, 3 CKS) plus Level 4 for exam strategy and beyond.
- The 15-question self-assessment picks your path (Complete beginner, Knows Docker, Admin to CKS) and your starting module; every 0 adds a module to your review list.
- CKA and CKS are 2-hour, hands-on exams on live clusters (66% and 67% to pass, v1.37 at the time of writing); the CKS requires a passed CKA, not a currently valid one.
- Type commands instead of pasting them, keep a lab notebook, review with spaced repetition, test yourself before reading answers, and break things on purpose.
- The full beginner path takes roughly 200–265 hours; schedules of 18 weeks (standard), 24 weeks (part-time) and 6 weeks (fast track for experienced admins) are worked out in [4.02](../level-4-beyond/4.02-study-roadmap.md).
- 16 GB of RAM runs everything locally; 8 GB runs kind, with node-level labs on Killercoda or cloud VMs; anything else can use the browser.
- Versions change fast. Check them yourself (`curl -L -s https://dl.k8s.io/release/stable.txt`) and trust official docs over old blog posts.

## Further reading

- [Kubernetes documentation home](https://kubernetes.io/docs/home/): the main site you may use in the exam; start exploring it now.
- [Kubernetes overview](https://kubernetes.io/docs/concepts/overview/): the official introduction to what Kubernetes is.
- [CKA certification page](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/) and [CKS certification page](https://training.linuxfoundation.org/certification/certified-kubernetes-security-specialist/): current prices, exam version and registration.
- [Linux Foundation FAQ for CKA, CKAD and CKS](https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks): passing scores, prerequisites, simulator access, system requirements.
- [Resources allowed during the exams](https://docs.linuxfoundation.org/tc-docs/certification/certification-resources-allowed): the exact list of documentation sites you may open.
- [cncf/curriculum](https://github.com/cncf/curriculum): the official CKA and CKS curriculum PDFs.
- [kind quick start](https://kind.sigs.k8s.io/docs/user/quick-start/): the tool you will install in 0.05.
- [Install WSL](https://learn.microsoft.com/en-us/windows/wsl/install) and [Docker Desktop for Windows requirements](https://docs.docker.com/desktop/setup/install/windows-install/): for Windows learners, before 0.05.

Next: [0.01 — The Linux command line](../level-0-foundations/0.01-linux-command-line.md) (or the starting module your self-assessment gave you)
