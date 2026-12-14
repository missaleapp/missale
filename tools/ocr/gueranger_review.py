"""The reading of Guéranger's texts against their Latin, written into
`tools/data/translations/fr.gueranger-review.json` (read by `gueranger_match.py`).

`gueranger_match.py` lists the texts it found and not yet read (TO_READ); a frozen copy of that list
and the verdicts on it, by index, give each text as it is to be shown:

    python -P tools/ocr/gueranger_review.py SNAPSHOT.json VERDICTS.py...

A verdict is "ok", a list of (old, new) replacements in its lines (each must be found), {"fr": lines}
(the text mended whole: a word lost at the drop capital, a line the scan scrambled), or
{"reject": why} (not a translation: the book's paraphrase or commentary). Every text is also written
with the alleluia as ours writes it ("alléluia").
"""
import json
import os
import re
import runpy
import sys

REVIEW = "tools/data/translations/fr.gueranger-review.json"


def normal(line):
    line = re.sub(r"\bAlleluia\b", "Alléluia", line)
    line = re.sub(r"\balleluia\b", "alléluia", line)
    # The preposition written "A" at a sentence's start, as the book prints it ("A votre suite"); the
    # future of "tressaillir" as it is written today (found by LanguageTool's French, 2026-12).
    line = re.sub(r"(^|[.;:!?] )A (?=[a-zà-ÿ])", r"\1À ", line)
    line = re.sub(r"\btressailler(a|ont|ai|as|ez|ons)\b", r"tressaillir\1", line)
    return re.sub(r"\s+", " ", line).strip()


def main():
    snapshot = json.load(open(sys.argv[1], encoding="utf-8"))
    verdicts = {}
    for path in sys.argv[2:]:
        verdicts.update(runpy.run_path(path)["V"])
    missing = [i for i in range(len(snapshot)) if i not in verdicts]
    if missing:
        sys.exit(f"no verdict for {missing}")
    review = json.load(open(REVIEW, encoding="utf-8")) if os.path.exists(REVIEW) else {}
    for i, entry in enumerate(snapshot):
        v = verdicts[i]
        out = {"read": entry["read"]}
        if v == "ok":
            out["fr"] = [normal(l) for l in entry["read"]]
        elif isinstance(v, list):
            lines = list(entry["read"])
            for old, new in v:
                if not any(old in l for l in lines):
                    sys.exit(f"#{i}: \"{old}\" not found")
                lines = [l.replace(old, new) for l in lines]
            out["fr"] = [normal(l) for l in lines]
        elif "fr" in v:
            if len(v["fr"]) != len(entry["read"]):
                sys.exit(f"#{i}: {len(v['fr'])} lines for {len(entry['read'])}")
            out["fr"] = [normal(l) for l in v["fr"]]
        else:
            out["reject"] = v["reject"]
        review[entry["la"]] = out
    json.dump(dict(sorted(review.items())), open(REVIEW, "w", encoding="utf-8", newline="\n"),
              ensure_ascii=False, indent=1)
    print(f"{len(snapshot)} texts read: {sum(1 for v in verdicts.values() if v == 'ok')} as found, "
          f"{sum(1 for v in verdicts.values() if isinstance(v, dict) and 'reject' in v)} rejected")


if __name__ == "__main__":
    main()
