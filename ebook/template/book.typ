// SPDX-License-Identifier: MIT
// book.typ - Typst template for "Kubernetes: Zero to CKA & CKS".
//
// build.py generates build/book.typ, which imports this file, applies
// `book` as a show rule and then places the cover, the front matter, the
// table of contents, the part pages and the chapters (build/chapters/*.typ,
// written by pandoc + filters/course.lua). For the five-volume edition it
// generates build/vol<N>.typ the same way, with `volume-note` after the
// cover, only the volume's parts, and `cross-volume` as a link show rule.
//
// Heading levels in the book:
//   1 = part (Start here, Level 0-4, Appendices)   -> TOC, bookmarks
//   2 = chapter (one course module = one Markdown file) -> TOC, bookmarks
//   3 = section (## in the Markdown)                -> TOC, bookmarks
//   4+ = subsections (### and deeper)               -> neither

// ---------------------------------------------------------------- style --

// Font lists hold the Windows fonts and their Linux counterparts. build.py
// passes the families Typst can find (`--input fonts=a|b|...`, lower case);
// families that are not installed are dropped, so Typst never warns about
// an unknown family. Without that input the full lists are used.
//   Windows: Segoe UI / Arial, Segoe UI Emoji, Segoe UI Symbol
//   Linux:   DejaVu Sans,      Noto Color Emoji, DejaVu Sans
// Libertinus Serif and DejaVu Sans Mono are embedded in Typst; Lato is a
// system font on both (fonts-lato on Debian/Ubuntu).
#let installed = {
  let s = sys.inputs.at("fonts", default: none)
  if s == none { none } else { s.split("|") }
}
#let fonts(..names) = {
  let all = names.pos().dedup()
  if installed == none { return all }
  let found = all.filter(f => lower(f) in installed)
  if found.len() > 0 { found } else { all }
}
#let emoji = ("Segoe UI Emoji", "Noto Color Emoji")
#let emoji-fonts = fonts(..emoji)
#let symbols = ("Segoe UI Symbol", "DejaVu Sans")
#let serif = fonts("Libertinus Serif", ..emoji, ..symbols)
#let sans = fonts("Lato", "Segoe UI", "Arial", "DejaVu Sans", ..emoji, ..symbols)
#let mono = fonts("DejaVu Sans Mono", ..emoji, ..symbols)

#let accent = rgb("#1f4e8c")        // headings, rules
#let accent-soft = rgb("#e9f0f9")
#let ink = rgb("#1b1f24")
#let muted = rgb("#5b6470")
#let link-ext = rgb("#0b5cad")
#let link-int = rgb("#7a3e00")
#let code-fill = rgb("#f5f7f9")
#let code-line = rgb("#d5dbe1")

#let body-size = 10.8pt
#let code-size = 8.1pt
#let text-width = 210mm - 2 * 24mm
#let text-height = 297mm - 26mm - 24mm

// Plain text of a piece of content (for splitting "2.12 — Title").
#let plain(c) = {
  if c == none { "" }
  else if type(c) == str { c }
  else if c.has("text") { c.text }
  else if c.has("children") { c.children.map(plain).join("") }
  else if c.has("body") { plain(c.body) }
  else if c.func() == smartquote { if c.double { "\"" } else { "'" } }
  else if c.func() == [ ].func() { " " }
  else { "" }
}

// "2.12 — Network Policies" -> ("2.12", "Network Policies")
#let split-title(body) = {
  // the filter may join a short last word with a no-break space ("1.03 —~Pods")
  let s = plain(body).replace("\u{00A0}", " ")
  let parts = s.split(" — ")
  if parts.len() >= 2 and parts.at(0).len() <= 14 {
    (parts.at(0), parts.slice(1).join(" — "))
  } else {
    (none, s)
  }
}

// ------------------------------------------------------ inline helpers --

#let kbd(body) = box(
  stroke: 0.5pt + luma(140),
  radius: 2pt,
  inset: (x: 3pt, y: 0pt),
  outset: (y: 2.2pt),
  fill: luma(247),
  text(font: sans, size: 0.82em, body),
)

// A <details> block: always visible, labelled with its <summary> text.
// `breakable: false` (set by the filter for short boxes): never split across pages.
#let answer(summary, body, breakable: true) = {
  let solved = (summary in ("Answer", "Show solution", "Reference solution")
    or summary.starts-with("Solution") or summary.starts-with("Task"))
  let col = if summary.starts-with("Hint") { rgb("#a15c00") } else if solved { rgb("#17795e") } else { rgb("#4a5a75") }
  block(
    width: 100%,
    breakable: breakable,
    above: 0.9em,
    below: 1.1em,
    fill: col.lighten(94%),
    stroke: (left: 2.6pt + col, top: 0.5pt + col.lighten(70%), right: 0.5pt + col.lighten(70%), bottom: 0.5pt + col.lighten(70%)),
    radius: (right: 3pt),
    inset: (left: 10pt, right: 9pt, top: 6pt, bottom: 8pt),
  )[
    #block(below: 0.65em, sticky: true, text(font: sans, size: 8.6pt, weight: "bold", fill: col, tracking: 0.02em, summary))
    #body
  ]
}

// ------------------------------------------------------------- inline code --

// Inline code. The filter puts U+200B break points only into tokens too long
// for a line (or for their table column); every piece between two break
// points goes into its own unbreakable box, so a line can end only at a
// space of the code or at one of those points (never right after the dashes
// of "--flag", inside "kube-system" or after the "/" of "/etc").
//  * Code of at most `glue` characters never breaks at all ("# inside the
//    pod", "nc -zv").
//  * A lone "-", "#", "$", ">" or "|" stays with the word after it
//    ("- matchExpressions:"); leading spaces stay with the first word.
//  * A run of spaces is plain text between the boxes: a line breaks only
//    after the whole run, so no highlighted blank starts a line.
// Typst sets raw text at 0.8em of the surrounding text before this show
// rule runs; `size` is relative to the surrounding text (`raw-em` undoes it).
#let raw-em = 0.8
#let inline-fill = rgb("#eceff3")
// An unbreakable piece of inline code: a box as wide as its characters (in
// the monospace font every character is 0.6021 em wide). An auto-width box
// wider than its table column would wrap inside and print its text out of
// order; a fixed width makes it run into the margin of the cell instead.
#let cbox(c) = if c.match(regex("^[\x20-\x7E]+$")) != none {
  box(width: c.clusters().len() * 0.6021em + 0.2pt, c)
} else { box(c) }
#let icode(it, size: 0.82em, hl: true, glue: 24) = {
  // leading spaces (YAML indentation quoted inline) are blank space before
  // the highlight, not a shaded empty box
  let t0 = it.text
  let t = t0.trim(" ", at: start)
  let lead = t0.len() - t.len()
  let clean = t.replace("\u{200B}", "")
  // a short name with one space ("CKS_Curriculum v1.37.pdf") never breaks either
  let body = if not t.contains("\u{200B}") and (clean.clusters().len() <= glue
      or (clean.split(" ").len() <= 2 and clean.clusters().len() <= 26)) {
    cbox(clean)
  } else {
    let items = t.matches(regex("[^ ]+| +")).map(m => m.text)
    let out = ()
    let k = 0
    let carry = ""
    while k < items.len() {
      let s = items.at(k)
      if s.starts-with(" ") {
        if out.len() == 0 { carry += s } else { out.push(s) }
        k += 1
        continue
      }
      let tok = carry + s
      carry = ""
      // a lone sign stays with the next word
      while (s.match(regex("^(-|--|#|\$|>|\||%|//)$")) != none and k + 2 < items.len()
          and items.at(k + 1) == " ") {
        s = items.at(k + 2)
        tok += " " + s
        k += 2
      }
      for c in tok.split("\u{200B}").filter(c => c != "") { out.push(cbox(c)) }
      k += 1
    }
    if carry != "" { out.push(box(carry)) }
    out.join()
  }
  // an arrow in inline code: the text font's arrow (the monospace one is tiny)
  let body = {
    show "→": set text(font: serif)
    text(font: mono, size: size / raw-em, hyphenate: false, body)
  }
  let pad = if lead > 0 { h(lead * 0.6021 * size / raw-em) } else { none }
  if hl {
    pad + highlight(fill: inline-fill, top-edge: "ascender", bottom-edge: "descender",
      extent: 0.8pt, radius: 1.5pt, body)
  } else { pad + body }
}

// ------------------------------------------------------------- code blocks --

// Advance of a DejaVu Sans Mono character, in em.
#let mono-advance = 0.6021  // 1233/2048
// Line pitch of code: from the ascender to the descender of DejaVu Sans Mono
// (hhea 1901 / -483 of 2048 units), no leading. The edges are given as
// lengths: Typst would otherwise take the font's smaller OS/2 typo metrics
// (1.0 em), which sets code solid (underscores touch the next line).
// Box-drawing characters join into continuous lines at this pitch.
#let mono-top = 0.928em
#let mono-bottom = -0.236em
#let mono-pitch = 1.164

// Smallest code sizes: when the widest line does not fit at `code-size`,
// the block is set smaller, down to these sizes (see code-box); lines that
// are still too long wrap, with a marker in front of every continuation.
#let min-code = 7pt        // commands, YAML, text and console output
#let min-table = 6pt       // column-aligned output and box-drawing tables, to keep a table on one line

#let output-langs = (none, "text", "console", "output", "plain", "log", "txt")
#let marker-fill = rgb("#8a939e")

// Number of columns of a line of column-aligned output: gaps of two or more spaces.
#let gaps(l) = l.trim().matches(regex("\S {2,}\S")).len()

// Is this column-aligned output (kubectl get -o wide, crictl ps, ...) or a
// box-drawing table, whose columns fall apart when a line wraps?
#let tabular(lines, lang) = {
  let full = lines.filter(l => l.trim() != "")
  if full.len() == 0 { return false }
  if full.any(l => l.contains(regex("[\u{2500}-\u{257F}]"))) { return true }
  if lang not in output-langs { return false }
  // a header and one row with two or more space-aligned gaps, or one row
  // with three or more
  let g = full.map(gaps)
  g.filter(n => n >= 2).len() >= 2 or g.any(n => n >= 3)
}

// The highlighted pieces of a code line: ((text, (styled-func, styles), ...), ...),
// or none when the line holds something else.
#let line-pieces(c, sts: ()) = {
  if type(c) == str { return ((c, sts),) }
  let f = repr(c.func())
  if f == "sequence" {
    let out = ()
    for x in c.children {
      let p = line-pieces(x, sts: sts)
      if p == none { return none }
      out += p
    }
    return out
  }
  if f == "styled" { return line-pieces(c.child, sts: sts + ((c.func(), c.styles),)) }
  if f == "text" { return ((c.text, sts),) }
  if f == "space" { return ((" ", sts),) }
  none
}

#let restyle(s, sts) = {
  let out = text(s)
  for (f, st) in sts.rev() { out = f(out, st) }
  out
}

// Languages with "//" comments (in shell code "//" is no comment: jq's
// alternative operator, a URL).
#let slash-langs = ("c", "cpp", "go", "java", "javascript", "js", "ts", "typescript", "rust",
  "jsonc", "proto", "groovy", "kotlin", "swift", "php", "cel", "csharp", "cs", "scala")
// Shell languages: quotes may span lines (a jq filter over several lines).
#let shell-langs = ("bash", "sh", "shell", "zsh", "ksh")

// Is a quote open at the start of each line of a shell block? (none, "'" or
// "\""; comments and here-documents do not count)
#let quote-states(clean, lang) = {
  if lang not in shell-langs { return clean.map(_ => none) }
  let out = ()
  let q = none
  let heredoc = none
  for l in clean {
    out.push(q)
    if heredoc != none {
      if l.trim() == heredoc { heredoc = none }
      continue
    }
    let esc = false
    let prev = " "
    for ch in l.clusters() {
      if esc { esc = false; prev = ch; continue }
      if q == none and ch == "#" and (prev == " " or prev == "\t") { break }
      if ch == "\\" and q != "'" { esc = true }
      else if q == none and (ch == "'" or ch == "\"") { q = ch }
      else if ch == q { q = none }
      prev = ch
    }
    if q == none {
      let m = l.match(regex("<<-?~?\s*['\"]?([A-Za-z_]+)['\"]?"))
      if m != none { heredoc = m.captures.at(0) }
    }
  }
  out
}

// Column (0-based, in characters) where the continuation rows of a wrapped
// line start: under the last column of column-aligned output ("Normal  Pulled
// ...  message"), under a trailing comment in code, or under `hint` (the
// message column of an events table); else the line's indentation + 2. A
// column that leaves fewer than `minroom` characters for the continuation
// rows is not used (a narrow strip at the right is hard to read).
#let hang-col(clean, lang, per, hint: none, q0: none) = {
  let cs = clean.clusters()
  let ind = cs.len() - clean.trim(" ", at: start).clusters().len()
  let limit = calc.min(calc.floor(0.7 * per), per - 12)
  let minroom = calc.min(40, calc.floor(0.45 * per))
  if hint != none and hint > ind and per - hint >= calc.min(30, minroom) { return hint }
  let cands = ()
  if lang in output-langs {
    for m in clean.matches(regex("\S {2,}(\S)")) {
      cands.push(clean.slice(0, m.end - m.captures.at(0).len()).clusters().len())
    }
  } else {
    // a trailing comment: "#" (or "//") after a space, outside quotes
    let pat = if lang in slash-langs { regex("(^|\s)(#|//)(\s|$)") } else { regex("(^|\s)(#)(\s|$)") }
    for m in clean.matches(pat) {
      let pre = clean.slice(0, m.start)
      let sq = pre.matches("'").len() + if q0 == "'" { 1 } else { 0 }
      let dq = pre.matches("\"").len() + if q0 == "\"" { 1 } else { 0 }
      if calc.even(sq) and calc.even(dq) {
        cands.push(pre.clusters().len() + m.captures.at(0).len())
        break
      }
    }
  }
  let ok = cands.filter(c => c > ind and c <= limit and per - c >= minroom)
  if ok.len() > 0 { calc.max(..ok) } else if ind + 2 <= limit { ind + 2 } else { calc.min(ind, 30) + 2 }
}

// Column starts of a line: the first character and every character after
// two or more spaces.
#let col-starts(cs) = {
  let out = ()
  for (p, ch) in cs.enumerate() {
    if ch != " " and (p == 0 or (p >= 2 and cs.at(p - 1) == " " and cs.at(p - 2) == " ")) { out.push(p) }
  }
  out
}
// Does a row line up with the columns of `starts` (another line of the same
// table)? At least 60% of those column starts begin a word in the row.
#let aligned(cs, starts) = {
  let inner = starts.filter(p => p > 0)
  if inner.len() == 0 { return false }
  let hits = inner.filter(p => p < cs.len() and cs.at(p) != " " and cs.at(p - 1) == " ").len()
  hits >= 0.6 * inner.len()
}

// A column header: capitalised words only ("NAME   READY   STATUS"), or any
// line underlined by dashes ("Type  Reason" / "----  ------").
#let header-line(clean, i) = {
  let t = clean.at(i).trim()
  (t.match(regex("^[A-Z][A-Z0-9_()/.-]+( +[A-Z][A-Z0-9_()/.-]*)+$")) != none
    or (i + 1 < clean.len() and clean.at(i + 1).trim().match(regex("^-+( +-+)+$")) != none))
}

// Tables in a block of output, as (lines: (...), msg: column or none):
//  * a header line and the rows under it that line up with its columns (a
//    log line after a table, or a second table's header, ends it; a "..."
//    line between rows is skipped);
//  * without a header: two or more consecutive rows with three or more
//    columns each, lined up with each other (grep'd kubectl output);
//  * the rows of a box-drawing table.
// `msg`: the table's last column is free text ("MESSAGE", "Message": events),
// which wraps under that column instead of being cut into bands.
#let band-groups(clean) = {
  let count = clean.len()
  let css = clean.map(t => t.clusters())
  let groups = ()
  let i = 0
  while i < count {
    let t = clean.at(i)
    if t.contains("│") {
      let j = i
      while j < count and clean.at(j).contains("│") { j += 1 }
      groups.push((lines: range(i, j), msg: none))
      i = j
      continue
    }
    let hdr = t.trim() != "" and gaps(t) >= 1 and header-line(clean, i)
    let rowish = t.trim() != "" and gaps(t) >= 3
    if not hdr and not rowish { i += 1; continue }
    let starts = col-starts(css.at(i))
    let lines = (i,)
    let j = i + 1
    // the dashes under a header
    if hdr and j < count and clean.at(j).trim().match(regex("^-+( +-+)+$")) != none { lines.push(j); j += 1 }
    while j < count {
      let u = clean.at(j)
      if u.trim() in ("...", "…", "[...]") and j + 1 < count and aligned(css.at(j + 1), starts) {
        lines.push(j); j += 1; continue
      }
      if u.trim() == "" or gaps(u) < 1 or header-line(clean, j) or not aligned(css.at(j), starts) { break }
      lines.push(j)
      j += 1
    }
    let rows = lines.filter(k => k != i and clean.at(k).trim().match(regex("^-+( +-+)+$|^(\.\.\.|…|\[\.\.\.\])$")) == none)
    if (hdr and rows.len() >= 1) or (not hdr and rows.len() >= 1) {
      let last = starts.last()
      let name = css.at(i).slice(last).join().trim()
      let msg = if hdr and lower(name) == "message" { last } else { none }
      groups.push((lines: lines, msg: msg))
      i = j
    } else {
      i += 1
    }
  }
  groups
}

// Over-wide column-aligned output (kubectl get nodes -o wide at 190
// characters): every line of a table is cut at the same column, in a gap
// between two columns, and the rest continues on a marked row below, so
// header and rows stay aligned. Returns, per line, none or (cut, strip).
#let band-cuts(clean, lens, per, groups) = {
  let count = clean.len()
  let cuts = range(count).map(_ => none)
  for grp in groups {
    if grp.msg != none { continue }
    let ls = grp.lines
    if ls.any(k => lens.at(k) > per) {
      let css = ls.map(k => clean.at(k).clusters())
      let cut = none
      for p in range(per, calc.floor(per * 0.4), step: -1) {
        if css.all(cs => cs.len() <= p or (cs.at(p - 1) == " " and (cs.at(p - 2) == " " or cs.at(p) == " "))) {
          cut = p
          break
        }
      }
      if cut != none {
        let rest = css.filter(cs => cs.len() > cut).map(cs => cs.slice(cut).join())
          .filter(r => r.trim() != "")
        let strip = calc.min(..rest.map(r => r.clusters().len() - r.trim(" ", at: start).clusters().len()), 1000)
        for (n, k) in ls.enumerate() {
          let cs = css.at(n)
          if cs.len() > cut and cs.slice(cut).join().trim() != "" { cuts.at(k) = (cut, strip) }
        }
      }
    }
  }
  cuts
}

#let code-box(it) = layout(size => {
  let inset = 7pt
  let width = size.width - 2 * inset     // the text width inside the box
  let avail = width - 1pt
  let texts = it.lines.map(l => l.text)
  let clean = texts.map(t => t.replace("\u{200B}", ""))
  let lens = clean.map(t => t.clusters().len())
  let lang = it.lang
  let count = it.lines.len()
  let is-out = lang in output-langs
  let table-like = tabular(texts, lang)
  let boxy = clean.any(l => l.contains(regex("[\u{2500}-\u{257F}]")))
  let per-of(sz) = calc.floor(avail / (mono-advance * sz))
  let groups = if table-like and is-out { band-groups(clean) } else { () }
  // message column of an events table, per line
  let hints = range(count).map(_ => none)
  for g in groups { if g.msg != none { for k in g.lines { hints.at(k) = g.msg } } }
  let in-table = range(count).map(k => groups.any(g => k in g.lines) or clean.at(k).contains(regex("[\u{2500}-\u{257F}]")))
  // Size. Column output: the size at which the table lines fit (down to
  // `min-table`; the free text of an events table only needs 40 characters
  // after its column); a table too wide even then is cut into aligned bands
  // at the largest size that allows it. Other code: the largest size (down
  // to `min-code`) that wraps no more lines than that smallest size does -
  // one more in a block of eight lines or more, so one long comment does not
  // shrink a whole manifest; lines that wrap at any size do not shrink the
  // block.
  let s = code-size
  let need = calc.max(0, ..range(count).filter(k => in-table.at(k)).map(k =>
    if hints.at(k) != none { calc.min(lens.at(k), hints.at(k) + 40) } else { lens.at(k) }))
  if table-like and need > 0 {
    let st = avail / (need * mono-advance)
    if st >= min-table {
      s = calc.min(code-size, st)
    } else if is-out {
      // (a table that fits on a line at `min-code` is never cut)
      s = min-code
      let pmin = per-of(min-code)
      for sz in (code-size, 7.6pt, 7pt, 6.5pt, 6pt) {
        let p2 = per-of(sz)
        let c2 = band-cuts(clean, lens, p2, groups)
        let ok = groups.filter(g => g.msg == none).all(g => if g.lines.all(k => lens.at(k) <= pmin) {
          g.lines.all(k => lens.at(k) <= p2)
        } else {
          g.lines.all(k => lens.at(k) <= p2 or (c2.at(k) != none
            and lens.at(k) - c2.at(k).at(0) - c2.at(k).at(1) <= p2 - 2))
        })
        if ok { s = sz; break }
      }
    } else {
      s = min-table
    }
  } else {
    let wrapped(sz) = lens.filter(n => n > per-of(sz)).len()
    let allow = wrapped(min-code) + if lens.filter(n => n > 0).len() >= 8 { 1 } else { 0 }
    let fits = lens.filter(n => n > 0).map(n => avail / (n * mono-advance))
      .filter(x => x < code-size and x > min-code)
    let sizes = (code-size, ..fits.sorted().rev(), min-code)
    s = sizes.find(sz => wrapped(sz) <= allow)
  }
  let cw = mono-advance * s
  let per = per-of(s)
  // a little leading between rows (an underscore stays on its own line);
  // none in a box-drawing table, whose lines must join
  let lead = if boxy { 0 } else { 0.1 }
  let pitch = (mono-pitch + lead) * s
  let cuts = if table-like and is-out { band-cuts(clean, lens, per, groups) } else { range(count).map(_ => none) }
  let qs = quote-states(clean, lang)
  // a line is kept with the next one: the first two and last three lines of
  // a block, a comment line (with the code it explains), a column header
  // (with its first row), a Markdown heading in a template, a line that
  // continues on the next one ("\" at the end, a YAML key that opens a
  // mapping), and a line before an empty line (a page never starts with an
  // empty line)
  let is-code = not is-out
  let head = if count >= 10 { 3 } else { 2 }
  let sticky = range(count).map(i => {
    let t = clean.at(i).trim()
    (i < head or i >= count - 3
      or (i + 1 < count and clean.at(i + 1).trim() == "")
      or (is-code and t.starts-with(regex("#($|[^!])|//")))
      or (is-code and t.ends-with("\\"))
      or (lang in ("yaml", "yml") and t.ends-with(":"))
      or (lang == "text" and t.starts-with(regex("#{1,4} ")))
      or (is-out and header-line(clean, i))
      or (table-like and t.match(regex("^-+( +-+)+$")) != none)
      or t.starts-with(regex("[┌├╞╒╓┬]"))
      or (i + 1 < count and clean.at(i + 1).trim().starts-with(regex("[├╞]"))))
  })
  set text(size: s, top-edge: mono-top + lead / 2 * 1em, bottom-edge: mono-bottom - lead / 2 * 1em)
  set par(justify: false, leading: 0pt)
  show linebreak: none
  show "\u{200B}": box(width: 0pt)  // break point set by the filter
  let mark(hang, k) = place(top + left, dx: hang - 1.3 * cw, dy: (k + 0.36 + lead / 2) * pitch,
    polygon(fill: marker-fill, (0pt, 0pt), (0.75 * cw, 0.21 * pitch), (0pt, 0.42 * pitch)))
  let nb(s) = s.replace(regex("^ +"), m => "\u{00A0}" * m.text.len())
  show raw.line: l => {
    let i = l.number - 1
    let n = lens.at(i)
    if n <= per and cuts.at(i) == none {
      return block(spacing: 0pt, width: 100%, sticky: sticky.at(i),
        if l.text == "" [~] else { l })
    }
    // column output cut into aligned bands
    if cuts.at(i) != none {
      let (cut, strip) = cuts.at(i)
      let cs = clean.at(i).clusters()
      let hang = 2 * cw
      let rest = block(spacing: 0pt, width: 100%, inset: (left: hang),
        par(hanging-indent: 2 * cw, nb(cs.slice(cut + strip).join())))
      let rows = int(calc.round(measure(block(width: width, rest)).height / pitch))
      return block(spacing: 0pt, width: 100%, breakable: false, sticky: sticky.at(i), {
        block(spacing: 0pt, nb(cs.slice(0, cut).join().trim(at: end)))
        block(spacing: 0pt, width: 100%, {
          rest
          mark(hang, 0)
          for k in range(1, rows) { mark(hang + 2 * cw, k) }
        })
      })
    }
    // a line that wraps: tokens move to the next row whole (the line breaks
    // only at spaces, also across syntax-highlighting pieces), unless a token
    // alone is longer than a row; a trailing comment moves as a whole when
    // it fits on a row, "#"/"//" stay with the word after them, a trailing
    // "\" with the token before it. Continuation rows start under the last
    // column or the trailing comment (hang-col) and are marked with a small
    // triangle.
    let hc = hang-col(clean.at(i), lang, per, hint: hints.at(i), q0: qs.at(i))
    let hang = hc * cw
    let room = per - hc
    let pieces = line-pieces(l.body)
    let body = if pieces == none {
      show regex(" ?[^ ]+"): t => if t.text.clusters().len() <= room { box(t) } else { t }
      l
    } else {
      // tokens: ((text, sts), ...) runs between spaces; in commands a space
      // inside a quoted string is part of its token (jsonpath='{.a}{" "}{.b}'
      // never breaks at the space that matters), up to a trailing comment,
      // which is one token
      let items = ()
      let cur = ()
      let sp = ""
      let q = qs.at(i)
      let esc = false
      let quoting = is-code
      let comment = false
      let cpat = if lang in slash-langs { regex("^(#|//)") } else { regex("^#") }
      for (s, sts) in pieces {
        for m in s.matches(regex("[^ ]+| +")) {
          let t = m.text
          if t.starts-with(" ") {
            if (q != none or comment) and cur.len() > 0 {
              cur.push((t, ()))
            } else {
              if cur.len() > 0 { items.push((kind: "tok", frags: cur)); cur = () }
              sp += t
            }
          } else {
            if sp != "" {
              if items.len() == 0 { cur.push((nb(sp), ())) } else { items.push((kind: "sp", text: sp)) }
              sp = ""
            }
            if is-code and not comment and q == none and cur.len() == 0 and t.match(cpat) != none {
              quoting = false
              comment = true
            }
            if quoting {
              for ch in t.clusters() {
                if esc { esc = false } else if ch == "\\" and q != "'" { esc = true }
                else if q == none and (ch == "'" or ch == "\"") { q = ch }
                else if ch == q { q = none }
              }
            }
            cur.push((t, sts))
          }
        }
      }
      if cur.len() > 0 { items.push((kind: "tok", frags: cur)) }
      let plain(tok) = tok.frags.map(f => f.at(0)).join().replace("\u{200B}", "")
      // glue: "#", "//" and the like with the next token, a trailing "\" with the previous one
      let glued = ()
      let k = 0
      while k < items.len() {
        let it2 = items.at(k)
        if (it2.kind == "tok" and k + 2 < items.len() and items.at(k + 1).kind == "sp"
            and items.at(k + 1).text == " " and items.at(k + 2).kind == "tok"
            and plain(it2).trim().match(regex("^(#|//|-|--|\||>|\$|&&|\|\|)$")) != none) {
          items.at(k + 2) = (kind: "tok", frags: it2.frags + ((" ", ()),) + items.at(k + 2).frags)
          k += 2
          continue
        }
        if (it2.kind == "tok" and glued.len() >= 2 and glued.last().kind == "sp" and glued.last().text == " "
            and plain(it2).match(regex("^(\\\\|-{1,2}[A-Za-z0-9]{1,2})$")) != none) {
          let sp2 = glued.pop()
          let prev = glued.pop()
          glued.push((kind: "tok", frags: prev.frags + ((sp2.text, ()),) + it2.frags))
          k += 1
          continue
        }
        glued.push(it2)
        k += 1
      }
      // a single space goes with the token after it: where the line wraps
      // there, the continuation row starts with that space (a break inside a
      // token shows none); runs of spaces (aligned columns) stay breakable
      let glued2 = ()
      for (n, t) in glued.enumerate() {
        if t.kind == "tok" and n > 0 and glued.at(n - 1).kind == "sp" and glued.at(n - 1).text == " " {
          let _ = glued2.pop()
          glued2.push((kind: "tok", frags: ((" ", ()),) + t.frags))
        } else { glued2.push(t) }
      }
      let glued = glued2
      glued.map(t => {
        if t.kind == "sp" { return t.text }
        if plain(t).clusters().len() <= room {
          return box(t.frags.map(((s, sts)) => restyle(s.replace("\u{200B}", ""), sts)).join())
        }
        // longer than a row (a quoted string with spaces): its words, each
        // with the spaces before it (a continuation row then shows them:
        // "labels:\n  app:" / "▸ hello"), so it breaks at a space before
        // anywhere else; a word longer than a row breaks at the filter's
        // break points and after } ] ) > , ; | /, a piece of it still longer
        // than a row anywhere
        let words = ()
        let cur = ()
        for (s, sts) in t.frags {
          for m in s.matches(regex(" +|[^ ]+")) {
            if m.text.starts-with(" ") and cur.len() > 0 and not cur.last().at(0).starts-with(" ") {
              words.push(cur); cur = ()
            }
            cur.push((m.text, sts))
          }
        }
        if cur.len() > 0 { words.push(cur) }
        let flen(c) = c.map(f => f.at(0).replace("\u{200B}", "").clusters().len()).sum()
        let draw(c) = c.map(((s, sts)) => if s.starts-with(" ") { text(s) } else { restyle(s.replace("\u{200B}", ""), sts) }).join()
        words.map(wd => {
          if flen(wd) <= room { return box(draw(wd)) }
          let cur2 = ()
          let buf = ""
          let flush(cur2, buf, sts) = if buf == "" { cur2 } else { cur2 + ((buf, sts),) }
          let out = ()
          for (s, sts) in wd {
            for ch in s.clusters() {
              if ch == "\u{200B}" {
                cur2 = flush(cur2, buf, sts); buf = ""
                if cur2.len() > 0 { out.push(cur2) }
                cur2 = ()
                continue
              }
              buf += ch
              if ch in ("}", "]", ")", ">", ",", ";", "|", "/") {
                cur2 = flush(cur2, buf, sts); buf = ""
                out.push(cur2)
                cur2 = ()
              }
            }
            cur2 = flush(cur2, buf, sts); buf = ""
          }
          if cur2.len() > 0 { out.push(cur2) }
          out.map(c => if flen(c) <= room { box(draw(c)) } else { draw(c) }).join()
        }).join()
      }).join()
    }
    let para = par(hanging-indent: hang, body)
    let rows = int(calc.round(measure(block(width: width, para)).height / pitch))
    block(spacing: 0pt, width: 100%, breakable: false, sticky: sticky.at(i), {
      para
      for k in range(1, rows) { mark(hang, k) }
    })
  }
  // blocks of up to ten lines are never split across pages
  block(
    width: 100%, breakable: count > 10, above: 0.8em, below: 1em,
    fill: code-fill, stroke: 0.5pt + code-line, radius: 3pt,
    inset: (x: inset, y: 6.5pt), it)
})

// A code block with a box-drawing table too wide for the page (Trivy
// reports): turned by 90 degrees and floated to the top of a page, so the
// text before it keeps filling the current page.
// The float fills the whole text area: a page of its own, so a block that
// is split across this page does not leave an empty piece of itself below it.
#let codeturn(body, id: none) = place(top, float: true, clearance: 1.2em,
  block(width: 100%, height: text-height - 1.2em,
    align(center + horizon, rotate(-90deg, reflow: true, block(width: text-height - 36pt, body)))
    + if id == none { none } else { [#metadata(none)#label("ebook-dia-" + id + "-f")] }))

// ----------------------------------------------------- keeping together --

// A short paragraph that introduces the block after it (set by the filter).
// (above: the paragraph spacing. Between a paragraph and the block after it
// Typst uses the block's own `above`, not the larger of the two, so a smaller
// value would hide the paragraph break; under a heading the heading's space
// below it applies as for any paragraph.)
#let keep(body) = block(sticky: true, above: 0.95em, below: 0.95em, body)
// The last item of a list, kept with the block it introduces (list spacing above).
#let keepitem(body) = block(sticky: true, above: 0.75em, below: 0.95em, body)
// A short callout or table: never split across pages.
#let unbreak(body) = block(breakable: false, width: 100%, above: 1em, below: 1.2em, body)
// A short list (answer options, a task list): never split across pages.
#let unbreaklist(body) = block(breakable: false, width: 100%, above: 0.95em, below: 0.95em, body)
// The last two items of a list: kept together on one page.
#let listtail(body) = block(breakable: false, width: 100%, above: 0.75em, below: 0.95em, body)
// ... and kept with the block they introduce (a question before its code).
#let keeptail(body) = block(breakable: false, sticky: true, width: 100%, above: 0.75em, below: 0.95em, body)
// A numbered list split by the filter into a head and a kept tail (items 1-8
// and 9-10): both parts get the same number column, so the bodies line up.
// (a show-set rule: it wins over the `set enum(start: 9)` pandoc writes
// for the tail)
#let wideenum(body) = {
  show enum: set enum(numbering: n => box(width: 1.25em, align(end, [#n.])))
  body
}
// A [ ] task list: the box is the list marker (the filter takes it out of
// the item text), so wrapped lines start under the text.
#let tasklist(body) = {
  set list(marker: [☐], body-indent: 0.45em)
  body
}

// Where a heading or a floating diagram landed (page, y), as metadata
// <ebook-pos>, for layout QA (see "Looking at pages" in ebook/README.md):
// no diagram may float above the heading of its section.
#let pos-mark(kind, key) = context [#metadata((kind: kind, key: key, page: here().page(),
  y: here().position().y.pt())) <ebook-pos>]
#let heading-mark(it) = if it.has("label") { pos-mark("h", str(it.label)) }

// ---------------------------------------------------------------- diagrams --

// A Mermaid diagram rendered to SVG by build.py; w/h are CSS pixels, drawn
// at 0.62 pt per px, at most the text width and 85% of the text height.
// `top`: the diagram stands at the top level of the chapter (not in a list,
// box or quote). Where it fits in the rest of the page it stays in place
// (shrunk by up to 12% to fit); else it floats to the top of the next page
// and the text after it fills the rest of this page. A diagram never moves
// further than to the next page and never lands above the text before it.
// `turn` (very wide diagrams at the top level, decided by build.py): turned
// by 90 degrees and floated onto a page of its own.
#let text-bottom = 297mm - 24mm
#let diagram(path, w, h, top: false, turn: false, id: none, strips: none, follow: none) = {
  let natural = w * 0.62pt
  if turn {
    // a page of its own (see codeturn); right under a heading (top: false),
    // a block that fills the rest of the page below that heading
    let tall = if top { text-height - 13pt } else { text-height - 66pt }
    let width = calc.min(natural, tall - 24pt, (text-width - 6pt) * w / h)
    // (the float's mark sits inside the block, whose height is fixed)
    let fm = if id == none or not top { none } else { [#metadata(none)#label("ebook-dia-" + id + "-f")#pos-mark("d", id)] }
    let body = block(width: 100%, height: tall, breakable: false,
      align(center + horizon, rotate(-90deg, reflow: true, image(path, width: width))) + fm)
    if not top { return body }
    if id == none { return place(std.top + center, float: true, clearance: 1.2em, body) }
    // a float of a page of its own, unless little room is left on this page
    // and a block or heading would come before the page is full (`follow`,
    // the height of the plain text after the diagram, from the filter): then
    // the diagram moves to the next page as a block and the text after it
    // follows it (it does not pass the heading or split the block)
    let anchor = label("ebook-dia-" + id)
    return block(height: 0pt, above: 0pt, below: 0pt, [#metadata(none) #anchor #pos-mark("a", id)]) + context {
      let found = query(anchor)
      let room = if found.len() == 0 { text-height } else { text-bottom - found.first().location().position().y }
      if follow != none and follow * 1pt < room and room < text-height / 3 { body }
      else { place(std.top + center, float: true, clearance: 1.2em, body) }
    }
  }
  // `strips` (a long left-to-right chain, decided by build.py): cut at these
  // x positions (px) into strips stacked under each other, each as wide as
  // the page allows, so the chain prints large without being turned
  let gap = 10pt
  let (width, height, draw) = if strips != none {
    let n = strips.len() - 1
    let sws = range(n).map(j => strips.at(j + 1) - strips.at(j))
    let k = calc.min(0.62pt, text-width / calc.max(..sws), (0.85 * text-height - (n - 1) * gap) / (n * h))
    let draw(f) = stack(dir: ttb, spacing: gap * f, ..range(n).map(j => align(center,
      box(width: sws.at(j) * k * f, height: h * k * f, clip: true,
        place(std.top + left, dx: -strips.at(j) * k * f,
          box(width: w * k * f, height: h * k * f, image(path, width: w * k * f)))))))
    (calc.max(..sws) * k, n * h * k + (n - 1) * gap, draw)
  } else {
    let width = calc.min(natural, text-width, 0.85 * text-height * w / h)
    (width, width * h / w, f => image(path, width: width * f))
  }
  // the diagram at `f` times its full size
  let fig(f, above: 1.1em) = block(width: 100%, above: above, below: 1.2em, breakable: false,
    align(center, draw(f)))
  if not top or id == none { return fig(1) }
  // The decision uses where the text before the diagram ends: a metadata
  // anchor, which stays there whatever happens to the diagram (a diagram
  // that moved to the next page cannot "find room" there and justify its
  // own move). A float is chosen only when Typst cannot place it on this
  // page (it would land above the text before it).
  // (The anchor is an empty block, spaced like a paragraph above it and
  // with no space below: bare metadata would travel with the diagram. The
  // filter never makes the paragraph before such a diagram sticky, which
  // would carry the anchor along as well.)
  let anchor = label("ebook-dia-" + id)
  let fmark = label("ebook-dia-" + id + "-f")
  block(height: 0pt, above: 0.95em, below: 0pt, [#metadata(none) #anchor #pos-mark("a", id)])
  context {
    let found = query(anchor)
    if found.len() == 0 { return fig(1) }
    let loc = found.first().location()
    let y = loc.position().y
    // room for the diagram in place (0.9em above it). A float is chosen only
    // when the diagram does not fit here, so Typst cannot put the float at
    // the top of this page either (that needs the height plus a larger
    // clearance): it lands on the next page, never above the text before it.
    let room = text-bottom - y - 0.9em.to-absolute() - 1pt
    // shrink to fit: by up to 12%, more (to 75%) while the labels stay at 7 pt or larger
    let label-pt = 15 * height / h / 1pt / (if strips != none { strips.len() - 1 } else { 1 })
    let least = calc.min(0.88, calc.max(0.75, 7 / label-pt))
    if height <= room { fig(1, above: 0.9em) }
    else if room > 0pt and room >= calc.min(least * height, height - 3em.to-absolute()) {
      fig(room / height, above: 0.9em)
    } else if follow != none and follow * 1pt < room and room < text-height / 3 {
      // little room left, and a block or heading would come before the text
      // after the diagram fills it: the diagram moves to the next page as a
      // block (a float would let that heading or block go before it)
      fig(1, above: 0.9em)
    } else {
      // (`auto`: a float that waits for the next page goes to its top. Should
      // Typst find room for it on this page after all, it goes to the bottom
      // of this page when the anchor is in the lower half - after the text
      // before it, which a top float would push down, changing the anchor's
      // position and so this decision in the next layout pass)
      place(auto, float: true, clearance: 1.4em, block(width: 100%, {
        align(center, draw(1))
        [#metadata(none)#fmark]
        pos-mark("d", id)
      }))
    }
  }
}

// ------------------------------------------------------------- pages --

// The cover. A volume of the five-volume edition (`volume`: its number)
// shows "Volume N of M" and the volume title under the book title, and its
// number inside the ring.
#let cover(title: "", subtitle: "", line: "", volume: none, volumes: 5, volume-title: "") = page(
  margin: 0pt, header: none, footer: none, fill: rgb("#0f2a4a"),
)[
  #set text(font: sans, fill: white)
  #set par(justify: false)
  // decorative ring of hexagons (generic, not a trademark)
  #place(top + left, dx: 108mm, dy: 22mm, {
    for i in range(7) {
      let a = i * 360deg / 7
      place(dx: 34mm + 26mm * calc.cos(a), dy: 34mm + 26mm * calc.sin(a),
        polygon.regular(size: 15mm, vertices: 6,
          fill: rgb("#2f6db5").transparentize(20% + i * 8%), stroke: none))
    }
    place(dx: 26mm, dy: 26mm, circle(radius: 8mm, fill: none, stroke: 2.5pt + rgb("#9cc3ee")))
    if volume != none {
      place(dx: 26mm, dy: 26mm, box(width: 16mm, height: 16mm,
        align(center + horizon, text(size: 22pt, weight: "black", fill: rgb("#9cc3ee"), str(volume)))))
    }
  })
  #place(left + top, dx: 22mm, dy: if volume == none { 120mm } else { 108mm }, block(width: 166mm)[
    #text(size: 11pt, weight: "bold", tracking: 0.25em, fill: rgb("#9cc3ee"))[A HANDS-ON COURSE]
    #v(6mm)
    #text(size: 40pt, weight: "black", hyphenate: false,
      title.split(": ").join(":\n"))
    #if volume != none {
      v(9mm)
      text(size: 11pt, weight: "bold", tracking: 0.25em, fill: rgb("#9cc3ee"),
        upper("Volume " + str(volume) + " of " + str(volumes)))
      v(3mm)
      block(width: 150mm, text(size: 26pt, weight: "bold", hyphenate: false, volume-title))
      v(2mm)
    }
    #v(8mm)
    #block(width: 140mm, text(size: if volume == none { 15pt } else { 13pt }, fill: rgb("#d7e6f7"),
      hyphenate: false, subtitle))
    #v(10mm)
    #box(width: 40mm, height: 1.2pt, fill: rgb("#9cc3ee"))
  ])
  #place(left + bottom, dx: 22mm, dy: -24mm,
    text(size: 10.5pt, fill: rgb("#d7e6f7"), line))
]

// Copyright and license notice, printed on the back of the cover.
#let license-note = [
  © 2026 Cir0cuit. The text of this book is licensed under the Creative Commons
  Attribution-NonCommercial-ShareAlike 4.0 International License (CC BY-NC-SA 4.0):
  #link("https://creativecommons.org/licenses/by-nc-sa/4.0/")[creativecommons.org/licenses/by-nc-sa/4.0].
  You may copy, share and adapt it for non-commercial purposes if you credit the course,
  link to the license, say what you changed and share your version under the same license.
  You may not sell it, or anything made from it, or use it in a paid product, course or service.
  The code and configuration in it, the code blocks and the files under `labs/`, are licensed
  under the MIT License: #link("https://opensource.org/license/mit")[opensource.org/license/mit].
  The full license texts are the files `LICENSE` and `LICENSE-CODE` of the course repository.
]

// The back of the single-file edition's cover: the license notice.
#let copyright-page(line: "") = page(header: none, footer: none)[
  #set text(size: 9.6pt)
  #set par(justify: false, leading: 0.62em)
  #align(bottom, block(width: 100%, inset: (bottom: 6mm))[
    #box(width: 30mm, height: 1.2pt, fill: accent)
    #v(4mm)
    #license-note
    #v(3mm)
    #text(fill: muted, line)
  ])
]

// The back of a volume's cover: one paragraph that lists all volumes, then
// the license notice. `volumes`: ((title, contents), ...); `example`: a
// cross-volume reference as the volume prints it.
#let volume-note(current: 1, title: "", line: "", volumes: (), example: "") = page(header: none, footer: none)[
  #set text(size: 9.6pt)
  #set par(justify: false, leading: 0.62em)
  #align(bottom, block(width: 100%, inset: (bottom: 6mm))[
    #box(width: 30mm, height: 1.2pt, fill: accent)
    #v(4mm)
    This is volume #current of #volumes.len() of _#(title)_. The course is published in
    #volumes.len() volumes: #volumes.enumerate().map(((i, (t, c))) => {
      let entry = [Vol.~#(i + 1), #t (#c)]
      if i + 1 == current { strong(entry) } else { entry }
    }).join("; "). The same content is also available as one single-file book. Links
    to chapters and sections inside this volume are clickable; a chapter in another
    volume is named by volume and chapter number instead, for example
    "#example".
    #v(3mm)
    #license-note
    #v(3mm)
    #text(fill: muted, line)
  ])
]

#let part(title, num: none, info: (), chapters: ()) = page(header: none, footer: none)[
  #v(28mm)
  #if num != none {
    text(font: sans, size: 12pt, weight: "bold", tracking: 0.2em, fill: accent, upper(num))
    v(4mm)
  }
  #heading(level: 1, title)
  #v(4mm)
  #box(width: 50mm, height: 2pt, fill: accent)
  #v(8mm)
  #if info.len() > 0 {
    set text(font: sans, size: 9.5pt)
    grid(columns: (auto, 1fr), column-gutter: 10pt, row-gutter: 7pt,
      ..info.map(((k, v)) => (text(fill: muted, weight: "bold", k), v)).flatten())
    v(10mm)
  }
  #set text(size: 10.5pt)
  #set par(justify: false)
  #for (lbl, t) in chapters {
    block(above: 0.6em, below: 0.6em, link(label(lbl), text(fill: ink, {
      t
      box(width: 1fr, repeat(gap: 0.25em)[.])
      context counter(page).at(label(lbl)).first()
    })))
  }
]

// ------------------------------------------------------------- header --

#let running-header(book-title) = context {
  let pg = here().page()
  let chapters = query(heading.where(level: 2))
  if chapters.any(h => h.location().page() == pg) { return none }
  let prev = chapters.filter(h => h.location().page() < pg)
  if prev.len() == 0 { return none }
  let (num, t) = split-title(prev.last().body)
  set text(font: sans, size: 8.4pt, fill: muted)
  grid(columns: (1fr, auto), column-gutter: 12pt,
    align(left, if num != none { text(weight: "bold", fill: accent, num) + h(6pt) + t } else { t }),
    align(right, text(fill: muted, book-title)))
  v(-6pt)
  line(length: 100%, stroke: 0.4pt + code-line)
}

// ------------------------------------------------------------- volumes --

// In a volume of the five-volume edition, a link to a chapter (or a heading
// in it) that is printed in another volume cannot be followed. build.py
// applies this as `show link: cross-volume.with(others)`, where `others`
// maps the label of every chapter outside the volume ("ch1.04", "howto") to
// (reference, short reference, pattern): the link becomes plain text. A link
// text that only names the chapter (matches `pattern`: "1.04",
// "1.04 — Labels", "Appendix B") is replaced by the reference
// "Vol. 2, ch. 1.04 — Title"; any other link text is kept and followed by
// the reference in parentheses. Inside tables (marked by `mark-table`, also
// applied by build.py in volumes only) the short reference "Vol. 2,
// ch. 1.04" is used, so that narrow columns do not grow.
#let in-table = state("ebook-in-table", false)
#let mark-table(it) = { in-table.update(true); it; in-table.update(false) }
#let cross-volume(others, it) = {
  if type(it.dest) != label { return it }
  let target = others.at(str(it.dest).split("--").first(), default: none)
  if target == none { return it }
  let (note, short, pattern) = target
  let names-chapter = plain(it.body).trim().match(regex(pattern)) != none
  context {
    let ref = if in-table.get() { short } else { note }
    if names-chapter { ref } else { it.body + " (" + ref + ")" }
  }
}

// --------------------------------------------------------------- book --

// `header-title`: the book title on the right of the running header.
#let book(title: "", header-title: "Kubernetes: Zero to CKA & CKS", body) = {
  set document(title: title, author: "Cir0cuit", keywords: ("Kubernetes", "CKA", "CKS"),
    description: "© 2026 Cir0cuit. Text licensed under CC BY-NC-SA 4.0; code under the MIT License.")
  set page(
    paper: "a4",
    margin: (x: 24mm, top: 26mm, bottom: 24mm),
    numbering: "1",
    header: running-header(header-title),
    footer: context align(center, text(font: sans, size: 8.8pt, fill: muted, counter(page).display())),
  )
  // no hyphenation: the text is ragged-right, and hyphens inside names
  // ("empty-Dir", "kube-apis-erver") read as part of the name
  set text(font: serif, size: body-size, lang: "en", fill: ink, hyphenate: false)
  // colour emoji: from the emoji font everywhere (also in headings, whose sans
  // font list would find a plain outline glyph first), slightly smaller and
  // with the line-height edges of the text, so a line with an emoji is not
  // taller than the others
  show regex("[\u{26A0}\u{26F5}\u{2705}\u{2714}\u{274C}\u{1F300}-\u{1FAFF}]"): set text(
    font: emoji-fonts, size: 0.92em, top-edge: 0.66em, bottom-edge: "baseline")
  // ragged-right: commands in inline code keep their spacing, and lines
  // with long unbreakable code get no stretched word gaps
  set par(justify: false, leading: 0.6em, spacing: 0.95em)
  set list(indent: 0.4em, body-indent: 0.5em, spacing: 0.75em)
  set enum(indent: 0.4em, body-indent: 0.5em, spacing: 0.75em)
  set heading(numbering: none)

  // ---- headings
  show heading: set text(font: sans, fill: ink, hyphenate: false)
  show heading.where(level: 1): it => block(below: 0pt,
    text(size: 30pt, weight: "black", fill: ink, it.body))
  show heading.where(level: 2): it => {
    pagebreak(weak: true)
    let (num, t) = split-title(it.body)
    block(width: 100%, above: 0pt, below: 1.4em, sticky: true, {
      v(10mm)
      if num != none {
        text(size: 13pt, weight: "bold", fill: accent, tracking: 0.08em, num)
        v(2mm, weak: false)
      }
      text(size: 24pt, weight: "bold", fill: ink, t)
      v(3mm)
      box(width: 100%, height: 1.4pt, fill: accent)
      heading-mark(it)
    })
  }
  show heading.where(level: 3): it => block(above: 1.7em, below: 0.75em, sticky: true,
    text(size: 15pt, weight: "bold", fill: accent, it.body) + heading-mark(it))
  show heading.where(level: 4): it => block(above: 1.4em, below: 0.8em, sticky: true,
    text(size: 12pt, weight: "bold", it.body) + heading-mark(it))
  show heading.where(level: 5): it => block(above: 1.2em, below: 0.55em, sticky: true,
    text(size: 10.6pt, weight: "bold", it.body) + heading-mark(it))
  show heading.where(level: 6): it => block(above: 1.1em, below: 0.5em, sticky: true,
    text(size: 10pt, weight: "bold", style: "italic", it.body))
  show heading.where(level: 4): set heading(outlined: false, bookmarked: false)
  show heading.where(level: 5): set heading(outlined: false, bookmarked: false)
  show heading.where(level: 6): set heading(outlined: false, bookmarked: false)
  // code in a heading: at the heading's size, without the highlight. This
  // rule comes after the level rules: a later show rule runs first, and the
  // heading it returns is then drawn by the level rule with it in effect.
  show heading: it => {
    show raw.where(block: false): r => icode(r, size: 0.92em, hl: false, glue: 60)
    it
  }

  // ---- links
  show link: it => {
    if type(it.dest) == str { text(fill: link-ext, it) }
    else if type(it.dest) == label { text(fill: link-int, it) }
    else { it }
  }

  // ---- code
  show raw: set text(font: mono)
  set raw(tab-size: 8)  // as a terminal shows tab-separated output
  // Typst has no PowerShell grammar; this one comes from bat (see the file)
  set raw(syntaxes: ("syntaxes/PowerShell.sublime-syntax", "syntaxes/Dockerfile.sublime-syntax"))
  show raw.where(block: true): set text(size: code-size)
  show raw.where(block: true): code-box
  show raw.where(block: false): it => icode(it)

  // ---- block quotes become callouts
  show quote.where(block: true): it => block(
    width: 100%, breakable: true, above: 0.9em, below: 1em,
    fill: accent-soft, stroke: (left: 3pt + accent), radius: (right: 3pt),
    inset: (left: 10pt, right: 9pt, y: 7pt),
    // set block spacing: inside a quote a list after a paragraph would
    // otherwise get an extra blank line above it
    { set text(size: 0.94em); set par(justify: false); set block(spacing: 0.95em); it.body })

  // ---- tables
  show figure.where(kind: table): set block(breakable: true, above: 1em, below: 1.2em)
  set table.cell(breakable: false)  // a row is never split across pages
  show figure.where(kind: table): set figure(supplement: none, numbering: none)
  set table(
    inset: (x: 5pt, y: 4pt),
    stroke: (x, y) => (bottom: 0.4pt + code-line),
    fill: (x, y) => if y == 0 { rgb("#dde7f3") } else if calc.even(y) { rgb("#f6f8fb") } else { none },
  )
  show table: set text(size: 8.9pt, hyphenate: false)
  show table: set par(justify: false, leading: 0.5em)
  show table.cell.where(y: 0): set text(font: sans, weight: "bold", size: 8.6pt)
  show table: it => {
    set align(left)
    show raw.where(block: false): r => icode(r, size: 0.88em, glue: 26)
    it
  }

  // ---- misc
  // a thematic break (Markdown ---) that falls at the top of a page is
  // dropped: the page break separates the parts already
  show divider: it => context {
    if here().position().y > 26mm + 8pt { it }
  }
  show image: set align(center)
  set line(stroke: 0.5pt + code-line)
  show "★": set text(fill: rgb("#c98a00"))

  body
}

// --------------------------------------------------------------- toc --

#let toc() = {
  heading(level: 2, outlined: false, bookmarked: true)[Contents]
  set par(justify: false)
  show outline.entry.where(level: 1): set block(above: 1.3em, below: 0.5em)
  show outline.entry.where(level: 1): set text(font: sans, weight: "bold", size: 11pt, fill: accent)
  show outline.entry.where(level: 2): set block(above: 0.75em)
  show outline.entry.where(level: 2): set text(size: 10.4pt, weight: "bold")
  show outline.entry.where(level: 3): set block(above: 0.32em)
  show outline.entry.where(level: 3): set text(size: 9pt, fill: rgb("#30363d"))
  outline(title: none, depth: 3, indent: 1.4em)
}
