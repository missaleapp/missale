/// Allioli's German Bible from the Vulgate (1914 edition, public domain) as
/// USFM, one file per book, for the Bible fill (`lib/bible.dart`).
///
/// The source is `allioli.tsv` of github.com/AlexBocken/allioli (public
/// domain): a line per verse, `book, abbreviation, number, chapter, verse,
/// Latin, German`, with the footnotes on lines of their own (an empty Latin
/// column, then the note's number and text) and chapter introductions as
/// verse 0. Kept: the German of each verse, without its footnote marks
/// (`Anfange¹`) and cross-references (`[Ps 32,6]`). Its numbering is the
/// Vulgate's, as the Missal's references. The Latin column is written to
/// `OUT_DIR/latin/` as well, to check the numbering against DO's Latin.
///
/// Not in this digital text: Romans, Hebrews, 1–2 Kings (3–4 Reg), Ezra
/// (1 Esdr) and Esther 11–16.
///
/// Usage:
///   dart run bin/allioli_to_usfm.dart ALLIOLI_TSV OUT_DIR
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// USFM book ids by Allioli's abbreviations.
const _books = {
  'Gen': 'GEN', 'Ex': 'EXO', 'Lev': 'LEV', 'Num': 'NUM', 'Dtn': 'DEU', //
  'Jos': 'JOS', 'Ri': 'JDG', 'Rut': 'RUT', '1Sam': '1SA', '2Sam': '2SA',
  '1Kön': '1KI', '2Kön': '2KI', '1Chr': '1CH', '2Chr': '2CH', 'Esra': 'EZR',
  'Neh': 'NEH', 'Tob': 'TOB', 'Jdt': 'JDT', 'Est': 'EST', '1Makk': '1MA',
  '2Makk': '2MA', 'Ijob': 'JOB', 'Ps': 'PSA', 'Spr': 'PRO', 'Koh': 'ECC',
  'Hld': 'SNG', 'Weish': 'WIS', 'Sir': 'SIR', 'Jes': 'ISA', 'Jer': 'JER',
  'Klgl': 'LAM', 'Bar': 'BAR', 'Ez': 'EZK', 'Dan': 'DAN', 'Hos': 'HOS',
  'Joel': 'JOL', 'Am': 'AMO', 'Obd': 'OBA', 'Jona': 'JON', 'Mi': 'MIC',
  'Nah': 'NAM', 'Hab': 'HAB', 'Zef': 'ZEP', 'Hag': 'HAG', 'Sach': 'ZEC',
  'Mal': 'MAL', 'Mt': 'MAT', 'Mk': 'MRK', 'Lk': 'LUK', 'Joh': 'JHN',
  'Apg': 'ACT', 'Röm': 'ROM', '1Kor': '1CO', '2Kor': '2CO', 'Gal': 'GAL',
  'Eph': 'EPH', 'Phil': 'PHP', 'Kol': 'COL', '1Thess': '1TH', '2Thess': '2TH',
  '1Tim': '1TI', '2Tim': '2TI', 'Tit': 'TIT', 'Phlm': 'PHM', 'Hebr': 'HEB',
  'Jak': 'JAS', '1Petr': '1PE', '2Petr': '2PE', '1Joh': '1JN', '2Joh': '2JN',
  '3Joh': '3JN', 'Jud': 'JUD', 'Offb': 'REV',
};

/// A verse's German without footnote marks and cross-references.
String allioliVerse(String s) => s
    .replaceAll(RegExp(r'\[[^\]]*\]'), '')
    .replaceAll(RegExp('[⁰¹²³⁴⁵⁶⁷⁸⁹]+'), '')
    // and some as plain digits after a word ("Land3").
    .replaceAll(RegExp(r'(?<=\p{L})\d+', unicode: true), '')
    // Two abbreviations in the verses.
    .replaceAll('der heil. ', 'der heilige ')
    .replaceAll('dem heil. ', 'dem heiligen ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAllMapped(RegExp(r'\s+([,.;:!?)])'), (m) => m[1]!)
    // A footnote mark between two stops ("Sünder.¹.").
    .replaceAll(RegExp(r'(?<!\.)\.\.(?!\.)'), '.')
    .trim();

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('usage: allioli_to_usfm.dart ALLIOLI_TSV OUT_DIR');
    exit(64);
  }
  final [tsv, out] = args;
  // Book id → chapter → verse → (Latin, German).
  final books = <String, Map<int, Map<int, (String, String)>>>{};
  final unknown = <String>{};
  for (final line in File(tsv).readAsLinesSync()) {
    final f = line.split('\t');
    if (f.length != 7) continue; // a footnote
    final verse = int.tryParse(f[4]);
    if (verse == null || verse == 0) continue; // an introduction
    final id = _books[f[1]];
    if (id == null) {
      unknown.add(f[1]);
      continue;
    }
    final chapter = int.parse(f[3]);
    ((books[id] ??= {})[chapter] ??= {})[verse] = (
      f[5].trim(),
      allioliVerse(f[6]),
    );
  }
  if (unknown.isNotEmpty) stderr.writeln('unknown books: $unknown');
  for (final dir in [out, p.join(out, 'latin')]) {
    Directory(dir).createSync(recursive: true);
  }
  for (final MapEntry(key: id, value: chapters) in books.entries) {
    final german = StringBuffer('\\id $id\n');
    final latin = StringBuffer('\\id $id\n');
    for (final c in chapters.keys.toList()..sort()) {
      german.writeln('\\c $c');
      latin.writeln('\\c $c');
      final verses = chapters[c]!;
      for (final v in verses.keys.toList()..sort()) {
        german.writeln('\\v $v ${verses[v]!.$2}');
        latin.writeln('\\v $v ${verses[v]!.$1}');
      }
    }
    File(p.join(out, '$id.usfm')).writeAsStringSync(german.toString());
    File(p.join(out, 'latin', '$id.usfm')).writeAsStringSync(latin.toString());
  }
  stdout.writeln('${books.length} books → $out');
}
