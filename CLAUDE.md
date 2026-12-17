# Missale Romanum (1962) — project notes

Offline-first Flutter missal for the Traditional Latin Mass. Targets Android phones and Android
e-ink readers first; iOS later. Goals and requirements: `docs/quickstart.md`.

## Layout
- `app/` — Flutter app (`package:missale`)
  - `lib/core/` — pure Dart, no Flutter: models and liturgical logic, unit-testable
    - `ordo.dart` Ordinary model + DO condition codes; `rows.dart` pairs Latin and translation
      sentence by sentence; `guide.dart` people's actions, explanations, silent prayers;
      `display.dart` which rows a section shows for `ReadingOptions` (form, language, toggles);
      `labels.dart` fixed labels in la/en/pt/es; `pagination.dart` page breaks;
      `calendar.dart` the Mass of a date (`MissalCalendar.day` → `MassDay`: sources of each proper,
      commemorations, Gloria/Credo/Preface/dismissal; implements `DayRubrics` for the Ordinary);
      `line_store.dart` reads the data files a record at a time; `mass.dart` the day's Propers;
      `chant.dart` the chants (scores, systems, shared glyphs); `kyriale.dart` what the day sings
      (the Kyriale's Mass by its rubrics, Credo, Asperges, dismissal, preface and Pater tones; the
      choir's own Mass and Credo, `dayChants(kyriale:, credo:)`); `citations.dart` references as each
      language writes them ("Jo 6, 3"; English "John 6:3"), applied as rows are drawn (`row_view.dart`);
      `knowledge.dart` the articles about the Mass
  - `lib/data/` — `missal_repository.dart` (bundled texts and calendar), `licenses.dart` (the licence
    texts of `assets/licenses/` registered for Flutter's licence page: the fonts' OFL, Greciliae's,
    Divinum Officium's MIT),
    `page_keys.dart` (Android hardware page buttons), `day_widget.dart` (feeds the home-screen widget)
  - `lib/ui/` — `theme.dart`; `screen_metrics.dart` the screen's real density (Android's `xdpi`, channel
    `missale/screen`): the interface's text is enlarged where logical pixels are small (some e-readers;
    Settings › Interface size, automatic by default), the reader's text keeps its own size;
    `reader/paged_reader.dart` the reusable reader (scroll or page mode, page masks, keys; each unit
    its own repaint boundary, so scrolling moves painted layers) that any text screen builds on; `widgets/` reading styles, text rows
    (`row_view.dart`), guide boxes (`guide_widgets.dart`)
  - `lib/features/<name>/` — screens: about (from Settings: version, the sources as `data/SOURCES.md`
    lists them, the licences; `appVersion` must match pubspec's, `test/widgets/about_test.dart`), feedback (Settings › "Report a problem": the app's details,
    version, device, settings, the Mass and position read, copied as JSON and sent in the form's
    address after `#r=` of `feedbackUrl`, the site `missale-feedback` (https://missale-feedback.olenscki.com/); without a browser the e-mail address is given;
    channel `missale/device`; the site's specification and prompt, `docs/feedback-site.md`), home, ordinary (screen, section view, contents menu, the added prayers' chooser), settings,
    chant (`chant_screens.dart` the library and a score screen on the reader; `chant_in_mass.dart`
    where each part's score goes in the Ordinary: a Latin phrase of its section)
  - `lib/l10n/` — the interface in each language (`app_LANG.arb`; `app_localizations*.dart` generated)
  - `assets/data/` — **generated** by `tools/`, do not edit by hand
  - `assets/guide/guide.json` — **hand-written**: people's actions (cues anchored to a Latin phrase
    within a Latin section title, by form; `marks`, the actions at their place inside a prayer, shown in the
    Latin text as the action's `symbol`, "↓ Jesu Christe" (in Libertinus whatever the reading font, `actionSignStyle`;
    explained in the action boxes and in Settings › Guide), a genuflection followed by its "▲" stand; `sermon`, after the Gospel: the readings in the vernacular, then the sermon, each a heading and note), explanations, silent prayers, translated inline rubrics, notes
    for omitted parts, in en/pt/es. `test/core/guide_test.dart` fails if an anchor stops matching.
  - `assets/guide/knowledge.json` — **hand-written**: the home screen's "De Missa"
    (`features/knowledge/`): the forms of the Mass, the people's postures (a table by form, its values
    guide.json's actions), the liturgical year, the servers, the chant; en/pt/es/fr/de
    (`test/core/knowledge_test.dart`)
  - `assets/chant/` — **generated**: the scores (`ID.n|m|w.score`: GregoBase id,
    narrow/middle/wide), stored compact (`compactScore`: a line per glyph, `id dx dy`; 5.7 MB)
  - `assets/fonts/` — OFL fonts; Junicode is the glyph fallback for ℣ ℟ ✠
  - `test/` — `helpers.dart` shared setup; `core/` logic, `data/` checks on the generated texts,
    `widgets/` reader and page-mode tests
- `tools/` — Dart (not Python) data pipeline, `package:missale_tools`
  - `lib/do_source.dart` languages and DO file access; `do_parser.dart` DO markup;
    `align.dart` + `translation_align.dart` sentence alignment;
    `ordo_import.dart` the Ordinary import and its source fixes; `do_files.dart` DO's data-file
    format (port of `SetupString.pl`: `[Section] (cond)`, `(sed rubrica 196)` directives, `@File:Sect`
    references, Commons from `horas/`); `propers_import.dart` the Propers;
    `calendar_import.dart` the calendar (with the liturgical colours); `line_store.dart` the data
    files' format; `translation_files.dart` the project's own translations; `do/golden.pl` runs DO's own
    Mass engine per day; `bin/` thin entry points
- `data/SOURCES.md` — provenance and license of every bundled text/score

## Decisions
- Versions (`docs/releasing.md`): `MAJOR.MINOR.PATCH+BUILD` in pubspec and `appVersion`/`appBuild` in
  `about_screen.dart` (`about_test.dart`); 0.9.x the closed test, 1.0.0 the first public release; the build
  is Play's version code, one more for every upload; the problem report sends both. The upload key: same file.
- Licences: the code MIT (`LICENSE`), the texts written for this missal CC BY 4.0 (`LICENSE-TEXTS`,
  which lists what it covers); both copied into `app/assets/licenses/` for the About screen
  (`about_test.dart` fails when the copies differ). What comes from others keeps its terms (`data/SOURCES.md`).
- Rubrics: **1962 only** (1960 Code of Rubrics). Mass only, no Office.
- Texts come from Divinum Officium (MIT), `web/www/missa/<Lang>/`. Languages: la, en, pt, es; fr and de
  added 2026-11. French: DO has nearly everything (reading titles left in Latin: `tools/lib/french.dart`,
  `DoLanguage.fromLatin`, which also gives the Holy Week rubrics DO leaves in Latin, `french_rubrics.dart`, and
  the 1955 Ordo's rubrics DO's French has as OCR'd Latin, `french_holy_week_rubrics.dart`: keyed by DO's line, compared
  without spacing or the scan's "!" line breaks;
  French punctuation with no-break spaces as its `spelling`). DO's French is not its volunteers' (its credits: the Propers the Abbaye du Barroux's, the Ordinary Sancta Missa's and introibo.fr's; `docs/permissions/`). The Barroux's Propers are shipped with its permission (2026-12-11; for this app and in the public repository, confirmed 2026-12-17), for this app only and with its credit line (`barrouxCredit` in the About screen; left out of `LICENSE-TEXTS`, `data/SOURCES.md`); Glaire and Guéranger below fill only what DO lacks, Guéranger before this missal's own translation (`DoLanguage.booksBeforeOwn`: elsewhere a book fills only what ours leaves). `import_propers.dart --public-domain-first fr` builds the French without them: the readings from Glaire's Bible even where DO has them (DO's set aside before the Bible fill, kept only where it cannot give them, REPORT "DO's readings kept"; Glaire's verse capitals lowered inside a sentence by `Bible.isCommonWord`, `_frenchJoins`; "En ce temps-là, Jésus…" with a comma, `_withFormula`; openings `_openings['fr']`), and, always, the Ordinary this missal's own, translated line by line from DO's Latin files (`tools/data/do/missa/Francais/Ordo/`: a file without `[Section]`s replaces DO's whole, `readDo`); and prayers and chants from Dom Guéranger's *L'Année liturgique* (vols. 1–15, 10–15 by his continuator Dom Lucien Fromage, d. 1916, public domain; vol. 12 not yet in `data/sources/`) in place of DO's (with `--public-domain-first`: DO's text of the same Latin set aside before the book's `tools/data/translations/fr.gueranger.json` is assembled, kept where it does not fit). The book prints French beside Latin, which side changing by page: `tools/ocr/gueranger_columns.py` cuts each page's columns at the gutter (the scan's OCR lines, or baselines where its OCR has a word or two per line: vols. 1, 2, 6, 9), joins a text running on to the next page by language; `gueranger_ocr.py` reads every page again with Tesseract (fra+lat, 500 dpi; the gutter read as "|" dropped); `gueranger_match.py` takes both readings as copies, finds each prayer (one spoken line) and chant (verse by verse, cut at "V."/"Ps.", the Introit's Gloria Patri left out) by its Latin (letter trigrams, a book text going to the Latin it fits best, Saints' names agreeing), mends it (lines joined, the drop capital, accents Tesseract misreads and a lost first letter where one known word fits, the book's conclusion cut) and checks its words against DO's, Glaire's and Hunspell's French (`.cache/dict/fr.*`); the book's own texts are left out of that vocabulary, so a run does not depend on the last import. Nothing ships unread: each text is read against its Latin and recorded in `fr.gueranger-review.json` (Latin's spoken lines → the French as found, as shown, or rejected: the book paraphrases some chants and its commentary can follow a Postcommunion), written by `gueranger_review.py` from verdicts by index on a frozen copy of the to-read list (`.cache/gueranger/to_read.json`); once read, a text stands for its Latin even if a later run reads the scans otherwise. Read also through LanguageTool's French, run locally (`tools/ocr/french_grammar.py`, server on port 8081): its flags are mostly false (the vocative's "Ô Dieu, qui avez", names, the adjective after its noun); a real one goes into `normal()` in `gueranger_review.py` ("A votre" → "À votre", "tressaillera" → "tressaillira"). A Common's prayer the book gives for one Saint gets "N." (and the Saint's title). The rubrics and labels DO's English,
  Portuguese and Spanish leave in Latin ("Tractus", Ash Wednesday): `vernacular_rubrics.dart`, their
  `fromLatin`. German: DO has the
  Ordinary (its rubrics, the Canon and the prayers DO leaves in Latin are translated in `textFixes`) and almost no Propers: readings from Allioli's Bible, titles from the
  Latin's (`tools/lib/german.dart`; the Latin titles parsed for both in `latin_titles.dart`), the rest
  translated for this missal (`data/translations/de.json`, 1849 texts, reviewed 2026-11).
- This missal's own texts in DO's format, `tools/data/do/` (laid out as DO's `web/www`): a file DO
  lacks is used whole (German `Ordo/Communio.txt`, Mission Sunday `Tempora/104-0` in four languages: `DoFiles._locate` looks among them too), else its `[Section]`s replace DO's of that name
  (German `Ordo/Prayers.txt`: DO's has the conclusions in English; a Common under `horas/`, as
  Portuguese `Commune/C5b.txt`, whose Lesson DO gives as "Sb 45" for Eccli 45). `readDo` in
  `do_source.dart`, used by both importers and `DoFiles`; `_properFixes` do not reach a section
  taken by reference from a Common, an overlay does. The Spanish restored Easter Vigil
  (`Espanol/Tempora/Quad6-6r.txt`): DO's is a summary, so the whole Prelude is this missal's, line by
  line as the Latin, with DO's Spanish where it was right. Portuguese likewise (DO's restored
  Vigil there is in English): built on DO's Portuguese of the pre-1955 Vigil (Exsultet, the four
  Prophecies, font blessing, Mass), in DO's Portuguese prefixes (P. the priest).
  Where DO's Latin is not the 1962 Missal's (checked against its scan), a Latin overlay: Advent Ember
  Friday's Secret (DO points to C2), St Agapitus's Secret (C6, of Virgins), All Souls' third Mass
  (DO has the prayers for brethren and benefactors), St Thomas's Communion (no alleluias); a
  translation with an older or wrong prayer gets one too (St Urban's Collect, Faustinus and Jovita's).
  `readDo` joins an accent DO writes as its own character (o + U+0301) to its vowel (`composeAccents`).
  Found by comparing the lengths of each translated text with its Latin, by kind (chants, readings,
  prayers): a text far from its kind's median ratio lacks or adds a sentence. And by
  `app/tool/check_translations.dart` (`docs/checks/translations.md`): each prayer's proper names in
  the translation (by first letters, with aliases for names that change: Hieronymus/Jerome), its
  titles (Virgin, Martyr, Bishop… in both or neither), each citation's chapters and verses. It found
  Introits DO sends to the Common of a Martyr not a Bishop (C2a: "In virtute") where the Missal has
  "Statuit" (Chair of St Peter, St Charles, St Nicholas) or "Sacerdotes Dei" (C2-1: St Apollinaris),
  St Anastasia's Postcommunion (DO: the plural Common of Virgins), misprinted Latin citations
  (`_misreadings`, `'Latin'`, some copied by the French), and translations of another Mass's prayer.
  `app/tool/check_consistency.dart` (`docs/checks/consistency.md`): one Latin translated by unlike
  words in one place (a wrong prayer one file has, which `fillFromSameLatin` then spreads to the
  Masses lacking that section: fix the source file), one translation beside unlike Latin texts.
  `app/tool/check_days.dart` (`docs/checks/days.md`): every Mass of a year of each kind assembled by
  `MassPropers` in each language: missing parts, uneven commemorations, DO markup, "N." unfilled,
  Latin names in a translation, Latin rows with nothing beside them, titles not translated.
- A day's title in each translation, in one style for every day (most of DO's
  translations copy it): `tools/lib/day_titles.dart`, from the Latin `[Rank]` title (the calendar's),
  else `[Officium]`: ferias, Sundays, Ember days, octaves by rule (the Office's "II. Augusti" weeks
  dropped), named feasts from `_feasts`, Saints from their names (`_saints`, by Latin title) and the
  Latin's titles in gender and number (Bishop, Martyr, "vierge et martyre"); applied by
  `import_propers.dart` (REPORT line "Day titles made from the Latin").
- A Saint's name for `N.` in a translation whose file has no `[Name]`: `tools/lib/saint_names.dart`
  (by file, each language's form), added by `import_propers.dart`; without it the app filled the
  translation's `N.` with the Latin's inflected name ("Robértum").
- Translations pair with the Latin **by section and block index**; the importer guarantees
  identical block/condition structure across languages and fails loudly (warnings) otherwise.
- Forms of the Mass (`MassForm`, the Instruction *De musica sacra* 1958 n. 3): `low` (Missa lecta: the
  server answers, the people silent), `dialogue` (read, the people answer aloud; the default), `sung`
  (Missa cantata: sung, incense, no deacon: the priest's Gospel, no kiss of peace), `solemn` (deacon and
  subdeacon), `requiem` (by the calendar; postures as a low Mass). The Pontifical Mass is not a form: its
  texts barely differ and its postures are the solemn Mass's (explained in `knowledge.json`). The
  people's postures (guide.json's cues by form) follow a table given by a reader who studied chant at
  Le Barroux, "A posição dos fiéis na Missa" (`data/references/mass_stands.jpeg`, a photo of the printed page, kept locally, git-ignored; `guide_test.dart`
  checks each form's sequence): few rubrics bind the people (before 1960: kneel throughout a low Mass
  but the Gospel), so the notes say where custom varies. No bow at the Gloria Patri at the foot of the
  altar (kneeling is the reverence), none at the Consecration (only the priest genuflects); the
  Gospel's three small crosses and no sign of the cross after them.
- The Kyriale's Mass and the Credo are a custom, not a rubric: the form menu's "Chants of the Mass"
  (`chant_choice_sheet.dart`, shown when scores are loaded) picks another for the Mass shown, cleared
  like the added prayers; the Easter octave's dismissal keeps Mass I's alleluias.
- The Gradual's, Alleluia's and Tract's verses are ℣. as in the Missal (DO drops its `V.` after a verse's
  reference): `MassPropers._speakers`, which also makes Good Friday's "Ecce lignum Crucis" ℣.; the day's
  Gospel announcement keeps the Ordinary's ℣. (`gospelAnnouncement`).
- DO condition codes: letters (`D` Requiem, `S` sung, `R` read, `M` deacon and subdeacon, `n` = not)
  mean *show only if*; `M` is the importer's (`ministersCode` in `ordo_import.dart`: DO's Gospel forms
  `SnD`/`RnD` written `MnD`/`nMnD`, so a Missa cantata takes the priest's Gospel);
  `&Func` means *skip if Func() is true* (DO `cgi-bin/missa/propers.pl` ~line 64).
- A section condition (`!*S` before `# Heading`) hides only the heading and the first block; later
  blocks (e.g. Lavabo after the solemn incensation) show in every form.
- Rubrics are shown once, in the translation language (Latin when Latin-only). Inline rubrics in
  spoken lines are written `⟦…⟧` by the importer (text alternatives like `(vel meis)` stay in
  parentheses). With a translation shown, the Latin line shows them translated in place
  (`inlineRubrics` in guide.json, one entry per distinct Latin rubric) and the translation's own
  copies are dropped (so a translation's own genuflection never shows). The Propers' "Hic
  genuflectitur" is written lower case on import: the guide's "Hic genuflectitur" is the Credo's
  (when to stand again); `guide_test.dart` checks the Propers' Latin rubrics too. In the Propers a translation's parentheses are its own words ("he that
  readeth, let him understand"): `_keepParentheses` in `propers_import.dart` turns them back into
  text unless the Latin section has an inline rubric and the parenthesis is one (a genuflection).
- Sentence pairing: the importer aligns each translation block to the Latin with Gale–Church
  (`tools/lib/align.dart`, length + speaker side) and stores `align` beads such as `[1,3]`; in the
  Ordinary also up to `[1,8]` (`verses`: the French Gloria and Credo, a line per verse).
  `import_ordo.dart ... REPORT` writes every non-1:1 or suspicious alignment for review.
- Propers (`propers.LANG.jsonl`, a line store: see Data files below): one entry per DO file (`Tempora/Adv1-0`, `Sancti/12-04`,
  `Commune/C4a`), Mass sections only, conditions evaluated for 1960 ("Rubrics 1960 - 1960") and
  references resolved **within one language** (no silent mixing). Latin also carries `rank` fields,
  `rule` lines. The calendar assembles a day: missing parts come from the Common in the rank
  (`vide C4a`, `C2p` in Paschaltide), and a translation is taken from the **same file** as its
  Latin, never from the translation's Common. Paschaltide alleluias are marked `⦅…⦆`;
  a translation line whose Latin ends in them gets them too, its own closing alleluias marked or
  added in its language (`_paschalAlleluias`; REPORT "Paschaltide alleluias");
  `&Gloria` (Gloria Patri) stays an include; `N.` is filled from `name` at run time.
- DO's sections a language must not use (texts DO took from protected books: its Spanish from Lefebvre's
  missals): `tools/data/excluded/LANG.txt`, entries "file [section]" or "hash:…" (`lineHash`, 64-bit FNV-1a
  of a line's words, `lineWords`: no text is kept), dropped by `_dropExcluded` in `propers_import.dart` as
  DO is read, with every section holding such a line; what fills a missing section then fills them, else the
  Latin shows. After an import, measure again (`data/SOURCES.md`, "DO's Propers") and add what is left. A
  line kept in a ceremony gets new wording instead: `LANG-replace.json` (old line's hash → new text), put in
  first. The reports never quote a protected book (`check_bible.dart --no-quote`, `check_spanish_missals.dart`).
- A translation's section that is a copy of the English or the Latin, or is mostly Latin (most of
  its words Latin-only words or the Latin block's own; the conclusion aside), counts as missing:
  `_dropCopies` and `looksLatin` in `propers_import.dart` (DO's English Chrism Mass, its French
  weekdays after Trinity). A Tract left in Latin after its translated Gradual is kept.
- A section a translation lacks first takes that translation's own text of the same Latin in another
  file (`fillFromSameLatin` in `propers_import.dart`: a Common's prayer DO translated in a Saint's
  Mass), then is composed line by line of DO's own renderings of the same Latin lines elsewhere
  (`fillFromSameLines`: a Gradual's verses; references keep their numbers; a reading takes all its
  lines from one section, so its title names the right book), before any other source (a block of rubrics alone, the Chrism Mass's ceremony, fills only its own
  section: the empty spoken text matched every Collect that is only "Oratio propria."). What nothing
  fills may come from the project's own translations from the Latin, `tools/data/translations/LANG.json`
  (hand-written, reviewed 2026-11 in the review artifact: "file [section]" → the Latin block's lines in order, without the
  conclusion, which is DO's; either every line with references and rubrics as the translation writes
  them (pt), or only the spoken lines, references then as the Latin writes them and other rubrics from
  the file's `_rubrics` (es, de)); shown with "Tradução deste missal" / "Traducción de este misal" / "Translation for this missal" (like every source other than DO's, a small "*" after the text's last translated line, `PairRow.source`, which names it when touched: `SourceMark` in `row_view.dart`; only "shown in English" and "no translation" stay notes in the text).
  Every line of the Latin is matched against the Prayers' conclusions first, "Orémus." too: a block
  that has it among its lines (the Lenten Prayer over the people) gives one line fewer.
  `bin/translation_review.dart` writes each beside its Latin (`docs/translations/`).
- Portuguese is shown in Brazilian spelling: `DoLanguage.spelling` (`tools/lib/orthography.dart`, a reviewed
  word list, as Brazil keeps the consonant it says: "corrupção", "aspecto"; "Amém", "aleluia"; a
  question opening with "Porque" written "Por que") is applied to DO's texts
  as the importers write them; hand-written Portuguese (guide.json, translations) is kept in it.
  Spanish: the accents dropped in 1959 ("fué", "dió") as today (`modernSpanishAccents`).
- Readings DO has not translated are filled from a public-domain Bible translated from the
  Vulgate (same verse numbering as the Latin), by their reference (`tools/lib/bible.dart`,
  `reading_fill.dart`): title as DO's translations write it (or by `DoLanguage.fromLatin`, from the
  Latin's: German), the formula ("At that time:"), the verses, and a closing "Deo gratias" or rubric
  the Latin has (a lesson followed by a second passage, as Daniel's by its hymn, is left out). The
  block's `source` names the Bible and the reader shows it. English: Douay-Rheims;
  Spanish: Scío's New Testament (1797; SWORD module converted by `bin/sword_to_usfm.dart`, in modern
  spelling by `modernSpanish`); German: Allioli (1914 text, `bin/allioli_to_usfm.dart`; no Romans,
  Hebrews, 1–2 Kings, Ezra, Esther 11–16); Portuguese waits for Matos Soares to be public domain (2028/29).
  The Missal sometimes adapts a passage (St Joseph's Lesson omits "Moses"; Titus 2:15 ends "in Christo
  Jesu, Domino nostro"; Judith without its narrative): past the opening, `_passages` in
  `reading_fill.dart` (per language, anywhere in the reading; written for the major feasts). Its
  opening: `_openings` in `reading_fill.dart` (per language, the Bible's first words → the
  Missal's: part of a verse, "Dixit Jesus discipulis suis"; Scío's verses follow the KJV's divisions;
  matched on the Bible's words or on them after the formula; written for the Sundays). Elsewhere by
  rule (`_ruleOpening`): a joining word ("aber", "denn"; "But", "Pues") dropped when the Missal's
  first Latin sentence has no autem/ergo/enim, and "Dixit Jesus discipulis suis:" (turbis,
  pharisaeis…) put before the words of Jesus, replacing the Bible's own "Und er sprach zu ihnen:".
  German keeps a leading "Da"/"Dann"/"Darum", which put the verb first. Each change is listed in
  the REPORT ("openings changed by rule").
  Allioli's verse joins ("Jüngern. und", "?.") are mended as the reading is filled. Where the
  Missal ends inside the last verse (Acts 10:48), the translation's verse is cut at its sentence break
  nearest, by words, to where the Missal's Latin stops in the Vulgate's verse (`_endAsMissal`; Allioli's
  Vulgate also serves Douay-Rheims and Scío; REPORT "readings ended inside their last verse").
  Adaptations past the opening: `_passages` (per language). `bin/missal_vulgate.dart` finds them:
  each filled reading's Missal Latin word by word against the Vulgate's verses (Allioli's Latin), the
  places where the Missal names who a pronoun means ("tulérunt Jesum"), leaves out words or part of
  a verse, with each translation's verse marked *as the Bible* while it still reads it unchanged
  (`docs/checks/missal-vulgate.md`; what is left there is slight: word order, "eius"/"illius", an
  "autem"; its first finds were two DO Latin misprints, now in `_misreadings`).
  A Bible that comes with its Latin (Allioli's, a `latin/` folder of USFM) is checked verse by verse
  against the Missal's Latin: a verse the Missal leaves out is dropped (pairs of words in common),
  and a reading that is not the Bible's verses (the Lessons of Confessors, a cento of Ecclesiasticus
  44-45) is left for a translation of this missal.
- Hand missals fill what DO lacks (`tools/lib/missal_fill.dart`): each text is matched to DO's sections
  by its Latin (its opening, else the whole text by 7-letter pieces when the scan damaged the
  opening), so one text serves every file that has it; a Common's "N." never takes a Saint's name.
  Among the entries that open alike, the one whose whole Latin best matches DO's (both ways, at least
  half of the entry's) is tried first, a clean copy before a scanned one, and the next if it cannot be
  used; a Common's prayer is taken in the copy that agrees on "N." and on "him"/"her"/"them" (from
  the Mass title), and the copies' majority settles an opening the scan damaged.
  Readings come only from clean texts (a scan's readings open with too much OCR debris), else a Bible. Prayers end at their conclusion (DO's full
  one is added; the book's rubrics after it are cut). A scanned missal (`--missal-ocr`, columns rebuilt
  from hOCR word positions in `hocr_missal.dart`) is used only when every word is known English
  (trusted texts, or a second OCR via `--witness`); otherwise `ocr_repair.dart` repairs it
  conservatively (lost initials, one misread letter with a clear winner, symbols, run-together
  words, an opening in lower case), and the opening's small capitals are cased as DO's English
  cases those words. A missal entry fills a prayer only if it is one (its conclusion; a scan's
  headings are unreliable), and a chant only if its verses pair one to one with the Latin's, each
  closed by a stop, with alleluias where the Latin has them (a verse lost at a page break, or another
  chant's verses, is held back, never shown out of place; each Latin verse must be in the entry's Latin: the Chrism Mass's Gradual has Pentecost XI's respond with a verse of its own). `check_missal.dart` aligns the result word by word with other books,
  which finds what the vocabulary check cannot (words out of order, a real word misread as
  another). Held-back and repaired texts: `docs/checks/lasance-ocr-review.md`; the check:
  `docs/checks/lasance-check.md`.
- German: missals of the time in place of this missal's translation, where they can be trusted (in this order; Wickel's *Das Meßbuch der römisch-katholischen Kirche*, 2nd ed., Frankfurt: Sauerländer 1845, German only and one clean column, last: a `germanOnly` book, its Masses known by their readings' references, its references printed after each verse, `versesByReference`; it paraphrases its prayers, so they must stay closer to ours, 0.6 by `sameWords`, than the others'): Schott's *Das Meßbuch der hl. Kirche* (4th ed., Freiburg 1894; every feast of the Missal; tried first, its OCR is the cleaner) then Pachtler's *Meßbuch für das katholische Pfarrkind* (2nd ed., Mainz 1863); `data/sources/` (plain OCR, git-ignored), `lib/german_missal.dart` and `german_missal_fill.dart`, `MissalBook` holding each book's page offset and German headings; run on the blocks noted as own translations. The OCR runs the two columns together, or prints them one after the other: each line is cut by the words known in each language, the columns cut at the parts' headings ("Graduale" is a word of both: the second close by is the German's), the German paired with the nearest part of its kind, and matched to DO by its Latin. Masses the book prints in German only, and a Communion printed side by side without a German heading (`_communionAfter`), are matched by their German against ours, only with a clear winner. A text replaces ours only if every word is known once mended (`GermanRepair`: today's spelling, as Allioli's and ours, "daß", "Theil", "jezt"; Fraktur misreadings, "fie", "haft"; compounds, old verb endings, words the book repeats), nothing in it looks like a note or running head (`_debris`), the Saints' names and "N." agree (a Common of several, "N. et N.", wants "N. und N.": one Saint's prayer opens alike; an "österlich" wants a Pasch in the Latin: Easter's Postcommunion opens as another), and it says about what ours says (length, `sameWords`): a wrong prayer can open alike. Rubrics, references and the conclusion stay ours; God's pronouns are capitalized as ours capitalizes them. What is left is tried again with the other book as witness (and ours, last): an unknown word is replaced only by the word plainly the same in the same text of the other (`closestWord`: one letter off, or two that Fraktur confuses; they are different translations, so never a phrasing), and each book's words count as words for the other. Then every accepted text read by eye (the lists in `german_missal_lists.dart`, a part of `german_missal_fill.dart`): `_readByEye` (a real word misread: "Schuh" for "Schutz"; the importer warns when one no longer finds its text: delete it), `_garbled` (left to ours), `_misreadWords`, `germanWords`. `docs/checks/german-missals.md` lists each beside ours, the words mended and what was held back.
- Hymns, sequences and the Litany of the Saints in German as Schott's Messbuch of 1894 gives them (rhymed, as the books of the time): `tools/data/translations/de_schott1894.json` (Latin line -> German, transcribed by hand from the OCR, today's spelling, God's pronouns as ours; the Litany's last petitions from Pachtler, the same text): Pange lingua, Anima Christi, the Vigil's Litany, Dies irae, Lauda Sion. A line of our own German whose Latin is there takes it; a block all of whose spoken lines are there is credited to Schott (1894) (`schottGerman` in `propers_import.dart`; REPORT "Schott 1894 line found nowhere" when its Latin changes).
- `tools/bin/check_bible.dart` (`docs/checks/german-bible.md`, `.json`): this missal's own German chants against Allioli's Bible. Each line is found by its Latin among the verses of the chapters it cites (Allioli's numbering differs in some Psalms). Where the Missal sings the Vulgate's words (at least 3/4 of a line), Allioli is an independent translation of the same Latin: `agrees` (at least 0.6 of our content words, every line), else `differs`, to read; those read and found right are listed in `tools/data/checks/german_bible_read.txt` (`read`). Not the Vulgate (the Roman Psalter, a cento): never vouched for, since agreeing with Allioli there could be wrong. Line by line too (`agreedLines` in the JSON): a line whose Latin is the Vulgate's (3/4 of its words) and whose German has the Bible's (0.6) is vouched for on its own, whatever the text's other lines sing (the Roman Psalter's word in one verse); `review_data.dart` hides those lines. `app/tool/review_data.dart` leaves out what is vouched for. The other languages' own chants likewise (`--lang`, `docs/checks/LANG-bible.*`, read lists `tools/data/checks/LANG_bible_read.txt`), against the Clementine Vulgate (`--vulgate`) and a Bible numbered as it (Straubinger, Glaire, Douay-Rheims), or Capuchinhos (`--hebrew-psalms`: the Vulgate's Psalm taken in its Hebrew chapter(s)); words by their first five letters without the Bible's commonest (in more than 1% of its verses); where the Vulgate's verse numbers miss the line, the best run of up to four verses of those chapters (a control prints how often that agrees by chance). Straubinger and Capuchinhos translate the Psalms from the Hebrew, so a line the Vulgate alone has ("regnavit a ligno") differs there: `differs` is to read, not an error.
- `tools/bin/check_schott1962.dart` (`docs/checks/german-schott1962.md`, `.json`): our own German against the Schott of 1962 as the Abbey of Mariawald gives it online (Latin `<div class="LT">` and German `class="DT"`, a page per part; under copyright, private use only: compared, never shipped, and the report links to its pages instead of quoting them). Each text found by its Latin: probes of 20 letters every 15, the pages with most of them, then those adding most of the rest (three at most: a Gradual and its Tract are two pages), if they hold at least half (the site's transcription has typos, "nos derelinquat", "Humilitate", and names where ours has "N."); "sollemn" and "solemn" alike. Confirmed at 0.6 of our content words in Schott's German (control: 0.5% of prayers, 0.8% of chants and readings reach it by chance). Holy Week's ceremonies line by line (lines of 8 content words or more; control 11%, weaker evidence), a block confirmed only if all its lines are; the report lists the others. Its Latin without what it puts in parentheses (citations, Paschaltide's "(Alleluja, alleluja.)") and its verse marks (a bare "V", "R"), ours without `⦅…⦆` and `⟦…⟧`. A Mass whose part list lists no parts is fetched by following each page's "next" link (`data/sources/mariawald/follow.sh`). Not on the site: St John Bosco (under construction), the Chrism Mass, Holy Thursday; Holy Week's ceremonies are one block of ours, not a page of Schott's. `review_data.dart` leaves out what it confirms.
- `tools/bin/check_old_missals.dart` (`docs/checks/german-old-missals.md`, `.json`): what is left of our German against what the old missals print for it (even if too damaged to show: `MissalWitnesses`), by the same Latin, or in Wickel by the same readings. `confirmed`: at least 0.6 of our content words (stock words of prayers left out) are in the books; a control against unrelated texts of the same kind shows what chance scores (printed by the tool). A low score is no evidence of error (a book without Latin may give another Saint's prayer of a Mass with the same readings).
- `tools/bin/compare_missalemeum.dart` (`docs/checks/missalemeum.md`): Missale Meum also reads DO, through its own layer (`backend/resources/divinum-officium-local`: per Mass, which DO section each part takes, or a corrected text). Each of its sections, resolved to its words, against ours for the same file and section: `another text` (most words differ) or `words`. Their Commons are numbered their own way and some Saints' files are another Mass under DO's name (their 01-05 is St Telesphorus): only files that take a section from DO's file of their name are compared. Mostly they are wrong (another Common's prayer, OCR slips, their 1960 conditions); its first finds, checked in `missale62.pdf`: the Conversion of St Paul's Gospel (DO's `01-25r` takes C5-1's Luke 12:32; the Missal has Matt 19:27-29, C5b's: overlays in every language), St Placid's Secret (C3a's, "Munera tibi… nostrae devotionis", not C3's; C3a's "nostra" a Latin misreading), St Sabina's Postcommunion (DO's `s/Vírginis et //` misses the ablative "Vírgine et"; French and German had "Virgin" too; the German missal fill now holds a "Jungfrau" the Latin has no Virgin for).
- `tools/bin/check_readings.dart` (`docs/checks/readings.md`, `.json`): every reading (Lessons, Epistles, Gospels, the readings of Holy Week's ceremonies) in each language against the Bibles of that language, and the Latin against the Clementine Vulgate. Bibles in `.cache/bibles/` (git-ignored), used only to compare, never shipped: en Douay-Rheims, CPDV, WEB Catholic; fr Glaire, Crampon 1923; es Scío, Straubinger (under copyright), Biblia libre; pt Capuchinhos (under copyright), Bíblia Portuguesa Mundial; de Allioli, Grünewald 1924 (NT). CrossWire's modules converted by `bin/sword_bible_to_usfm.dart` (`planFromCanon`: SWORD's `canon_*.h`; zText4). A reading is found by its citation, or where a Bible numbers it otherwise (Crampon's Malachi 3:19-24, Sirach) by the run of verses whose words it has; scored by its words in order (longest common subsequence of five-letter stems, a Bible's commonest words left out: unrelated passages score under 0.25). Verse by verse and sentence by sentence only against a Bible at 0.7 or more (the same translation: DO's English is mostly Douay-Rheims, its French Glaire): a verse the Missal's Latin reads (by the Vulgate) that the translation lacks (`missing verse?`, to read: a free rendering can miss the words), or one it leaves out that the translation has (`added verse`). Its first finds: Holy Tuesday's and Wednesday's Passions were only their last verses in every language (DO's `(sed rubrica 1955 aut rubrica 1960 hæc versus omittuntur)` before the final part removes back to the last condition, in DO's own engine too): fixed in `readDo` (`_fixSource` in `do_source.dart`: the repeated Munda cor and its condition taken out, conditions DO writes at a line's end put on their own line, the Portuguese citation, the French cut at 14:32), the German from Allioli as the other Holy Week readings (`holyWeekSections`); DO's English 09-22o and French 09-07pl Lessons are another Mass's (not shown).
- `tools/bin/check_spanish_missals.dart` (`docs/checks/spanish-missals.md`, `.json`): our Spanish against hand missals in `data/sources/` (git-ignored): the Eucologio romano (Barcelona, c. 1877, public domain) and El misal de los fieles (Alfons Maria Gubianas, OSB, of Montserrat, 1917; he died in 1941: public domain in Spain since 2022, life + 80, and in the US), OCR printing one Spanish heading over Latin and Spanish columns (`shared`); and Misa Tridentina (Patrimonium 2014, an EPUB: Germán Prado's Spanish of Lefebvre's missal, 1946, protected in Spain: reference only; `epubPairs`, the EPUB unzipped), which has the Lenten ferias and Paschaltide's weekdays; Fr. Justo Pérez de Urbel's *Misal diario, año cristiano* (Aguilar, 3rd ed. 1963; HathiTrust's OCR, a heading then the Spanish column then the Latin: reference only, the most complete of them); and two daily missals with every Saint, archive.org's OCR (`_djvu.txt`, in `data/sources/Misal diario …/`): Lefebvre's *Misal diario y vesperal* (1962) and P. Ribera's *Misal diario* (1957), reference only, read by `djvuBook` (cut into pages at the page-number lines; the Spanish column is on the left, so each line's words are mirrored for `readBook`). A scan clips words at the column's edge and a section runs on into the commentary: a text is also found by its Latin words at the section's start, and a word of ours counts by its first or last five letters. Confirmed: 0.6 of our content words in the books' text of the same Latin, with the same control as the German. Both mostly print the Sundays and great feasts DO's Spanish already has, so they reach few of ours.
- Spanish Propers from two public-domain missals read by OCR: Pulido y Espinosa's *Misal romano* (1851, `data/sources/espinosa.pdf`) and Romero Molinero's *Nuevo Eucologio romano* (1846, `data/sources/eucologio.pdf`, the University of Cádiz's scan). `tools/ocr/` (Python 3, opencv, scikit-image; Tesseract 5 with tessdata_best spa/lat in `.cache/tessdata`): `scan_ocr.py` reads a page's scan image alone (a watermark the library lays over it as an image of its own never reaches the OCR), enlarged, flattened, in three versions (as scanned; the ink alone by three brightness classes, ink / show-through / paper; minus the reverse page, mirrored and aligned, when it fits), each read and the best line of each kept by its known words; two columns, where a gutter or a printed rule runs down at least three bands of the page (fitted as a slanted line: the scan's skew), read apart, Latin allowed. `scan_match.py` finds each Spanish gap in a book's running text by DO's Spanish before the exclusion (the words to look for, never copied), cuts it at the headings before and after it (Pulido's in full, the Eucologio's in capitals or shortened, "Secr.", "Com."), the cleanest of the copies of a text printed twice; then the checks: a heading of its kind before it, most of the other translation's words, its length against the Latin's, "N." and the Saints' titles and names in the Latin, the Latin's lines, each verse of a chant against the same verse, every word known once mended, today's accents by Hunspell's Spanish dictionary (`.cache/dict/es.*`, `dictionary-es` 4.0.0; `spylls`), a Common's Saint's name made "N."; writes `tools/data/translations/es.pulido1851.json` and `es.eucologio1846.json` (`_source`: the book, as the reader credits it) and `docs/checks/spanish-scans.md`. Every text is read against its Latin (`make_scan_review.py` writes `es.scans-review.json`: another prayer left out, misreadings corrected, the rest listed as right; read by Claude 2026-11-20, to be confirmed by a reader); a text it does not list is held back ("not read yet"). Each translator's "tú" or "vos" kept as written. The importer reads a `LANG.NAME.json` with a `_source` after `LANG.json` (`OwnTranslations.books`), only for sections still empty. `spell_check.py` lists the words the dictionary does not know. `scan_match.py` seeks the sections these books already fill too (else a run after an import would drop its own texts). `overlap_check.py` (`docs/checks/spanish-overlap.md`): each text of `es.json` and of the books against the protected Spanish missals (Lefebvre, Ribera, Pérez de Urbel, Prado, Gubianas's 1936 Breviary, DO's Spanish before the exclusion without this missal's records), by six-word runs; flagged at half its runs in one book and 0.2 more than in the public-domain books and DO's Spanish as shipped: translate it anew from the Latin. Nobody reads Spanish for this project: Claude reads each new text against its Latin.
- Spanish Old Testament readings from Torres Amat's Bible (1836, the Princeton copy's OCR on archive.org, `.cache/bibles/torresamat-ocr/`): `tools/bin/torres_amat_to_usfm.dart` (books by the left pages' running heads, a chapter at a heading's "1" or once the Vulgate's count is reached, notes cut at the page foot, "1 1" read as 11; each chapter's verse count against the Clementine Vulgate's, a chapter left out if it differs; `TA_DEBUG=BOOK` traces it) → `.cache/bibles/spaTorresAmat`; `tools/ocr/bible_repair.py` → `spaTorresAmatClean` (Hunspell's words, the 1836 spelling rewritten when one rewrite is a known word, "álos" → "a los", a word split without its hyphen joined; a verse with a doubtful word left out) and the verses corrected by hand, `tools/data/bibles/torres_amat_verses.json` (null: cut off in the scan). `bible_gaps.py` lists the verses a missing reading needs that the repair left out; `bible_used.py` the verses the filled readings use, to read. Where that scan fails, the same translation in Subirana's one-volume edition (Barcelona, 2nd ed., c. 1894, `data/sources/lasagradabiblia.pdf`, archive.org `lasagradabiblia0000dfel`): its text layer in reading order by `tools/ocr/pdf_columns.py` (PyMuPDF; two columns, the notes at the foot left out, "4" read for "á"), `torres_amat_to_usfm.dart --keep-all` (Subirana's book names; a chapter heading believed past the last one taken; a second conversion with `--near-headings`, the older rule, gives some chapters the first loses), `bible_repair.py`, then `bible_merge.py`: verse by verse, the 1836 text first (`--trusted`: the 1894 text first would bring its own misreadings into readings already read), each 1894 chapter only where its verses match the same chapter of Straubinger (compare only) better than its neighbours, a verse far longer than Straubinger's left out (it ran on into the next), the hand corrections last (also verses no scan gave), and the Clementine Vulgate copied in as `latin/` (`--latin`), so that `_missalVerses` keeps only the verses the Missal reads and refuses a cento (Ecclesiasticus 44-45, the Confessor Bishops' Lesson) as for Allioli. Spanish Epistle titles DO never gave (St James, St John, St Jude): `spanishEpistleTitle`, after DO's own. The importer's `--bible2 LANG=DIR` (`DoLanguage.secondBible`) fills what the first Bible cannot; Spanish Old Testament titles from the Latin's (`spanishLine`, `_spanishTitle` in `vernacular_rubrics.dart`). `scan_match.py` also accepts a word Hunspell knows, and writes the texts still to read to `.cache/scan_unread.json` (only those whose Latin no read text has). A third book, Gubianas's *El misal de los fieles* (1917, public domain: he died in 1941), from Google Books' PDF with its text layer: `tools/ocr/pdf_spanish_column.py` writes the Spanish column of each page (cut at the gutter; a centred heading across it kept whole) as the page folder `scan_match.py` reads (`.cache/gubianas`). `scan_match.py` weighs each book on its own (two books are two translations, never rivals; two places of one book that differ are), in the order of `BOOKS`, a section's earlier book first, so that adding a book changes no text in use. A book printed beside its Latin (`pairs.jsonl`, both columns with each line's height) is searched by its Latin first (`tools/ocr/parallel_match.py`: the Latin column cut into blocks at its headings and at lines across both columns, the gap's Latin matched against one block or two, a Gradual and its Tract, by shared stems and by how much of the Latin they hold; the Spanish taken from the line level with the block's start to the next Spanish heading; a drop capital read apart put back, "Ps . 131." and "y ." written as `shape` reads them, "Salmo." and "y.", since `scrub` drops one-letter marks): no other translation needed to find it. The drop capitals often cost a text its first words ("Mis ojos" read "Ojos"): read every such text's opening against the page image. The pages holding a text not yet taken are read a second time by Tesseract (`tools/ocr/pairs_ocr.py`: each column on its own at 300 dpi, `lat` and `spa` from .cache/tessdata; the text layer's lines and heights kept, a line taking Tesseract's reading where it holds more known words; `pairs-ocr.jsonl`, which `scan_match.py` prefers).
- Holy Week's ceremonies in German (DO has them in Latin and English): `tools/data/translations/de_holy_week.json` (Latin line → German, hand-written, reviewed 2026-11), laid out as the Latin by `lib/holy_week.dart`, the long readings from Allioli by their reference (`readingFromBible`); shown as this missal's own translation. A line whose Latin is a line of the Ordinary (the Vigil's Mass, Dominus vobiscum, Kyrie) takes the German Ordinary's own (`ordinaryGerman`, by `latinKey`); a line that is one to three whole verses (a psalm verse with its "⟦21:2⟧", an antiphon, under a reference or a "Psalmus 147" heading) takes Allioli's (`versesFromBible`: 0.85 of the words each way; the `*` where our German has it, God's pronouns as ours). The lines taken whole from the Bible or the Ordinary: `docs/checks/german-holy-week.json` (`trusted`).
- Calendar (`calendar.jsonl`): DO's own engine (`tools/do/golden.pl`, Perl) decides each day. Under
  the 1960 rubrics a year depends only on Easter's date and leap year, so the file holds the days
  of each of the 69 kinds of year (1583–4099); the importer checks that two years of a kind agree.
  Each day records the source `file|section` of every proper and commemoration (the harness
  mirrors DO's choice and checks it against DO's text), plus Gloria, Credo, Preface, dismissal.
  Colours are decided in `calendar_import.dart` (DO's are a rough guess). Days with several Masses
  (Christmas, All Souls, Holy Thursday) list the others in `otherMasses`. DO source fixes for the
  calendar live in `golden.pl` (`fix_sources`); Mass titles DO writes wrong, in `calendar_import.dart` (`_titleFixes`); commemorations from another Common than the Missal's (`_commemorationFixes`: St Mark, Pope, from C4b), and a commemoration DO gives at the Collect only completed from its feast's sources (`_completeCommemorations`: the Ascension Vigil). A sung Mass (the solemn form) keeps one privileged commemoration only (n. 111 a, `MassPropers.sung`, `_privileged` in `mass.dart`: n. 109). Not done:
  votive Masses other than Our Lady's (DO has no others) (the Pope's anniversary prayer is left out on purpose: it
  changes with each pontificate).
- Feasts of particular calendars (`tools/lib/local_feasts.dart`: file → region `usa`, `america`, `poland`,
  `bohemia`, `local`): Masses DO has outside the general calendar (its "Rubrics 1960 - 2020 USA" calendar's,
  Our Lady of Guadalupe, the Polish proper's `…pl` files, which no DO calendar uses, St Sigismund's,
  a few others), offered beside the day's Mass on their date. DO decides: `golden.pl` (`MISSALE_LOCAL`, a JSON
  of date → files) runs each date again as if a particular calendar put the feast there, the general
  calendar's Saint commemorated, and keeps it where it wins (`localMasses`, then `dayEntry` drops one over a
  general feast of a higher class); `import_calendar.dart` reruns DO when the list or the overlays' `[Rank]`,
  `[Rule]`, `[Officium]` change (`local.stamp`). Their Latin titles, classes (III; the Polish patrons I),
  Commons (C3a for groups of Martyrs not Bishops, where DO's USA files say C3, "paritérque Pontíficum") and
  `[Name]`s are this missal's overlays (`tools/data/do/missa/Latin/Sancti/`, which `golden.pl` reads too,
  `MISSALE_OVERLAY`), their translated titles `_feasts` in `day_titles.dart`, their names `saint_names.dart`.
  The app: `MassDay.local` (the region, shown under the class: `local-REGION` in `labels.dart`), first among
  `otherMasses`; `MissalCalendar.localFeasts` (the calendar header's `local`); the occasions' group
  "Missæ pro aliquibus locis", each where it is next said (`OccasionMass.date`). Left out: older rubrics'
  files (octaves, vigils, feasts removed in 1955/1960), Masses the general calendar has on another date, files
  without texts. Most have no translation yet (`docs/checks/days.md`, rows).
  The Brazilian proper (`brazil`): DO has it for the Office only (`horas/Latin/Sancti/Brasilia/`, calendar
  `Tabulae/Tempora/Brasilia.txt`), so its Masses are this missal's files (`Sancti/MM-DDbr`, the Eucharistic
  Heart `Tempora/Pent03-4br`), their Latin from the page images of Keckeisen's *Missal Quotidiano* (1947;
  only the Latin, his Portuguese is protected), classes and dates as DO's Brazilian calendar for 1960 (Aparecida
  12 October, I class; the book of 1947 still has 7 September); DO's `Sancti/05-03t` for the Finding of the
  Cross, which Brazil kept. A file DO lacks is read by DO's own parser through a path relative to its Latin
  folder (`%own` in `golden.pl`; `checklatinfile` wrapped too, as DO tests a Temporal file on disk); a key of
  the Temporal (`Tempora/Pent03-4`) puts the feast in that day's place (DO's `tempora` table). The paths
  reach Cygwin's Perl relative (`MISSALE_LOCAL`, `MISSALE_OVERLAY`). The app dates a Temporal one from Easter
  (`_localDate` in `occasions.dart`, `PentNN-D`). Their translations: `translations/LANG.json`; the Bibles
  fill the readings, cut where the Missal stops in a verse (`_passages`: Is 55:3, Apoc 12:14); Lasance's
  matches that are another text are refused (`missalRefused` in `missal_fill.dart`).
  The 1962 Missal's own "Missae pro aliquibus locis" (`local`): `Sancti/MM-DDloc` (`…locb` a second on the
  same day), from its page images, those that are a Common (or another feast's Mass, by `vide` or `@` per
  section: the Finding of St Stephen takes 26 December's sections one by one, as `vide Sancti/12-26` would
  bring its rule's Christmas Preface and Credo) with prayers of their own; the rest are in `docs/TODO.md`.
- Votive Masses on a day of the IV class (1960 rubrics nn. 387-389, 423), added by the app
  (`MissalCalendar._withVotives`, `MassDay.votive`) to the day's `otherMasses`, so the masthead offers
  them like Christmas's three: Our Lady's (the season's Saturday Mass DO gives nearest, C10/C10b/
  C10c/C10Pasc, without Gloria and Credo; Kyriale Mass X) and, on a feria outside Christmastide, the
  daily Mass for the Dead (Common C9: "Fidélium, Deus", Apoc 14:13, John 6:51-55). Titles:
  `votive-bvm`, `votive-requiem` in `labels.dart`.
- Masses for occasions (home screen "Missæ votivæ", `features/occasions/`; `core/occasions.dart`): Masses with no date of their own, each built as it would be said today (the season gives the Tract or the Paschaltide Gradual, a Common's Paschaltide Mass, the season's Preface unless the Mass has its own), from its file's `[Rule]` (`PropersBook.rules`: Gloria, Credo, Prefatio) and opened in the Ordinary screen (`OrdinaryScreen.occasion`, no date row): the daily Requiem with its three sets of prayers (C9 `Oratio`/`Oratio1`/`Oratio2`), All Souls' three and the Chrism Mass as the calendar gives them, Our Lady's five votive Masses (C10a/b/c/Pasc/C10), the Pope's election and anniversary (`Coronatio`), the Propagation of the Faith (`Propaganda`, violet), the Dedication's anniversary (C8), and the Commons of the Saints (a second Mass of a Common, `-1`, told apart by its Introit). Titles: `votive-KEY` in `labels.dart`. Masses DO has not, written from the Missal of 1962 (`data/sources/missale62.pdf`, read from its page images for the accents; j for i, as DO writes) as this missal's own files in `tools/data/do/missa/Latin/Commune/` (listed by `properFileIds` with DO's; not named `C9…`, which are looked up among the breviary's Commons): `Sponsis` (the Nuptial Mass, listed among the Masses for various needs after the bishop's anniversary, where the Missal has it, and in the group of the most used at the top of the screen with the Requiem of burial and the Holy Spirit's (for Confirmation: the Missal has none of its own), `frequent`; its blessing in `BenedictioNuptialis`, `…1`, `…2`, said inside the Ordinary through the record's `insert`: `MassDay.insertions`, before the Ordinary's line whose Latin begins "Líbera nos, quǽsumus" and "Pláceat tibi"), `Obitus` (day of burial; `…1` the third, seventh and thirtieth day), `Anniversarium` (`…1` for several; its readings All Souls' second Mass's). Their translations: Lasance and the Bibles where they match, Schott 1894 and the other German missals where they match, else this missal's own (`translations/LANG.json`; a block's "Orémus." is DO's `[Oremus]`, left out of a translation; German rubrics without Latin words, which the German missal fill would count as German: "Domine" counted cuts the scans' columns wrongly; our own ceremonies, which quote the Latin's incipits, are left out of its vocabulary as Holy Week's are, DO's German ones count, and a word a blessing's cross splits, "seg ✠ nen", counts whole). A parenthesis naming the person, "(fámulæ tuæ N.)", is text, not a rubric (`_textParenthesis`). The weekly votive Masses (the Missal's "Missae votivae" I, Monday to Friday, `_weekly`: `Trinitas`, `Angeli`, `Joseph`, `PetrusPaulus`, `Apostoli`, `SpiritusSanctus`, `Eucharistia`, `Sacerdos`, `Crux`, `Passio`, `CorJesu`; IV class: no Gloria but the Angels', no Credo, their own Preface or the season's): written from the Missal's page images, checked word by word against its OCR; a part's seasonal form is a section of its own, `PartP` in Paschaltide (Sts Peter and Paul's Introit, Offertory and Communion, the Holy Cross's Collect) and `PartS` after Septuagesima (the Holy Spirit's Offertory and Communion without their alleluia), chosen by `record` in `occasions.dart`; the Holy Spirit's prayers "ad postulandam gratiam" and the Apostles' for one Apostle are `…1`, offered as Masses of their own (`_otherPrayers`); the Sacred Heart's takes the feast's sections by reference. The votive Masses taken from feasts (rubrics nn. 308-309, `_feasts`): `NomenJesu`, `PretiosissimusSanguis` (red; its Collect without "sollémni cultu", as the Missal says for votive use), `ChristusRex`, `SanctaFamilia`, `ConceptioImmaculata`, each taking the feast's sections by reference, with its own Tract (the Gradual without its Alleluia, then the Tract: DO's feast `[Tractus]` holds the Tract alone), Paschaltide alleluias and `…S` Offertory or Communion without the alleluia the feast sings. Their translations: DO's of the same Latin elsewhere where it has it (`{"do": …}` in `translations/LANG.json`), the German missals, else this missal's own. The Masses for various needs ("Missae votivae ad diversa", group `needs`, `_needs`): `EligendoPapa` (red), `AnniversariumEpiscopi`, `ProfessioReligiosorum`, `ProfessioReligiosarum` (white, II class: Gloria, `_secondClass`), `VocationesPetendas`, `VocationesServandae`, `VocationesReligiosae` (white), `DefensioEcclesiae`, `UnitasEcclesiae`, `Bellum`, `Pax`, `Mortalitas`, `RemissioPeccatorum`, `Peregrini`, `Infirmi`, `BeneMoriendi`, `Necessitas` (violet), IV class; a parenthesis inside a Gospel's text is written with dashes, as DO writes it (`- nescítis enim… -`); the sick's prayers for one person and for the dying, one or several, are `…1`, `…2`, `…3` (`_otherPrayers` takes a list); the other form of a text in parentheses, "(fámula tua infírma, pro qua)", "(-a)", "(eam)", "(quæ)", is text (`_textParenthesis`). The Orationes diversae for the living (Missal pp. [103]-[115]): this missal's `Commune/OrationesDiversae` from the page images, a variant per set (`Oratio1`…`Oratio35`; `2a` the second when the Mass is of Our Lady, `32a` for one captive), `diversaePrayers` among the votive prayers (titles `diversae-N`), set 8 ("pro seipso sacerdote") also among the joined prayers (a priest's ordination anniversary, n. 451). The Orationes diversae for the dead (pp. [122]-[128]): `Commune/OrationesDefunctorum` (`…p` for several; 2 and 13 are the daily Requiem's, left out of the chooser), at the end of `deadPrayers` (titles `defunctorum-N`); "(paréntum nostrórum)", "(nosque)", "(nostri)", "(nostræ)" are text (`_textParenthesis`). Which added prayers may be chosen: `addedPrayerAllowed` (no prayer twice, compared by its petition after the first colon, so the Church's freedom not in Pentecost XXIII's week, nor "pro quacumque necessitate" in XXII's; 2a for Our Lady, 2 otherwise; the Bishop not with the Pope; a priest's anniversary not on the great feasts).
- The absolution after a Requiem (Missal pp. [129]-[136], "ex Rituali Romano"): with the body present as `Commune/Obitus [Post Missam]`, after the Mass of burial, to the prayers at the grave; without it as `Commune/Anniversarium [Post Missam]`, after the third, seventh, thirtieth day and anniversary Masses (`requiemWith(absolution:)`, which also leaves out the Last Gospel). Its parentheses ("(ánimas eórum)", "(Requiéscant)", "(ancílla tua defúncta)") are text. Its chants: the library's Libera me and In paradisum (`dayChants` parts `libera`, `paradisum`, anchored in `Post Missam`); Ego sum and the Benedictus have no score yet. The Kyriale's Mass for Our Lady also on her Common and votive Masses (Commune files), not the Holy Family's.
- Prayers added to a Mass (`core/added_prayers.dart`), chosen for the Mass shown and forgotten when another date or Mass is shown (the Ordinary screen's playlist-add button, `_chooseAddedPrayers`; not for a Requiem or a Mass whose Prelude is the whole liturgy): `joinedPrayers`, said under one conclusion with the Mass's Collect, Secret and Postcommunion (1960 rubrics nn. 444-453: the Mass's prayer loses its conclusion, a heading names the added one, `MassPropers._withJoined`): the Pope's (`Coronatio`), the bishop's anniversary, the propagation of the Faith, and this missal's files from the Missal's pages, `ConsecratioEpiscopi` (its Hanc igitur not given: it rewrites the prayer, for the bishops' Canon only), `CollatioOrdinum`, `BenedictioAbbatis`, `BenedictioAbbatissae`, `ConsecratioVirginum` (`…1` for several), `BenedictioCoemeterii`, `ReconciliatioEcclesiae`, `GratiarumActio` (thanksgiving, also a wedding's 25th or 50th anniversary); the ritual ones (`ritual`, n. 447) leave only the privileged commemorations (n. 448). `votivePrayers`: one votive Mass's prayers, or a Mass for the dead's (`deadPrayers`: the daily Requiem's three sets, burial, the third/seventh/thirtieth day, the anniversary), last among the commemorations under their own conclusion, headed "Oratio votiva: …" or "Oratio pro defunctis: …", at a low Mass of the IV class (`allowsVotivePrayer`, nn. 461-463).
- A commemoration's heading ("Pro Dominica", "Pro S. Anastasia", "Pro Octava Nativitatis."): a translation whose block lacks it (its text came from the same prayer elsewhere, which has none) or leaves it in Latin gets it in its own words (`_headings` in `propers_import.dart`, the language's `fromLatin`, else `lib/headings.dart`; a filled block shared with other files is copied first). DO's includes in the ceremonies, `&DominusVobiscum` (the first two lines of `[Dominus]`) and `&Gloria` (the Gloria Patri after a psalm), are written out at import from each language's `Ordo/Prayers.txt` (`expandIncludes`); the Introit's `&Gloria` stays an include (the app leaves it out in Passiontide), `&Glória` written `&Gloria`. On Good Friday and the Easter Vigil the Prelude is the whole liturgy, Mass included (`fullText`: no Ordinary shown).
- Review of this missal's own translations: `app/tool/review_data.dart` writes each text beside its
  Latin as JSON (one file per language) for the review artifact
  (https://claude.ai/artifact/VnZjdVwcLBdyjrZKTszcQ3); reviewers' verdicts are in its database,
  collection `reviews_LANG`, a document per text; a line whose translation is one already trusted for the same Latin (the Ordinary's, DO's, a Bible's or a hand missal's elsewhere, `german-holy-week.json`, a line the Schott of 1962 confirms: its `confirmedTexts`) or the same words ("Alleluja") is left out (`hidden`), and a text with nothing left is not reviewed (a ceremony keeps its rubrics) (`Sancti~01-21:Oratio`: status ok|fix, note); Holy Week's ceremonies reviewed part by part, from heading to heading (`Tempora~Quad6-6r:Prelude~3`); Claude's suggested verdicts (the page's "Ask Claude", a batch per click) in `ai_LANG`, hints only.
- Source fixes live in `tools/lib/ordo_import.dart` (`textFixes`, `kindFixes`, the Ite/Requiescant split,
  `_greetingsAsVersicles`: every "Dóminus vobíscum" ℣. and its answer ℟., where DO has some as S./M.),
  never in the generated JSON; a conclusion a DO translation has wrong: `_conclusionFixes` in
  `propers_import.dart` (English `[Qui tecum]` is a copy of `[Qui vivis]`). A translation's closing
  conclusion other than the Latin's (DO's Spanish Advent II "Qui vivis" for "Qui tecum") becomes its own
  wording of the Latin's: `_matchConclusions`. Fixes to DO's Propers
  texts: `_properFixes` in `propers_fixes.dart`, a part of `propers_import.dart` holding its correction tables (Carmel's Introit "assumptione" → "solemnitáte"); letters DO's translations misread from their
  scans (Portuguese "Inorada" for "morada", French "certainernent"), each checked against the Latin:
  `_misreadings`, per language, applied wherever the text occurs. Corrections to the
  scanned missals' OCR: `tools/lib/missal_fixes.dart` (only misreadings, each confirmed in the second
  OCR or another missal, and a marked misprint of the book set right by the Bible it follows; the importer warns when one
  no longer finds its text). Texts neither OCR gives usable, assembled by hand from both readings:
  `tools/lib/missal_texts.dart` (each fills every section with the same Latin, laid out as DO's; a verse the book
  does not print comes from the Bible it follows and is named in `missalTextSources`;
  `bin/missal_readings.dart` shows the two readings of what is still missing).
- Silent prayers (`silent` in guide.json) can be hidden; each run collapses to a marker that keeps
  its cues. Page mode (`lib/core/pagination.dart`): every section starts a page; pages break
  between units, headings/rubrics keep with the next unit, a unit taller than a page is split
  between lines (side by side both columns share a line grid, `ReadingStyles.lineGrid`, so clean
  points exist); both page edges are masked, and a blank screen after the text lets the last page
  start at the top;
  the reading position (`PagedReader`: the unit at the top of the screen, by its `anchor`, a section and
  its first Latin line, else the units before it) is kept through any change of layout (a setting, a
  score loaded, page mode on or off) and taken again on each scroll or page turn;
  Android volume/page keys are caught in `MainActivity.kt` (channel `missale/page_keys`).
- Reading options (Settings › Reading, `ReadingOptions`): `boldResponses` (the Latin line's kind decides, `LineKind.isPeople`: the translations' speakers vary); `compactText` (`compactRows`: a line repeated word for word in one block becomes one row with `times`, and `alternate` when said in turns: "S./M. (3×) Kýrie"; the third Agnus Dei differs, so "(2×)" and its own row); `rubricsOnly` (with the translation on, only its rubrics, headings and the guide: the prayers in Latin alone, `translateSpoken` in `buildRows`, `ReadingOptions`, `MassPropers`; never side by side); `justifyText` (`ReadingStyles.justify`); `propersOnly` (day's Mass only: the rows the day's Propers fill, a heading naming one, the Gospel's announcement; not the common Communicantes; `sectionShowsTitle` hides what is left empty).
- Text size (`textScale`) also scales the interface (`ScreenMetrics.interfaceScale`, 0.8–2; Interface size is an adjustment on top) and the reader's titles (`ReadingScale`). Settings' sample (lorem ipsum, as the reader draws it) follows the slider while dragged; the rest changes when it is let go.
- Android widget (`DayWidget.kt`, label "Missa hodierna", channel `missale/widget`): runs without Flutter, so `lib/data/day_widget.dart` gives it 400 days ahead (renewed below 300, or when the language or the translation changes), worded as `DayMasthead` words them, and the theme's colours and font files, in SharedPreferences `missale_widget`. Text views in a widget cannot use an app's fonts, so the masthead is drawn as one bitmap, with the fonts of `flutter_assets`, and leaves out the ✠ and then the translated title on a small widget. The day's colour is a small chasuble (`VestmentIcon`, the same path in `DayWidget.kt`), none on e-ink (`monochrome`). Redrawn by an inexact RTC alarm after midnight, every 6 h as a fallback.
- Themes: classic, night, OLED (pure black), e-ink (pure black/white, no animations, rubrics marked
  by a left rule since italics mean "translation"; no greys from a seed: `_einkScheme`, every control
  framed, the selected chip black with white text). Page mode turns pages with taps and volume/page keys.
- Chant: pre-rendered SVG scores, no audio. Open source release. Plan: the chant library, ♪ links
  from the Mass's sung parts, and scores inline, chosen in Settings. Decided by a spike (2026-10):
  - Scores: GregoBase's database dump (github.com/gregorio-project/GregoBase, `gregobase_online.sql`:
    each score's GABC, transcriber and source book). Prefer the Vatican editions (Graduale 1908,
    Antiphonale 1912, public domain). The Kyriale is transcribed only from the 1961 Solesmes books:
    shipped only in the Vatican edition's notation (`withoutRhythmicSigns`: the Solesmes dots and episemas
    removed, never what the notes hold in brackets). The signs are Solesmes' editorial work, likely
    protected to 2031 in France and 2056 in the US (`data/SOURCES.md` "The Solesmes rhythmic signs"): a
    setting that showed them was removed (2026-11), and the GABC kept in `tools/data/chant/gabc/` is
    without them too.
  - Rendering with Gregorio (MiKTeX: gregoriotex, luamplib; Exsurge was tried: its Node layout
    guesses text widths, and its words stay text): GABC → `gregorio` → LuaLaTeX `--output-format=dvi`
    → `dvisvgm --no-fonts --optimize=all` (from DVI each glyph is defined once: 7× smaller than from
    PDF). The words in EB Garamond loaded from `app/assets/fonts` and turned into outlines with the
    notes, so the app needs no font for them. Three line widths, 9, 12 and 15 cm (`chantWidths`); the app
    picks by the column's real width in cm (`ChantScore.fileFor`: the widest engraving shown at 85% of
    its size or more, else the narrowest), so a 7" e-reader gets the notes at about their printed size.
  - Shared glyphs: the scores use some 200 distinct glyph outlines (the neumes, the letters), so each
    outline is kept once in `chant.json` (`glyphs`) and a score keeps only its `<use>`s and staff
    lines; the app puts the outlines a score uses in its `<defs>` (stored compact, at three widths).
  - One SVG per score, drawn in `currentColor` (themes recolour it), with the vertical band of each
    system (line of music) so the app draws and paginates line by line: staves are the 4-line groups
    of long `<rect>`s; a glyph of the notes' font (most of its glyphs on the staves) belongs to the
    nearest staff, words to the staff above them, a label just over a staff (`Schola`) to that staff. The width comes from the glyphs' ink (from their
    outlines), not dvisvgm's box, with a margin after the custos (the half note with a stem at a
    line's end, which shows the next line's first note: kept, as in the books).
  - On Windows the first LuaLaTeX run builds luaotfload's font database (very slow with all system
    fonts: `OSFONTDIR` set to an empty folder for `luaotfload-tool --update --force`); MiKTeX asks
    before installing a missing package, in a window.
  - In the app (`ui/widgets/score_view.dart`): each system is drawn as its own SVG
    (`ChantBook.systems` cuts a score by its bands and puts back the glyphs it uses), scaled to the
    column (`flutter_svg`, the ink from the theme via `currentColor`): `flutter_svg` draws nothing for
    an SVG of more than 1000 references, which a whole Credo or Gloria has
    (`test/data/chant_scores_test.dart` draws every system). In page mode each system is a unit and
    pages break between them. A hymn's further stanzas are GregoBase's `gabc_verses`, added to the
    score (`withVerses`); Veni Creator and Pange lingua come from the 1961 books (the 1908 Graduale
    notates only the first stanza). A score GregoBase lacks is written by this project in
    `tools/data/chant/own/ID.gabc` (ids from 1000000, read with GregoBase's by `readOwnChants`): the
    Litany of the Saints, DO's 1962 text sung to the Liber Usualis's tones (`lib/litany.dart`: Latin
    syllables as the chant books divide them, the last accent a step up; `bin/make_litany.dart`). Also
    Mass XVII's Ite, missa est (1000002), transcribed from a printed missal (its scan, git-ignored, in `data/sources/`).
    Fixes to GregoBase's GABC: `gabcFixes` (Christus vincit's Pope as "N."); every score: a line's
    clef repeating the clef in force is dropped (Gregorio draws it again in the margin from a font
    dvisvgm cannot read), `(Z-)` breaks get their custos, a capital after a one-letter initial is
    lowered (`A-déste`).
    A rubric naming a part is read before its score, and a row's people's action comes before the score too; `hideChantText` (inline only: `SectionChant.inScore`) leaves out the spoken rows of what a drawn score sings, translation included, to the end of its block, the next part or `_lastSung`.
    Settings: `chantMode` off / links (default: a
    ♪ before each sung part opens the day's score) / inline (the score before the words).
    The day's Kyriale Mass by its rubrics (`kyriale.dart`: Mass I
    in Paschaltide, IX/X for Our Lady, XI on Sundays, XVII on Sundays of Advent and Lent, XVIII on
    their ferias and vigils, II/IV/XII by class, XIV in octaves, XV/XVI on lesser days); Credo III;
    tones solemn on Sundays and feasts, ferial on ferias. Mass XVII's Ite (not in GregoBase) is this project's transcription.

## Data files
- `propers.LANG.jsonl` and `calendar.jsonl` are line stores (`tools/lib/line_store.dart` writes them,
  `app/lib/core/line_store.dart` reads them): a header line of JSON, then one JSON record per line.
  Propers: the header maps each file to its title, rank, rules and sections (section → record);
  identical blocks are stored once (a Common's prayer in every Mass that takes it); a record is
  `{"l": [[kind, text]], "w", "a", "c", "s"}` (when, align, conclusion, source). Calendar: the
  kinds of year in the header, a day per record. The app keeps a file as its bytes, decodes the
  header on opening (off the UI thread) and a record only when it is shown, so a language costs
  about its file's size in memory. `format` in the header must match both sides; after changing
  the format, bump `lineStoreFormat` in both and re-run the importers.
- Tools that check the app's data read the Propers back in the importer's shape with `readPropers`
  (`tools/lib/line_store.dart`); app tools and tests open them as the app does (`PropersBook`,
  `MissalCalendar`, `readStore` in `test/helpers.dart`).
- The Ordinary (`ordo.LANG.json`, ~65 KB) and `guide.json` stay plain JSON, read whole.

## Adding a translation
Each side has one language list; the tests list whatever is still missing for a new entry.
1. DO has the Mass in many languages (`web/www/missa/`: Francais, Deutsch, Italiano, Polski...):
   add its folders to the sparse checkout (`missa/LANG` and `horas/LANG/Commune`).
2. `tools/lib/languages.dart`: add a `DoLanguage` (DO folder, speaker prefixes, Gospel
   announcement; `ownTranslation`, the note for this missal's own translations; `bible`/`missal`
   if a public-domain source fills what DO lacks; `spelling` if the app's differs from DO's), run
   `dart test`, then the importers; add source fixes in `ordo_import.dart` and review the
   alignment report. What DO still lacks: `app/tool/translation_gaps.dart` (and
   `app/tool/occasion_gaps.dart`); own translations go in
   `tools/data/translations/LANG.json` (`tools/lib/translation_files.dart` explains the format),
   with no code to change. `tools/bin/translation_todo.dart LANG OUT FILE...` lists what given
   files lack, each section's Latin lines with DO's renderings of them elsewhere, and what can
   be taken already; `tools/bin/add_translations.dart LANG ENTRIES.json` appends the entries.
3. `app/lib/core/languages.dart`: add a `Language`, then `flutter test`; fill what
   `test/core/languages_test.dart` reports: the menus in `lib/l10n/app_LANG.arb` (a copy of
   `app_en.arb`, translated; then `flutter pub get`), labels in `core/labels.dart`, and the guide
   texts in `guide.json` (or `hasGuide: false` to show the guide in English for now).

## Commands
```sh
# regenerate the Ordinary (needs a checkout of DivinumOfficium/divinum-officium)
# a sparse checkout of DO lives in the git-ignored .cache/divinum-officium (at 56c89a3b, 2026-10-12:
# a later update brings Spanish Propers DO took from Lefebvre's protected missal, PRs #5780-#5831;
# leave them out: data/SOURCES.md, "The translations of the Ordinary")
cd tools && dart run bin/import_ordo.dart <DO>/web/www/missa ../app/assets/data
# Propers. What DO lacks is filled from public-domain sources, marked `source` in the data:
# --missal: data/sources/missal-en.pdf (Sunday missal, Lasance's New Roman Missal text) as
#   pdftotext -enc UTF-8 -layout data/sources/missal-en.pdf .cache/missals/lasance-sunday.txt
# --missal-ocr: the complete New Roman Missal, 1945 scan (archive.org the-new-roman-missal,
#   "_hocr.html"), columns rebuilt from the word positions:
#   cd tools && dart run bin/hocr_to_missal.dart ../.cache/missals/lasance1945_hocr.html ../.cache/missals/lasance1945.txt
#   its texts are used only if every word is known English; --witness gives a second OCR of the
#   same book (data/sources/lasance, HathiTrust's) whose words count as known. Held-back texts:
#   docs/checks/lasance-ocr-review.md (from the REPORT).
# --bible: readings still missing (https://ebible.org/Scriptures/engDRA_usfm.zip, unzipped
#   in .cache/bibles/engDRA; Spanish: --bible es=../.cache/bibles/spaScio, from CrossWire SpaScioNT and
#   the KJV USFM (ebible engkjv) for its versification:
#   cd tools && dart run bin/sword_to_usfm.dart ../.cache/bibles/spaScioNT/modules/texts/ztext/spasciont nt ../.cache/bibles/engkjv ../.cache/bibles/spaScio --modern-spanish;
#   French: Glaire's (CrossWire FreVulgGlaire, as for check_readings.dart) in .cache/bibles/frGlaire, with the
#   Clementine Vulgate's USFM copied into frGlaire/latin to choose the verses the Missal reads;
#   German: allioli.tsv of github.com/AlexBocken/allioli, in .cache/bibles:
#   cd tools && dart run bin/allioli_to_usfm.dart ../.cache/bibles/allioli.tsv ../.cache/bibles/allioli)
cd tools && dart run bin/import_propers.dart <DO>/web/www ../app/assets/data ../.cache/tmp/report.txt --missal en=../.cache/missals/lasance-sunday.txt --missal-ocr en=../.cache/missals/lasance1945.txt --witness en=../data/sources/lasance --bible en=../.cache/bibles/engDRA --bible es=../.cache/bibles/spaScio --bible2 es=../.cache/bibles/spaTorresAmatMerged --bible de=../.cache/bibles/allioli --bible fr=../.cache/bibles/frGlaire --schott "../data/sources/Das Messbuch der hl_ Kirche (Missale Romanum) lateinisch/b4020262" --pachtler "../data/sources/Messbuch fur das katholiche Pfarrkind/33433068249337" --wickel "../data/sources/Das Messbuch der römisch-katholischen Kirche/b3471237" --german-report ../docs/checks/german-missals.md   # ~1 min
# check the Lasance texts against the second OCR and the Saint Andrew Daily Missal (references only)
#   -> docs/checks/lasance-check.md: words out of order, places both books read alike against ours
cd tools && dart run bin/check_missal.dart ../app/assets/data ../.cache/tmp/report.txt ../docs/checks/lasance-check.md --witness ../data/sources/lasance --reference "Saint Andrew Daily Missal, vol. 4=../data/sources/saint_andrew"
# calendar: needs Perl, and CGI.pm unpacked in .cache/perl5/CGI-4.67 (from CPAN); ~4 min
cd tools && dart run bin/import_calendar.dart <DO>/web/cgi-bin ../app/assets/data
cd tools && dart test
cd tools && dart run bin/check_glyphs.dart ../app/assets/fonts

cd app && flutter analyze && flutter test

# list the Propers each translation lacks (docs/translation-gaps/), the day's ceremonies (Candlemas,
# Ash Wednesday, Holy Week, the absolution) and insertions (the Nuptial blessing) included
cd app && dart run tool/translation_gaps.dart ../docs/translation-gaps
# the same for the Masses for occasions and the prayers added to a Mass (by the calendar the
# Commons' seasonal chants are rarely used, so translation_gaps.dart misses them)
cd app && dart run tool/occasion_gaps.dart
# check the Latin against a scan of the typical edition of the Missale Romanum 1962 (e.g. the
# Church Music Association's PDF at musicasacra.com) -> docs/checks/latin-1962.md
pdftotext -enc UTF-8 MissaleRomanum1962.pdf missale.txt
cd app && dart run tool/check_latin.dart ../missale.txt ../docs/checks/latin-1962.md
# word by word, against the Internet Archive's scan (data/sources/Missale-Romanum-1962-...pdf, rough
# OCR): its two columns rebuilt from the layout, then the consonants the OCR reads reliably compared;
# lists the words whose consonants differ from a real word the edition has there (most OCR or
# spelling conventions: solemnitas, millia, bracchium)
pdftotext -enc UTF-8 -layout data/sources/Missale-Romanum-1962-Roman-Missal-color-latin_text.pdf .cache/missale/layout.txt
cd tools && dart run bin/layout_columns.dart ../.cache/missale/layout.txt ../.cache/missale/missale.txt
cd app && dart run tool/compare_latin.dart ../.cache/missale/missale.txt ../.cache/missale/compare.md
# a cleaner scan of the typical edition (data/sources/missale62.pdf, ABBYY OCR): the same two steps,
# then compare_latin.dart and check_latin.dart on .cache/missale62/missale.txt (its first finds, seven
# misreadings of DO's Latin, are in _misreadings 'Latin'; check_latin's "not found" there are mostly
# openings its large initials garble, and compare_latin's remaining words mostly OCR (ilium, tune) or
# the edition's spelling (solemnitas, natalicia, bracchium), or another place it aligned with)
pdftotext -enc UTF-8 -layout data/sources/missale62.pdf .cache/missale62/layout.txt
cd tools && dart run bin/layout_columns.dart ../.cache/missale62/layout.txt ../.cache/missale62/missale.txt
# our Latin and English against Missale Meum's (github.com/mmolenda/Missalemeum, MIT; cloned in
# .cache/missalemeum) -> docs/checks/missalemeum.md
cd tools && dart run bin/compare_missalemeum.dart <DO>/web/www ../.cache/missalemeum/backend/resources/divinum-officium-local/web/www ../app/assets/data ../docs/checks/missalemeum.md
# every day as the app assembles it -> docs/checks/days.md; each translation against itself
# -> docs/checks/consistency.md
cd app && dart run tool/check_days.dart ../docs/checks/days.md
cd app && dart run tool/check_consistency.dart ../docs/checks/consistency.md
# translated texts far from their kind's usual length against the Latin -> docs/checks/lengths.md
cd app && dart run tool/check_lengths.dart 0.72 ../docs/checks/lengths.md
# each translation against the Latin: names, titles, citations -> docs/checks/translations.md
cd app && dart run tool/check_translations.dart ../docs/checks/translations.md
# this missal's German chants against Allioli -> docs/checks/german-bible.md, .json (read by review_data.dart)
cd tools && dart run bin/check_bible.dart ../app/assets/data ../docs/checks/german-bible.md ../docs/checks/german-bible.json --bible ../.cache/bibles/allioli
# the other languages' own chants (spanish/french/portuguese/english-bible.md, .json; the Vulgate given)
cd tools && dart run bin/check_bible.dart ../app/assets/data ../docs/checks/spanish-bible.md ../docs/checks/spanish-bible.json --lang es --bible ../.cache/bibles/spaStraubinger --vulgate ../.cache/bibles/latClementine --no-quote
#   fr: --bible frGlaire; en: --bible engDRA; pt: --bible porCapuchinhos --hebrew-psalms --no-quote
#   (--no-quote for a Bible under copyright: Straubinger, Capuchinhos)
# our Spanish against Spanish hand missals -> docs/checks/spanish-missals.md, .json (read by review_data.dart)
cd tools && unzip -o "../data/sources/MISA TRIDENTINA_ Misal del Domingo en Latín y Español.epub" 'text/*' -d ../.cache/missals/misa-tridentina
cd tools && dart run bin/check_spanish_missals.dart ../docs/checks/spanish-missals.md ../docs/checks/spanish-missals.json ../.cache/missals/misa-tridentina
# Spanish from the scanned missals (OCR ~22 s a page, resumable; then the matching, ~1 min)
python tools/ocr/scan_ocr.py data/sources/espinosa.pdf .cache/espinosa .cache/espinosa/vocab.txt 1-790
python tools/ocr/scan_ocr.py data/sources/eucologio.pdf .cache/eucologio .cache/espinosa/vocab.txt 1-900 --scale=2
python -P tools/ocr/pdf_spanish_column.py data/sources/El_misal_de_los_fieles.pdf .cache/gubianas   # Gubianas, text layer
#   then the pages holding a gap read again by Tesseract (PAGES as "12,13,40-45"; ~3 s a page)
python -P tools/ocr/pairs_ocr.py data/sources/El_misal_de_los_fieles.pdf .cache/gubianas/pairs.jsonl .cache/gubianas/pairs-ocr.jsonl .cache/gubianas-ocr PAGES
PYTHONIOENCODING=utf-8 python tools/ocr/scan_match.py      # then import_propers.dart
PYTHONIOENCODING=utf-8 python tools/ocr/spell_check.py
# Torres Amat's Old Testament (the _djvu.txt of lasagradabiblian04/06/08/10/12torr in .cache/bibles/torresamat-ocr)
cd tools && dart run bin/torres_amat_to_usfm.dart ../.cache/bibles/spaTorresAmat ../.cache/bibles/latClementine ../.cache/bibles/torresamat-ocr/lasagradabiblian*torr.txt
PYTHONIOENCODING=utf-8 python tools/ocr/bible_repair.py .cache/bibles/spaTorresAmat .cache/bibles/spaTorresAmatClean
# Subirana's edition (c. 1894) where the 1836 scan fails, merged under it (pip install pymupdf):
python -P tools/ocr/pdf_columns.py data/sources/lasagradabiblia.pdf .cache/bibles/subirana/torresamat1894.txt
cd tools && dart run bin/torres_amat_to_usfm.dart --keep-all ../.cache/bibles/spaTorresAmat1894 ../.cache/bibles/latClementine ../.cache/bibles/subirana/torresamat1894.txt
cd tools && dart run bin/torres_amat_to_usfm.dart --keep-all --near-headings ../.cache/bibles/spaTorresAmat1894b ../.cache/bibles/latClementine ../.cache/bibles/subirana/torresamat1894.txt
PYTHONIOENCODING=utf-8 python -P tools/ocr/bible_repair.py .cache/bibles/spaTorresAmat1894 .cache/bibles/spaTorresAmat1894Clean
PYTHONIOENCODING=utf-8 python -P tools/ocr/bible_repair.py .cache/bibles/spaTorresAmat1894b .cache/bibles/spaTorresAmat1894bClean
PYTHONIOENCODING=utf-8 python -P tools/ocr/bible_merge.py .cache/bibles/spaTorresAmatMerged .cache/bibles/spaTorresAmatClean .cache/bibles/spaTorresAmat1894Clean .cache/bibles/spaTorresAmat1894bClean --trusted .cache/bibles/spaTorresAmatClean --check .cache/bibles/spaStraubinger --fixes tools/data/bibles/torres_amat_verses.json --latin .cache/bibles/latClementine
#   then import_propers.dart ... --bible2 es=../.cache/bibles/spaTorresAmatMerged
# French prayers and chants from Guéranger's L'Année liturgique (the Internet Archive's PDFs
# lanneliturgiqu01gu..15gu in data/sources; Tesseract with tessdata_best fra and lat in .cache/tessdata;
# Hunspell's French, npm dictionary-fr, as .cache/dict/fr.aff/.dic): the text layer's columns, every page
# read again (~1 h), both matched, then the texts not yet read are in .cache/gueranger/to_read.json
python -W ignore -P tools/ocr/gueranger_columns.py .cache/gueranger/all.jsonl data/sources/lanneliturgiqu*gu.pdf
python -W ignore -P tools/ocr/gueranger_ocr.py .cache/gueranger/tess data/sources/lanneliturgiqu*gu.pdf
python -W ignore -P tools/ocr/gueranger_columns.py --tess .cache/gueranger/tess .cache/gueranger/tess.jsonl data/sources/lanneliturgiqu*gu.pdf
PYTHONIOENCODING=utf-8 python -P tools/ocr/gueranger_match.py .cache/bibles/frGlaire tools/data/translations/fr.gueranger.json .cache/gueranger/report.md .cache/gueranger/tess.jsonl .cache/gueranger/all.jsonl
#   read what it lists (copy to_read.json first: verdicts go by index), then
PYTHONIOENCODING=utf-8 python -P tools/ocr/gueranger_review.py SNAPSHOT.json VERDICTS.py...   # and run gueranger_match.py again, then import_propers.dart
# what is left against the old missals -> docs/checks/german-old-missals.md, .json (read by review_data.dart)
cd tools && dart run bin/check_old_missals.dart ../app/assets/data ../docs/checks/german-old-missals.md ../docs/checks/german-old-missals.json --bible ../.cache/bibles/allioli --schott SCHOTT --pachtler PACHTLER --wickel WICKEL
# our German against the Schott of 1962 (mariawalder-messbuch.de/as62, under copyright: downloaded
# for comparison only into the git-ignored data/sources/mariawald by its parts.sh, after node1.cfg)
# -> docs/checks/german-schott1962.md, .json (read by review_data.dart)
cd tools && dart run bin/check_schott1962.dart ../app/assets/data ../data/sources/mariawald/pages ../docs/checks/german-schott1962.md ../docs/checks/german-schott1962.json
# the Bible-filled readings against the Vulgate -> docs/checks/missal-vulgate.md
cd tools && dart run bin/missal_vulgate.dart ../app/assets/data ../docs/checks/missal-vulgate.md --bible de=../.cache/bibles/allioli --bible es=../.cache/bibles/spaScio --bible en=../.cache/bibles/engDRA
# every reading in every language against the Bibles of that language -> docs/checks/readings.md, .json
# (the SWORD modules from crosswire.org/ftpmirror/pub/sword/packages/rawzip/, unzipped; their
# versification from SWORD's include/canon_*.h; --zip for CompressType=ZIP, --wide for zText4)
cd tools && dart run bin/sword_bible_to_usfm.dart MODULE/modules/texts/ztext/frecrampon canon_catholic2.h ../.cache/bibles/frCrampon --zip
cd tools && dart run bin/check_readings.dart ../app/assets/data ../docs/checks/readings.md ../docs/checks/readings.json --bible la "Vulgata Clementina"=../.cache/bibles/latClementine --bible en "Douay-Rheims Bible (1899)"=../.cache/bibles/engDRA ...   # each language's Bibles, as listed in the report

# chant: the scores of tools/data/chant/catalog.json from GregoBase's dump
# (https://raw.githubusercontent.com/gregorio-project/GregoBase/master/gregobase_online.sql, in
# .cache/gregobase), engraved with Gregorio (MiKTeX: gregoriotex, luamplib) -> app/assets/chant/,
# app/assets/data/chant.json; ~1 h (three LuaLaTeX runs, one per width); --reuse redoes
# only the SVG preparation from the pages in .cache/chant (seconds)
# the Litany of the Saints (tools/data/chant/own/1000001.gabc), from DO's text, before the import
cd tools && dart run bin/make_litany.dart <DO>/web/www/horas/Latin/Psalterium/Special/Preces.txt
cd tools && dart run bin/import_chant.dart ../.cache/gregobase/gregobase_online.sql ../app/assets --tex "$LOCALAPPDATA/Programs/MiKTeX/miktex/bin/x64"

# app icon: re-render the sources, then regenerate the platform icons
cd app && flutter test tool/render_icon_test.dart && dart run flutter_launcher_icons
```

## Conventions
- Widget tests that load assets must preload them with `tester.runAsync` (real I/O), then
  `runAsync(() async {})` once more after navigation; use `openOrdinary` in `app/test/helpers.dart`.
- The interface is localized with `flutter_localizations` (gen-l10n, `app/l10n.yaml`): one
  `app/lib/l10n/app_LANG.arb` per language, English the template; `flutter pub get` regenerates
  `app_localizations*.dart`. Settings: `appLanguage` (menus, and the translation beside the Latin)
  and `showTranslation` (on/off; off is Latin only). The Mass's own Latin titles ("Ordo Missæ",
  "Missa hodierna") stay Latin; liturgical labels (dates, ranks, notes) are in `core/labels.dart`.
