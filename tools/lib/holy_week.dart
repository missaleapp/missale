/// The ceremonies of Holy Week, this missal's German: DO has them in Latin
/// and English only. `tools/data/translations/de_holy_week.json` gives the
/// German of each distinct Latin line; this lays it out as the Latin's block,
/// and takes the long readings from the German Bible by their reference.
library;

import 'bible.dart';
import 'german_missal_fill.dart' show capitalsAs;
import 'model.dart';
import 'propers_import.dart' show ProperFile;

/// The sections it covers, as DO's Latin files have them for the 1955 rites.
const holyWeekSections = [
  'Tempora/Quad6-0r [Prelude]',
  'Tempora/Quad6-0r [Munda Cor Passionis]',
  'Tempora/Quad6-2 [Evangelium]',
  'Tempora/Quad6-3 [Evangelium]',
  'Tempora/Quad6-4rm2 [Maundi]',
  'Tempora/Quad6-4rm2 [Post Missam]',
  'Tempora/Quad6-5r [Prelude]',
  'Tempora/Quad6-6r [Prelude]',
];

String _plain(String t) => t
    .toLowerCase()
    .replaceAll(RegExp('[áä]'), 'a')
    .replaceAll(RegExp('[éë]'), 'e')
    .replaceAll(RegExp('[íï]'), 'i')
    .replaceAll(RegExp('[óö]'), 'o')
    .replaceAll(RegExp('[úü]'), 'u')
    .replaceAll('ý', 'y')
    .replaceAll(RegExp('[ǽæœ]'), 'e')
    .replaceAll('ae', 'e')
    .replaceAll('oe', 'e')
    .replaceAll('j', 'i');

List<String> _words(String t) => RegExp(
  r'\p{L}{3,}',
  unicode: true,
).allMatches(_plain(t)).map((m) => m[0]!).toList();

/// The Bible's German of a whole reading the Missal prints on one line: the
/// verses from the one its first words are in to the one its last words are
/// in, among the chapters [cited]; null if they cannot be found.
String? readingFromBible(String latin, Passage cited, Bible bible) {
  final vulgate = bible.latin;
  if (vulgate == null) return null;
  final words = _words(latin);
  if (words.length < 12) return null;
  final verses = <(int, int, Set<String>)>[];
  final chapters = {
    for (final r in cited.ranges)
      for (var c = r.$1.$1; c <= r.$2.$1; c++) c,
  }.toList()..sort();
  for (final c in chapters) {
    final ch = vulgate.chapter(cited.book, c);
    if (ch == null) return null;
    final numbers = ch.keys.toList()..sort();
    for (final v in numbers) {
      verses.add((c, v, _words(ch[v]!).toSet()));
    }
  }
  int best(Iterable<String> window, {int from = 0}) {
    final w = window.toSet();
    var at = -1, score = 0;
    for (var i = from; i < verses.length; i++) {
      final s = verses[i].$3.intersection(w).length;
      if (s > score) {
        score = s;
        at = i;
      }
    }
    return at;
  }

  final first = best(words.take(6));
  if (first < 0) return null;
  final last = best(words.skip(words.length - 6), from: first);
  if (last < 0) return null;
  final german = <String>[];
  for (var i = first; i <= last; i++) {
    final (c, v, _) = verses[i];
    final t = bible.chapter(cited.book, c)?[v];
    if (t == null) return null;
    german.add(t.trim());
  }
  final text = german.join(' ');
  if (RegExp('^In ill[oi]', caseSensitive: false).hasMatch(latin)) {
    final opening =
        RegExp('In illo', caseSensitive: false).hasMatch(latin.substring(0, 12))
        ? 'In jener Zeit: '
        : 'In jenen Tagen: ';
    return '$opening$text';
  }
  return text;
}

/// The Bible's German of a line that is one to three whole verses of [book]
/// in [chapters] (a psalm verse, an antiphon from a psalm): the verses whose
/// Vulgate words and the line's are nearly the same (0.85 of each in the
/// other); the half-verse mark `*` put at the German's break nearest to the
/// Latin's, God's pronouns capitalized as in [own] (this missal's German of
/// the line). Null when no run of verses is the line.
String? versesFromBible(
  String latin,
  String book,
  Iterable<int> chapters,
  Bible bible, {
  String own = '',
}) {
  final vulgate = bible.latin;
  if (vulgate == null ||
      latin.contains(RegExp('allel', caseSensitive: false))) {
    return null;
  }
  final label = RegExp(
    r'^(⟦\d+:\d+⟧|Ant\.|[VR]\.|℣\.?|℟\.?)\s*',
  ).firstMatch(latin);
  final body = latin.substring(label?.end ?? 0);
  final words = _words(body.replaceAll(RegExp('⟦[^⟧]*⟧'), ' ')).toSet();
  if (words.length < 4) return null;
  final verses = <(int, int, Set<String>)>[
    for (final c in chapters)
      for (final v
          in (vulgate.chapter(book, c)?.keys.toList() ?? <int>[])..sort())
        (c, v, _words(vulgate.chapter(book, c)![v]!).toSet()),
  ];
  (int, int)? best;
  var bestScore = 0.0;
  for (var i = 0; i < verses.length; i++) {
    final run = <String>{};
    for (var n = 0; n < 3 && i + n < verses.length; n++) {
      if (verses[i + n].$1 != verses[i].$1) break;
      run.addAll(verses[i + n].$3);
      final common = run.intersection(words).length;
      final a = common / words.length, b = common / run.length;
      if (a >= 0.85 && b >= 0.85 && a + b > bestScore) {
        bestScore = a + b;
        best = (i, i + n);
      }
    }
  }
  if (best == null) return null;
  final german = [
    for (var i = best.$1; i <= best.$2; i++)
      bible.chapter(book, verses[i].$1)?[verses[i].$2]?.trim(),
  ];
  if (german.contains(null)) return null;
  var text = german.join(' ');
  // Allioli's "Alleluja!" heading or closing a psalm (150:1, 147:20), when
  // the Missal's line has none.
  text = text
      .replaceAll(RegExp(r'^Alleluja[!.]\s*|\s*Alleluja[!.]$'), '')
      .trim();
  final star = body.indexOf(' * ');
  if (star > 0 && text.isNotEmpty) {
    // Where the half verse falls: in this missal's German of the line when
    // it marks it (the same language: words count alike), else the Latin's.
    int count(String t) =>
        RegExp(r'\p{L}+', unicode: true).allMatches(t).length;
    final ownStar = own.indexOf(' * ');
    final at = ownStar > 0
        ? count(own.substring(0, ownStar)) / count(own)
        : count(body.substring(0, star)) / count(body);
    final total = count(text);
    double d(int i) => (count(text.substring(0, i)) / total - at).abs();
    // At the German's break nearest to it: a semicolon or colon before a
    // comma, a comma before a word break, a word break before "und"
    // ("…Gaumen * und in den Staub") before any other.
    final breaks = <(int, double)>[
      for (final m in RegExp(r'([;:!?.]|(,))(?= )').allMatches(text))
        (m.end, m[2] != null ? 0.08 : 0.0),
      for (final m in RegExp(
        r' (?:(?=(und|aber|denn|doch)\b)|)',
      ).allMatches(text))
        (m.start, m[1] != null ? 0.05 : 0.25),
    ];
    int? i;
    var best = double.infinity;
    for (final (at, penalty) in breaks) {
      final score = d(at) + penalty;
      if (score < best) {
        best = score;
        i = at;
      }
    }
    if (i != null) {
      text =
          '${text.substring(0, i).trimRight()} * ${text.substring(i).trimLeft()}';
    }
  }
  if (own.isNotEmpty) text = capitalsAs(own, text);
  // The line's verse number, or the antiphon's label as this missal's
  // German writes it.
  final ownLabel = RegExp(r'^(Ant\.|[VR]\.|℣\.?|℟\.?)\s*').firstMatch(own);
  final prefix = label == null
      ? ''
      : label[1]!.startsWith('⟦')
      ? '${label[1]} '
      : ownLabel?[0] ?? label[0]!;
  return '$prefix$text';
}

/// A Latin line as a key: its words only, without inline rubrics or
/// alternatives in parentheses, accents and spelling variants evened out.
String latinKey(String t) => _plain(
  t.replaceAll(RegExp(r'⟦[^⟧]*⟧|\([^)]*\)'), ' '),
).replaceAll(RegExp(r'[^\p{L}]+', unicode: true), ' ').trim();

/// The German Ordinary's spoken lines by their Latin's [latinKey]
/// (`ordo.la.json` and `ordo.de.json`, paired block by block, line by line):
/// a prayer of the Mass inside a ceremony (the Vigil's Mass, the Confiteor,
/// Dominus vobiscum) takes the Ordinary's own German.
Map<String, String> ordinaryGerman(
  Map<String, dynamic> la,
  Map<String, dynamic> de,
) {
  final out = <String, String>{};
  // Keys taken from a Latin line with an inline rubric, whose German may carry
  // it as text ("Orémus. ⟦et ascendens ad Altare⟧": "Lasset uns beten, (und
  // zum Altare emporsteigend…)"): a plain occurrence of the line replaces it.
  final withRubric = <String>{};
  final ls = la['sections'] as List, ds = de['sections'] as List;
  if (ls.length != ds.length) return out;
  for (var i = 0; i < ls.length; i++) {
    final lb = ls[i]['blocks'] as List, db = ds[i]['blocks'] as List;
    for (var j = 0; j < lb.length && j < db.length; j++) {
      // Their spoken lines in order (a translation may lack a rubric).
      List spoken(List lines) => [
        for (final l in lines)
          if (!const {
            'rubric',
            'heading',
            'separator',
            'include',
            'proper',
          }.contains(l['k']))
            l,
      ];
      final ll = spoken(lb[j]['lines'] as List),
          dl = spoken(db[j]['lines'] as List);
      if (ll.length != dl.length) continue;
      for (var k = 0; k < ll.length; k++) {
        final key = latinKey(ll[k]['t'] as String);
        if (key.isEmpty) continue;
        final rubric = (ll[k]['t'] as String).contains('⟦');
        if (!out.containsKey(key) || withRubric.contains(key) && !rubric) {
          out[key] = dl[k]['t'] as String;
          if (rubric) {
            withRubric.add(key);
          } else {
            withRubric.remove(key);
          }
        }
      }
    }
  }
  return out;
}

/// Each section of [holyWeekSections] as the block's lines for the own
/// translations, the Latin lines that have no German (to report), and the
/// German lines taken whole from the Bible or the Ordinary (trusted: the
/// review leaves them out).
({Map<String, List<String>> texts, Set<String> missing, Set<String> trusted})
holyWeekTexts(
  Map<String, String> table,
  Map<String, ProperFile> latin,
  Map<String, List<Line>> conclusionsLatin,
  Bible? bible, {
  Map<String, String> ordinary = const {},
}) {
  final texts = <String, List<String>>{};
  final missing = <String>{};
  final trusted = <String>{};
  for (final key in holyWeekSections) {
    final m = RegExp(r'^(\S+) \[(.+)\]$').firstMatch(key)!;
    final block = latin[m[1]]?.sections[m[2]];
    if (block == null) continue;
    final out = <String>[];
    Passage? cited;
    var i = 0;
    while (i < block.lines.length) {
      final l = block.lines[i];
      final c = conclusionsLatin.values.where((e) {
        if (i + e.length > block.lines.length) return false;
        for (var k = 0; k < e.length; k++) {
          if (block.lines[i + k].text != e[k].text) return false;
        }
        return true;
      }).firstOrNull;
      if (c != null) {
        i += c.length;
        continue;
      }
      i++;
      if (l.kind == Kind.rubric || l.kind == Kind.heading) {
        cited = parseReference(l.text) ?? cited;
        // "Psalmus 147", "Ps. 116": a whole psalm.
        final psalm = RegExp(
          r'^Ps(?:almus|\.)?\s*(\d+)\.?$',
        ).firstMatch(l.text.trim());
        if (psalm != null) {
          final c = int.parse(psalm[1]!);
          cited = Passage('PSA', [((c, 1), (c, 999))]);
        }
      }
      if (l.kind != Kind.rubric && !l.kind.isSpoken) continue;
      // The Ordinary's line without the inline rubrics the ceremony's Latin
      // has not (the Vigil's Supra quæ: "⟦Extensis manibus prosequitur:⟧").
      // The line the Ordinary has with an "Amen" this one has not (the
      // Passion's Munda cor: "Per Christum, Dóminum nostrum."): its German
      // without the Amen.
      final key = latinKey(l.text);
      final inOrdinary =
          ordinary[key] ??
          ordinary['$key amen']?.replaceFirst(RegExp(r'\s*Amen\.?$'), '');
      final fromOrdinary = !l.kind.isSpoken
          ? null
          : l.text.contains('⟦')
          ? inOrdinary
          : inOrdinary?.replaceAll(RegExp(r'\s*⟦[^⟧]*⟧'), '').trim();
      // A psalm verse carries its number, "⟦21:2⟧".
      final number = RegExp(r'^⟦(\d+):\d+⟧').firstMatch(l.text);
      final fromVerses =
          fromOrdinary != null || bible == null || !l.kind.isSpoken
          ? null
          : number != null
          ? versesFromBible(
              l.text,
              'PSA',
              [int.parse(number[1]!)],
              bible,
              own: table[l.text] ?? '',
            )
          : cited == null
          ? null
          : versesFromBible(
              l.text,
              cited.book,
              {
                for (final r in cited.ranges)
                  for (var c = r.$1.$1; c <= r.$2.$1; c++) c,
              },
              bible,
              own: table[l.text] ?? '',
            );
      final fromBible =
          fromOrdinary != null ||
              fromVerses != null ||
              table.containsKey(l.text)
          ? fromVerses
          : cited == null || bible == null || l.text.length < 160
          ? null
          : readingFromBible(l.text, cited, bible);
      final german = fromOrdinary ?? fromBible ?? table[l.text];
      if (german == null) missing.add(l.text);
      if (fromOrdinary != null || fromBible != null) trusted.add(german!);
      out.add(german ?? l.text);
    }
    texts[key] = out;
  }
  return (texts: texts, missing: missing, trusted: trusted);
}
