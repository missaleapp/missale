"""The verses a reading needs that the repaired Bible left out (`bible_repair.py`), with the OCR's text
of each: to correct by hand into tools/data/bibles/torres_amat_verses.json, which bible_repair.py puts
back. Reads the importer's report (the readings the second Bible could not give).

    PYTHONIOENCODING=utf-8 python tools/ocr/bible_gaps.py REPORT RAW_DIR CLEAN_DIR OUT.json
"""
import json
import re
import sys

BOOKS = {"eccli": "SIR", "sap": "WIS", "is": "ISA", "isa": "ISA", "jer": "JER", "ezech": "EZK", "dan": "DAN",
         "exod": "EXO", "gen": "GEN", "judith": "JDT", "jud": "JDT", "cant": "SNG", "num": "NUM", "lev": "LEV",
         "levit": "LEV", "deut": "DEU", "esth": "EST", "neh": "NEH", "amos": "AMO", "osee": "HOS",
         "prov": "PRO", "joel": "JOL", "bar": "BAR", "mal": "MAL", "zach": "ZEC", "job": "JOB", "3 reg": "1KI",
         "4 reg": "2KI", "1 reg": "1SA", "2 reg": "2SA", "tob": "TOB", "1 mach": "1MA", "2 mach": "2MA",
         "jon": "JON", "mich": "MIC", "agg": "HAG", "2 esdr": "NEH", "1 esdr": "EZR", "esdr": "EZR"}


def verses_of(path):
    out, c = {}, 0
    try:
        text = open(path, encoding="utf-8").read()
    except FileNotFoundError:
        return out
    for line in text.splitlines():
        m = re.match(r"\\c (\d+)", line)
        if m:
            c = int(m.group(1))
        m = re.match(r"\\v (\d+) (.*)", line)
        if m:
            out[(c, int(m.group(1)))] = m.group(2)
    return out


def refs(ref):
    """(chapter, verse) pairs of a reference: "44:16-27; 45, 3-20", "20:1, 3, 6-13"."""
    out, chapter = [], None
    for part in re.split(r";", ref):
        part = part.strip().rstrip(".")
        m = re.match(r"(\d+)\s*[:,]\s*(.*)", part)
        if m:
            chapter, rest = int(m.group(1)), m.group(2)
        else:
            rest = part
        for piece in rest.split(","):
            piece = piece.strip()
            m = re.match(r"(\d+)(?:\s*-\s*(\d+))?", piece)
            if m and chapter:
                a = int(m.group(1))
                b = int(m.group(2) or a)
                out += [(chapter, v) for v in range(a, b + 1)]
    return out


def main():
    report, raw, clean, out = sys.argv[1:5]
    needed = {}
    for line in open(report, encoding="utf-8"):
        m = re.match(r"(\S+ \[[^\]]+\]): ((?:[1-4] )?[A-Za-z]+)\.? (.+?) not in ", line)
        if not m:
            continue
        book = BOOKS.get(m.group(2).lower())
        if book:
            for cv in refs(m.group(3)):
                needed.setdefault((book, cv), set()).add(m.group(1))
    gaps, absent = {}, 0
    cache = {}
    for (book, cv), who in sorted(needed.items()):
        for d in (raw, clean):
            cache.setdefault((d, book), verses_of(f"{d}/{book}.usfm"))
        if cv in cache[(clean, book)]:
            continue
        text = cache[(raw, book)].get(cv)
        if text is None:
            absent += 1
            continue
        gaps[f"{book} {cv[0]}:{cv[1]}"] = text
    json.dump(gaps, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(f"{len(gaps)} verses to correct; {absent} not read at all (their chapters left out)")


if __name__ == "__main__":
    main()
