"""A second reading of a bilingual missal's pages (Gubianas's *El misal de los fieles*) by Tesseract,
into the `pairs.jsonl` of `pdf_spanish_column.py`: the page's structure (its lines and their heights,
the headings, the lines across both columns) stays the text layer's; each line of a column takes
Tesseract's reading of the same line where that reading holds more known words (Google's OCR lost
drop capitals' words, "Mis ojos" read "Ojos", and misread some lines). Each column is read on its
own, 300 dpi, the Latin with Tesseract's `lat` model, the Spanish with `spa` (tessdata_best in
.cache/tessdata). Pages already read are kept in OUT_DIR/ocr.jsonl (resumable).

    python -P tools/ocr/pairs_ocr.py BOOK.pdf PAIRS.jsonl OUT_PAIRS.jsonl OUT_DIR PAGES
      (PAGES: "12,13,40-45")

Needs PyMuPDF and Tesseract 5 (C:\\Program Files\\Tesseract-OCR).
"""
import json
import os
import re
import subprocess
import sys
import tempfile

import pymupdf

sys.path.insert(0, os.path.dirname(__file__))
import pulido_match as pm  # noqa: E402

TESSERACT = r"C:\Program Files\Tesseract-OCR\tesseract.exe"
TESSDATA = os.path.abspath(".cache/tessdata")
DPI = 300


def gutter(page):
    words = page.get_text("words")
    w = page.rect.width
    best, x_best = None, w / 2
    for x in range(int(w * 0.35), int(w * 0.65)):
        n = sum(1 for wd in words if wd[0] < x < wd[2])
        if best is None or n < best:
            best, x_best = n, x
    return x_best


def read_column(page, clip, lang, work):
    """Tesseract's lines of the column [clip]: (bottom in points, text)."""
    zoom = DPI / 72
    pix = page.get_pixmap(matrix=pymupdf.Matrix(zoom, zoom), clip=clip, colorspace=pymupdf.csGRAY)
    path = os.path.join(work, "col.png")
    pix.save(path)
    r = subprocess.run([TESSERACT, path, "stdout", "--tessdata-dir", TESSDATA, "-l", lang, "--psm", "4", "tsv"],
                       capture_output=True, text=True, encoding="utf-8")
    lines = {}
    for row in r.stdout.splitlines()[1:]:
        f = row.split("\t")
        if len(f) < 12 or f[0] != "5" or not f[11].strip():
            continue
        key = (f[2], f[3], f[4])
        top, height = int(f[7]), int(f[9])
        lines.setdefault(key, []).append((int(f[6]), top + height, f[11]))
    out = []
    for ws in lines.values():
        ws.sort()
        bottom = sorted(b for _, b, _ in ws)[len(ws) // 2]
        out.append((clip.y0 + bottom / zoom, " ".join(t for *_, t in ws)))
    return sorted(out)


LATIN_WORDS = None


def known(text, vocab):
    ws = [pm.plain(w) for w in re.findall(r"[^\W\d_]+", text)]
    ws = [w for w in ws if len(w) > 1]
    return sum(w in vocab for w in ws) / max(len(ws), 1), len(ws)


def latin_vocab():
    words = set()
    for line in open(pm.LATIN, encoding="utf-8"):
        words.update(pm.plain(w).replace("j", "i") for w in re.findall(r"[^\W\d_]+", line))
    words.update(pm.plain(w) for w in re.findall(r"[^\W\d_]+", open(pm.LATIN, encoding="utf-8").read()))
    return words


def main():
    pdf, pairs_in, pairs_out, work_dir, pages_arg = sys.argv[1:6]
    pages = set()
    for part in pages_arg.split(","):
        a, _, b = part.partition("-")
        pages.update(range(int(a), int(b or a) + 1))
    os.makedirs(work_dir, exist_ok=True)
    done_path = os.path.join(work_dir, "ocr.jsonl")
    done = {}
    if os.path.exists(done_path):
        for line in open(done_path, encoding="utf-8"):
            r = json.loads(line)
            done[r["page"]] = r
    doc = pymupdf.open(pdf)
    with open(done_path, "a", encoding="utf-8") as log, tempfile.TemporaryDirectory() as work:
        for n in sorted(pages - set(done)):
            page = doc[n - 1]
            g = gutter(page)
            r = page.rect
            left = read_column(page, pymupdf.Rect(0, 0, g - 1, r.height), "lat", work)
            right = read_column(page, pymupdf.Rect(g + 1, 0, r.width, r.height), "spa", work)
            done[n] = {"page": n, "left": left, "right": right}
            log.write(json.dumps(done[n], ensure_ascii=False) + "\n")
            log.flush()
            print(n, flush=True)
    spanish, latin = pm.vocabulary(), latin_vocab()
    replaced = kept = 0
    with open(pairs_out, "w", encoding="utf-8") as out:
        for line in open(pairs_in, encoding="utf-8"):
            r = json.loads(line)
            ocr = done.get(r["page"])
            if ocr:
                whole = {t for _, t in r["la"]} & {t for _, t in r["es"]}
                # which side the text layer took as Latin: the column read with `lat` is the left one
                for side, col, vocab in (("la", "left", latin), ("es", "right", spanish)):
                    new = []
                    for row, text in r[side]:
                        if text in whole:
                            new.append([row, text])
                            continue
                        near = [(abs(y - row * 3), t) for y, t in ocr[col] if abs(y - row * 3) <= 4.5]
                        if near:
                            t = min(near)[1]
                            (a, na), (b, nb) = known(t, vocab), known(text, vocab)
                            if a > b or (a == b and na > nb):
                                new.append([row, t])
                                replaced += 1
                                continue
                        kept += 1
                        new.append([row, text])
                    r[side] = new
            out.write(json.dumps(r, ensure_ascii=False) + "\n")
    print(f"{len(done)} pages read; {replaced} lines taken from Tesseract, {kept} kept")


if __name__ == "__main__":
    main()
