"""Review packets for this missal's own Spanish (the batches merged by merge_batch.py): for each text its
Latin, our Spanish and, as a reference to settle doubts, DO's Spanish before the exclusion (mostly
Lefebvre's, protected: compared only, never shipped or quoted in the repo), found by the same file and
section or else by the same Latin elsewhere. Written to the git-ignored .cache/review/, in chunks for
the reviewers: another model reads each chunk by tools/ocr/review_instructions.md and writes its
verdicts beside it (.cache/review/MODEL/); docs/checks/spanish-review.md records the review.

    PYTHONIOENCODING=utf-8 python -B tools/ocr/review_packets.py [CHUNK_SIZE] [BATCH.json ...]
"""
import glob
import json
import os
import sys

SKIP = ("rubric", "include", "heading", "separator")
OUT = ".cache/review/packets"


def store(path):
    lines = open(path, encoding="utf-8").read().split("\n")
    head = json.loads(lines[0])
    recs = [json.loads(x) for x in lines[1:] if x]

    def block(f, s):
        i = head["files"].get(f, {}).get("sections", {}).get(s)
        return recs[i] if i is not None else None
    return head, block


def body(rec):
    return rec["l"][: len(rec["l"]) - (rec.get("c") or 0)]


def main():
    args = [a for a in sys.argv[1:]]
    size = int(args.pop(0)) if args and args[0].isdigit() else 50
    batches = args or sorted(glob.glob("tools/data/translations/es_batches/batch*.json"))
    la_head, latin = store("app/assets/data/propers.la.jsonl")
    _, old = store(".cache/espinosa/propers_es_old.jsonl")
    es = json.load(open("tools/data/translations/es.json", encoding="utf-8"))

    # Every Latin section by its spoken text, to find the reference under another file.
    by_latin = {}
    for f, d in la_head["files"].items():
        for s in d.get("sections", {}):
            rec = latin(f, s)
            if rec:
                key = "\n".join(t for k, t in body(rec) if k not in SKIP)
                by_latin.setdefault(key, []).append((f, s))

    packets = []
    for path in batches:
        for key in json.load(open(path, encoding="utf-8")):
            if key.startswith("_") or key not in es:
                continue
            f, s = key[:-1].split(" [")
            la = latin(f, s)
            if la is None:
                continue
            lat = [[k, t] for k, t in body(la) if k != "separator"]
            spoken = "\n".join(t for k, t in body(la) if k not in SKIP)
            ref = None
            for rf, rs in [(f, s)] + by_latin.get(spoken, []):
                r = old(rf, rs)
                if r:
                    ref = [t for k, t in body(r) if k not in SKIP]
                    break
            packets.append({"key": key, "batch": os.path.basename(path), "latin": lat,
                            "spanish": es[key], "reference": ref})
    os.makedirs(OUT, exist_ok=True)
    for n in range(0, len(packets), size):
        with open(f"{OUT}/chunk{n // size + 1:02d}.json", "w", encoding="utf-8") as o:
            json.dump(packets[n:n + size], o, ensure_ascii=False, indent=1)
    with_ref = sum(1 for p in packets if p["reference"])
    print(f"{len(packets)} texts, {with_ref} with a reference, in {-(-len(packets) // size)} chunks of {size}")


if __name__ == "__main__":
    main()
