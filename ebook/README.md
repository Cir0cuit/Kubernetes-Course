# PDF ebook build

This folder turns the course Markdown into PDF books:

- the single-file edition [`Kubernetes-Zero-to-CKA-and-CKS.pdf`](Kubernetes-Zero-to-CKA-and-CKS.pdf)
  (A4, 2,391 pages, 19.5 MB);
- the same book as five volumes in [`volumes/`](volumes/), one per level (see [Volumes](#volumes)).

The Markdown files stay the source of truth: after you change the course, rebuild with one
command. Nothing outside `ebook/` is read for writing or changed. The build runs on Windows and
on Linux.

```bash
# from the repository root
python -I ebook/build.py                    # single-file edition + checks (the default)
python -I ebook/build.py --only volumes     # the five volumes
python -I ebook/build.py --only all         # both, from the same conversion
```

On a shared machine, run it with fewer threads and at low priority:

```bash
EBOOK_JOBS=2 nice -n 15 ionice -c3 python -I ebook/build.py
```

| Option | Effect |
|---|---|
| `--only full\|volumes\|all` | What to build: the single-file edition (default), the five volumes, or both. The chapters are converted once per run and the Mermaid cache is shared, so `--only all` costs only the extra Typst runs |
| `--vol N` | With `--only volumes` or `--only all`: build volume *N* only; repeat for several (`--vol 1 --vol 5`) |
| `--no-checks` | Skip the PDF checks |
| `--checks-only` | Re-run the checks on the existing `build/` and single-file PDF |
| `--tagged` | Write tagged (accessible) PDFs; about 3× larger |

| Environment variable | Effect |
|---|---|
| `EBOOK_JOBS` | Worker threads for pandoc and `typst compile --jobs` (default **2**) |
| `CHROME_PATH` | The Chrome or Chromium binary mermaid-cli renders with (default: found automatically, see [Tools](#tools)) |
| `TYPST_FONT_PATHS` | Extra font folders for Typst (read by `typst` itself) |

The script exits with status 1 when a check fails.

Build times with `EBOOK_JOBS=2` on a shared 8-core Linux server (`nice`/`ionice`): about
15 minutes for the single-file edition with all checks (pandoc 1 minute, Typst 3 minutes, the PDF
scan 6 minutes, the margin check 5 minutes), about 4 minutes without checks, and about 2 minutes
for one volume (pandoc included). Rendering the Mermaid diagrams from an empty cache adds a few
minutes; the cache (`build/mermaid/`) is reused afterwards.

## Tools

Versions this build was made and checked with:

| Tool | Version | Used for |
|---|---|---|
| pandoc | 3.14 | Markdown (`gfm`) → Typst, with the Lua filter |
| Typst | 0.15.1 | Typst → PDF; renders pages to PNG for the margin check only when pypdfium2 is missing |
| Python | 3.13 (Windows), 3.14 (Linux); 3.10+ works | `build.py`; `pypdf` 7.1 for the PDF checks; `pypdfium2` and `Pillow` for the margin check (skipped without Pillow) and `tools/render_pages.py` |
| Node.js + npx | 24 (Windows), 22 (Linux) | runs `@mermaid-js/mermaid-cli@12.2.0` (downloaded by `npx` on first use) |
| Google Chrome or Chromium | any current | the browser mermaid-cli renders with; `PUPPETEER_SKIP_DOWNLOAD` is set, so Puppeteer never downloads its own browser |

`pandoc`, `typst` and `npx` are taken from `PATH`. The browser is `CHROME_PATH` when set, else the
first of `google-chrome`, `google-chrome-stable`, `chromium`, `chromium-browser` on `PATH`, else
the Windows default `C:\Program Files\Google\Chrome\Application\chrome.exe` (or the
`Program Files (x86)` / `%LOCALAPPDATA%` locations).

mermaid-cli starts the browser headless, with a new temporary profile (deleted afterwards) and
without `DISPLAY`, so it never touches a browser that is already open or a desktop session.

### Linux setup (no root needed)

pandoc and Typst are single static binaries; install them in user space:

```bash
mkdir -p ~/.local/opt ~/.local/bin
curl -L https://github.com/jgm/pandoc/releases/download/3.14/pandoc-3.14-linux-amd64.tar.gz \
  | tar -xz -C ~/.local/opt
ln -sf ~/.local/opt/pandoc-3.14/bin/pandoc ~/.local/bin/pandoc
curl -L https://github.com/typst/typst/releases/download/v0.15.1/typst-x86_64-unknown-linux-musl.tar.xz \
  | tar -xJ -C ~/.local/opt
ln -sf ~/.local/opt/typst-x86_64-unknown-linux-musl/typst ~/.local/bin/typst
export PATH="$HOME/.local/bin:$PATH"       # add to ~/.profile

# Python packages in a virtual environment
python3 -m venv ~/.local/opt/ebook-venv
~/.local/opt/ebook-venv/bin/pip install pypdf pillow pypdfium2

# build
cd ~/Kubernetes-Course
EBOOK_JOBS=2 nice -n 15 ionice -c3 ~/.local/opt/ebook-venv/bin/python ebook/build.py
```

Node.js with `npx` and Chrome or Chromium come from the distribution (or nvm and Google's
package). The fonts below are in the Debian/Ubuntu packages `fonts-lato`, `fonts-noto-color-emoji`
and `fonts-dejavu-core`; without root, copy the `.ttf` files into `~/.local/share/fonts` (or point
`TYPST_FONT_PATHS` at a folder) and run `fc-cache`.

### Windows setup

Install pandoc, Typst and Node.js (for example with `winget`), Python 3.10+ with
`pip install pypdf pillow pypdfium2`, and Google Chrome. Lato must be installed; Segoe UI and the
Segoe UI Emoji/Symbol fonts come with Windows.

### Throttling

The build is meant to run beside other work on a shared machine:

- **Threads:** pandoc runs in `EBOOK_JOBS` worker threads (default 2), and every `typst compile`
  (the PDF, the volumes and the PNG pages of the margin check) gets `--jobs EBOOK_JOBS`.
- **Mermaid:** all diagrams go to **one** mermaid-cli process (one headless browser), in at most two
  batches one after the other (the second only for flowcharts drawn in the other direction).
- **Volumes** are compiled one after another, never in parallel.
- The build starts no containers, clusters or other background services, and leaves no process
  running. Children inherit `nice`/`ionice` from the command line above.

### Fonts

Every font list in `template/book.typ` names the Windows font and its Linux counterpart.
`build.py` asks `typst fonts` which of them are installed and passes that list to the template
(`--input fonts=...`), which drops the others; so Typst reports neither an unknown font family nor
a missing glyph on either system.

| Role | Windows | Linux | Source |
|---|---|---|---|
| Body text | Libertinus Serif, 10.8 pt | Libertinus Serif | embedded in Typst |
| Code | DejaVu Sans Mono, 8.1 pt (box-drawing glyphs included) | DejaVu Sans Mono | embedded in Typst |
| Headings, table headers, header/footer | Lato, then Segoe UI or Arial | Lato, then DejaVu Sans | system |
| Emoji (✅ ⚠️ ❌) | Segoe UI Emoji | Noto Color Emoji | system |
| Symbols missing from the fonts above (★ ▶ ├) | Segoe UI Symbol | DejaVu Sans | system |
| Text inside diagrams | Lato, then Arial (`MERMAID_CONFIG` in `build.py`) | Lato | system (used by Chrome and by Typst) |

Changing `MERMAID_CONFIG` changes the cache key, so every diagram is rendered again.

## What each part does

| File | Role |
|---|---|
| `build.py` | The whole pipeline: finds the sources, runs pandoc twice per file, renders the diagrams, writes `build/book.typ` (and `build/vol<N>.typ`), runs Typst, runs the checks |
| `filters/course.lua` | pandoc Lua filter: everything that is specific to this course's Markdown (see below) |
| `template/book.typ` | Typst template: page layout, fonts, colors, covers, the copyright and license notice and the note on the back of a volume cover, part pages, table of contents, running header, cross-volume references, and the look of code, tables, callouts, answer boxes, keys and diagrams |
| `tools/render_pages.py` | Renders PDF pages to PNG for visual QA (see [Looking at pages](#looking-at-pages)) |
| `build/` | Everything generated (ignored by git): `book.typ`, `vol<N>.typ`, `chapters/*.typ`, the Mermaid cache, logs and reports |
| `volumes/` | The five volume PDFs |

### Pipeline

1. **Sources.** The parts and their folders are listed in `PARTS` in `build.py`, in course order:
   Start here, Level 0 to Level 4, then Appendices A to E and `labs/README.md` as
   *Appendix F — Lab environments*. Files in each folder are taken in name order, so a new module
   file is picked up automatically.
2. **How to use this book.** Built from the README: its first paragraph and the sections named in
   `HOWTO_SECTIONS` (who the course is for, learning paths, how it is organized, how to study),
   plus a short note about this edition. The README's module tables are left out; the table of
   contents replaces them. The part pages take their facts (modules, audience, lab environment,
   hours) from the README table *How the course is organized*.
3. **Collect** (`pandoc` + filter in `collect` mode): the GitHub-style id of every heading, the
   chapter titles and every ` ```mermaid ` block, written to `build/collect/` and
   `build/anchors.json`.
4. **Mermaid.** Each diagram is rendered to SVG with `htmlLabels` off (real SVG text, which Typst
   draws correctly), theme `neutral`, cached as `build/mermaid/<sha1 of the code>-<config>.svg`.
   Only new or changed diagrams are rendered. Layout aids, which never change a diagram's
   content:
   - edge labels wrap at a fixed 200 px in Mermaid, which cuts a long word anywhere
     (`/var/run/containerd/container` + `d.sock`); such words get a line break after a `/` (else
     `:`, `.`, `-`) at render time;
   - a node label the author broke with `<br/>` keeps exactly those lines: the diagram's wrapping
     width is raised to its longest line; a subgraph without its own `direction` gets the
     diagram's (dagre otherwise lays out a subgraph with no outside edges the other way round);
   - sequence diagrams: actor boxes and message wrapping are 190 px wide with up to three
     participants and narrower with more (down to 130 px with six or more), so the diagram still
     fits the page; participant names are wrapped at build time and long words in messages get a
     line break after a `/`, `.` or `-` (Mermaid would cut them with a hyphen: "external-provision-er");
     the measuring font is the drawing font (Lato), so wrapped text no longer sits on its arrow;
     notes are dark text on a light box, step numbers are in Lato;
   - a flowchart (or a state diagram) that would print with labels smaller than about 7 pt
     (`FLIP_BELOW`: a wide top-down tree, a long left-right chain), or that has a layout fault
     (below), is also rendered in the other direction (`TD` ↔ `LR`; a state diagram without a
     `direction` is tried left to right), unless the text around it talks about its left or right
     ("on the left", "right-hand", not "the right class");
   - a flowchart with two or more top-level subgraphs is also rendered with those subgraphs
     declared in reverse order, because dagre often draws sibling subgraphs right to left;
   - of these renderings, `build.py` reads the boxes and edges in each SVG and keeps the one with
     the fewest faults (edge labels overlapping each other or a node, an edge running through a
     node that is not its end, an edge crossing a subgraph title, an edge so short that its label
     hides it, top-level subgraphs drawn against their source order, a nested subgraph drawn
     outside its parent); between equals, the direction that prints larger. All extra renderings
     go to one second mermaid-cli batch;
   - every cached SVG is then polished on each build (`polish_svg`, no new rendering): sequence
     notes are widened to their text, step numbers are 14 px in a larger circle, a subgraph title
     that an edge runs through moves to the left (else right) end of the subgraph's top edge, and
     edge labels printed over each other are moved apart (to the nearest place that covers no
     node, label or other edge, as close to their own edge as possible);
   - a long flat left-to-right chain (`STRIP_ASPECT`: at least 4.5 times as wide as high) that
     would print small is cut between its nodes into 2-4 strips stacked under each other
     (`strip_cuts`), which print at 80% of the natural size or more, without turning the page;
   - a diagram that is still too wide is turned by 90 degrees onto a page of its own (right under
     its heading, the heading and the turned diagram share a page);
   - placement (template `diagram`): a diagram stays where it is in the text when it fits in the
     rest of the page (shrunk by up to 12% to fit, or to 75% while its labels stay at 7 pt or
     larger); otherwise it floats to the top of the next page and the text after it fills the
     current page. The decision is taken from an empty anchor block in front of the diagram,
     which stays where the text before it ends, so a diagram never moves past the next page break
     and never lands above the text before it (the float is `place(auto, ...)`: should Typst find
     room for it on the anchor's page after all, it goes to the bottom of that page). When less
     than a third of the page is left and a heading, table, code block, list or box would come
     before the plain text after the diagram fills that room (`follow`, the estimated height of
     that text, written by the filter), the diagram moves to the next page as a block and
     everything after it follows it: it does not pass that heading or split that block. With more
     room left it floats, and the text, a heading or the start of a long table or code block fill
     the page first. A turned diagram follows the same rule. Every decision depends only on the
     diagram's own anchor, so Typst's layout converges. Floated diagrams are centred.
5. **Convert** (`pandoc -f gfm -t typst --tab-stop=8` + filter in `convert` mode) →
   `build/chapters/<id>.typ`. Tabs in code (tab-separated tool output) are expanded to 8-column
   stops, as a terminal shows them.
6. **Assemble** `build/book.typ`: cover, the copyright and license notice on the back of the cover,
   How to use this book, contents, then for every part a part
   page followed by its chapters.
7. **Compile** with `typst compile --root ebook`.
8. **Checks** (below), written to `build/report.json`; the page map goes to `build/pagemap.json`.
9. **Volumes** (`--only volumes|all`): `build/vol<N>.typ` for each volume, from the same chapter
   files, compiled one after another into `volumes/`; results in `build/volumes-report.json`.

### What the filter does to the Markdown

| Markdown | In the book |
|---|---|
| `<details><summary>Answer</summary> … </details>` | An always-visible box labelled with the summary text (green for answers and solutions, amber for hints, blue-grey for anything else), with all the Markdown inside rendered |
| `<br>` / `<br/>` in tables | A line break |
| `<kbd>Ctrl</kbd>` | A key cap |
| The raw HTML `<table>` in 2.12 | A real table, with its code blocks inside the cells |
| Other raw inline HTML such as `<file>` in prose | Kept as visible text |
| Heading ids | Prefixed per chapter (`ch2.12--the-andor-trap`) so they are unique in the book |
| Links to other modules (`../level-1-…/1.04-….md#anchor`) | Internal PDF links to the chapter or heading (in a volume: see [Volumes](#volumes)) |
| Links to files and folders under `labs/` | The path in monospace, for example `labs/2.12/01-default-deny.yaml` (after the link text when the text is not the path) |
| `https://` links | Kept, clickable |
| The last `Next: [...]` line of a module | Kept, as an internal link to the next chapter (in a volume, a reference to another volume when the next chapter is printed there) |
| A module's header box (`> **Level:** … / **Lab environment:** …`) | Callout with each bold field on its own line |
| ` ```mermaid ` | The rendered diagram, sized to fit the page |
| Code blocks | Shaded box, line pitch 1.264 em (1.164 em in a box-drawing table, whose characters join); underscores stay on their line. Size: 8.1 pt, or the largest size down to 7 pt that wraps no more lines than 7 pt does (one more in a block of eight lines or more, so one long comment does not shrink a whole manifest; a line that wraps at any size does not shrink the block). Column output (`kubectl get`, `crictl ps`, events): set as small as 6 pt so that its tables stay on one line; a table wider than that is cut into aligned bands at the largest size that allows it, and a table that fits on a line at 7 pt is never cut. A table is a header and the rows that line up with its columns (a log line after it, or a second table's header, starts something new); the free-text MESSAGE column of an events table wraps under its column instead. Longer lines wrap at a space (never inside a token, never at a space inside a quoted string; a trailing comment moves to the next row as a whole when it fits there), continuation rows start under the trailing comment or the last column (only when that leaves 40 characters or more) and are marked with a small triangle. Very long tokens (JSON, digests, comma lists) get invisible break points; copied text stays unchanged. Comment lines, column headers, box-table borders, a line ending in `\` and a YAML key that opens a mapping are kept with the next line; blocks of up to twelve lines never break across pages. A short command block is kept on the page of the output block right after it |
| Code blocks with a box-drawing table wider than the page in four or more rows (Trivy reports) | Turned by 90 degrees onto a page of its own |
| Inline code | At 0.82 em of the text (0.88 em in tables); tokens of up to 40 characters never break (in a table: up to the width of their column, which is sized for tokens of up to 24 characters and for pieces of up to 32 characters between break points); longer ones break after `/`, `,`, `.`, `}` and the like (a `.` or `/` is preferred to a break inside a camelCase word), never inside `10.96.0.1`, `--flag`, `==` or `://`. Code of up to 24 characters (26 in a table) never breaks at all, nor does a name of up to 26 characters with one space; leading spaces (YAML indentation) are blank space before the shading; an arrow `→` uses the text font |
| `[ ]` / `[x]` task lists | The box is the item marker (no bullet in front of it), so wrapped lines start under the text |
| Tables | Column widths from the content (longest unbreakable piece; the rest by the geometric mean of the longest and the average line), for the width the table really has (narrower inside a list, a quote or an answer box); a small table (up to four rows) never breaks; a longer one keeps its first rows (two, one when they are tall) with its header and its last two rows together (a zero-width last column whose unbreakable cells span those rows); a cell that starts with `1.` stays text, its number kept with the next word |
| A short paragraph or list item that introduces the next block (`Expected output:`, a question before its code, options or short answer box, a lead-in before a callout, a cheat-sheet label) | Kept on the page of that block (not before a top-level diagram, which is placed by itself, nor before a long answer box that may break, which would carry it to the next page); short answer boxes never break; the last two items of a list stay together (in a numbered list split this way both parts share one number column); a short list (up to six items, answer options) never breaks; the module's last lines (`Next:` and the closing note) are kept with the block before them |
| Answer options (`a) … b) …`) | On a line of their own under the question, each mark kept with its first word; options under a numbered question are indented like its text |
| Number ranges and versions in prose (`p.10–13`, `1–3 min`, `1.37.3-*`, `· ` between links) | Never broken at the dash; a number keeps its unit, a separator dot stays at the end of the line |
| Links to `labs/` files inside a parenthesis | `text: path` instead of a second parenthesis |
| `---` (thematic break) | A rule, dropped when it falls at the top of a page |
| Straight quotes in prose | Typographic quotes (code keeps straight quotes); an apostrophe after a number (`24.04's`) is written as ’, where Typst would print a prime |
| ` ```powershell ` (and `ps1`, `pwsh`) | Highlighted with the PowerShell grammar in `template/syntaxes/` (from [bat](https://github.com/sharkdp/bat), originally the Sublime Text PowerShell package), so backslashes in Windows paths are plain text |
| ` ```dockerfile ` | Highlighted with the small Dockerfile grammar in `template/syntaxes/` (written for the book): Typst's built-in grammar colours instructions only after a `FROM` line, so snippets starting with `COPY` or `RUN` printed plain |
| A URL shown as its own link text | Breaks only after a `/` of its path |

## Volumes

`--only volumes` (or `all`) builds the book as five separate PDFs in `volumes/`:

| Volume | Contents | File |
|---|---|---|
| Vol. 1 — Start here & Foundations | How to use this book, Start here, Level 0 | `Kubernetes-Zero-to-CKA-and-CKS-Vol1-Start-here-and-Foundations.pdf` |
| Vol. 2 — Kubernetes Fundamentals | Level 1 | `Kubernetes-Zero-to-CKA-and-CKS-Vol2-Kubernetes-Fundamentals.pdf` |
| Vol. 3 — Administration — CKA | Level 2 | `Kubernetes-Zero-to-CKA-and-CKS-Vol3-Administration-CKA.pdf` |
| Vol. 4 — Security — CKS | Level 3 | `Kubernetes-Zero-to-CKA-and-CKS-Vol4-Security-CKS.pdf` |
| Vol. 5 — Exam strategy, beyond & appendices | Level 4, Appendices A–E, Appendix F — Lab environments | `Kubernetes-Zero-to-CKA-and-CKS-Vol5-Exam-strategy-beyond-and-appendices.pdf` |

The volumes and their parts are defined in `VOLUMES` in `build.py`; the build stops when a part
belongs to no volume or to two. Each volume has:

- its own cover ("Volume N of 5", the volume title, the edition line, the number in the ring);
- on the back of the cover, one paragraph that lists all five volumes (the current one in bold)
  and explains cross-volume references, followed by the copyright and license notice;
- its own table of contents with page numbers, clickable, and PDF bookmarks (parts, chapters,
  sections);
- page numbers from 1 (the cover is page 1, as in the single-file edition, so the PDF page and the
  printed number are the same);
- the volume number in the running header.

**Links between volumes.** A link to a chapter or heading in the same volume stays an internal
link. A link whose target is in another volume cannot be followed, so the template's
`cross-volume` show rule prints a plain reference instead: when the link text only names the
chapter (`2.12`, `0.05 — Lab setup`, `Appendix B`, the chapter title) it is replaced by
"Vol. 3, ch. 2.12 — Network Policies"; any other link text is kept and followed by the reference
in parentheses. Inside tables the short form "Vol. 3, ch. 2.12" is used, so narrow columns keep
their width. A link to a chapter outside the volume that slipped through would stop Typst with
an error, so a volume that compiles has no broken internal links.

All volumes are built from the chapter files of the same run and the same Mermaid cache; nothing
is rendered twice, and volumes are compiled one after another.

## Checks

`build.py` prints a summary and writes all details to `build/report.json`:

| Check | Expected |
|---|---|
| Typst warnings (unknown font family, and any other) | none |
| `<details>` blocks in the sources → answer boxes in the Typst output | equal (847 → 847 at the time of writing) |
| ` ```mermaid ` blocks in the sources → diagrams in the Typst output, every image file present | equal (120 → 120) |
| Unresolved internal links (logged by the filter) | 0 |
| `labs/` paths that do not exist in the repository | 0 |
| Leaked markup in the PDF text (`<details`, `<summary`, `<br`, `<kbd`, ` ``` `, `**…**`) | 0; matches that the course itself shows inside code spans are listed separately as literal text |
| U+FFFD or a leaked break marker (U+200B) in the PDF text | none |
| Missing glyphs (`.notdef`, glyph id 0) in the PDF content streams | none |
| Monospace text running past the right margin (computed from text positions) | none |
| Ink in the side margins of any page (pages rendered at 30 ppi) | none |
| Page map from the PDF outline | every chapter found |

The report also lists the fonts embedded in the PDF, the font families found for the template,
the three longest code lines of the course and the pages where they appear, and how many diagrams
were flipped or put on landscape pages.

For each volume, `build/volumes-report.json` holds: Typst warnings (expected: none), page count,
the page map from the volume's outline (every chapter of the volume found), the number of
outline entries, the printed number of the first numbered page, the number of cross-volume
references printed and the number of internal link annotations. The other checks are not
repeated for the volumes: their pages are laid out from the same chapter files with the same
template.

## Looking at pages

`tools/render_pages.py` renders a page range of any of the PDFs to PNG files with pypdfium2 (no
browser, one thread), for example to look at a chapter after a change:

```bash
python ebook/tools/render_pages.py ebook/Kubernetes-Zero-to-CKA-and-CKS.pdf 120 124 /tmp/pages
python ebook/tools/render_pages.py ebook/volumes/Kubernetes-Zero-to-CKA-and-CKS-Vol3-Administration-CKA.pdf 1 /tmp/pages --scale 2
```

Arguments: the PDF, the first page, an optional last page and the output folder; pages are
numbered as in a PDF viewer (which in these books is also the printed number). Files are named
`p0120.png` and so on; `--scale 1.4` (the default) gives about 100 ppi, enough to read body text
and code. `build/pagemap.json` (and the page maps in `build/volumes-report.json`) tell which pages
belong to which chapter.

To see where headings and floating diagrams landed (for example, to confirm that no diagram
floats above the heading of its section), query the `<ebook-pos>` metadata the template writes:

```bash
typst eval --root ebook --jobs 2 'query(<ebook-pos>).map(it => it.value)' --in ebook/build/book.typ
```

This lays out the whole book again (about 3 minutes; without `--input fonts=...` Typst may warn
about font families that are not installed, which does not matter here). Each entry has `kind`
(`h` heading, `a` the anchor of a floating diagram, where the text before it ends, `d` the
floated diagram itself), `key` (the heading label, or the diagram's id such as `ch2.01-2`),
`page` and `y` (points from the top of the page). A floated diagram (`d`) must not be above its
own anchor (`a`), and no heading that follows the anchor in the text may come before it.

## Known limitations

- The largest flowcharts (Appendix C, and a few others) are dense even on a landscape page; their
  text is small in print but sharp when you zoom in on screen, because diagrams are vector
  graphics.
- Column-aligned tool output is set smaller (down to 6 pt) so that lines up to about 120
  characters keep their columns; wider tables are cut into aligned bands (two rows per line).
  Other code is never set below 7 pt: lines longer than about 105 characters wrap (at a space,
  not inside a token unless the token alone is longer than a line); text copied from the PDF then
  contains a line break at that point.
- A diagram that moves to the next page as a block leaves the rest of its page empty (at most a
  third of a page); with more room left, a floated diagram may follow the next heading, or a long
  table or code block may continue under it on the next page.
- Mermaid's SVG text mode wraps long node labels at 200 px (`WRAP_PX`; wider for a diagram whose
  longest word needs it), so line breaks inside some diagram boxes differ slightly from the GitHub
  rendering.
- A `;` inside a sequence-diagram message in `level-2-cka/2.10-cluster-networking-services-dns.md`
  (line 169) is a statement separator for Mermaid, so mermaid-cli 12.2.0 rejects the diagram as
  written; `build.py` escapes it as `#59;` at render time only. The same parse error is likely on any Mermaid renderer.
