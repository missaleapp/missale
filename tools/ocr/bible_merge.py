"""USFM Bibles of one translation merged verse by verse: each verse from the first source that has it,
in the order given. For Torres Amat: the 1836 edition's OCR first (`--trusted`; the readings filled
from it were read by hand), then Subirana's edition of c. 1894 (`pdf_columns.py`, converted two ways), so
that a chapter the first scan could not give, or a verse it left out as doubtful, comes from the other;
last the verses corrected by hand (`--fixes`). All repaired by `bible_repair.py` first. (The 1894 text
first would mend some of the 1836 spelling, "mas" for "más", but brings its own misreadings into
readings already read: "Dros", "tanos", a verse number left in.)

A chapter of a source not `--trusted` is taken only if it is that chapter: with `--check DIR`, a Bible
numbered as the Vulgate (Straubinger, used only to compare), its verses must share more words with the
same verses there than with the chapters before and after it, or with the verses shifted by one (a
chapter or verse numbered wrongly by the converter). Verse by verse the two translations differ too much
to tell, but a verse far longer than the same verse there ran on into the next (its number lost) and is
left out.

    PYTHONIOENCODING=utf-8 python -P tools/ocr/bible_merge.py OUT_DIR SOURCE_DIR... [--trusted DIR]
        [--check DIR] [--fixes tools/data/bibles/torres_amat_verses.json] [--latin .cache/bibles/latClementine]
"""
import glob
import json
import os
import re
import shutil
import statistics
import sys
import unicodedata

C = re.compile(r"\\c (\d+)")
V = re.compile(r"\\v (\d+)\S* (.*)")


def read(path):
    """book file -> {chapter: {verse: text}}"""
    out, c = {}, 0
    if not os.path.exists(path):
        return out
    for line in open(path, encoding="utf-8").read().splitlines():
        m = C.match(line)
        if m:
            c = int(m.group(1))
            out.setdefault(c, {})
            continue
        m = V.match(line)
        if m and c:
            out[c][int(m.group(1))] = m.group(2)
    return out


def stems(t):
    t = "".join(ch for ch in unicodedata.normalize("NFD", t.lower()) if unicodedata.category(ch) != "Mn")
    return {w[:5] for w in re.findall(r"[a-zñ]{4,}", t)}


def score(verses, other, shift=0):
    """The median share of words of each verse found in [other]'s verse (numbered + shift)."""
    s = []
    for v, t in verses.items():
        o = other.get(v + shift)
        a, b = stems(t), stems(o or "")
        if a and b:
            s.append(len(a & b) / min(len(a), len(b)))
    return statistics.median(s) if len(s) >= max(2, len(verses) // 3) else None


def is_chapter(c, verses, check):
    same = score(verses, check.get(c, {}))
    if same is None:
        return False
    others = [score(verses, check.get(c + d, {})) for d in (-1, 1)]
    others += [score(verses, check.get(c, {}), d) for d in (-1, 1)]
    return all(o is None or same > o + 0.1 for o in others)


def main():
    args = sys.argv[1:]
    check_dir = None
    if "--check" in args:
        i = args.index("--check")
        check_dir = args[i + 1]
        del args[i:i + 2]
    # The verses corrected by hand (tools/data/bibles/torres_amat_verses.json), put in last: also
    # where no scan gave the verse at all; null leaves it out.
    fixes = {}
    if "--fixes" in args:
        i = args.index("--fixes")
        fixes = {k: v for k, v in json.load(open(args[i + 1], encoding="utf-8")).items()
                 if not k.startswith("_")}
        del args[i:i + 2]
    # The Latin the translation follows (the Clementine Vulgate, numbered alike), copied to OUT/latin:
    # the importer then takes only the verses the Missal reads, and leaves a reading that is not the
    # Bible's verses (a cento: the Lessons of Confessors from Ecclesiasticus 44-45) to a translation
    # of this missal (`_missalVerses` in tools/lib/reading_fill.dart), as with Allioli's Latin.
    latin_dir = None
    if "--latin" in args:
        i = args.index("--latin")
        latin_dir = args[i + 1]
        del args[i:i + 2]
    # A source taken without the check (the 1836 text, its chapters kept only where their verse
    # count is the Vulgate's).
    trusted = set()
    while "--trusted" in args:
        i = args.index("--trusted")
        trusted.add(args[i + 1])
        del args[i:i + 2]
    out, *sources = args
    if latin_dir:
        os.makedirs(os.path.join(out, "latin"), exist_ok=True)
        for f in glob.glob(os.path.join(latin_dir, "*.usfm")):
            shutil.copy(f, os.path.join(out, "latin", os.path.basename(f)))
    os.makedirs(out, exist_ok=True)
    names = {os.path.basename(f) for d in sources for f in glob.glob(os.path.join(d, "*.usfm"))}
    taken = refused = 0
    for name in sorted(names):
        chapters = {}
        check = read(os.path.join(check_dir, name)) if check_dir else None
        for d in sources:
            checked = check is not None and d not in trusted
            for c, verses in read(os.path.join(d, name)).items():
                new = {v: t for v, t in verses.items() if v not in chapters.get(c, {})}
                if not new:
                    continue
                if checked and not is_chapter(c, verses, check):
                    refused += 1
                    continue
                if checked:
                    # A verse that ran on into the next (its number lost) is far longer than the
                    # same verse in the other Bible.
                    new = {v: t for v, t in new.items()
                           if len(t) <= 2.2 * len(check.get(c, {}).get(v, "")) + 40}
                taken += len(new)
                chapters.setdefault(c, {}).update(new)
        for key, text in fixes.items():
            book, cv = key.split()
            c, v = map(int, cv.split(":"))
            if book != name[:-5]:
                continue
            if text is None:
                chapters.get(c, {}).pop(v, None)
            else:
                chapters.setdefault(c, {})[v] = text
        lines =[f"\\id {name[:-5]}"]
        for c in sorted(chapters):
            lines.append(f"\\c {c}")
            lines += [f"\\v {v} {chapters[c][v]}" for v in sorted(chapters[c])]
        open(os.path.join(out, name), "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    print(f"{len(names)} books; {taken} verses from the later sources; {refused} chapters refused by the check")


if __name__ == "__main__":
    main()
