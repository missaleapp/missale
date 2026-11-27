"""A text found by its Latin in a missal printed Latin | Spanish side by side (`pairs.jsonl` of
`pdf_spanish_column.py`, Gubianas's *El misal de los fieles*): `scan_match.py` uses it before looking for
the text by another translation's words (which many gaps lack).

The Latin column is cut into blocks at its headings (ORÁTIO, SECRÉTA, GRADUÁLE...) and at the lines
across both columns (titles, rubrics); the gap's Latin is matched against each block, and against two
blocks together (a Gradual and its Tract, which the Missal's data keep as one text). The Spanish is the
column beside it, from the line level with the block's first line to the Spanish heading level with
the next block (the book sets each pair of headings on one line). Then the book's ways are undone: a
drop capital read as a line of its own ("R'" beside "EVÍSTANSE"), "℣." read as "y .", "Ps . 131.",
the Gradual's Alleluia where the Latin has none, the conclusion.
"""
import json
import re

import pulido_match as pm

HEAD = re.compile(r"^\W{0,3}(?P<k>OR[AÁ]TIO|SECR[EÉ]TA|POSTCOMM[UÚ]+NIO|Postcomm[uú]nio|COMM[UÚ]NIO|"
                  r"INTR[OÓ]ITUS|GRADU[AÁ]LE|TRACTUS|OFFERT[OÓ]RIUM|SEQU[EÉ]NTIA)(?![A-Za-zÁÉÍÓÚáéíóú])")
KIND = {"ORATIO": "Oratio", "SECRETA": "Secreta", "POSTCOMMUNIO": "Postcommunio", "POSTCOMMUUNIO": "Postcommunio",
        "COMMUNIO": "Communio", "INTROITUS": "Introitus", "GRADUALE": "Graduale", "TRACTUS": "Tractus",
        "OFFERTORIUM": "Offertorium", "SEQUENTIA": "Sequentia"}
ANY = "?"  # a block after a rubric or title, without a heading of its own
VERSE = re.compile(r"\s(?:y|v|V|Y)\s*\.\s+(?=[A-ZÁÉÍÓÚ¿¡(])")
CONCLUSION = re.compile(r"[\s:,;.]+(?:Vos\s+que\s+viv|Que\s+viv[ií]s|El\s+cual\s+con\s+Vos|"
                        r"Por\s+nuestro\s+Se[ñn]or|Por\s+el\s+mismo)")


def stems(text):
    t = pm.plain(text).replace("j", "i")
    return {w[:5] for w in re.findall(r"[a-z]{4,}", t)}


def dice(a, b):
    return 2 * len(a & b) / max(len(a) + len(b), 1)


def initials(lines):
    """A drop capital read apart put back on its word: a line that is one capital ("R'"), or a capital
    opening the second line ("H ron"), belongs to the first line's first word, in capitals or, read
    by Tesseract, in small letters ("is ojos" beside "M elevados")."""
    if len(lines) < 2 or not re.match(r"^\W*(?:[A-ZÁÉÍÓÚÑ]{2,}|[a-záéíóúñ])", lines[0]):
        return lines
    for i in (1, 2):
        if i >= len(lines):
            break
        m = re.match(r"^\W*([A-ZÁÉÍÓÚÑ])\W*$", lines[i])
        alone = bool(m)
        m = m or re.match(r"^\W*([A-ZÁÉÍÓÚÑ])[^\w\s]*\s+(?=\S)", lines[i])
        if m and not alone and re.match(r"^\W*[a-záéíóúñ]", lines[0]) and not re.match(r"[a-záéíóúñ]",
                                                                                       lines[i][m.end():]):
            m = None  # "A Vos" opening a line: a word, not a capital set apart
        if m:
            rest = "" if alone else lines[i][m.end():]
            first = re.sub(r"^(\W*)([A-ZÁÉÍÓÚÑa-záéíóúñ]+)", lambda w: w.group(1) + m.group(1) + w.group(2).lower(),
                           lines[0], count=1)
            out = [first] + lines[1:i] + ([rest] if rest.strip() else []) + lines[i + 1:]
            return out
    return lines


class Parallel:
    def __init__(self, path):
        self.la, self.es = [], []  # (page, row, text, across both columns)
        for line in open(path, encoding="utf-8"):
            r = json.loads(line)
            page, la, es = r["page"], r["la"], r["es"]
            whole = {t for _, t in la} & {t for _, t in es}
            for col, out in ((la, self.la), (es, self.es)):
                for i, (row, text) in enumerate(col):
                    if i == 0 and pm.RUNNING_HEAD.match(text):
                        continue
                    out.append((page, row, text, text in whole))
        self.blocks = []  # (first, end, kind) over self.la
        start, kind = None, None
        for i, (_p, _r, text, whole) in enumerate(self.la):
            m = HEAD.match(text)
            if whole or m:
                if start is not None and i > start:
                    self.blocks.append((start, i, kind))
                if m:
                    start, kind = i, KIND[pm.plain(m.group("k")).upper()]
                else:
                    start, kind = i + 1, ("Introitus" if re.search(r"(?i)introit", text) else ANY)
        if start is not None:
            self.blocks.append((start, len(self.la), kind))
        self.block_stems = [stems(" ".join(self.la[i][2] for i in range(a, b))) for a, b, _ in self.blocks]

    def find(self, latin_lines, kind):
        """(raw Spanish, page, score) of the gap whose Latin is [latin_lines], or None."""
        want = stems(" ".join(latin_lines))
        if len(want) < 3:
            return None
        allowed = pm.ALLOWED.get(kind, {kind}) | {ANY}
        best = None
        for n, (a, b, k) in enumerate(self.blocks):
            if k not in allowed:
                continue
            for span in (1, 2):  # one block, or a Gradual and its Tract
                if n + span > len(self.blocks):
                    break
                got = set().union(*self.block_stems[n:n + span])
                d = dice(want, got)
                # How much of the gap's Latin it holds weighs too: a Tract alone is nearly as like a
                # Gradual-and-Tract as both blocks are, but holds less of it.
                score = d + 0.5 * len(want & got) / len(want)
                if d >= 0.6 and (best is None or score > best[3]):
                    best = (d, n, span, score)
        if best is None:
            return None
        d, n, span, _ = best
        a = self.blocks[n][0]
        last = self.blocks[n + span - 1][0]  # the first line of the last block taken
        end = self.blocks[n + span][0] if n + span < len(self.blocks) else len(self.la)
        page, row = self.la[a][0], self.la[a][1]
        near = [(abs(r - row), j) for j, (p, r, _t, _w) in enumerate(self.es) if p == page and abs(r - row) <= 4]
        if not near:
            return None
        j = min(near)[1]
        stop_at = (self.la[end][0], self.la[end][1]) if end < len(self.la) else (10 ** 6, 0)
        within = (self.la[last][0], self.la[last][1] + 4)
        out = []
        for i in range(j, len(self.es)):
            p, r, text, whole = self.es[i]
            if i > j and (whole or pm.HEADING.match(text)) and (p, r) > within:
                break
            if (p, r) >= (stop_at[0], stop_at[1] + 4):
                break
            if i > j and whole:
                continue  # a rubric between a Gradual and its Tract
            out.append(text)
        if not out:
            return None
        out = initials(out)
        m = pm.HEADING.match(out[0])
        if m:
            out[0] = m.group("rest") or ""
        text = ""
        for t in out:
            t = t.strip()
            if re.match(r"^\W*[A-ZÁÉÍÓÚÑ]\W*$", t):
                continue
            # A heading inside (the Tract's), left out with its citation.
            hm = pm.HEADING.match(t)
            if hm and text:
                # its first verse is a new line of the chant
                t = "y. " + re.sub(r"^\(\s*[^()]{1,30}\)\s*\.?\s*", "", hm.group("rest") or "")
            if text.endswith("-") and t[:1].islower():
                text = text[:-1] + t
            else:
                text = f"{text} {t}".strip()
        text = re.sub(r"^\W*[.:]\s*", "", text)
        text = re.sub(r"^\(\s*[^()]{1,30}\)\s*\.?\s*", "", text)  # the chant's citation
        # The marks as the checks keep them (`scrub` drops a one-letter "℣" or "Ps"): "Salmo", "y.".
        text = re.sub(r"\bPs\s*\.\s*\d+\s*\.", "Salmo.", text)
        text = VERSE.sub(" y. ", text)
        # The book prints a Gradual with its Alleluia: where the Latin has none, cut before it.
        if kind in ("Graduale", "Tractus") and not re.search(r"Allel[uú]", " ".join(latin_lines)):
            text = re.split(r"\s*(?:\by\.\s*)?\bAleluya\b", text)[0]
        text = CONCLUSION.split(text)[0]
        if kind == "Introitus":
            # The antiphon is said again after the psalm (the Latin repeats it, the book does not).
            ps = re.search(r"\s+Salmo\.\s+", text)
            if ps:
                ant = text[: ps.start()].strip(" .,;:")
                text = re.split(r"\s*\by\.\s*Gloria\b", text)[0].rstrip(" .,;:") + ". Gloria al Padre. " + ant
        return text.strip(), page, d
