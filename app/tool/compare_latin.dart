/// Compares the Latin texts the app shows with a scan of the typical
/// edition of the Missale Romanum (1962), word by word, to find typing
/// errors in the texts rather than missing texts (`check_latin.dart`).
///
///   pdftotext -enc UTF-8 -layout MISSALE.pdf layout.txt
///   (then the columns rebuilt, one after the other, as `missale.txt`)
///   cd app && dart run tool/compare_latin.dart missale.txt [REPORT.md]
///
/// The scan's OCR garbles accented vowels ("myst6riis", "qu&sumus",
/// "omnfpotens", "Ddmine", "vitee"), so both sides are compared as a
/// skeleton of the consonants it reads reliably: no vowels, and no f, d or
/// s, which it puts for accented vowels. Each text is found by probes of its
/// skeleton and aligned letter by letter with the scan. A word is listed
/// when its consonants differ from the scan's, its neighbours agree (a run
/// of differences is the alignment lost at a page or column break), and the
/// scan's reading is itself a word of the Missal's Latin: OCR noise seldom
/// makes a real word, a typo in the app's text usually differs from one.
library;

import 'dart:io';
import 'dart:math';

import 'package:missale/core/calendar.dart';
import 'package:missale/core/line_store.dart';
import 'package:missale/core/mass.dart';
import 'package:missale/core/ordo.dart';

const _kept = 'bcghklmnpqrtvxz';
final _word = RegExp(r'[\p{L}\p{M}]+', unicode: true);

/// A text's skeleton, with the index in [text] each of its letters comes
/// from.
(String, List<int>) skeleton(String text) {
  final s = StringBuffer(), at = <int>[];
  final lower = text.toLowerCase();
  for (var i = 0; i < lower.length; i++) {
    if (_kept.contains(lower[i])) {
      s.write(lower[i]);
      at.add(i);
    }
  }
  return (s.toString(), at);
}

void main(List<String> args) {
  final scan = File(args[0]).readAsStringSync();
  final (scanSk, scanAt) = skeleton(scan);
  LineStore read(String f) =>
      LineStore(File('assets/data/$f').readAsBytesSync());
  final calendar = MissalCalendar(read('calendar.jsonl'));
  final latin = PropersBook('la', read('propers.la.jsonl'));

  // Every text of every Mass the calendar produces.
  final refs = <ProperRef>{};
  final kinds = <String>{};
  for (var y = 1583; y <= 4099; y++) {
    if (!kinds.add(yearKind(y))) continue;
    for (
      var d = DateTime.utc(y);
      d.year == y;
      d = d.add(const Duration(days: 1))
    ) {
      final first = calendar.day(d);
      for (final mass in [first, ...first.otherMasses]) {
        final p = MassPropers(day: mass, latin: latin, onText: refs.add);
        for (final slot in MassPropers.slots) {
          p.fill(OrdoLine(LineKind.proper, slot));
        }
      }
    }
  }
  // The plain spelling of every word (no accents, i for j, ae for æ).
  String plainWord(String w) => w
      .toLowerCase()
      .replaceAll(RegExp('[áàâ]'), 'a')
      .replaceAll(RegExp('[éèê]'), 'e')
      .replaceAll(RegExp('[íìî]'), 'i')
      .replaceAll(RegExp('[óòô]'), 'o')
      .replaceAll(RegExp('[úùû]'), 'u')
      .replaceAll('ý', 'y')
      .replaceAll(RegExp('[æǽ]'), 'ae')
      .replaceAll('œ', 'oe')
      .replaceAll('́', '')
      .replaceAll('j', 'i');
  final plainKnown = <String>{
    for (final p in ['propers.la.jsonl', 'ordo.la.json'])
      for (final m in _word.allMatches(
        File('assets/data/$p').readAsStringSync(),
      ))
        plainWord(m[0]!),
  };
  final rows = <String>[], notFound = <String>[];
  var texts = 0, located = 0;
  final seen = <String>{};
  for (final r in refs.toList()..sort((a, b) => '$a'.compareTo('$b'))) {
    final b = latin.block(r);
    if (b == null) continue;
    // Not the conclusion: the edition prints "Per Dóminum".
    final body = b.lines.take(b.lines.length - (b.conclusion ?? 0));
    for (final line in body.where((l) => l.kind.isSpoken)) {
      final text = line.text
          .replaceAll(RegExp('⟦[^⟧]*⟧'), '')
          .replaceAll(RegExp('⦅[^⦆]*⦆'), '')
          .replaceAll('j', 'i')
          .replaceAll('J', 'I');
      if (!seen.add(text)) continue;
      final (sk, at) = skeleton(text);
      if (sk.length < 30) continue;
      texts++;
      int? start;
      for (final o in [4, sk.length ~/ 2 - 9, sk.length - 18]) {
        final i = scanSk.indexOf(sk.substring(o, o + 18));
        if (i >= 0) {
          start = i - o;
          break;
        }
      }
      if (start == null) {
        notFound.add(
          '| `$r` | ${text.length > 90 ? '${text.substring(0, 90)}…' : text} |',
        );
        continue;
      }
      located++;
      final from = max(0, start - 10);
      final to = min(scanSk.length, start + sk.length + 10);
      final ops = _align(sk, scanSk.substring(from, to));

      final words = [for (final m in _word.allMatches(text)) (m.start, m.end)];
      int wordOf(int i) =>
          words.indexWhere((w) => w.$1 <= at[i] && at[i] < w.$2);
      // The letters that differ (an extra letter of the scan counts against
      // the text's next letter), and the scan's letters aligned with each
      // word.
      final hit = <int>{};
      final scanOf = <int, List<int>>{};
      var current = -1, lastI = -1;
      for (final (i, j) in ops) {
        if (i != null) {
          current = wordOf(i);
          lastI = i;
          if (j == null || sk[i] != scanSk[from + j]) hit.add(current);
        } else if (lastI >= 0 && lastI + 1 < sk.length) {
          hit.add(wordOf(lastI + 1));
        }
        if (j != null && current >= 0) (scanOf[current] ??= []).add(from + j);
      }
      hit.remove(-1);
      for (final w in hit.toList()..sort()) {
        if (hit.contains(w - 1) && hit.contains(w + 1) ||
            hit.contains(w - 1) && hit.contains(w - 2) ||
            hit.contains(w + 1) && hit.contains(w + 2)) {
          continue;
        }
        final js = scanOf[w];
        if (js == null || js.isEmpty) continue;
        var p = scanAt[js.first], q = scanAt[js.last] + 1;
        while (p > 0 && !RegExp(r'\s').hasMatch(scan[p - 1])) {
          p--;
        }
        while (q < scan.length && !RegExp(r'\s').hasMatch(scan[q])) {
          q++;
        }
        final scanWords = scan.substring(p, q).replaceAll(RegExp(r'\s+'), ' ');
        final word = text.substring(words[w].$1, words[w].$2);
        // A Common's "N.", which the edition prints as a Saint's name.
        String at(int k) => k < 0 || k >= words.length
            ? ''
            : text.substring(words[k].$1, words[k].$2);
        if ([at(w - 1), word, at(w + 1)].contains('N')) continue;
        final own = skeleton(word).$1;
        // The scan's word must be clean (no OCR debris) and a real word,
        // other than the app's.
        final real = [
          for (final t in scanWords.split(' '))
            if (RegExp(r'^[A-Za-z]+[,.;:!?]?$').hasMatch(t) &&
                skeleton(t).$1 != own &&
                _distance(
                      plainWord(word),
                      plainWord(t.replaceAll(RegExp(r'[,.;:!?]'), '')),
                    ) <=
                    2 &&
                plainKnown.contains(
                  plainWord(t.replaceAll(RegExp(r'[,.;:!?]'), '')),
                ))
              t,
        ];
        if (real.isEmpty) continue;
        final ctx = text.substring(
          max(0, words[w].$1 - 35),
          min(text.length, words[w].$2 + 35),
        );
        rows.add('| `$r` | **$word** | $scanWords | …$ctx… |');
      }
    }
  }
  final out = StringBuffer()
    ..writeln('# The app\'s Latin against the typical edition (1962)')
    ..writeln()
    ..writeln(
      '$located of $texts texts found in the scan; ${rows.length} words '
      'whose consonants differ from a real word the scan reads there '
      '(generated by `app/tool/compare_latin.dart`).',
    )
    ..writeln()
    ..writeln('| Text | App | Edition (scan) | Context |')
    ..writeln('|---|---|---|---|');
  rows.forEach(out.writeln);
  out
    ..writeln()
    ..writeln('## Not found in the scan (${notFound.length})')
    ..writeln()
    ..writeln('| Text | Begins |')
    ..writeln('|---|---|');
  notFound.forEach(out.writeln);
  if (args.length > 1) File(args[1]).writeAsStringSync(out.toString());
  stdout.writeln(
    '$located of $texts texts found; ${rows.length} words differ.',
  );
}

/// A Levenshtein alignment of [a] with [b], [a] free to start and end
/// anywhere in [b]: pairs of (index in a or null, index in b or null).
List<(int?, int?)> _align(String a, String b) {
  final n = a.length, m = b.length;
  final d = List.generate(n + 1, (_) => List.filled(m + 1, 0));
  for (var i = 1; i <= n; i++) {
    d[i][0] = i;
    for (var j = 1; j <= m; j++) {
      d[i][j] = min(
        min(d[i - 1][j] + 1, d[i][j - 1] + 1),
        d[i - 1][j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1),
      );
    }
  }
  var j = 0;
  for (var k = 1; k <= m; k++) {
    if (d[n][k] < d[n][j]) j = k;
  }
  final ops = <(int?, int?)>[];
  var i = n;
  while (i > 0) {
    if (j > 0 && d[i][j] == d[i - 1][j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1)) {
      ops.add((i - 1, j - 1));
      i--;
      j--;
    } else if (d[i][j] == d[i - 1][j] + 1) {
      ops.add((i - 1, null));
      i--;
    } else if (j > 0) {
      ops.add((null, j - 1));
      j--;
    } else {
      ops.add((i - 1, null));
      i--;
    }
  }
  return ops.reversed.toList();
}

/// Levenshtein distance of two words.
int _distance(String a, String b) {
  var prev = List.generate(b.length + 1, (j) => j);
  for (var i = 1; i <= a.length; i++) {
    final cur = [i, ...List.filled(b.length, 0)];
    for (var j = 1; j <= b.length; j++) {
      cur[j] = min(
        min(prev[j] + 1, cur[j - 1] + 1),
        prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1),
      );
    }
    prev = cur;
  }
  return prev[b.length];
}
