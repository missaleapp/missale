/// Checks this missal's own Spanish translations against Spanish hand
/// missals: the Eucologio romano (Barcelona, c. 1877), El misal de los fieles
/// (P. Alfonso M. Gubianas, O. S. B., 1917), Misa Tridentina (Patrimonium,
/// 2014: an EPUB with Germán Prado's Spanish of Lefebvre's missal, 1946), and
/// Pérez de Urbel's Misal diario (1963), archive.org's OCR of two daily missals, Lefebvre's Misal diario y vesperal
/// (1962) and P. Ribera's Misal diario (1957). All but the first two are
/// reference only: nothing of them is copied. Each prints the
/// Latin and the Spanish under Spanish headings. A text of ours is confirmed when at least [confirmedAt] of its
/// content words are in what the books print for the same Latin; a control
/// against unrelated texts of the same kind shows what chance scores.
///
///     dart run bin/check_spanish_missals.dart OUT.md OUT.json [EPUB_DIR]
///
/// EPUB_DIR: the EPUB unzipped (its `text/*.html`).
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:missale_tools/german_missal.dart';
import 'package:missale_tools/line_store.dart';
import 'package:missale_tools/missal_fill.dart' show missalLetters;

final spanishHeadings = <Part, RegExp>{
  Part.introit: RegExp(r'^(INTROITO|Introito)\b[.:]?', caseSensitive: false),
  Part.collect: RegExp(r'^(ORACI[OÓ]N|Oraci[oó]n|COLECTA|Colecta)\b[.:]?'),
  Part.lesson: RegExp(r'^(EP[IÍ]STOLA|Ep[ií]stola|LECCI[OÓ]N|Lecci[oó]n)\b'),
  Part.gradual: RegExp(r'^(GRADUAL|Gradual)\b[.:]?'),
  Part.tract: RegExp(r'^(TRACTO|Tracto)\b[.:]?'),
  Part.sequence: RegExp(r'^(SECUENCIA|Secuencia)\b[.:]?'),
  Part.gospel: RegExp(r'^(EVANGELIO|Evangelio)\b'),
  Part.offertory: RegExp(r'^(OFERTORIO|Ofertorio)\b[.:]?'),
  Part.secret: RegExp(r'^(SECRETA|Secreta)\b[.:]?'),
  Part.communion: RegExp(r'^(COMUNI[OÓ]N|Comuni[oó]n)\b[.:]?'),
  Part.postcommunion: RegExp(r'^(POS?T?COMUNI[OÓ]N|Pos?t?comuni[oó]n)\b[.:]?'),
};

double cover(String a, String b) {
  var n = 0, f = 0;
  for (var i = 0; i + 10 <= a.length; i += 5, n++) {
    if (b.contains(a.substring(i, i + 10))) f++;
  }
  return n == 0 ? 0 : f / n;
}

Part? partOf(String s) => switch (s) {
  'Introitus' => Part.introit,
  'Offertorium' => Part.offertory,
  'Communio' => Part.communion,
  'Tractus' => Part.tract,
  _ when s.contains('Secreta') => Part.secret,
  _ when s.contains('Postcommunio') => Part.postcommunion,
  _ when s.contains('Oratio') => Part.collect,
  _ when s.startsWith('Graduale') => Part.gradual,
  _ => null,
};

const confirmedAt = 0.6;

/// Said in almost every prayer: no evidence of which prayer it is.
const _stock = {
  'señor',
  'rogam',
  'supli',
  'conce',
  'nuestr',
  'nuest',
  'todos',
  'todas',
  'omnip',
  'etern',
  'vuest',
  'aquel',
  'nosot',
  'jesuc',
  'crist',
  'otorg',
  'alelu',
  'dios',
};

String _plain(String t) => t
    .toLowerCase()
    .replaceAll(RegExp('[áà]'), 'a')
    .replaceAll(RegExp('[éè]'), 'e')
    .replaceAll(RegExp('[íì]'), 'i')
    .replaceAll(RegExp('[óò]'), 'o')
    .replaceAll(RegExp('[úùü]'), 'u');

Set<String> stems(String t) => {
  for (final m in RegExp(r'\p{L}{5,}', unicode: true).allMatches(_plain(t)))
    if (!_stock.contains(m[0]!.substring(0, 5))) m[0]!.substring(0, 5),
};

/// The first [n] words of [t].
String _head(String t, int n) => t.split(' ').take(n).join(' ');

/// A Latin text's words of four letters or more, as [latinWord] spells them.
Set<String> _latinWords(String t) => {
  for (final w in wordsOf(t))
    if (w.length >= 4) latinWord(w),
};

/// The words of a text too short for [stems] ("La paz os dejo").
Set<String> _short(String t) => {
  for (final m in RegExp(r'\p{L}{3,}', unicode: true).allMatches(_plain(t)))
    m[0]!,
};

/// Both columns cut at the Spanish headings, which span them.
List<Pair> shared(List<BookLine> book) {
  final out = <Pair>[];
  Part? part;
  var page = 0;
  final la = <String>[], es = <String>[];
  void close() {
    if (part case final p? when la.isNotEmpty) {
      out.add(Pair(p, page, joinColumn(la), joinColumn(es)));
    }
  }

  for (final l in book) {
    final whole = '${l.latin} ${l.german}'.trim();
    final hit = spanishHeadings.entries
        .where((e) => e.value.hasMatch(l.german) || e.value.hasMatch(whole))
        .firstOrNull;
    if (hit != null) {
      close();
      part = hit.key;
      page = l.page;
      la.clear();
      es.clear();
      final rest = (hit.value.hasMatch(l.german) ? l.german : whole)
          .replaceFirst(hit.value, '')
          .replaceFirst(RegExp(r'^[\s.\-–—]*'), '');
      // "INTROITO.-Salmo 43." keeps its reference out of the text.
      if (!RegExp(r'^\p{L}+\.? ?\d', unicode: true).hasMatch(rest)) {
        es.add(rest);
      }
      continue;
    }
    la.add(l.latin);
    es.add(l.german);
  }
  close();
  return out;
}

/// A daily missal as archive.org's OCR reads it (`_djvu.txt`: no page
/// breaks, the Spanish column on the left): cut into pages at the lines that
/// are only a page number, each line's words mirrored so that [readBook]
/// finds the Latin first, and put back after.
List<BookLine> djvuBook(
  String djvu,
  String name,
  Set<String> la,
  Set<String> es,
) {
  final dir = Directory('../.cache/missals/es-$name');
  if (dir.existsSync()) dir.deleteSync(recursive: true);
  dir.createSync(recursive: true);
  String mirror(String l) => l.trim().split(RegExp(r'\s+')).reversed.join(' ');
  var page = 1;
  final lines = <String>[];
  void write() {
    File(
      '${dir.path}/${page.toString().padLeft(8, '0')}.txt',
    ).writeAsStringSync(lines.join('\n'));
    lines.clear();
    page++;
  }

  for (final l in File(djvu).readAsLinesSync()) {
    lines.add(mirror(l.replaceAll('|', ' ')));
    if (RegExp(r'^\d{1,4} *$').hasMatch(l)) write();
  }
  write();
  return [
    for (final l in readBook(
      dir.path,
      MissalBook(name, 0, spanishHeadings),
      la,
      es,
    ))
      BookLine(l.page, mirror(l.latin), mirror(l.german)),
  ];
}

/// The EPUB's Masses: a heading paragraph (`leftheader`), then each Latin
/// paragraph (`noind`) followed by its Spanish in brackets (`indentsmall`).
/// A Gradual's Alleluia or Tract is added to it, as DO's Graduale has them.
List<Pair> epubPairs(String dir) {
  final out = <Pair>[];
  String clean(String h) => h
      .replaceAll(RegExp('<[^>]*>'), '')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  Part? headingPart(String h) {
    final t = h.toUpperCase();
    if (t.startsWith('ORACIÓN SOBRE')) return null;
    if (t.startsWith('INTROIT')) return Part.introit;
    if (t.startsWith('COLECTA') || t.startsWith('ORACIÓN')) {
      return Part.collect;
    }
    if (t.startsWith('GRADUAL') || t.startsWith('ALELUYA')) {
      return Part.gradual;
    }
    if (t.startsWith('TRACTO')) return Part.tract;
    if (t.startsWith('OFERTORIO')) return Part.offertory;
    if (t.startsWith('SECRETA')) return Part.secret;
    if (t.startsWith('COMUNIÓN')) return Part.communion;
    if (t.startsWith('POSCOMUNIÓN')) return Part.postcommunion;
    return null;
  }

  final files =
      Directory('$dir/text')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.html'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final para = RegExp(
    r'<(h2|p class="(leftheader|noind|indentsmall)")[^>]*>(.*?)</(h2|p)>',
    dotAll: true,
  );
  for (final (page, file) in files.indexed) {
    Part? part;
    final la = <String>[], es = <String>[];
    void close() {
      if (part case final p? when la.isNotEmpty) {
        out.add(Pair(p, page, la.join(' '), es.join(' ')));
      }
      la.clear();
      es.clear();
    }

    for (final m in para.allMatches(file.readAsStringSync())) {
      final text = clean(m[3]!);
      switch (m[2]) {
        case null:
          close();
          part = null;
        case 'leftheader':
          final p = headingPart(text);
          final follows =
              (part == Part.gradual || part == Part.tract) &&
              (p == Part.gradual || p == Part.tract);
          if (!follows) {
            close();
            part = p;
          }
        case 'noind':
          if (part != null) la.add(text);
        case 'indentsmall':
          if (part != null) {
            es.add(text.replaceAll(RegExp(r'^\[|\]$'), ''));
          }
      }
    }
    close();
  }
  return out;
}

void main(List<String> argv) {
  final la = readPropers('../app/assets/data/propers.la.jsonl');
  final es = readPropers('../app/assets/data/propers.es.jsonl');
  final lv = <String>{}, ev = <String>{};
  for (final (j, v, f) in [(la, lv, latinWord), (es, ev, germanWord)]) {
    for (final file in j.values) {
      for (final b in ((file as Map)['sections'] as Map).values) {
        for (final l in (b as Map)['lines'] as List) {
          v.addAll(wordsOf((l as Map)['t'] as String).map(f));
        }
      }
    }
  }
  final books = {
    'Eucologio': (
      '../data/sources/Eucologio romano; devocionario completo/39015020129576',
      MissalBook('Eucologio', 26, spanishHeadings),
    ),
    'Misal de los fieles': (
      '../data/sources/El misal de los fieles/aa0007777196',
      MissalBook('Misal', 32, spanishHeadings),
    ),
    // Pérez de Urbel, Misal diario, año cristiano (Aguilar, 3rd ed. 1963).
    'Pérez de Urbel': (
      '../data/sources/Misal diario, año cristiano, devocionario_ Latino-español/32108004359843',
      MissalBook('Urbel', 3, spanishHeadings),
    ),
  };
  final pairs = <String, List<Pair>>{};
  for (final MapEntry(key: name, value: (dir, book)) in books.entries) {
    if (!Directory(dir).existsSync()) continue;
    pairs[name] = shared(readBook(dir, book, lv, ev));
    final by = <Part, int>{};
    for (final p in pairs[name]!) {
      by[p.part] = (by[p.part] ?? 0) + 1;
    }
    print('$name: ${pairs[name]!.length} pairs $by');
  }
  // Daily missals of the 1950s-60s, archive.org's OCR (reference only).
  for (final (name, djvu) in const [
    (
      'Lefebvre',
      '../data/sources/Misal diario Lefebvre 1962/lefebvre_djvu.txt',
    ),
    ('Ribera', '../data/sources/Misal diario Ribera 1957/ribera_djvu.txt'),
  ]) {
    if (!File(djvu).existsSync()) continue;
    pairs[name] = shared(djvuBook(djvu, name.toLowerCase(), lv, ev));
    print('$name: ${pairs[name]!.length} pairs');
  }
  if (argv.length > 2) {
    pairs['Misa Tridentina'] = epubPairs(argv[2]);
    print('Misa Tridentina: ${pairs['Misa Tridentina']!.length} pairs');
  }
  final letters = {
    for (final l in pairs.values)
      for (final p in l) p: missalLetters(p.latin),
  };
  final found = <String, int>{}, kinds = <String, int>{};
  final out = StringBuffer();
  final texts =
      <
        ({
          String ref,
          String kind,
          String ours,
          List<(String, String)> books,
          List<String> refs,
        })
      >[];
  final byKey = <String, int>{};
  for (final MapEntry(key: id, value: f) in es.entries) {
    for (final MapEntry(key: name, value: b)
        in ((f as Map)['sections'] as Map).entries) {
      if ((b as Map)['source'] != 'Traducción de este misal') continue;
      final part = partOf(name as String);
      final lb = ((la[id] as Map?)?['sections'] as Map?)?[name] as Map?;
      if (part == null || lb == null) continue;
      final n = (lb['conclusion'] as int?) ?? 0;
      final ll = lb['lines'] as List;
      final spoken = [
        for (final l in ll.take(ll.length - n))
          if (const {'text', 'versicle', 'response'}.contains(l['k']))
            l['t'] as String,
      ];
      final all = missalLetters(spoken.join(' '));
      final key0 = '$part|$all';
      if (byKey[key0] case final k?) {
        texts[k].refs.add('$id [$name]');
        continue;
      }
      final ours = [
        for (final l in (b['lines'] as List).take(
          (b['lines'] as List).length - n,
        ))
          if (const {'text', 'versicle', 'response'}.contains(l['k']))
            l['t'] as String,
      ].join(' ');
      final kind =
          part == Part.collect ||
              part == Part.secret ||
              part == Part.postcommunion
          ? 'prayer'
          : 'chant';
      kinds[kind] = (kinds[kind] ?? 0) + 1;
      final witnesses = <(String, String)>[];
      final ourWords = _latinWords(spoken.join(' '));
      final window = (wordsOf(spoken.join(' ')).length * 1.5).round() + 4;
      for (final MapEntry(key: book, value: list) in pairs.entries) {
        Pair? best;
        var score = 0.0;
        for (final p in list) {
          if (p.part != part &&
              !(part == Part.gradual && p.part == Part.tract)) {
            continue;
          }
          final c = letters[p]!.length > 3 * all.length + 200
              ? 0.0
              : cover(all, letters[p]!);
          // The Latin's words, at the start of the section: a scan breaks
          // words at the column's edge and runs on into the commentary.
          final w = ourWords.isEmpty
              ? 0.0
              : ourWords
                        .intersection(
                          _latinWords(
                            '${_head(p.latin, window)} '
                            '${_head(p.german, window)}',
                          ),
                        )
                        .length /
                    ourWords.length;
          if (max(c, w) > score) {
            score = max(c, w);
            best = p;
          }
        }
        if (best != null && score >= 0.6) {
          found['$book $kind'] = (found['$book $kind'] ?? 0) + 1;
          witnesses.add((book, _head(best.german, window)));
        }
      }
      byKey[key0] = texts.length;
      texts.add((
        ref: '$id [$name]',
        kind: kind,
        ours: ours,
        books: witnesses,
        refs: ['$id [$name]'],
      ));
    }
  }
  print('own texts by kind: $kinds');
  print('found: $found');
  double score(String ours, Iterable<(String, String)> w) {
    final book = w.map((x) => x.$2).join(' ');
    final s = stems(ours);
    if (s.isEmpty) {
      final words = _short(ours);
      if (words.isEmpty) return 0;
      return words.intersection(_short(book)).length / words.length;
    }
    // A scan clips words at the column's edge ("morial" for "memorial"):
    // a word is found by its first five letters or its last five.
    final bookWords = [
      for (final m in RegExp(
        r'\p{L}{5,}',
        unicode: true,
      ).allMatches(_plain(book)))
        m[0]!,
    ];
    final starts = {for (final w in bookWords) w.substring(0, 5)};
    final ends = {for (final w in bookWords) w.substring(w.length - 5)};
    var found = 0, n = 0;
    for (final m in RegExp(
      r'\p{L}{5,}',
      unicode: true,
    ).allMatches(_plain(ours))) {
      final w = m[0]!;
      if (_stock.contains(w.substring(0, 5))) continue;
      n++;
      if (starts.contains(w.substring(0, 5)) ||
          ends.contains(w.substring(w.length - 5))) {
        found++;
      }
    }
    return found / n;
  }

  final withWitness = [
    for (final t in texts)
      if (t.books.isNotEmpty) t,
  ];
  for (final kind in const ['prayer', 'chant']) {
    final g = [
      for (final t in withWitness)
        if (t.kind == kind) t,
    ];
    final real = [for (final t in g) score(t.ours, t.books)];
    final control = [
      for (var i = 0; i < g.length; i++)
        for (final step in const [3, 7, 11])
          if (g.length > step) score(g[i].ours, g[(i + step) % g.length].books),
    ];
    final above = control.where((c) => c >= confirmedAt).length;
    stdout.writeln(
      '$kind: ${g.length} with a witness; confirmed '
      '${real.where((r) => r >= confirmedAt).length}; control reaching '
      '$confirmedAt: $above of ${control.length}',
    );
  }
  final verdicts = <String, Map<String, Object>>{};
  for (final t in withWitness) {
    final s = score(t.ours, t.books);
    final status = s >= confirmedAt ? 'confirmed' : 'unconfirmed';
    out
      ..writeln('\n### ${t.ref} ($status, ${s.toStringAsFixed(2)})')
      ..writeln('- ours: ${t.ours}');
    // The books are under copyright but the Eucologio (1877) and Gubianas's
    // Misal de los fieles (1917; he died in 1941): those two quoted, the rest named and
    // scored, not quoted.
    for (final (book, text) in t.books) {
      out.writeln(
        book.startsWith('Eucologio') || book.startsWith('Misal de los fieles')
            ? '- $book: $text'
            : '- $book (not quoted)',
      );
    }
    for (final r in t.refs) {
      verdicts[r] = {
        'status': status,
        'score': double.parse(s.toStringAsFixed(2)),
        'books': t.books.map((b) => b.$1).toSet().toList(),
      };
    }
  }
  File(argv[0]).writeAsStringSync(
    '# This missal\'s Spanish against Spanish hand missals\n\n'
    '${texts.length} texts; ${withWitness.length} have a witness; '
    '${verdicts.values.where((v) => v['status'] == 'confirmed').length} '
    'sections confirmed.\n$out',
  );
  File(
    argv[1],
  ).writeAsStringSync(const JsonEncoder.withIndent(' ').convert(verdicts));
}
