"""The verses of the repaired Bible the filled readings use, one per line ("BOOK c:v | text"), to read
against the Missal and correct in tools/data/bibles/torres_amat_verses.json. Reads the importer's
report (the readings the second Bible filled: "file [section]: Ref ...").

    PYTHONIOENCODING=utf-8 python tools/ocr/bible_used.py REPORT CLEAN_DIR > verses.txt
"""
import re
import sys

sys.path.insert(0, __import__("os").path.dirname(__file__))
import bible_gaps as bg  # noqa: E402


def main():
    report, clean = sys.argv[1:3]
    lines = open(report, encoding="utf-8").read().split("\n")
    start = next(i for i, l in enumerate(lines) if l.startswith("==== es: readings filled from Sagrada Biblia"))
    import json
    store = open("app/assets/data/propers.la.jsonl", encoding="utf-8").read().split("\n")
    head = json.loads(store[0])
    records = [json.loads(x) for x in store[1:] if x]
    used = {}
    for line in lines[start + 1:]:
        if line.startswith("===="):
            break
        k = re.match(r"(\S+) \[([^\]]+)\]", line)
        if not k:
            continue
        i = head["files"].get(k.group(1), {}).get("sections", {}).get(k.group(2))
        ref = next((t for kind, t in records[i]["l"] if kind == "rubric"
                    and re.match(r"[1-4]?\s*[A-Z][a-z]+\.?\s*\d", t)), "") if i is not None else ""
        m = re.search(r"((?:[1-4] )?[A-Za-z]+)\.? (\d+\s*[:,].*?)(?:\s*\(|$)", ref)
        if not m:
            continue
        book = bg.BOOKS.get(m.group(1).lower())
        if book:
            for cv in bg.refs(m.group(2)):
                used.setdefault((book, cv), line.split(":")[0])
    cache = {}
    for (book, cv) in sorted(used):
        cache.setdefault(book, bg.verses_of(f"{clean}/{book}.usfm"))
        if cv in cache[book]:
            print(f"{book} {cv[0]}:{cv[1]} | {cache[book][cv]}")


if __name__ == "__main__":
    main()
