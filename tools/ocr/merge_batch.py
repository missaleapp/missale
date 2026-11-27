"""Merges a batch of this missal's own Spanish (tools/data/translations/es_batches/batchNN.json) into
es.json: each entry's lines counted against its Latin's spoken lines (without the conclusion), each
text measured against the protected missals as overlap_check.py measures (half its six-word runs in one
book, 0.2 more than in the public-domain books and DO's Spanish as shipped). Only what passes both is
merged; the rest is listed to be put right.

    PYTHONIOENCODING=utf-8 python tools/ocr/merge_batch.py BATCH.json [--dry]
"""
import glob
import json
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import overlap_check as oc  # noqa: E402

ES = "tools/data/translations/es.json"


def latin_store():
    lines = open("app/assets/data/propers.la.jsonl", encoding="utf-8").read().split("\n")
    head = json.loads(lines[0])
    recs = [json.loads(x) for x in lines[1:] if x]

    def block(f, s):
        i = head["files"].get(f, {}).get("sections", {}).get(s)
        return recs[i] if i is not None else None
    return block


def main():
    path = sys.argv[1]
    dry = "--dry" in sys.argv
    batch = {k: v for k, v in json.load(open(path, encoding="utf-8")).items() if not k.startswith("_")}
    latin = latin_store()
    books = {name: oc.runs(oc.words(oc.read_all(p))) for name, p in oc.BOOKS.items() if os.path.exists(p)}
    public = set()
    for pattern in oc.PUBLIC.values():
        for f in glob.glob(pattern):
            public |= oc.runs(oc.words(oc.read_all(f)))
    ordo = json.load(open("app/assets/data/ordo.es.json", encoding="utf-8"))
    public |= oc.runs(oc.words(json.dumps(ordo, ensure_ascii=False)))
    public |= oc.runs(oc.words(oc.read_all("app/assets/data/propers.es.jsonl")))
    good, bad = {}, []
    for key, lines in batch.items():
        f, s = key[:-1].split(" [")
        la = latin(f, s)
        if la is None:
            bad.append((key, "no such Latin section"))
            continue
        body = la["l"][: len(la["l"]) - (la.get("c") or 0)]
        # "Orémus." is DO's [Oremus], which the importer finds among the Prayers' lines and leaves out
        # of a translation (the Lenten Prayer over the People): one line fewer.
        spoken = [t for k, t in body if k not in ("rubric", "include", "heading", "separator")
                  and t.strip() != "Orémus."]
        if len(lines) != len(spoken):
            bad.append((key, f"{len(lines)} lines, the Latin {len(spoken)}"))
            continue
        rs = oc.runs(oc.words(" ".join(lines)))
        if len(rs) >= 15:
            pd = len(rs & public) / len(rs)
            hit = [(len(rs & b) / len(rs), n) for n, b in books.items()]
            share, name = max(hit)
            if share >= 0.5 and share - pd > 0.2:
                bad.append((key, f"{share:.2f} of its runs in {name}"))
                continue
        good[key] = lines
    print(f"{len(good)} pass, {len(bad)} to put right")
    for k, why in bad:
        print(f"  {k}: {why}")
    if not dry and good:
        es = json.load(open(ES, encoding="utf-8"))
        es.update(good)
        with open(ES, "w", encoding="utf-8", newline="\n") as o:
            json.dump(es, o, ensure_ascii=False, indent=2)
            o.write("\n")
        print(f"merged into {ES}")


if __name__ == "__main__":
    main()
