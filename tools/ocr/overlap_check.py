"""Our Spanish against the protected Spanish books (used only to compare, never shipped): for each text
of this missal's own translations (`tools/data/translations/es.json`) and of the books read by OCR
(`es.NAME.json` with a `_source`), the share of its runs of six words found in each protected book.
A text of 15 runs or more with half of them in one book is flagged: it is to be translated anew from
the Latin, unless the public-domain Spanish books (Scío, the old missals) have as much of it: then it is
the traditional wording. (Literal translations of one short Latin line agree by chance; a long text does not.)
Writes keys and shares only, never the books' words: docs/checks/spanish-overlap.md.

    PYTHONIOENCODING=utf-8 python tools/ocr/overlap_check.py [KEY...]
"""
import glob
import json
import os
import re
import sys
import unicodedata

N = 6
TRANSLATIONS = "tools/data/translations"
REPORT = "docs/checks/spanish-overlap.md"
# The protected books, as text (OCR or EPUB); a folder is read whole.
BOOKS = {
    "Lefebvre, Misal diario y vesperal (1962)": "data/sources/Misal diario Lefebvre 1962/lefebvre_djvu.txt",
    "Ribera, Misal diario (1957)": "data/sources/Misal diario Ribera 1957/ribera_djvu.txt",
    "Pérez de Urbel, Misal diario (1963)": "data/sources/Misal diario, año cristiano, devocionario_ Latino-español",
    "Prado, Misa Tridentina (Lefebvre, 1946)": ".cache/missals/misa-tridentina",
    "Gubianas, Breviario romano (1936)": ".cache/missals/gubianas-breviario-1936.txt",
    "DO's Spanish before the exclusion (Lefebvre's and others')": ".cache/espinosa/propers_es_old.jsonl",
}


# Public-domain Spanish books (globs): a text that agrees with them as well is the traditional wording,
# not a protected book's.
PUBLIC = {
    "Scío's Bible (1797)": ".cache/bibles/spaScio/*.usfm",
    "Pulido y Espinosa (1851)": ".cache/espinosa/p[0-9][0-9][0-9][0-9].txt",
    "Romero Molinero, Eucologio (1846)": ".cache/eucologio/p[0-9][0-9][0-9][0-9].txt",
    "Eucologio romano (Barcelona, c. 1877)": "data/sources/Eucologio romano; devocionario completo/*/*.txt",
    "Gubianas, El misal de los fieles (1917)": "data/sources/El misal de los fieles/*/*.txt",
}


def words(text):
    text = unicodedata.normalize("NFD", text.lower())
    text = "".join(c for c in text if unicodedata.category(c) != "Mn")
    text = re.sub(r"-\s*\n\s*", "", text)
    return re.findall(r"[a-zñ]+", text)


def runs(ws):
    return {" ".join(ws[i:i + N]) for i in range(len(ws) - N + 1)}


def read_all(path):
    if os.path.isdir(path):
        return "\n".join(read_all(os.path.join(path, f)) for f in sorted(os.listdir(path)))
    if path.endswith(".jsonl"):
        out = []
        for line in open(path, encoding="utf-8").read().split("\n")[1:]:
            # DO's own records only: one with a `source` is this missal's (its own translations, a Bible).
            if line and not json.loads(line).get("s"):
                out.append(" ".join(t for k, t in json.loads(line)["l"] if k != "rubric"))
        return "\n".join(out)
    try:
        return open(path, encoding="utf-8", errors="replace").read()
    except (IsADirectoryError, PermissionError):
        return ""


def ours():
    """(key, file, text) of every text of ours to measure."""
    for path in sorted(glob.glob(os.path.join(TRANSLATIONS, "es*.json"))):
        data = json.load(open(path, encoding="utf-8"))
        if os.path.basename(path) != "es.json" and "_source" not in data:
            continue
        for key, value in data.items():
            if key.startswith("_"):
                continue
            lines = value if isinstance(value, list) else value.get("do") if isinstance(value, dict) else None
            if isinstance(lines, list):
                yield key, os.path.basename(path), " ".join(lines)


def main():
    only = set(sys.argv[1:])
    books = {name: runs(words(read_all(p))) for name, p in BOOKS.items() if os.path.exists(p)}
    public = set()
    for name, pattern in PUBLIC.items():
        for f in glob.glob(pattern):
            public |= runs(words(read_all(f)))
    # DO's Spanish as this missal ships it (the Ordinary; the Propers left after the exclusion, which
    # passed its check): wording shared with it is allowed.
    ordo = json.load(open("app/assets/data/ordo.es.json", encoding="utf-8"))
    public |= runs(words(json.dumps(ordo, ensure_ascii=False)))
    public |= runs(words(read_all("app/assets/data/propers.es.jsonl")))
    missing = [n for n, p in BOOKS.items() if not os.path.exists(p)]
    flagged, measured = [], 0
    for key, file, text in ours():
        if only and key not in only:
            continue
        rs = runs(words(text))
        if len(rs) < 15:
            continue
        measured += 1
        pd = len(rs & public) / len(rs)
        for name, book in books.items():
            share = len(rs & book) / len(rs)
            # Flagged: half in a protected book, and more there than in the public-domain books (by 0.2).
            if share >= 0.5 and share - pd > 0.2:
                flagged.append((share, key, file, name, pd))
    flagged.sort(reverse=True)
    with open(REPORT, "w", encoding="utf-8") as r:
        r.write("# Our Spanish against protected Spanish books\n\n")
        r.write(f"Generated by `tools/ocr/overlap_check.py`. {measured} texts of 15 six-word runs or more "
                f"measured; {len({f[1] for f in flagged})} have half their runs in a protected book (to translate "
                "anew from the Latin). The books are named, never quoted.\n\n")
        if missing:
            r.write("Not available here: " + "; ".join(missing) + ".\n\n")
        r.write("| Share | In public-domain books | Text | File | Book |\n|---|---|---|---|---|\n")
        for share, key, file, name, pd in flagged:
            r.write(f"| {share:.2f} | {pd:.2f} | `{key}` | {file} | {name} |\n")
    print(f"{measured} texts measured; {len({f[1] for f in flagged})} flagged")
    by_file = {}
    for share, key, file, name, pd in flagged:
        by_file.setdefault(file, set()).add(key)
    print({f: len(k) for f, k in by_file.items()})


if __name__ == "__main__":
    main()
