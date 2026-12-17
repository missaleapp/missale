# To do

What is left before the first release, and after. Strike an item when it is done.

## Translation review

- [x] The Propers this missal translated itself: every text approved in the review artifact
      (2026-11-16; 452 texts: de 201, es 138, pt 56, fr 33, en 24), no change needed.
- [ ] Still not reviewed: the German Ordinary's own parts (`tools/data/do/missa/Deutsch/Ordo/`, the
      Canon and prayers in `textFixes`), and the rubrics translated in the tools (`french_rubrics.dart`,
      `french_holy_week_rubrics.dart`, `vernacular_rubrics.dart`, `headings.dart`): not in the review
      page, which shows the Propers only.
- [ ] The review page counts a text's uses by the calendar only: texts used through the votive
      Masses screen or an insertion (the Nuptial Blessing, the burial Mass) show as unused.

## Release blockers

- [x] The release build signs with the upload key from `app/android/key.properties` when it exists
      (`build.gradle.kts`), else with the debug key.
- [ ] The upload keystore itself (yours, kept out of git, backed up) and `key.properties` beside it:
      the steps in `docs/releasing.md`.
- [x] Where DO's translations of the Ordinary come from (`data/SOURCES.md`, "The translations of the
      Ordinary"): English, German, Portuguese clear of protected books.
- [x] Spanish Ordinary: 15 rubrics copied from Ribera's Misal diario (1957) and 5 prayers in his
      wording, translated from the Latin instead (2026-11-16).
- [x] Spanish Propers DO took from Lefebvre's Spanish missals left out (2026-11-17,
      `tools/data/excluded/es.txt`): 1,905 sections; Scío fills 505 readings; the 70 such lines in the
      ceremonies translated anew (`es-replace.json`, our own Vigil file), so they keep their Spanish.
- [x] Translate them anew (done 2026-11-28; 1,409 Spanish texts showed in Latin on 2026-11-17, none now,
      in the calendar or the Masses for occasions: `docs/translation-gaps/es.md`, `app/tool/occasion_gaps.dart`;
      `mass_test.dart` no longer exempts Spanish from the added prayers). 206 prayers and chants from Pulido y
      Espinosa (1851) and Romero Molinero's Eucologio (1846) by OCR (`tools/ocr/`), 112 from Gubianas's *Misal
      de los fieles* (1917), the five texts of the Ordinary (the Prefaces of the Trinity, the Dead, the Sacred
      Heart and Christ the King, the Communicantes), 124 Old Testament Lessons from Torres Amat's Bible (1836
      and c. 1894, OCR; `--bible2`), the Holy Week Passions from Scío's New Testament (`es.scio1797.json`); the
      rest, 812 texts, this missal's own translations from the Latin, in batches
      (`tools/data/translations/es_batches/`, `tools/ocr/gap_batch.py` lists the next, `merge_batch.py` checks
      each entry's lines, its rubrics in `_rubrics` and its overlap with the protected missals before merging
      it into `es.json`). No one reads Spanish for this project: every new text is read against its Latin by
      Claude and measured by `tools/ocr/overlap_check.py` (no text may share half its six-word runs with a
      protected missal); then read again by a second model, Sonnet 5.5, with Fable 5.2 on what was
      disputed (`docs/checks/spanish-review.md`, `tools/ocr/review_packets.py`): 12 texts corrected.
- [ ] Report the Spanish that DO took from Lefebvre's missals to DO, with this missal's texts in their place.
- [x] This missal's own Spanish measured against the protected missals (2026-11-20,
      `tools/ocr/overlap_check.py`, `docs/checks/spanish-overlap.md`): 75 texts of `es.json` shared half
      their wording or more with Lefebvre's, Prado's, Ribera's or Pérez de Urbel's missals (composed from
      DO's renderings of the same Latin elsewhere, Lefebvre's), translated anew from the Latin; none left.
- [x] French Propers: the Barroux's (DO's French) shipped by the abbey's permission (2026-12-11,
      `docs/permissions/barroux.md`): app only, its credit in About, out of the open licence. Confirmed
      (2026-12-17): this app, though the letter names "l'application Divinum Officium", and the texts in the
      public repository. Should the abbey ever withdraw it, build with `import_propers.dart --public-domain-first fr`
      (Glaire's readings, Guéranger's prayers and chants; 3,086 sections then still DO's: the Lenten
      weekdays' Secrets and Postcommunions, many Saints', the Commons, volume 12, Holy Week).
- [ ] Spanish: DO's credits give its Proper of the Seasons from the blog "El rincón litúrgico" (Iglesia
      del Salvador, Toledo; Lefebvre's texts came through it) and its Ordinary from Una Voce Sevilla's site.
      What DO's Spanish still has from them is measured against the protected missals only as far as those
      books reach; the Ordinary's other sources are unknown.
- [ ] Portuguese and German Mass texts: DO's credits name no source for them.
- [x] French Ordinary and Propers: nothing in common with the French books found (two public-domain
      Paroissiens of 1901, a missal of 1919, a 1948 supplement to Lefebvre's missal); no protected French
      Ordinary was at hand, so not proven.
- [x] The 1962 Missal's notated prefaces and Pater noster: the ancient tones, public domain (`data/SOURCES.md`).
- [ ] Never import DO's Spanish Propers taken from Lefebvre (PRs #5780-#5831) when updating DO.
- [x] The copyright holder in `LICENSE` and `LICENSE-TEXTS` and their copies in `app/assets/licenses/`:
      "Missale Romanum (missale.app@gmail.com)", the project's name and address (2026-12-17).
- [x] Merge `checks-and-fixes` into `main` (2026-11-16).

## Play Store

- [x] The privacy policy written: `docs/privacy-policy.html`, a standalone page. Update it with any
      change that touches data (the rating prompt below).
- [ ] Its URL for the Play Console: GitHub Pages from the public repository (Settings › Pages,
      branch `main`, folder `/docs`: https://USER.github.io/REPO/privacy-policy.html; free only for a
      public repository). Until then, if needed, the claude.ai copy shared as "anyone with the link":
      https://claude.ai/artifact/HPQE4JG2dVhhAGVmKPCfRT (delete it once Pages serves the page).
- [ ] A prompt asking to rate the app on Google Play (Google's In-App Review API, the
      `in_app_review` package): shown rarely, after real use (say the tenth Mass opened, never in the
      first week), never while reading the Mass, and at most as often as Google allows (it may show
      nothing). Also a "Rate the app" entry in Settings › About that opens the app's Play page.
      Only where Google Play is installed (many e-readers have none: then neither appears); the
      Play library is not free software, so an F-Droid build leaves it out (a build flavour).
      Check it adds no internet permission to the app, and update the privacy policy.
- [ ] The listing: description, screenshots (phone and e-reader), a 1024×500 feature graphic,
      the content rating questionnaire, the Data safety form.
- [ ] A closed test of 12 or more testers for 14 days (new personal developer accounts).
- [ ] Upload an App Bundle (`flutter build appbundle`).

## Before 1.0

- [ ] A release build tested on a phone and the e-reader: R8, the widget, the page keys, and the
      scores re-engraved after the bracket fix (1006, 1089, 1184, 2232, 272, 2923, 474).
- [x] The version: `0.9.0+2` for the closed test, the scheme in `docs/releasing.md` (2026-12-17); raise it
      for every upload.
- [x] `README.md` rewritten for the public repository (2026-11-16).
- [x] A fresh history for the public repository (2026-11-16): `main` starts from one commit; the
      old history, with the Solesmes-notation scores and the GABC with Solesmes' rhythmic signs, is
      kept locally only, on the branch `full-history` (never push it).
- [ ] Push `main` to github.com/USER/missale (public), then turn on GitHub Pages (`/docs`) for the
      privacy policy.
- [x] The package name `app.missale` (was `com.olenscki.missale`), before the first Play upload.

## After 1.0

- [ ] F-Droid as well as (or instead of) Google Play: the app has no network access and no
      trackers; it needs a build from source (the generated data is committed).
- [ ] iOS as a PWA (no App Store, no Apple account): the Flutter app built for the web
      (`flutter create --platforms web .`, `flutter build web`), installed from Safari with "Add to
      Home Screen", and readable offline:
      - a web manifest (name, icons, theme colour, `display: standalone`) and Apple's meta tags
        (`apple-mobile-web-app-capable`, `apple-touch-icon`, the status bar);
      - offline: Flutter no longer ships a service worker, so one of our own that caches the app
        and its assets (~33 MB: data 18, fonts 9.6, chant 5.7) on install; check Safari's storage
        limits and that iOS does not evict them (an installed PWA keeps its storage);
      - the Android-only parts guarded on the web (`kIsWeb`): the page keys (`page_keys.dart`; on
        the web, the keyboard's arrows and Page Up/Down instead), the screen's density
        (`screen_metrics.dart`: `devicePixelRatio`, no `xdpi`), the home-screen widget
        (`day_widget.dart`: none on iOS PWAs);
      - load time: the line stores are fetched whole; load a language's file only when chosen;
        the CanvasKit renderer is ~7 MB more (try `--web-renderer` options / Skwasm);
      - hosting on HTTPS (GitHub Pages from the public repository), a "version" check to pick
        up updates;
      - tested on an iPhone and an iPad (Safari, installed and not), and in desktop browsers.
- [ ] iOS as an App Store app, if wanted later: the same parts need a native iOS side (page keys,
      the screen's density, a WidgetKit widget), an Apple developer account (99 USD a year), and the
      licences allow it (MIT, CC BY 4.0; the GPL would not have).
- [ ] The absolution after a Requiem: scores for "Ego sum" and the Benedictus (the library has
      Libera me and In paradisum only).
- [ ] Portuguese readings from Matos Soares's Bible (from the Vulgate, editions 1932–1952) once it is
      public domain (1 January 2028 or 2029: confirm his death year), in place of this missal's own
      translations of the readings; not in the repository before then.

## Feasts not yet covered

The feasts of particular calendars are offered beside the day's Mass (`tools/lib/local_feasts.dart`,
CLAUDE.md "Feasts of particular calendars"): so far DO's USA calendar of 2020, Guadalupe, DO's Polish
files, St Sigismund, and the Brazilian proper (2026-12-14). A protected hand missal's Latin may be
transcribed (the Church's text, as Keckeisen's for Brazil); its translation never. Most important
first:

- [ ] **The 1962 Missal's own "Missae pro aliquibus locis"** (`data/sources/missale62.pdf`, pp. [138]
      to [218]; then the "Commune Sanctorum pro aliquibus locis", pp. [222] ff.), written as this
      missal's files from the page images, like the votive Masses.
  - [x] Those that are a Common with prayers of their own (2026-12-14, `Sancti/MM-DDloc`):
        Ildephonsus (23 Jan), Ferdinand (30 May), Mother of Grace (9 Jun), Veronica Giuliani
        (9 Jul), the Finding of St Stephen (3 Aug), Refuge of Sinners (13 Aug), Mother of the Divine
        Shepherd and Rose of Viterbo (4 Sep), Gregory the Illuminator (1 Oct). Roch (16 Aug) left
        out: St Joachim, II class, always outranks him.
  - [ ] Our Lady, whole proper Masses: of Good Counsel (26 Apr), Queen of All Saints and Mother of
        Fair Love (8 May), of Perpetual Help (27 Jun), of the Miraculous Medal (27 Nov); Mother of
        Mercy (a Common's, but on the Saturday before the fourth Sunday of July: a movable date).
  - [ ] The Most Holy Redeemer (23 Oct), the Holy Relics (5 Nov), All Holy Popes (4 Jul).
  - [ ] Saints with proper Masses: Gaspar del Bufalo (3 Jan), Margaret of Cortona (21 Feb, a
        Common with her own prayers and Epistle), Louise de Marillac (15 Mar), Benedict Joseph Labre
        (16 Apr), Joseph Cottolengo (29 Apr), Isidore the Farmer (15 May; DO's USA file has him on
        25 Oct), John Francis Regis (16 Jun), Emygdius (11 Aug), Helena (18 Aug), Catherine of Genoa
        (15 Sep), Leonard of Port Maurice (26 Nov).
  - [ ] The appendix's Help of Christians (24 May) is the Common of Our Lady with its own Collect,
        Secret and Postcommunion; the Polish file offered now has another Offertory and Communion.
  - [ ] The other Masses it gives for Saints of the general calendar (Ambrose, Francis de Sales,
        Benedict, Anthony, Vincent de Paul, Laurence of Brindisi, John Vianney, Bernard, Augustine,
        Teresa, Charles, John of the Cross): another Mass of the same feast, offered beside it.
  - Already covered through DO's files: Peter Chanel, the Finding of the Cross, John Nepomucene,
    Rita, John Baptist de Rossi, Help of Christians, Maria Goretti, Peter Claver, the North
    American Martyrs, Stanislaus Kostka (the Polish file's).
- [ ] **Spain** (the Spanish-speaking users after Latin America): Our Lady of the Pillar (12 Oct,
      I class), St Isidore of Madrid, St Ferdinand, Our Lady of Montserrat (27 Apr), St Teresa and
      St James as Spain keeps them. The Pillar's Mass of the 1950s and 1960s is a whole proper
      ("Colúmnam ducem", Ecclus 24:5-13, "In petra exaltávit", Luke 11:27-28; Ribera's *Misal
      diario*, 1957, pp. 1374 ff., its Latin only); Gubianas (1917, public domain) prints an older
      one (the Visitation's Introit, the Common of Our Lady), not to be used for 1962.
- [ ] **Latin America**: St Rose of Lima as Patroness of the Americas (I class; the general
      calendar's Mass, raised), Our Lady of Luján (Argentina), of Copacabana (Bolivia), of Coromoto
      (Venezuela), St Mariana of Jesus (Ecuador, 26 May), St Francis Solano, St Turibius as
      patron (Peru), Our Lady of Guadalupe as I class (Mexico; offered now as DO's USA file, III
      class). Sources: Lefebvre's *Misal diario* (1962) and Ribera's (1957) in `data/sources/`, for
      their Latin only (protected).
- [ ] **Portugal**: the Guardian Angel of Portugal (10 Jun), St Anthony of Lisbon as patron (I
      class), Our Lady of Fatima with Portugal's own Mass (DO's USA file takes Lourdes's), Bl. Nuno,
      St Theotonius (18 Feb), St John de Brito (Portugal too). Source: a Portuguese hand missal with
      the "Próprio de Portugal" (e.g. Freitas Barros's *Missal Romano Quotidiano*, 1955: Latin only).
- [ ] **Brazil, what is left**: St Rose of Lima (I class) and St Anthony (II class) as Brazil keeps
      them: the general calendar's Masses at another class, which a second chip of the same title
      would only confuse (a class of the day's own Mass by region would do it); the dioceses' patrons and titular feasts (Keckeisen's
      "Missas próprias no Brasil", pp. 1116–1154); Guadalupe as I class (DO's Brazilian calendar).
- [ ] **France**: St Joan of Arc (30 May, II class), St Bernadette (16 Apr), St Genevieve (3 Jan,
      Paris), St Clotilde (3 Jun), Our Lady of La Salette, St Louis-Marie Grignion de Montfort (28
      Apr). Source: the propers of the French dioceses in a French hand missal (Lefebvre's *Missel
      quotidien*, Latin only).
- [ ] **German-speaking lands**: St Leopold (Austria, 15 Nov), St Clement Hofbauer (Vienna; DO's
      Polish file has him), St Benno, St Corbinian, Sts Rupert and Virgil, St Wolfgang, St Ulrich,
      Bl. Notker. DO's Office has Bavaria's and Rome's propers (`horas/Latin/Sancti/Bavaria`,
      `Urbis`), but not their Masses; the Schott of 1962 (Mariawald, comparison only) for the Latin.
- [ ] **English-speaking lands**: the English Martyrs (4 May), St Brigid (1 Feb) and St Columba
      (9 Jun, Ireland), St Laurence O'Toole (14 Nov), St Malachy (3 Nov), St Frances Xavier Cabrini
      (13 Nov) and the USA's Saints of the 2020 decree that DO's file lacks (Elizabeth Ann Seton,
      John Neumann, Katharine Drexel, Kateri Tekakwitha, Junípero Serra, Damien), and Thanksgiving
      Day's votive Mass (USA).
- [ ] **Poland**: the classes of the Polish files checked against a Polish ordo (now the patrons I
      class, the rest III, a guess); 10-10pl (thanksgiving for Chocim) needs its Common.
- [ ] **Translations**: the Polish and USA Masses have no translation yet (`docs/checks/days.md`,
      "rows": 361 groups, nearly all Polish); the Brazilian ones are done but not read by a reader.
- [ ] The Saints canonized after 1960 that the decree *Cum sanctissima* (2020) allows as optional
      feasts, beyond DO's USA file: a list for the whole Church, not by country.

## Give back to Divinum Officium

The errors found in DO's texts are fixed here at import, never in DO; report them upstream
(github.com/DivinumOfficium/divinum-officium), as issues or pull requests grouped by kind, each with
the evidence (the Missale Romanum 1962 page, the scan, the Bible verse):

- [ ] Latin misprints, checked against the 1962 Missal's scan: `_misreadings['Latin']` in
      `tools/lib/propers_fixes.dart`; `docs/checks/latin-1962.md`, `docs/checks/missalemeum.md`.
- [ ] Wrong texts in the Latin (another Common's prayer, an older form): the Latin overlays in
      `tools/data/do/missa/Latin/` (Advent Ember Friday's Secret, St Agapitus's Secret, All Souls'
      third Mass, St Thomas's Communion, the Introits of St Peter's Chair, St Charles, St Nicholas,
      St Apollinaris, St Anastasia's Postcommunion, the Conversion of St Paul's Gospel, St Placid's
      Secret, St Sabina's Postcommunion), `_properFixes` in `propers_fixes.dart`.
- [ ] The Holy Week Passions cut to their last verses (the `(sed rubrica 1955 aut rubrica 1960 hæc
      versus omittuntur)` condition: `_fixSource` in `tools/lib/do_source.dart`), which DO's own
      engine shows too.
- [ ] Translations' misreadings from their scans (Portuguese "Inorada", French "certainernent"…):
      `_misreadings` per language; wrong conclusions (`_conclusionFixes`: English `[Qui tecum]`).
- [ ] Translations of another Mass's prayer, and English 09-22o / French 09-07pl Lessons:
      `docs/checks/translations.md`, `docs/checks/consistency.md`, `docs/checks/readings.md`.
- [ ] Calendar fixes: `fix_sources` in `tools/do/golden.pl`, `_titleFixes`, `_commemorationFixes`,
      `_completeCommemorations` in `tools/lib/calendar_import.dart`.
- [ ] Texts DO lacks that this missal wrote from the 1962 Missal (votive Masses, the Nuptial Mass,
      Masses for the dead, the Orationes diversae), in DO's own format under `tools/data/do/`: offer
      them (Latin public domain; our translations CC BY 4.0, compatible with DO's MIT only as a
      separate credited contribution: ask DO).

## An open dataset of the texts

Make the data easy to take for anyone who wants a text and its translation, without the app:

- [ ] An export tool (`tools/bin/export_dataset.dart`) writing a dataset from the generated data
      (the line stores, `ordo.*.json`, `calendar.jsonl`), one entry per text with every language
      side by side: its key (`Sancti/12-08 Oratio`, `Ordo Gloria`), its kind (prayer, chant,
      reading, rubric), the Latin, each translation, the sentence pairing (`align`), each text's
      `source` and licence.
- [ ] Ways to find a text: by date (the calendar: a date → its Mass's texts), by feast or Mass
      name, by part (Introit, Collect…), by the Latin's first words; formats: JSON per Mass, a
      CSV/TSV per language pair, and an SQLite file with full-text search.
- [ ] Published with each release on GitHub (release assets) with a README: the schema, examples
      ("today's Collect in Spanish", "every Gradual in German"), and the licences of each source
      (`data/SOURCES.md`): DO's MIT, the public-domain books, our CC BY 4.0.
