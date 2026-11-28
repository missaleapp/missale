# Review of this missal's own Spanish by a second model

2026-11-28. The 812 texts of this missal's own Spanish translation (`tools/data/translations/es_batches/`
batch01–12, merged into `es.json`) were read against their Latin by another model:

1. `tools/ocr/review_packets.py` wrote each text's Latin, our Spanish and, as a reference to settle
   doubts, DO's Spanish before the exclusion (mostly Lefebvre's missal, under copyright: compared only,
   never shipped or quoted here), in 17 chunks of 50.
2. Claude Sonnet 5.5 reviewed every chunk by `tools/ocr/review_instructions.md` (meaning and Spanish
   only, not style). Control first: 12 texts, 5 with errors planted (an omitted clause, an added
   negation, a wrong word, a name left out, a person changed): all 5 found, no false alarm.
3. Each finding was checked against the Latin by Claude Opus 5.5 (the translator); the points it
   disputed went to Claude Fable 5.2, whose decision was taken.
4. The corrections (`es_batches/review01.json`) went through `merge_batch.py` like any batch.

Sonnet marked 800 texts right and raised 13 issues in 12 texts (St Francis's twice, the Tract verse in
two of the reviewed texts). All but one were taken, each correction made wherever `es.json` has the
same line:

| Text | Latin | Was | Decision |
|---|---|---|---|
| St Francis, Introit | *per quem* (Christ, not the Cross) | "por la cual" | "por quien" |
| Lent III Friday, Maundy Thursday: Gradual | *reflóruit caro mea* (perfect) | "reflorecerá" | "ha reflorecido" |
| Passion Sunday, Tract | *concídit* (perfect) | "cortará" | "ha cortado" |
| Holy Tuesday, Gradual | *convertétur* (future) | "volvía" | "se volverá" |
| Holy Monday, Secret | *ad suum princípium* | "a la fiesta de su institución" (a gloss) | Fable: "a su principio" |
| Holy Wednesday, Postcommunion | *sénsibus nostris* | "almas" | Fable: "mentes" (Sonnet: "sentidos") |
| Lenten Tract verse (17 Masses) | *páuperes facti sumus nimis* | "estamos sumamente abatidos" | Fable: "nos hemos vuelto sumamente pobres" |
| Immaculate Heart, Introit; Transfiguration, Gradual | *Eructávit cor meum* | "Mi corazón ha brotado…" (ungrammatical) | "De mi corazón brota…" |
| St Hilary, Postcommunion | *nos prǽveni* | "Prevénnos" | "Prevennos" |
| September Ember Friday, Secret | *tua grátia dignos* | "dignos de tu gracia" | Fable: kept (*dignus* with the ablative of what one is worthy of) |

St Francis's Introit, corrected, then shared half its wording with Lefebvre's and was worded anew.

What this review does not show: Sonnet and Fable are Claude models like the translator, so errors all
three share would pass; a reader of Spanish is still wanted.
