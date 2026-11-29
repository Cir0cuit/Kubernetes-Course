# Authoring guide — "Kubernetes: Zero to CKA & CKS" course

## Audience
- Primary learner: a graduate of an IT technical secondary school (about 19 years old). Knows what an OS, IP address, port and
  a terminal are, has seen some Linux and maybe a programming language. Has NOT used containers or Kubernetes.
- The course must also serve intermediate learners (skip Level 0/1, start at Level 2) and advanced learners (CKS only).
- Goal: take the learner from zero to passing CKA, then CKS, and to being useful as a junior platform/DevOps engineer.

## Source material
- The source PDF (`Mastering Kubernetes Administration & Security — CKA & CKS Complete Guide`, 39 pages) is the backbone of
  Levels 2–4. Every concept, command, lab and capstone in it must appear in the course, expanded and explained — but
  corrected where the verified errata list says it is wrong or outdated. Never copy an error from the PDF.
- The verified facts sheet (`FACTS.md`) overrides your memory. Use its versions, flags, URLs and curriculum weights.
  If you need a fact that is not in it, check official docs (kubernetes.io etc.) with web tools before writing it.

## Voice
- Second person ("you"), friendly, direct, precise. Short paragraphs. Explain WHY before HOW.
- First time a term appears: bold it and define it in one plain sentence. Use an everyday analogy for big ideas
  (in Level 0/1 always; in Level 2/3 when it helps).
- No filler, no hype, no emoji. Do not say "simply" or "just" about things that are hard for a beginner.
- English, American spelling.

## Module file template (Markdown, GitHub-flavored, renders on GitHub)

```
# <Level>.<NN> — <Title>

> **Level:** Beginner | Intermediate (CKA) | Advanced (CKS) · **Time:** ~N h · **Exam weight:** <domain + %, or "foundation">
> **Lab environment:** kind on your computer ✅ | kubeadm VMs required ⚠️ (say which steps and why)

## What you will learn
- 4–8 measurable objectives ("You will be able to …")

## Before you start
- Prerequisite modules (relative links) and the lab state you need.

## The big picture
- Plain-language explainer + analogy + a diagram (Mermaid code block or ASCII art).

## <Concept sections …>
- Deep but clear. Tables for comparisons. Real YAML with every non-obvious field commented.

## Hands-on lab: <name>
- Scenario in one paragraph.
- Numbered steps. Each step: what and why (1–3 sentences) → command block → `Expected output` block (realistic) →
  "If it doesn't work" hints for the likely failure.
- Verification step at the end proving the goal is met.
- Cleanup step.

## Exam corner            (Levels 2–3 only)
- Traps, speed tricks, which docs page to open during the exam.

## Common mistakes
- Symptom → cause → fix.

## Check your understanding
- 6–10 questions (mix of multiple choice, "what happens if", "spot the bug in this YAML").
- Each answer inside <details><summary>Answer</summary> … explanation … </details>.

## Practice challenges
- 3+ tasks graded ★ (easy), ★★ (medium), ★★★ (hard), written like real exam tasks.
- Full solution with verification inside <details>.

## Key takeaways
- 5–8 bullets.

## Further reading
- Official docs links only (kubernetes.io, project docs). No dead or stale links.

Next: [<next module>](relative-link)
```

## Technical rules
- Commands must run as written on the stated environment. Use `kubectl` in Level 0–1; introduce alias `k` in Level 2
  (module 2.00) and use `k` from then on, always with a note on first use in each module.
- Pin image tags (e.g. `nginx:1.27`, `busybox:1.37`) — never `:latest` — using the versions in FACTS.md.
- Every lab declares where each command runs: `# on your computer`, `# on controlplane`, `# on worker-1`, `# inside the pod`.
- Node-level labs: primary environment is kubeadm VMs (`controlplane`, `worker-1`, `worker-2`). Where the same works on kind,
  give the kind equivalent (`docker exec -it <cluster>-control-plane bash`) in a "Doing this on kind" note.
- Before editing a static pod manifest: back it up to `/tmp/` or `/root/` — never inside `/etc/kubernetes/manifests/`.
- Show `--dry-run=client -o yaml` generation as the default way to start a manifest from Level 2 on.
- Prefer official, maintained tools; mark anything deprecated as such and show the replacement.
- Markdown: fenced code blocks with language (`bash`, `yaml`, `text`, `json`, `dockerfile`, `mermaid`). Relative links
  between modules use the exact file paths from SYLLABUS.md.
- Length: a module is a chapter, not a summary. Typical module 600–1500 lines of Markdown depending on scope. Depth over
  breadth, but cover every topic assigned to the module.
