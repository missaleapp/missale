"""The Spanish column of a bilingual missal printed Latin | Spanish side by side, from its PDF's text
layer (Gubianas's *El misal de los fieles*, 1917: Google Books' scan of the University of California's
copy, `data/sources/El_misal_de_los_fieles.pdf`), as the page folder `scan_match.py` reads (`pNNNN.txt`
and `report.jsonl`, as `scan_ocr.py` writes): each line's words cut at the gutter, the column with
more Spanish words kept, the running head with the page.

    python -P tools/ocr/pdf_spanish_column.py BOOK.pdf OUT_DIR

Needs PyMuPDF (`pip install pymupdf`).
"""
import json
import os
import re
import sys

import pymupdf

LATIN = re.compile(r"\b(et|in|ut|qui|quæ|quod|est|nobis|tuæ|tuam|Dómine|Deus|sunt|ejus|eius|cum|ad|per)\b")
SPANISH = re.compile(r"\b(y|el|la|los|las|que|de|del|en|por|nuestro|Señor|para|con|se|vuestra|vuestro)\b")


def columns(page):
    """The page's lines split at the gutter: (left, right) lists of (y, text)."""
    words = page.get_text("words")  # x0, y0, x1, y1, word, block, line, n
    if not words:
        return [], []
    w = page.rect.width
    # The gutter: the x with fewest words across it, in the middle third.
    best, gutter = None, w / 2
    for x in range(int(w * 0.35), int(w * 0.65)):
        n = sum(1 for wd in words if wd[0] < x < wd[2])
        if best is None or n < best:
            best, gutter = n, x
    margin = min(wd[0] for wd in words)
    rows = {}
    for x0, y0, x1, y1, word, *_ in words:
        rows.setdefault(round(y1 / 3), []).append((x0, x1, word))
    left, right = [], []
    for k, ws in sorted(rows.items()):
        ws.sort()
        l = [w for w in ws if (w[0] + w[1]) / 2 < gutter]
        r = [w for w in ws if (w[0] + w[1]) / 2 >= gutter]
        # A line across the gutter (a heading set in the middle): its halves no farther apart than
        # words are, and it starts in from the margin (a line of the Latin column starts at it);
        # kept whole, in both columns.
        if l and r and r[0][0] - l[-1][1] < 6 and ws[0][0] > margin + 8 and "|" not in (w for *_, w in ws):
            whole = " ".join(w for *_, w in ws)
            left.append((k, whole))
            right.append((k, whole))
            continue
        if l:
            left.append((k, " ".join(w for *_, w in l)))
        if r:
            right.append((k, " ".join(w for *_, w in r)))
    return left, right


def main():
    pdf, out = sys.argv[1:3]
    os.makedirs(out, exist_ok=True)
    doc = pymupdf.open(pdf)
    with open(os.path.join(out, "report.jsonl"), "w", encoding="utf-8") as rep:
        for n in range(doc.page_count):
            left, right = columns(doc[n])
            def score(side, pat):
                return sum(len(pat.findall(t)) for _, t in side)
            # The Spanish column: more Spanish words than Latin ones, and more than the other column.
            sides = [s for s in (left, right) if score(s, SPANISH) > score(s, LATIN)]
            spanish = max(sides, key=lambda s: score(s, SPANISH)) if sides else []
            text = "\n".join(t for _, t in spanish)
            open(os.path.join(out, f"p{n + 1:04d}.txt"), "w", encoding="utf-8").write(text + "\n")
            rep.write(json.dumps({"page": n + 1, "columns": False}) + "\n")
    print(f"{doc.page_count} pages -> {out}")


if __name__ == "__main__":
    main()
