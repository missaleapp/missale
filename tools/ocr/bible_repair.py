"""A Bible read by OCR (`tools/bin/torres_amat_to_usfm.dart`), its words checked against Hunspell's
Spanish dictionary (.cache/dict/es.*) and mended as the scanned missals' are (`pulido_match.py`):
today's accents, a verb with an old enclitic pronoun ("sirvióles"), one letter misread with a clear
winner among the known words. A name (a capitalised word the book prints three times or more) is a
word. A verse left with an unknown word, or a number in its text, is left out: a reading that needs it
is not filled, rather than shown with the scan's mistakes.

    PYTHONIOENCODING=utf-8 python tools/ocr/bible_repair.py IN_DIR OUT_DIR
"""
import collections
import json
import glob
import os
import re
import sys
import unicodedata

from spylls.hunspell import Dictionary

sys.path.insert(0, os.path.dirname(__file__))
import pulido_match as pm  # noqa: E402
import scan_match as sm  # noqa: E402

DICT = Dictionary.from_files(".cache/dict/es")
CLITICS = ("nos", "os", "te", "le", "les", "lo", "la", "los", "las", "me", "se")
WORD = re.compile(r"[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+")


def unaccent(w):
    return "".join(c for c in unicodedata.normalize("NFD", w) if unicodedata.category(c) != "Mn")


_known = {}


def known(word):
    if word in _known:
        return _known[word]
    low = word.lower()
    ok = bool(DICT.lookup(word) or DICT.lookup(low))
    if not ok:
        for c in CLITICS:
            if low.endswith(c) and len(low) > len(c) + 2:
                base = low[: -len(c)]
                if any(DICT.lookup(b) for b in (base, unaccent(base), unaccent(base) + "s", unaccent(base) + "r")):
                    ok = True
                    break
    _known[word] = ok
    return ok


# The 1836 spelling, then the scan's usual confusions: each a rewrite of an unknown word, taken when
# exactly one rewrite gives a known word.
REWRITES = [
    (r"g(?=[ei])", "j"), (r"^acia$", "hacia"), (r"cc(?=[aou])", "c"), (r"succ", "suc"), (r"z(?=[ei])", "c"),
    (r"ch(?=[aou])", "c"), (r"ch(?=[eiéí])", "qu"), (r"ph", "f"), (r"th", "t"), (r"rrh", "rr"), (r"ss", "s"),
    (r"x(?=[aeiouáéíóú])", "j"), (r"^y(?=[aeiou])", "i"),
    (r"li", "h"), (r"^b(?=[aeiouáéíóú])", "h"), (r"rn", "m"), (r"n", "u"), (r"u", "n"), (r"^i", "l"),
    (r"^i", "t"), (r"ii", "u"), (r"c", "e"), (r"e", "c"), (r"tl", "d"), (r"^l", "t"),
    # Subirana's edition (c. 1894): "gue" for "que", "for" for "por".
    (r"^gu(?=e)", "qu"), (r"^for$", "por"),
]


def rewrites(word):
    low = word.lower()
    out = set()
    for pat, rep in REWRITES:
        for m in re.finditer(pat, low):
            out.add(low[: m.start()] + rep + low[m.end():])
        all_ = re.sub(pat, rep, low)
        if all_ != low:
            out.add(all_)
    found = set()
    for c in out:
        for v in (c, sm.modern_accents(c)):
            if known(v):
                found.add(v)
    return found


def main():
    src, out = sys.argv[1:3]
    os.makedirs(out, exist_ok=True)
    files = sorted(glob.glob(os.path.join(src, "*.usfm")))
    # Names: capitalised words the book prints three times or more.
    counts = collections.Counter()
    for f in files:
        for w in WORD.findall(open(f, encoding="utf-8").read()):
            if w[:1].isupper():
                counts[w] += 1
    names = {w for w, n in counts.items() if n >= 3}
    # Peoples' names in lower case ("ammonitas", "sidonios"), printed five times or more.
    lower = collections.Counter(w for f in files for w in WORD.findall(open(f, encoding="utf-8").read())
                                if w[:1].islower())
    names |= {w for w, n in lower.items() if n >= 5 and re.search(r"(eos?|itas?|ios?|anos?|eas?)$", w)}
    forms = pm.vocabulary()
    # Verses corrected by hand (bible_gaps.py lists the ones a reading needs): taken as they are.
    fixes_path = "tools/data/bibles/torres_amat_verses.json"
    fixes = {k: v for k, v in json.load(open(fixes_path, encoding="utf-8")).items()
             if not k.startswith("_")} if os.path.exists(fixes_path) else {}
    kept = dropped = mended = 0
    causes = collections.Counter()
    for f in files:
        lines = []
        book, chapter = os.path.basename(f)[:3], 0
        for line in open(f, encoding="utf-8").read().splitlines():
            c = re.match(r"\\c (\d+)", line)
            if c:
                chapter = int(c.group(1))
            m = re.match(r"(\\v (\d+) )(.*)", line)
            if not m:
                lines.append(line)
                continue
            key = f"{book} {chapter}:{m.group(2)}"
            if key in fixes:
                if fixes[key] is None:  # cut off in the scan
                    dropped += 1
                else:
                    kept += 1
                    lines.append(m.group(1) + fixes[key])
                continue
            m = re.match(r"(\\v \d+ )(.*)", line)
            text = re.sub(r"[%#&@$¬~=+<>|\/\[\]{}_°º‘]", " ", m.group(2))
            text = re.sub(r"(?<=\w)['’](?=\w)", " ", text)  # a note's marker between two words: "las'florecientes"
            # A grave accent alone: "à"/"ò" the preposition and conjunction, "è" a note's marker.
            text = re.sub(r"(?<!\w)à(?!\w)", "a", re.sub(r"(?<!\w)ò(?!\w)", "o", text))
            text = re.sub(r"(?<!\w)€(?!\w)", "e", text)  # "é" (and) read as the euro sign
            text = re.sub(r"(?<!\w)[èìù](?!\w)", " ", text)
            text = re.sub(r"\b(m)ió\b", r"\1ío", text)
            text = re.sub(r"\b([Tt])í\b", r"\1i", text)
            text = sm.modern_accents(text)
            # A word hyphenated at a line's end that the OCR left apart ("co- mo").
            text = re.sub(r"\b([A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+)- ([a-záéíóúüñ]+)\b",
                          lambda mj: mj.group(1) + mj.group(2) if known(mj.group(1) + mj.group(2)) else mj.group(0),
                          text)
            # A word split at a line's end without its hyphen ("hom bre"): the two pieces joined where
            # one is unknown and together they make a known word.
            def join(mj):
                a, b = mj.group(1), mj.group(2)
                if (not known(a) or not known(b)) and known(a + b):
                    return a + b
                return mj.group(0)
            text = re.sub(r"\b([A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+) ([a-záéíóúüñ]+)\b", join, text)
            bad = False

            def fix(mw):
                nonlocal bad, mended
                w = mw.group(0)
                if known(w) or w in names or (len(w) == 1 and w.lower() in "aeouy"):
                    return w
                if len(w) == 1:
                    mended += 1
                    return ""  # a stray letter: a note's marker, debris
                if w[:1] in "áÁ" and len(w) > 2 and known(w[1:]):
                    mended += 1
                    return w[:1].replace("á", "a").replace("Á", "A") + " " + w[1:]  # "álos": "a los"
                found = rewrites(w)
                if len(found) == 1:
                    mended += 1
                    v = found.pop()
                    return v.capitalize() if w[:1].isupper() else v
                p = pm.mend(w, forms)
                if p and p != pm.plain(w):
                    for cand in (p, w[:1] + p[1:]):
                        hit = next((v for v in (cand, cand.capitalize()) if known(v)), None)
                        if hit:
                            mended += 1
                            return hit.capitalize() if w[:1].isupper() else hit
                # A longer word the book prints more than once, a superlative or a diminutive: a real word
                # the dictionary lacks ("calendas", "purísimo", "leoncillos"); a misreading rarely repeats.
                if len(w) >= 5 and not re.search(r"[üÜ]", w) and (
                        lower[w] + counts[w] >= 2 or re.search(r"(ísim[oa]s?|ill[oa]s?|it[oa]s?)$", w)):
                    return w
                bad = True
                causes[w] += 1
                return w

            text = WORD.sub(fix, text)
            text = re.sub(r"\s+([,.;:!?])", r"\1", re.sub(r"\s{2,}", " ", text)).strip()
            if bad or re.search(r"\d", text):
                dropped += 1
                continue
            kept += 1
            lines.append(m.group(1) + text)
        open(os.path.join(out, os.path.basename(f)), "w", encoding="utf-8", newline="\n").write(
            "\n".join(lines) + "\n")
    print(f"{kept} verses kept ({mended} words mended), {dropped} left out")
    print("words that left verses out:", causes.most_common(60))


if __name__ == "__main__":
    main()
