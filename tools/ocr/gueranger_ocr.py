"""Each page of Guéranger's *L'Année liturgique* read again by Tesseract (French and Latin, tessdata_best
in `.cache/tessdata`), at 500 dpi: the Internet Archive's own OCR scrambles the lines beside a drop
capital and misreads many words; `gueranger_columns.py --tess` uses these words, and keeps the text
layer's reading of a word where only it is a known word.

    python -P tools/ocr/gueranger_ocr.py OUT_DIR BOOK.pdf...

Writes OUT_DIR/vNN/pNNNN.tsv (Tesseract's TSV, coordinates in PDF points); resumable.
"""
import concurrent.futures
import os
import re
import subprocess
import sys
import tempfile

import pymupdf

TESSERACT = r"C:\Program Files\Tesseract-OCR\tesseract.exe"
DPI = 500


def read(args):
    path, n, out = args
    if os.path.exists(out):
        return
    doc = pymupdf.open(path)
    with tempfile.TemporaryDirectory() as tmp:
        png = os.path.join(tmp, "p.png")
        doc[n].get_pixmap(dpi=DPI).save(png)
        env = dict(os.environ, OMP_THREAD_LIMIT="1")
        subprocess.run([TESSERACT, png, os.path.join(tmp, "p"), "--tessdata-dir", ".cache/tessdata",
                        "-l", "fra+lat", "--psm", "3", "tsv"], env=env, capture_output=True, check=True)
        rows = open(os.path.join(tmp, "p.tsv"), encoding="utf-8").read().split("\n")
    scale = 72 / DPI
    lines = [rows[0]]
    for r in rows[1:]:
        f = r.split("\t")
        if len(f) < 12:
            continue
        for k in (6, 7, 8, 9):
            f[k] = f"{int(f[k]) * scale:.1f}"
        lines.append("\t".join(f))
    open(out + ".tmp", "w", encoding="utf-8").write("\n".join(lines))
    os.replace(out + ".tmp", out)


def main():
    out_dir = sys.argv[1]
    jobs = []
    for path in sys.argv[2:]:
        vol = int(re.search(r"(\d+)gu\.pdf$", path)[1])
        d = os.path.join(out_dir, f"v{vol:02d}")
        os.makedirs(d, exist_ok=True)
        for n in range(pymupdf.open(path).page_count):
            jobs.append((path, n, os.path.join(d, f"p{n + 1:04d}.tsv")))
    with concurrent.futures.ProcessPoolExecutor(max_workers=16) as ex:
        for i, _ in enumerate(ex.map(read, jobs, chunksize=4)):
            if i % 200 == 0:
                print(i, len(jobs), flush=True)


if __name__ == "__main__":
    main()
