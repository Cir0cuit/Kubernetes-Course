#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Render a range of PDF pages to PNG files, for looking at the book page by page.

    python ebook/tools/render_pages.py PDF FIRST [LAST] OUTDIR [--scale 1.4]

Pages are numbered from 1 as in a PDF viewer (in the book this is also the
printed page number). LAST defaults to FIRST and is clamped to the last page.
Each page is written to OUTDIR/p<0000>.png; the paths are printed one per
line. --scale 1.4 gives about 100 ppi (833 x 1178 px for an A4 page), enough
to read body text and code; use 2 or more to inspect small diagram text.

Needs pypdfium2 (pip install pypdfium2), which bundles PDFium: no browser,
no system libraries, one thread.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter,
                                 usage="%(prog)s PDF FIRST [LAST] OUTDIR [--scale S]")
    ap.add_argument("pdf", type=Path)
    ap.add_argument("pages", nargs="+", metavar="FIRST [LAST] OUTDIR",
                    help="first page, optional last page, output directory")
    ap.add_argument("--scale", type=float, default=1.4, help="1.0 = 72 ppi (default 1.4)")
    args = ap.parse_args()
    if len(args.pages) not in (2, 3):
        ap.error("expected FIRST [LAST] OUTDIR")
    try:
        first = int(args.pages[0])
        last = int(args.pages[1]) if len(args.pages) == 3 else first
    except ValueError:
        ap.error("FIRST and LAST must be page numbers")
    outdir = Path(args.pages[-1])

    try:
        import pypdfium2 as pdfium
    except ImportError:
        sys.exit("error: pypdfium2 is not installed (pip install pypdfium2)")

    pdf = pdfium.PdfDocument(str(args.pdf))
    try:
        total = len(pdf)
        if first < 1 or first > total:
            sys.exit(f"error: page {first} is outside 1-{total}")
        last = min(max(last, first), total)
        outdir.mkdir(parents=True, exist_ok=True)
        for n in range(first, last + 1):
            page = pdf[n - 1]
            bitmap = page.render(scale=args.scale)
            path = outdir / f"p{n:04d}.png"
            bitmap.to_pil().save(path)
            bitmap.close()
            page.close()
            print(path, flush=True)
    finally:
        pdf.close()


if __name__ == "__main__":
    main()
