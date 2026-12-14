"""French prayers from Dom Guéranger's *L'Année liturgique* (public domain), found by their Latin.

`gueranger_columns.py` gives what the book prints in columns, French beside Latin; each pair is cut
into its texts (a text opens with a word in capitals, in both columns), and each Latin text of our
Propers (a prayer: one spoken line before the conclusion) is looked for among the book's Latin texts
by its words. Where the book has it, its French is taken, mended (lines joined, the opening's capitals,
the conclusion left out: ours is added) and kept only if every word is a French word we know (DO's,
Glaire's, the Ordinary's); where the book prints the prayer more than once, the cleanest copy.

    python -P tools/ocr/gueranger_match.py PAIRS.jsonl GLAIRE_DIR OUT.json REPORT.md

OUT is `tools/data/translations/fr.gueranger.json` (a book's file, `_source` naming it).
"""
import glob
import json
import os
import re
import sys
import unicodedata
from collections import Counter, defaultdict

SOURCE = "L’Année liturgique de Dom Guéranger"
REVIEW = "tools/data/translations/fr.gueranger-review.json"
DO_FRENCH = ".cache/divinum-officium/web/www/missa/Francais"


def ours(source):
    """Whether a section's source is this book (under any spelling of its name an import has used)."""
    return source is not None and "Guéranger" in source
TO_READ = ".cache/gueranger/to_read.json"
# The texts found with words to mend (by the Latin's spoken lines): read with the others, mended by
# hand in the review.
FLAGGED = {}
PRAYERS = re.compile(r"^(Commemoratio )?(Oratio|Secreta|Postcommunio)(L\d+)?$|^Oratio super populum$")


def plain(s):
    s = unicodedata.normalize("NFD", s.lower().replace("æ", "ae").replace("œ", "oe").replace("ǽ", "ae"))
    return "".join(c for c in s if unicodedata.category(c) != "Mn").replace("j", "i").replace("v", "u")


def grams(text):
    t = re.sub(r"[^a-z]", "", plain(text))
    return {t[i:i + 3] for i in range(len(t) - 2)}


DROP = re.compile(r"^[A-ZÀ-ÝŒÆX.'’^]{1,4}$")


def tidy(lines):
    """A text's lines with the book's drop capital put back on its word ("HX.C" then "ne, potenti"; "ue
    ces mystères" and "Q purifiés"), and a heading the columns cut in two left out ("De la Sainte"
    before "Daignez, Seigneur")."""
    lines = [l.strip() for l in lines if l.strip()]
    cap = None
    rest = []
    for i, l in enumerate(lines):
        if DROP.match(l) and i < 4:
            cap = cap or l
            continue
        m = re.match(r"^([A-ZÀ-ÝŒ])\s+(?=[a-zà-ÿ])", l)
        if m and i < 4 and rest and rest[0][:1].islower():
            cap = cap or m[1]
            l = l[m.end():]
        rest.append(l)
    # The line beside the drop capital is read after the one below it: the text's first line is the
    # one opening with its word in capitals.
    for k in range(1, min(3, len(rest))):
        if capsy(rest[k]) and not capsy(rest[0]):
            rest.insert(0, rest.pop(k))
            break
    while len(rest) > 1 and rest[0][:1].isupper() and not re.search(r"[-,;:.!?]$", rest[0]) and rest[1][:1].isupper() and len(rest[0]) < 30:
        rest = rest[1:]
    if cap and rest and rest[0][:1].islower():
        letter = cap.replace("X", "Æ").replace(".", "").replace("^", "")
        if rest[0].startswith("ne,") or len(letter) > 1:
            pass
        rest[0] = letter[:1] + rest[0] if len(letter) == 1 else letter + " " + rest[0]
    return rest


def stems(text):
    return [w[:5] for w in re.findall(r"[a-z]{3,}", plain(text))]


CONCLUSION_LA = re.compile(r"\b(Per\s+(eumdem\s+)?Domin|Qui\s+(tecum|vivis)|Per\s+omnia\s+saecula)", re.I)


def capsy(line):
    """A line that opens a text: its first word in capitals (the book's way), drop capital and all."""
    m = re.match(r"^\W{0,2}([A-Za-zÀ-ÿŒœÆæ'’]{2,})", line)
    if not m:
        return False
    w = m[1]
    letters = [c for c in w if c.isalpha()]
    return len(letters) >= 3 and sum(c.isupper() for c in letters) >= len(letters) * 0.7


def split(lines, caps=True):
    """A column's lines cut into texts: after a prayer's "Amen.", and (with [caps]) before a line
    opening with a word in capitals."""
    out = []
    after_amen = False
    for line in lines:
        if not out or after_amen or (caps and capsy(line)):
            out.append([])
        out[-1].append(line)
        after_amen = bool(re.search(r"\bA\s?-?\s?men\.?\W*$", line))
    return out


def texts(pairs):
    """The book's texts: (latin lines, french lines, where)."""
    for it in pairs:
        if it["kind"] != "pair" or not it["la"] or not it["fr"]:
            continue
        where = f"{it['vol']}:{it['page']}"
        for caps in (True, False):
            la, fr = split(it["la"], caps), split(it["fr"], caps)
            if len(la) == len(fr):
                yield from ((a, b, where) for a, b in zip(la, fr))
                break
        else:
            yield it["la"], it["fr"], where


def records(lang):
    lines = open(f"app/assets/data/propers.{lang}.jsonl", encoding="utf-8").read().split("\n")
    head = json.loads(lines[0])
    recs = [json.loads(l) for l in lines[1:] if l]
    return {(f, s): recs[i] for f, e in head["files"].items() for s, i in e.get("sections", {}).items()}


WORD = re.compile(r"[A-Za-zÀ-ÿŒœÆæ]+(?:[-'’][A-Za-zÀ-ÿŒœÆæ]+)*")


def vocabulary(glaire):
    words = Counter()
    def add(text):
        for w in re.findall(r"[A-Za-zÀ-ÿŒœÆæ]+", text):
            words[w.lower()] += 1
    # DO's French files and this missal's own, not the imported data: what the matcher finds must not
    # depend on the last import (which holds this book's texts in place of DO's).
    for root in (DO_FRENCH, "tools/data/do/missa/Francais"):
        for f in glob.glob(f"{root}/**/*.txt", recursive=True):
            add(open(f, encoding="utf-8", errors="replace").read())
    for f in glob.glob("tools/data/translations/fr*.json"):
        if "gueranger" not in f:
            add(open(f, encoding="utf-8").read())
    for f in glob.glob(f"{glaire}/*.usfm") + glob.glob(f"{glaire}/*.SFM"):
        add(re.sub(r"\\\w+\*?", " ", open(f, encoding="utf-8").read()))
    return words


class Known:
    """Words we know: DO's French, Glaire's, the Ordinary's, and Hunspell's French dictionary
    (`.cache/dict/fr.*`, dictionary-fr 3.0.0; used to check, never shipped)."""

    def __init__(self, counts):
        from spylls.hunspell import Dictionary
        self.counts = counts
        self.words = set(counts)
        self.dict = Dictionary.from_files(".cache/dict/fr")
        self.cache = {}

    def __contains__(self, w):
        w = w.lower()
        if w in self.words:
            return True
        if w not in self.cache:
            self.cache[w] = len(w) > 1 and self.dict.lookup(w)
        return self.cache[w]


def join(lines, known):
    """The column's lines as one text: a word cut at a line's end joined (with its hyphen kept where
    the hyphen is the word's: "Jésus-Christ", "vous-mêmes")."""
    out = ""
    for line in lines:
        line = line.strip()
        if out.endswith("-"):
            a = re.search(r"([A-Za-zÀ-ÿŒœ]+)-$", out)
            b = re.match(r"([A-Za-zÀ-ÿŒœ]+)", line)
            if a and b and (a[1] + b[1]).lower() not in known and f"{a[1]}-{b[1]}".lower() in known_compounds:
                out += line
            elif a and b and b[1][0].isupper() and (a[1] + b[1]).lower() not in known:
                out += line
            else:
                out = out[:-1] + line
        else:
            out += (" " if out else "") + line
    return out


known_compounds = set()

# The conclusion as the book prints it (ours is added), its first word often damaged by the scan
# ("Far notre Seigneur", "Par.Îésus-Christ", "ar Jésus-Christ", "Par Je-"); cut only near the end.
FR_CONCLUSION = re.compile(
    r"[\s.,;:]*(?<![\w’'])(?:[PF]?ar\W*(?:le\s+même\s+)?(?:[JÎI]\W*[ée]s|J\.-C|notre\s+Seigneur|N\.-S)|"
    r"vous\s+qui(?:,?\s+étant\s+Dieu,?)?\s+viv|qui(?:,?\s+étant\s+Dieu,?)?\s+vit\s+et\s+r|Ainsi\s+soit-il|A\W?men\b)",
    re.I)


def cut_conclusion(t):
    """[t] without the book's conclusion: from where it starts in the text's last part ("Par
    Jésus-Christ notre Seigneur. Amen.": from "Par")."""
    for m in FR_CONCLUSION.finditer(t):
        if m.start() > len(t) * 0.4 and len(t) - m.end() < 120:
            return t[:m.start()].rstrip(" ,;:")
    return t


ACCENTS = {"e": "eéèê", "é": "eéèê", "è": "eéèê", "ê": "eéèê", "a": "aàâ", "á": "aàâ", "à": "aàâ", "â": "aàâ",
           "i": "iîï", "î": "iîï", "o": "oô", "ô": "oô", "u": "uûù", "û": "uûù", "ù": "uûù"}


def likely(cands, known):
    """The one known word of [cands], or the commonest if far commoner than the next (DO's and
    Glaire's counts)."""
    good = [c for c in dict.fromkeys(cands) if c in known]
    if len(good) == 1:
        return good[0]
    if good:
        n = sorted(((known.counts.get(c.lower(), 0), c) for c in good), reverse=True)
        if n[0][0] >= 5 * max(n[1][0], 1):
            return n[0][1]
    return None


def respell(t, known):
    """Words the OCR misreads mended where one known word is meant: an accent read wrong ("méme",
    "Páque"), and the drop capital lost from the first word ("Aites", "ECEVEZ") or read apart ("H
    ECEVEZ"); anything else is left for problems() to report."""
    words = t.split(" ")
    # The drop capital: a letter alone before the first word, or lost.
    if len(words) > 1 and re.fullmatch(r"[A-ZÀ-Ý]", words[0]) and words[0] not in "AÀYÔO":
        words = [words[0] + words[1].lower()] + words[2:]
    m = re.match(r"^(\W*)([A-Za-zÀ-ÿ]+)(.*)$", words[0])
    if m and m[2] not in known:
        w = m[2][0] + m[2][1:].lower() if m[2].isupper() else m[2]
        fixed = likely([w] + [c + w.lower() for c in "ABCDEFGHIJLMNOPQRSTUV"], known)
        if fixed:
            fixed = fixed[0].upper() + fixed[1:]
            words[0] = m[1] + fixed + m[3]
    out = []
    for word in words:
        m = re.match(r"^(\W*)([A-Za-zÀ-ÿ]+)(.*)$", word)
        if m and m[2] not in known:
            w = m[2]
            cands = [w[:i] + v + w[i + 1:] for i, c in enumerate(w) if c.lower() in ACCENTS for v in ACCENTS[c.lower()]]
            cands += [w[:i] + v + w[j + 1:] for i, c in enumerate(w) if c.lower() in ACCENTS
                      for j, d in enumerate(w) if j > i and d.lower() in ACCENTS
                      for v in [ACCENTS[c.lower()][k] + w[i + 1:j] + ACCENTS[d.lower()][l]
                                for k in range(len(ACCENTS[c.lower()])) for l in range(len(ACCENTS[d.lower()]))]]
            fixed = likely(cands, known)
            if fixed:
                word = m[1] + fixed + m[3]
        out.append(word)
    return " ".join(out)


def problems(t, known):
    """The words of [t] we do not know, OCR debris, a word lost (", ,"), a word in capitals left
    inside (lines out of order)."""
    out = [w for w in re.findall(r"[A-Za-zÀ-ÿŒœ]+", t) if w not in known]
    out += re.findall(r"\S*[()\[\]^*|\d\/<>{}_]\S*", t)
    out += re.findall(r"[,;:.]\s*[,;:]", t)
    # A conclusion woven into the sentence ("au moyen de l’Avènement de celui qui vit et règne"):
    # mended by hand.
    out += re.findall(r"\b(?:celui|lui) qui (?:vit|règne)\b", t)
    out += re.findall(r"\b[A-ZÀ-ÝŒ]{3,}\b", t[1:])
    # A letter alone (a drop capital whose word was lost: "J tous les accents").
    out += [c for c in re.findall(r"(?<![\w’'])([^\W\d_])(?=[\s,.;:!?]|$)", t) if c not in "aàyôoAÀYÔO"]
    return out


def mend(text, known):
    """The book's French as ours writes it, and the words it does not know."""
    t = text.replace("'", "’").replace("■", " ").replace("•", " ").replace("|", " ")
    t = re.sub(r"\s+", " ", t).strip()
    # The opening: "O DIEU", read "ODlEU", "ODiEU 1 qui"; a word in capitals in sentence case.
    t = re.sub(r"^\W*O\s*D[IiLl1]EU\s*[1!l]?\s*", "Ô Dieu, ", t)
    t = re.sub(r"^Ô Dieu, ,", "Ô Dieu,", t)
    m = re.match(r"^([A-ZÀ-ÝŒ][A-ZÀ-ÝŒ’-]{1,})(\b|$)", t)
    if m and len(m[1]) > 1:
        w = m[1]
        t = w[0] + w[1:].lower() + t[len(w):]
    t = cut_conclusion(t).strip()
    t = re.sub(r"^(Prions|Oremus)\s*[.,]\s*", "", t)
    t = re.sub(r"^O\b", "Ô", t)
    t = re.sub(r"^Ô (Dieu|Seigneur)\s*!\s*(qui|dont)\b", r"Ô \1, \2", t)
    # A comma read as a stop before the vocative: "s’il vous plaît. Seigneur, votre grâce".
    t = re.sub(r"\.\s+(Seigneur|ô Dieu|Dieu tout-puissant|Dieu éternel)(?=\s*[,;:])", r", \1", t)
    if t[:1].islower():
        t = t[0].upper() + t[1:]
    t = re.sub(r"\s+([,.])", r"\1", t)
    t = re.sub(r"\s*([:;!?])\s*", r" \1 ", t).strip()
    t = re.sub(r"\s+", " ", t)
    t = re.sub(r"\bEglise", "Église", t)
    t = re.sub(r"\bEsprit", "Esprit", t)
    if t and t[-1] not in ".!?":
        t = t.rstrip(" ,;:") + "."
    t = respell(t, known)
    t = respell(t, known)
    return t, problems(t, known)


NOT_NAMES = set("deus domine dominus iesu iesus christe christi christus spiritus sancti sancte sancta ecclesia ecclesiam ecclesiae pater patris filii filius tuus maiestas trinitas unigenitus virgo virginis genitrix dei per qui quae quod ut et omnipotens sempiterne praesta concede".split())


def names_agree(target, book):
    """The Saints our Latin names, also in the book's Latin (Joseph's prayer is not Thomas's)."""
    words = re.findall(r"[A-ZÁÉÍÓÚÆŒ][a-záéíóúæœǽ]+", target)[1:]
    b = re.sub(r"[^a-z]", "", plain(book))
    for w in words:
        p = plain(w)
        if p in NOT_NAMES or len(p) < 4:
            continue
        if p[:4] not in b:
            return False
    return True


def repair(text, other, known):
    """[text]'s unknown words replaced by the words [other] has in their place, where those are known
    (two copies of one translation, read apart)."""
    import difflib
    a, b = text.split(" "), other.split(" ")
    out = list(a)
    sm = difflib.SequenceMatcher(a=[plain(w) for w in a], b=[plain(w) for w in b], autojunk=False)
    for op, i1, i2, j1, j2 in sm.get_opcodes():
        if op != "replace":
            continue
        bad = any(re.sub(r"\W", "", w) and any(x not in known for x in re.findall(r"[A-Za-zÀ-ÿŒœ]+", w)) for w in a[i1:i2])
        good = all(x in known for w in b[j1:j2] for x in re.findall(r"[A-Za-zÀ-ÿŒœ]+", w))
        if bad and good and abs((i2 - i1) - (j2 - j1)) <= 1:
            out[i1:i2] = b[j1:j2] + [""] * 0
            return repair(" ".join(out[:i1] + b[j1:j2] + a[i2:]), other, known) if out != a else text
    return text


CHANTS_RE = re.compile(r"^(Introitus|Graduale|Tractus|Offertorium|Communio|Sequentia)[A-Z]?(L\d+)?$")
# A verse's mark as the book prints it and as the scans read it: "V.", "Ps.", "℣.", "Vf.", "y.".
VERSE = re.compile(r"(?:(?<=\s)|^)(?:[VṼ℣][f/]?\s?[.,]|Ps\s?\.|Y\s?\.|y\s?\.)\s+(?=\S)")
GLORIA_LA = re.compile(r"\s*Gloria\s+Patri\b.*$", re.S)
GLORIA_FR = re.compile(r"\s*Gloire\s+au\s+P[èeé]re\b.*$", re.S)


def verses(text, gloria):
    """A chant's verses: cut at the book's marks, the Introit's "Gloria Patri" and the repeated
    antiphon's first words left out."""
    text = gloria.sub("", text)
    return [v.strip() for v in VERSE.split(text) if v.strip()]


def unmark(s):
    return re.sub(r"[⦅⦆]", "", s)


def chants(book, index, book_stems, latin, french, known):
    """The chants (Introit, Gradual, Alleluia, Tract, Offertory, Communion, Sequence): each part of our
    block (between its separators) found by its Latin among the book's texts, then verse by verse."""
    found, held = {}, []
    done = {}
    for key, rec in latin.items():
        f, s = key
        if not CHANTS_RE.match(s):
            continue
        fr = french.get(key)
        if fr is not None and fr.get("s") is not None and not ours(fr.get("s")):
            continue
        # The parts (Gradual, Tract) and their spoken lines.
        parts, cur = [], []
        for kind, text in rec["l"]:
            if kind == "separator":
                parts.append(cur)
                cur = []
            elif kind in ("text", "versicle"):
                cur.append(text)
        parts.append(cur)
        parts = [p for p in parts if p]
        sig = json.dumps(parts, ensure_ascii=False)
        if sig in done:
            if done[sig] is not None:
                found[f"{f} [{s}]"] = done[sig]
            continue
        done[sig] = None
        lines_fr, problem = [], None
        for part in parts:
            # A line said again (the Introit's antiphon) is translated once.
            uniq = []
            for l in part:
                if l not in uniq:
                    uniq.append(l)
            a = grams(unmark(" ".join(uniq)))
            votes = Counter(i for g in a for i in index[g])
            best = None
            for i, n in votes.most_common(40):
                la_lines, fr_lines, where = book[i]
                la_text = re.sub(r"-\s+", "", " ".join(tidy(la_lines)))
                la_v = verses(la_text, GLORIA_LA)
                b = grams(" ".join(la_v))
                if n / len(a) < 0.8 or len(a & b) / max(len(b), 1) < 0.75:
                    continue
                fr_text = join(tidy(fr_lines), known)
                fr_v = verses(fr_text, GLORIA_FR)
                if len(la_v) != len(uniq) or len(fr_v) != len(uniq):
                    continue
                if any(len(grams(unmark(u)) & grams(v)) / max(len(grams(unmark(u))), 1) < 0.6 for u, v in zip(uniq, la_v)):
                    continue
                mended = [mend_chant(v, known) for v in fr_v]
                bad = [w for _, u in mended for w in u]
                score = min(len(a & b) / len(a), len(a & b) / max(len(b), 1))
                # The cleanest copy, then the closest Latin, then the longest French (a copy that
                # lost its first words to the drop capital is shorter).
                verses_fr = [t for t, _ in mended]
                cand = (len(bad), -round(score, 2), -sum(map(len, verses_fr)), verses_fr, bad, where)
                if best is None or cand[:3] < best[:3]:
                    best = cand
            if best is None:
                problem = "not found"
                break
            if best[0]:
                held.append((f, s, " / ".join(uniq), " / ".join(best[3]), best[4], best[5]))
                FLAGGED[" / ".join(l for p in parts for l in p)] = best[4]
            by = dict(zip(uniq, best[3]))
            lines_fr += [by[l] for l in part]
        if problem is None:
            done[sig] = lines_fr
            found[f"{f} [{s}]"] = lines_fr
    return found, held


def mend_chant(text, known):
    """A verse of a chant as ours writes it (no conclusion to cut)."""
    t = text.replace("'", "’").replace("■", " ").replace("•", " ")
    t = re.sub(r"\s+", " ", t).strip()
    m = re.match(r"^([A-ZÀ-ÝŒ][A-ZÀ-ÝŒ’-]{1,})(\b|$)", t)
    if m and len(m[1]) > 1:
        t = m[1][0] + m[1][1:].lower() + t[len(m[1]):]
    t = re.sub(r"\s+([,.])", r"\1", t)
    t = re.sub(r"\s*([:;!?])\s*", r" \1 ", t).strip()
    t = re.sub(r"\s+", " ", t)
    t = re.sub(r"\bEglise", "Église", t)
    if t and t[-1] not in ".!?":
        t = t.rstrip(" ,;:") + "."
    if t[:1].islower():
        t = t[0].upper() + t[1:]
    t = respell(t, known)
    return t, problems(t, known)


def main():
    glaire, out_path, report_path = sys.argv[1:4]
    known = vocabulary(glaire)
    known_set = Known(known)
    for root in (DO_FRENCH, "tools/data/do/missa/Francais"):
        for f in glob.glob(f"{root}/**/*.txt", recursive=True):
            for w in re.findall(r"[A-Za-zÀ-ÿ]+-[A-Za-zÀ-ÿ]+", open(f, encoding="utf-8", errors="replace").read()):
                known_compounds.add(w.lower())
    # The book as Tesseract reads it and as its text layer does: two copies of each text.
    pairs = [json.loads(l) for path in sys.argv[4:] for l in open(path, encoding="utf-8")]
    book = list(texts(pairs))
    index = defaultdict(set)
    book_stems = []
    book_latin = []
    for i, (la, fr, where) in enumerate(book):
        text = re.sub(r"-\s+", "", " ".join(tidy(la)))
        cut = CONCLUSION_LA.search(text)
        s = grams(text[: cut.start()] if cut else text)
        book_stems.append(s)
        book_latin.append(text)
        for w in s:
            index[w].add(i)
    latin, french = records("la"), records("fr")
    found, held, missing = {}, [], []
    seen_latin = {}
    targets, book_best = [], {}
    for key, rec in latin.items():
        f, s = key
        if not PRAYERS.match(s):
            continue
        fr = french.get(key)
        # Only DO's French is replaced (not Glaire's or this missal's own); every Latin prayer competes
        # for the book's texts.
        wanted = fr is None or fr.get("s") is None or ours(fr.get("s"))
        spoken = [t for k, t in rec["l"][: len(rec["l"]) - rec.get("c", 0)] if k == "text"]
        if len(spoken) != 1 or len(rec["l"]) - rec.get("c", 0) != 1:
            continue
        lat = spoken[0]
        a = grams(lat)
        votes = Counter(i for w in a for i in index[w])
        cands = []
        for i, n in votes.most_common(40):
            b = book_stems[i]
            score = min(n / len(a), n / max(len(b), 1))
            if n / len(a) >= 0.8 and n / max(len(b), 1) >= 0.7 and names_agree(lat, book_latin[i]):
                cands.append((score, i))
        targets.append((key, lat, cands, wanted))
        for score, i in cands:
            book_best[i] = max(book_best.get(i, 0), score)
    for key, lat, cands, wanted in targets:
        f, s = key
        if not wanted:
            continue
        if lat in seen_latin:
            r = seen_latin[lat]
            if r is not None:
                found[f"{f} [{s}]"] = r
            continue
        # A book text another of our Latin texts fits better is that one's (two prayers alike but a
        # word: Easter's "Spiritum nobis… paschalibus" and Friday's "… uno cælesti pane").
        cands = [(sc, i) for sc, i in cands if sc >= book_best[i] - 0.02]
        top = max((sc for sc, _ in cands), default=0)
        cands = [i for sc, i in cands if sc >= top - 0.04]
        copies = []
        for i in cands:
            la_lines, fr_lines, where = book[i]
            t, unknown = mend(join(tidy(fr_lines), known_set), known_set)
            ratio = len(t) / max(len(lat), 1)
            if 0.8 < ratio < 2.2:
                copies.append((len(unknown), -len(t), t, unknown, where))
        copies.sort(key=lambda c: c[:2])
        best = None
        if copies:
            n, l, t, unknown, where = copies[0]
            # A word one copy misreads, as another copy reads it (the same place, a known word).
            for other in copies[1:]:
                if not unknown:
                    break
                t = repair(t, other[2], known_set)
                unknown = problems(t, known_set)
            best = (len(unknown), -len(t), t, unknown, where)
        if best is None:
            seen_latin[lat] = None
            missing.append((f, s, lat))
            json.dump(missing, open(".cache/gueranger/missing.json", "w", encoding="utf-8"), ensure_ascii=False)
            continue
        _, _, t, unknown, where = best
        if unknown:
            held.append((f, s, lat, t, unknown, where))
            # Read and mended by hand, if it can be (`fr.gueranger-review.json`).
            FLAGGED[lat] = unknown
        seen_latin[lat] = [t]
        found[f"{f} [{s}]"] = [t]
    chant_found, chant_held = chants(book, index, book_stems, latin, french, known_set)
    found.update(chant_found)
    held += chant_held
    # Each text read against its Latin (`fr.gueranger-review.json`: the Latin's spoken lines →
    # {"read": the French as found, "fr": as it is to be shown} or {"read", "reject": why}); one not
    # read yet is held back and written to TO_READ for reading. Once read, the text as shown stands for
    # its Latin even if a later run reads the scans otherwise (another copy, more volumes): it is the
    # book's text, mended by hand, not the OCR's.
    review_path = REVIEW
    review = json.load(open(review_path, encoding="utf-8")) if os.path.exists(review_path) else {}
    shown, to_read, unread = {}, {}, 0
    for k, lines in found.items():
        f, s = re.match(r"^(\S+) \[(.+)\]$", k).groups()
        rec = latin[(f, s)]
        body = rec["l"][: len(rec["l"]) - rec.get("c", 0)]
        la = " / ".join(t for kind, t in body if kind in ("text", "versicle"))
        r = review.get(la)
        if r:
            if "fr" in r:
                shown[k] = r["fr"]
            continue
        unread += 1
        entry = to_read.setdefault(la, {"la": la, "read": lines, "keys": [], "problems": FLAGGED.get(la, [])})
        entry["keys"].append(k)
    json.dump(list(to_read.values()), open(TO_READ, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(f"read and kept {len(shown)}, to read {len(to_read)} texts ({unread} sections)")
    found = shown
    out = {"_source": SOURCE, "_note": "Found in the book by tools/ocr/gueranger_match.py and read against the "
           "Latin (fr.gueranger-review.json); do not edit by hand."}
    out.update(sorted(found.items()))
    json.dump(out, open(out_path, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)
    with open(report_path, "w", encoding="utf-8", newline="\n") as r:
        r.write(f"# Guéranger: prayers found\n\nTaken: {len(found)} sections; held back (unknown words): {len(held)}; "
                f"not in the book: {len(missing)}.\n\n## Held back\n\n")
        for f, s, lat, t, unknown, where in held:
            r.write(f"- {f} [{s}] ({where}): {', '.join(unknown)}\n  - {t}\n")
    print(f"taken {len(found)}, held {len(held)}, missing {len(missing)}")


if __name__ == "__main__":
    main()
