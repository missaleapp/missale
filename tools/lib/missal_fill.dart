/// Propers Divinum Officium has not translated, filled from a public-domain
/// hand missal (Latin and translation side by side, as text).
///
/// The missal's text is read as entries: a heading (INTROIT, COLLECT...),
/// the Latin, and the translation in [brackets]. Each entry is matched to
/// DO's sections by its Latin, not by the Mass's name, so a text serves
/// every file that has it (Commons, Masses repeating a Sunday's prayers).
/// A Gradual takes the missal's following Alleluia or Tract when DO's
/// section has them too.
library;

import 'hocr_missal.dart' show restoreInitial;
import 'missal_check.dart';
import 'ocr_merge.dart';
import 'ocr_repair.dart';
import 'model.dart';
import 'propers_import.dart';
import 'reading_fill.dart';

class MissalEntry {
  MissalEntry(this.heading, this.latin, this.translation, {this.ocr = false});

  final String heading, latin, translation;

  /// From an OCR'd scan: used only if every word of [translation] is known
  /// (see [fillFromMissal]'s vocabulary).
  final bool ocr;

  /// [latin] as letters only (see [missalLetters]).
  late final String letters = missalLetters(latin);
}

/// Letters only, for comparing Latin texts: no accents, case, punctuation
/// or digits; i for j; æ, œ, ae and oe all as e.
String missalLetters(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('⟦[^⟧]*⟧'), '')
    .replaceAll(RegExp('⦅[^⦆]*⦆'), '')
    .replaceAll(RegExp('[ǽæœ]'), 'ae')
    // The scan often reads an accent as an umlaut ("tuörum", "salütis").
    .replaceAll(RegExp('[áàâä]'), 'a')
    .replaceAll(RegExp('[éèëê]'), 'e')
    .replaceAll(RegExp('[íìîï]'), 'i')
    .replaceAll(RegExp('[óòôö]'), 'o')
    .replaceAll(RegExp('[úùûü]'), 'u')
    .replaceAll('ý', 'y')
    .replaceAll('j', 'i')
    .replaceAll(RegExp('[^a-z]'), '')
    // Scans often read æ as e ("Ecclésie", "quesumus"): compare them as one.
    .replaceAll('oe', 'e')
    .replaceAll('ae', 'e');

final _heading = RegExp(r'^([A-Z][A-Z ]{3,}?)(?:\s+-\s+.*)?\s*$');

/// Reads a missal's text (`pdftotext -layout`): Latin at the margin, the
/// translation indented in [brackets].
/// [ocr]: the text comes from an OCR'd scan (see [MissalEntry.ocr]).
List<MissalEntry> parseMissal(String text, {bool ocr = false}) {
  final entries = <MissalEntry>[];
  var heading = '';
  final latin = <String>[];
  StringBuffer? translation;
  for (var line in text.split(RegExp(r'\r?\n'))) {
    line = line.replaceAll('\f', '');
    final t = line.trim();
    if (translation != null) {
      translation.write(' $t');
      if (t.endsWith(']')) {
        var tr = translation.toString().trim();
        tr = tr.substring(1, tr.length - 1).trim();
        if (latin.isNotEmpty) {
          entries.add(MissalEntry(heading, latin.join(' '), tr));
        }
        latin.clear();
        translation = null;
      }
      continue;
    }
    if (t.isEmpty) continue;
    if (t.startsWith('[')) {
      translation = StringBuffer(t);
      if (t.endsWith(']')) {
        // A one-line translation: close it at once.
        translation = null;
        if (latin.isNotEmpty) {
          entries.add(
            MissalEntry(
              heading,
              latin.join(' '),
              t.substring(1, t.length - 1).trim(),
            ),
          );
        }
        latin.clear();
      }
      continue;
    }
    final h = line.startsWith(' ') ? null : _heading.firstMatch(t);
    if (h != null) {
      heading = h[1]!.trim();
      latin.clear();
    } else if (!line.startsWith(' ')) {
      latin.add(t);
    }
  }
  return [for (final e in entries) _tidy(e, ocr)];
}

MissalEntry _tidy(MissalEntry e, bool ocr) => MissalEntry(
  e.heading,
  e.latin.replaceAllMapped(RegExp(r'(\w)- (\w)'), (m) => '${m[1]}${m[2]}'),
  // Missals set the first words in capitals ("GRACIOUSLY hear").
  restoreInitial(e.translation.replaceAll(RegExp(r'\s+'), ' ')),
  ocr: ocr,
);

/// Sections a missal fills, and how.
final _prayer = RegExp(
  r'^(Oratio|Secreta|Postcommunio|Super populum|Commemoratio (Oratio|Secreta|Postcommunio)|OratioL\d)$',
);
final _chant = RegExp(
  r'^(Introitus|Graduale|GradualeP|Tractus|Sequentia|Offertorium|Communio)$',
);

/// The missal's short conclusion ("Through our Lord.") and anything after
/// it (the book's rubrics run on: "Concluding Prayers", "Preface No. 4"):
/// the full conclusion comes from the translation's Prayers.
final _shortConclusion = RegExp(
  r"""(?:^|(?<=[.:;,!?]))\s*['"‘’“”]?\s*(Through ([Oo]ur|the same|Jesus)|Who (livest|liveth|with|lives)|Per Dominum)\b.*$""",
);

/// Fills the sections of [translated] that [latin] has and it lacks (or has
/// only from a Bible, which the Missal's own wording replaces) from the
/// missal's [entries]. [conclusionsLatin] and [conclusions] are the
/// `$Per Dominum`-style conclusions of the two languages.
/// Sections a hand missal's text must not fill, by language: the entry its
/// Latin's opening finds is another form of the text, or the scan ran it on
/// into another part (each read against the Latin, which the Bible or this
/// missal's own translation then follows).
const missalRefused = <String, Set<String>>{
  'en': {
    // Apoc 12:1, then a Psalm verse and the Gloria Patri of an Introit.
    'Sancti/10-12br [Lectio]',
    // The New Roman Missal's Mediatrix Mass has Ps 44:2 at its Introit, the
    // Brazilian proper (Keckeisen, 1947) Ps 120:1.
    'Sancti/10-01br [Introitus]',
    // Another Mass's "Quam magna", without the feast's Alleluia.
    'Tempora/Pent03-4br [Offertorium]',
  },
};

FillResult fillFromMissal(
  String lang,
  String sourceName,
  List<MissalEntry> entries,
  Map<String, ProperFile> latin,
  Map<String, ProperFile> translated,
  Map<String, List<Line>> conclusionsLatin,
  Map<String, List<Line>> conclusions, {
  Set<String> vocabulary = const {},
  Map<String, int> frequencies = const {},
  Set<String> lowerCase = const {},
  ReferenceBook? witness,
}) {
  final result = FillResult();
  final titleOf = readingTitles(latin, translated);
  // Each entry's opening, and a second stretch further in: one wrong letter
  // (DO's "Múnera tibi, Dómine, nostra devotiónis" for "nostræ") must not
  // hide a text.
  final probes = [
    for (final e in entries)
      if (e.letters.length >= 45) e.letters.substring(3, 43) else null,
  ];
  final probes2 = [
    for (final e in entries)
      if (e.letters.length >= 70) e.letters.substring(30, 70) else null,
  ];
  final loose = _LooseMatcher(entries);

  for (final MapEntry(key: id, value: f) in latin.entries) {
    for (final MapEntry(key: name, value: la) in f.sections.entries) {
      final reading = readingSection.hasMatch(name);
      if (!reading && !_prayer.hasMatch(name) && !_chant.hasMatch(name)) {
        continue;
      }
      final existing = translated[id]?.sections[name];
      if (existing != null && existing.source == null) continue;
      if (missalRefused[lang]?.contains('$id [$name]') ?? false) continue;
      final spoken = la.lines.where((l) => l.kind.isSpoken).toList();
      final all = missalLetters(spoken.map((l) => l.text).join(' '));
      final main = spoken
          .map((l) => missalLetters(l.text))
          .firstWhere((t) => t.length >= 45, orElse: () => '');
      if (all.length < 30) continue;
      // A Common's "N." and a Saint's name are not interchangeable: one
      // Saint's name must not land in a Common, nor the reverse. The book
      // prints a Common's prayer both ways, so the right copy is chosen.
      final latinHasN = la.lines.any((l) => RegExp(r'\bN\.').hasMatch(l.text));
      bool sameN(MissalEntry e) =>
          RegExp(r'\bN\.').hasMatch(e.translation) == latinHasN;
      final candidates = main.isEmpty
          ? <int>[]
          : [
              for (var k = 0; k < entries.length; k++)
                if ((probes[k] != null &&
                            all.contains(probes[k]!) &&
                            entries[k].letters.contains(
                              main.substring(3, 43),
                            ) ||
                        // Further in, prayers may share their words ("beáti
                        // Pauli Apóstoli prædicatióne docuísti"): the
                        // opening's first words must agree too.
                        probes2[k] != null &&
                            main.length >= 70 &&
                            entries[k].letters.contains(
                              main.substring(3, 18),
                            ) &&
                            all.contains(probes2[k]!) &&
                            entries[k].letters.contains(
                              main.substring(30, 70),
                            )) &&
                    _fits(entries[k], name) &&
                    sameN(entries[k]) &&
                    // A Common's prayer is printed for each Saint, "him",
                    // "her" or "them": the one this Mass is for.
                    (!_prayer.hasMatch(name) ||
                        _sameSaints(entries[k].translation, f.title)) &&
                    // Texts may open alike and part later (one Pope or two,
                    // a Gradual's Alleluia verse): most of the entry's
                    // Latin must be DO's (one Pope's Collect for two: 46%;
                    // the right entries 75-90%). A reading is matched by
                    // its opening only.
                    (reading || _coverage(entries[k].letters, all) >= 0.5) &&
                    // A chant's every verse, not its respond only: the
                    // Chrism Mass's Gradual has Pentecost XI's respond with
                    // a verse of its own.
                    (!_chant.hasMatch(name) ||
                        spoken.every((l) {
                          final t = missalLetters(l.text);
                          return t.length < 30 ||
                              _coverage(t, entries[k].letters) >= 0.5;
                        })))
                  k,
            ];
      if (!reading) {
        // The entry whose whole Latin is most DO's first; then one under the
        // section's own heading (an Offertory and a Gradual open alike:
        // "Invéni David"). A copy too damaged to use gives way to the next.
        // Both ways: an entry that is all DO's but short of it (an
        // Offertory's words for a Gradual with its verse) loses to a whole one.
        // A clean text (not a scan's OCR) wins unless clearly less whole.
        double score(int k) =>
            _coverage(entries[k].letters, all) +
            _coverage(all, entries[k].letters) +
            (_ownHeading(entries[k].heading, name) ? 0.05 : 0) +
            (entries[k].ocr ? 0 : 0.3);
        final scores = {for (final k in candidates) k: score(k)};
        candidates.sort((a, b) => scores[b]!.compareTo(scores[a]!));
      }

      // How the text opens, by the copies' vote: the book prints a Common's
      // texts many times, and the scan loses an initial in some ("Me Thy
      // friends", "o ME Thy friends", "To me Thy friends" four times). A
      // clean (not scanned) copy counts most.
      String? clean;
      {
        String key(String t) => RegExp(
          r'[A-Za-z]+',
        ).allMatches(t).take(2).map((m) => m[0]!.toLowerCase()).join(' ');
        final votes = <String, (int, String)>{};
        for (final k in candidates) {
          final t = entries[k].translation;
          if (!t.startsWith(RegExp('[A-Z]'))) continue;
          final v = votes[key(t)];
          votes[key(t)] = ((v?.$1 ?? 0) + (entries[k].ocr ? 1 : 5), v?.$2 ?? t);
        }
        clean = (votes.values.toList()..sort((a, b) => b.$1.compareTo(a.$1)))
            .firstOrNull
            ?.$2;
      }

      // Fills the section from candidate [i] (null: the looser match);
      // the reason it could not, if it could not.
      ({String key, String text, String reason})? attempt(int? i) {
        List<MissalEntry>? parts;
        if (i != null) {
          // A Gradual continues with the missal's Alleluia or Tract.
          parts = [entries[i]];
          for (var k = i + 1; k < entries.length; k++) {
            final p = probes[k];
            if (!RegExp('ALLELUIA|TRACT').hasMatch(entries[k].heading) ||
                p == null ||
                !all.contains(p)) {
              break;
            }
            parts.add(entries[k]);
          }
        } else {
          // Otherwise a looser match on the whole text, for Latin the scan
          // damaged at the start.
          parts = loose.match(all, (e) => _fits(e, name) && sameN(e));
        }
        if (parts == null) return (key: '', text: '', reason: '');
        // With a Gradual's Alleluia or Tract, the parts together.
        if (parts.any((e) => RegExp(r'\bN\.').hasMatch(e.translation)) !=
            latinHasN) {
          return (key: '', text: '', reason: '');
        }
        // A scanned reading opens with a title, a large initial and small
        // capitals, where OCR damage piles up ("Hus Saith the Lord"):
        // readings come from clean texts only (else a Bible fills them).
        if (reading && parts.any((e) => e.ocr)) {
          return (key: '', text: '', reason: '');
        }
        // An OCR'd text with a word that is not English (a misread, a piece
        // of the other column) is repaired if it can be. Each part is
        // repaired on its own (see ocr_repair.dart); a text with a word
        // still unknown waits for a proofreader.
        final translations = [
          for (final e in parts)
            _optional(
              // A prayer ends at its conclusion; what follows is the book's
              // rubric.
              _prayer.hasMatch(name) && (la.conclusion ?? 0) > 0
                  ? _withoutStrayMarks(
                      e.translation.replaceFirst(_shortConclusion, ''),
                    )
                  : _withoutStrayMarks(_withoutRubricTail(e.translation)),
              e.latin,
              all,
            ),
        ];
        final changes = <String>[];
        var doubt = <String>[];
        var merged = false;
        for (var k = 0; k < parts.length; k++) {
          if (!parts[k].ocr) continue;
          // The opening's small capitals, cased word by word ("The Wicked
          // have waited"): as the translation writes them inside a sentence.
          translations[k] = _recaseOpening(translations[k], lowerCase);
          // A clean copy of the same text says how it opens ("The just"
          // for "He just", "To me Thy friends" for "Me Thy friends").
          if (k == 0 && clean != null) {
            translations[0] = _openingFrom(clean, translations[0], changes);
          }
          final unknown = unknownWords(translations[k], vocabulary);
          // A text opening in lower case, or with a word no trusted text
          // has, has lost its large initial.
          final first = RegExp(r"[A-Za-z]+").firstMatch(translations[k])?[0];
          final lost =
              translations[k].startsWith(RegExp('[a-z]')) ||
              first != null &&
                  first.length >= 3 &&
                  !frequencies.containsKey(first.toLowerCase());
          if (unknown.isEmpty && !lost) continue;
          Repair? repair(String t) {
            final r = repairOcr(
              t,
              vocabulary.contains,
              (w) => frequencies[w] ?? 0,
            );
            return r == null || unknownWords(r.text, vocabulary).isNotEmpty
                ? null
                : r;
          }

          var r = repair(translations[k]);
          // What the repair cannot settle, a second OCR of the book may have
          // read rightly (see ocr_merge.dart).
          if (r == null && witness != null) {
            final m = mergeReadings(
              translations[k],
              witness,
              vocabulary.contains,
              (w) => frequencies.containsKey(w),
            );
            final r2 = m == null ? null : repair(m.text);
            if (m != null && r2 != null) {
              r = Repair(r2.text, [
                for (final c in m.changes) '$c (second OCR)',
                ...r2.changes,
              ]);
              merged = true;
            }
          }
          if (r == null) {
            doubt = unknown.isEmpty ? ['(no initial)'] : unknown;
            break;
          }
          translations[k] = r.text;
          changes.addAll(r.changes);
        }
        // A chant holding a prayer's conclusion has swallowed the next part
        // (the scan missed the heading between them).
        if (_chant.hasMatch(name) &&
            translations.any((t) => _shortConclusion.hasMatch(t))) {
          doubt = ['(a prayer within the chant)'];
        }
        if (doubt.isNotEmpty) {
          return (
            key: '$id [$name]',
            text: translations.join(' '),
            reason: 'OCR doubt: ${doubt.take(5).join(', ')}',
          );
        }
        final text = translations.join(' ');
        final block = reading
            ? _reading(la, name, text, titleOf)
            : _prayer.hasMatch(name)
            ? _prayerBlock(la, text, conclusionsLatin, conclusions)
            : _chantBlock(la, name, translations);
        if (block == null) {
          return (
            key: '$id [$name]',
            text: text,
            reason: 'matched, but could not be laid out',
          );
        }
        block.source = sourceName;
        (translated[id] ??= ProperFile(id)).sections[name] = block;
        result.filled.add('$id [$name]');
        if (changes.isNotEmpty) {
          result.repaired.add('$id [$name]: ${changes.join('; ')}');
        }
        if (merged) result.merged.add('$id [$name]');
        if (i == null) {
          // With the missal's Latin it was matched to, for a look.
          final la0 = parts.first.latin;
          result.loose.add(
            '$id [$name] ← ${la0.length > 70 ? la0.substring(0, 70) : la0}',
          );
        }
        return null;
      }

      // Each candidate in turn, then the looser match; the first failure
      // with a reason is reported if none succeeds.
      ({String key, String text, String reason})? failed;
      var done = false;
      for (final i in <int?>[...candidates, if (candidates.isEmpty) null]) {
        final r = attempt(i);
        if (r == null) {
          done = true;
          break;
        }
        if (r.reason.isNotEmpty) failed ??= r;
      }
      if (!done && failed != null) {
        if (failed.reason.startsWith('OCR doubt')) {
          result.heldText[failed.key] = failed.text;
        }
        result.skipped.add('${failed.key}: ${failed.reason}');
      }
    }
  }
  return result;
}

/// A reading: the title as the translation writes it, the reference, and
/// the missal's text.
Block? _reading(
  Block la,
  String name,
  String text,
  String? Function(Block, String) titleOf,
) {
  final title = titleOf(la, name);
  final cite = la.lines.where((l) => l.kind == Kind.rubric).firstOrNull;
  if (title == null || cite == null) return null;
  // The missal's own title ("Lesson from the Epistle...", "Continuation
  // of the holy Gospel...") is replaced by the translation's usual one.
  final body = restoreInitial(
    text.replaceFirst(
      // The Gospel's ✠ is often read as letters ("KH", "In") before it.
      RegExp(
        r'^(?:\S{1,3}\s+)?(Lesson|Continuation|Beginning|Sequel|The (holy )?Gospel)[^.]*\.\s*',
      ),
      '',
    ),
  );
  return Block(null)
    ..lines.addAll([
      Line(Kind.text, title),
      Line(Kind.rubric, cite.text),
      Line(Kind.text, body),
    ]);
}

/// A prayer: the missal's text, then the translation's own full conclusion
/// (the one matching the Latin's).
Block? _prayerBlock(
  Block la,
  String text,
  Map<String, List<Line>> conclusionsLatin,
  Map<String, List<Line>> conclusions,
) {
  final n = la.conclusion ?? 0;
  List<Line> ending = const [];
  if (n > 0) {
    final laEnd = la.lines
        .sublist(la.lines.length - n)
        .map((l) => l.text)
        .join('\n');
    final name = conclusionsLatin.entries
        .where((e) => e.value.map((l) => l.text).join('\n') == laEnd)
        .firstOrNull
        ?.key;
    ending = conclusions[name] ?? const [];
    if (ending.isEmpty) return null;
  }
  // A prayer ends with a full stop ("…of the whole Church, Through our
  // Lord." leaves a comma).
  final body = (n > 0 ? text.replaceFirst(_shortConclusion, '') : text)
      .trim()
      .replaceFirst(RegExp(r'[,;]$'), '.');
  // A Prayer over the People opens with lines of its own ("Orémus." /
  // "Humiliáte cápita vestra Deo."): the translation's first sentences.
  final opening = [
    for (final l in la.lines.take(la.lines.length - n))
      if (l.kind.isSpoken) l,
  ];
  final lead =
      opening.length > 1 &&
          opening
              .take(opening.length - 1)
              .every((l) => l.text.split(' ').length <= 6)
      ? opening.length - 1
      : 0;
  final sentences = RegExp(r'[^.!?]+[.!?]+\s*').allMatches(body).toList();
  if (lead > 0 && sentences.length > lead) {
    final rest = body.substring(sentences[lead - 1].end).trim();
    return Block(null)
      ..lines.addAll([
        for (var k = 0; k < lead; k++)
          Line(opening[k].kind, sentences[k][0]!.trim()),
        Line(Kind.text, rest),
      ])
      ..lines.addAll(ending)
      ..conclusion = n > 0 ? ending.length : null;
  }
  return Block(null)
    ..lines.add(Line(Kind.text, body))
    ..lines.addAll(ending)
    ..conclusion = n > 0 ? ending.length : null;
}

/// A chant (Introit, Gradual, Offertory...): the Latin's references kept in
/// place, the missal's verses ("V. ...") in the Latin's spoken places when
/// they correspond one to one.
Block? _chantBlock(Block la, String name, List<String> parts) {
  // Each part (Gradual, Alleluia, Tract) starts a new line.
  // The Paschaltide alleluias, "(P. T. Alleluia, alleluia.)", marked as
  // the Latin marks them, or left out if the Latin has none.
  final paschal = la.lines.any((l) => l.text.contains('⦅'));
  String season(String s) => s
      .replaceAllMapped(_paschalNote, (m) {
        if (!paschal) return '';
        final a = (m[1] ?? m[2]!).replaceFirst(RegExp(r"[,.]?$"), ".");
        return ' ⦅$a⦆ ';
      })
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAllMapped(RegExp(r'\s+([.,;:])'), (m) => m[1]!)
      .replaceAll(RegExp(r'(?<!\.)\.\.(?!\.)'), '.')
      .trim();
  // "V. Thou" and "V.Thou" alike.
  var split = [
    for (final p in parts) ...p.split(RegExp(r'\s+V\.\s*(?=[A-Z])')),
  ];
  if (name == 'Introitus' && split.isNotEmpty) {
    // The psalm verse is marked by its reference ("Ps. 118, 1."): mark it
    // before the references go.
    split[0] = split[0].replaceFirst(
      RegExp(r'\s+Ps\.[\s\d,;:.\-–]*(?=\S)'),
      ' Ps. ',
    );
  }
  var segments = split.map((s) => season(_withoutReferences(s))).toList();
  // "V. Glory be to the Father.", its ℣ often misread ("F. Glory."): the
  // Ordinary adds the Gloria Patri itself (&Gloria).
  final glory = RegExp(r'\s*(\b[A-Z]\.\s*)?Glory( be to the Father)?\.?\s*$');
  if (name == 'Introitus') {
    // "Antiphon. Ps. Verse. Glory." — the antiphon is said again.
    final m = RegExp(r'^(.*?)\s+Ps\.\s+(.*)$').firstMatch(segments.first);
    if (m != null) {
      segments = [m[1]!, m[2]!.replaceFirst(glory, ''), m[1]!];
    }
  }
  segments = [
    for (final s in segments)
      if (s.replaceFirst(glory, '').replaceAll(RegExp(r'\bPs\.\s*'), '').trim()
          case final t when t.isNotEmpty)
        t,
  ];
  final spokenLines = [
    for (final l in la.lines)
      if (l.kind.isSpoken) l,
  ];
  // "Alleluia, alleluia. Verse…" where the Latin has the alleluias apart.
  final alleluia = RegExp(r'^(Alleluia, alleluia[.,]?)\s+(?=\S)');
  for (
    var k = 0;
    k < segments.length && segments.length < spokenLines.length;
    k++
  ) {
    final m = alleluia.firstMatch(segments[k]);
    if (m != null &&
        RegExp(
          r'^Allel[uú][ij]a, allel[uú][ij]a[.,]?$',
        ).hasMatch(spokenLines[k].text.trim())) {
      segments.replaceRange(k, k + 1, [
        'Alleluia, alleluia.',
        segments[k].substring(m.end),
      ]);
    }
  }
  // Each verse in its Latin place, or nothing: a verse lost at a page break,
  // or a text from another chant, is not shown in the wrong place.
  if (segments.length != spokenLines.length) return null;
  // Where the Latin sings only alleluias, so must the missal (else its
  // verses belong to another chant: a Gradual for the Paschal Alleluia).
  final alleluias = RegExp(
    r'^(Allel[uú][ij]a[,.]?\s*)+$',
    caseSensitive: false,
  );
  for (var k = 0; k < segments.length; k++) {
    if (alleluias.hasMatch(spokenLines[k].text.trim()) &&
        !alleluias.hasMatch(segments[k])) {
      return null;
    }
  }
  final closed = RegExp(r'[.!?⦆]["’”]?$');
  if (!segments.every((s) => closed.hasMatch(s))) return null;
  if (spokenLines.length > 2 &&
      spokenLines.first.text == spokenLines.last.text &&
      segments.first != segments.last) {
    return null; // an Introit's antiphon, said again
  }
  final out = Block(null);
  var s = 0;
  for (final l in la.lines) {
    out.lines.add(l.kind.isSpoken ? Line(l.kind, segments[s++]) : l);
  }
  return out;
}

/// A chant's text without the references some missals print in it
/// ("Ps. 138, 1, 2."): the Latin's own reference lines are kept instead.
String _withoutReferences(String s) => s
    .replaceAll(
      RegExp(
        r'\b(Ps|Psalm|[1-4]?\s?[A-Z][a-z]{1,6})\.?\s*\d+[\d,\s\-–]*\.?\s*',
      ),
      '',
    )
    .replaceFirst(RegExp(r'^\d+[\d,\s\-–]*\.\s*'), '')
    // What the OCR left of a reference whose numbers it lost ("Ps.,,.").
    .replaceAll(RegExp(r'\bPs\.[\s.,;:]*'), 'Ps. ')
    // The rubric printed beside a Gradual ("Munda cor meum...").
    .replaceFirst(RegExp(r'\s*Mund[ae] [Cc]or [Mm]eum\b.*$'), '')
    .trim();

/// The words of [text] (ignoring references) that are not in [vocabulary].
List<String> unknownWords(String text, Set<String> vocabulary) => [
  for (final m in RegExp(
    r"[A-Za-zÀ-ÿ’']+|[0-9@#$%&*|]+",
  ).allMatches(_withoutReferences(text)))
    // A word in capitals inside a text ("a II covenant") is debris too.
    if (!vocabulary.contains(_norm(m[0]!)) ||
        m.start > 0 && RegExp(r"^[A-Z]{2,}$").hasMatch(m[0]!))
      m[0]!,
];

/// Words known to be English: from texts already trusted (DO's translations,
/// a Bible, a clean missal).
Set<String> vocabularyOf(Iterable<String> texts) => {
  for (final t in texts)
    for (final m in RegExp(r"[A-Za-z’']+").allMatches(t)) _norm(m[0]!),
};

/// A word as the vocabulary keeps it: lower case, straight apostrophe, no
/// quote marks around it.
String _norm(String w) =>
    w.toLowerCase().replaceAll('’', "'").replaceAll(RegExp(r"^'+|'+$"), '');

/// How often each word occurs in [texts] (to choose between repairs).
Map<String, int> wordFrequencies(Iterable<String> texts) {
  final counts = <String, int>{};
  for (final t in texts) {
    for (final m in RegExp(r"[A-Za-z’']+").allMatches(t)) {
      counts.update(_norm(m[0]!), (n) => n + 1, ifAbsent: () => 1);
    }
  }
  return counts;
}

/// The second, looser match: by the overlapping 7-letter pieces of the
/// whole Latin text, so a text whose opening the scan damaged is still
/// found. An entry matches when most of its pieces are in DO's text; a
/// Gradual takes the Alleluia or Tract after it; together they must cover
/// most of DO's text.
class _LooseMatcher {
  _LooseMatcher(this.entries) {
    for (var k = 0; k < entries.length; k++) {
      final s = _pieces(entries[k].letters);
      _pieceSets.add(s);
      for (final p in s) {
        (_index[p] ??= []).add(k);
      }
    }
  }

  final List<MissalEntry> entries;
  final _pieceSets = <Set<String>>[];
  final _index = <String, List<int>>{};

  static const _n = 7, _entryShare = 0.6, _textShare = 0.6;

  static Set<String> _pieces(String s) => {
    for (var i = 0; i + _n <= s.length; i++) s.substring(i, i + _n),
  };

  List<MissalEntry>? match(
    String letters,
    bool Function(MissalEntry entry) fits,
  ) {
    final mine = _pieces(letters);
    if (mine.length < 20) return null;
    final hits = <int, int>{};
    for (final p in mine) {
      for (final k in _index[p] ?? const <int>[]) {
        hits[k] = (hits[k] ?? 0) + 1;
      }
    }
    double share(int k) => (hits[k] ?? 0) / _pieceSets[k].length;
    final candidates = [
      for (final k in hits.keys)
        if (_pieceSets[k].length >= 15 &&
            share(k) >= _entryShare &&
            fits(entries[k]))
          k,
    ]..sort((a, b) => hits[b]!.compareTo(hits[a]!));
    if (candidates.isEmpty) return null;
    final first = candidates.first;
    final parts = [first];
    for (var k = first + 1; k < entries.length; k++) {
      if (!RegExp('ALLELUIA|TRACT').hasMatch(entries[k].heading) ||
          share(k) < _entryShare) {
        break;
      }
      parts.add(k);
    }
    final covered = {
      for (final k in parts) ..._pieceSets[k],
    }.intersection(mine);
    if (covered.length / mine.length < _textShare) return null;
    return [for (final k in parts) entries[k]];
  }
}

/// A missal's note of the Paschaltide alleluias: "(P. T. Alleluia,
/// alleluia.)", "T.P. Alleluia", "(Alleluia.)" at a chant's end.
final _paschalNote = RegExp(
  // "P. T." / "T. P." before the alleluias (brackets or not), or the
  // alleluias alone in brackets.
  r'\(?\s*\b(?:P\.?\s*T|T\.?\s*P)\b\.?\s*(' +
      _alleluias +
      r')\s*\)?|\(\s*(?=[Aa]llel)(' +
      _alleluias +
      r')\s*\)',
);
const _alleluias = r'[Aa]llel[uú]i?a[,.]?(?:\s*[Aa]llel[uú]i?a[,.]?)?';

/// Whether a missal entry can be the text of DO's section [name]: a prayer
/// is not a chant, though some open alike (the Secret "Protéctor noster,
/// áspice, Deus" and the Introit of the same words). A scan's headings are
/// not reliable (a missed one leaves the last in force), so a prayer is
/// known by its conclusion, and a heading only counts against it.
bool _fits(MissalEntry entry, String name) {
  String? kind(String s) {
    final h = s.toUpperCase();
    if (RegExp('POST ?COMMUNIO|COLLECT|SECRET|PRAYER|ORATIO').hasMatch(h)) {
      return 'prayer';
    }
    if (RegExp(
      'INTROIT|GRADUAL|TRACT|ALLELUIA|SEQUENCE|OFFERTOR|COMMUNIO',
    ).hasMatch(h)) {
      return 'chant';
    }
    return null;
  }

  final concluded =
      _shortConclusion.hasMatch(entry.translation) ||
      RegExp(
        r'\b(Per (Dómi|Domi|eúndem|eundem)|Qui (vivis|tecum))',
      ).hasMatch(entry.latin);
  return switch (kind(name)) {
    'prayer' => concluded || kind(entry.heading) != 'chant',
    'chant' => !concluded || kind(entry.heading) != 'prayer',
    _ => true,
  };
}

/// Words a translation writes in lower case inside a sentence (at least
/// three times as often as with a capital), from its trusted [texts].
/// Pronouns are left out: "Thee" for God and "thee" otherwise are both
/// right.
Set<String> lowerCaseWords(Iterable<String> texts) {
  final upper = <String, int>{}, lower = <String, int>{};
  for (final t in texts) {
    for (final m in RegExp(r"(?<=[a-z,;:] )([A-Za-z]+)").allMatches(t)) {
      final w = m[1]!;
      (w[0] == w[0].toUpperCase() ? upper : lower).update(
        w.toLowerCase(),
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
  }
  const pronouns = {
    'thee',
    'thou',
    'thy',
    'thine',
    'thyself',
    'he',
    'him',
    'his',
    'himself',
    'me',
    'my',
    'mine',
    'who',
    'whom',
    'whose',
    'i',
  };
  return {
    for (final MapEntry(key: w, value: n) in lower.entries)
      if (n >= 3 * (upper[w] ?? 0) && !pronouns.contains(w)) w,
  };
}

/// [text]'s opening words after the first, capitalized as small capitals
/// turned to ordinary case leave them, in lower case where the
/// translation writes them so.
String _recaseOpening(String text, Set<String> lowerCase) {
  final m = RegExp(
    r'^(\S+)((?: [A-Z][a-z]+)+)(?=[\s,;:.!?]|$)',
  ).firstMatch(text);
  if (m == null) return text;
  final rest = m[2]!
      .split(' ')
      .skip(1)
      .map((w) => lowerCase.contains(w.toLowerCase()) ? w.toLowerCase() : w);
  return '${m[1]} ${rest.join(' ')}${text.substring(m.end)}';
}

/// A Common's words that only some Saints take, printed in brackets in
/// both columns ("per beátum N. (Mártyrem tuum atque) Summum Pontíficem",
/// "the Blessed N. (Thy Martyr and) Supreme Pontiff"): kept, without the
/// brackets, where DO's Latin ([doLetters]) has them, else left out.
String _optional(String translation, String latin, String doLetters) {
  final la = RegExp(r'\(([^)]*)\)').allMatches(latin).toList();
  final en = RegExp(r'\s*\(([^)]*)\)').allMatches(translation).toList();
  if (la.isEmpty || la.length != en.length) return translation;
  var out = translation;
  for (var k = en.length - 1; k >= 0; k--) {
    final keep = doLetters.contains(missalLetters(la[k][1]!));
    out = out.replaceRange(en[k].start, en[k].end, keep ? ' ${en[k][1]}' : '');
  }
  return out;
}

/// Whether a missal [heading] is DO's section [name] itself.
bool _ownHeading(String heading, String name) => switch (name) {
  'Introitus' => heading.contains('INTROIT'),
  'Graduale' ||
  'GradualeP' ||
  'Tractus' => RegExp('GRADUAL|TRACT|ALLELUIA').hasMatch(heading),
  'Offertorium' => heading.contains('OFFERTOR'),
  'Communio' => heading.contains('COMMUNION') && !heading.contains('POST'),
  'Postcommunio' => heading.contains('POSTCOMMUNION'),
  'Secreta' => heading.contains('SECRET'),
  _ => false,
};

/// A chant without the book's directions after it ("Offertory Prayers,",
/// "Preface for Weekdays,", the page they are on).
String _withoutRubricTail(String s) => s.replaceFirst(
  RegExp(
    r'\s*\b(Offertory Prayers|Concluding Prayers|Preface for Weekdays|'
    r'Preface No\.|Commemoration of)\b.*$',
  ),
  '',
);

/// A quote mark standing alone between words ("O Lord, „ the gifts").
String _withoutStrayMarks(String s) => s
    .replaceAll(RegExp(r'\s[„‚"]\s'), ' ')
    // A full stop read twice ("my church.. And"), not an ellipsis.
    .replaceAll(RegExp(r'(?<!\.)\.\.(?!\.)'), '.')
    // An accent the English does not write ("Allelúia").
    .replaceAllMapped(RegExp('(A|a)llel[uú]i?a'), (m) => '${m[1]}lleluia');

/// The share of [letters]' 10-letter pieces (every fifth) found in [text]:
/// how much of a missal entry's Latin is DO's.
double _coverage(String letters, String text) {
  var n = 0, found = 0;
  for (var i = 0; i + 10 <= letters.length; i += 5, n++) {
    if (text.contains(letters.substring(i, i + 10))) found++;
  }
  return n == 0 ? 0 : found / n;
}

/// Whether a prayer [translation] speaks of the Saints of a Mass titled
/// [title] as the book would for it: "him", "her" or "them" (in lower case;
/// the book writes God's "Him" and "His" with a capital). Unknown (no
/// title, or not a Saint's Mass) passes.
bool _sameSaints(String translation, String? title) {
  if (title == null) return true;
  final String saints;
  if (RegExp(r'plurium|\bS[Ss]\.|Sanctorum').hasMatch(title)) {
    saints = 'them';
  } else if (RegExp(
    r'Virgin|Vidu|Matris|Mulier|Regin|Sanct[æe]\b|S\. \S+æ\b',
  ).hasMatch(title)) {
    saints = 'her';
  } else if (RegExp(r'^(S\.|Commune)').hasMatch(title)) {
    saints = 'him';
  } else {
    return true;
  }
  const words = {
    'him': 'him',
    'himself': 'him',
    'his': 'him',
    'her': 'her',
    'herself': 'her',
    'hers': 'her',
    'them': 'them',
    'their': 'them',
    'themselves': 'them',
  };
  final used = {
    for (final m in RegExp(
      r'\b(him|himself|his|her|herself|hers|them|their|themselves)\b',
    ).allMatches(translation))
      words[m[1]]!,
  };
  // A prayer for one Saint may still speak of others ("their" sins); one
  // for several does not say "him" or "her".
  return used.length != 1 ||
      used.first == saints ||
      (saints != 'them' && used.first == 'them');
}

/// [ocr]'s opening as a [clean] copy of the same text has it, where the
/// scan lost the large initial: a letter ("He just" for "The just") or a
/// short first word ("Me Thy friends" for "To me Thy friends"). Only the
/// first word is touched; [changes] records it.
String _openingFrom(String clean, String ocr, List<String> changes) {
  final c = RegExp(r"[A-Za-z]+").allMatches(clean).take(2).toList();
  final os = RegExp(r"[A-Za-z]+").allMatches(ocr).take(2).toList();
  if (c.length < 2 || os.isEmpty || os[0].start != 0) return ocr;
  final (c0, c1, o0) = (c[0][0]!, c[1][0]!, os[0][0]!);
  var end = os[0].end;
  String? opening;
  if (c0.length == o0.length + 1 &&
      c0.toLowerCase().endsWith(o0.toLowerCase()) &&
      c0.toLowerCase() != o0.toLowerCase()) {
    opening = c0; // "He" → "The"
    // The next word as the copies write it ("o ME Thy" → "To me Thy").
    if (os.length > 1 && os[1][0]!.toLowerCase() == c1.toLowerCase()) {
      opening = '$c0 $c1';
      end = os[1].end;
    }
  } else if (c0.length <= 3 && c1.toLowerCase() == o0.toLowerCase()) {
    opening = '$c0 ${o0.toLowerCase()}'; // "Me" → "To me"
  }
  if (opening == null) return ocr;
  changes.add('${ocr.substring(0, end)} → $opening (clean copy)');
  return opening + ocr.substring(end);
}

/// Fills sections from translations assembled by hand ([texts], see
/// `missal_texts.dart`), keyed by "file [section]": each fills every section
/// whose Latin is that one's and that the translation lacks. The texts take
/// DO's spoken lines in order; DO's conclusions are put in the
/// translation's own words, and its rubrics by [rubrics]. Keys whose
/// section is missing, or whose texts do not fit the Latin, are told in
/// [unused].
void fillAssembled(
  String? sourceName,
  Map<String, List<String>> texts,
  Map<String, ProperFile> latin,
  Map<String, ProperFile> translated,
  Map<String, List<Line>> conclusionsLatin,
  Map<String, List<Line>> conclusions,
  Map<String, String> rubrics,
  FillResult result,
  List<String> unused, {
  bool ownRubrics = false,
}) {
  String spokenOf(Block b) => [
    for (final l in b.lines)
      if (l.kind.isSpoken) l.text,
  ].join('\n');
  // Every Latin section by its spoken lines, built once.
  final bySpoken = <String, List<(String, String)>>{};
  for (final MapEntry(key: id, value: f) in latin.entries) {
    for (final MapEntry(key: name, value: b) in f.sections.entries) {
      (bySpoken[spokenOf(b)] ??= []).add((id, name));
    }
  }
  for (final MapEntry(key: key, value: bodies) in texts.entries) {
    final m = RegExp(r'^(\S+) \[(.+)\]$').firstMatch(key);
    final la = m == null ? null : latin[m[1]]?.sections[m[2]];
    // With its own rubrics, or (fewer lines given) only the spoken ones: the
    // references then stay as the Latin writes them, other rubrics in
    // translation by [rubrics].
    final block = la == null
        ? null
        : _assembledBlock(
                la,
                bodies,
                conclusionsLatin,
                conclusions,
                rubrics,
                ownRubrics: ownRubrics,
              ) ??
              (ownRubrics
                  ? _assembledBlock(
                      la,
                      bodies,
                      conclusionsLatin,
                      conclusions,
                      rubrics,
                    )
                  : null);
    if (block == null) {
      unused.add(key);
      continue;
    }
    // A block of rubrics alone (the Chrism Mass's ceremony) is like any other
    // without words: it fills its own section only.
    final spoken = spokenOf(la!);
    for (final (id, name)
        in spoken.isEmpty ? [(m![1]!, m[2]!)] : bySpoken[spoken]!) {
      if (translated[id]?.sections[name] != null) continue;
      (translated[id] ??= ProperFile(id)).sections[name] = Block(null)
        ..lines.addAll(block.lines)
        ..conclusion = block.conclusion
        ..source = sourceName;
      result.filled.add('$id [$name]');
      result.assembled.add('$id [$name]');
    }
  }
}

/// A block laid out as [la]: its spoken lines in turn from [bodies] (and its
/// rubrics too, if [ownRubrics]), its conclusions in translation; null if
/// they do not fit.
Block? _assembledBlock(
  Block la,
  List<String> bodies,
  Map<String, List<Line>> conclusionsLatin,
  Map<String, List<Line>> conclusions,
  Map<String, String> rubrics, {
  bool ownRubrics = false,
}) {
  final out = Block(null);
  var b = 0, i = 0, lastConclusion = 0;
  while (i < la.lines.length) {
    final l = la.lines[i];
    // A conclusion ("Per Dóminum…" / "Amen."), in the translation's words.
    final c = conclusionsLatin.entries.where((e) {
      final n = e.value.length;
      if (i + n > la.lines.length) return false;
      for (var k = 0; k < n; k++) {
        if (la.lines[i + k].text != e.value[k].text) return false;
      }
      return true;
    }).firstOrNull;
    if (c != null && conclusions[c.key] != null) {
      out.lines.addAll(conclusions[c.key]!);
      lastConclusion = conclusions[c.key]!.length;
      i += c.value.length;
      continue;
    }
    lastConclusion = 0;
    if (l.kind == Kind.rubric && ownRubrics) {
      // The translation gives its own (references as it writes them: "Sl").
      if (b >= bodies.length) return null;
      out.lines.add(Line(l.kind, bodies[b++]));
    } else if (!l.kind.isSpoken) {
      // A reference stays as it is; other rubrics in translation.
      final r = RegExp(r'\d').hasMatch(l.text) ? l.text : rubrics[l.text];
      if (r == null && l.kind == Kind.rubric) return null;
      out.lines.add(Line(l.kind, r ?? l.text));
    } else {
      if (b >= bodies.length) return null;
      out.lines.add(Line(l.kind, bodies[b++]));
    }
    i++;
  }
  if (b != bodies.length) return null;
  return out..conclusion = (la.conclusion ?? 0) > 0 ? lastConclusion : null;
}
