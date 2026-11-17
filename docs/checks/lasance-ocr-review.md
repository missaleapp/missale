# English texts from the Lasance scan: held back, repaired, assembled, matched loosely

From *The New Roman Missal* (1945 scan, archive.org `the-new-roman-missal`; HathiTrust's OCR of the 1942
edition as a second reading). Generated from the report of `tools/bin/import_propers.dart` (see
`tools/lib/missal_fill.dart`, `ocr_repair.dart`, `ocr_merge.dart`; corrections by hand:
`missal_fixes.dart`; texts assembled by hand: `missal_texts.dart`). Checked against other books:
`lasance-check.md`.

## Held back

Words the OCR misread that could not be repaired with confidence; "(no initial)": the text lost its
large initial. Not shown in the app (another copy of the same text may be).

| Text | Doubtful words |
|---|---|
| `Sancti/06-09 [GradualeP]` | JY |
| `Sancti/07-10 [GradualeP]` | JY |
| `Sancti/08-16bmv [Secreta]` | intercedeth |
| `Sancti/08-17bmv [Secreta]` | intercedeth |
| `Sancti/08-19bmv [Secreta]` | intercedeth |
| `Sancti/08-20bmv [Secreta]` | intercedeth |
| `Sancti/08-21bmv [Secreta]` | intercedeth |
| `Tempora/Adv3-0o [Offertorium]` | (a prayer within the chant) |
| `Tempora/Adv3-3o [Postcommunio]` | (no initial) |
| `Tempora/Quad5-5Feriat [Postcommunio]` | ay |

## Assembled by hand from the two OCRs

Shown in the app; the texts are in `tools/lib/missal_texts.dart`.

- `Commune/C3bp [Oratio]`
- `Commune/C4c [Secreta]`
- `Commune/C5a [Oratio]`
- `Commune/C6a-1 [Oratio]`
- `Sancti/01-18 [Secreta]`
- `Sancti/01-25 [Oratio]`
- `Sancti/01-25r [Oratio]`
- `Sancti/02-22 [Secreta]`
- `Sancti/05-01cist [Oratio]`
- `Sancti/05-02 [Secreta]`
- `Sancti/05-11r [Oratio]`
- `Sancti/06-14 [Secreta]`
- `Sancti/06-28r [Postcommunio]`
- `Sancti/06-30 [Oratio]`
- `Sancti/06-30 [Postcommunio]`
- `Sancti/07-01oct [Postcommunio]`
- `Sancti/07-03oct [Postcommunio]`
- `Sancti/07-04oct [Postcommunio]`
- `Sancti/07-05oct [Postcommunio]`
- `Sancti/07-14 [Secreta]`
- `Sancti/07-23cc [Oratio]`
- `Sancti/07-23cc [Secreta]`
- `Sancti/07-29 [Oratio]`
- `Sancti/09-05 [Oratio]`
- `Sancti/09-05 [Secreta]`
- `Sancti/09-22 [Secreta]`
- `Sancti/12-13 [Oratio]`
- `Sancti/12-13r [Oratio]`
- `Sancti/12-13t [Oratio]`
- `Sancti/12-26 [Postcommunio]`
- `Sancti/12-26 [Secreta]`
- `Sancti/12-28o [Oratio]`
- `Sancti/12-28o [Postcommunio]`
- `Sancti/12-28r [Oratio]`
- `Sancti/12-28r [Postcommunio]`
- `Tempora/093-6 [GradualeL3]`

## Misread words read rightly by the second OCR

Shown in the app.

- `Commune/C2b [Introitus]`
- `Commune/C2b-1 [Introitus]`
- `Commune/C2b-1p [Introitus]`
- `Commune/C2bp [Introitus]`
- `Commune/C3ap [Oratio]`
- `Commune/C3b [Introitus]`
- `Commune/C3bp [Introitus]`
- `Commune/C4b-1 [Introitus]`
- `Commune/C4b-2 [Introitus]`
- `Commune/C4b-3 [Introitus]`
- `Sancti/02-12 [GradualeP]`
- `Sancti/05-02 [Postcommunio]`
- `Sancti/05-13 [Tractus]`
- `Sancti/05-25 [Introitus]`
- `Sancti/06-14 [Postcommunio]`
- `Sancti/07-14 [Postcommunio]`
- `Sancti/09-22 [Postcommunio]`
- `Sancti/10-05 [Oratio]`
- `Tempora/Adv3-6o [OratioL5]`

## Repaired automatically

Shown in the app. Each change made a misread word into a known one.

| Text | Changes |
|---|---|
| `Commune/C10 [Oratio]` | RANT → Grant |
| `Commune/C10Pasc [Oratio]` | RANT → Grant |
| `Commune/C10c [Oratio]` | RANT → Grant |
| `Commune/C2b [Introitus]` | r → F (second OCR); THOU → Thou; 29 → (removed); 1 → (removed) |
| `Commune/C2b [Offertorium]` | 1o → lo |
| `Commune/C2b [Postcommunio]` | Ince → Since |
| `Commune/C2b-1 [Introitus]` | r → F (second OCR); THOU → Thou; 29 → (removed); 1 → (removed) |
| `Commune/C2b-1 [Offertorium]` | 1o → lo |
| `Commune/C2b-1 [Postcommunio]` | Ince → Since |
| `Commune/C2b-1p [Introitus]` | r → F (second OCR); THOU → Thou; 29 → (removed); 1 → (removed) |
| `Commune/C2b-1p [Offertorium]` | 1o → lo |
| `Commune/C2b-1p [Postcommunio]` | Ince → Since |
| `Commune/C2bp [Introitus]` | r → F (second OCR); THOU → Thou; 29 → (removed); 1 → (removed) |
| `Commune/C2bp [Offertorium]` | 1o → lo |
| `Commune/C2bp [Postcommunio]` | Ince → Since |
| `Commune/C2p [Secreta]` | | → (removed); RACIOUSLY → Graciously |
| `Commune/C3ap [Oratio]` | Gop → God (second OCR) |
| `Commune/C3b [Introitus]` | r → F (second OCR); THOU → Thou; 29 → (removed); 1 → (removed) |
| `Commune/C3b [Offertorium]` | 1o → lo |
| `Commune/C3b [Postcommunio]` | Ince → Since |
| `Commune/C3bp [Introitus]` | r → F (second OCR); THOU → Thou; 29 → (removed); 1 → (removed) |
| `Commune/C3bp [Offertorium]` | 1o → lo |
| `Commune/C3bp [Postcommunio]` | Ince → Since |
| `Commune/C4b-1 [Introitus]` | r → F (second OCR); THOU → Thou; 29 → (removed); 1 → (removed) |
| `Commune/C4b-1 [Offertorium]` | 1o → lo |
| `Commune/C4b-1 [Postcommunio]` | Ince → Since |
| `Commune/C4b-2 [Introitus]` | r → F (second OCR); THOU → Thou; 29 → (removed); 1 → (removed) |
| `Commune/C4b-2 [Offertorium]` | 1o → lo |
| `Commune/C4b-2 [Postcommunio]` | Ince → Since |
| `Commune/C4b-3 [Introitus]` | r → F (second OCR); THOU → Thou; 29 → (removed); 1 → (removed) |
| `Commune/C4b-3 [Offertorium]` | 1o → lo |
| `Commune/C4b-3 [Postcommunio]` | Ince → Since |
| `Commune/C5a [Introitus]` | 1s → is; & → (removed); nd → and; & → (removed); 91 → (removed); 2 → (removed) |
| `Commune/C5c [Graduale]` | 91 → (removed); 3 → (removed); 1 → (removed); 12 → (removed) |
| `Commune/C5c-1 [Secreta]` | 'Ihee → 'Thee |
| `Commune/C6a [GradualeP]` | 44 → (removed); 15 → (removed); 16 → (removed); Allelula → Alleluia |
| `Commune/C6a-1 [Postcommunio]` | Hou → Thou |
| `Commune/C6b [Graduale]` | wil → will; 45 → (removed); 5 → (removed) |
| `Commune/C6b [Tractus]` | wil → will; 45 → (removed); 5 → (removed) |
| `Commune/C7 [Tractus]` | recelve → receive; 44 → (removed) |
| `Commune/C7a [Postcommunio]` | Hou → Thou |
| `Commune/C7b [Tractus]` | recelve → receive; 44 → (removed) |
| `Commune/Propaganda [Offertorium]` | ihe → the |
| `Sancti/01-18 [Tractus]` | Iwill → I will; buildmy → build my; y → (removed) |
| `Sancti/01-21 [Communio]` | a ery → very |
| `Sancti/01-25 [Postcommunio]` | Anctified → Sanctified |
| `Sancti/01-25r [Postcommunio]` | Anctified → Sanctified |
| `Sancti/02-12 [GradualeP]` | Ecciua → Ecclus (second OCR); tbe → the (second OCR); 44 → (removed); 15 → (removed); 36 → (removed); 28 → (removed) |
| `Sancti/02-15 [Postcommunio]` | Atisfied → Satisfied |
| `Sancti/03-06 [Graduale]` | wil → will; 45 → (removed); 5 → (removed) |
| `Sancti/03-06 [Tractus]` | wil → will; 45 → (removed); 5 → (removed) |
| `Sancti/05-01cist [Graduale]` | 88 → (removed); 6 → (removed); Ihe → The; 14 → (removed); 9 → (removed) |
| `Sancti/05-01cist [Postcommunio]` | Atisfied → Satisfied |
| `Sancti/05-02 [Postcommunio]` | Gop → God (second OCR) |
| `Sancti/05-11r [Graduale]` | 88 → (removed); 6 → (removed); Ihe → The; 14 → (removed); 9 → (removed) |
| `Sancti/05-11r [Postcommunio]` | Atisfied → Satisfied |
| `Sancti/05-13 [Tractus]` | giv → give (second OCR); io → to (second OCR); giveé → given |
| `Sancti/05-25 [Introitus]` | r → F (second OCR); THOU → Thou; 29 → (removed); 1 → (removed) |
| `Sancti/05-27 [Introitus]` | 1s → is; & → (removed); nd → and; & → (removed); 91 → (removed); 2 → (removed) |
| `Sancti/06-11 [Introitus]` | o ME → To me (clean copy) |
| `Sancti/06-12o [Communio]` | ihe → the |
| `Sancti/06-14 [Postcommunio]` | Gop → God (second OCR) |
| `Sancti/07-02o [Graduale]` | Cbrist → Christ |
| `Sancti/07-04oct [Introitus]` | o ME → To me (clean copy) |
| `Sancti/07-07 [Offertorium]` | wil → will |
| `Sancti/07-14 [Postcommunio]` | Gop → God (second OCR) |
| `Sancti/07-15pl [Communio]` | Ohrist → Christ |
| `Sancti/07-18pl [Secreta]` | 'Ihee → 'Thee |
| `Sancti/07-20 [GradualeP]` | remainetb → remaineth; 111 → (removed); 1 → (removed) |
| `Sancti/07-20pl [Graduale]` | 91 → (removed); 3 → (removed); 1 → (removed); 12 → (removed) |
| `Sancti/07-23 [Graduale]` | 109 → (removed); 4 → (removed); | → (removed) |
| `Sancti/07-23 [Introitus]` | He just → The just (clean copy) |
| `Sancti/07-24pl [GradualeP]` | 44 → (removed); 15 → (removed); 16 → (removed); Allelula → Alleluia |
| `Sancti/07-24pl [Graduale]` | wil → will; 45 → (removed); 5 → (removed) |
| `Sancti/07-24pl [Tractus]` | wil → will; 45 → (removed); 5 → (removed) |
| `Sancti/07-25 [Introitus]` | o ME → To me (clean copy) |
| `Sancti/07-29 [Communio]` | a ery → very |
| `Sancti/07-29 [GradualeP]` | 44 → (removed); 15 → (removed); 16 → (removed); Allelula → Alleluia |
| `Sancti/07-29 [Introitus]` | anc → and; 44 → (removed); 2 → (removed); & → (removed) |
| `Sancti/07-29 [Postcommunio]` | Hou → Thou |
| `Sancti/08-07o [Introitus]` | He just → The just (clean copy) |
| `Sancti/08-09t [Secreta]` | recelve → receive |
| `Sancti/08-16 [Tractus]` | neart's → heart's |
| `Sancti/08-24 [Introitus]` | o ME → To me (clean copy) |
| `Sancti/08-dom-oct [Introitus]` | remainetb → remaineth; 111 → (removed); 1 → (removed) |
| `Sancti/08-dom-oct [Tractus]` | neart's → heart's |
| `Sancti/09-01pl [GradualeP]` | 44 → (removed); 15 → (removed); 16 → (removed); Allelula → Alleluia |
| `Sancti/09-01pl [Graduale]` | wil → will; 45 → (removed); 5 → (removed) |
| `Sancti/09-01pl [Tractus]` | wil → will; 45 → (removed); 5 → (removed) |
| `Sancti/09-07pl [Communio]` | minjster → minister |
| `Sancti/09-07pl [Introitus]` | He just → The just (clean copy) |
| `Sancti/09-09n [Communio]` | wil → will; wil → will; wil → will |
| `Sancti/09-09n [Offertorium]` | 29 → (removed); 12 → (removed); 13 → (removed); 15 → (removed); 16 → (removed); & → (removed) |
| `Sancti/09-20o [Secreta]` | thelr → their |
| `Sancti/09-22 [Postcommunio]` | Gop → God (second OCR) |
| `Sancti/09-sab-oct [Graduale]` | Cbrist → Christ |
| `Sancti/10-01pl [Secreta]` | 'Ihee → 'Thee |
| `Sancti/10-02 [GradualeP]` | 137 → (removed); 1 → (removed); 2 → (removed); wil → will |
| `Sancti/10-05 [Oratio]` | Gop → God (second OCR) |
| `Sancti/10-09 [Tractus]` | 1 → (removed); wil → will |
| `Sancti/10-18 [Introitus]` | o ME → To me (clean copy) |
| `Sancti/10-28 [Introitus]` | o ME → To me (clean copy) |
| `Sancti/11-22 [Postcommunio]` | Hou → Thou |
| `Sancti/11-30 [Introitus]` | o ME → To me (clean copy) |
| `Sancti/12-02pl [Communio]` | & → (removed) |
| `Sancti/12-02pl [Introitus]` | 1s → is; & → (removed); nd → and; & → (removed); 91 → (removed); 2 → (removed) |
| `Sancti/12-13 [Introitus]` | anc → and; 44 → (removed); 2 → (removed); & → (removed) |
| `Sancti/12-13 [Postcommunio]` | Hou → Thou |
| `Sancti/12-13r [Introitus]` | anc → and; 44 → (removed); 2 → (removed); & → (removed) |
| `Sancti/12-13r [Postcommunio]` | Hou → Thou |
| `Sancti/12-13t [Introitus]` | anc → and; 44 → (removed); 2 → (removed); & → (removed) |
| `Sancti/12-13t [Postcommunio]` | Hou → Thou |
| `Sancti/12-21 [Introitus]` | o ME → To me (clean copy) |
| `Sancti/12-21 [Tractus]` | neart's → heart's |
| `Sancti/12-27o [Introitus]` | 1s → is; & → (removed); nd → and; & → (removed); 91 → (removed); 2 → (removed) |
| `Sancti/12-29o [Oratio]` | BEEN → Been; 7 → (removed) |
| `Sancti/12-29r [Oratio]` | BEEN → Been; 7 → (removed) |
| `Sancti/12-31 [Postcommunio]` | Ince → Since |
| `Sancti/12-31o [Postcommunio]` | Ince → Since |
| `Tempora/104-0 [Commemoratio Postcommunio]` | Uickened → Quickened; ihis → this |
| `Tempora/104-0 [Commemoratio Secreta]` | à → a; ali → all; & → (removed); nd → and |
| `Tempora/Adv3-3o [OratioL1]` | Asten → Hasten; comune → commune |
| `Tempora/Adv3-5 [Secreta]` | | → (removed); RACIOUSLY → Graciously |
| `Tempora/Adv3-5o [Secreta]` | | → (removed); RACIOUSLY → Graciously |
| `Tempora/Adv3-6o [OratioL5]` | Acco → God (second OCR) |
| `Tempora/Epi1-0 [Tractus]` | Burntoffering → Burnt offering |
| `Tempora/Pasc5-3t [Graduale]` | light → Flight; 16 → (removed); 28 → (removed) |
| `Tempora/Pasc5-5 [Introitus]` | golng → going; 46 → (removed); 2 → (removed) |
| `Tempora/Pasc5-6 [Introitus]` | golng → going; 46 → (removed); 2 → (removed) |
| `Tempora/Pasc6-1 [Introitus]` | golng → going; 46 → (removed); 2 → (removed) |
| `Tempora/Pasc6-2 [Introitus]` | golng → going; 46 → (removed); 2 → (removed) |
| `Tempora/Pasc6-3 [Introitus]` | golng → going; 46 → (removed); 2 → (removed) |
| `Tempora/Pasc6-4 [Introitus]` | golng → going; 46 → (removed); 2 → (removed) |
| `Tempora/Pasc6-4r [Introitus]` | golng → going; 46 → (removed); 2 → (removed) |
| `Tempora/Quad5-5Feriat [Introitus]` | 30 → (removed); 2 → (removed); mé → me |
| `Tempora/Quad5-5Feriat [Offertorium]` | shal → shall |

## Matched by the whole Latin text

Shown in the app. The scan damaged their Latin opening, so they were matched by the whole text; the
missal's Latin they were matched to is given for a look.

| Text | Missal's Latin |
|---|---|

## Revision of every text taken from the scan (2026-10-24)

All 80 texts the app took from the Lasance scan were read for grammar, syntax and completeness, each
doubt checked in both OCRs (1945 scan, HathiTrust's 1942). What was found, and done:

- **Chants laid out wrongly.** Where the scan's verses did not pair one to one with the Latin's, all
  of them were put at the first verse, so a verse could be missing (lost at a page break: "Stir up
  Thy might, O Lord, and come to") or come from another chant (a Gradual's verses for a Paschal
  Alleluia; a Tract's psalm for an Introit). Such chants are now held back (`_chantBlock` in
  `missal_fill.dart`): Tempora/Nat2-0 [GradualeP], Tempora/Nat2-0 [Tractus], Sancti/01-00 [GradualeP], Sancti/01-00 [Tractus], Sancti/01-03n [GradualeP], Sancti/01-03n [Tractus], Sancti/03-24 [Graduale], Sancti/04-23pl [Communio], Sancti/05-08pl [Communio], Sancti/05-13 [Graduale], Sancti/05-13 [Tractus], Sancti/06-12o [Graduale], Sancti/06-24 [GradualeP], Sancti/07-13pl [Tractus], Sancti/07-15pl [Graduale], Sancti/07-20 [GradualeP], Sancti/08-02 [GradualeP], Sancti/08-26pl [Introitus], Sancti/09-09n [Graduale], Sancti/09-09n [Tractus], Sancti/10-21pl [Lectio], Sancti/10-21pl [Graduale], Commune/Propaganda [GradualeP], Commune/C10b [Tractus]. None is said in the 1962 calendar, so no
  day loses its English.
- **Misreadings** (`missal_fixes.dart`): the large initial printed apart ("He Lord saw two brothers",
  "He Lord hath satisfied": the 1942 OCR reads the T beside it; "Am grieved": "I AM grieved"),
  reference debris ("Ecclus.,.", ",,,, Because i delivered"), "Weak" mid-sentence, a stray quote
  mark ("‘Thou", "‘the Lord"), the heading "Greater Alleluia" run into the text.
- **A misprint of the book** (both OCRs read it): "a body Thou has fitted" → "hast", as the
  Douay-Rheims it follows (Heb 10:5).
- **Not changed:** the book's own wording and its archaic English ("hath", "Thou", "Messias",
  "shewed"), its spelling ("honour" beside "honor"), and the words of its day ("the enslaved negroes"
  in St Peter Claver's Collect, as the 1945 book prints it).
- **Found on the way, in DO's English:** `[Qui tecum]` ("Qui tecum vivit et regnat…") is a copy of
  `[Qui vivis]`, so 94 English prayers ended "Who livest and reignest with God the Father" where the
  Latin says "Who liveth and reigneth with Thee"; corrected at import (`_conclusionFixes` in
  `propers_import.dart`), to be sent upstream.
- **The held-back chants filled again (same day)**, in `missal_texts.dart`: each verse as the book
  prints it, found in the other scan or in another Mass of the book that sings it (St Gabriel's
  Alleluia verse from the Guardian Angels' Tract; St Robert Bellarmine's from his Paschal Alleluia;
  the Holy Name's second verse from the next page). The book does not print John 15:16 "Posui vos"
  (it has "Ego vos elegi"): for the two chants that sing it (07-15pl, 08-02), the Douay-Rheims the
  book follows, and the source line says so. Not filled: the Epistles of 09-09n and 10-21pl, whose
  Latin in DO has no title, so the Bible fill cannot place them (neither feast is in the 1962
  calendar).
