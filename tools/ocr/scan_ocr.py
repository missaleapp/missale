"""OCR of a scanned book whose pages show their reverse side through (show-through), as the
Pulido y Espinosa Misal Romano (1851; data/sources/espinosa.pdf, a pocket edition of the 1870s).

For each page: the scan, enlarged 3x; its paper flattened; its pixels sorted into three brightness
classes (ink, show-through, paper; the bounds found per page, so it follows how strong the
show-through is) and only the ink kept, specks smaller than a letter removed; where the reverse side
(the next or the previous page, mirrored and aligned) fits, its ink cleared from the show-through
class. Each cleaned version is read by Tesseract (spa), and for every line the reading with the
most known Spanish words is kept. Needs Tesseract 5 and its spa model in .cache/tessdata (with
the configs folder), opencv-python, numpy, scikit-image. Run from the repository root:

    python tools/ocr/scan_ocr.py data/sources/espinosa.pdf .cache/espinosa .cache/espinosa/vocab.txt 1-270
    python tools/ocr/scan_ocr.py data/sources/eucologio.pdf .cache/eucologio .cache/espinosa/vocab.txt 1-300 --scale=2

Two columns, where a gutter runs down the middle of at least three bands of the page, are read each
on its own (Latin allowed beside Spanish).

Pages already done are skipped (--redo to do them again; --images keeps the cleaned images). Each
page writes pNNNN.txt (lines chosen) and pNNNN-page.txt (the best whole page), and a line in
report.jsonl (time, show-through, the known-word share of each).
"""
import json
import os
import re
import subprocess
import sys
import tempfile
import unicodedata

import cv2
import numpy as np
from skimage.filters import threshold_sauvola

TESSERACT = r"C:\Program Files\Tesseract-OCR\tesseract.exe"
SCALE = 3


def page_image(pdf, page, work):
    """The page's scan, as RGB, enlarged SCALE times: of the page's images, the largest one taller
    than wide. A watermark a library lays over the scan as an image of its own (the University of
    Cádiz's logo on the Eucologio) is never read: the scan beneath it is taken alone."""
    listing = subprocess.run(["pdfimages", "-list", "-f", str(page), "-l", str(page), pdf],
                             capture_output=True, text=True).stdout.splitlines()[2:]
    best, index = 0, 0
    for row in listing:
        f = row.split()
        if len(f) > 4 and f[2] == "image" and int(f[4]) > int(f[3]) and int(f[3]) * int(f[4]) > best:
            best, index = int(f[3]) * int(f[4]), int(f[1])
    prefix = os.path.join(work, f"raw{page}")
    subprocess.run(["pdfimages", "-png", "-f", str(page), "-l", str(page), pdf, prefix], check=True)
    files = sorted(f for f in os.listdir(work) if f.startswith(f"raw{page}-"))
    img = cv2.imread(os.path.join(work, files[index]))
    for f in files:
        os.remove(os.path.join(work, f))
    return cv2.resize(img, None, fx=SCALE, fy=SCALE, interpolation=cv2.INTER_CUBIC)


def gutter(flat, bands=8):
    """The line between two columns, as (x at the top of the page, x at its bottom), if at least
    three horizontal bands of the text have a gutter or a rule in the middle fifth of the page in
    line with each other (a scan's skew slants it); else None."""
    ink = (flat < 128).astype(np.uint8)
    h, w = ink.shape
    rows = np.where(ink.sum(axis=1) > w * 0.02)[0]
    if len(rows) == 0:
        return None
    top, bottom = rows[0], rows[-1]
    xs = []
    for i in range(bands):
        a, b = top + (bottom - top) * i // bands, top + (bottom - top) * (i + 1) // bands
        band = ink[a:b]
        if band.sum() < w * 2:
            continue
        col = cv2.blur(band.astype(np.float32), (9, 1)).mean(axis=0)
        lo = w * 2 // 5
        best = run = start = 0
        for j, v in enumerate(col[lo: w * 3 // 5] <= 0.003):
            run = run + 1 if v else 0
            if run > best:
                best, start = run, j - run + 1
        if best >= w * 0.012:
            xs.append(((a + b) / 2, lo + start + best // 2))
            continue
        # Or a rule printed between the columns: a thin line dark down most of the band, with
        # little ink just beside it (the Eucologio's hymns and sequences, Spanish beside Latin).
        raw = band.mean(axis=0)
        mid = raw[lo: w * 3 // 5]
        j = int(np.argmax(mid))
        x = lo + j
        side = max(3, int(w * 0.006))
        near = np.concatenate([raw[max(0, x - 4 * side): x - side], raw[x + side + 1: x + 4 * side]])
        if mid[j] > 0.45 and len(near) and near.mean() < 0.25:
            xs.append(((a + b) / 2, x))
    # The largest group of bands in line (a stray find elsewhere left out), a line fitted through them.
    group = max(([q for q in xs if abs(q[1] - c[1]) <= w * 0.03] for c in xs), key=len, default=[])
    if len(group) < 3:
        return None
    ys, gx = np.array([q[0] for q in group]), np.array([q[1] for q in group], dtype=float)
    slope, icept = np.polyfit(ys, gx, 1) if np.ptp(ys) > 0 else (0.0, gx.mean())
    if abs(slope) > 0.05:
        return None
    return float(icept), float(icept + slope * h)


def split_columns(img, line):
    """The two columns of [img], each with the other's side painted white along the slanted line."""
    h, w = img.shape[:2]
    x = np.linspace(line[0], line[1], h)[:, None]
    cols = np.arange(w)[None, :]
    left, right = img.copy(), img.copy()
    left[cols >= x] = 255
    right[cols < x] = 255
    lo, hi = int(min(line)), int(max(line)) + 1
    return left[:, :hi], right[:, lo:]


def flatten(img):
    """Grey, divided by its blurred background: white paper, ink at its own darkness."""
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY).astype(np.float32)
    small = cv2.resize(gray, None, fx=0.25, fy=0.25)
    bg = cv2.dilate(small, np.ones((15, 15), np.uint8))  # the paper, without the ink
    bg = cv2.medianBlur(bg.astype(np.uint8), 31).astype(np.float32)
    bg = cv2.resize(bg, (gray.shape[1], gray.shape[0]))
    return np.clip(gray / np.maximum(bg, 1) * 255, 0, 255).astype(np.uint8)


def show_through(flat):
    """How much of the page is mid-grey (neither ink nor paper): the show-through's share."""
    ink = np.mean(flat < 90)
    mid = np.mean((flat >= 90) & (flat < 200))
    return mid / max(ink + mid, 1e-6)


def align_reverse(front, back):
    """The back page mirrored and aligned to the front (affine, by ECC); and how well it fits."""
    mirrored = cv2.flip(back, 1)
    f = cv2.resize(255 - front, None, fx=0.25, fy=0.25).astype(np.float32)
    b = cv2.resize(255 - mirrored, None, fx=0.25, fy=0.25).astype(np.float32)
    if f.shape != b.shape:
        b = cv2.resize(b, (f.shape[1], f.shape[0]))
    warp = np.eye(2, 3, dtype=np.float32)
    try:
        cc, warp = cv2.findTransformECC(
            f, b, warp, cv2.MOTION_AFFINE,
            (cv2.TERM_CRITERIA_EPS | cv2.TERM_CRITERIA_COUNT, 100, 1e-5), None, 5)
    except cv2.error:
        return None, 0.0
    warp[:, 2] *= 4
    h, w = front.shape
    mirrored = cv2.resize(mirrored, (w, h))
    aligned = cv2.warpAffine(mirrored, warp, (w, h), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP,
                             borderValue=255)
    return aligned, cc


def subtract_reverse(front, aligned):
    """White where the reverse side has ink and the front is lighter than its own ink."""
    out = front.copy()
    back_ink = cv2.dilate((aligned < 150).astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
    out[back_ink & (front > 70)] = 255
    return out


def sauvola(gray, k):
    t = threshold_sauvola(gray, window_size=25 * SCALE + (1 - (25 * SCALE) % 2), k=k)
    return ((gray > t) * 255).astype(np.uint8)


def three_classes(flat):
    """The page's two thresholds between ink, show-through and paper (multi-Otsu, per page)."""
    from skimage.filters import threshold_multiotsu
    sample = flat[::2, ::2]
    t1, t2 = threshold_multiotsu(sample[sample < 250], classes=3)
    return float(t1), float(t2)


def ink_only(flat, t1, t2, lean):
    """Black where the pixel is ink: darker than a threshold [lean] of the way from the ink/show-through
    boundary to the show-through/paper one (0 keeps only the darkest class)."""
    t = t1 + (t2 - t1) * lean
    smooth = cv2.GaussianBlur(flat, (3, 3), 0)
    return np.where(smooth <= t, 0, 255).astype(np.uint8)


def despeckle(binary):
    """Without the blobs much smaller than a letter (show-through's specks): black components whose
    area is under a tenth of the page's typical letter's."""
    ink = (binary == 0).astype(np.uint8)
    n, labels, stats, _ = cv2.connectedComponentsWithStats(ink, connectivity=8)
    areas = stats[1:, cv2.CC_STAT_AREA]
    if len(areas) == 0:
        return binary
    typical = np.median(areas[areas > 20]) if np.any(areas > 20) else 20
    keep = np.zeros(n, bool)
    keep[1:] = areas >= max(12, typical * 0.12)
    out = np.full_like(binary, 255)
    out[keep[labels]] = 0
    return out


def drop_noise_lines(text, vocab):
    """Without the lines that are mostly not words (specks read as letters)."""
    out = []
    for line in text.splitlines():
        words = [norm_word(w) for w in re.findall(r"[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]{2,}", line)]
        if words and sum(w in vocab for w in words) / len(words) < 0.25 and len(line.strip()) > 0:
            continue
        out.append(line)
    return chr(10).join(out)


def ink_minus_reverse(flat, aligned, t1, t2):
    """Ink by the classes, and show-through-class pixels cleared where the reverse page has ink."""
    out = ink_only(flat, t1, t2, 0.35)
    back_ink = cv2.dilate((aligned < 140).astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    out[back_ink & (flat > t1)] = 255
    return out


def norm_word(w):
    w = unicodedata.normalize("NFD", w.lower())
    return "".join(c for c in w if unicodedata.category(c) != "Mn")


def ocr_lines(img, work, name, lang="spa"):
    """Tesseract's lines of [img]: (top, bottom, text, mean confidence), top to bottom."""
    path = os.path.join(work, f"{name}.png")
    cv2.imwrite(path, img)
    env = dict(os.environ, TESSDATA_PREFIX=os.path.abspath(".cache/tessdata"))
    r = subprocess.run([TESSERACT, path, "stdout", "-l", lang, "--psm", "6", "tsv"],
                       capture_output=True, text=True, encoding="utf-8", env=env)
    lines = {}
    for row in r.stdout.splitlines()[1:]:
        f = row.split("\t")
        if len(f) < 12 or f[0] != "5" or not f[11].strip():
            continue
        key = (f[2], f[3], f[4])
        top, h, conf = int(f[7]), int(f[9]), float(f[10])
        l = lines.setdefault(key, [10**9, 0, [], []])
        l[0] = min(l[0], top)
        l[1] = max(l[1], top + h)
        l[2].append(f[11])
        l[3].append(conf)
    out = [(t, b, " ".join(ws), sum(cs) / len(cs)) for t, b, ws, cs in lines.values()]
    return sorted(out)


def known_share(text, vocab):
    words = [norm_word(w) for w in re.findall(r"[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]{2,}", text)]
    if not words:
        return 0.0, 0
    return sum(w in vocab for w in words) / len(words), len(words)


def line_score(text, conf, vocab):
    share, n = known_share(text, vocab)
    return (share, n, conf)


def combine_lines(by_version, vocab):
    """One text from several readings of a page: lines grouped by their place on the page (half
    their height overlapping), the reading with the most known words kept for each place."""
    all_lines = [(t, b, text, conf, v) for v, ls in by_version.items() for t, b, text, conf in ls]
    all_lines.sort(key=lambda l: (l[0] + l[1]) / 2)
    groups = []
    for l in all_lines:
        # A line joins the group whose first line it overlaps by half the smaller height, and only
        # if that group has no line from the same version yet: the bounds never grow, so a group
        # never swallows the next line.
        home = None
        for g in reversed(groups[-3:]):
            t, b = g["top"], g["bottom"]
            overlap = min(b, l[1]) - max(t, l[0])
            if overlap >= 0.5 * min(b - t, l[1] - l[0]) and l[4] not in {x[4] for x in g["lines"]}:
                home = g
                break
        if home:
            home["lines"].append(l)
        else:
            groups.append({"top": l[0], "bottom": l[1], "lines": [l]})
    groups.sort(key=lambda g: g["top"])
    out, chosen = [], {}
    for g in groups:
        best = max(g["lines"], key=lambda l: line_score(l[2], l[3], vocab))
        out.append(best[2])
        chosen[best[4]] = chosen.get(best[4], 0) + 1
    return "\n".join(out), chosen


def parse_pages(args):
    pages = []
    for a in args:
        if "-" in a:
            lo, hi = map(int, a.split("-"))
            pages.extend(range(lo, hi + 1))
        else:
            pages.append(int(a))
    return pages


def main():
    import time
    args = sys.argv[1:]
    keep_images = "--images" in args
    redo = "--redo" in args
    global SCALE
    for a in args:
        if a.startswith("--scale="):
            SCALE = int(a.split("=")[1])
    args = [a for a in args if not a.startswith("--")]
    pdf, out_dir, vocab_file, *pages = args
    vocab = {norm_word(l.strip()) for l in open(vocab_file, encoding="utf-8") if l.strip()}
    os.makedirs(out_dir, exist_ok=True)
    log = open(os.path.join(out_dir, "report.jsonl"), "a", encoding="utf-8")
    with tempfile.TemporaryDirectory() as work:
        for p in parse_pages(pages):
            if not redo and os.path.exists(os.path.join(out_dir, f"p{p:04d}.txt")):
                continue
            start = time.time()
            img = page_image(pdf, p, work)
            flat = flatten(img)
            best = (None, 0.0, None)
            for q in (p + 1, p - 1):
                if q < 1:
                    continue
                try:
                    back = flatten(page_image(pdf, q, work))
                except Exception:
                    continue
                aligned, cc = align_reverse(flat, back)
                if aligned is not None and cc > best[1]:
                    best = (aligned, cc, q)
            t1, t2 = three_classes(flat)
            st = float(np.mean((flat > t1) & (flat <= t2)) / max(np.mean(flat <= t2), 1e-6))
            versions = {
                "flat": flat,
                "ink": despeckle(ink_only(flat, t1, t2, 0.0)),
                "ink-lean": despeckle(ink_only(flat, t1, t2, 0.35)),
            }
            if best[0] is not None and best[1] > 0.55:
                versions["ink-minus-reverse"] = despeckle(ink_minus_reverse(flat, best[0], t1, t2))
            # Two columns where a gutter runs down the middle (the litanies, the index): each column
            # read on its own, Latin allowed beside the Spanish; else the page whole.
            gx = gutter(flat)
            lang = "spa+lat" if gx else "spa"
            regions = [0, 1] if gx else [None]
            combined_parts, page_parts, chosen, page_scores = [], [], {}, {}
            for r in regions:
                by_version, scores = {}, {}
                for name, v in versions.items():
                    part = v if r is None else split_columns(v, gx)[r]
                    ls = ocr_lines(part, work, f"p{p}-{r}-{name}", lang)
                    kept = drop_noise_lines(chr(10).join(l[2] for l in ls), vocab).splitlines()
                    keep = set(kept)
                    by_version[name] = [l for l in ls if l[2] in keep]
                    scores[name] = known_share(chr(10).join(kept), vocab)
                    if keep_images and not r:
                        cv2.imwrite(os.path.join(out_dir, f"p{p:04d}-{name}.png"), v)
                winner = max(scores, key=lambda n: scores[n][0])
                page_parts.append(chr(10).join(l[2] for l in by_version[winner]))
                text, ch = combine_lines(by_version, vocab)
                combined_parts.append(drop_noise_lines(text, vocab))
                for k, n in ch.items():
                    chosen[k] = chosen.get(k, 0) + n
                for k, sc in scores.items():
                    old = page_scores.get(k, (0.0, 0))
                    page_scores[k] = ((old[0] * old[1] + sc[0] * sc[1]) / max(old[1] + sc[1], 1), old[1] + sc[1])
            winner = max(page_scores, key=lambda n: page_scores[n][0])
            page_text = (chr(10) * 2).join(page_parts)
            combined = (chr(10) * 2).join(combined_parts)
            with open(os.path.join(out_dir, f"p{p:04d}.txt"), "w", encoding="utf-8") as f:
                f.write(combined)
            with open(os.path.join(out_dir, f"p{p:04d}-page.txt"), "w", encoding="utf-8") as f:
                f.write(page_text)
            row = {"page": p, "seconds": round(time.time() - start, 1), "columns": bool(gx),
                   "show_through": round(st, 3), "reverse_fit": round(best[1], 3),
                   "page_choice": winner, "page_known": round(page_scores[winner][0], 3),
                   "page_words": page_scores[winner][1],
                   "lines_known": round(known_share(combined, vocab)[0], 3),
                   "lines_words": known_share(combined, vocab)[1], "lines_from": chosen}
            log.write(json.dumps(row, ensure_ascii=False) + "\n")
            log.flush()
            print(json.dumps(row, ensure_ascii=False), flush=True)


if __name__ == "__main__":
    main()
