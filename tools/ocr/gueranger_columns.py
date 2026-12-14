"""Dom Guéranger's *L'Année liturgique* (Oudin's editions, the Internet Archive's scans with their text
layer, `data/sources/lanneliturgiquNNgu.pdf`) as a stream of what it prints, in reading order: prose
set across the page (the commentary, the headings "COLLECTE.", "ÉPÎTRE.") and the texts printed in two
columns, French beside Latin (which side changes from page to page). A text in columns that runs on to
the next page is joined to its start, column by column, by language.

    python -P tools/ocr/gueranger_columns.py [--tess TSV_DIR] OUT.jsonl BOOK.pdf...

Each line of OUT: {"vol", "page", "kind": "prose", "text"} or {"vol", "page", "kind": "pair", "la",
"fr"}, the lines of a column as printed (hyphens and drop capitals left as they are). Needs PyMuPDF.
"""
import json
import os
import re
import sys

import pymupdf

LATIN = re.compile(r"\b(et|ut|qui|quae|quæ|quod|est|nobis|tuae|tuæ|tuam|tuis|Domine|Deus|sunt|ejus|cum|ad|per|nos|quaesumus|quæsumus|tibi|te|nostri|nostrum|in|sicut|sit|non|ab|ex|eum|meam|mea|meum|tua|tuum|super)\b", re.I)
FRENCH = re.compile(r"\b(et|le|la|les|que|de|des|du|en|par|notre|vous|votre|vos|nous|qui|pour|dans|sur|est|une|un|il|ils|au|aux|ce|cette|Seigneur|Dieu)\b", re.I)


def lang(text):
    la = len(LATIN.findall(text)) - len(re.findall(r"\b(et|qui|est|non|ce)\b", text, re.I))
    fr = len(FRENCH.findall(text)) - len(re.findall(r"\b(et|qui|est|non|ce)\b", text, re.I))
    return "la" if la > fr else "fr"


def tess_words(path):
    """Tesseract's words (`gueranger_ocr.py`), as PyMuPDF gives them: x0, y0, x1, y1, text, block,
    line, n."""
    out = []
    for r in open(path, encoding="utf-8").read().split("\n")[1:]:
        f = r.split("\t")
        # The gutter read as a rule ("|") would join the two columns' lines.
        if len(f) < 12 or f[0] != "5" or not f[11].strip() or re.fullmatch(r"[|¦!/\\\[\]]+", f[11]):
            continue
        x, y, w, h = (float(v) for v in f[6:10])
        out.append((x, y, x + w, y + h, f[11], int(f[2]) * 100 + int(f[3]), int(f[4]), int(f[5])))
    return out


def rows(page, words=None):
    """The page's printed lines, top to bottom: (y, side, text), side "W" for a line across the
    page, "L" or "R" for a line of one column."""
    if words is None:
        words = page.get_text("words")
    if not words:
        return []
    w, h = page.rect.width, page.rect.height
    # The OCR's own lines (a skewed scan's lines of the two columns cross each other's baselines).
    grouped = {}
    for x0, y0, x1, y1, t, block, line, _ in words:
        grouped.setdefault((block, line), []).append((x0, x1, t, y1))
    lines = []
    if len(words) / len(grouped) >= 3:
        for ws in grouped.values():
            ws.sort()
            y = sorted(wd[3] for wd in ws)[len(ws) // 2]
            lines.append((y, [wd[:3] for wd in ws]))
    else:
        # Some scans' OCR (volumes 1, 2, 6, 9) has a line or two of words for each of its lines:
        # lines by baseline instead.
        current, at = [], None
        for x0, y0, x1, y1, t, *_ in sorted(words, key=lambda wd: wd[3]):
            if at is None or y1 - at > 2.5:
                if current:
                    lines.append((at, sorted(current)))
                current, at = [], y1
            current.append((x0, x1, t))
        lines.append((at, sorted(current)))
    lines.sort(key=lambda l: l[0])
    # The gutter: the x of the middle fifth that most lines leave empty (a gap between words, or
    # the line all on one side of it).
    lo, hi = int(w * 0.4), int(w * 0.6)
    def empty(ws, x):
        return not any(x0 - 1.5 < x < x1 + 1.5 for x0, x1, _ in ws)
    votes = [(sum(empty(ws, x) for _, ws in lines), x) for x in range(lo, hi + 1)]
    best = max(votes)[0]
    xs = [x for n, x in votes if n == best]
    c = (xs[0] + xs[-1]) / 2
    # In columns if some lines lie wholly in the right one (prose leaves none there).
    two = sum(1 for _, ws in lines if ws[0][0] > c) + sum(
        1 for _, ws in lines if empty(ws, c) and ws[0][0] < c < ws[-1][1])
    out = []
    for y, ws in lines:
        if two < 3 or not empty(ws, c):
            out.append((y, "W", " ".join(t for *_, t in ws)))
            continue
        l = [t for x0, x1, t in ws if x1 < c]
        r = [t for x0, x1, t in ws if x0 > c]
        if l:
            out.append((y, "L", " ".join(l)))
        if r:
            out.append((y, "R", " ".join(r)))
    # The running head (the page number and a title) is the first line.
    if out and out[0][0] < h * 0.1:
        out = [o for o in out if o[0] >= h * 0.1]
    return out


def stream(vol, doc, tess=None):
    items = []
    for n in range(doc.page_count):
        words = None
        if tess:
            path = f"{tess}/v{vol:02d}/p{n + 1:04d}.tsv"
            words = tess_words(path) if os.path.exists(path) else []
        page_rows = rows(doc[n], words)
        i = 0
        while i < len(page_rows):
            y, side, text = page_rows[i]
            if side == "W":
                items.append({"vol": vol, "page": n + 1, "kind": "prose", "text": text})
                i += 1
                continue
            cols = {"L": [], "R": []}
            while i < len(page_rows) and page_rows[i][1] != "W":
                cols[page_rows[i][1]].append(page_rows[i][2])
                i += 1
            sides = {}
            for s in "LR":
                if cols[s]:
                    sides.setdefault(lang(" ".join(cols[s])), []).extend(cols[s])
            if len(sides) < 2 and (cols["L"] and cols["R"]):
                # Both columns read as one language: a list or prose set in two columns.
                sides = {"fr": cols["L"] + cols["R"]}
            # A text that runs on from the page before: the columns at the top of this page continue
            # the pair the page before ended with.
            prev = items[-1] if items else None
            if prev and prev["kind"] == "pair" and prev["page"] == n and not any(
                it["page"] == n + 1 for it in items
            ):
                prev["la"] += sides.get("la", [])
                prev["fr"] += sides.get("fr", [])
                prev["to"] = n + 1
            else:
                items.append({"vol": vol, "page": n + 1, "kind": "pair", "la": sides.get("la", []), "fr": sides.get("fr", [])})
    return items


def main():
    args = sys.argv[1:]
    tess = None
    if args[0] == "--tess":
        tess, args = args[1], args[2:]
    out = args[0]
    with open(out, "w", encoding="utf-8") as f:
        for path in args[1:]:
            vol = int(re.search(r"(\d+)gu\.pdf$", path)[1])
            for it in stream(vol, pymupdf.open(path), tess):
                f.write(json.dumps(it, ensure_ascii=False) + "\n")
            print(path, file=sys.stderr)


if __name__ == "__main__":
    main()
