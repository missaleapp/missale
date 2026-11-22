"""The words of the texts found in the scanned missals (`scan_match.py`) that a Spanish dictionary
(Hunspell's es, `dictionary-es` 4.0.0 in .cache/dict: es.aff, es.dic) does not know. A verb with an
old enclitic pronoun ("suplicámoste", "rogámoste") counts when its verb is known; a Saint's name
when it is in the Latin. Prints each text's unknown words; writes them to .cache/dict/unknown.json.

    PYTHONIOENCODING=utf-8 python tools/ocr/spell_check.py
"""
import json
import os
import re
import sys
import unicodedata

from spylls.hunspell import Dictionary

sys.path.insert(0, os.path.dirname(__file__))
import pulido_match as pm  # noqa: E402

FILES = ["tools/data/translations/es.pulido1851.json", "tools/data/translations/es.eucologio1846.json"]
DICT = Dictionary.from_files(".cache/dict/es")
CLITICS = ("nos", "os", "te", "le", "les", "lo", "la", "los", "las", "me", "se")


def unaccent(w):
    return "".join(c for c in unicodedata.normalize("NFD", w) if unicodedata.category(c) != "Mn")


def known(word, latin):
    if DICT.lookup(word) or DICT.lookup(word.lower()):
        return True
    low = word.lower()
    for c in CLITICS:
        # "suplicámoste" -> "suplicamos" + "te"; "dadnos" -> "dad" + "nos"
        if low.endswith(c) and len(low) > len(c) + 2:
            base = unaccent(low[: -len(c)])
            if DICT.lookup(base) or DICT.lookup(base + "s"):
                return True
    if word[:1].isupper() and pm.plain(word)[:3] in {pm.plain(w)[:3] for w in pm.WORD.findall(latin)}:
        return True  # a name the Latin has
    return False


def main():
    latin = pm.read_store(pm.LATIN)
    out, total = {}, 0
    for path in FILES:
        texts = json.load(open(path, encoding="utf-8"))
        for key, lines in texts.items():
            if key.startswith("_"):
                continue
            total += 1
            f, s = key[:-1].split(" [")
            la = " ".join(pm.spoken(latin(f, s)))
            bad = sorted({w for l in lines for w in pm.WORD.findall(l) if not known(w, la)})
            if bad:
                out[key] = bad
    for k, v in out.items():
        print(f"{k}: {', '.join(v)}")
    print(f"\n{len(out)} of {total} texts have words the dictionary does not know")
    json.dump(out, open(".cache/dict/unknown.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main()
