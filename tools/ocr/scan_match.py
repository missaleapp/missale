"""The Spanish texts DO lacks, found in the OCR of public-domain Spanish missals (`scan_ocr.py`).

Each missing text is sought in each book's running text directly (not in parts cut by headings first):
another Spanish translation of the same Latin (DO's Spanish before the exclusion, used only to find
the place, never copied) gives the words to look for; the place with most of them is the text, cut
at the nearest heading (Oración, Secreta, Introito...) before and after it, else at its sentences.
The same text printed again (a Common, a Requiem's chants) is no rival: of the copies the one that
reads cleanest is taken. Then the checks of `pulido_match.py`: the kind of heading, both halves
agreeing, the length against the Latin's, "N." and the Saint's titles, the Latin's lines, every word
known once mended.

Writes `tools/data/translations/es.NAME.json` for each book (only texts not yet filled), and the
report `docs/checks/spanish-scans.md`. Every text is to be read before it is used.

    PYTHONIOENCODING=utf-8 python tools/ocr/scan_match.py
"""
import collections
import csv
import glob
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
import pulido_match as pm  # noqa: E402
from parallel_match import Parallel  # noqa: E402

BOOKS = [
    # (key, OCR folder, output, source as credited)
    ("pulido1851", ".cache/espinosa", "tools/data/translations/es.pulido1851.json",
     "Misal romano de Pulido y Espinosa (1851)"),
    ("eucologio1846", ".cache/eucologio", "tools/data/translations/es.eucologio1846.json",
     "Nuevo Eucologio romano de Antonio Romero Molinero (1846)"),
    # Gubianas's missal (Montserrat, 1917; he died in 1941): the Spanish column of Google Books' text
    # layer, `pdf_spanish_column.py`.
    ("gubianas1917", ".cache/gubianas", "tools/data/translations/es.gubianas1917.json",
     "El misal de los fieles, de Alfonso M. Gubianas, OSB (1917)"),
]
REPORT = "docs/checks/spanish-scans.md"


def page_texts(folder):
    """(page, lines) of a book; on a page read in two columns, only its Spanish column."""
    columns = {}
    for line in open(os.path.join(folder, "report.jsonl"), encoding="utf-8"):
        if line.strip():
            r = json.loads(line)
            columns[r["page"]] = r.get("columns", False)
    for path in sorted(glob.glob(os.path.join(folder, "p[0-9][0-9][0-9][0-9].txt"))):
        page = int(os.path.basename(path)[1:5])
        text = open(path, encoding="utf-8").read()
        if columns.get(page):
            parts = [p for p in text.split("\n\n") if p.strip()]
            # The Spanish column: the one with most words of the Spanish vocabulary (by share).
            def spanish(p):
                ws = [pm.plain(w) for w in pm.WORD.findall(p) if len(w) > 2]
                return sum(w in FORMS for w in ws) / max(len(ws), 1)
            text = max(parts, key=spanish) if parts else ""
        lines = [l.strip() for l in text.split("\n") if l.strip()]
        if lines and pm.RUNNING_HEAD.match(lines[0]):
            lines = lines[1:]
        yield page, lines


class Stream:
    """A book's running text as tokens; a heading or a Mass's title is a boundary (with its kind)."""

    def __init__(self, folder):
        self.tok, self.page, self.stem, self.bound = [], [], [], {}
        for page, lines in page_texts(folder):
            for line in lines:
                rest = line
                m = pm.HEADING.match(line)
                if pm.TITLE.match(line) and len(line) < 70:
                    self.bound[len(self.tok)] = "Title"
                    continue
                if m:
                    self.bound[len(self.tok)] = next(k for k, _ in pm.HEADINGS if m.group(k))
                    rest = re.sub(r"^(?:de\s+(?:la\s+|los\s+|las\s+|el\s+)?[A-ZÁÉÍÓÚÑS][^.]{0,45}|"
                                  r"despu[eé]s\s+de\s+la\s+comuni[oó]n)\s*[.:]\s*", "", m.group("rest") or "")
                for t in rest.split():
                    # a word broken at the line's end, joined
                    if self.tok and self.tok[-1].endswith("-") and t[:1].islower() and len(self.tok) not in self.bound:
                        self.tok[-1] = self.tok[-1][:-1] + t
                        self._stem(-1)
                        continue
                    self.tok.append(t)
                    self.page.append(page)
                    self.stem.append(None)
                    self._stem(-1)
        self.index = collections.defaultdict(list)
        for i, s in enumerate(self.stem):
            if s:
                self.index[s].append(i)

    def _stem(self, i):
        ws = [pm.plain(w) for w in pm.WORD.findall(self.tok[i])]
        w = ws[0] if len(ws) == 1 else ""
        self.stem[i] = w[:5] if len(w) > 3 and w not in pm.STOP else None

    def places(self, ref, n, most=6):
        """The windows of the text holding most of [ref]'s stems (distinct), best first."""
        size, step = max(int(n * 1.4), 12), 4
        hits = collections.Counter()
        for st in ref:
            buckets = set()
            for pos in self.index.get(st, ()):
                buckets.update(range(max(0, (pos - size) // step + 1), pos // step + 1))
            for b in buckets:
                hits[b] += 1
        out = []
        for b, c in hits.most_common():
            if c < len(ref) * 0.35 or len(out) >= most:
                break
            if all(abs(b - o) * step > size for o, _ in out):
                out.append((b, c))
        return [(b * step, b * step + size) for b, _ in out]

    def cut(self, a, b, ref, n):
        """The text at window [a, b): from the heading (or sentence) before its first matched word
        to the heading (or sentence's end) after its last one. (start, end, kind of the heading)."""
        pos = [i for i in range(a, min(b, len(self.tok))) if self.stem[i] in ref]
        while len(pos) > 2 and pos[1] - pos[0] > 10:
            pos.pop(0)
        while len(pos) > 2 and pos[-1] - pos[-2] > 10:
            pos.pop()
        if not pos:
            return None
        first, last = pos[0], pos[-1]
        reach = max(10, int(n * 0.5))
        start, kind = None, None
        for i in range(first, max(-1, first - reach), -1):
            if i in self.bound:
                start, kind = i, self.bound[i]
                break
        if start is None:
            start = first
            for i in range(first - 1, max(-1, first - 12), -1):
                if re.search(r"[.!?]$", self.tok[i]) and not re.fullmatch(r"\W*[A-ZVR]\.", self.tok[i]):
                    start = i + 1
                    break
        end = None
        for i in range(last + 1, min(len(self.tok), last + reach)):
            if i in self.bound:
                end = i
                break
        if end is None:
            end = last + 1
            for i in range(last, min(len(self.tok), last + 15)):
                if re.search(r"[.!?]$", self.tok[i]):
                    end = i + 1
                    break
        return start, end, kind

    def text(self, start, end):
        return " ".join(self.tok[start:end])



def gaps_left():
    """The Spanish gaps, by the report the app's tool writes, and the sections these books already
    fill (after an import they are no gap: without them a second run would drop its own texts)."""
    rows = list(csv.reader(open(pm.GAPS, encoding="utf-8")))[1:]
    seen = {(r[1], r[2]) for r in rows}
    sources = {source for *_, source in BOOKS}
    lines = open("app/assets/data/propers.es.jsonl", encoding="utf-8").read().split("\n")
    head = json.loads(lines[0])
    records = [json.loads(l) for l in lines[1:] if l]
    for f, entry in head["files"].items():
        for section, i in entry.get("sections", {}).items():
            if records[i].get("s") in sources and (f, section) not in seen:
                rows.append(["", f, section])
                seen.add((f, section))
    return rows


def once(text):
    """A run of four words or more read twice in a row (two scans' lines both kept) said once."""
    words = text.split()
    i = 0
    while i < len(words):
        for k in range(min(20, (len(words) - i) // 2), 3, -1):
            if [pm.plain(w) for w in words[i:i + k]] == [pm.plain(w) for w in words[i + k:i + 2 * k]]:
                del words[i + k:i + 2 * k]
                break
        i += 1
    return " ".join(words)


def lines_agree(lines, ref_lines):
    """Each line of a chant holds the words of the same line of the other translation (a verse of
    another Common's chant does not)."""
    if len(lines) != len(ref_lines) or len(lines) < 2:
        return True
    for a, b in zip(lines, ref_lines):
        ca, cb = pm.content(a), pm.content(b)
        if ca and cb and len(ca & cb) / min(len(ca), len(cb)) < 0.3:
            return False
    return True


# Capitalised words that are no Saint's name.
COMMON = set("""senor dios iglesia hijo espiritu santo santa santos virgen maria jesucristo jesus padre cristo
majestad sacramento sacramentos pontifice martir martires confesor apostol apostoles angel angeles
gloria aleluya israel sion jerusalen omnipotente eterno sempiterno redentor criador salvador madre
evangelista doctor abad obispo reina rey cielo cielos tierra rogamoste suplicamoste concedenos
haz oh ten mira dirige escucha atiende libra purifica oye vos tu te os nos""".split())
# A name's first letters in Spanish -> in Latin.
ALIAS = {"ped": "pet", "pab": "pau", "jua": "joa", "san": "jac", "die": "jac", "est": "ste", "mat": "mat",
         "fel": "fel", "ign": "ign", "jos": "jos", "lor": "lau", "inés": "agn", "ine": "agn", "isa": "eli",
         "bar": "bar", "tom": "tho", "fel": "fel", "fra": "fra", "dom": "dom", "agu": "aug", "ger": "hie",
         "jer": "hie", "gre": "gre", "lui": "lud", "ana": "ann", "isi": "isi", "cle": "cle", "and": "and"}


def saint_names():
    """The Saints' names, plain: the words of the Spanish Masses' titles that are no common word."""
    head = json.loads(open("app/assets/data/propers.es.jsonl", encoding="utf-8").readline())
    out = set()
    for f in head["files"].values():
        for w in pm.WORD.findall(f.get("title", "")):
            p = pm.plain(w)
            if w[:1].isupper() and len(p) >= 4 and p not in COMMON and p.rstrip("s") not in COMMON:
                out.add(p)
    return out - set("""santisimo santisima nuestra nuestro senora dedicacion basilica conmemoracion
        domingo lunes martes miercoles jueves viernes sabado octava vigilia temporas cuaresma adviento
        pascua pentecostes epifania navidad natividad ascension asuncion inmaculada concepcion
        purificacion anunciacion visitacion transfiguracion exaltacion invencion cruz corazon sangre
        nombre sagrada familia rosario dolores todos fieles difuntos cuerpo ninos inocentes circuncision
        cuarto primer segundo tercer quinto sexto despues semana mayor ceniza feria misa votiva
        papa reyes catedra cadenas aparicion conversion martir martires virgenes viuda""".split())


NAMES = set()


def name_mismatch(text, latin):
    """A Saint's name in the Spanish that the Latin does not have (another Saint's prayer)."""
    latin_names = {pm.plain(w)[:3] for w in pm.WORD.findall(latin) if w[:1].isupper()}
    for w in pm.WORD.findall(text):
        p = pm.plain(w)
        if not w[:1].isupper() or p not in NAMES:
            continue
        if ALIAS.get(p[:3], p[:3]) not in latin_names and p[:3] not in latin_names:
            return w
    return None


OPENINGS = [(r"^deus\b", r"\bdios\b"), (r"^omnipotens", r"omnipot|todopoder"), (r"^domine\b", r"\bsenor\b")]


def opening_lost(text, latin):
    """The Latin opens with God's name or "Omnipotens" and the Spanish's first words lack it: the
    book's large initial misread, the first word lost ("Que y sempiterno Dios")."""
    la, es = pm.plain(latin.split(",")[0].split(":")[0]), pm.plain(" ".join(text.split()[:5]))
    for l, e in OPENINGS:
        if re.search(l, la) and not re.search(e, es):
            return True
    return False


def cue_opening(text):
    """An Introit's first words, lost to its large initial, from its own cue after the Gloria Patri
    ("y. Gloria. Hemos experimentado."); the cue taken out."""
    m = re.search(r"\s*\b[yYvV℣]\.\s*Gloria\.?\s*([^.!]{3,40})[.!]?", text)
    if not m:
        return text
    cue = m.group(1).split()
    text = text[: m.start()] + text[m.end():]
    first = text.split()[0] if text.split() else ""
    if len(cue) > 1 and pm.plain(first.strip(",.;:")) == pm.plain(cue[-1].strip(",.;:")):
        lead = " ".join(cue[:-1])
        text = lead[:1].upper() + lead[1:] + " " + first[:1].lower() + first[1:] + text[len(first):]
    return text


def tidy(line):
    """The scan's small slips: a verse mark left at a line's start ("Y: La libraste"), a period
    before a word in lower case ("purifique. y defienda"), a word broken at a line's end ("supe-
    riores"), "o medios" for "oh Dios", a letter or two left after the last sentence ("tierra. Tu.")."""
    line = re.sub(r"^\W*[YyVv℣][.:]\s+(?=[A-ZÁÉÍÓÚÑ¡¿])", "", line)
    line = re.sub(r"(\w)\.\s+(?=[a-záéíóúñ])", r"\1 ", line)
    line = re.sub(r"(\w)-\s+([a-záéíóúñ])", r"\1\2", line)
    line = re.sub(r"\b[oó] medios\b", "oh Dios", line)
    line = re.sub(r"(^|\s)['’](?=\w)|(?<=\w)['’](?=[\s,.;:]|$)", r"\1", line)  # a stray mark: "'el"
    line = re.sub(r"(?<=\w)['’](?=\w)", "", line)
    line = re.sub(r"([.!?])\s+\S{1,3}[.!?]*$", r"\1", line)
    line = re.sub(r"\s*-\.$", ".", line)
    line = re.sub(r"\.\.+$", ".", line)
    return line[:1].upper() + line[1:]


_DICT = None
VOWELS = {"a": "á", "e": "é", "i": "í", "o": "ó", "u": "ú", "á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u"}


def modern_accents(line):
    """A word the Spanish dictionary (Hunspell's, .cache/dict/es) does not know, written with today's
    accents when exactly one form of it with an accent added, moved or dropped is known: "dia" día,
    "habeis" habéis, "hácia" hacia, "vírgen" virgen."""
    global _DICT
    if _DICT is None:
        from spylls.hunspell import Dictionary
        _DICT = Dictionary.from_files(".cache/dict/es")

    def fix(m):
        w = m.group(0)
        if len(w) < 2 or _DICT.lookup(w) or _DICT.lookup(w.lower()):
            return w
        low = w.lower()
        bare = "".join(VOWELS[c] if c in "áéíóú" else c for c in low)
        variants = {bare} | {bare[:i] + VOWELS[c] + bare[i + 1:] for i, c in enumerate(bare) if c in "aeiou"}
        found = [v for v in variants if v != low and _DICT.lookup(v)]
        if len(found) != 1:
            return w
        v = found[0]
        return v[:1].upper() + v[1:] if w[:1].isupper() else v

    return pm.WORD.sub(fix, line)


def common_name(lines, latin):
    """A Common printed with one Saint's name ("Ildefonso"): "N.", as the Latin writes it."""
    if "N." not in latin:
        return lines
    out = []
    for l in lines:
        for w in pm.WORD.findall(l):
            if pm.plain(w) in NAMES | {"ildefonso"} and pm.plain(w)[:3] not in {pm.plain(x)[:3] for x in pm.WORD.findall(latin)}:
                l = re.sub(r"\b" + re.escape(w) + r"\b", "N.", l).replace("N..", "N.")
        out.append(l)
    return out


def try_text(raw, kind, la, ref, forms, ref_lines):
    """[raw] through the checks: (lines, None) or (None, why)."""
    n = len(pm.spoken(la))
    raw = re.sub(r"^\W*Despu[eé]s\W+de\W+la\W+Comuni[oó]n\W*", "", raw, flags=re.I)
    text = once(pm.scrub(raw, forms))
    if kind == "Introitus":
        text = cue_opening(text)
    if ref:
        found = pm.content(text)
        if len(found & ref) / len(ref) < 0.45:
            return None, "too few of the other translation's words"
    latin_all = " ".join(pm.spoken(la))
    name = name_mismatch(text, latin_all)
    if name and not ("N." in latin_all and pm.plain(name) in NAMES | {"ildefonso"}):
        return None, f"a name not in the Latin ({name})"
    if kind in ("Oratio", "Secreta", "Postcommunio") and opening_lost(text, latin_all):
        return None, "its first word lost"
    if ref and not pm.halves_agree(text, ref):
        return None, "only part of it agrees"
    latin_text = " ".join(pm.spoken(la))
    ratio = len(pm.WORD.findall(text)) / max(len(pm.WORD.findall(latin_text)), 1)
    if not 0.95 <= ratio <= 2.3:
        return None, f"length unlike the Latin's ({ratio:.2f})"
    who = pm.whose_mismatch(text, latin_text)
    if who:
        return None, f"another Saint's text ({who})"
    lines = pm.shape(kind, text, n)
    if lines is None:
        return None, f"does not fit its {n} lines"
    cleaned, bad = [], []
    for l in lines:
        t, b = pm.clean_text(l, forms)
        cleaned.append(t[:1].upper() + t[1:])
        bad += b
    # A word the vocabulary of DO's texts lacks but Hunspell's Spanish dictionary knows (today's accents,
    # an old enclitic pronoun) is a word: "cualesquiera", "prosternarán", "establecéis".
    import bible_repair
    bad = [b for b in bad if not (bible_repair.known(b) or bible_repair.known(modern_accents(b)))]
    if bad:
        return None, "unknown words: " + ", ".join(sorted(set(bad))[:6])
    cleaned = common_name([modern_accents(tidy(l)) for l in cleaned], " ".join(pm.spoken(la)))
    if not lines_agree(cleaned, ref_lines):
        return None, "a line unlike the same line of the other translation"
    return cleaned, None


def main():
    global FORMS, NAMES
    NAMES = saint_names()
    forms = pm.vocabulary()
    FORMS = forms
    streams = {key: Stream(folder) for key, folder, _, _ in BOOKS}
    # A book printed beside its Latin: its columns, with Tesseract's reading where it is the better
    # one (`pairs_ocr.py`, pairs-ocr.jsonl), else the text layer's (pairs.jsonl).
    def pairs_of(folder):
        for name in ("pairs-ocr.jsonl", "pairs.jsonl"):
            if os.path.exists(os.path.join(folder, name)):
                return os.path.join(folder, name)
        return None
    parallels = {key: Parallel(pairs_of(folder)) for key, folder, _, _ in BOOKS if pairs_of(folder)}
    print({k: len(s.tok) for k, s in streams.items()}, "tokens")
    latin_block = pm.read_store(pm.LATIN)
    old_block = pm.read_store(pm.OLD_SPANISH)
    rows = gaps_left()
    taken = {key: {} for key, *_ in BOOKS}
    previous = {key: (json.load(open(out, encoding="utf-8")) if os.path.exists(out) else {})
                for key, _folder, out, _source in BOOKS}
    held = []
    for _group, f, section, *_ in rows:
        kind = pm.gap_kind(section)
        la = latin_block(f, section)
        old = old_block(f, section)
        if kind is None or la is None:
            held.append((f, section, "kind not handled yet", ""))
            continue
        # The other translation (DO's Spanish before the exclusion) gives the words to look for in a
        # book's running text; a book printed beside its Latin is searched by the Latin instead.
        cands = []
        ref = set()
        if old is not None:
            ref = pm.content(" ".join(pm.spoken(old)))
            lat = pm.content(" ".join(pm.spoken(la)), latin=True)
            n = sum(len(pm.WORD.findall(t)) for t in pm.spoken(old))
            for key, s in streams.items():
                if len(ref) < 3:
                    continue
                for a, b in s.places(ref, n):
                    c = s.cut(a, b, ref, n)
                    if not c:
                        continue
                    start, end, hk = c
                    if hk in (None, "Rubric"):
                        continue  # no heading before it: where it begins is a guess
                    if hk != "Title" and hk not in pm.ALLOWED[kind]:
                        continue
                    if hk == "Title" and kind != "Introitus":
                        continue
                    raw = s.text(start, end)
                    score = pm.dice(pm.content(raw), ref) + 0.5 * pm.dice(pm.content(raw, latin=True), lat)
                    cands.append((score, key, s.page[start], raw))
        cands.sort(key=lambda x: -x[0])
        # Each book on its own, in the order of BOOKS (the texts taken from the earlier books stay):
        # two books are two translations of the same Latin, never rivals; two places of one book
        # that read differently are.
        reasons = []
        # The book a section's text came from before goes first (a run does not change a text in use).
        before = next((k for k, *_ in BOOKS if f"{f} [{section}]" in previous[k]), None)
        for key in sorted(streams, key=lambda k: k != before):
            if key in parallels:
                c = parallels[key].find(pm.spoken(la), kind)
                if c:
                    raw, page, d = c
                    lines, why = try_text(raw, kind, la, set(), forms, [])
                    if lines:
                        taken[key][f"{f} [{section}]"] = {"lines": lines, "page": page, "score": round(d, 2)}
                        break
                    reasons.append((why, raw[:100]))
                else:
                    reasons.append(("not found by its Latin", ""))
                # Else as the other books, by the other translation's words (where there is one).
            own = [c for c in cands if c[1] == key]
            if not own or own[0][0] < 0.40:
                reasons.append((f"not found (best {own[0][0]:.2f})" if own else "not found (best -)",
                                own[0][3][:100] if own else ""))
                continue
            top = pm.content(own[0][3])

            def same(c):
                # The same text, or a piece of it: most of the shorter one's words in the other.
                o = pm.content(c[3])
                return len(o & top) / max(min(len(o), len(top)), 1) >= 0.6

            rival = next((c for c in own[1:] if not same(c)), None)
            if rival and own[0][0] - rival[0] < 0.08:
                reasons.append((f"two different texts fit (best {own[0][0]:.2f}, next {rival[0]:.2f})",
                                own[0][3][:100]))
                continue
            # The copies of the best text (within 0.15 of it): the first that passes every check.
            copies = [c for c in own if same(c) and own[0][0] - c[0] <= 0.15]
            why = None
            for score, _key, page, raw in copies:
                lines, why = try_text(raw, kind, la, ref, forms, pm.spoken(old))
                if lines:
                    taken[key][f"{f} [{section}]"] = {"lines": lines, "page": page, "score": round(score, 2)}
                    break
            else:
                reasons.append((why, own[0][3][:100]))
                continue
            break
        else:
            # The reason of the book that came nearest (a found text before a text not found).
            found = [r for r in reasons if not r[0].startswith("not found")]
            why, sample = (found or reasons)[0]
            held.append((f, section, why, sample))
    # The reading of the texts found (make_scan_review.py): another prayer left out, the others corrected.
    review_path = "tools/data/translations/es.scans-review.json"
    review = json.load(open(review_path, encoding="utf-8")) if os.path.exists(review_path) else {}
    read = set(review.get("fixed", {})) | set(review.get("ok", [])) | set(review.get("wrong", {}))
    read_latin = {" ".join(pm.spoken(latin_block(*k[:-1].split(" [")))) for k in read
                  if latin_block(*k[:-1].split(" ["))}
    unread = {}
    for key in taken:
        for k in list(taken[key]):
            f, section = k[:-1].split(" [")
            if k in review.get("wrong", {}):
                held.append((f, section, "another prayer (read): " + review["wrong"][k], ""))
                del taken[key][k]
            elif review and k not in review.get("fixed", {}) and k not in review.get("ok", []):
                held.append((f, section, "not read yet", " / ".join(taken[key][k]["lines"])[:100]))
                # To read, unless a text of the same Latin is read (the importer fills it from that one).
                latin_text = " ".join(pm.spoken(latin_block(f, section)))
                if latin_text not in read_latin:
                    unread[k] = {"book": key, "latin": pm.spoken(latin_block(f, section)),
                                 "lines": taken[key][k]["lines"], "page": taken[key][k]["page"]}
                    read_latin.add(latin_text)
                del taken[key][k]
            elif k in review.get("fixed", {}):
                lines = review["fixed"][k]
                if len(lines) != len(pm.spoken(latin_block(f, section))):
                    print(f"review: {k} has {len(lines)} lines, its Latin another number")
                    continue
                taken[key][k]["lines"] = lines
    # The texts still to read: .cache/scan_unread.json (for make_scan_review.py).
    with open(".cache/scan_unread.json", "w", encoding="utf-8") as o:
        json.dump(unread, o, ensure_ascii=False, indent=1)
    print(len(unread), "texts to read (.cache/scan_unread.json)")
    for key, _folder, out, source in BOOKS:
        with open(out, "w", encoding="utf-8") as o:
            json.dump({"_source": source,
                       "_note": "Found in the OCR of the book by tools/ocr/scan_match.py; do not edit by hand.",
                       **{k: v["lines"] for k, v in sorted(taken[key].items())}}, o, ensure_ascii=False, indent=1)
    total = sum(len(t) for t in taken.values())
    with open(REPORT, "w", encoding="utf-8") as r:
        r.write("# The missing Spanish in public-domain missals (OCR)\n\n")
        r.write(f"Generated by `tools/ocr/scan_match.py`. {total} texts found, {len(held)} not "
                f"(of {len(rows)} missing).\n\n")
        for key, _f, _o, source in BOOKS:
            r.write(f"## {source}: {len(taken[key])}\n\n")
            for k, v in sorted(taken[key].items()):
                r.write(f"### {k} (p. {v['page']}, agreement {v['score']})\n"
                        + "".join(f"- {l}\n" for l in v["lines"]) + "\n")
        r.write("## Not found or held back\n\n| Section | Why | The book's text |\n|---|---|---|\n")
        for f, s, why, t in held:
            r.write(f"| `{f}` [{s}] | {why} | {t.replace('|', '/')} |\n")
    print(f"{total} found ({', '.join(f'{k} {len(v)}' for k, v in taken.items())}), {len(held)} not, of {len(rows)}")
    print(collections.Counter(h[2].split(" (")[0].split(":")[0] for h in held).most_common())


FORMS = set()

if __name__ == "__main__":
    main()
