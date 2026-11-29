-- SPDX-License-Identifier: MIT
--[[
course.lua - pandoc Lua filter that turns one course module (GitHub-flavoured
Markdown) into Typst content for the ebook.

It runs in two modes, selected with the metadata field `mode`:

  collect  Writes a JSON file (`collect_out`) with the GitHub-style heading
           identifiers of the document and every ```mermaid block (text and
           SHA-1). build.py uses it to build the book-wide anchor map and to
           render the diagrams before the real conversion.

  convert  Rewrites the document for the Typst writer:
             * heading ids are prefixed per chapter so they are unique in the
               book; heading levels are shifted (parts are level 1);
             * relative links to other modules become internal links to the
               target chapter or heading; links to files under labs/ become
               a monospace path; external links are kept;
             * <details><summary>X</summary> ... </details> become an
               #answer("X")[...] box with all inner Markdown rendered;
             * <br> -> line break, <kbd>..</kbd> -> #kbd[..], a raw HTML
               <table> becomes a real table, any other raw inline HTML
               (e.g. <file>) is kept as literal text;
             * ```mermaid blocks become #diagram(...) images (rendered by
               build.py, looked up by content hash);
             * the module's trailing "Next: [...]" line is kept (as a link).
           Statistics and problems (unresolved links, ...) are written to
           the JSON file `stats_out`.

Metadata fields (passed with -M by build.py):
  mode, chapter_id, chapter_src, chapter_label, title_override,
  subshift (extra level shift for headings below the chapter title),
  anchors_file, mermaid_index, collect_out, stats_out
]]

local stringify = pandoc.utils.stringify

local cfg = {}
local stats = {
  details = 0, details_unmatched = 0, mermaid = 0, mermaid_missing = {},
  br = 0, kbd = 0, raw_literal = {}, html_tables = 0,
  links_internal = 0, links_external = 0, links_labs = 0, labs_paths = {},
  unresolved = {},
}

local function meta_str(meta, key)
  local v = meta[key]
  if v == nil then return nil end
  return stringify(v)
end

local function read_json(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local s = f:read("a")
  f:close()
  return pandoc.json.decode(s, false)
end

local function write_json(path, obj)
  local f = assert(io.open(path, "wb"))
  f:write(pandoc.json.encode(obj))
  f:close()
end

-- Typst string literal
local function tstr(s)
  s = s:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", " ")
  return '"' .. s .. '"'
end

local function url_decode(s)
  return (s:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

local function normalize(path)
  local parts = {}
  for seg in path:gmatch("[^/]+") do
    if seg == ".." then
      table.remove(parts)
    elseif seg ~= "." then
      table.insert(parts, seg)
    end
  end
  return table.concat(parts, "/")
end

local function dirname(path)
  return path:match("^(.*)/[^/]*$") or ""
end

----------------------------------------------------------------------------
-- collect mode
----------------------------------------------------------------------------

local function collect(doc)
  local ids, h1, title, mermaid = {}, nil, nil, {}
  doc:walk({
    Header = function(h)
      if h.level == 1 and not h1 then
        h1 = h.identifier
        title = stringify(h.content)
      end
      table.insert(ids, h.identifier)
    end,
    -- each diagram with the text right before and after it: build.py does not
    -- turn a diagram round when that text talks about its "left" or "right"
    Blocks = function(bl)
      for i, cb in ipairs(bl) do
        if cb.t == "CodeBlock" and cb.classes[1] == "mermaid" then
          local ctx = {}
          for k = math.max(1, i - 2), math.min(#bl, i + 2) do
            if k ~= i and bl[k].t ~= "CodeBlock" then table.insert(ctx, stringify(bl[k])) end
          end
          table.insert(mermaid, { hash = pandoc.utils.sha1(cb.text), code = cb.text,
                                  context = table.concat(ctx, " ") })
        end
      end
    end,
  })
  write_json(cfg.collect_out, { ids = ids, h1 = h1 or "", title = title or "", mermaid = mermaid })
  return pandoc.Pandoc({}, doc.meta)
end

----------------------------------------------------------------------------
-- convert mode: inline raw HTML
----------------------------------------------------------------------------

local function is_raw_html(el, ...)
  if el.t ~= "RawInline" or el.format ~= "html" then return false end
  local s = el.text:lower():gsub("%s", "")
  for _, want in ipairs({ ... }) do
    if s == want then return true end
  end
  return false
end

local function fix_inlines(inls)
  local out = pandoc.Inlines({})
  local i = 1
  while i <= #inls do
    local el = inls[i]
    if el.t == "RawInline" and el.format == "html" then
      if is_raw_html(el, "<br>", "<br/>") then
        out:insert(pandoc.LineBreak())
        stats.br = stats.br + 1
      elseif is_raw_html(el, "<kbd>") then
        local j = i + 1
        local inner = pandoc.Inlines({})
        while j <= #inls and not is_raw_html(inls[j], "</kbd>") do
          inner:insert(inls[j])
          j = j + 1
        end
        out:insert(pandoc.RawInline("typst", "#kbd["))
        out:extend(inner)
        out:insert(pandoc.RawInline("typst", "];"))
        stats.kbd = stats.kbd + 1
        i = j
      else
        -- unknown tag such as <file> in prose: keep it visible as text
        out:insert(pandoc.Str(el.text))
        table.insert(stats.raw_literal, el.text)
      end
    else
      out:insert(el)
    end
    i = i + 1
  end
  -- multiple-choice options written on their own source lines ("a) ...",
  -- "b) ..."): keep them on their own lines, as the layout of the source
  -- shows; options that share a line stay one paragraph
  local marks, own = 0, 0
  for k, el in ipairs(out) do
    if el.t == "Str" and el.text:match("^%(?[a-f]%)$") then
      marks = marks + 1
      local prev = out[k - 1]
      if prev == nil or prev.t == "SoftBreak" then own = own + 1 end
    end
  end
  local options_own_lines = marks >= 2 and own == marks
  -- all options on one source line of their own ("a) cgroups b) the pid
  -- namespace ..."): that line starts on a new line under the question
  local first_mark_own = false
  if marks >= 2 and own == 1 then
    for k, el in ipairs(out) do
      if el.t == "Str" and el.text:match("^%(?[a-f]%)$") then
        local prev = out[k - 1]
        first_mark_own = prev ~= nil and prev.t == "SoftBreak"
        break
      end
    end
  end
  for k, el in ipairs(out) do
    -- an option mark stays with the word after it
    if marks >= 2 and el.t == "Str" and el.text:match("^%(?[a-f]%)$") and out[k + 1] and out[k + 1].t == "Space" then
      out[k + 1] = pandoc.Str("\u{00A0}")
    end
    if first_mark_own and el.t == "SoftBreak" and out[k + 1] and out[k + 1].t == "Str"
       and out[k + 1].text:match("^%(?[a-f]%)$") then
      out[k] = pandoc.LineBreak()
      first_mark_own = false
    end
    if el.t == "Str" and (el.text:find("%d\u{2013}%d") or el.text:find("%d%-[%*%d]")) then
      -- no line break inside a number range ("p.10–13", "1–3", "11–12") or
      -- after the "-" of a version or port range ("1.37.3-*", "30000-32767"):
      -- a word joiner (U+2060) after the dash
      out[k] = pandoc.Str((el.text:gsub("(%d\u{2013})(%d)", "%1\u{2060}%2"):gsub("(%d%-)([%*%d])", "%1\u{2060}%2")))
    end
    -- a number stays with its unit ("1–3 min", "15 s"), a separator dot with
    -- the link before it ("[a](..) · [b](..)")
    if el.t == "Space" and out[k + 1] and out[k + 1].t == "Str" then
      local pv, nx = (out[k - 1] and out[k - 1].t == "Str") and out[k - 1].text or "", out[k + 1].text
      if (pv:match("%d$") and (nx:match("^min[%.,;:)]?$") or nx:match("^h[%.,;:)]?$") or nx:match("^s[%.,;:)]?$")
          or nx:match("^ms[%.,;:)]?$") or nx:match("^[KMGT]i?B[%.,;:)]?$") or nx:match("^[MG]i[%.,;:)]?$")))
         or nx == "\u{00B7}" then
        out[k] = pandoc.Str("\u{00A0}")
      end
    end
  end
  for k, el in ipairs(out) do
    local nxt = out[k + 1]
    if el.t == "Str" and el.text:find("\239\184\143") then
      -- U+FE0F (emoji presentation selector) prints as an extra gap
      el.text = el.text:gsub("\239\184\143", "")
    end
    if el.t == "Str" and el.text:match("→$") and nxt and nxt.t == "Space" then
      out[k + 1] = pandoc.Str("\u{00A0}")  -- keep "→" with the link after it
    end
    -- "→ [1.01](..), [2.06](..)" (glossary cross-references, up to three
    -- links): no module number alone on a line
    if el.t == "Str" and el.text:match("→$") and nxt and nxt.t == "Space" then
      local j, links, spaces = k + 2, 0, {}
      while out[j] and out[j].t == "Link" do
        links = links + 1
        local c = out[j + 1]
        if c and c.t == "Str" and c.text == "," and out[j + 2] and out[j + 2].t == "Space"
           and out[j + 3] and out[j + 3].t == "Link" then
          table.insert(spaces, j + 2)
          j = j + 3
        else
          break
        end
      end
      if links <= 3 then
        for _, sp in ipairs(spaces) do out[sp] = pandoc.Str("\u{00A0}") end
      end
    end
    -- an emoji stays on the line of the word before it
    if el.t == "Space" and nxt and nxt.t == "Str" then
      local cp = utf8.codepoint(nxt.text, 1)
      if cp == 0x26A0 or cp == 0x26F5 or cp == 0x2705 or cp == 0x2714 or cp == 0x274C
         or (cp >= 0x1F300 and cp <= 0x1FAFF) then
        out[k] = pandoc.Str("\u{00A0}")
      end
    end
    if options_own_lines and el.t == "SoftBreak" and nxt and nxt.t == "Str" and nxt.text:match("^%(?[a-f]%)$") then
      out[k] = pandoc.LineBreak()
    end
  end
  return out
end

----------------------------------------------------------------------------
-- convert mode: raw HTML <table> (with Markdown blocks inside the cells)
----------------------------------------------------------------------------

local STRUCT = { table = true, thead = true, tbody = true, tr = true, td = true, th = true }

local function html_table(group)
  local rows, row, cell = {}, nil, nil
  local function add_text(txt)
    if cell and txt:match("%S") then
      for _, b in ipairs(pandoc.read(txt, "html").blocks) do table.insert(cell.blocks, b) end
    end
  end
  for _, b in ipairs(group) do
    if b.t == "RawBlock" and b.format == "html" then
      local s, pos, acc = b.text, 1, ""
      while true do
        local a, e, close, name = s:find("<(/?)(%a+)[^>]*>", pos)
        if not a then
          acc = acc .. s:sub(pos)
          break
        end
        name = name:lower()
        if STRUCT[name] then
          acc = acc .. s:sub(pos, a - 1)
          add_text(acc)
          acc = ""
          if close == "" and name == "tr" then
            row = { cells = {} }
            table.insert(rows, row)
          elseif close == "" and (name == "td" or name == "th") then
            cell = { blocks = {}, th = (name == "th") }
            if not row then row = { cells = {} }; table.insert(rows, row) end
            table.insert(row.cells, cell)
          elseif close == "/" and (name == "td" or name == "th") then
            cell = nil
          elseif close == "/" and name == "tr" then
            row = nil
          end
        else
          acc = acc .. s:sub(pos, e)
        end
        pos = e + 1
      end
      add_text(acc)
    elseif cell then
      table.insert(cell.blocks, b)
    end
  end
  local ncol = 0
  for _, r in ipairs(rows) do ncol = math.max(ncol, #r.cells) end
  local function cells_of(r)
    local out = {}
    for c = 1, ncol do
      out[c] = (r.cells[c] and r.cells[c].blocks) or {}
    end
    return out
  end
  local headers, body = {}, {}
  local start = 1
  if rows[1] and #rows[1].cells > 0 and rows[1].cells[1].th then
    headers = cells_of(rows[1])
    start = 2
  end
  for k = start, #rows do table.insert(body, cells_of(rows[k])) end
  local aligns, widths = {}, {}
  for c = 1, ncol do aligns[c] = pandoc.AlignDefault; widths[c] = 0 end
  stats.html_tables = stats.html_tables + 1
  return pandoc.utils.from_simple_table(pandoc.SimpleTable({}, aligns, widths, headers, body))
end

----------------------------------------------------------------------------
-- convert mode: <details> grouping (and raw HTML tables)
----------------------------------------------------------------------------

local function summary_of(raw)
  local s = raw:match("<summary>(.-)</summary>")
  if s then
    s = s:gsub("<[^>]+>", ""):gsub("^%s+", ""):gsub("%s+$", "")
    return s
  end
  return "Details"
end

-- A short answer box (a few lines, no long code) is never split across pages.
local function short_box(blocks, from)
  local chars = 0
  for k = from, #blocks do
    local b = blocks[k]
    if b.t == "CodeBlock" then
      local _, lines = b.text:gsub("\n", "")
      if lines >= 8 then return false end
      chars = chars + #b.text
    elseif b.t ~= "RawBlock" then
      chars = chars + #stringify(b)
    end
  end
  return chars < 600
end

local function group_blocks(blocks)
  local out = pandoc.Blocks({})
  local open = 0
  local stack = {}
  local i = 1
  while i <= #blocks do
    local b = blocks[i]
    if b.t == "RawBlock" and b.format == "html" and b.text:match("^%s*<table") then
      local group = { b }
      local j = i
      local function closes(x)
        return x.t == "RawBlock" and x.format == "html" and x.text:match("</table>%s*$") ~= nil
      end
      while not closes(blocks[j]) and j < #blocks do
        j = j + 1
        table.insert(group, blocks[j])
      end
      out:insert(html_table(group))
      i = j
    elseif b.t == "RawBlock" and b.format == "html" and b.text:match("^%s*<details") then
      local summary = summary_of(b.text)
      local rest = b.text:gsub("^%s*<details[^>]*>", ""):gsub("^%s*<summary>.-</summary>", "")
      out:insert(pandoc.RawBlock("typst", "#answer(" .. tstr(summary) .. ")["))
      table.insert(stack, { at = #out, summary = summary })
      open = open + 1
      stats.details = stats.details + 1
      if rest:match("%S") then
        if rest:match("^%s*</details>%s*$") then
          out:insert(pandoc.RawBlock("typst", "]"))
          table.remove(stack)
          open = open - 1
        else
          for _, x in ipairs(pandoc.read(rest, "gfm").blocks) do out:insert(x) end
        end
      end
    elseif b.t == "RawBlock" and b.format == "html" and b.text:match("^%s*</details>%s*$") then
      if open > 0 then
        local top = table.remove(stack)
        if top and short_box(out, top.at + 1) then
          out[top.at] = pandoc.RawBlock("typst", "#answer(" .. tstr(top.summary) .. ", breakable: false)[")
          stats.short_boxes = (stats.short_boxes or 0) + 1
        end
        out:insert(pandoc.RawBlock("typst", "]"))
        open = open - 1
      else
        stats.details_unmatched = stats.details_unmatched + 1
      end
    else
      out:insert(b)
    end
    i = i + 1
  end
  while open > 0 do
    out:insert(pandoc.RawBlock("typst", "]"))
    open = open - 1
    stats.details_unmatched = stats.details_unmatched + 1
  end
  return out
end

----------------------------------------------------------------------------
-- convert mode: links, headings, mermaid
----------------------------------------------------------------------------

local anchors, mermaid_index

local function resolve_internal(path, frag, link)
  local target = anchors[path]
  if not target then return nil end
  if frag == nil or frag == "" or frag == target.h1 then
    return target.label
  end
  if target.idset[frag] then
    return target.prefix .. frag
  end
  return nil
end

local function unresolved(link, why)
  table.insert(stats.unresolved, { target = link.target, text = stringify(link.content), why = why })
end

local function fix_link(link)
  local t = link.target
  if t:match("^%a[%w+.-]*:") then
    stats.links_external = stats.links_external + 1
    -- a URL shown as its own text breaks only after a "/" of its path, never
    -- after "https://" or inside the host name
    local txt = stringify(link.content)
    local head, rest = t:match("^(%a[%w+.-]*://[^/]*/?)(.*)$")
    if head and (txt == t or txt == t:gsub("/$", "")) then
      local raw = { "#box(" .. tstr(head) .. ")" }
      for seg in rest:gmatch("[^/]*/?") do
        if seg ~= "" then table.insert(raw, "#box(" .. tstr(seg) .. ")") end
      end
      link.content = pandoc.Inlines({ pandoc.RawInline("typst", table.concat(raw)) })
      return link
    end
    return nil
  end
  local path, frag = t:match("^([^#]*)#?(.*)$")
  path = url_decode(path)
  frag = url_decode(frag or "")
  local trailing = path:match("/$") ~= nil
  local full
  if path == "" then
    full = cfg.src
  else
    local base = dirname(cfg.src)
    full = normalize((base ~= "" and (base .. "/") or "") .. path)
  end
  local label = resolve_internal(full, frag, link)
  if label then
    link.target = "#" .. label
    stats.links_internal = stats.links_internal + 1
    return link
  end
  if anchors[full] then
    unresolved(link, "anchor not found in " .. full)
    return link.content
  end
  if full == "labs" or full:match("^labs/") then
    local shown = full .. ((trailing or full == "labs") and "/" or "")
    stats.links_labs = stats.links_labs + 1
    table.insert(stats.labs_paths, full)
    local c = link.content
    local ctext = stringify(c):gsub("^%./", ""):gsub("/$", "")
    if (#c == 1 and c[1].t == "Code") or ctext == full then
      return pandoc.Code(shown)  -- the link text is the path: show it once
    end
    local out = pandoc.Inlines({})
    out:extend(c)
    out:insert(pandoc.Space())
    out:insert(pandoc.Span({ pandoc.Str("("), pandoc.Code(shown), pandoc.Str(")") }, { class = "labpath" }))
    return out
  end
  unresolved(link, "no chapter for " .. full)
  return link.content
end

-- "text (`labs/...`)" from fix_link: inside a parenthesis already open
-- ("([template](labs/..), [scorecard](labs/..))") it becomes "text: `labs/...`"
-- (no nested parentheses)
local function lab_paths(inls)
  local found = false
  for _, el in ipairs(inls) do
    if el.t == "Span" and el.classes:includes("labpath") then found = true; break end
  end
  if not found then return nil end
  local out = pandoc.Inlines({})
  local depth = 0
  for _, el in ipairs(inls) do
    if el.t == "Span" and el.classes:includes("labpath") then
      if depth > 0 and #out > 0 and out[#out].t == "Space" then
        out[#out] = pandoc.Str(":")
        out:insert(pandoc.Space())
        out:insert(el.content[2])
      else
        out:extend(el.content)
      end
    else
      if el.t == "Str" then
        local _, o = el.text:gsub("%(", "")
        local _, c = el.text:gsub("%)", "")
        depth = math.max(0, depth + o - c)
      end
      out:insert(el)
    end
  end
  return out
end

local function fix_header(h)
  if h.level == 1 then
    h.identifier = cfg.label
    if cfg.title_override then
      h.content = pandoc.Inlines({ pandoc.Str(cfg.title_override) })
    end
    h.level = 2
  else
    h.identifier = cfg.prefix .. h.identifier
    h.level = h.level + 1 + cfg.subshift
  end
  -- no very short last word alone on the second line of a heading ("... Lab 3)")
  local n = #h.content
  if n >= 3 and h.content[n].t == "Str" and h.content[n - 1].t == "Space"
     and (utf8.len(h.content[n].text) or 9) <= 4 then
    h.content[n - 1] = pandoc.Str("\u{00A0}")
  end
  return h
end

-- Break points. A break inside a token is allowed after a character of a
-- given rank (1 = best); rank_at returns nil where a break would read
-- wrong: inside "://", between the digits of 10.96.0.1 or v1.37.0, inside
-- "==", after the ":" of host:8080 or image:1.30, or after the leading
-- dashes of --flag.
local ZWSP = "\u{200B}"

local function is_word(ch) return ch ~= "" and ch:match("[%w]") ~= nil end

local function rank_at(s, i)
  local ch, pv, nx = s:sub(i, i), s:sub(i - 1, i - 1), s:sub(i + 1, i + 1)
  if nx == "" or i <= 1 then return nil end
  if ch == "/" then
    if nx == "/" or (pv == "/" and s:sub(i - 2, i - 2) == ":") then return nil end
    return 1
  end
  if ch:match("[,;|&]") then return 1 end
  if ch:match("[%)%]}>]") then return 2 end
  if ch == "." then
    if pv:match("%d") and nx:match("%d") then return nil end
    if is_word(pv) and is_word(nx) then return 2 end
    return nil
  end
  if ch == "=" then
    if nx == "=" or pv == "=" or pv == "!" or pv == "" then return nil end
    return 3
  end
  if ch == ":" then
    if nx == "/" or nx == ":" or nx:match("%d") then return nil end
    return 3
  end
  if (ch == "-" or ch == "_") and is_word(pv) and is_word(nx) then return 4 end
  if ch:match("%l") and nx:match("%u") then return 4 end
  return nil
end

-- A token longer than `target` characters gets U+200B break points so that
-- no piece is longer than `target`: each break at the best-ranked point in
-- the second half of the allowed piece (else anywhere in it), else a hard
-- cut. Shorter tokens are left whole: they move to the next line as a unit.
-- The template turns each U+200B into a break point inside an otherwise
-- unbreakable run; nothing extra ends up in copied text.
local function chunk_token(tok, target, minp)
  minp = minp or 4
  if #tok <= target or tok:find("\226\128\139") or tok:find("[\128-\255]") then return tok end
  local out, start = {}, 1
  while #tok - start + 1 > target do
    local hi = math.min(start + target - 1, #tok - minp)
    local lo = start + math.max(minp, math.floor(target / 2)) - 1
    local best, rank = nil, 99
    for i = hi, lo, -1 do
      local r = rank_at(tok, i)
      if r and r < rank then best, rank = i, r end
    end
    -- earlier in the piece: any break point when there is none in its second
    -- half, else only a much better one (a "." or "/" rather than inside a
    -- camelCase word: "crashLoopBackOff." + "maxContainerRestartPeriod")
    for i = lo - 1, start + minp - 1, -1 do
      local r = rank_at(tok, i)
      if r and ((not best and r < rank) or (best and rank >= 3 and r <= 2 and r < rank)) then best, rank = i, r end
    end
    if not best or best < start then best = math.max(hi, start) end
    table.insert(out, tok:sub(start, best))
    start = best + 1
  end
  table.insert(out, tok:sub(start))
  stats.softened = (stats.softened or 0) + 1
  return table.concat(out, ZWSP)
end

local function chunk_code(text, target)
  return (text:gsub("[^ ]+", function(tok) return chunk_token(tok, target) end))
end

-- Code blocks: break points in tokens longer than `minlen` (JSON, digests,
-- comma lists, long URLs), at every allowed point (the template uses them
-- only for a token longer than a whole row), and every `hard` characters
-- in long runs without one.
local function soften_token(tok, hard)
  if tok:find("[\128-\255]") then
    return (tok:gsub("([,;&|=/:%)%]}>])", "%1" .. ZWSP))
  end
  local out, run = {}, 0
  for i = 1, #tok do
    local ch = tok:sub(i, i)
    table.insert(out, ch)
    run = run + 1
    local r = rank_at(tok, i)
    if r and r <= 3 then
      table.insert(out, ZWSP); run = 0
    elseif run >= hard and i < #tok then
      table.insert(out, ZWSP); run = 0
    end
  end
  return table.concat(out)
end

local function soften(s, minlen, hard)
  -- Unicode line breaking never breaks before . , ; : ! ? / ) ] } even after a
  -- space (UAX #14, LB13), so "[.a, .b, .c]" cannot wrap: allow it on long lines.
  s = s:gsub("[^\n]+", function(line)
    if (utf8.len(line) or #line) > minlen then
      return (line:gsub(" ([%.,;:!%?/%)%]}])", " " .. ZWSP .. "%1"))
    end
    return nil
  end)
  return (s:gsub("%S+", function(tok)
    local n = utf8.len(tok) or #tok
    if n > minlen then
      stats.softened = (stats.softened or 0) + 1
      return soften_token(tok, hard)
    end
    return nil
  end))
end

-- Inline code in running text: tokens of up to INLINE_TARGET characters
-- never break (a line holds about 85 code characters); longer ones break
-- into pieces of at most that length. In table cells the target is the
-- width of the column (fix_table).
local INLINE_TARGET = 40

local function fix_code(c)
  -- a tab in inline code ("Seccomp_filters:<TAB>2") is one space
  local tabs = c.text:find("\t") ~= nil
  if tabs then c.text = c.text:gsub("\t+", " ") end
  local s = chunk_code(c.text, INLINE_TARGET)
  if s ~= c.text or tabs then
    c.text = s
    return c
  end
end

-- Number of lines that draw a box-drawing table (U+2500-U+257F) and are
-- wider than `cols` characters.
local function box_table_wide(text, cols)
  local n = 0
  for line in text:gmatch("[^\n]+") do
    if line:find("\226[\148\149]") and (utf8.len(line) or #line) > cols then n = n + 1 end
  end
  return n
end

-- A box-drawing table this wide (Trivy reports) cannot be printed readably
-- across the page: it is turned by 90 degrees onto a page of its own.
local TURN_COLUMNS = 140

local function fix_codeblock(cb)
  if cb.classes[1] ~= "mermaid" then
    local lang = cb.classes[1]
    -- the highlighters set Markdown placeholders (_..._) in italics and lose
    -- track of Ruby squiggly heredocs: print those blocks as plain text
    if lang == "markdown" or lang == "md"
       or (lang == "ruby" and cb.text:find("<<[~-]")) then
      cb.classes = pandoc.List({ "text" })
    end
    -- PowerShell: the grammar the template loads (template/syntaxes)
    if lang == "ps1" or lang == "pwsh" or lang == "ps" then
      cb.classes = pandoc.List({ "powershell" })
    end
    local s = soften(cb.text, 60, 40)
    cb.text = s
    cb.attributes["afterheading"] = nil
    -- (a few wide table rows in a short output stay in place, cut into
    -- aligned bands by the template)
    if box_table_wide(cb.text, TURN_COLUMNS) >= 4 and cb.attributes["toplevel"] == "1" then
      stats.turned_code = (stats.turned_code or 0) + 1
      cb.attributes["toplevel"] = nil
      stats.diagram_seq = (stats.diagram_seq or 0) + 1
      return { pandoc.RawBlock("typst", "#codeturn(id: " .. tstr(cfg.label .. "-" .. stats.diagram_seq) .. ")["),
               cb, pandoc.RawBlock("typst", "]") }
    end
    cb.attributes["toplevel"] = nil
    cb.attributes["afterheading"] = nil
    return cb
  end
  local hash = pandoc.utils.sha1(cb.text)
  local entry = mermaid_index[hash]
  if not entry then
    table.insert(stats.mermaid_missing, hash)
    return nil
  end
  stats.mermaid = stats.mermaid + 1
  -- floating and turned diagrams are only possible outside lists, boxes and quotes
  -- (a turned diagram right under its heading is not floated: the heading
  -- and the turned diagram fill one page together)
  local toplevel = cb.attributes["toplevel"] == "1"
  local turn = entry.turn and toplevel
  local top = toplevel and not (turn and cb.attributes["afterheading"] == "1")
  if turn then stats.turned = (stats.turned or 0) + 1 end
  stats.diagram_seq = (stats.diagram_seq or 0) + 1
  -- a long chain cut into strips (build.py): the cut positions in px
  local strips = ""
  if entry.strips then
    local xs = {}
    for _, x in ipairs(entry.strips) do table.insert(xs, string.format("%.1f", x)) end
    strips = ", strips: (" .. table.concat(xs, ", ") .. ")"
    stats.strips = (stats.strips or 0) + 1
  end
  return pandoc.RawBlock("typst", string.format('#diagram(%s, %d, %d, top: %s%s%s, id: %s)',
    tstr("/build/mermaid/" .. entry.file), math.floor(entry.w + 0.5), math.floor(entry.h + 0.5),
    top and "true" or "false", turn and ", turn: true" or "", strips, tstr(cfg.label .. "-" .. stats.diagram_seq)))
end

-- The header box of a module ("> **Level:** ...\n> **Lab environment:** ...")
-- is one paragraph with soft breaks; keep its lines apart as on the page.
local function header_box_breaks(blocks)
  for i, b in ipairs(blocks) do
    if b.t == "Header" and b.level > 1 then return end
    if b.t == "BlockQuote" then
      b.content = b.content:walk({
        Inlines = function(inls)
          for k = 1, #inls - 1 do
            if inls[k].t == "SoftBreak" and inls[k + 1].t == "Strong" then
              inls[k] = pandoc.LineBreak()
            end
          end
          return inls
        end,
      })
      blocks[i] = b
      return
    end
  end
end

----------------------------------------------------------------------------
-- convert mode: tables
----------------------------------------------------------------------------

-- Column widths from the content (the GFM separator row "|---|---|" says
-- nothing about it): every column gets at least the width of its longest
-- unbreakable piece, and the rest of the line is shared out by how much text
-- each column holds (the geometric mean of its longest and its average
-- line, so one long cell does not claim a mostly empty column). Widths are
-- in em of the table font. Code in a cell is then given break points only
-- where a token is wider than its column.
local EM_CODE, EM_SPACE = 0.535, 0.25  -- code: 0.88 em DejaVu Sans Mono (0.602 em per character)
local TABLE_EM = 51.6   -- text width / table font size
local CELL_PAD = 1.15   -- left + right cell inset, in em
local SHORT_CELL = 7    -- a body cell this wide (em) or less keeps its one line ("Weeks 11–12")
local CODE_ATOM = 24    -- code tokens up to this length are kept whole when the columns allow
local CODE_PIECE = 32   -- ... and pieces of longer tokens between break points, up to this length
local CODE_GLUE = 26    -- the template never breaks code of up to this length in a table (icode glue)
                        -- unless the filter put a break point into it (a column too narrow)

local function ulen(s) return utf8.len(s) or #s end

-- width of plain text in em of Libertinus Serif (capitals and digits are wider)
local function text_em(s)
  local w = 0
  for _, cp in utf8.codes(s) do
    if cp >= 65 and cp <= 90 then w = w + 0.66
    elseif cp >= 48 and cp <= 57 then w = w + 0.5
    elseif cp >= 97 and cp <= 122 then w = w + 0.45
    elseif cp == 32 then w = w + EM_SPACE
    elseif cp == 0x2014 then w = w + 0.9
    else w = w + 0.42 end
  end
  return w
end

local function measure_inlines(inls, acc)
  for _, el in ipairs(inls) do
    if el.t == "Str" then
      acc.line = acc.line + text_em(el.text) * acc.k
      -- plain text breaks after "/" and after "-" before a letter, never
      -- inside "30000-32767" or "release-20261123.1"
      local cur, prev = "", nil
      for _, cp in utf8.codes(el.text .. " ") do
        local ch = utf8.char(cp)
        if prev and (prev == "/" or prev == "-") and ch:match("%a") then
          acc.atom = math.max(acc.atom, text_em(cur) * acc.k)
          cur = ""
        end
        cur = cur .. ch
        prev = ch
      end
      acc.atom = math.max(acc.atom, text_em(cur) * acc.k)
    elseif el.t == "Code" then
      local text = el.text:gsub("\226\128\139", "")
      local trimmed = text:gsub("^ +", "")
      if ulen(trimmed) <= CODE_GLUE then
        acc.atom = math.max(acc.atom, ulen(text) * EM_CODE)
      else
        for tok in text:gmatch("[^ ]+") do
          -- the longest piece between good break points ("/", ",", ")", a
          -- "." between words): a column is made wide enough for it (up to
          -- CODE_PIECE), so a name is not cut inside a word
          local longest, run = 0, 0
          for i = 1, #tok do
            run = run + 1
            local r = rank_at(tok, i)
            if r and r <= 2 then longest = math.max(longest, run); run = 0 end
          end
          longest = math.max(longest, run)
          local piece = math.min(ulen(tok), math.max(CODE_ATOM, math.min(longest, CODE_PIECE)))
          acc.atom = math.max(acc.atom, piece * EM_CODE)
        end
      end
      acc.line = acc.line + ulen(text) * EM_CODE
    elseif el.t == "Space" or el.t == "SoftBreak" then
      acc.line = acc.line + EM_SPACE
    elseif el.t == "LineBreak" then
      acc.max = math.max(acc.max, acc.line)
      acc.lines = acc.lines + acc.line
      acc.n = acc.n + 1
      acc.line = 0
    elseif el.content and type(el.content) ~= "string" then
      local k = acc.k
      if el.t == "Strong" then acc.k = k * 1.08 end
      measure_inlines(el.content, acc)
      acc.k = k
    end
  end
end

local function measure_blocks(blocks, acc, indent)
  for _, b in ipairs(blocks) do
    if b.t == "Plain" or b.t == "Para" then
      acc.line = indent
      measure_inlines(b.content, acc)
      acc.max = math.max(acc.max, acc.line)
      acc.lines = acc.lines + acc.line
      acc.n = acc.n + 1
    elseif b.t == "BulletList" or b.t == "OrderedList" then
      for _, item in ipairs(b.content) do measure_blocks(item, acc, indent + 1.5) end
    elseif b.t == "CodeBlock" then
      for line in b.text:gmatch("[^\n]+") do
        acc.max = math.max(acc.max, indent + ulen(line) * EM_CODE * 0.85)
      end
    end
  end
end

local function cell_rows(t)
  local rows = {}
  for _, r in ipairs(t.head.rows) do table.insert(rows, { row = r, head = true }) end
  for _, body in ipairs(t.bodies) do
    for _, r in ipairs(body.head) do table.insert(rows, { row = r, head = true }) end
    for _, r in ipairs(body.body) do table.insert(rows, { row = r }) end
  end
  for _, r in ipairs(t.foot.rows) do table.insert(rows, { row = r }) end
  return rows
end

-- Rows that must stay on one page: a zero-width last column whose cells span
-- them (an unbreakable cell keeps the rows it spans together). A short table
-- is never split; a longer one keeps at least three rows under its header
-- on the first page and its last two rows together.
local function keep_rows(t, nbody, chars)
  if #t.bodies ~= 1 or #t.bodies[1].head > 0 then return false end
  local body = t.bodies[1].body
  for _, r in ipairs(body) do
    for _, c in ipairs(r.cells) do
      if (c.row_span or 1) > 1 then return false end
    end
  end
  local groups = {}
  local function rchars(i, j)
    local n = 0
    for k = math.max(1, i), math.min(nbody, j) do
      for _, c in ipairs(body[k].cells) do n = n + #stringify(c.contents) end
    end
    return n
  end
  if nbody <= 4 and chars < 800 then
    groups[1] = nbody
  else
    -- (tall rows: fewer are enough)
    local first = math.min(nbody, rchars(1, 2) < 500 and 2 or 1)
    if first > 1 then groups[1] = first end
    if rchars(nbody - 1, nbody) < 600 and nbody - 1 > first then groups[nbody - 1] = 2 end
  end
  t.colspecs:insert({ pandoc.AlignDefault, 0.0001 })
  for _, r in ipairs(t.head.rows) do r.cells:insert(pandoc.Cell({})) end
  for _, r in ipairs(t.foot.rows) do r.cells:insert(pandoc.Cell({})) end
  local covered = 0
  for i, r in ipairs(body) do
    if groups[i] then
      r.cells:insert(pandoc.Cell({}, pandoc.AlignDefault, groups[i], 1))
      covered = groups[i] - 1
    elseif covered > 0 then
      covered = covered - 1
    else
      r.cells:insert(pandoc.Cell({}))
    end
  end
  return true
end

-- How deep each table sits in lists, quotes and answer boxes (a nested
-- table is narrower than the text): tables are numbered first (attribute
-- "tid"), then the depth of each is looked up.
local table_seq, table_depth = 0, {}
local NEST_EM = 2.5  -- width taken by one level of nesting, in em of the table font

local function number_table(t)
  table_seq = table_seq + 1
  t.attr.attributes["tid"] = tostring(table_seq)
  return t
end

local function table_depths(blocks, depth)
  local ans = 0
  for _, b in ipairs(blocks) do
    if b.t == "RawBlock" and b.format == "typst" then
      if b.text:match("^#answer%(") then ans = ans + 1 elseif b.text == "]" and ans > 0 then ans = ans - 1 end
    elseif b.t == "Table" then
      table_depth[b.attr.attributes["tid"] or ""] = depth + ans
    elseif b.t == "BulletList" or b.t == "OrderedList" then
      for _, item in ipairs(b.content) do table_depths(item, depth + ans + 1) end
    elseif b.t == "BlockQuote" then
      table_depths(b.content, depth + ans + 1)
    elseif b.t == "Div" then
      table_depths(b.content, depth + ans)
    end
  end
end

local function fix_table(t)
  local ncol = #t.colspecs
  local TABLE_EM = TABLE_EM - NEST_EM * (table_depth[t.attr.attributes["tid"] or ""] or 0)
  t.attr.attributes["tid"] = nil
  local minw, maxw, sum, cnt = {}, {}, {}, {}
  for c = 1, ncol do minw[c], maxw[c], sum[c], cnt[c] = 1.5, 1.5, 0, 0 end
  local nbody, chars = 0, 0
  for _, r in ipairs(cell_rows(t)) do
    if not r.head then nbody = nbody + 1 end
    local c = 1
    for _, cell in ipairs(r.row.cells) do
      -- "1. Authentication" in a cell is text, not a one-item ordered list
      local bl = cell.contents
      if #bl == 1 and bl[1].t == "OrderedList" and #bl[1].content == 1 then
        local item = bl[1].content[1]
        if #item == 1 and (item[1].t == "Plain" or item[1].t == "Para") then
          local inls = pandoc.Inlines({ pandoc.Str(tostring(bl[1].start) .. "."), pandoc.Space() })
          inls:extend(item[1].content)
          cell.contents = pandoc.Blocks({ pandoc.Plain(inls) })
          stats.cell_lists = (stats.cell_lists or 0) + 1
        end
      end
      -- a cell that starts with "1." would start a numbered list in Typst
      local first = cell.contents[1]
      if first and (first.t == "Plain" or first.t == "Para") and first.content[1]
         and first.content[1].t == "Str" and first.content[1].text:match("^%d+%.$") then
        first.content[1] = pandoc.RawInline("typst", (first.content[1].text:gsub("%.$", "\\.")))
        -- "1. Authentication": the number stays with the word after it
        if first.content[2] and first.content[2].t == "Space" then first.content[2] = pandoc.Str("\u{00A0}") end
      end
      chars = chars + #stringify(cell.contents)
      local acc = { line = 0, max = 0, atom = 0, lines = 0, n = 0, k = r.head and 1.12 or 1 }
      measure_blocks(cell.contents, acc, 0)
      local span = cell.col_span or 1
      if span == 1 and c <= ncol then
        -- a short value ("195–260 h", "~2 h", "Strong, fast") is never wrapped
        if not r.head and acc.max <= SHORT_CELL then acc.atom = math.max(acc.atom, acc.max) end
        minw[c] = math.max(minw[c], acc.atom)
        maxw[c] = math.max(maxw[c], math.min(acc.max, 60))
        if acc.n > 0 then
          sum[c] = sum[c] + math.min(acc.lines / acc.n, 60)
          cnt[c] = cnt[c] + 1
        end
      end
      c = c + span
    end
  end
  local avail = TABLE_EM - ncol * CELL_PAD
  local smin, smax, spref = 0, 0, 0
  local pref = {}
  for c = 1, ncol do
    maxw[c] = math.max(maxw[c], minw[c])
    local mean = cnt[c] > 0 and sum[c] / cnt[c] or maxw[c]
    pref[c] = math.max(minw[c], math.sqrt(maxw[c] * math.max(mean, 0.1)))
    smin, smax = smin + minw[c], smax + maxw[c]
    spref = spref + (pref[c] - minw[c])
  end
  local w = {}
  for c = 1, ncol do
    if smax <= avail then
      w[c] = maxw[c] / smax * avail
    elseif smin >= avail then
      w[c] = minw[c] / smin * avail
    elseif spref > 0 then
      w[c] = minw[c] + (avail - smin) * (pref[c] - minw[c]) / spref
    else
      w[c] = minw[c] + (avail - smin) / ncol
    end
  end
  for c = 1, ncol do
    t.colspecs[c] = { t.colspecs[c][1], (w[c] + CELL_PAD) / TABLE_EM }
  end
  -- code: break points only in tokens wider than their column
  for _, r in ipairs(cell_rows(t)) do
    local c = 1
    for _, cell in ipairs(r.row.cells) do
      local span = cell.col_span or 1
      local width = 0
      for k = c, math.min(ncol, c + span - 1) do width = width + w[k] end
      local target = math.max(6, math.floor((width - 0.2) / EM_CODE))
      cell.contents = cell.contents:walk({ Code = function(code)
        local s2 = chunk_code(code.text, target)
        -- short code is never broken by the template (CODE_GLUE); where the
        -- column is narrower, a break point after its first space lets it wrap
        local trimmed = s2:gsub("^ +", "")
        if ulen(trimmed) <= CODE_GLUE and ulen(trimmed) > target and not s2:find(ZWSP) then
          s2 = s2:gsub("(%S) ", "%1 " .. ZWSP, 1)
        end
        if s2 ~= code.text then code.text = s2; return code end
      end })
      c = c + span
    end
  end
  stats.tables = (stats.tables or 0) + 1
  if keep_rows(t, nbody, chars) then stats.tables_rows_kept = (stats.tables_rows_kept or 0) + 1 end
  return t
end

----------------------------------------------------------------------------
-- convert mode: keeping things together across page breaks
----------------------------------------------------------------------------

local function raw_typst(b, pat)
  return b ~= nil and b.t == "RawBlock" and b.format == "typst" and b.text:match(pat) ~= nil
end

-- answer options written as a paragraph ("a) ... b) ...")
local function options_para(b)
  if not b or not (b.t == "Para" or b.t == "Plain") then return false end
  local f = b.content[1]
  return f ~= nil and f.t == "Str" and f.text:match("^%(?a%)$") ~= nil
end

-- a short command block followed directly by its output block
local OUTPUT_CLASSES = { text = true, console = true, output = true, plain = true, log = true, txt = true }
local function short_command_output(a, b)
  local la, lb = a.classes[1], b.classes[1]
  if la == nil or OUTPUT_CLASSES[la] or not (lb == nil or OUTPUT_CLASSES[lb]) then return false end
  local _, na = a.text:gsub("\n", "")
  local _, nb = b.text:gsub("\n", "")
  return na + nb <= 12
end

-- the trailing "Next: [...]" line of a module
local function next_line(b)
  return b ~= nil and (b.t == "Para" or b.t == "Plain") and stringify(b):match("^Next:") ~= nil
end

-- an answer box that may break across pages (a long solution): nothing is
-- made sticky to it, else the text before it moves to the next page with
-- the box's first lines and leaves a gap
local function long_answer(b)
  return raw_typst(b, "^#answer%(") and not raw_typst(b, "breakable: false")
end

-- A short paragraph that introduces what follows ("Expected output:",
-- "**Speed tricks.**", a question before its answer box or its code, a
-- cheat-sheet label "**Title** — [1.02](..)" before its code) stays on the
-- page of the first lines of that block.
local function introduces(b, nxt)
  if not nxt or not (b.t == "Para" or b.t == "Plain") then return false end
  local answer = raw_typst(nxt, "^#answer%(") and not long_answer(nxt)
  -- (not before a top-level diagram: the template places it by where the text
  -- before it ends, and a sticky paragraph would move along with it)
  local follows = nxt.t == "CodeBlock" or nxt.t == "Table" or nxt.t == "BulletList"
    or nxt.t == "OrderedList" or answer or raw_typst(nxt, "^#unbreak%[")
    or (nxt.t == "BlockQuote" and #stringify(nxt.content) < 1200)
    or raw_typst(nxt, "^#diagram%(.*top: false")
  if not follows then return false end
  local text = stringify(b.content)
  if #text > 700 then return false end
  local first, last = b.content[1], b.content[#b.content]
  local bold_only = #b.content == 1 and last.t == "Strong"
  local label = first and first.t == "Strong" and nxt.t == "CodeBlock" and #text <= 300
  return bold_only or answer or label or text:match("[:%.%?]%s*$") ~= nil
end

local function wrap(fn, b)
  return { pandoc.RawBlock("typst", "#" .. fn .. "["), b, pandoc.RawBlock("typst", "]") }
end

local function is_list(b) return b.t == "BulletList" or b.t == "OrderedList" end

-- the same kind of list with `items`, numbered from `start`
local function list_like(b, items, start)
  if b.t == "BulletList" then return pandoc.BulletList(items) end
  local la = b.listAttributes
  return pandoc.OrderedList(items, pandoc.ListAttributes(start, la.style, la.delimiter))
end

local function slice(t, i, j)
  local out = {}
  for k = i, j do table.insert(out, t[k]) end
  return out
end

-- [ ] / [x] task lists: the box is the marker (no bullet in front of it)
local function is_task_list(b)
  if b.t ~= "BulletList" then return false end
  for _, item in ipairs(b.content) do
    local first = item[1]
    local inl = first and (first.t == "Plain" or first.t == "Para") and first.content[1]
    if not (inl and inl.t == "Str" and (inl.text == "☐" or inl.text == "☒")) then return false end
  end
  return true
end

local function keep_list(b, nxt, out)
  local task = is_task_list(b)
  if task then
    -- the box becomes the list marker (template `tasklist`): wrapped lines
    -- then start under the text, not under the box
    local items2 = {}
    for _, item in ipairs(b.content) do
      local first = item[1]
      local inls = pandoc.Inlines({})
      for k, x in ipairs(first.content) do
        if not (k == 1 or (k == 2 and x.t == "Space")) then inls:insert(x) end
      end
      local blocks = pandoc.Blocks({ first.t == "Para" and pandoc.Para(inls) or pandoc.Plain(inls) })
      for k = 2, #item do blocks:insert(item[k]) end
      table.insert(items2, blocks)
    end
    b = pandoc.BulletList(items2)
  end
  local items = b.content
  local n = #items
  local start = b.t == "OrderedList" and b.listAttributes.start or 1
  local last_txt = stringify(items[n])
  local answer = raw_typst(nxt, "^#answer%(") and not long_answer(nxt)
  local block_follows = nxt ~= nil and (nxt.t == "CodeBlock" or nxt.t == "Table" or answer
    or raw_typst(nxt, "^#diagram%(.*top: false") or options_para(nxt) or next_line(nxt))
  -- the last item introduces the block after the list (a question before its
  -- code or answer box, "Install the tools:" before the commands)
  local intro = block_follows and #last_txt <= 900
    and (answer or n == 1 or last_txt:match("[:%?]%s*$") ~= nil or next_line(nxt))
  local total = #stringify(b)
  -- a short list (answer options, a short task list, two bullets) is never split
  local short = n >= 2 and n <= 6 and total < 600
  local tail = n >= 3 and #stringify(items[n - 1]) + #last_txt < 600
  -- items 1-8 and a kept tail 9-10: one number column for both parts
  local wide = b.t == "OrderedList" and start + n - 1 >= 10 and start <= 9 and (intro or tail) and not short
  if task then out:insert(pandoc.RawBlock("typst", "#tasklist[")) end
  if wide then out:insert(pandoc.RawBlock("typst", "#wideenum[")) end
  if short and raw_typst(nxt, "^#answer%(") then
    -- answer options: kept whole (with the question before them), the
    -- answer box may start on the next page
    out:extend(wrap("unbreaklist", b))
  elseif intro and n == 1 then
    out:extend(wrap("keep", b))
  elseif intro and short then
    out:insert(pandoc.RawBlock("typst", "#keep[#block(breakable: false)["))
    out:insert(b)
    out:insert(pandoc.RawBlock("typst", "]]"))
  elseif intro then
    local k = tail and 2 or 1
    out:insert(list_like(b, slice(items, 1, n - k), start))
    out:extend(wrap(k == 2 and "keeptail" or "keepitem", list_like(b, slice(items, n - k + 1, n), start + n - k)))
  elseif short then
    out:extend(wrap("unbreaklist", b))
  elseif tail then
    -- the last two items of a list never end up alone on a new page
    out:insert(list_like(b, slice(items, 1, n - 2), start))
    out:extend(wrap("listtail", list_like(b, slice(items, n - 1, n), start + n - 2)))
  else
    out:insert(b)
  end
  if wide then out:insert(pandoc.RawBlock("typst", "]")) end
  if task then out:insert(pandoc.RawBlock("typst", "]")) end
  if intro then stats.kept = (stats.kept or 0) + 1 end
end

local function keep_together(blocks)
  local out = pandoc.Blocks({})
  for i, b in ipairs(blocks) do
    local nxt = blocks[i + 1]
    -- a question stays with its options paragraph
    local stem = (b.t == "Para" or b.t == "Plain") and options_para(nxt) and #stringify(b) <= 500
    -- options under a numbered question ("6. Which ...?" then "a) ...") are
    -- indented like the question's text
    local indent = options_para(b) and i > 1 and blocks[i - 1].t == "OrderedList"
    -- the module's last lines ("Next: ..." and the closing "Lab check" note)
    -- do not end up alone on a page: the block before each sticks to it
    local before_end = next_line(nxt) or (next_line(b) and nxt ~= nil and nxt.t == "BlockQuote")
    if indent then
      local fn = introduces(b, nxt) and "#keep[" or "#["
      out:insert(pandoc.RawBlock("typst", fn .. "#pad(left: 1.75em)["))
      out:insert(b)
      out:insert(pandoc.RawBlock("typst", "]]"))
    elseif stem or introduces(b, nxt) or (before_end and (b.t == "Para" or b.t == "Plain")) then
      out:extend(wrap("keep", b))
      stats.kept = (stats.kept or 0) + 1
    elseif b.t == "CodeBlock" and nxt and nxt.t == "CodeBlock" and short_command_output(b, nxt) then
      out:extend(wrap("keep", b))  -- a short command stays with its output
    elseif b.t == "BlockQuote" and #stringify(b.content) < 1200 then
      out:extend(wrap("unbreak", b))  -- a short callout is never split
    elseif is_list(b) and #b.content >= 1 then
      keep_list(b, nxt, out)
    else
      out:insert(b)
    end
  end
  return out
end

-- Typographic quotes in prose: a straight " or ' becomes Typst's smart quote
-- (code keeps its straight quotes). Runs last, so the checks above see the
-- original text.
local function smart_quotes_str(el, before)
  if not el.text:find("[\"']") then return nil end
  local out = pandoc.Inlines({})
  local buf = ""
  local chars = {}
  for ch in el.text:gmatch(utf8.charpattern) do table.insert(chars, ch) end
  for k, ch in ipairs(chars) do
    local pv, nx = chars[k - 1] or before or "", chars[k + 1] or ""
    if ch == "'" and pv:match("^%d$") and nx:match("^%a$") then
      -- an apostrophe after a number ("24.04's", "Task 17's"): Typst's smart
      -- quote would print a prime there (raw: pandoc's writer turns a
      -- typographic apostrophe in a Str back into a straight one)
      if buf ~= "" then out:insert(pandoc.Str(buf)); buf = "" end
      out:insert(pandoc.RawInline("typst", "\u{2019}"))
    elseif ch == '"' or ch == "'" then
      if buf ~= "" then out:insert(pandoc.Str(buf)); buf = "" end
      out:insert(pandoc.RawInline("typst", ch))
    else
      buf = buf .. ch
    end
  end
  if buf ~= "" then out:insert(pandoc.Str(buf)) end
  return out
end

-- (on Inlines: a number and its "'s" can be separate Str elements)
local function smart_quotes(inls)
  local out = pandoc.Inlines({})
  local changed = false
  for k, el in ipairs(inls) do
    if el.t == "Str" then
      local prev = inls[k - 1]
      local before = (prev and prev.t == "Str") and prev.text:match("(%d)$") or nil
      local r = smart_quotes_str(el, before)
      if r then out:extend(r); changed = true else out:insert(el) end
    else
      out:insert(el)
    end
  end
  return changed and out or nil
end

-- Floating diagrams (a diagram that does not fit in the rest of the page
-- floats to the top of the next one) and turned code: the text after them
-- fills the page. Each floating diagram gets `follow` (see follow_height);
-- the template uses it so that, where little room is left, a diagram does
-- not pass the next heading or split the next block. Floats still waiting
-- at the end of the chapter are placed there (#place.flush()).
local function float_id(b)
  if b.t ~= "RawBlock" or b.format ~= "typst" then return nil end
  if b.text:match("^#diagram%(") and b.text:match("top: true") then
    return b.text:match('id: "([^"]+)"')
  end
  if b.text:match("^#codeturn%(") then return b.text:match('id: "([^"]+)"') end
  return nil
end

-- Estimated height (pt) of the plain paragraphs right after a floating
-- diagram, up to the next block of another kind or heading: the template
-- decides with it whether the text after the diagram can fill the rest of
-- the page (then the diagram floats to the next page) or a block or heading
-- would come first (then, with little room left, the diagram moves to the
-- next page as a block and everything after it follows it).
local PARA_LINE_PT, PARA_GAP_PT, PARA_CHARS = 13.6, 10.3, 92

local function follow_height(blocks, i)
  local h = 0
  local k = i
  while k <= #blocks do
    local b = blocks[k]
    if b.t ~= "Para" and b.t ~= "Plain" then break end
    local n = ulen(stringify(b))
    h = h + math.ceil(math.max(n, 1) / PARA_CHARS) * PARA_LINE_PT + PARA_GAP_PT
    k = k + 1
  end
  return h
end

local function float_barriers(blocks)
  local out = pandoc.Blocks({})
  local pending = false
  for i, b in ipairs(blocks) do
    if b.t == "RawBlock" and b.format == "typst" and b.text:match("^#diagram%(") and b.text:match("top: true") then
      local f = follow_height(blocks, i + 1)
      b = pandoc.RawBlock("typst", (b.text:gsub(", id: ", string.format(", follow: %.0f, id: ", f), 1)))
      pending = true
    elseif float_id(b) then
      pending = true
    end
    out:insert(b)
  end
  -- floats still waiting are placed before the chapter ends
  if pending then out:insert(pandoc.RawBlock("typst", "#place.flush()")) end
  return out
end

-- 00-welcome demonstrates a collapsible block; in print the boxes are open.
local function print_note(blocks)
  if cfg.id ~= "0.00" then return nil end
  local out, changed = pandoc.Blocks({}), false
  for _, b in ipairs(blocks) do
    out:insert(b)
    if b.t == "Para" and stringify(b):match("^On GitHub and most Markdown viewers, clicking") then
      out:insert(pandoc.Para({ pandoc.Emph(pandoc.Inlines(
        "In this printed edition every answer box is open: cover the box with a sheet of paper and commit to an answer before you read it.")) }))
      changed = true
    end
  end
  if changed then return out end
end

local function convert(doc)
  local raw = read_json(cfg.anchors_file) or {}
  anchors = {}
  for path, a in pairs(raw) do
    local idset = {}
    for _, id in ipairs(a.ids) do idset[id] = true end
    anchors[path] = { label = a.label, prefix = a.prefix, h1 = a.h1, idset = idset }
  end
  mermaid_index = read_json(cfg.mermaid_index) or {}

  for i, b in ipairs(doc.blocks) do
    if b.t == "CodeBlock" then
      b.attributes["toplevel"] = "1"
      -- a diagram right under a heading stays in place, kept with it: a
      -- floating one can land on the page before the heading
      if i > 1 and doc.blocks[i - 1].t == "Header" then b.attributes["afterheading"] = "1" end
      doc.blocks[i] = b
    end
  end
  header_box_breaks(doc.blocks)
  doc = doc:walk({ Inlines = fix_inlines })
  doc = doc:walk({ Link = fix_link, Header = fix_header, CodeBlock = fix_codeblock })
  doc = doc:walk({ Inlines = lab_paths })
  doc = doc:walk({ Blocks = group_blocks })
  doc.blocks = group_blocks(doc.blocks)
  doc = doc:walk({ Table = number_table })
  table_depths(doc.blocks, 0)
  doc = doc:walk({ Table = fix_table })
  doc = doc:walk({ Code = fix_code })
  doc = doc:walk({ Blocks = print_note })
  doc = doc:walk({ Blocks = keep_together })
  doc = doc:walk({ Inlines = smart_quotes })
  doc.blocks = float_barriers(doc.blocks)

  write_json(cfg.stats_out, stats)
  return doc
end

function Pandoc(doc)
  local m = doc.meta
  cfg.mode = meta_str(m, "mode") or "convert"
  cfg.id = meta_str(m, "chapter_id") or "x"
  cfg.src = meta_str(m, "chapter_src") or ""
  cfg.label = meta_str(m, "chapter_label") or ("ch" .. cfg.id)
  cfg.prefix = cfg.label .. "--"
  cfg.title_override = meta_str(m, "title_override")
  if cfg.title_override == "" then cfg.title_override = nil end
  cfg.subshift = tonumber(meta_str(m, "subshift") or "0") or 0
  cfg.anchors_file = meta_str(m, "anchors_file")
  cfg.mermaid_index = meta_str(m, "mermaid_index")
  cfg.collect_out = meta_str(m, "collect_out")
  cfg.stats_out = meta_str(m, "stats_out")
  if cfg.mode == "collect" then
    return collect(doc)
  end
  return convert(doc)
end
