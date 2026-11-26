"""The text layer of a two-column scanned Bible (the Internet Archive's PDF of Torres Amat's Bible,
Subirana, Barcelona, 2nd ed., c. 1894: `lasagradabiblia0000dfel`) in reading order, as plain text
that `tools/bin/torres_amat_to_usfm.dart` reads like a `_djvu.txt`: per page its running head, then
each band of the page (between lines that span both columns: a book's title) column by column; a
verse opens a paragraph, its number written "13" (the book prints "13."); the notes at a column's
foot (after a gap, set smaller) are left out, as is the scan's edge noise.

    python -P tools/ocr/pdf_columns.py BIBLE.pdf OUT.txt [FIRST-LAST]

Needs PyMuPDF (`pip install pymupdf`).
"""
import re
import statistics
import sys

import pymupdf

VERSE = re.compile(r"^\W{0,2}(\d{1,3})\s*\.\s*(?=\S)")
# The OCR reads the preposition "á" as "4" ("dijese 4 Balaam"): a lone 4 before a word.
A_AS_4 = re.compile(r"(?:(?<=\s)|^)4(?=\s+[a-zA-ZáéíóúñÁÉÍÓÚÑ¿¡])")


def lines_of(page):
    w, h = page.rect.width, page.rect.height
    out = []
    for b in page.get_text("dict")["blocks"]:
        for l in b.get("lines", []):
            x0, y0, x1, y1 = l["bbox"]
            t = "".join(s["text"] for s in l["spans"]).strip()
            # The scan's edges: a dark border read as letters.
            if not t or y0 < 25 or x0 < 5 or x1 > w - 5 or y1 > h - 5:
                continue
            out.append((x0, y0, x1, y1, t))
    return out


def merged(lines):
    """Pieces of one printed line (the OCR splits a line at a wide space) joined, left to right."""
    out = []
    for l in sorted(lines, key=lambda l: (l[1], l[0])):
        if out and abs(l[1] - out[-1][1]) < 3:
            p = out[-1]
            first, second = (p, l) if p[0] <= l[0] else (l, p)
            out[-1] = (min(p[0], l[0]), p[1], max(p[2], l[2]), max(p[3], l[3]), f"{first[4]} {second[4]}")
        else:
            out.append(l)
    return out


def column_body(lines):
    """The column's lines down to the notes: after a gap of nearly two lines, set closer together
    (a smaller type), not opening with a verse's number."""
    lines = merged(lines)
    if len(lines) < 3:
        return lines
    gaps = [b[1] - a[1] for a, b in zip(lines, lines[1:])]
    pitch = statistics.median(gaps) or 10
    for i, g in enumerate(gaps):
        if g < 1.8 * pitch or VERSE.match(lines[i + 1][4]):
            continue
        rest = lines[i + 1:]
        rest_gaps = [b[1] - a[1] for a, b in zip(rest, rest[1:])]
        if not rest_gaps or statistics.median(rest_gaps) < pitch * 0.95:
            return lines[:i + 1]
    return lines


def page_text(page):
    lines = lines_of(page)
    if not lines:
        return ""
    left = min(l[0] for l in lines)
    right = max(l[2] for l in lines)
    mid = (left + right) / 2
    head, wide, cols = [], [], ([], [])
    top = min(l[1] for l in lines)
    for l in lines:
        x0, y0, x1, y1, t = l
        if y0 - top < 6 and (re.search(r"\d", t) or t.isupper()):
            head.append(l)
        elif x0 < mid - 40 and x1 > mid + 40:
            wide.append(l)
        else:
            cols[0 if (x0 + x1) / 2 < mid else 1].append(l)
    out = [" ".join(l[4] for l in sorted(head, key=lambda l: l[0]))] if head else []
    bodies = [column_body(c) for c in cols]
    cuts = sorted(l[1] for l in wide)
    bands = [-1] + cuts + [1e9]
    for lo, hi in zip(bands, bands[1:]):
        for l in wide:
            if l[1] == lo:
                out += ["", l[4], ""]
        for col in bodies:
            for x0, y0, x1, y1, t in col:
                if lo < y0 < hi:
                    t = A_AS_4.sub("á", t)
                    m = VERSE.match(t)
                    if m:
                        out += ["", f"{m.group(1)} {t[m.end():]}"]
                    else:
                        out.append(t)
            out.append("")
    return "\n".join(out)


def main():
    pdf, out = sys.argv[1], sys.argv[2]
    doc = pymupdf.open(pdf)
    first, last = 1, doc.page_count
    if len(sys.argv) > 3:
        first, last = map(int, sys.argv[3].split("-"))
    with open(out, "w", encoding="utf-8") as f:
        for n in range(first - 1, last):
            f.write(page_text(doc[n]) + "\n\n\n")
    print(f"pages {first}-{last} -> {out}")


if __name__ == "__main__":
    main()
