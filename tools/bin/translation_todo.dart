/// What a translation still lacks in the given files, ready to translate:
/// each missing section with its Latin lines, and what can be taken
/// already (DO's or this missal's own text of the same Latin elsewhere).
///
///   cd tools && dart run bin/translation_todo.dart LANG OUT FILE...
///
/// FILE is a Propers file id (`Commune/Pax`, `Sancti/11-14`). Writes
/// `OUT/LANG.todo.txt`: per section, `### file [section]`, then each Latin
/// line with its kind (`R` rubric, `V` versicle, `A` antiphon, `T` other spoken) and, under a
/// spoken line, DO's commonest rendering of it elsewhere (`DO>`); and
/// `OUT/LANG.found.json`: whole sections found elsewhere, in the
/// translation files' format (`{"do": [...]}` for DO's own text). The
/// spoken-only languages (es, de) get their spoken lines only. Entries are
/// added to `data/translations/LANG.json` with `add_translations.dart`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:missale_tools/languages.dart';
import 'package:missale_tools/line_store.dart';
import 'package:missale_tools/missal_fill.dart' show missalLetters;

/// Languages whose translation files give only the spoken lines.
const _spokenOnly = {'es', 'de'};

void main(List<String> args) {
  if (args.length < 3) {
    stderr.writeln('usage: translation_todo.dart LANG OUT FILE...');
    exit(64);
  }
  final [lang, outDir, ...files] = args;
  final spokenOnly = _spokenOnly.contains(lang);
  final own = {for (final l in doLanguages) l.ownTranslation};
  final la = readPropers('../app/assets/data/propers.la.jsonl');
  final t = readPropers('../app/assets/data/propers.$lang.jsonl');

  // The lines a translation gives: rubrics and every spoken line (the
  // antiphons and psalm verses too), not includes, headings or marks.
  bool used(Map l) => const {
    'rubric',
    'priest',
    'server',
    'deacon',
    'all',
    'versicle',
    'response',
    'text',
    'antiphon',
    'psalm',
    'consecration',
  }.contains(l['k']);
  List<Map> body(Map b) {
    final ls = (b['lines'] as List).cast<Map>();
    final c = b['conclusion'] as int? ?? 0;
    return ls.take(ls.length - c).where(used).toList();
  }

  // A block's shape: its lines' letters (rubrics alike, alleluias aside).
  String lineKey(Map l) {
    if (l['k'] == 'rubric') return 'R';
    final s = l['t'] as String;
    if (s.startsWith('Léctio') || s.startsWith('Sequéntia')) return 'T';
    return missalLetters(
      s.replaceAll('⦅', '').replaceAll('⦆', ''),
    ).replaceAll('alleluia', '');
  }

  int alleluias(Map b, bool marked) => 'allel'
      .allMatches(
        body(b)
            .map((l) {
              final s = l['t'] as String;
              return (marked ? s : s.replaceAll(RegExp('⦅[^⦆]*⦆'), ''))
                  .toLowerCase();
            })
            .join(' '),
      )
      .length;

  // Every translated block by its Latin's shape, and DO's renderings of
  // each Latin line.
  final byShape = <String, List<(String, Map, Map)>>{};
  final renderings = <String, Map<String, int>>{};
  for (final MapEntry(key: id, value: f) in la.entries) {
    if (files.contains(id)) continue;
    final ts = (t[id]?['sections'] as Map?) ?? {};
    for (final MapEntry(key: s, value: lb)
        in ((f as Map)['sections'] as Map).entries) {
      final tb = ts[s] as Map?;
      if (tb == null) continue;
      final a = body(lb as Map), b = body(tb);
      if (a.length != b.length) continue;
      // A block of rubrics alone has no shape to match by (any rubric is
      // "R"): only blocks with words of their own.
      final hasWords = a.any((l) => l['k'] != 'rubric');
      if (hasWords && (tb['source'] == null || own.contains(tb['source']))) {
        (byShape[a.map(lineKey).join('|')] ??= []).add(('$id [$s]', lb, tb));
      }
      if (tb['source'] != null) continue;
      for (var i = 0; i < a.length; i++) {
        if (a[i]['k'] != b[i]['k'] || a[i]['k'] == 'rubric') continue;
        final k = missalLetters(a[i]['t'] as String);
        if (k.length >= 6) {
          (renderings[k] ??= {}).update(
            b[i]['t'] as String,
            (n) => n + 1,
            ifAbsent: () => 1,
          );
        }
      }
    }
  }
  String? commonest(Map<String, int>? m) => m == null
      ? null
      : (m.entries.toList()..sort((x, y) => y.value.compareTo(x.value)))
            .first
            .key;

  final found = <String, Object>{};
  final todo = StringBuffer();
  for (final id in files) {
    final ts = (t[id]?['sections'] as Map?) ?? {};
    for (final MapEntry(key: s, value: b)
        in (la[id]!['sections'] as Map).entries) {
      if (ts[s] != null) continue;
      final key = '$id [$s]';
      final hits =
          (byShape[body(b as Map).map(lineKey).join('|')] ?? [])
              .where(
                (h) =>
                    alleluias(h.$2, false) == alleluias(b, false) ||
                    alleluias(h.$2, true) == alleluias(b, true),
              )
              .toList()
            ..sort(
              (x, y) => (x.$3['source'] == null ? 0 : 1).compareTo(
                y.$3['source'] == null ? 0 : 1,
              ),
            );
      if (hits.isNotEmpty) {
        final tb = hits.first.$3;
        final lines = [for (final l in body(tb)) l['t'] as String];
        // A spoken-only language takes the text as its own entry (a
        // composition there cannot place a rubric).
        found[key] = spokenOnly
            ? [
                for (final l in body(tb))
                  if (l['k'] != 'rubric') l['t'] as String,
              ]
            : (tb['source'] == null ? {'do': lines} : lines);
        continue;
      }
      todo.writeln('### $key');
      for (final l in body(b)) {
        final lt = l['t'] as String;
        final kind = switch (l['k']) {
          'rubric' => 'R',
          'versicle' => 'V',
          'antiphon' => 'A',
          _ => 'T',
        };
        todo.writeln('$kind  $lt');
        if (l['k'] != 'rubric') {
          final r = commonest(renderings[missalLetters(lt)]);
          if (r != null) todo.writeln('   DO> $r');
        }
      }
    }
  }
  Directory(outDir).createSync(recursive: true);
  File(
    '$outDir/$lang.found.json',
  ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(found));
  File('$outDir/$lang.todo.txt').writeAsStringSync(todo.toString());
  final n = '### '.allMatches(todo.toString()).length;
  print('$lang: ${found.length} found, $n to write');
}
