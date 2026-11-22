"""The Spanish of Pulido y Espinosa's Misal Romano (1851) for the Propers the app has no Spanish for.

From the OCR of tools/ocr/scan_ocr.py (.cache/espinosa/pNNNN.txt): the pages joined (running heads
dropped, words broken at a line's end joined), cut into Masses at their titles and into parts at
their headings ("Introito", "Oracion", "Oracion secreta", "Epístola", "Gradual", "Ofertorio",
"Comunion"...). Each missing section (docs/translation-gaps/es.csv) is looked for among the parts of
its kind: the part whose content words agree best with another Spanish translation of the same Latin
(DO's, before its Spanish from Lefebvre's missals was left out; used to find the text, never shown)
is taken if it agrees well enough and clearly better than the next. Its OCR slips are mended against
the known Spanish words (one letter off a word, with a clear winner), its 1851 spelling put in
today's (accents by the commonest spelling of the word), and it is kept only if then every word is
known. Writes tools/data/translations/es.pulido1851.json (read by the importer, credited to the
book) and docs/checks/spanish-pulido.md (what was taken, what was held back and why). Run from the
repository root:

    python tools/ocr/pulido_match.py
"""
import collections
import glob
import json
import os
import re
import sys
import unicodedata

PAGES = ".cache/espinosa"
OLD_SPANISH = ".cache/espinosa/propers_es_old.jsonl"   # DO's Spanish before the exclusion: to match only
LATIN = "app/assets/data/propers.la.jsonl"
GAPS = "docs/translation-gaps/es.csv"
OUT = "tools/data/translations/es.pulido1851.json"
REPORT = "docs/checks/spanish-pulido.md"
SOURCE = "Misal romano de Pulido y Espinosa (1851)"

WORD = re.compile(r"[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+")


def plain(w):
    w = unicodedata.normalize("NFD", w.lower())
    return "".join(c for c in w if unicodedata.category(c) != "Mn")


# --- the book: pages joined, cut into headed parts -------------------------------------------------

HEADINGS = [
    # (kind, pattern at a line's start); the order matters: "Oracion secreta" before "Oracion".
    # Pulido writes them in full; the Eucologio in capitals, or shortened ("Secr.", "Com.").
    ("Secreta", r"(?:Oraci[oó]n\s+)?[SsBb]ecreta|[UuOo0]raci[oó]n\s+secreta|Secreta|SECRETA|Secr(?=\.)"),
    ("Postcommunio", r"Post[\s-]?comuni[oó]n|[OoUu0Q]raci[oó]n\s+despu[eé]s\s+de\s+la\s+comuni[oó]n|"
                     r"Despu[eé]s\s+de\s+la\s+Com(?:uni[oó]n|(?=\.))|POST-?COMMUNIO|POS(?:T)?COMUNI[OÓ]N"),
    ("Commemoratio", r"Conmemoraci[oó]n|Commemoraci[oó]n|De\s+Santa\s+Mar[ií]a(?=\.)"),
    ("Oratio", r"[OoUu0Q]raci[oó]n(?:es)?|Segunda\s+oraci[oó]n|Tercera\s+oraci[oó]n|ORACI[OÓ]N"),
    ("Introitus", r"Intro[iíl]to|INTR[OÓ]ITO"),
    ("Graduale", r"Gradual|GRADUAL|Grad(?=\.)"),
    ("Tractus", r"Tracto|Tract[oa]|TRACTO|Tract(?=\.)"),
    ("Sequentia", r"Secuencia|Prosa|SECUENCIA"),
    ("Offertorium", r"Ofertorio|Ofertor[il]o|OFERTORIO|Ofert(?=\.)"),
    ("Communio", r"Comuni[oó]n|COMUNI[OÓ]N|Com(?=\.)"),
    ("Lectio", r"Ep[ií]stola|Lecci[oó]n|Leccion|EP[IÍ]STOLA|LECCI[OÓ]N"),
    ("Evangelium", r"Evangelio|Erangelio|Evangel[il]o|EVANGELIO"),
    ("Prefatio", r"Prefacio|PREFACIO"),
    # A rubric of the book ends the text before it.
    ("Rubric", r"Despu[eé]s\s+(?:se\s+dice|Pro)\b|Despues\s+se\s+dice"),
]
HEADING = re.compile(
    r"^\W{0,4}(" + "|".join(f"(?P<{k}>{p})" for k, p in HEADINGS) + r")\b\.?[:,]?\s*(?P<rest>.*)$")
RUNNING_HEAD = re.compile(r"^\W*\d{1,4}\W*[A-ZÁÉÍÓÚÑ .,]{3,}\W*$|^\W*[A-ZÁÉÍÓÚÑ .,]{3,}\W*\d{1,4}\W*$")
TITLE = re.compile(r"^\W{0,4}(MISA|DOMINGO|PRIMER|SEGUND|TERCER|CUART|QUINT|SEXT|FERIA|DIA|VIGILIA|LA |EL |SAN |SANTA |SANTOS |NUESTRA |"
                   r"OCTAVA|MI[EÉ]RCOLES|JUEVES|VIERNES|S[AÁ]BADO|LUNES|MARTES|EN |FIESTA|COMUN)"
                   r"[A-ZÁÉÍÓÚÑ ,.'0-9-]{4,}$")


def book_lines():
    """The book's lines, page after page, without running heads; with each line's page."""
    out = []
    for path in sorted(glob.glob(os.path.join(PAGES, "p[0-9][0-9][0-9][0-9].txt"))):
        page = int(os.path.basename(path)[1:5])
        lines = [l.rstrip() for l in open(path, encoding="utf-8")]
        lines = [l for l in lines if l.strip()]
        if lines and RUNNING_HEAD.match(lines[0].strip()):
            lines = lines[1:]
        out.extend((page, l) for l in lines)
    return out


def joined(lines):
    """Lines into running text: a word broken at a line's end ("ale-" "luya") joined."""
    text = ""
    for l in lines:
        l = l.strip()
        if text.endswith("-") and l[:1].islower():
            text = text[:-1] + l
        else:
            text = (text + " " + l).strip()
    return re.sub(r"\s+", " ", text)


def parts():
    """The book's headed parts: kind, the Mass title before it, its page, its text."""
    out, title, kind, page, buf = [], "", None, 0, []

    def close():
        if kind and buf:
            out.append({"kind": kind, "title": title, "page": page, "text": joined(buf)})

    for pg, line in book_lines():
        s = line.strip()
        if TITLE.match(s) and len(s) < 70:
            close()
            # A Mass's Introit often follows its title with no heading.
            title, kind, page, buf = s, "Introitus", pg, []
            continue
        m = HEADING.match(s)
        if m:
            close()
            kind = next(k for k, _ in HEADINGS if m.group(k))
            rest = m.group("rest") or ""
            # A heading's tail naming whose it is ("Secreta de San Eusebio.", "despues de la comunion.").
            rest = re.sub(r"^(?:de\s+(?:la\s+|los\s+|las\s+|el\s+)?[A-ZÁÉÍÓÚÑS][^.]{0,45}|despu[eé]s\s+de\s+la\s+comuni[oó]n)\s*[.:]\s*",
                          "", rest)
            page, buf = pg, [rest] if rest else []
            continue
        buf.append(s)
    close()
    return out


# --- the words: known spellings, their frequency, mending ------------------------------------------

def vocabulary():
    """plain form -> Counter of its spellings, from the Spanish this project trusts and DO's (as words)."""
    files = glob.glob(".cache/bibles/spaScio/*.usfm") + [
        "app/assets/data/ordo.es.json", "app/assets/data/propers.es.jsonl",
        "tools/data/translations/es.json", OLD_SPANISH]
    for root in (".cache/divinum-officium/web/www/missa/Espanol", "tools/data/do/missa/Espanol"):
        for dp, _, fs in os.walk(root):
            files += [os.path.join(dp, f) for f in fs if f.endswith(".txt")]
    forms = collections.defaultdict(collections.Counter)
    for f in files:
        for w in WORD.findall(open(f, encoding="utf-8").read()):
            if len(w) > 1 or w.lower() in "ayoeu":
                forms[plain(w)][w.lower()] += 1
    # Words the scans read alike three times or more (this book's, and the two public-domain Spanish
    # missals'): real words, an OCR slip seldom repeats itself. They count as known, with a low weight,
    # but never give their spelling to a word the trusted texts know.
    # A scan repeats its own misreadings ("fodos" for "Todos" at an initial): a word counts only if two
    # of the three books read it, three times in all.
    books = {"pulido": glob.glob(os.path.join(PAGES, "p[0-9][0-9][0-9][0-9].txt"))}
    for name, root in (("eucologio", "data/sources/Eucologio romano; devocionario completo"),
                       ("fieles", "data/sources/El misal de los fieles")):
        books[name] = [os.path.join(dp, f) for dp, _, fs in os.walk(root) for f in fs if f.endswith(".txt")]
    counts, where = collections.Counter(), collections.defaultdict(set)
    for name, paths in books.items():
        for f in paths:
            for w in WORD.findall(open(f, encoding="utf-8", errors="replace").read()):
                if len(w) > 3:
                    counts[plain(w)] += 1
                    where[plain(w)].add(name)
    global ATTESTED
    ATTESTED = {w for w, n in counts.items() if n >= 3 and len(where[w]) >= 2 and w not in forms}
    return forms


# Words only the scans attest: known when read so, never a repair's target or a spelling's model.
ATTESTED = set()


def merge_splits(text, forms):
    """Two pieces of one word the OCR split ("Jesucris to"), joined where they make a known word and
    one of them is not."""
    tokens = text.split(" ")
    out, i = [], 0
    while i < len(tokens):
        a = tokens[i]
        if i + 1 < len(tokens):
            b = tokens[i + 1]
            wa, wb = WORD.fullmatch(a.strip(".,;:")), WORD.fullmatch(b.rstrip(".,;:"))
            if wa and wb:
                joined_word = plain(a + b.rstrip(".,;:"))
                if joined_word in forms and (plain(a) not in forms or plain(b.rstrip(".,;:")) not in forms):
                    out.append(a + b)
                    i += 2
                    continue
        out.append(a)
        i += 1
    return " ".join(out)


def edits1(w):
    letters = "abcdefghijklmnopqrstuvwxyzñ"
    splits = [(w[:i], w[i:]) for i in range(len(w) + 1)]
    out = {a + b[1:] for a, b in splits if b}
    out |= {a + b[1] + b[0] + b[2:] for a, b in splits if len(b) > 1}
    out |= {a + c + b[1:] for a, b in splits if b for c in letters}
    out |= {a + c + b for a, b in splits for c in letters}
    # Two-letter misreadings of the scan: rn/m, cl/d, li/h, ii/u, in/m.
    for x, y in (("rn", "m"), ("m", "rn"), ("cl", "d"), ("d", "cl"), ("li", "h"), ("ii", "u"),
                 ("in", "m"), ("ni", "m"), ("vv", "w")):
        i = w.find(x)
        while i >= 0:
            out.add(w[:i] + y + w[i + len(x):])
            i = w.find(x, i + 1)
    return out


def total(counter):
    return sum(counter.values())


def mend(word, forms):
    """The known plain form of [word], or one letter off it with a clear winner; None if neither."""
    w = plain(word)
    if w in forms or w in ATTESTED:
        return w
    if len(w) < 4:
        return None  # too short to mend: one letter off is another word
    if w[1:] in forms and len(w) > 4 and w[0] in "mnrlh":
        return None  # a stray mark joined to a word ("mdios"): not to be mended into another ("medios")
    # Not a letter added or lost at the end: that changes the word's form (auxiliará/auxiliar).
    cands = sorted(((total(forms[c]), c) for c in edits1(w)
                    if c in forms and c != w[:-1] and w != c[:-1]), reverse=True)
    if not cands:
        return None
    if len(cands) == 1 or cands[0][0] >= 4 * cands[1][0]:
        return cands[0][1]
    return None


OLD_ACCENTS = {"á": "a", "é": "e", "ó": "o", "ú": "u", "fué": "fue", "dió": "dio", "vió": "vio",
               "fuí": "fui", "fé": "fe"}


def spell(word, form, forms):
    """[form] in today's spelling, with [word]'s capitals: as written if that is a known spelling
    (esta/está, solo/sólo stay as written), else its commonest spelling; the accents dropped in 1959
    (fué, dió, á) dropped."""
    written = word.lower()
    if form not in forms:
        return word  # attested by the scans only: as read
    if written in OLD_ACCENTS:
        best = OLD_ACCENTS[written]
    elif written in forms.get(form, {}):
        best = written
    else:
        best = forms[form].most_common(1)[0][0]
    if word.isupper() and len(word) > 1:
        return best.upper()
    if word[:1].isupper():
        return best[:1].upper() + best[1:]
    return best


def clean_text(text, forms):
    """[text] mended and in today's spelling; and the words that could not be mended."""
    bad = []

    def fix(m):
        word = m.group(0)
        if len(word) == 1 and word.lower() not in "ayoeuáéóú":
            return word
        form = mend(word, forms)
        if form is None:
            bad.append(word)
            return word
        return spell(word, form, forms)

    out = WORD.sub(fix, merge_splits(text, forms))
    out = re.sub(r"\s+([,.;:?!])", r"\1", out)
    out = re.sub(r"([¿¡])\s+", r"\1", out)
    return re.sub(r"\s+", " ", out).strip(), bad


# --- matching ---------------------------------------------------------------------------------------

STOP = set("""de la que el en y a los del se las por un para con no una su al lo como mas pero sus le ya o
este porque esta entre cuando muy sin sobre tambien me hasta hay donde quien desde todo nos durante
todos uno les ni contra otros ese eso ante ellos e esto mi antes algunos unos yo otro otras otra
tanto esa estos mucho quienes nada muchos cual poco ella estar estas algunas algo nosotros mis tu te ti
tus ellas nosotras vosotros vosotras os mio mia mios mias tuyo tuya suyo suya nuestro nuestra nuestros
nuestras vuestro vuestra vuestros vuestras esos esas estoy estamos estan sea sean seas fue son es ha
han he has hemos dios senor oh pues asi""".split())


def content(text, latin=False):
    words = [plain(w) for w in WORD.findall(text)]
    return {w[:5] for w in words if len(w) > 3 and (latin or w not in STOP)}


def dice(a, b):
    return 2 * len(a & b) / (len(a) + len(b)) if a and b else 0.0


ALLOWED = {
    "Oratio": {"Oratio", "Commemoratio", "Postcommunio"},
    "Secreta": {"Secreta", "Oratio", "Commemoratio"},
    "Postcommunio": {"Oratio", "Postcommunio", "Commemoratio"},
    "Introitus": {"Introitus"},
    "Graduale": {"Graduale", "Tractus"},
    "Tractus": {"Tractus", "Graduale"},
    "Offertorium": {"Offertorium"},
    "Communio": {"Communio"},
    "Sequentia": {"Sequentia", "Graduale"},
}


def gap_kind(section):
    s = section.replace("Commemoratio ", "")
    if s.startswith("Super populum"):
        return "Oratio"
    for k in ALLOWED:
        if s.startswith(k):
            return k
    return None


def read_store(path):
    lines = open(path, encoding="utf-8").read().split("\n")
    head = json.loads(lines[0])
    recs = [json.loads(l) for l in lines[1:] if l]

    def block(f, s):
        i = head["files"].get(f, {}).get("sections", {}).get(s)
        return recs[i] if i is not None else None
    return block


def spoken(rec):
    """The spoken lines of a record (no rubric, include or conclusion)."""
    lines = rec["l"][: len(rec["l"]) - (rec.get("c") or 0)]
    return [t for k, t in lines if k not in ("rubric", "include", "heading", "separator")]


REF = re.compile(r"\(\s*[\dA-Za-z][^()]{0,25}\)")
CONCLUSION = re.compile(
    r"\s*(?:Por\s+(?:el\s+mismo\s+|nuestro\s+|N\.\s*)?(?:Se[ñn]or\s+)?(?:nuestro\s+)?Jes[uú]|Por\s+Cristo|"
    r"Que\s+(?:vives|vive|contigo)|Quien\s+vive|Por\s+los\s+siglos)[^.]*?(?:etc)?\.?\W*$", re.I)


SHORT_OK = set("a y o e u de la el en al lo le se te me mi tu su no ya si ni os oh yo un es ha he da "
               "va vi ve fe n".split())


def scrub(text, forms):
    """The book's text without the scan's debris: stray marks, running heads (capitals) and page
    numbers caught in it, fragments that are no word; a word broken at a line's end joined."""
    text = re.sub(r"[|*«»“”\"`_~^\[\]{}<>•■□►]", " ", text)
    text = re.sub(r"^\W*despu[eé]s\s+de\s+la\s+comuni[oó]n\W*", "", text, flags=re.I)

    def join(m):
        w = m.group(1) + m.group(2)
        return w if plain(w) in forms else m.group(0)

    text = re.sub(r"([A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+)-\s+([a-záéíóúüñ]+)", join, text)
    out = []
    for tok in text.split():
        core = tok.strip(".,;:!?¿¡()'’-—")
        if not core:
            out.append(tok) if tok in (",", ";", ":", ".") else None
            continue
        if re.search(r"\d", core):
            continue  # a page number, a running head's
        if core.isupper() and (len(core) >= 3 or out):
            continue  # a running head's word (a two-letter one past the first word)
        if len(core) <= 2 and plain(core) not in SHORT_OK and core != "N":
            continue  # a fragment
        out.append(tok)
    text = " ".join(out)
    # Stray letters before the first word ("a e. ¡Rogámoste"), and a rubric of the book at the end.
    text = re.sub(r"^(?:\W*\b[a-záéíóúA-Z]{1,2}\b\W*){1,3}(?=[¡¿]?[A-ZÁÉÍÓÚÑ][a-záéíóúñ])", "", text)
    text = re.split(r"\s(?:Despu[eé]s\s+de\s+Septuag|Desde\s+Septuag|En\s+tiempo\s+pascual|"
                    r"[Ss]e\s+a[ñn]ade|[Ss]e\s+dice\b|Como\s+en\s+la\s+p[aá]g)", text)[0]
    text = re.sub(r"\s+([,.;:?!])", r"\1", text)
    text = re.sub(r"([,.;:])(?:\s*[,.;:])+", r"\1", text)
    text = re.sub(r"\(\s*[A-Za-z][a-z]{0,6}\.?\s*$", "", text)  # a reference cut off: "(Joan."
    return re.sub(r"\s+", " ", text).strip()


# A Common's wording that names whom it is for: in the Spanish only if the Latin has it too.
WHOSE = [(r"\bN\.", r"\bN\."), (r"v[ií]rgen", r"virg"), (r"m[aá]rtir", r"martyr"),
         (r"obispo|pont[ií]fice", r"pontif|episcop"), (r"confesor", r"confess")]


def whose_mismatch(spanish, latin):
    s, l = spanish.lower(), plain(latin)
    for es, la in WHOSE:
        if re.search(es, s if es != r"\bN\." else spanish) and not re.search(la, l if la != r"\bN\." else latin):
            return es
    return None


def halves_agree(text, ref):
    """Both halves of [text] mostly in [ref]'s content words: not a text that only begins alike."""
    words = [plain(w)[:5] for w in WORD.findall(text) if len(w) > 3 and plain(w) not in STOP]
    if len(words) < 6:
        return True
    half = len(words) // 2
    for part in (words[:half], words[half:]):
        if sum(w in ref for w in part) / len(part) < 0.35:
            return False
    return True


def shape(kind, text, n):
    """[text] as the [n] spoken lines its Latin has, or None."""
    text = REF.sub(" ", text)
    text = re.sub(r"\s*\betc\.?(?=\W|$)", "", text)
    text = re.sub(r"^\W*0\.?\s+", "Oh ", text)
    text = re.sub(r"\s+", " ", text).strip(" .,;:-—")
    if kind in ("Oratio", "Secreta", "Postcommunio"):
        m = CONCLUSION.search(text)
        if m and m.start() > len(text) * 0.5:
            text = text[: m.start()].rstrip(" ,;:")
        return [text + "."] if n == 1 and text else None
    if kind in ("Offertorium", "Communio"):
        return [text.rstrip(".") + "."] if n == 1 and text else None
    if kind == "Introitus":
        m = re.search(r"\s+(?:Ps|Psal|Psalm|Sal|Salm|Salmo)[\.,:;]?\s+", text)
        if not m:
            return None
        ant, rest = text[: m.start()].strip(" .,;:"), text[m.end():]
        g = re.search(r"\s+Gloria\s+(?:al\s+)?Pa", rest, re.I)
        verse = (rest[: g.start()] if g else rest).strip(" .,;:")
        if n == 3:
            return [ant + ".", verse + ".", ant + "."]
        if n == 2:
            return [ant + ".", verse + "."]
        return None
    if kind in ("Graduale", "Tractus", "Sequentia"):
        bits = [b.strip(" .,;:") for b in re.split(r"\s+(?:[VvYy\+]|℣)[\.,]\s+", text) if b.strip(" .,;:")]
        return [b + "." for b in bits] if len(bits) == n else None
    return None


def main():
    import csv
    forms = vocabulary()
    book = parts()
    latin_block = read_store(LATIN)
    old_block = read_store(OLD_SPANISH)
    rows = list(csv.reader(open(GAPS, encoding="utf-8")))[1:]
    taken, held = {}, []
    for group, f, section, _path, latin_begins, days, *_ in rows:
        kind = gap_kind(section)
        la = latin_block(f, section)
        if kind is None or la is None:
            held.append((f, section, "kind not handled yet", ""))
            continue
        n = len(spoken(la))
        old = old_block(f, section)
        ref = content(" ".join(spoken(old))) if old else None
        lat = content(" ".join(spoken(la)), latin=True)
        scored = []
        for i, p in enumerate(book):
            if p["kind"] not in ALLOWED[kind]:
                continue
            c, cl = content(p["text"]), content(p["text"], latin=True)
            # Agreement with the other Spanish (if any) and with the Latin by shared stems.
            score = (dice(c, ref) + 0.5 * dice(cl, lat)) if ref else dice(cl, lat) * 1.5
            scored.append((score, i, c))
        scored.sort(key=lambda x: -x[0])
        if not scored:
            held.append((f, section, "no part of its kind", ""))
            continue
        best, i, bc = scored[0]
        second = 0.0
        for s2, j, c2 in scored[1:]:
            # The same text printed again (a Common, a Requiem's chant in each Requiem Mass), its OCR
            # slips aside, is no rival.
            if dice(bc, c2) < 0.7:
                second = s2
                break
        need = 0.40 if ref else 0.55
        if best < need or best - second < 0.08:
            held.append((f, section, f"no clear match (best {best:.2f}, next {second:.2f})",
                         book[i]["text"][:100]))
            continue
        text = scrub(book[i]["text"], forms)
        if ref and not halves_agree(text, ref):
            held.append((f, section, "only part of it agrees (another text that begins alike?)", text[:100]))
            continue
        latin_text = " ".join(spoken(la))
        # About as long as the Latin (Spanish runs a little longer): not a shorter or another text.
        ratio = len(WORD.findall(text)) / max(len(WORD.findall(latin_text)), 1)
        if not 0.95 <= ratio <= 2.3:
            held.append((f, section, f"length unlike the Latin's ({ratio:.2f} of it)", text[:100]))
            continue
        who = whose_mismatch(text, latin_text)
        if who:
            held.append((f, section, f"another Saint's text ({who} not in the Latin)", text[:100]))
            continue
        lines = shape(kind, text, n)
        if lines is None:
            held.append((f, section, f"does not fit its {n} lines", book[i]["text"][:100]))
            continue
        cleaned, bad = [], []
        for l in lines:
            t, b = clean_text(l, forms)
            cleaned.append(t)
            bad += b
        if bad:
            held.append((f, section, "unknown words: " + ", ".join(sorted(set(bad))[:6]), cleaned[0][:100]))
            continue
        taken[f"{f} [{section}]"] = {"lines": cleaned, "page": book[i]["page"], "score": round(best, 2)}
    with open(OUT, "w", encoding="utf-8") as out:
        json.dump({"_source": SOURCE,
                   "_note": "Taken from the OCR of the book by tools/ocr/pulido_match.py; do not edit by hand.",
                   **{k: v["lines"] for k, v in sorted(taken.items())}}, out, ensure_ascii=False, indent=1)
    with open(REPORT, "w", encoding="utf-8") as r:
        r.write("# Pulido y Espinosa's Misal Romano (1851) for the missing Spanish\n\n")
        r.write(f"Generated by `tools/ocr/pulido_match.py`. {len(taken)} texts taken, {len(held)} held back "
                f"(of {len(rows)} missing).\n\n")
        r.write("## Held back\n\n| Section | Why | The book's text |\n|---|---|---|\n")
        for f, s, why, t in held:
            r.write(f"| `{f}` [{s}] | {why} | {t.replace('|', '/')} |\n")
        r.write("\n## Taken\n\n")
        for k, v in sorted(taken.items()):
            r.write(f"### {k} (p. {v['page']}, agreement {v['score']})\n"
                    + "".join(f"- {l}\n" for l in v["lines"]) + "\n")
    print(f"{len(taken)} taken, {len(held)} held back of {len(rows)}")
    print(collections.Counter(h[2].split(" (")[0].split(":")[0] for h in held).most_common())


if __name__ == "__main__":
    if "--parts" in sys.argv:
        ps = parts()
        print(len(ps), "parts;", collections.Counter(p["kind"] for p in ps).most_common())
    else:
        main()
