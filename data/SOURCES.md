# Sources and licenses

This project's own code is under the MIT License (`LICENSE`); the texts written for it under
Creative Commons Attribution 4.0 (`LICENSE-TEXTS`). Everything taken from others keeps its own terms, below.

| Content | Source | License |
|---|---|---|
| Ordinary of the Mass — Latin, English, Portuguese, Spanish, German (`app/assets/data/ordo.*.json`) | [Divinum Officium](https://github.com/DivinumOfficium/divinum-officium), `web/www/missa/{Latin,English,Portugues,Espanol,Francais,Deutsch}/Ordo/` | MIT (repository license). The Latin text is public domain. Where each translation comes from: "The translations of the Ordinary" below. |
| Ordinary of the Mass in French (`app/assets/data/ordo.fr.json`; `tools/data/do/missa/Francais/Ordo/`: `Ordo.txt`, `Prayers.txt` with the prayers' conclusions the French Propers use, `Prefationes.txt` with the Communicantes, `Communio.txt`) | Translated for this missal line by line from DO's Latin files (2026-12-06), in place of DO's French, which its credits give to the Sancta Missa site and introibo.fr, whose terms are unknown (see "DO's credits" below); the common prayers in their traditional French forms, Psalm 42 (Júdica me) and its antiphon as the *Paroissien romain* (Tours, 1901, public domain) gives them | CC BY 4.0 (`LICENSE-TEXTS`) |
| French Propers (`propers.fr.jsonl`, the texts with no `source`: DO's French) | Divinum Officium's French, which its credits give to the Abbaye Sainte-Madeleine du Barroux; its scan misreadings and DO's errors mended as in the other languages (`_misreadings`, `_properFixes`, `readDo`) | **Not open.** Permission of the Éditions Sainte-Madeleine (2026-12-11, `docs/permissions/barroux.md`), for this app only; others must ask the abbey in writing. Credit, shown in the About screen: "Traduction française du Propre © Abbaye Sainte-Madeleine du Barroux, avec son aimable autorisation. Tous droits réservés." Not covered by `LICENSE-TEXTS` nor by DO's MIT. A build without them: `import_propers.dart --public-domain-first fr` (the two rows below then take every text they can give). |
| French readings (Lessons, Epistles, Gospels; filled into `propers.fr.jsonl`, marked `source` "Bible de Glaire") where DO's French has none, or in place of all of DO's with `--public-domain-first fr` | Jean-Baptiste Glaire's translation of the Vulgate (as revised with Vigouroux's notes, not used), from Wikisource through the CrossWire SWORD module `FreVulgGlaire` (converted with `tools/bin/sword_bible_to_usfm.dart`); the Clementine Vulgate beside it to choose the verses the Missal reads; the Missal's openings ("En ce temps-là, Jésus dit à ses disciples") by rule and, where the Missal adapts the first verse, hand-written in `_openings['fr']` (`tools/lib/reading_fill.dart`, read against the Latin 2026-12-06); with `--public-domain-first fr`, DO's reading kept only where the Bible cannot give it (41, listed in the import REPORT: Lessons that are a cento of verses, readings of more than one passage, Holy Week's Passions) | Public domain (Glaire died in 1879; the module's DistributionLicense says Public Domain) |
| EB Garamond, Cormorant Garamond | google/fonts | SIL OFL 1.1 |
| Libertinus Serif 7.051 | alerque/libertinus | SIL OFL 1.1 |
| Junicode 2.226 | psb1558/Junicode-font | SIL OFL 1.1 |
| Grenze Gotisch (blackletter) | google/fonts (Omnibus-Type) | SIL OFL 1.1 |
| Propers of the Mass (`app/assets/data/propers.*.json`) | Divinum Officium, `web/www/missa/<Lang>/{Tempora,Sancti,Commune}` and `web/www/horas/<Lang>/Commune` | MIT, as above |
| Feasts of particular calendars (offered beside the day's Mass on their date, `tools/lib/local_feasts.dart`) | The Masses are DO's (its USA calendar of 2020, its Polish proper, a Bohemian feast, a few others); their Latin titles, classes, Commons and Saints' names (`tools/data/do/missa/Latin/Sancti/*.txt`), the titles in each translation (`tools/lib/day_titles.dart`) and the names for "N." (`tools/lib/saint_names.dart`) written for this project | MIT (DO's texts); CC BY 4.0 (`LICENSE-TEXTS`) for this project's |
| The Brazilian proper's Masses (Our Lady Aparecida, the Mediatrix of All Graces, the Queen of Peace, the Eucharistic Heart, St John de Brito, Bl. Ignatius de Azevedo and Companions; `tools/data/do/missa/Latin/Sancti/*br.txt`, `Tempora/Pent03-4br.txt`) | Their Latin transcribed from the page images of D. Beda Keckeisen's *Missal Quotidiano* (6th ed., 1947, archive.org): only the Latin, the Church's liturgical text, never his Portuguese (protected, see below); the Roque González Martyrs' Collect from DO's Brazilian Office (`horas/Latin/Sancti/Brasilia`); their translations this missal's own, the readings from the Bibles above | CC BY 4.0 (`LICENSE-TEXTS`) for the translations |
| English Propers DO lacks: prayers, chants and readings (filled into `propers.en.jsonl`, marked `source`) | *The New Roman Missal* in Latin and English (F. X. Lasance and F. A. Walsh, Benziger Bros.): the Sunday and feast texts as reprinted in *Traditional Latin Mass Sunday Missal* (Patrimonium Publishing, 2014; `data/sources/missal-en.pdf`, not in the repository); the rest from the complete 1945 edition scanned at [archive.org](https://archive.org/details/the-new-roman-missal) (OCR texts used only when every word checks out, see `docs/checks/lasance-ocr-review.md`) | Public domain. HathiTrust's copyright review classifies the 1942 edition (OCLC 2725776, [mdp.39015005356921](https://babel.hathitrust.org/cgi/pt?id=mdp.39015005356921)) as public domain; the 1945 edition's copyright was not renewed (as the reprint states); no renewal of *The New Roman Missal* (1937-1945 editions) appears in the Copyright Office's renewal lists 1950-1977 (only Lasance's other book, *The New Missal for Every Day*, was renewed, and it is not used); Lasance died in 1946. A second OCR of the 1942 edition (HathiTrust's, `data/sources/lasance`, not in the repository) is a second reading: its words count as known, it supplies words the 1945 scan misread, and with it some texts are assembled by hand (`tools/lib/missal_texts.dart`). |
| English readings still missing after that (filled into `propers.en.jsonl`, marked `source`) | Douay-Rheims Bible, 1899 American edition, from [ebible.org](https://ebible.org/find/show.php?id=engDRA) (`engDRA`, USFM), translated from the Vulgate | Public domain |
| Spanish readings DO lacks, New Testament (filled into `propers.es.jsonl`, marked `source`; the three Passions of Holy Week, which the reading fill cannot cut, in `tools/data/translations/es.scio1797.json`) | Felipe Scío de San Miguel, *Nuevo Testamento* (2nd ed., 1797, of his Spanish Vulgate), CrossWire SWORD module `SpaScioNT` ([crosswire.org](https://www.crosswire.org/sword/modules/)), converted with `tools/bin/sword_to_usfm.dart` and shown in modern spelling (`modernSpanish` in `tools/lib/orthography.dart`: "Jesu-Christo" → "Jesucristo", "dixo" → "dijo", accents) | Public domain (Scío died in 1796; the module's DistributionLicense says Public Domain) |
| Spanish readings DO lacks, Old Testament (72 Lessons, filled into `propers.es.jsonl`, marked `source`) | Félix Torres Amat, *La Sagrada Biblia nuevamente traducida al español* (Madrid, 1836; the Princeton Theological Seminary's copy on archive.org, `lasagradabiblianNNtorr`, vols. 3–12), its OCR turned into USFM by `tools/bin/torres_amat_to_usfm.dart` (each chapter's verse count checked against the Clementine Vulgate's), its words checked against Hunspell's Spanish dictionary and mended by `tools/ocr/bible_repair.py` (a verse left with a doubtful word is left out), the verses the readings use read one by one against the OCR and corrected by hand (`tools/data/bibles/torres_amat_verses.json`; read by Claude, an AI, 2026-11-21); where that scan fails, the same translation in Subirana's one-volume edition (Barcelona, 2nd ed., c. 1894; archive.org `lasagradabiblia0000dfel`, `data/sources/lasagradabiblia.pdf`): its text layer put in reading order by `tools/ocr/pdf_columns.py` (columns, the notes left out), converted and repaired the same way, and merged verse by verse under the 1836 text by `tools/ocr/bible_merge.py`, a chapter taken only where its verses match the same chapter of Straubinger's Bible (used only to compare) better than the chapters beside it; the verses a reading still lacked read from the page images (2026-11-26); in today's spelling | Public domain (Torres Amat died in 1847; the edition adds only notes, not used) |
| Spanish Propers DO lacks (172 prayers and chants, filled into `propers.es.jsonl`, marked `source`) | José Pulido y Espinosa, *Misal romano* (1851; a later printing, `data/sources/espinosa.pdf`), and Antonio Romero Molinero, *Nuevo Eucologio romano en letra gorda* (Paris: Garnier; its licence to reprint dated Madrid, 1846; a printing of the 1880s, scanned by the University of Cádiz, `data/sources/eucologio.pdf`). Read by OCR (`tools/ocr/scan_ocr.py`: Tesseract, the show-through of the reverse page taken out, the library's watermark image left out, two columns read apart), found by `tools/ocr/scan_match.py`, each text read against its Latin and corrected where the scan misread it (`tools/data/translations/es.scans-review.json`, from `tools/ocr/make_scan_review.py`; read by Claude, an AI, 2026-11-20, to be confirmed by a reader); spelling as today's (Hunspell's Spanish dictionary), each translator's "tú" or "vos" as he wrote it | Public domain (Pulido was born in 1809; Romero Molinero was a royal chaplain by 1846: both died long before 1946, life + 80 in Spain; his death date not yet found) |
| Spanish Propers DO lacks, from a third missal (112 prayers and chants, filled into `propers.es.jsonl`, marked `source`) | Alfonso María Gubianas, OSB (Montserrat), *El misal de los fieles* (Barcelona, 1917; Google Books' scan of the University of California's copy, `data/sources/El_misal_de_los_fieles.pdf`): the Spanish column of its text layer, split from the Latin at the gutter by `tools/ocr/pdf_spanish_column.py`, found by its Latin in the column beside it (`tools/ocr/parallel_match.py`; the pages holding a text read a second time by Tesseract, `tools/ocr/pairs_ocr.py`, its reading taken line by line where it holds more known words), else by `tools/ocr/scan_match.py` (after the two books above: a section keeps the book that filled it first), each text read against its Latin, the doubtful ones against the page images, and corrected (`es.scans-review.json`; read by Claude, an AI, 2026-11-26) | Public domain (published 1917; Gubianas died in 1941: public domain in Spain since 2022, life + 80) |
| Calendar (`app/assets/data/calendar.jsonl`) | Computed with Divinum Officium's own code (`web/cgi-bin`) and tables (`web/www/Tabulae`) | MIT, as above |
| French prayers and chants (`propers.fr.jsonl`, marked `source` "L’Année liturgique de Dom Guéranger"; `tools/data/translations/fr.gueranger.json`) where DO's French has none, before this missal's own translation (`booksBeforeOwn`), or in place of DO's (the Barroux's) wherever the book gives them with `--public-domain-first fr` | Dom Prosper Guéranger, *L'Année liturgique*, vols. 1–15 but 12 (L'Avent to Le Temps après la Pentecôte; vols. 10–15 by his continuator Dom Lucien Fromage, 1845–1916, as the BnF records, ark:/12148/cb13171283h; H. Oudin's later editions, the Internet Archive's scans `lanneliturgiqu01gu`…`15gu`, in `data/sources/`, git-ignored): the French printed beside the Latin, read by the scans' text layer and again by Tesseract (`tools/ocr/gueranger_columns.py`, `gueranger_ocr.py`), found by its Latin and mended (`gueranger_match.py`; words checked against DO's, Glaire's and Hunspell's French, `dictionary-fr` 3.0.0, MPL-2.0, used only to check); each text read against its Latin (`tools/data/translations/fr.gueranger-review.json`: words the scans lost or misread restored, a Saint's name in a Common written "N."; the book's paraphrases, commentary and a text the scan garbled left out, 5 texts; checked with LanguageTool's French grammar, run locally). 1,349 sections with `--public-domain-first fr` (1,285 found, the rest with the same Latin); the conclusions are this missal's (the French Ordinary) | Public domain (Guéranger died in 1875, Fromage in 1916: in France life + 70 years, with the war extensions, long run out; published before 1931 in the US) |
| Propers no source translates (`tools/data/translations/LANG.json`, marked `source`: Portuguese "Tradução deste missal", Spanish "Traducción de este misal", French "Traduction de ce missel", German "Übersetzung dieses Messbuchs" (1849 texts: every prayer and chant DO's German lacks, the readings Allioli's digital text lacks, the Prefaces), English "Translation for this missal" (the Chrism Preface)) | Translated from the Latin for this project (side by side with the Latin in `docs/translations/`), reviewed text by text (2026-11) | CC BY 4.0 (`LICENSE-TEXTS`) |
| German prayers and chants where this missal's translation is replaced (`propers.de.jsonl`, marked `source`: "Messbuch von M. A. Wickel (1845)") | Marcus Adam Wickel, *Das Meßbuch der römisch-katholischen Kirche*, 2nd ed. (Frankfurt am Main: Sauerländer, 1845), plain OCR of the scan UCAL b3471237; its misreadings mended and put in today's spelling (`tools/lib/german_missal_fill.dart`; `docs/checks/german-missals.md`) | Public domain (published 1845) |
| German prayers and chants where this missal's translation is replaced (`propers.de.jsonl`, marked `source`: "Messbuch von P. Schott (1894)") | P. Anselm Schott, O. S. B., *Das Meßbuch der hl. Kirche (Missale Romanum) lateinisch und deutsch*, 4th ed. (Freiburg: Herder, 1894), plain OCR of the scan UCAL b4020262; its misreadings mended and put in today's spelling (`tools/lib/german_missal_fill.dart`; `docs/checks/german-missals.md`) | Public domain (published 1894; Schott died in 1896) |
| German prayers and chants where this missal's translation is replaced (`propers.de.jsonl`, marked `source`: "Messbuch von P. Pachtler (1863)") | P. G. M. Pachtler, S. J., *Meßbuch für das katholische Pfarrkind, in lateinischer und deutscher Sprache*, 2nd ed. (Mainz: Kupferberg, 1863), HathiTrust's OCR of the scan 33433068249337; its misreadings mended and put in today's spelling (`tools/lib/german_missal_fill.dart`; `docs/checks/german-missals.md`) | Public domain (published 1863; Pachtler died in 1889) |
| German readings DO lacks (filled into `propers.de.jsonl`, marked `source`) | Joseph Franz von Allioli, *Die Heilige Schrift des Alten und Neuen Testamentes, aus der Vulgata übersetzt* (1830–35; the 1914 edition's text), from [github.com/AlexBocken/allioli](https://github.com/AlexBocken/allioli) (`allioli.tsv`, the Latin beside the German), converted with `tools/bin/allioli_to_usfm.dart` (footnote marks and cross-references removed). Its digital text lacks Romans, Hebrews, 1–2 Kings, Ezra and Esther 11–16 | Public domain (Allioli died in 1873; the repository is released into the public domain) |
| Parts of the Ordinary DO's German lacks or has in English or Latin (`tools/data/do/missa/Deutsch/Ordo/`: the faithful's Communion, the prayers' conclusions, Dominus vobiscum, Laus tibi...; in `textFixes`: the incensation prayers, Munda cor, Jube Domine, the Lavabo, the Canon from Te igitur to Per ipsum, the Requiem's Agnus Dei; "Tu solus Dominus", missing from DO's German Gloria; the rubrics) | Written for this project, from DO's own German where it has the words (the Confiteor, Domine non sum dignus) and translated from the Latin otherwise; to be reviewed | CC BY 4.0 (`LICENSE-TEXTS`) |
| French reading titles DO leaves in Latin ("Léctio Isaíæ Prophétæ" → "Lecture du prophète Isaïe", `tools/lib/french.dart`), the French rubrics DO leaves in Latin (the Ordinary's in `textFixes`, the Propers' — mostly Holy Week — in `tools/lib/french_rubrics.dart`) | Written for this project | CC BY 4.0 (`LICENSE-TEXTS`) |
| Gregorian chant scores (`app/assets/chant/`, `app/assets/data/chant.json`) | GABC transcriptions from [GregoBase](https://gregobase.selapa.net) (database dump on [github.com/gregorio-project/GregoBase](https://github.com/gregorio-project/GregoBase)), engraved with [Gregorio](https://gregorio-project.github.io) (GPL; its output is not covered) and its Greciliae font (SIL OFL 1.1), the words in EB Garamond (OFL); each score's GregoBase id, transcriber and source book are in `chant.json`. The Litany of the Saints is this project's: the 1962 text (Divinum Officium, MIT) sung to the Liber Usualis's tones (1961, pp. 835–838, as GregoBase transcribes them), by rule. Sources: the Vatican editions where GregoBase has them (Graduale Romanum 1908, Antiphonale Romanum 1912, Missale Romanum 1962: the prefaces and the Pater noster), else the Solesmes books of 1961 (the Kyriale, the Marian antiphons, some hymns) | GregoBase's transcriptions are public domain (CC0, as it states for contributions); the melodies are not copyrighted, the books are. The Vatican editions of 1908 and 1912 are public domain. From the 1961 Solesmes books the app shows only the Vatican notation: the Solesmes rhythmic signs, Solesmes' editorial work, are removed (see "The Solesmes rhythmic signs" below). The 1962 Missal's notated prefaces and Pater noster: the ancient tones as the Vatican edition of Pius X set them (in the Missals since 1907, public domain), without rhythmic signs; the prefaces added later (the Dead, St Joseph, Christ the King) set to the same tones, which is no new musical work; GregoBase's transcriptions are CC0, and nothing of the 1962 printing (its engraving) is copied: the scores are engraved here with Gregorio. |
| People's actions and explanations (`app/assets/guide/guide.json`) | Written for this project | CC BY 4.0 (`LICENSE-TEXTS`) |

## The translations of the Ordinary

Checked 2026-11-16. DO names the source of its English only (the "Tridentine Latin Rite Missal Project",
missale.heliohost.org, "with the permission of the owner", and *The Catholic Missal*, Kenedy 1943); its
history shows the others uploaded by volunteers (Portuguese 2019-20, Spanish 2021) without a source. So
each was compared with the hand missals at hand, by the share of its runs of six words found in each. The
common prayers (Pater noster, Gloria, Credo) read alike in every book, so what counts is what one protected
book shares that the public-domain ones do not:

- English: as close to Lasance (public domain) as to the Saint Andrew Missal; two short passages only in
  the latter (from the Supra quae and the Haec commixtio).
- German: closest to Schott 1894 and Pachtler 1863 (public domain); this missal wrote the rest.
- Portuguese: shares with Keckeisen 1947 (protected) only three fixed formulas (the Kyrie, "Instruídos com
  os salutares preceitos", "O Corpo de Nosso Senhor Jesus Cristo guarde a minha alma"): not copied from it.
- Spanish: fifteen rubrics were Ribera's *Misal diario* (1957, protected) word for word, his explanatory
  notes rather than the Missal's rubrics, and five prayers followed his wording (the Munda cor, the Lavabo,
  the Supra quae, Domine Jesu Christe qui dixisti, the Placeat): all translated from the Latin for this
  missal instead (`textFixes` in `tools/lib/ordo_import.dart`, CC BY 4.0); two of DO's had mistranslated
  the Latin. What remains shares with Ribera what literal translations of one Latin share (under 60% of
  their runs, the set formulas aside; the copied rubrics were 90-100%).
- French: compared with the public-domain *Paroissien romain* (Tours and Braine-le-Comte, 1901) and *Missel
  de Jeanne d'Arc* (1919): only the common prayers alike. No protected French missal with the Ordinary was
  at hand (archive.org has none of Lefebvre's), so this is no proof. Since 2026-12-06 not used: the French
  Ordinary is this missal's own translation from the Latin (above).

### DO's Propers

The same comparison for the Propers DO translated (not those this missal filled from elsewhere):

- English: follows Lasance (public domain); one Offertory found only in the Saint Andrew Missal.
- Portuguese: nothing in common with Keckeisen 1947 beyond a few texts.
- French: nothing in common with the 1948 supplement to Lefebvre's *Missel quotidien* (Franciscan Propers)
  or the public-domain books. Not DO's volunteers' own, though: DO's credits page says they belong to the
  Abbaye Sainte-Madeleine du Barroux (below).
- **Spanish: 555 texts are Lefebvre's Spanish missals word for word** (80% of their runs or more in Germán
  Prado's Spanish of Lefebvre, 1946, or the *Misal diario y vesperal*, 1962, both protected in Spain) and
  found in no public-domain source (Scío, the books of 1877 and 1917): about 180 readings (Lessons, Gospels), 265
  chants (Introits, Graduals, Offertories, Communions) and 105 prayers (Collects, Secrets, Postcommunions).
  They cannot be shipped as DO's MIT texts, and are left out (2026-11-17): `tools/data/excluded/es.txt`
  names them by file and section, and by a hash of each line (never the text), and the importer drops them
  as it reads DO, together with every section holding such a line, so neither a Mass that shares the
  prayer nor one composed line by line takes their words; the ten copies of DO's Spanish this missal had
  kept for its votive Masses (`{"do": …}` in `tools/data/translations/es.json`) are removed too. In the
  ceremonies, so that Palm Sunday, Holy Thursday, Good Friday, Candlemas and the Easter Vigil keep their
  Spanish, the 70 such lines were translated anew from the Latin (CC BY 4.0): in this missal's own files
  (the Easter Vigil, the octave of Christmas, All Souls, the Ember Saturday canticle) directly, in DO's
  files by `tools/data/excluded/es-replace.json` (the old line's hash → the new line). Measured again
  after the import until none was left: no text of DO's shares half its six-word runs with those books.
  Short literal lines written here (a psalm verse, the Litany's petitions, the Anima Christi, the Gloria and
  the incense prayers in the Ordinary's wording) still reach half: literal translations of one short Latin
  line agree, and these were translated from the Latin, not taken from a book. Scío's New Testament fills
  526 of the readings, the missals of Pulido y Espinosa (1851) and Romero Molinero (1846), read by OCR,
  206 prayers and chants, Gubianas's *El misal de los fieles* (1917) 112 more, and Torres Amat's Old Testament
  124 readings; the rest are this missal's own translations from the Latin (812 texts, 2026-11), so that
  no Spanish text shows in Latin. This missal's own Spanish (`tools/data/translations/es.json`) is measured against the
  protected missals too (`tools/ocr/overlap_check.py`, `docs/checks/spanish-overlap.md`): 75 of its
  texts, composed from DO's renderings of the same Latin elsewhere (Lefebvre's), shared half their wording
  with them and were translated anew from the Latin (2026-11-20); wording the public-domain books or DO's
  Spanish as shipped share counts as traditional. No one reads Spanish for this project: these texts are
  read against the Latin by Claude (AI) only.

DO's credits page (`web/www/horas/Help/credits.html`) says where its translations come from: the French
Propers are "l'œuvre et la propriété de l'Abbaye Ste. Madeleine du Barroux" (not DO's volunteers'), the
French Ordinary from the Sancta Missa site and introibo.fr; the Spanish Proper of the Seasons from the
parish blog "El rincón litúrgico" (Iglesia del Salvador, Toledo), the Spanish Ordinary from Una Voce
Sevilla's site, DO's Spanish Bible Gubianas's 1935 revision of Petisco–Torres Amat (protected in the US
until 2030); nothing for the Portuguese or German Mass. Its "to the best of our knowledge, from the public
domain" is a belief, not a licence: `docs/TODO.md` has what is still to settle. The reports comparing our texts with protected
  books (`docs/checks/spanish-missals`, `spanish-bible`, `portuguese-bible`) name and score them, never
  quote them.

DO's licence (MIT) is its own: it cannot license a text it took from a protected book.

To keep out of this missal: the Spanish Propers DO added after 12 October 2026 "from Lefebvre" (his *Misal
diario*, protected in Spain until 2047; pull requests #5780-#5831, October-November 2026). The DO checkout is
at 56c89a3b (12 October 2026); before updating it, leave out what those pull requests added.

## The Solesmes rhythmic signs

Checked 2026-11-15, for a setting that showed the 1961 Solesmes books' scores with their signs (dots,
vertical and horizontal episemas). Not legal advice. The conclusion was to ship without them unless Solesmes
gives permission: the setting and its scores were removed, and the GABC this project keeps
(`tools/data/chant/gabc/`) is without the signs too.

- **The claim.** Solesmes and its publisher Desclée (Tournai) have long claimed the signs as their property:
  books of the 1940s-60s print them "with the permission of the proprietors, Desclée" (Justine Ward's
  method, 1949; a Gregorian Institute of America book, 1960), and Solesmes stated a copyright over "the
  rhythmic signs and the rhythm they represent" (1957, as reported by Corpus Christi Watershed, 2023).
- **United States.** *Desclée & Cie v. Nemmers*, 190 F. Supp. 381 (E.D. Wis. 1961), treated the Solesmes
  rhythmic annotations as subject to copyright, the monks of Solesmes as their authors. A 2006 report (New
  Liturgical Movement, "Free at last") says the Copyright Office found no renewal of the Liber Usualis or
  the Graduale, so public domain. But a work first published abroad (Desclée, Tournai) and still protected
  in its country on 1 January 1996 had its US copyright restored despite non-renewal (17 U.S.C. 104A); for a
  1961 edition that runs 95 years, to 2056. The "shapes cannot be copyrighted" argument concerns the signs
  as shapes, not their choice and placement over each note, which is the editorial work.
- **France, Belgium, the EU, Brazil.** Signs added by the monks under the abbey's direction and published
  under its name are most likely a collective work (France: protected 70 years from publication, to the end
  of 2031); if attributed to Dom Joseph Gajard, who directed the books then (died 1972), to the end of 2042.
  Dom Mocquereau's own signs of the first rhythmic editions (he died in 1930) are free, but the 1961 books'
  revisions cannot be told apart in a transcription. Germany's 25 years for scientific editions (§ 70 UrhG)
  would have run out, but a store release reaches France and Belgium.
- **GregoBase** releases its transcriptions as CC0, which covers the transcribers' work, not Solesmes'
  editorial signs; its operator holds that "the books are copyrighted but not the melodies" and that he has
  no permission from Solesmes for its recent books.
- **The Vatican notation** removes the dots and episemas. What stays from the 1961 books is the
  melody and its neumes, which are the Vatican Kyriale's (1905, public domain); where Dom Mocquereau's
  editions changed a neume's grouping (the salicus Corpus Christi Watershed lists) a trace of their
  editing may remain, a much weaker claim than the signs.

To bring the signs back would need the Abbaye Saint-Pierre de Solesmes' permission in writing.

## References used only for checking

These missals are consulted to check our texts and to find which passage a missing text is. None of their translations is copied into the app, as they are still under copyright.

| Missal | Rights |
|---|---|
| *Missale Romanum*, typical edition 1962 (Latin) | The text is the Church's; used to check the Latin (`docs/checks/latin-1962.md`) |
| *Missal Quotidiano* (Latin–Portuguese), D. Beda Keckeisen OSB, Mosteiro de São Bento, Bahia, 6th ed. 1947 ([archive.org](https://archive.org/details/missal-latim-portugues-beda-keckeisen-1947)) | Dom Beda died 17/06/1982: his Portuguese protected in Brazil until 1 January 2053, never copied. The Latin of its Proper of Brazil is the Church's text and is used (above) |
| *Misal Diario y Vesperal* (Latin–Spanish), Dom Gaspar Lefebvre OSB, 1962 ([archive.org](https://archive.org/details/misal-diario-y-vesperal-1962)) | Dom Gaspar died in 1966: protected in Spain (life + 80 for authors who died before 1987) until 2047 |
| *Saint Andrew Daily Missal*, Dom Gaspar Lefebvre OSB, pocket edition vol. 4 (July 15 to Advent), E. M. Lohmann, St Paul, 1951 printing, © 1947 A.S.B.L. Abbaye de St. André, Bruges (HathiTrust `rutgers.39030023927546`, OCR in the git-ignored `data/sources/saint_andrew/`) | US: no renewal of any edition in the Copyright Office's renewal lists 1950-1977 (searched for the title, Lefebvre, Lohmann, the Abbey; a 1947 copyright had to be renewed in 1974-75), so public domain there if it counts as a US work: published by Lohmann and printed in the US, it is not a "restored" foreign work if it came out in the US within 30 days of any Belgian edition (17 U.S.C. 104A). Elsewhere (Belgium, EU, Brazil): protected until 1 January 2037 (Lefebvre died 1966), unless the unnamed English translators make the translations an anonymous work (then 70 years from 1947, already free); not settled. Used to check the Lasance texts (`docs/checks/lasance-check.md`, a few words quoted per difference) |

Planned:
- German: DO's German has the Ordinary but almost no Propers (titles and some prayers). The readings
  come from Allioli (above) where its digital text has the book; the rest (the prayers and chants, the
  readings from Romans, Hebrews, 1–2 Kings, Esther 11–16, the Lessons of Confessors from
  Ecclesiasticus, which are not its verses) is translated for this missal (above), reviewed (2026-11);
  Schott's editions were not used (Anselm Schott died 1896, later editions were revised).
- Portuguese readings: none is missing now (DO's Portuguese of the same Latin in other Masses, and this
  missal's own translations, fill what DO lacks). Its own translations of readings may later give way to
  the Bible of Fr. Manuel de Matos Soares, translated from the Vulgate (editions 1932–1952; not the 1956 one, made from the Greek and Hebrew, nor modern reissues
  with new notes or revisions). He died in 1957 (some sources say 1958): public domain in Portugal and
  Brazil (life + 70) from 1 January 2028, or 2029 — to be confirmed before use. Not to be copied into
  the repository or the app before then.
- Portuguese spelling: DO's Portuguese is European, before 1990; the app shows Brazilian spelling,
  converted word by word at import (`tools/lib/orthography.dart`).
