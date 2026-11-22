"""The Spanish gaps most used first, with each one's Latin spoken lines, for this missal's own translations
(tools/data/translations/es.json: only the spoken lines, without the conclusion). Gaps that share their
Latin with an earlier one are left out: the importer fills them from it.

    PYTHONIOENCODING=utf-8 python tools/ocr/gap_batch.py FIRST COUNT [--kinds prayer,chant,reading,other]
"""
import csv
import json
import re
import sys

args = [a for a in sys.argv[1:] if not a.startswith("--")]
first, count = int(args[0]), int(args[1])
kinds = next((a.split("=")[1].split(",") for a in sys.argv[1:] if a.startswith("--kinds=")), None)

L = open("app/assets/data/propers.la.jsonl", encoding="utf-8").read().split("\n")
head = json.loads(L[0])
recs = [json.loads(x) for x in L[1:] if x]


def kind(section):
    s = section.replace("Commemoratio ", "")
    if re.match(r"(Lectio|Evangelium)", s):
        return "reading"
    if re.match(r"(Oratio|Secreta|Postcommunio|Super populum)", s):
        return "prayer"
    if re.match(r"(Introitus|Graduale|Tractus|Sequentia|Offertorium|Communio)", s):
        return "chant"
    return "other"


rows = list(csv.reader(open("docs/translation-gaps/es.csv", encoding="utf-8")))[1:]
rows.sort(key=lambda r: -float(r[5] or 0))
seen, out = set(), []
for r in rows:
    f, s = r[1], r[2]
    if kinds and kind(s) not in kinds:
        continue
    i = head["files"].get(f, {}).get("sections", {}).get(s)
    if i is None:
        continue
    rec = recs[i]
    lines = rec["l"][: len(rec["l"]) - (rec.get("c") or 0)]
    spoken = [(k, t) for k, t in lines if k not in ("rubric", "include", "heading", "separator")]
    key = "\n".join(t for _, t in spoken)
    if key in seen:
        continue
    seen.add(key)
    out.append((f, s, r[5], lines))
for f, s, days, lines in out[first:first + count]:
    print(f"### {f} [{s}]  ({days} days)")
    for k, t in lines:
        print(f"  {k}: {t}")
print(f"\n{len(out)} distinct texts in all")
