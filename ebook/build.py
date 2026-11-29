#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Build the PDF ebook "Kubernetes: Zero to CKA & CKS" from the course Markdown.

Run from anywhere (Python 3.10+), on Windows or Linux:

    python -I ebook/build.py                      # single-file edition + checks
    python -I ebook/build.py --no-checks
    python -I ebook/build.py --only volumes       # the five volumes only
    python -I ebook/build.py --only all           # both
    EBOOK_JOBS=2 python -I ebook/build.py         # worker threads / typst jobs

Pipeline (details in ebook/README.md):
  1. collect   pandoc + filters/course.lua (mode=collect) on every source:
               heading ids, chapter titles and ```mermaid blocks
  2. mermaid   render diagrams that are not cached yet with ONE mermaid-cli
               process (build/mermaid/<sha1>-<config>.svg)
  3. convert   pandoc (gfm -> typst) + filters/course.lua on every source
               -> build/chapters/<id>.typ
  4. assemble  build/book.typ (cover, how to use, contents, parts, chapters)
  5. compile   typst compile -> Kubernetes-Zero-to-CKA-and-CKS.pdf
  6. checks    counts, links, leaked markup, missing glyphs, overflow,
               page map (build/report.json, build/pagemap.json)
  7. volumes   (--only volumes|all) build/vol<N>.typ from the same chapter
               files -> volumes/Kubernetes-Zero-to-CKA-and-CKS-Vol<N>-*.pdf,
               one after another (build/volumes-report.json)

Nothing outside ebook/ is modified.
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import glob
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

EBOOK = Path(__file__).resolve().parent
REPO = EBOOK.parent
BUILD = EBOOK / "build"
OUT_PDF = EBOOK / "Kubernetes-Zero-to-CKA-and-CKS.pdf"
VOL_DIR = EBOOK / "volumes"
FILTER = EBOOK / "filters" / "course.lua"
TEMPLATE = EBOOK / "template" / "book.typ"

# Worker threads for pandoc and `typst --jobs`: EBOOK_JOBS (default 2), so a
# build stays light on a shared machine. Set in main().
JOBS = 2

TITLE = "Kubernetes: Zero to CKA & CKS"
SUBTITLE = ("From your first container to the Certified Kubernetes Administrator "
            "and Certified Kubernetes Security Specialist exams")
EDITION = "Kubernetes v1.37 · CKA & CKS 2026 curricula · Edition 2026-11-28"

MERMAID_CLI = "@mermaid-js/mermaid-cli@12.2.0"
WRAP_PX = 200  # Mermaid wraps node labels at this width (px); see sanitize_mermaid
# The browser mermaid-cli renders with: CHROME_PATH, else the first of these
# on PATH, else the Windows default locations.
CHROME_NAMES = ("google-chrome", "google-chrome-stable", "chromium", "chromium-browser")
WINDOWS_CHROME = (r"C:\Program Files\Google\Chrome\Application\chrome.exe",
                  r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe")
MERMAID_CONFIG = {
    "theme": "neutral",
    # dagre: the classic layout (as on GitHub); it keeps sibling subgraphs in
    # source order and honours the spacing below, which makes diagrams compact
    "layout": "dagre",
    "htmlLabels": False,
    "flowchart": {"htmlLabels": False, "useMaxWidth": False, "padding": 8, "wrappingWidth": WRAP_PX,
                  "nodeSpacing": 30, "rankSpacing": 40},
    # long messages wrap instead of widening the whole diagram; the fonts are
    # the ones the theme draws with, so wrapped labels are measured right
    # (else the last line of a message sits on its arrow)
    "sequence": {"useMaxWidth": False, "wrap": True, "width": 190, "actorMargin": 40,
                 "messageMargin": 40, "noteMargin": 10, "boxMargin": 8, "wrapPadding": 10,
                 "messageFontFamily": "Lato, Arial, sans-serif", "messageFontSize": 15,
                 "actorFontFamily": "Lato, Arial, sans-serif", "actorFontSize": 15,
                 "noteFontFamily": "Lato, Arial, sans-serif", "noteFontSize": 14},
    "state": {"useMaxWidth": False},
    "themeVariables": {"fontFamily": "Lato, Arial, sans-serif", "fontSize": "15px"},
    # the font Mermaid measures text with (sequence diagrams wrap by it)
    "fontFamily": "Lato, Arial, sans-serif",
    "fontSize": 15,
}
# Bump when sanitize_mermaid() or fix_svg() change, so cached SVGs are redrawn.
RENDER_VERSION = "5"

# Parts in reading order. Each part: title, README row key, source globs.
PARTS = [
    ("Start here", "Start here", ["00-start-here/*.md"]),
    ("Level 0 — Foundations", "Level 0 — Foundations", ["level-0-foundations/*.md"]),
    ("Level 1 — Kubernetes Fundamentals", "Level 1 — Kubernetes Fundamentals", ["level-1-fundamentals/*.md"]),
    ("Level 2 — Kubernetes Administration (CKA)", "Level 2 — Kubernetes Administration (CKA)", ["level-2-cka/*.md"]),
    ("Level 3 — Kubernetes Security (CKS)", "Level 3 — Kubernetes Security (CKS)", ["level-3-cks/*.md"]),
    ("Level 4 — Exam strategy and beyond", "Level 4 — Exam strategy and beyond", ["level-4-beyond/*.md"]),
    ("Appendices", "Appendices", ["appendices/*.md", "labs/README.md"]),
]
# labs/README.md is the last appendix, under this title.
TITLE_OVERRIDES = {"labs/README.md": "Appendix F — Lab environments"}
# The README's course table knows Appendices A–E; the book adds F (labs/README.md):
# (part key, column, old value, new value) for the part page.
PART_INFO_OVERRIDES = [
    ("Appendices", "Modules", "A–E", "A–F"),
    ("Appendices", "Leads to", "Cheat sheet, glossary, flowcharts, templates, errata",
     "Cheat sheet, glossary, flowcharts, templates, errata, lab environments"),
]
# The five-volume edition (--only volumes|all): each volume takes whole parts
# (by title, see PARTS); "How to use this book" opens volume HOWTO_VOLUME.
# `contents` is what the note on the back of every cover lists.
VOLUMES = [
    {"n": 1, "title": "Start here & Foundations", "slug": "Start-here-and-Foundations",
     "parts": ["Start here", "Level 0 — Foundations"], "contents": "Start here and Level\u00a00"},
    {"n": 2, "title": "Kubernetes Fundamentals", "slug": "Kubernetes-Fundamentals",
     "parts": ["Level 1 — Kubernetes Fundamentals"], "contents": "Level\u00a01"},
    {"n": 3, "title": "Administration — CKA", "slug": "Administration-CKA",
     "parts": ["Level 2 — Kubernetes Administration (CKA)"], "contents": "Level\u00a02"},
    {"n": 4, "title": "Security — CKS", "slug": "Security-CKS",
     "parts": ["Level 3 — Kubernetes Security (CKS)"], "contents": "Level\u00a03"},
    {"n": 5, "title": "Exam strategy, beyond & appendices", "slug": "Exam-strategy-beyond-and-appendices",
     "parts": ["Level 4 — Exam strategy and beyond", "Appendices"],
     "contents": "Level\u00a04, Appendices A–E and Appendix\u00a0F — Lab environments"},
]
HOWTO_VOLUME = 1
# README sections reused for the "How to use this book" front matter.
# Everything except the two module lists ("Contents", "Table of contents"),
# which the book's own table of contents replaces.
HOWTO_SECTIONS = ["Who this course is for", "What you will be able to do", "Your first step",
                  "Learning paths", "How the course is organized", "How to study", "Lab environments",
                  "Versions this course targets", "The exams and their domain weights",
                  "How this course relates to the source guide", "Repository layout"]
# Text of those README sections that only makes sense on GitHub: (old, new).
HOWTO_REWRITES = [
    ('Modules marked "VMs" in the tables above',
     'Modules whose header box says "kubeadm VMs"'),
    ("README.md                  this page",
     "README.md                  the course overview (this chapter in the book)"),
    # the reader already has the PDF; the "Markdown or PDF" section is not in the book
    ("\n> **Prefer a PDF?** The whole course is also an ebook, as one file or five volumes: see\n"
     "> [Markdown or PDF](#markdown-or-pdf).", ""),
    ("ebook/                     the PDF editions (single file and volumes/) and the script that builds them",
     "ebook/                     this book (single file and volumes/) and the script that builds it"),
]
HOWTO_NOTE = """\
## About this edition

This book is generated from the course repository; the Markdown files there remain the
reference. Answers to the *Check your understanding* questions and the solutions of the
practice challenges, which are collapsed on GitHub, are printed in boxes labelled
**Answer**, **Solution** or **Hint**: cover them and commit to your own answer first.
Lab files are shown as monospace paths such as `labs/2.12/01-default-deny.yaml`, relative
to the root of the repository. Each module's *Lab check* note says how and when its steps
were last executed.
"""


def log(msg: str) -> None:
    print(f"[{time.strftime('%H:%M:%S')}] {msg}", flush=True)


def tool(name: str) -> str:
    path = shutil.which(name)
    if not path:
        sys.exit(f"error: '{name}' not found on PATH (see ebook/README.md)")
    return path


def run(cmd: list[str], **kw) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace", **kw)


def env_jobs() -> int:
    raw = os.environ.get("EBOOK_JOBS", "").strip()
    if not raw:
        return 2
    try:
        return max(1, int(raw))
    except ValueError:
        sys.exit(f"error: EBOOK_JOBS={raw!r} is not a whole number")


def find_chrome() -> str:
    """CHROME_PATH, else google-chrome / chromium on PATH, else the Windows default."""
    env = os.environ.get("CHROME_PATH")
    if env:
        if not Path(env).exists():
            sys.exit(f"error: CHROME_PATH={env} does not exist")
        return env
    for name in CHROME_NAMES:
        path = shutil.which(name)
        if path:
            return path
    candidates = list(WINDOWS_CHROME)
    if os.environ.get("LOCALAPPDATA"):
        candidates.append(str(Path(os.environ["LOCALAPPDATA"]) / "Google" / "Chrome" / "Application" / "chrome.exe"))
    for path in candidates:
        if Path(path).exists():
            return path
    sys.exit("error: no Chrome or Chromium found; set CHROME_PATH (see ebook/README.md)")


_font_input: str | None = None


def font_input() -> str:
    """The font families named in template/book.typ that Typst can find, for
    `--input fonts=...`: the template drops the others from its font lists
    (Windows and Linux fonts), so Typst warns about no unknown family."""
    global _font_input
    if _font_input is None:
        r = run([tool("typst"), "fonts"])
        found = {line.strip().lower() for line in r.stdout.splitlines() if line.strip()}
        named = {s.lower() for s in re.findall(r'"([^"\n]+)"', TEMPLATE.read_text(encoding="utf-8"))}
        _font_input = "|".join(sorted(found & named))
    return _font_input


def typst_cmd(src: Path, out: Path, *extra: str) -> list[str]:
    """typst compile with the book's root, font list and job limit."""
    return [tool("typst"), "compile", "--root", str(EBOOK), "--jobs", str(JOBS),
            "--input", "fonts=" + font_input(), *extra, str(src), str(out)]


def tstr(s: str) -> str:
    """Typst string literal."""
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


# ------------------------------------------------------------------ sources --

def chapter_id(src: str) -> str:
    name = Path(src).name
    if src == "labs/README.md":
        return "labs"
    if name == "00-welcome.md":
        return "0.00"
    m = re.match(r"^(\d\.\d\d)-", name) or re.match(r"^([A-Z])-", name)
    if not m:
        sys.exit(f"error: cannot derive a chapter id from {src}")
    return m.group(1)


def discover() -> list[dict]:
    parts = []
    for title, key, globs in PARTS:
        chapters = []
        for g in globs:
            for p in sorted(glob.glob(str(REPO / g))):
                src = Path(p).relative_to(REPO).as_posix()
                cid = chapter_id(src)
                chapters.append({"id": cid, "src": src, "label": "ch" + cid,
                                 "input": REPO / src, "title_override": TITLE_OVERRIDES.get(src, "")})
        parts.append({"title": title, "key": key, "chapters": chapters})
    return parts


def readme_sections(text: str) -> tuple[str, dict[str, str]]:
    """Return (intro paragraph, {h2 title: section markdown})."""
    lines = text.splitlines()
    sections: dict[str, list[str]] = {}
    current = None
    intro: list[str] = []
    in_fence = False
    for line in lines:
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
        if not in_fence and line.startswith("## "):
            current = line[3:].strip()
            sections[current] = [line]
            continue
        if current:
            sections[current].append(line)
        elif not line.startswith("# "):
            intro.append(line)
    paras = "\n".join(intro).strip().split("\n\n")
    first = paras[:1] + [p for p in paras[1:2] if p.startswith(">")]
    return "\n\n".join(first), {k: "\n".join(v).rstrip() + "\n" for k, v in sections.items()}


def parse_parts_table(section: str) -> dict[str, list[tuple[str, str]]]:
    """README 'How the course is organized' table -> {part: [(column, value)]}."""
    rows = [l for l in section.splitlines() if l.startswith("|")]
    if len(rows) < 3:
        return {}
    header = [c.strip() for c in rows[0].strip("|").split("|")]
    out = {}
    for r in rows[2:]:
        cells = [c.strip() for c in r.strip("|").split("|")]
        name = cells[0].strip("* ")
        out[name] = [(h, re.sub(r"\*\*|`", "", v)) for h, v in zip(header[1:], cells[1:]) if v and v != "—"]
    return out


def write_howto() -> tuple[Path, dict]:
    text = (REPO / "README.md").read_text(encoding="utf-8")
    intro, sections = readme_sections(text)
    missing = [s for s in HOWTO_SECTIONS if s not in sections]
    if missing:
        sys.exit(f"error: README.md has no section(s) {missing}; update HOWTO_SECTIONS in build.py")
    md = ["# How to use this book", "", intro, ""]
    for s in HOWTO_SECTIONS:
        md.append(sections[s])
    text = "\n".join(md)
    # the book leaves out the README's module tables and is not "this page"
    for old, new in HOWTO_REWRITES:
        if old not in text:
            sys.exit(f"error: README.md no longer contains {old!r}; update HOWTO_REWRITES in build.py")
        text = text.replace(old, new)
    md = [text]
    md.append(HOWTO_NOTE)
    path = BUILD / "src" / "README-howto.md"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(md), encoding="utf-8")
    return path, parse_parts_table(sections.get("How the course is organized", ""))


# ------------------------------------------------------------------- pandoc --

def pandoc_cmd(ch: dict, mode: str, extra: dict) -> list[str]:
    meta = {"mode": mode, "chapter_id": ch["id"], "chapter_src": ch["src"],
            "chapter_label": ch["label"], "title_override": ch.get("title_override", ""),
            "subshift": str(ch.get("subshift", 0)), **extra}
    # --tab-stop=8: tabs in code (tab-separated tool output) are expanded to
    # 8-column stops, as a terminal shows them (pandoc's default is 4)
    cmd = [tool("pandoc"), "-f", "gfm", "--lua-filter", str(FILTER), "--wrap=preserve", "--tab-stop=8"]
    for k, v in meta.items():
        cmd += ["-M", f"{k}={v}"]
    return cmd


def collect(ch: dict) -> dict:
    out = BUILD / "collect" / f"{ch['id']}.json"
    cmd = pandoc_cmd(ch, "collect", {"collect_out": str(out)}) + ["-t", "json", "-o", str(out.with_suffix(".ast.json")), str(ch["input"])]
    r = run(cmd)
    if r.returncode != 0:
        sys.exit(f"pandoc collect failed for {ch['src']}:\n{r.stderr}")
    return json.loads(out.read_text(encoding="utf-8"))


def convert(ch: dict) -> dict:
    out = BUILD / "chapters" / f"{ch['id']}.typ"
    stats = BUILD / "stats" / f"{ch['id']}.json"
    cmd = pandoc_cmd(ch, "convert", {
        "anchors_file": str(BUILD / "anchors.json"),
        "mermaid_index": str(BUILD / "mermaid" / "index.json"),
        "stats_out": str(stats),
    }) + ["-t", "typst", "-o", str(out), str(ch["input"])]
    r = run(cmd)
    if r.returncode != 0:
        sys.exit(f"pandoc convert failed for {ch['src']}:\n{r.stderr}")
    # an included file does not see the importer's scope
    out.write_text('#import "/template/book.typ": kbd, answer, diagram, codeturn, keep, keepitem, unbreak, unbreaklist, listtail, keeptail, wideenum, tasklist\n\n'
                   + out.read_text(encoding="utf-8"), encoding="utf-8")
    s = json.loads(stats.read_text(encoding="utf-8"))
    s["pandoc_stderr"] = r.stderr.strip()
    return s


# ------------------------------------------------------------------ mermaid --

def svg_size(svg: str) -> tuple[float, float]:
    m = re.search(r'viewBox="\s*([-\d.]+)[\s,]+([-\d.]+)[\s,]+([\d.]+)[\s,]+([\d.]+)"', svg)
    if not m:
        raise ValueError("SVG without viewBox")
    return float(m.group(3)), float(m.group(4))


def fix_svg(path: Path) -> tuple[float, float]:
    """Give the root <svg> explicit width/height (= viewBox) and drop max-width styles."""
    svg = path.read_text(encoding="utf-8")
    w, h = svg_size(svg)
    def root(m):
        tag = m.group(0)
        tag = re.sub(r'\s(width|height)="[^"]*"', "", tag)
        tag = re.sub(r'\sstyle="[^"]*"', "", tag)
        return tag[:-1] + f' width="{w:g}" height="{h:g}">'
    svg = re.sub(r"<svg\b[^>]*>", root, svg, count=1)
    # Edge-label backgrounds are half transparent in the theme, so the edge
    # line shows through the text: make them opaque (they are drawn after the
    # edges, so they now hide the line behind the label).
    svg = re.sub(r"(\.edgeLabel rect\{|\.edgeLabel \.label rect\{|\.label rect\{)([^}]*?)opacity:0\.5",
                 r"\1\2opacity:1", svg)
    svg = re.sub(r"(\.stateLabel \.box\{[^}]*?)opacity:0\.5", r"\1opacity:1", svg)
    svg = svg.replace("fill:#eee;opacity:1", "fill:white;opacity:1")
    # Dotted edges carry a dash list as long as the path ("0 0 2 2 2 ... 4");
    # a path that ends up longer than the list is drawn solid. Use a plain
    # repeating pattern instead.
    svg = re.sub(r"stroke-dasharray:\s*0 0(?: [\d.]+){8,}", "stroke-dasharray: 2 3", svg)
    # Sequence-diagram notes: dark text on a light box (the theme's white text
    # on grey vanishes on the white page where a long line leaves the box);
    # step numbers in the diagram font
    extra = ("#my-svg .note{fill:#fff6d5 !important;stroke:#b8a24a !important;}"
             "#my-svg .noteText,#my-svg .noteText>tspan{fill:#1b1f24 !important;stroke:none !important;}"
             "#my-svg .sequenceNumber{font-family:Lato,Arial,sans-serif !important;font-size:12px !important;}")
    if "</style>" in svg and extra not in svg:
        svg = svg.replace("</style>", extra + "</style>", 1)
    path.write_text(svg, encoding="utf-8")
    polish_svg(path)
    return svg_size(path.read_text(encoding="utf-8"))


_LATO = None


def text_px(s: str, size: float = 15) -> float:
    """Width of a line of Lato text in px (Pillow with the Lato font when
    available, else an average character width)."""
    global _LATO
    if _LATO is None:
        _LATO = False
        try:
            from PIL import ImageFont
            for cand in ("/usr/share/fonts/truetype/lato/Lato-Regular.ttf",
                         os.path.expandvars(r"%WINDIR%\Fonts\Lato-Regular.ttf"),
                         os.path.expanduser("~/.local/share/fonts/Lato-Regular.ttf")):
                if Path(cand).exists():
                    _LATO = ImageFont.truetype(cand, 100)
                    break
        except Exception:
            _LATO = False
    if _LATO:
        return _LATO.getlength(s) * size / 100
    return len(s) * 0.52 * size


def polish_svg(path: Path) -> None:
    """Fixes applied to every cached SVG on every build (idempotent, no new
    rendering): sequence-diagram notes as wide as their text (Mermaid sizes
    a note before it knows the font, and never widens one whose lines the
    author broke with <br/>), and larger step numbers (autonumber)."""
    svg = path.read_text(encoding="utf-8")
    orig = svg
    vb = re.search(r'viewBox="\s*([-\d.]+)[\s,]+([-\d.]+)[\s,]+([\d.]+)[\s,]+([\d.]+)"', svg)
    vx, vy, vw, vh = (float(v) for v in vb.groups())
    lo, hi = vx, vx + vw

    def note(m):
        nonlocal lo, hi
        g = m.group(0)
        r = re.search(r'<rect x="([-\d.]+)" y="[-\d.]+"[^>]*?width="([\d.]+)"[^>]*class="note"', g)
        if not r:
            return g
        x, w = float(r.group(1)), float(r.group(2))
        lines = [re.sub(r"<[^>]+>", "", t) for t in re.findall(r'<text[^>]*class="noteText"[^>]*>(.*?)</text>', g)]
        need = max((text_px(l.replace("&amp;", "&").replace("&lt;", "<").replace("&gt;", ">")) for l in lines), default=0) + 20
        if need <= w + 0.5:
            return g
        nx = x - (need - w) / 2
        lo, hi = min(lo, nx - 2), max(hi, nx + need + 2)
        return g.replace(r.group(0), r.group(0).replace(f'x="{r.group(1)}"', f'x="{nx:.2f}"', 1)
                         .replace(f'width="{r.group(2)}"', f'width="{need:.2f}"', 1), 1)

    svg = re.sub(r'<g data-et="note"[^>]*>.*?</g>', note, svg, flags=re.S)
    if lo < vx or hi > vx + vw:
        nvx, nvw = lo, hi - lo
        svg = svg.replace(vb.group(0), f'viewBox="{nvx:g} {vy:g} {nvw:g} {vh:g}"', 1)
        svg = re.sub(r'(<svg\b[^>]*?\swidth=")[^"]*(")', lambda m: f"{m.group(1)}{nvw:g}{m.group(2)}", svg, count=1)
    # a subgraph title that an edge runs through moves to the left (else the
    # right) end of the subgraph's top edge, where no edge crosses it
    if 'class="cluster-label"' in svg and "flowchart-link" in svg:
        sh = svg_shapes(svg)

        def crossed(x, y, w, h):
            return any(x + 1 < p[0] < x + w - 1 and y + 1 < p[1] < y + h - 1
                       for pts in sh["edges"] for p in pts)
        edits = []
        for (x, y, w, h, span, (px, py), box) in sh["titles"]:
            if not crossed(x, y, w, h):
                continue
            for nx in (box[0] + 6, box[0] + box[2] - w - 6):
                if nx >= box[0] and not crossed(nx, y, w, h):
                    edits.append((span, nx - px))
                    break
        for (a, b), lx in sorted(edits, reverse=True):
            tag = svg[a:b]
            tag2 = re.sub(r"translate\(\s*[-\d.e+]+", f"translate({lx:.3f}", tag, count=1)
            svg = svg[:a] + tag2 + svg[b:]
    # edge labels printed over each other (dagre puts a self-loop's label
    # where another label is): the later one moves down (else up) to the
    # nearest free place
    lab_rx = re.compile(r'<g class="edgeLabel"[^>]*?transform="translate\(\s*([-\d.e+]+)[\s,]+([-\d.e+]+)\)"[^>]*>'
                        r'<g class="label"[^>]*?transform="translate\(\s*([-\d.e+]+)[\s,]+([-\d.e+]+)\)"[^>]*>'
                        r'<g><rect class="background"[^>]*?x="([-\d.e+]+)" y="([-\d.e+]+)" width="([\d.e+]+)" height="([\d.e+]+)"')
    labs = []
    for m in lab_rx.finditer(svg):
        X, Y, a, b, rx_, ry, w, h = (float(v) for v in m.groups())
        if w > 1 and h > 1:
            did = re.search(r'data-id="([^"]+)"', m.group(0))
            labs.append([X + a + rx_, Y + b + ry, w, h, m, did.group(1) if did else None])
    if len(labs) >= 2:
        _, _, nodes = svg_boxes(svg)
        paths = {}
        for pm in re.finditer(r"<path\b[^>]*>", svg):
            pid, d = _attr(pm.group(0), "id"), _attr(pm.group(0), "d")
            if pid and d:
                paths[re.sub(r"^my-svg-", "", pid)] = _path_points(d, 0, 0)

        def hit(p, q):
            return (min(p[0] + p[2], q[0] + q[2]) - max(p[0], q[0]) > 2
                    and min(p[1] + p[3], q[1] + q[3]) - max(p[1], q[1]) > 2)

        def dist(L, y):
            # from the label's centre to its own edge (0 when unknown)
            pts = paths.get(L[5] or "", [])
            cx, cy = L[0] + L[2] / 2, y + L[3] / 2
            return min((((px - cx) ** 2 + (py - cy) ** 2) ** 0.5 for px, py in pts), default=0)
        moves = []
        for i, L in enumerate(labs):
            clash = [o for o in labs[:i] if hit(L, o)]
            if not clash:
                continue
            # move this label or the one it covers: the move that keeps the
            # moved label closest to its own edge
            best = None
            steps = sorted(((dx, dy) for dx in range(-96, 97, 8) for dy in range(-96, 97, 4) if dx or dy),
                           key=lambda t: abs(t[0]) + abs(t[1]))
            for M in [L] + clash:
                others = [o for o in labs if o is not M]
                # (the label's opaque box must not hide another edge either)
                foreign = [pt for k2, pts in paths.items() if k2 != M[5] for pt in pts]
                for dx, dy in steps:
                    cand = (M[0] + dx, M[1] + dy, M[2], M[3])
                    if (not any(hit(cand, o) for o in others) and not any(hit(cand, n) for n in nodes)
                            and not any(cand[0] - 2 < px < cand[0] + cand[2] + 2 and cand[1] - 2 < py < cand[1] + cand[3] + 2
                                        for px, py in foreign)):
                        score = dist((M[0] + dx, 0, M[2], M[3], None, M[5]), M[1] + dy) + (abs(dx) + abs(dy)) / 4
                        if best is None or score < best[0]:
                            best = (score, M, dx, dy)
            if best:
                _, M, dx, dy = best
                M[0] += dx
                M[1] += dy
                moves = [mv for mv in moves if mv[0] is not M[4]] + [(M[4], M)]
        for m, L in sorted(moves, key=lambda t: -t[0].start()):
            # new translate of the edgeLabel group: its box moved by (dx, dy)
            nx = L[0] - float(m.group(3)) - float(m.group(5))
            ny = L[1] - float(m.group(4)) - float(m.group(6))
            tag = m.group(0)
            tag2 = re.sub(r"translate\(\s*[-\d.e+]+[\s,]+[-\d.e+]+", f"translate({nx:.3f}, {ny:.3f}", tag, count=1)
            svg = svg[:m.start()] + tag2 + svg[m.end():]
    # step numbers (autonumber): 14 px digits in a larger circle
    svg = svg.replace('<circle cx="15" cy="15" r="6"/>', '<circle cx="15" cy="15" r="7.5"/>')
    num = "#my-svg .sequenceNumber{font-size:14px !important;}"
    if 'class="sequenceNumber"' in svg and num not in svg and "</style>" in svg:
        svg = svg.replace("</style>", num + "</style>", 1)
    if svg != orig:
        path.write_text(svg, encoding="utf-8")


EDGE_LABEL_CHARS = 26  # characters that fit on one line of an edge label (200 px)


def break_long_words(label: str, limit: int = EDGE_LABEL_CHARS) -> str:
    """Put a line break (<br/>) after a "/" (else ":", ".", "-", "_") in every
    word of an edge label that is too long for one line; nothing else changes."""
    def split(word: str) -> str:
        pieces = []
        while len(word) > limit:
            head = word[:limit]
            cut = max((i + 1 for i, ch in enumerate(head) if ch == "/" and i > 0), default=0)
            if cut < 6:
                cut = max((i + 1 for i, ch in enumerate(head) if ch in ":.-_(=," and i > 0), default=0)
            if cut < 6:  # no break in the first `limit` characters: the first one after them
                cut = min((i + 1 for i, ch in enumerate(word[:limit + 6]) if ch in "/:.-_(=," and i >= limit - 1
                           and i + 1 < len(word)), default=0)
            if cut < 6:
                break
            pieces.append(word[:cut])
            word = word[cut:]
        return "<br/>".join(pieces + [word])
    parts = re.split(r"(<br\s*/?>)", label)
    return "".join(p if p.lower().startswith("<br") else re.sub(r"[^\s\"]+", lambda m: split(m.group(0)), p)
                   for p in parts)


def wrap_words(label: str, limit: int) -> str:
    """Lines of at most `limit` characters joined with <br/> (a participant
    box of a sequence diagram: Mermaid does not wrap a label that already has
    a <br/>, and hyphenates words that are too long)."""
    out = []
    for part in re.split(r"<br\s*/?>", label):
        words = break_long_words(part, limit).replace("<br/>", " ").split()
        line = ""
        for w in words:
            if line and len(line) + 1 + len(w) > limit:
                out.append(line)
                line = w
            else:
                line = (line + " " + w).strip()
        out.append(line)
    return "<br/>".join(out)


# ---- choosing between renderings of the same flowchart

SUBGRAPH_RE = re.compile(r"^\s*subgraph\s+([^\s\[\"]+)")
_SVG_TAG = re.compile(r"<(/?)([A-Za-z][\w:.-]*)([^>]*?)(/?)>")


def top_subgraphs(code: str) -> list[str]:
    """Ids of the top-level subgraphs of a flowchart, in source order."""
    ids, depth = [], 0
    for line in code.splitlines():
        m = SUBGRAPH_RE.match(line)
        if m:
            if depth == 0:
                ids.append(m.group(1))
            depth += 1
        elif line.strip() == "end" and depth:
            depth -= 1
    return ids


def reverse_subgraphs(code: str) -> str:
    """The same flowchart with its top-level subgraph blocks declared in
    reverse order; every other line stays where it is. dagre often lays out
    sibling subgraphs (and the chains inside them) against their source
    order, and declaring them the other way round turns them back."""
    out, blocks, depth = [], [], 0
    for line in code.splitlines():
        if SUBGRAPH_RE.match(line):
            if depth == 0:
                blocks.append([])
                out.append(len(blocks) - 1)
            depth += 1
            blocks[-1].append(line)
        elif depth:
            blocks[-1].append(line)
            if line.strip() == "end":
                depth -= 1
        else:
            out.append(line)
    order = blocks[::-1]
    return "\n".join(l for x in out for l in (order[x] if isinstance(x, int) else [x]))


def _attr(attrs: str, name: str) -> str | None:
    m = re.search(r'\s' + name + r'="([^"]*)"', attrs)
    return m.group(1) if m else None


def svg_boxes(svg: str) -> tuple[dict, list, list]:
    """Boxes (x, y, w, h) in diagram coordinates of a Mermaid flowchart SVG:
    clusters by subgraph id, edge labels, nodes (rectangles and diamonds)."""
    clusters, labels, nodes = {}, [], []
    stack = []  # one entry per open <g>: [dx, dy, kind, key, done]
    for m in _SVG_TAG.finditer(svg):
        close, tag, attrs, self_close = m.groups()
        if tag == "g":
            if close:
                if stack:
                    stack.pop()
                continue
            if self_close:
                continue
            dx, dy = (stack[-1][0], stack[-1][1]) if stack else (0.0, 0.0)
            t = re.search(r"translate\(\s*([-\d.e+]+)[\s,]+([-\d.e+]+)", _attr(attrs, "transform") or "")
            if t:
                dx, dy = dx + float(t.group(1)), dy + float(t.group(2))
            cls = (_attr(attrs, "class") or "").split()
            kind = key = None
            if "cluster" in cls:
                kind, key = "cluster", re.sub(r"^my-svg-", "", _attr(attrs, "id") or "")
            elif "edgeLabel" in cls:
                kind = "label"
            elif "node" in cls:
                kind = "node"
            stack.append([dx, dy, kind, key, False])
        elif tag in ("rect", "polygon") and not close and stack:
            owner = next((fr for fr in reversed(stack) if fr[2]), None)
            if owner is None or owner[4]:
                continue
            ox, oy = stack[-1][0], stack[-1][1]
            t = re.search(r"translate\(\s*([-\d.e+]+)[\s,]+([-\d.e+]+)", _attr(attrs, "transform") or "")
            if t:
                ox, oy = ox + float(t.group(1)), oy + float(t.group(2))
            try:
                if tag == "rect":
                    w, h = float(_attr(attrs, "width")), float(_attr(attrs, "height"))
                    box = (ox + float(_attr(attrs, "x") or 0), oy + float(_attr(attrs, "y") or 0), w, h)
                else:
                    pts = [float(v) for v in re.split(r"[\s,]+", (_attr(attrs, "points") or "").strip()) if v]
                    xs, ys = pts[0::2], pts[1::2]
                    box = (ox + min(xs), oy + min(ys), max(xs) - min(xs), max(ys) - min(ys))
            except (TypeError, ValueError):
                continue  # no size (an empty label background): keep looking
            owner[4] = True
            if owner[2] == "cluster":
                clusters[owner[3]] = box
            elif owner[2] == "label":
                labels.append(box)
            else:
                nodes.append(box)
    return clusters, labels, nodes


def _path_points(d: str, ox: float, oy: float) -> list[tuple[float, float]]:
    """Points along an SVG path (M/L/C/Q, absolute): every end point and, on
    curves, three points of the curve itself."""
    pts: list[tuple[float, float]] = []
    toks = re.findall(r"[MLCQZmlcqz]|-?[\d.]+(?:e[-+]?\d+)?", d)
    i, cmd, cur = 0, "M", (0.0, 0.0)

    def num():
        nonlocal i
        v = float(toks[i])
        i += 1
        return v
    try:
        while i < len(toks):
            if re.match(r"[A-Za-z]", toks[i]):
                cmd = toks[i]
                i += 1
                if cmd in "Zz":
                    continue
            if cmd in "ML":
                cur = (num(), num())
                pts.append(cur)
            elif cmd == "C":
                p1, p2, p3 = (num(), num()), (num(), num()), (num(), num())
                for t in (0.25, 0.5, 0.75):
                    a, b, c, e = (1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t * t, t ** 3
                    pts.append((a * cur[0] + b * p1[0] + c * p2[0] + e * p3[0],
                                a * cur[1] + b * p1[1] + c * p2[1] + e * p3[1]))
                cur = p3
                pts.append(cur)
            elif cmd == "Q":
                p1, p2 = (num(), num()), (num(), num())
                pts.append((0.25 * cur[0] + 0.5 * p1[0] + 0.25 * p2[0], 0.25 * cur[1] + 0.5 * p1[1] + 0.25 * p2[1]))
                cur = p2
                pts.append(cur)
            else:
                i += 1
    except (IndexError, ValueError):
        pass
    return [(x + ox, y + oy) for x, y in pts]


def svg_shapes(svg: str) -> dict:
    """Like svg_boxes, plus the title box of every subgraph and the points of
    every edge, in diagram coordinates."""
    clusters, labels, nodes = svg_boxes(svg)
    titles, edges = [], []
    stack = []  # [dx, dy] per open <g>
    for m in _SVG_TAG.finditer(svg):
        close, tag, attrs, self_close = m.groups()
        if tag == "g":
            if close:
                if stack:
                    stack.pop()
                continue
            if self_close:
                continue
            dx, dy = (stack[-1][0], stack[-1][1]) if stack else (0.0, 0.0)
            t = re.search(r"translate\(\s*([-\d.e+]+)[\s,]+([-\d.e+]+)", _attr(attrs, "transform") or "")
            if t:
                dx, dy = dx + float(t.group(1)), dy + float(t.group(2))
            stack.append([dx, dy])
            if "cluster-label" in (_attr(attrs, "class") or "").split():
                # the title: from its left edge to the same distance on the
                # other side of the subgraph's centre line
                best = None
                for box in clusters.values():
                    if box[0] - 1 <= dx <= box[0] + box[2] and abs(dy - box[1]) < 30:
                        if best is None or abs(dy - box[1]) < abs(dy - best[1]):
                            best = box
                if best:
                    # its width: from the text (a title moved aside is no
                    # longer centred), else from its distance to the centre line
                    chunk = svg[m.end(): svg.find("</text>", m.end())]
                    rows = [re.sub(r"<[^>]+>", "", r) for r in re.split(r'<tspan class="text-outer-tspan', chunk)[1:]]
                    rows = [re.sub(r"^[^>]*>", "", r) if r.startswith(" ") else r for r in rows]
                    w = max((text_px(r.strip()) for r in rows if r.strip()), default=0) + 4
                    if w <= 4:
                        w = 2 * (best[0] + best[2] / 2 - dx)
                    if w > 4:
                        # (box, the tag's span, the offset of its parent, the subgraph box)
                        titles.append((dx, dy, w, 22.0, m.span(), (stack[-2][0], stack[-2][1]) if len(stack) > 1
                                       else (0.0, 0.0), best))
        elif tag == "path" and not close:
            cls = _attr(attrs, "class") or ""
            pid = _attr(attrs, "id") or ""
            if "flowchart-link" in cls or "transition" in cls or re.match(r"my-svg-L[-_]", pid):
                ox, oy = (stack[-1][0], stack[-1][1]) if stack else (0.0, 0.0)
                pts = _path_points(_attr(attrs, "d") or "", ox, oy)
                if len(pts) >= 2:
                    edges.append(pts)
    return {"clusters": clusters, "labels": labels, "nodes": nodes, "titles": titles, "edges": edges}


def subgraph_parents(code: str) -> dict[str, str]:
    """{subgraph id: id of the subgraph it is declared in} of a flowchart."""
    parents, stack = {}, []
    for line in code.splitlines():
        m = SUBGRAPH_RE.match(line)
        if m:
            if stack:
                parents[m.group(1)] = stack[-1]
            stack.append(m.group(1))
        elif line.strip() == "end" and stack:
            stack.pop()
    return parents


def layout_faults(svg: str, order: list[str], parents: dict | None = None) -> int:
    """Faults of a rendered flowchart: edge labels that overlap another label
    or a node, pairs of top-level subgraphs drawn against their source
    order (`order`: ids in source order; left to right within a row, else top
    to bottom), and nested subgraphs drawn outside the subgraph that holds
    them (`parents`, from subgraph_parents)."""
    clusters, labels, nodes = svg_boxes(svg)
    nest = 0
    for child, parent in (parents or {}).items():
        a, b = clusters.get(child), clusters.get(parent)
        if a and b and (a[0] < b[0] - 2 or a[1] < b[1] - 2
                        or a[0] + a[2] > b[0] + b[2] + 2 or a[1] + a[3] > b[1] + b[3] + 2):
            nest += 3

    def hit(a, b):
        return (min(a[0] + a[2], b[0] + b[2]) - max(a[0], b[0]) > 2
                and min(a[1] + a[3], b[1] + b[3]) - max(a[1], b[1]) > 2)

    faults = sum(hit(a, b) for i, a in enumerate(labels) for b in labels[i + 1:])
    faults += sum(hit(a, b) for a in labels for b in nodes)
    # edges: one that runs through a node that is not its end, one that
    # crosses a subgraph title, one so short that its label hides it
    shapes = svg_shapes(svg)

    def inside(p, b, m):
        return b[0] + m < p[0] < b[0] + b[2] - m and b[1] + m < p[1] < b[1] + b[3] - m
    for pts in shapes["edges"]:
        n = len(pts)
        inner = pts[max(1, n // 5): n - max(1, n // 5)] if n > 4 else pts[1:-1]
        if any(inside(p, b, 5) for p in inner for b in nodes):
            faults += 1
        if any(inside(p, t, 1) for p in pts for t in shapes["titles"]):
            faults += 1
        if any(inside(pts[0], b, -4) and inside(pts[-1], b, -4) for b in labels):
            faults += 1
    boxes = [clusters[i] for i in order if i in clusters]
    if len(boxes) == len(order):
        def before(a, b):
            row = min(a[1] + a[3], b[1] + b[3]) - max(a[1], b[1]) > 0.3 * min(a[3], b[3])
            return a[0] < b[0] if row else a[1] < b[1]
        faults += sum(before(boxes[j], boxes[i]) for i in range(len(boxes)) for j in range(i + 1, len(boxes)))
    return faults + nest


def sanitize_mermaid(code: str) -> str:
    """Render-time fixes that keep the course text unchanged.

    In a sequenceDiagram a ';' ends a statement, so a ';' inside a message
    text ("A->>B: x; y") breaks the parse; mermaid's entity #59; is a ';'.
    """
    if FLOW_DIR.match(code):
        # "A -.text.-> B": text ending in "o" or "x" is read as a circle or
        # cross arrow head ("routes to" is drawn as "routes t"); the
        # equivalent "A -.->|text| B" has no such ambiguity
        code = re.sub(r"-\.[ \t]*([^\s.|>\-\"][^.|\"\n]*?)[ \t]*\.->", r"-.->|\1|", code)
        # edge labels wrap at a fixed 200 px whatever wrappingWidth says, and a
        # longer word is cut anywhere ("/var/run/containerd/container" +
        # "d.sock"): break such words after a "/" (or ":", ".", "-") instead
        code = re.sub(r"([->=]\s*)\|([^|\n]*)\|",
                      lambda m: m.group(1) + "|" + break_long_words(m.group(2)) + "|", code)
        code = re.sub(r"((?:--|==|-\.)\s*)\"([^\"\n]*)\"(\s*(?:-->|---|==>|===|\.->|\.-))",
                      lambda m: m.group(1) + '"' + break_long_words(m.group(2)) + '"' + m.group(3), code)
        # a word longer than the wrapping width is cut in the middle
        # ("/var/run/containerd/container" + "d.sock"): widen it for this diagram
        labels = [a or b for a, b in re.findall(r'"([^"]*)"|\|([^|]*)\|', code)]
        words = re.findall(r"[^\s]+", re.sub(r"<br\s*/?>", " ", " ".join(labels)))
        longest = max((len(w) for w in words), default=0)
        need = int(longest * 8.4) + 16
        # a label the author broke with <br/> keeps exactly those lines:
        # the wrapping width holds its longest line
        node_labels = re.findall(r'[\[({]"?([^"\[\]{}()|\n]*<br\s*/?>[^"\[\]{}()|\n]*)"?[\])}]', code)
        lines = [l.strip() for lab in node_labels for l in re.split(r"<br\s*/?>", lab)]
        if lines:
            need = max(need, int(max(len(l) for l in lines) * 7.9) + 24)
        need = min(need, 460)
        # a subgraph without its own direction follows the diagram's (dagre
        # lays a subgraph with no edges to the outside the other way round)
        m = FLOW_DIR.match(code)
        if m:
            d = m.group(2)
            out = []
            lines = code.splitlines()
            for k, line in enumerate(lines):
                out.append(line)
                if re.match(r"^\s*subgraph\s", line):
                    nxt = lines[k + 1] if k + 1 < len(lines) else ""
                    if not re.match(r"^\s*direction\s", nxt):
                        out.append(re.match(r"^(\s*)", line).group(1) + "  direction " + d)
            code = "\n".join(out)
        if need > WRAP_PX:
            code = '%%{init: {"flowchart": {"wrappingWidth": ' + str(need) + '}}}%%\n' + code
    if code.lstrip().startswith("sequenceDiagram"):
        # actor boxes and message wrapping: wide with few participants,
        # narrower with many, so the diagram still fits the page
        ids = set()
        for line in code.splitlines():
            m = re.match(r"^\s*(?:participant|actor)\s+(\S+)", line)
            if m:
                ids.add(m.group(1))
            m = re.match(r"^\s*([^\s:;+-]+)\s*-[-x)>]*>>?[+-]?\s*([^\s:;+-]+)\s*:", line)
            if m:
                ids.update(m.groups())
        n = len(ids)
        width = 190 if n <= 3 else 170 if n == 4 else 150 if n == 5 else 130
        word = int((width - 20) / 7.5)
        code = ('%%{init: {"sequence": {"width": ' + str(width) + ', "actorMargin": '
                + str(40 if n <= 4 else 30) + '}}}%%\n' + code)
        fixed = []
        for line in code.splitlines():
            m = re.match(r"^(\s*[^:;]+:)(.*)$", line)  # messages and notes: "A->>B: text"
            if m and ";" in m.group(2):
                line = m.group(1) + m.group(2).replace(";", "#59;")
            # a word wider than an actor box is cut and hyphenated by Mermaid
            # ("external-provision-er", "selecte-d-node"): break it after a
            # "/" (else ".", "-", "_") instead
            m = re.match(r"^(\s*(?:participant|actor)\s+\S+\s+as\s+)(.*)$", line)
            if m:
                line = m.group(1) + wrap_words(m.group(2), word)
            else:
                m = re.match(r"^(\s*[^:]+:)(.*)$", line)
                if m and not re.match(r"^\s*(%%|autonumber|title)", line):
                    line = m.group(1) + break_long_words(m.group(2), word)
            fixed.append(line)
        code = "\n".join(fixed)
    return code


# Page geometry used by template/book.typ `diagram` (keep in sync): a diagram is
# drawn at 0.62 pt per CSS px, at most the text width and 75% of the text height.
TEXT_W_PT = (210 - 2 * 24) / 25.4 * 72
TEXT_H_PT = (297 - 26 - 24) / 25.4 * 72
# Labels are 15 px, drawn at 9.3 pt x the scale: below 0.75 they print smaller than 7 pt.
FLIP_BELOW = 0.75  # try the other direction when a flowchart is drawn smaller than this
FLIP_GAIN = 1.3    # ... and use it when it is drawn at least this much larger
TURN_BELOW = 0.55  # still smaller than this: turned by 90 degrees, on a page of its own
TURN_GAIN = 1.3    # ... when that draws it at least this much larger
# the text around a diagram talks about its layout: never draw it the other way
# ("on the right", "left-hand", "the left column"; not "the right class",
# "sits right after", "no tables left")
SIDES = re.compile(r"\b(?:on|at) the (?:far )?(?:left|right)\b"
                   r"|\bto the (?:left|right)(?:\s*[.,;:)]|\s+(?:of|side|edge|column|half)\b|$)"
                   r"|\b(?:left|right)[- ](?:hand|side|column|half|edge)\b"
                   r"|\b(?:leftmost|rightmost)\b|\b(?:left|right) to (?:right|left)\b", re.I)
FLOW_DIR = re.compile(r"^(\s*(?:flowchart|graph)\s+)(TD|TB|BT|LR|RL)\b")
# a state diagram drawn left to right ("direction LR" on its first lines)
STATE_DIR = re.compile(r"^(\s*stateDiagram(?:-v2)?[ \t]*\n(?:\s*%%.*\n)*\s*direction\s+)(TB|BT|LR|RL)\b")
# any state diagram (its first line)
STATE_ANY = re.compile(r"^(\s*stateDiagram(?:-v2)?[ \t]*\n)")


FLOW_LR = re.compile(r"^\s*(?:flowchart|graph)\s+(?:LR|RL)\b")
STRIP_ASPECT = 4.5   # a left-to-right diagram at least this wide for its height ...
STRIP_MIN = 0.8      # ... is cut into 2-4 strips that print at this scale or larger
STRIP_GAIN = 1.25    # ... when that prints it this much larger than otherwise
STRIP_GAP_PT = 10    # space between strips (template `diagram`)


def strip_cuts(svg: str, w: float, h: float) -> tuple[list[float], float] | None:
    """Cut positions (px, from 0 to w) for a long flat diagram: between
    nodes and edge labels (never through one), near equal widths; and the
    scale the strips print at. None when no cut works."""
    if w < STRIP_ASPECT * h:
        return None
    clusters, labels, nodes = svg_boxes(svg)
    obstacles = nodes + labels + [b for b in clusters.values() if b[2] < 0.5 * w]
    def free(x):
        return all(not (b[0] - 6 <= x <= b[0] + b[2] + 6) for b in obstacles)
    for k in (2, 3, 4):
        cuts = [0.0]
        for j in range(1, k):
            t = j * w / k
            best = None
            for d in range(0, int(w / (2 * k))):
                for x in (t - d, t + d):
                    if cuts[-1] + 40 < x < w - 40 and free(x):
                        best = x
                        break
                if best is not None:
                    break
            if best is None:
                break
            cuts.append(best)
        else:
            cuts.append(w)
            widest = max(b - a for a, b in zip(cuts, cuts[1:]))
            natural = 0.62
            k_pt = min(natural, TEXT_W_PT / widest, (0.85 * TEXT_H_PT - (k - 1) * STRIP_GAP_PT) / (k * h))
            scale = k_pt / natural
            if scale >= STRIP_MIN:
                return [round(c, 1) for c in cuts], scale
    return None


def diagram_scale(w: float, h: float, turned: bool = False) -> float:
    natural = w * 0.62
    if turned:  # own page, turned: the text height becomes the width
        return min(natural, TEXT_H_PT - 30, (TEXT_W_PT - 6) * w / h) / natural
    return min(natural, TEXT_W_PT, 0.85 * TEXT_H_PT * w / h) / natural


def run_mmdc(items: list[tuple[Path, str]], cfg_text: str) -> None:
    """Render (dest, code) pairs with ONE mermaid-cli process (one browser).

    The browser runs headless with a new, temporary profile (never a profile
    of a browser that is already open) and without DISPLAY, and is closed
    when mermaid-cli ends."""
    chrome = find_chrome()
    log(f"mermaid: rendering {len(items)} diagram(s) with {chrome}")
    batch = BUILD / "mermaid" / "batch"
    if batch.exists():
        shutil.rmtree(batch)
    batch.mkdir()
    profile = Path(tempfile.mkdtemp(prefix="ebook-mermaid-chrome-"))
    (batch / "config.json").write_text(cfg_text, encoding="utf-8")
    (batch / "puppeteer.json").write_text(json.dumps(
        {"executablePath": chrome, "headless": True, "userDataDir": str(profile)}), encoding="utf-8")
    md = []
    for _, code in items:
        md += ["```mermaid", sanitize_mermaid(code), "```", ""]
    (batch / "in.md").write_text("\n".join(md), encoding="utf-8")
    env = {k: v for k, v in os.environ.items() if k not in ("DISPLAY", "WAYLAND_DISPLAY")}
    env.update(PUPPETEER_SKIP_DOWNLOAD="true", PUPPETEER_EXECUTABLE_PATH=chrome)
    cmd = [tool("npx"), "-y", MERMAID_CLI, "-i", "in.md", "-o", "out.md", "-e", "svg",
           "-c", "config.json", "-p", "puppeteer.json", "-b", "white", "-q"]
    try:
        r = run(cmd, cwd=batch, env=env)
    finally:
        shutil.rmtree(profile, ignore_errors=True)
    if r.returncode != 0:
        sys.exit(f"mermaid-cli failed:\n{r.stdout}\n{r.stderr}")
    for i, (dest, _) in enumerate(items, start=1):
        produced = batch / f"out-{i}.svg"
        if not produced.exists():
            sys.exit(f"mermaid-cli did not produce {produced.name}")
        shutil.move(produced, dest)
        fix_svg(dest)
    shutil.rmtree(batch)


def render_mermaid(diagrams: dict[str, str], contexts: dict[str, str]) -> dict:
    """Render every diagram (cached by content hash + config) and pick its layout.

    A flowchart that would be drawn too small (a wide top-down tree, a long
    left-right chain) is also rendered in the other direction (TD <-> LR); the
    larger result is used. Only the layout direction changes, never the content.
    """
    mdir = BUILD / "mermaid"
    mdir.mkdir(parents=True, exist_ok=True)
    cfg_text = json.dumps(MERMAID_CONFIG, sort_keys=True)
    cfg_hash = hashlib.sha1((MERMAID_CLI + RENDER_VERSION + cfg_text).encode()).hexdigest()[:8]
    main = {h: mdir / f"{h}-{cfg_hash}.svg" for h in diagrams}
    todo = [(main[h], code) for h, code in diagrams.items() if not main[h].exists()]
    log(f"mermaid: {len(diagrams)} diagrams, {len(diagrams) - len(todo)} cached, {len(todo)} to render")
    if todo:
        run_mmdc(todo, cfg_text)
    for f in main.values():
        polish_svg(f)

    sizes = {h: svg_size(main[h].read_text(encoding="utf-8")) for h in diagrams}
    # Other renderings of a flowchart, all in a second batch:
    #  - the other direction (TD <-> LR) when it is drawn small, or when edge
    #    labels collide, unless the text around it talks about left and right;
    #  - with two or more top-level subgraphs: the subgraphs declared in
    #    reverse order (dagre often draws sibling subgraphs right to left).
    # Each candidate: (file, code, flipped, reordered).
    cands = {h: [(main[h], code, False, False)] for h, code in diagrams.items()}
    for h, code in diagrams.items():
        rx_dir = FLOW_DIR if FLOW_DIR.match(code) else STATE_DIR
        m = rx_dir.match(code)
        # a state diagram without a direction (drawn top-down): its left-right
        # rendering is the other candidate (dagre often puts a self-loop's
        # label on top of another label)
        plain_state = None if m else STATE_ANY.match(code)
        if not m and not plain_state:
            continue
        order = top_subgraphs(code)
        faults = layout_faults(main[h].read_text(encoding="utf-8"), order, subgraph_parents(code))
        flip = (not SIDES.search(contexts.get(h, ""))
                and (diagram_scale(*sizes[h]) < FLIP_BELOW or faults > 0))
        if m:
            other = ("LR" if m.group(2) in ("TD", "TB", "BT") else "TD" if rx_dir is FLOW_DIR else "TB")
            def flipped(vcode, other=other, rx_dir=rx_dir):
                return rx_dir.sub(r"\g<1>" + other, vcode, count=1)
        else:
            other = "LR"
            def flipped(vcode):
                return STATE_ANY.sub(r"\g<1>  direction LR\n", vcode, count=1)
        variants = [("", code, False)] + ([("-rev", reverse_subgraphs(code), True)] if len(order) >= 2 else [])
        for suffix, vcode, rev in variants:
            if rev:
                cands[h].append((mdir / f"{h}-{cfg_hash}{suffix}.svg", vcode, False, True))
            if flip:
                cands[h].append((mdir / f"{h}-{cfg_hash}-{other}{suffix}.svg", flipped(vcode), True, rev))
    todo = [(f, code) for cs in cands.values() for f, code, _, _ in cs[1:] if not f.exists()]
    if todo:
        log(f"mermaid: {len(todo)} other rendering(s) of flowcharts (direction, subgraph order)")
        run_mmdc(todo, cfg_text)
    for cs in cands.values():
        for f, _, _, _ in cs[1:]:
            polish_svg(f)

    index = {}
    flipped, reordered, stripped = [], [], []
    for h, code in diagrams.items():
        w, hh = sizes[h]
        index[h] = {"file": main[h].name, "w": w, "h": hh}
        if len(cands[h]) > 1:
            order = top_subgraphs(code)
            parents = subgraph_parents(code)
            rated = []
            for f, _, fl, rev in cands[h]:
                svg = f.read_text(encoding="utf-8")
                rated.append({"file": f.name, "size": svg_size(svg), "flipped": fl, "reordered": rev,
                              "faults": layout_faults(svg, order, parents)})
            for c in rated:
                c["scale"] = diagram_scale(*c["size"])
            # the direction that prints larger (as before), then the fewest
            # faults; the other direction only if it is not much smaller
            base = rated[0]["scale"]
            flip_scale = max((c["scale"] for c in rated if c["flipped"]), default=0)
            prefer_flip = base < FLIP_BELOW and flip_scale >= FLIP_GAIN * base
            pref_scale = flip_scale if prefer_flip else base
            pool = [c for c in rated if c["flipped"] == prefer_flip or c["scale"] >= 0.75 * pref_scale]
            best = min(pool, key=lambda c: (c["faults"], c["flipped"] != prefer_flip, c["reordered"]))
            index[h] = {"file": best["file"], "w": best["size"][0], "h": best["size"][1],
                        "faults": best["faults"]}
            if best["flipped"]:
                index[h]["flipped"] = True
                flipped.append(h)
            if best["reordered"]:
                index[h]["reordered"] = True
                reordered.append(h)
        e = index[h]
        if diagram_scale(e["w"], e["h"]) < TURN_BELOW and \
                diagram_scale(e["w"], e["h"], True) >= TURN_GAIN * diagram_scale(e["w"], e["h"]):
            e["turn"] = True
        # a long flat left-to-right chain prints larger cut into strips under
        # each other than turned or drawn top-down as a narrow column
        st = strip_cuts(main[h].read_text(encoding="utf-8"), *sizes[h]) if FLOW_LR.match(code) else None
        if st:
            cuts, sscale = st
            now = diagram_scale(e["w"], e["h"], e.get("turn", False))
            if sscale >= STRIP_GAIN * now:
                index[h] = {"file": main[h].name, "w": sizes[h][0], "h": sizes[h][1], "strips": cuts}
                stripped.append(h)
    if flipped:
        log(f"mermaid: {len(flipped)} flowchart(s) drawn in the other direction to stay readable")
    if reordered:
        log(f"mermaid: {len(reordered)} flowchart(s) with their subgraphs declared in reverse order"
            " (drawn in source order)")
    if stripped:
        log(f"mermaid: {len(stripped)} long left-to-right chain(s) cut into strips")
    (mdir / "index.json").write_text(json.dumps(index, indent=1), encoding="utf-8")
    keep = {f.name for cs in cands.values() for f, _, _, _ in cs}
    for stale in mdir.glob("*.svg"):  # diagrams removed from the course, or an old config
        if stale.name not in keep:
            stale.unlink()
    return index


# ----------------------------------------------------------------- assemble --

def part_lines(parts: list[dict], titles: dict, parts_info: dict) -> list[str]:
    L = []
    for p in parts:
        info = parts_info.get(p["key"], [])
        for key, col, old, new in PART_INFO_OVERRIDES:
            if key == p["key"]:
                info = [(k, new if (k == col and v == old) else v) for k, v in info]
        info_t = "(" + "".join(f"({tstr(k)}, {tstr(v)}), " for k, v in info) + ")"
        chs = "(" + "".join(f"({tstr(c['label'])}, {tstr(titles[c['id']])}), " for c in p["chapters"]) + ")"
        L.append(f"#part({tstr(p['title'])}, info: {info_t}, chapters: {chs})")
        for c in p["chapters"]:
            L.append(f'#include "/build/chapters/{c["id"]}.typ"')
    return L


def assemble(parts: list[dict], howto: dict, titles: dict, parts_info: dict) -> Path:
    L = [
        "// generated by ebook/build.py - do not edit",
        '#import "/template/book.typ": *',
        f"#show: book.with(title: {tstr(TITLE)})",
        f"#cover(title: {tstr(TITLE)}, subtitle: {tstr(SUBTITLE)}, line: {tstr(EDITION)})",
        f"#copyright-page(line: {tstr(EDITION)})",
        f'#include "/build/chapters/{howto["id"]}.typ"',
        "#toc()",
    ] + part_lines(parts, titles, parts_info)
    path = BUILD / "book.typ"
    path.write_text("\n".join(L) + "\n", encoding="utf-8")
    return path


# ------------------------------------------------------------------ volumes --

def volume_pdf(vol: dict) -> Path:
    return VOL_DIR / f"Kubernetes-Zero-to-CKA-and-CKS-Vol{vol['n']}-{vol['slug']}.pdf"


def volume_parts(vol: dict, parts: list[dict]) -> list[dict]:
    return [p for p in parts if p["title"] in vol["parts"]]


def volume_of(parts: list[dict]) -> dict[str, int]:
    """Chapter id -> volume number; every part must belong to exactly one volume."""
    owner = {}
    for vol in VOLUMES:
        for p in volume_parts(vol, parts):
            if p["title"] in owner:
                sys.exit(f"error: part {p['title']!r} is in two volumes")
            owner[p["title"]] = vol["n"]
    missing = [p["title"] for p in parts if p["title"] not in owner]
    unknown = [t for vol in VOLUMES for t in vol["parts"] if t not in {p["title"] for p in parts}]
    if missing or unknown:
        sys.exit(f"error: VOLUMES does not match PARTS (parts in no volume: {missing}, unknown parts: {unknown})")
    out = {c["id"]: owner[p["title"]] for p in parts for c in p["chapters"]}
    out["README"] = HOWTO_VOLUME
    return out


def rx(s: str) -> str:
    """Escape regex metacharacters (for Typst's regex, which rejects some of Python's escapes)."""
    return re.sub(r"([\\.+*?()|\[\]{}^$])", r"\\\1", s)


def cross_reference(title: str, vol: int) -> tuple[str, str, str]:
    """(reference, short reference for table cells, link-text pattern) for a
    chapter printed in volume `vol`.

    The pattern matches link texts that only name the chapter ("1.04",
    "1.04 — Labels", the title, "Appendix B"); see cross-volume in book.typ."""
    nb = " "
    m = re.match(r"^(\d\.\d\d) — (.+)$", title)
    if m:
        num, name = m.groups()
        nums = [rx(num)] + (["00"] if num == "0.00" else [])
        alts = [f"(?:{'|'.join(nums)})(?:\\s*[—–-].*)?", rx(name)]
        return (f"Vol.{nb}{vol}, ch.{nb}{title}", f"Vol.{nb}{vol}, ch.{nb}{num}",
                "(?is)^(?:" + "|".join(alts) + ")$")
    m = re.match(r"^Appendix ([A-Z]) — (.+)$", title)
    if m:
        letter, name = m.groups()
        alts = [f".*\\bappendix {letter}\\b.*", f"{letter}\\s*[—–-].*", rx(name)]
        short = f"Vol.{nb}{vol}, Appendix{nb}{letter}"
    else:
        alts = [rx(title)]
        short = f"Vol.{nb}{vol}, {title}"
    return f"Vol.{nb}{vol}, {title}", short, "(?is)^(?:" + "|".join(alts) + ")$"


def assemble_volume(vol: dict, parts: list[dict], everything: list[dict], titles: dict,
                    parts_info: dict, vol_of: dict) -> Path:
    n = vol["n"]
    refs = {c["id"]: cross_reference(titles[c["id"]], vol_of[c["id"]]) for c in everything}
    others = "(" + "".join(f"{tstr(c['label'])}: (" + ", ".join(tstr(x) for x in refs[c["id"]]) + "), "
                           for c in everything if vol_of[c["id"]] != n) + ")"
    if others == "()":
        others = "(:)"
    # the example in the note on the back of the cover: the first numbered
    # chapter of a neighbour volume (not "How to use this book", which has no number)
    near = 2 if n == 1 else n - 1
    example = refs[next(c["id"] for c in everything if vol_of[c["id"]] == near and c["id"] != "README")][0]
    vols = "(" + "".join(f"({tstr(v['title'])}, {tstr(v['contents'])}), " for v in VOLUMES) + ")"
    L = [
        "// generated by ebook/build.py - do not edit",
        '#import "/template/book.typ": *',
        f"#show: book.with(title: {tstr(f'{TITLE} — Vol. {n}: ' + vol['title'])},"
        f" header-title: {tstr(f'{TITLE} · Vol. {n}')})",
        f"#show link: cross-volume.with({others})",
        "#show table: mark-table",
        f"#cover(title: {tstr(TITLE)}, subtitle: {tstr(SUBTITLE)}, line: {tstr(EDITION)},"
        f" volume: {n}, volumes: {len(VOLUMES)}, volume-title: {tstr(vol['title'])})",
        f"#volume-note(current: {n}, title: {tstr(TITLE)}, line: {tstr(EDITION)}, volumes: {vols},"
        f" example: {tstr(example)})",
    ]
    if n == HOWTO_VOLUME:
        L.append('#include "/build/chapters/README.typ"')
    L.append("#toc()")
    L += part_lines(volume_parts(vol, parts), titles, parts_info)
    path = BUILD / f"vol{n}.typ"
    path.write_text("\n".join(L) + "\n", encoding="utf-8")
    return path


def volume_checks(pdf: Path, chapters: list[dict], titles: dict) -> dict:
    """Page map from the outline (bookmarks), the printed page number of the
    first numbered page, the cross-volume references printed in the text and
    the internal links. A link to a chapter that is not in the volume would
    have stopped typst with an error, so none can be left."""
    from pypdf import PdfReader

    reader = PdfReader(str(pdf))
    pm = page_map(pdf, chapters, titles)
    refs = 0
    links = 0
    for page in reader.pages:
        t = page.extract_text().replace(" ", " ")
        refs += len(re.findall(r"Vol\. \d, (?:ch\. \d\.\d\d|Appendix [A-F]|How to use)", t))
        for a in page.get("/Annots") or []:
            a = a.get_object()
            if a.get("/Subtype") == "/Link" and (a.get("/Dest") is not None
                                                  or (a.get("/A") or {}).get("/S") == "/GoTo"):
                links += 1
    # the footer of the first page with one: the number printed at the bottom
    first_number = None
    for i, page in enumerate(reader.pages[:8], start=1):
        last = [l.strip() for l in page.extract_text().splitlines() if l.strip()]
        if last and last[-1].isdigit():
            first_number = {"pdf_page": i, "printed": int(last[-1])}
            break
    return {"pages": len(reader.pages), "page_map": pm,
            "page_map_missing": [p["id"] for p in pm if p["start"] < 0],
            "outline_entries": len(flat_outline(reader)), "first_page_number": first_number,
            "cross_volume_references": refs, "internal_link_annotations": links}


# ------------------------------------------------------------------- checks --

FENCE_RE = re.compile(r"^(\s*)(`{3,}|~{3,})(.*)$")


def source_counts(text: str) -> dict:
    details = len(re.findall(r"^\s*<details>", text, flags=re.M))
    mermaid = len(re.findall(r"^\s*```mermaid\s*$", text, flags=re.M))
    longest = ""
    in_code = False
    for line in text.splitlines():
        m = FENCE_RE.match(line)
        if m:
            in_code = not in_code
            continue
        if in_code and len(line.rstrip()) > len(longest):
            longest = line.rstrip()
    return {"details": details, "mermaid": mermaid, "longest_code": longest}


def code_blob(texts: list[str]) -> str:
    """All inline code spans and fenced code of the sources, whitespace-collapsed."""
    parts = []
    for text in texts:
        in_code = False
        for line in text.splitlines():
            if FENCE_RE.match(line):
                in_code = not in_code
                continue
            if in_code:
                parts.append(line)
            else:
                parts += [m.group(2) for m in re.finditer(r"(`+)(.+?)\1", line)]
    return re.sub(r"\s+", " ", "\n".join(parts))


def pdf_checks(pdf: Path, longest_lines: list[str], code: str) -> dict:
    from pypdf import PdfReader
    from pypdf.generic import ContentStream

    reader = PdfReader(str(pdf))
    res = {"pages": len(reader.pages), "leaks": [], "literal_markup_in_code": [],
           "replacement_chars": [], "notdef_glyphs": [],
           "fonts": set(), "overflow": [], "longest_code_pages": {}}
    patterns = ["<details", "</details", "<summary", "<br", "```", "<kbd"]
    page_w = float(reader.pages[0].mediabox.width)
    right_limit = page_w - 24 / 25.4 * 72 + 3  # right margin 24 mm, 3 pt tolerance
    texts = []
    for i, page in enumerate(reader.pages, start=1):
        spans = []

        def visit(text, cm, tm, font, size, spans=spans):
            if text.strip():
                x = tm[4] * cm[0] + tm[5] * cm[2] + cm[4]
                eff = size * (abs(tm[0]) if tm[0] else 1) * (abs(cm[0]) if cm[0] else 1)
                name = str(font.get("/BaseFont", "")) if font else ""
                spans.append((x, text, eff, name))

        t = page.extract_text(visitor_text=visit)
        texts.append(t)
        hits = [(m.start(), pat) for pat in patterns for m in re.finditer(re.escape(pat), t)]
        hits += [(m.start(), "**pair**") for m in re.finditer(r"\*\*[^*\n]{1,60}\*\*", t)]
        for k, pat in hits:
            token = re.match(r"\S+", t[k:]).group(0)
            # markup that the course itself shows inside `code` is content, not a leak
            literal = token in code or token.rstrip(".,;:)") in code
            res["literal_markup_in_code" if literal else "leaks"].append(
                {"page": i, "pattern": pat, "context": t[max(0, k - 40):k + 50]})
        if "\ufffd" in t or "\u200b" in t:  # replacement char, or a break marker that leaked
            res["replacement_chars"].append(i)
        for x, text, eff, name in spans:
            if "Mono" in name:  # monospace: 0.602 em per character (DejaVu Sans Mono)
                # justified lines may shrink spaces to about 2/3 of their width
                t2 = text.rstrip()
                end = x + (len(t2) - 0.34 * t2.count(" ")) * 0.602 * eff
                if end > right_limit:
                    res["overflow"].append({"page": i, "x_end": round(end, 1), "text": text[:80]})
        # fonts, and glyph id 0 (.notdef) in two-byte (Type0) fonts = missing glyph
        resources = page.get("/Resources") or {}
        fonts = (resources.get("/Font") or {})
        type0 = set()
        for fname, fref in fonts.items():
            fobj = fref.get_object()
            base = str(fobj.get("/BaseFont", "")) or f"(Type3 colour glyphs)"
            res["fonts"].add(re.sub(r"^/?[A-Z]{6}\+", "", base))
            if fobj.get("/Subtype") == "/Type0":
                type0.add(fname)
        try:
            cs = ContentStream(page.get_contents(), reader)
        except Exception:
            continue
        cur = None
        for operands, op in cs.operations:
            if op == b"Tf":
                cur = operands[0]
            elif op in (b"Tj", b"TJ") and cur in type0:
                items = operands[0] if op == b"TJ" else [operands[0]]
                for it in items:
                    if isinstance(it, (bytes, str)) or hasattr(it, "original_bytes"):
                        b = it.original_bytes if hasattr(it, "original_bytes") else (it if isinstance(it, bytes) else it.encode("latin-1"))
                        if any(b[k] == 0 and b[k + 1] == 0 for k in range(0, len(b) - 1, 2)):
                            res["notdef_glyphs"].append({"page": i, "font": str(cur)})
                            break
    for line in longest_lines:
        probe = re.sub(r"\s+", " ", line.strip())[:40]
        pages = [i for i, t in enumerate(texts, start=1) if probe and probe in re.sub(r"\s+", " ", t)]
        res["longest_code_pages"][line[:60]] = pages
    res["fonts"] = sorted(res["fonts"])
    res["notdef_glyphs"] = res["notdef_glyphs"][:50]
    return res


def margin_check(book: Path, pdf: Path | None = None) -> list[dict]:
    """Render every page at 30 ppi and report ink in the left/right margins
    (text or code running off the text block). Needs Pillow; skipped without it."""
    try:
        from PIL import Image
    except ImportError:
        return [{"skipped": "Pillow not installed"}]

    def inked(img) -> bool:
        img = img.convert("L").point(lambda v: 255 if v < 200 else 0)
        w, h = img.size
        page_mm = 297 if w > h else 210  # landscape diagram pages are turned A4
        mm = w / page_mm
        left, right = int(24 * mm) - 2, int((page_mm - 24) * mm) + 2
        return bool(img.crop((right, 0, w, h)).getbbox() or img.crop((0, 0, left, h)).getbbox())

    # Preferred: rasterize the finished PDF one page at a time (bounded memory,
    # no second Typst layout). Falls back to a Typst PNG export without pypdfium2.
    if pdf is not None and pdf.exists():
        try:
            import pypdfium2 as pdfium
        except ImportError:
            pdfium = None
        if pdfium is not None:
            bad = []
            doc = pdfium.PdfDocument(str(pdf))
            try:
                for i in range(1, len(doc)):  # page 1 is the full-bleed cover
                    page = doc[i]
                    try:
                        if inked(page.render(scale=30 / 72).to_pil()):
                            bad.append({"page": i + 1})
                    finally:
                        page.close()
            finally:
                doc.close()
            return bad
    pngs = BUILD / "png"
    if pngs.exists():
        shutil.rmtree(pngs)
    pngs.mkdir()
    r = run(typst_cmd(book, pngs / "p{0p}.png", "--format", "png", "--ppi", "30"))
    if r.returncode != 0:
        return [{"error": r.stderr[-500:]}]
    bad = []
    for i, f in enumerate(sorted(pngs.glob("*.png")), start=1):
        if i == 1:  # the cover is a full-bleed page
            continue
        img = Image.open(f).convert("L").point(lambda v: 255 if v < 200 else 0)
        w, h = img.size
        page_mm = 297 if w > h else 210  # landscape diagram pages are turned A4
        mm = w / page_mm
        left, right = int(24 * mm) - 2, int((page_mm - 24) * mm) + 2
        if img.crop((right, 0, w, h)).getbbox() or img.crop((0, 0, left, h)).getbbox():
            bad.append({"page": i})
    shutil.rmtree(pngs)
    return bad


def flat_outline(reader) -> list[tuple[int, str, int]]:
    """PDF outline (bookmarks) as (depth, title, 1-based page)."""
    flat = []

    def walk(items, depth):
        for it in items:
            if isinstance(it, list):
                walk(it, depth + 1)
            else:
                # headings join a short last word with a no-break space
                flat.append((depth, str(it.title).replace("\u00a0", " "), reader.get_destination_page_number(it) + 1))

    walk(reader.outline, 0)
    return flat


def page_map(pdf: Path, chapters: list[dict], titles: dict) -> list[dict]:
    from pypdf import PdfReader

    reader = PdfReader(str(pdf))
    flat = flat_outline(reader)
    total = len(reader.pages)
    by_title = {}
    for k, (depth, t, pg) in enumerate(flat):
        by_title.setdefault(t, (k, depth, pg))
    out = []
    for ch in chapters:
        t = titles[ch["id"]]
        if t not in by_title:
            out.append({"id": ch["id"], "source": ch["src"], "title": t, "start": -1, "end": -1})
            continue
        k, depth, start = by_title[t]
        end = total
        for depth2, _, pg in flat[k + 1:]:
            if depth2 <= depth:
                end = pg - 1
                break
        out.append({"id": ch["id"], "source": ch["src"], "title": t, "start": start, "end": max(start, end)})
    return out


# --------------------------------------------------------------------- main --

def compile_full(parts: list[dict], howto: dict, titles: dict, parts_info: dict, tagged: bool) -> str:
    book = assemble(parts, howto, titles, parts_info)
    log(f"typst: compiling the single-file edition with {JOBS} job(s) (this takes a while)")
    r = run(typst_cmd(book, OUT_PDF, *([] if tagged else ["--no-pdf-tags"])))
    typst_out = (r.stdout + r.stderr).strip()
    if r.returncode != 0:
        print(typst_out)
        sys.exit("typst compile failed")
    (BUILD / "typst.log").write_text(typst_out, encoding="utf-8")
    return typst_out


def full_edition_report(args, versions: dict, everything: list[dict], titles: dict, stats: dict,
                        mindex: dict, typst_out: str) -> bool:
    """Checks of the single-file edition; prints the summary, returns True when all pass."""
    warnings = [l for l in typst_out.splitlines() if l.startswith("warning")]
    log(f"typst: {OUT_PDF.name} ({OUT_PDF.stat().st_size / 1e6:.1f} MB), {len(warnings)} warning(s)")

    src_text = {c["id"]: Path(c["input"]).read_text(encoding="utf-8") for c in everything}
    counts = {cid: source_counts(t) for cid, t in src_text.items()}
    typ_text = {c["id"]: (BUILD / "chapters" / f"{c['id']}.typ").read_text(encoding="utf-8") for c in everything}
    src_details = sum(c["details"] for c in counts.values())
    src_mermaid = sum(c["mermaid"] for c in counts.values())
    out_details = sum(len(re.findall(r"#answer\(", t)) for t in typ_text.values())
    out_mermaid = sum(len(re.findall(r"#(?:landscape-)?diagram\(", t)) for t in typ_text.values())
    images = {m.group(1) for t in typ_text.values() for m in re.finditer(r'#(?:landscape-)?diagram\("/build/mermaid/([^"]+)"', t)}
    images_ok = all((BUILD / "mermaid" / f).exists() for f in images)
    unresolved = [dict(u, chapter=cid) for cid, s in stats.items() for u in (s.get("unresolved") or [])]
    labs_paths = sorted({p for s in stats.values() for p in (s.get("labs_paths") or [])})
    labs_missing = [p for p in labs_paths if not (REPO / p).exists()]
    longest = sorted((c["longest_code"] for c in counts.values()), key=len, reverse=True)[:3]

    report = {
        "versions": versions,
        "pdf": str(OUT_PDF),
        "jobs": JOBS,
        "fonts_found_for_template": font_input().split("|"),
        "typst_warnings": warnings,
        "details_in_sources": src_details,
        "answer_boxes_in_typst": out_details,
        "details_unmatched": sum(s.get("details_unmatched", 0) for s in stats.values()),
        "mermaid_in_sources": src_mermaid,
        "mermaid_images_in_typst": out_mermaid,
        "mermaid_unique_images": len(images),
        "mermaid_images_exist": images_ok,
        "mermaid_missing": [m for s in stats.values() for m in (s.get("mermaid_missing") or [])],
        "mermaid_flipped_direction": sum(1 for v in mindex.values() if v.get("flipped")),
        "mermaid_subgraphs_reordered": sum(1 for v in mindex.values() if v.get("reordered")),
        "mermaid_layout_faults": {k: v["faults"] for k, v in mindex.items() if v.get("faults")},
        "mermaid_turned_pages": sum(s.get("turned", 0) for s in stats.values()),
        "code_tables_turned": sum(s.get("turned_code", 0) for s in stats.values()),
        "tables_sized_from_content": sum(s.get("tables", 0) for s in stats.values()),
        "intro_paragraphs_kept_with_next": sum(s.get("kept", 0) for s in stats.values()),
        "unresolved_links": unresolved,
        "links_internal": sum(s.get("links_internal", 0) for s in stats.values()),
        "links_external": sum(s.get("links_external", 0) for s in stats.values()),
        "links_labs": sum(s.get("links_labs", 0) for s in stats.values()),
        "labs_paths_missing_on_disk": labs_missing,
        "br_converted": sum(s.get("br", 0) for s in stats.values()),
        "kbd_converted": sum(s.get("kbd", 0) for s in stats.values()),
        "html_tables_converted": sum(s.get("html_tables", 0) for s in stats.values()),
        "raw_html_kept_as_text": sorted({x for s in stats.values() for x in (s.get("raw_literal") or [])}),
        "pandoc_stderr": {cid: s["pandoc_stderr"] for cid, s in stats.items() if s.get("pandoc_stderr")},
        "longest_code_lines": [{"length": len(l), "line": l} for l in longest],
    }
    pm = []
    if not args.no_checks:
        log("checks: scanning the PDF")
        pc = pdf_checks(OUT_PDF, longest, code_blob(list(src_text.values())))
        report.update({f"pdf_{k}": v for k, v in pc.items()})
        pm = page_map(OUT_PDF, everything, titles)
        (BUILD / "pagemap.json").write_text(json.dumps(pm, indent=1, ensure_ascii=False), encoding="utf-8")
        report["page_map_missing"] = [p["id"] for p in pm if p["start"] < 0]
        log("checks: rendering pages to look for ink in the margins")
        report["margin_ink_pages"] = margin_check(BUILD / "book.typ", OUT_PDF)
    (BUILD / "report.json").write_text(json.dumps(report, indent=1, ensure_ascii=False), encoding="utf-8")

    ok = (not warnings and src_details == out_details and src_mermaid == out_mermaid and images_ok
          and not unresolved and not report["mermaid_missing"] and report["details_unmatched"] == 0
          and not report.get("pdf_leaks") and not report.get("pdf_replacement_chars")
          and not report.get("pdf_notdef_glyphs") and not report.get("pdf_overflow")
          and not report.get("margin_ink_pages") and not report.get("page_map_missing"))
    print()
    print("  single-file edition")
    print(f"  typst warnings        : {len(warnings)}")
    print(f"  <details> -> boxes    : {src_details} -> {out_details}")
    print(f"  mermaid -> images     : {src_mermaid} -> {out_mermaid} ({len(images)} unique files,"
          f" {report['mermaid_flipped_direction']} drawn in the other direction)")
    print(f"  unresolved links      : {len(unresolved)}")
    print(f"  labs paths missing    : {len(labs_missing)}")
    if not args.no_checks:
        print(f"  pages                 : {report['pdf_pages']}")
        print(f"  leaked markup         : {len(report['pdf_leaks'])}"
              f" (+{len(report['pdf_literal_markup_in_code'])} literal in the course's code spans)")
        print(f"  U+FFFD/U+200B pages   : {len(report['pdf_replacement_chars'])}")
        print(f"  missing glyphs        : {len(report['pdf_notdef_glyphs'])}")
        print(f"  mono text overflow    : {len(report['pdf_overflow'])}")
        print(f"  ink in side margins   : {len(report['margin_ink_pages'])} page(s)")
        print(f"  page map              : {len(pm)} chapters, missing {report['page_map_missing'] or 'none'}"
              f" -> {BUILD / 'pagemap.json'}")
        print(f"  fonts                 : {', '.join(report['pdf_fonts'])}")
    print(f"  report                : {BUILD / 'report.json'}")
    print(f"  pdf                   : {OUT_PDF}")
    return ok


def build_volumes(args, parts: list[dict], everything: list[dict], titles: dict, parts_info: dict) -> bool:
    """Compile the selected volumes one after another from the chapter files of
    this run; returns True when every volume compiled without warnings and
    (with checks) its page map is complete."""
    vol_of = volume_of(parts)
    selected = [v for v in VOLUMES if not args.vol or v["n"] in args.vol]
    VOL_DIR.mkdir(exist_ok=True)
    report_path = BUILD / "volumes-report.json"
    try:
        report = json.loads(report_path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        report = {}
    ok = True
    print()
    for vol in selected:
        n = vol["n"]
        src = assemble_volume(vol, parts, everything, titles, parts_info, vol_of)
        out = volume_pdf(vol)
        log(f"typst: volume {n} ({vol['title']}) with {JOBS} job(s)")
        r = run(typst_cmd(src, out, *([] if args.tagged else ["--no-pdf-tags"])))
        typst_out = (r.stdout + r.stderr).strip()
        (BUILD / f"vol{n}-typst.log").write_text(typst_out, encoding="utf-8")
        if r.returncode != 0:
            print(typst_out)
            sys.exit(f"typst compile failed for volume {n}")
        warnings = [l for l in typst_out.splitlines() if l.startswith("warning")]
        chapters = [c for c in everything if vol_of[c["id"]] == n]
        res = {"title": vol["title"], "pdf": str(out), "size_mb": round(out.stat().st_size / 1e6, 1),
               "chapters": len(chapters), "typst_warnings": warnings}
        if not args.no_checks:
            res.update(volume_checks(out, chapters, titles))
        report[str(n)] = res
        vol_ok = not warnings and not res.get("page_map_missing")
        ok = ok and vol_ok
        line = f"  Vol. {n}  {out.name}: {res['size_mb']} MB, {len(warnings)} warning(s)"
        if not args.no_checks:
            line += (f", {res['pages']} pages, {len(chapters)} chapters"
                     f" (missing in outline: {res['page_map_missing'] or 'none'}),"
                     f" {res['cross_volume_references']} cross-volume references")
        print(line, flush=True)
    report_path.write_text(json.dumps(report, indent=1, ensure_ascii=False), encoding="utf-8")
    print(f"  report                : {report_path}")
    return ok


def main() -> None:
    global JOBS
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--only", choices=("full", "volumes", "all"), default="full",
                    help="what to build: the single-file edition (default), the five volumes, or both")
    ap.add_argument("--vol", type=int, action="append", metavar="N",
                    help="with --only volumes|all: build volume N only (repeatable)")
    ap.add_argument("--no-checks", action="store_true", help="skip the PDF checks")
    ap.add_argument("--tagged", action="store_true",
                    help="write a tagged (accessible) PDF; about 3x larger")
    ap.add_argument("--checks-only", action="store_true",
                    help="only re-run the checks on the existing build/ and single-file PDF")
    args = ap.parse_args()
    if args.vol and not all(1 <= n <= len(VOLUMES) for n in args.vol):
        ap.error(f"--vol takes a volume number from 1 to {len(VOLUMES)}")
    if args.vol and args.only == "full":
        ap.error("--vol needs --only volumes or --only all")
    if args.checks_only and args.only != "full":
        ap.error("--checks-only re-checks the single-file edition only")
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="replace")
    JOBS = env_jobs()

    t0 = time.time()
    for sub in ("collect", "chapters", "stats", "src", "mermaid"):
        (BUILD / sub).mkdir(parents=True, exist_ok=True)
    stale = list((BUILD / "collect").glob("*.json"))
    if not args.checks_only:
        stale += list((BUILD / "chapters").glob("*.typ")) + list((BUILD / "stats").glob("*.json"))
    for f in stale:
        f.unlink()

    versions = {
        "pandoc": run([tool("pandoc"), "--version"]).stdout.splitlines()[0],
        "typst": run([tool("typst"), "--version"]).stdout.strip(),
        "python": sys.version.split()[0],
    }
    log("tools: " + "; ".join(versions.values()) + f"; {JOBS} job(s) (EBOOK_JOBS)")

    parts = discover()
    chapters = [c for p in parts for c in p["chapters"]]
    howto_md, parts_info = write_howto()
    howto = {"id": "README", "src": "README.md", "label": "howto", "input": howto_md,
             "title_override": "", "subshift": 1}
    everything = [howto] + chapters
    log(f"sources: {len(chapters)} chapters in {len(parts)} parts + How to use this book")

    with cf.ThreadPoolExecutor(JOBS) as ex:
        collected = dict(zip([c["id"] for c in everything], ex.map(collect, everything)))
    titles = {}
    anchors = {}
    diagrams = {}
    contexts = {}
    for c in everything:
        d = collected[c["id"]]
        titles[c["id"]] = c["title_override"] or d["title"]
        anchors[c["src"]] = {"label": c["label"], "prefix": c["label"] + "--", "h1": d["h1"], "ids": d["ids"]}
        for m in d["mermaid"] or []:
            diagrams[m["hash"]] = m["code"]
            contexts[m["hash"]] = m.get("context", "")
    (BUILD / "anchors.json").write_text(json.dumps(anchors, indent=1, ensure_ascii=False), encoding="utf-8")
    log("collect: done")

    ok = True
    if args.checks_only:
        mindex = json.loads((BUILD / "mermaid" / "index.json").read_text(encoding="utf-8"))
        stats = {c["id"]: json.loads((BUILD / "stats" / f"{c['id']}.json").read_text(encoding="utf-8"))
                 for c in everything}
        typst_out = (BUILD / "typst.log").read_text(encoding="utf-8")
        ok = full_edition_report(args, versions, everything, titles, stats, mindex, typst_out)
    else:
        mindex = render_mermaid(diagrams, contexts)
        with cf.ThreadPoolExecutor(JOBS) as ex:
            stats = dict(zip([c["id"] for c in everything], ex.map(convert, everything)))
        log("convert: done")
        if args.only in ("full", "all"):
            typst_out = compile_full(parts, howto, titles, parts_info, args.tagged)
            ok = full_edition_report(args, versions, everything, titles, stats, mindex, typst_out)
        if args.only in ("volumes", "all"):
            ok = build_volumes(args, parts, everything, titles, parts_info) and ok
    print(f"  done in {time.time() - t0:.0f} s")
    if not ok:
        sys.exit(1)


if __name__ == "__main__":
    main()
