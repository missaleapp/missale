"""A book's French texts (`tools/data/translations/fr.NAME.json`) through LanguageTool's French grammar and
spelling check, from a LanguageTool server running on this machine (http://localhost:8081, the default of
its standalone server; nothing is sent elsewhere), for reading: each flag with its context.

    python -P tools/ocr/french_grammar.py tools/data/translations/fr.gueranger.json OUT.md [OUT.json]

Rules that only object to the book's 19th-century style or to the typography the app applies itself
(no-break spaces before ":" ";" "!" "?", curly apostrophes) are left out.
"""
import json
import sys
import urllib.parse
import urllib.request

SERVER = "http://localhost:8081/v2/check"
# Typography the importer sets (`frenchTypography`), and style rules, not errors.
SKIP_RULES = {
    "FRENCH_WHITESPACE", "APOS_TYP", "APOS_INCORRECT", "UNPAIRED_BRACKETS", "TIRET", "TIRET_LONG_1",
    "ESPACE_APRES_POINT", "WHITESPACE_RULE", "COMMA_PARENTHESIS_WHITESPACE", "FR_SPLIT_WORDS_HYPHEN",
    "POINT_VIRGULE_PREMIUM", "DOUBLE_PUNCTUATION", "PHRASE_LONGUE", "CAPITALISATION_APRES_DEUX_POINTS",
    "UPPERCASE_SENTENCE_START", "OE", "AE",
}
SKIP_CATEGORIES = {"TYPOGRAPHY", "STYLE", "REDUNDANCY", "REPETITIONS_STYLE", "CAT_TYPOGRAPHIE"}


def check(text):
    data = urllib.parse.urlencode({"text": text, "language": "fr", "level": "picky"}).encode()
    with urllib.request.urlopen(SERVER, data, timeout=60) as r:
        return json.load(r)["matches"]


def main():
    book, out_md = sys.argv[1:3]
    out_json = sys.argv[3] if len(sys.argv) > 3 else None
    texts = json.load(open(book, encoding="utf-8"))
    seen = {}
    for key, lines in texts.items():
        if key.startswith("_"):
            continue
        for line in lines:
            seen.setdefault(line, []).append(key)
    flags = []
    for line, keys in seen.items():
        for m in check(line):
            rule = m["rule"]["id"]
            if rule in SKIP_RULES or m["rule"]["category"]["id"] in SKIP_CATEGORIES:
                continue
            o, n = m["offset"], m["length"]
            flags.append({
                "keys": keys, "rule": rule, "category": m["rule"]["category"]["id"],
                "message": m["message"], "word": line[o:o + n],
                "context": line[max(0, o - 50):o] + "⟨" + line[o:o + n] + "⟩" + line[o + n:o + n + 50],
                "suggestions": [r["value"] for r in m["replacements"][:3]],
            })
    with open(out_md, "w", encoding="utf-8", newline="\n") as f:
        f.write(f"# LanguageTool on {book}\n\n{len(seen)} distinct lines, {len(flags)} flags.\n\n")
        for x in flags:
            f.write(f"- {x['keys'][0]} ({x['rule']}): {x['message']}\n  - …{x['context']}… → {x['suggestions']}\n")
    if out_json:
        json.dump(flags, open(out_json, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(f"{len(seen)} lines, {len(flags)} flags")


if __name__ == "__main__":
    main()
