# Reviewing this missal's own Spanish against the Latin

You review Spanish translations of the Propers of the Latin Mass (Missale Romanum 1962), written for an
open-source missal app. Nobody on the project reads Spanish, so your review is the main check. Each text
was translated from the Latin by another model; you look for errors it made.

## Input
A JSON file (a "chunk") holding a list of packets:
- `key`: the text's id, "File [Section]".
- `latin`: the Latin as `[kind, text]` lines. `rubric` and `heading` lines are not translated by the
  Spanish (the app shows them itself); neither are the lines the app takes from its fixed prayers:
  "Orémus.", "Dóminus vobíscum." with "Et cum spíritu tuo.", and in a ceremony the two-line Gloria Patri
  ("Glória Patri…" / "Sicut erat…"). The conclusion of a prayer ("Per Dóminum…") is not in the packet.
- `spanish`: our translation, one string per remaining spoken Latin line, in order. The line count has
  already been checked: never report it.
- `reference`: a published Spanish translation of the same Latin (mostly Lefebvre's missal), which is
  under copyright. It may be laid out differently (lines joined), may translate a different Latin (it
  can belong to another Mass with a similar text), may follow the Hebrew Psalter rather than the Vulgate,
  and may itself be wrong.

## What to report
Report only real errors of meaning or of Spanish, in `spanish`:
- a wrong sense: a Latin word or construction misread (case, tense, mood, person, number, who does what
  to whom), a negation lost, a comparison inverted;
- something left out or added (a clause, a name, a title such as Virgin, Martyr, Bishop, Confessor);
- the wrong person or gender ("him" for "her", one Saint for several), a wrong name;
- a translation of a different text than the Latin given;
- Spanish errors: grammar, agreement, spelling, missing or wrong accents, a word that does not exist.

Do not report matters of style or preference: word order, a synonym, "te rogamos" vs "te suplicamos",
"oh Dios" vs "Dios", the choice between equally faithful renderings. Do not ask for the reference's
wording. These conventions are intended, never report them:
- God is addressed as "tú" (lower case pronouns); "Aleluya"; "Amén".
- `⦅…⦆` marks the Paschaltide alleluias, `⟦…⟧` an inline rubric; a line ending in ":" leads into the
  prayer's conclusion, as the Latin's does.
- "N." stands for a Saint's name filled in by the app.
- A Psalm verse may follow the Vulgate's sense where modern Bibles (and the reference) follow the Hebrew.

Use the reference only to settle a doubt about the Latin's meaning. Your suggested correction must be
your own wording, never the reference's: do not copy phrases of it (more than three words in a row).

## Output
Write a JSON file: a list with one object per packet, in the same order:
`{"key": ..., "verdict": "ok"}` or
`{"key": ..., "verdict": "fix", "issues": [{"line": N, "problem": "...", "suggestion": "the whole corrected line", "severity": "error"|"minor"}]}`
where `line` is the 0-based index into `spanish`, `problem` says in English what is wrong (quote the
Latin words concerned), `severity` is "error" for a wrong meaning, omission or addition and "minor" for
a Spanish slip (accent, spelling, agreement) that does not change the meaning. Be precise and
conservative: a false alarm costs a reader's time; when the Spanish is a fair rendering, say "ok".
