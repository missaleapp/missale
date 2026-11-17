/// For each text a translation still lacks, the two OCR readings of the
/// scanned missal side by side, to assemble the translation by hand
/// (into `lib/missal_texts.dart`): DO's Latin; the passage of the second
/// OCR, found by DO's Latin words, line by line as it reads the page; and
/// the entry of our scan whose Latin is most like DO's.
///
/// Usage:
///   dart run bin/missal_readings.dart ../app/assets/data ../docs/translation-gaps/en.csv \
///       ../.cache/missals/lasance1945.txt ../data/sources/lasance > readings.txt
library;

import 'dart:io';

import 'package:missale_tools/line_store.dart';

import 'package:missale_tools/missal_fill.dart';

void main(List<String> args) {
  final la = readPropers('${args[0]}/propers.la.jsonl');
  final rows = File(args[1]).readAsLinesSync().skip(1);
  final scan = parseMissal(File(args[2]).readAsStringSync(), ocr: true);
  final pages =
      (Directory(args[3]).listSync().whereType<File>().toList()
            ..sort((a, b) => a.path.compareTo(b.path)))
          .map((f) => (f.uri.pathSegments.last, f.readAsLinesSync()))
          .toList();
  final seen = <String>{};
  for (final r in rows) {
    final c = _csv(r);
    final (id, name) = (c[1], c[2]);
    final block = la[id]?['sections']?[name];
    if (block == null) continue;
    // Without DO's full conclusion, which every prayer shares.
    final all = block['lines'] as List;
    final n = (block['conclusion'] as int?) ?? 0;
    final latin = [
      for (final l in all.take(all.length - n))
        if (l['k'] != 'rubric' && l['k'] != 'include') l['t'] as String,
    ].join(' ');
    if (!seen.add(latin)) {
      print('== $id [$name]: same Latin as above\n');
      continue;
    }
    print('== $id [$name]\nLA: $latin');
    // The second OCR: the window of lines with most of DO's rarer words.
    final rare = {
      for (final w in _words(latin))
        if (w.length >= 5) w,
    };
    var best = (0, '', 0, 0);
    for (final (file, lines) in pages) {
      final hits = [
        for (final l in lines) _words(l).where(rare.contains).toSet(),
      ];
      for (var i = 0; i < lines.length; i++) {
        final s = <String>{};
        for (var j = i; j < lines.length && j < i + 22; j++) {
          s.addAll(hits[j]);
          if (s.length > best.$1) best = (s.length, file, i, j);
        }
      }
    }
    if (rare.isNotEmpty && best.$1 >= rare.length * 0.4) {
      final lines = pages.firstWhere((p) => p.$1 == best.$2).$2;
      final from = (best.$3 - 4).clamp(0, lines.length);
      final to = (best.$4 + 4).clamp(0, lines.length - 1);
      print('2nd OCR (${best.$2}, ${best.$1}/${rare.length} words):');
      for (var i = from; i <= to; i++) {
        print('  | ${lines[i]}');
      }
    } else {
      print('2nd OCR: not found');
    }
    // Our scan: the entry sharing most 10-letter pieces of DO's Latin.
    final letters = missalLetters(latin);
    final pieces = {
      for (var i = 0; i + 10 <= letters.length; i += 5)
        letters.substring(i, i + 10),
    };
    // The two best: a Common's prayer is printed under several names.
    final ranked = [
      for (final e in scan) (pieces.where(e.letters.contains).length, e),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    final shown = <String>{};
    for (final (score, entry) in ranked.take(4)) {
      if (score < pieces.length * 0.3 || !shown.add(entry.translation)) {
        continue;
      }
      if (shown.length > 2) break;
      print('our scan (${entry.heading}, $score/${pieces.length}):');
      print('  LA ${entry.latin}');
      print('  EN ${entry.translation}');
    }
    if (shown.isEmpty) print('our scan: not found');
    print('');
  }
}

List<String> _words(String s) {
  const plain = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ý': 'y',
    'æ': 'ae',
    'ǽ': 'ae',
    'œ': 'oe',
    'ë': 'e',
  };
  final t = s.toLowerCase().split('').map((c) => plain[c] ?? c).join();
  return RegExp('[a-z]+').allMatches(t).map((m) => m[0]!).toList();
}

List<String> _csv(String line) {
  final out = <String>[];
  final b = StringBuffer();
  var quoted = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (ch == '"') {
      if (quoted && i + 1 < line.length && line[i + 1] == '"') {
        b.write('"');
        i++;
      } else {
        quoted = !quoted;
      }
    } else if (ch == ',' && !quoted) {
      out.add(b.toString());
      b.clear();
    } else {
      b.write(ch);
    }
  }
  out.add(b.toString());
  return out;
}
