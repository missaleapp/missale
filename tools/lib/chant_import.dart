/// The chants of the app: the scores of the catalogue
/// (`tools/data/chant/catalog.json`), taken from GregoBase, engraved with
/// Gregorio (LuaLaTeX, DVI) and drawn by dvisvgm as SVG, one file per score,
/// width, prepared for the app by `chant_svg.dart`; and `chant.json`, what
/// the app knows of each (title, source, its systems).
///
/// The words are set in EB Garamond from `app/assets/fonts` and become
/// outlines like the notes, so the app needs no font to draw them. A score
/// from a Solesmes book is drawn in the Vatican edition's notation, its
/// rhythmic signs removed: they are Solesmes' editorial work, still under
/// copyright (`data/SOURCES.md`, "The Solesmes rhythmic signs").
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'chant_svg.dart';
import 'gregobase.dart';

/// The line widths a score is engraved at, in cm: a phone, a 7" e-reader
/// (or a small tablet), a tablet; the app picks by the column's real width
/// (`ChantScore.fileFor`).
const chantWidths = {'n': 9.0, 'm': 12.0, 'w': 15.0};

/// The ids of every GregoBase score the catalogue uses.
Set<int> catalogScores(Map<String, dynamic> catalog) => {
  for (final m in catalog['kyriale'] as List)
    for (final k in [
      'kyrie',
      'gloria',
      'sanctus',
      'agnus',
      'ite',
      'iteAlleluia',
      'benedicamus',
    ])
      if ((m as Map)[k] is int) m[k] as int,
  for (final c in catalog['credo'] as List) (c as Map)['id'] as int,
  for (final c in catalog['chants'] as List) (c as Map)['gregobase'] as int,
  for (final t in (catalog['prefaces'] as Map).values)
    for (final id in (t as Map).values) id as int,
};

/// A hymn's GABC with its further stanzas ([GregoBaseChant.gabcVerses],
/// notated: `2. Qui(e) dí(f)ce(ed)ris...`), each starting a new line: a stanza
/// that does not end with a bar gets one, and a line break.
String withVerses(String gabc, String verses) {
  if (verses.trim().isEmpty) return gabc;
  final lineBreak = RegExp(r'\([^)]*[zZ][-+]?\)$');
  final bar = RegExp(r'\(::\)$');
  var out = gabc.trim();
  for (final s in verses.trim().split(RegExp(r'\s*\n\s*(?=\d+\.\s)'))) {
    if (!bar.hasMatch(out) && !lineBreak.hasMatch(out)) out += ' (::)';
    if (!lineBreak.hasMatch(out)) out += ' (z)';
    out += '\n${s.trim()}';
  }
  return out;
}

/// [gabc] with the capitals that open a section after the first word
/// (`EX(f)áu(g)di` → `Ex(f)áu(g)di`: some transcriptions set the opening of
/// every section as the books set the word after the initial) in lower case,
/// the first kept. A word all in capitals (`AMEN`) is left as it is.
String withoutSectionCapitals(String gabc) {
  final pieces = RegExp(r'([^()]*)(\([^)]*\))').allMatches(gabc).toList();
  if (pieces.isEmpty) return gabc;
  final tags = r'(?:<[^>]*>[^<]*</[^>]*>|<[^>]*>)*';
  final opening = RegExp(
    '^(\\s*$tags)([A-ZÆŒ])([A-ZÁÉÍÓÚÝÆŒ]+)(.*)\$',
    dotAll: true,
  );
  final lower = RegExp(r'[a-záéíóúýæœǽë]');
  var first = true;
  var firstAfterInitial = -1;
  final out = StringBuffer();
  var last = 0;
  for (var i = 0; i < pieces.length; i++) {
    final m = pieces[i];
    out.write(gabc.substring(last, m.start));
    last = m.end;
    var text = m[1]!;
    if (i == firstAfterInitial) {
      text = text[0].toLowerCase() + text.substring(1);
    }
    final startsWord = i == 0 || RegExp(r'^\s').hasMatch(text);
    final hasLetters = RegExp(
      r'[A-Za-zÀ-ÿ]',
    ).hasMatch(text.replaceAll(RegExp(r'<[^>]*>[^<]*</[^>]*>'), ''));
    if (startsWord && hasLetters) {
      if (first) {
        first = false;
        // The initial alone (`A(f)Dé(ff)ste`): the word goes on in lower
        // case after it (`A-déste`).
        final next = i + 1 < pieces.length ? pieces[i + 1][1]! : '';
        if (RegExp(r'^\s*[A-Z]$').hasMatch(text) &&
            RegExp('^[A-ZÁÉÍÓÚ]').hasMatch(next) &&
            lower.hasMatch(next)) {
          firstAfterInitial = i + 1;
        }
      } else if (opening.firstMatch(text) case final o?) {
        // The word goes on in lower case: in this syllable, or the next.
        final next = i + 1 < pieces.length ? pieces[i + 1][1]! : '';
        final goesOn =
            lower.hasMatch(o[4]!) ||
            (o[4]!.trim().isEmpty && next.startsWith(lower));
        if (goesOn) text = '${o[1]}${o[2]}${o[3]!.toLowerCase()}${o[4]}';
      }
    }
    out
      ..write(text)
      ..write(m[2]);
  }
  out.write(gabc.substring(last));
  return out.toString();
}

/// [gabc] as Gregorio engraves it whole: a line's opening clef that only
/// repeats the clef in force is dropped (Gregorio draws it a second time in
/// the margin, from a font dvisvgm cannot read), and a line break without a
/// custos, `(Z-)`, gets one (`(Z)`; the other sets its hyphens in no font).
String withoutRepeatedClefs(String gabc) {
  String? clef;
  final text = gabc.replaceAll('(Z-)', '(Z)');
  return text.replaceAllMapped(RegExp(r'\(([cf]b?[1-5])\)[ \t]*'), (m) {
    final lineStart = text.lastIndexOf('\n', m.start) + 1;
    final opensLine = text.substring(lineStart, m.start).trim().isEmpty;
    final repeat = opensLine && m[1] == clef;
    clef = m[1];
    return repeat ? '' : m[0]!;
  });
}

/// A score's GABC file, with the header Gregorio needs, in the Vatican
/// notation (a Solesmes book's rhythmic signs removed).
String gabcFile(GregoBaseChant c) {
  final all = withoutRepeatedClefs(
    withoutSectionCapitals(withVerses(fixedGabc(c), c.gabcVerses)),
  );
  final body = c.vatican ? all : withoutRhythmicSigns(all);
  return [
    'name:${c.incipit.replaceAll(';', ',')};',
    if (c.mode != null && c.mode != 'null') 'mode:${c.mode};',
    'initial-style:${c.initial.clamp(0, 2)};',
    '%%',
    body,
    '',
  ].join('\n');
}

class ChantImport {
  ChantImport(this.scores, this.warnings, this.glyphs);

  /// The glyphs the scores share (`chant_svg.dart`, [GlyphTable]).
  final Map<String, String> glyphs;

  /// GregoBase id → what the app knows of the score (chant.json).
  final Map<int, Map<String, Object?>> scores;
  final List<String> warnings;
}

/// Renders the [catalog]'s scores into [assetsDir] (`assets/chant/`), with
/// [work] as the scratch folder; [tex] is the folder of `gregorio`,
/// `lualatex` and `dvisvgm`, if not on the PATH; [fonts] the app's fonts.
Future<ChantImport> importChant(
  Map<String, dynamic> catalog,
  Map<int, GregoBaseChant> base,
  String assetsDir,
  String work,
  String fonts, {
  String? tex,

  /// Re-use the pages already rendered in [work] (after a change to the
  /// SVG preparation only): no Gregorio, LuaLaTeX or dvisvgm.
  bool reuse = false,
}) async {
  final warnings = <String>[];
  final env = {
    ...Platform.environment,
    if (tex != null)
      'PATH':
          '$tex${Platform.isWindows ? ';' : ':'}${Platform.environment['PATH']}',
  };
  // By its full path when [tex] is given: Windows looks a program up on
  // the PATH of this process, not the one passed to it.
  Future<ProcessResult> run(String exe, List<String> args) => Process.run(
    tex == null ? exe : p.join(tex, exe),
    args,
    workingDirectory: work,
    environment: env,
  );

  final ids = catalogScores(catalog).toList()..sort();
  final chants = <int, GregoBaseChant>{};
  for (final id in ids) {
    final c = base[id];
    if (c == null || c.gabc.isEmpty) {
      warnings.add('GregoBase $id: not in the dump, or no GABC');
    } else if (c.copyrighted) {
      warnings.add('GregoBase $id: marked copyrighted, left out');
    } else {
      fixedGabc(c, warnings.add);
      chants[id] = c;
    }
  }
  Directory(work).createSync(recursive: true);
  final out = Directory(p.join(assetsDir, 'chant'))
    ..createSync(recursive: true);
  final glyphs = GlyphTable();
  final scores = <int, Map<String, Object?>>{
    for (final c in chants.values)
      c.id: {
        'incipit': c.incipit,
        if (c.mode != null && c.mode != 'null') 'mode': c.mode,
        'source': c.sources.isEmpty ? null : '${c.sources.first}',
        'transcriber': c.transcriber,
        'vatican': c.vatican,
        'files': <String, Object?>{},
      },
  };

  final compiled = <GregoBaseChant>[];
  for (final c in chants.values) {
    final name = '${c.id}';
    File(p.join(work, '$name.gabc')).writeAsStringSync(gabcFile(c));
    final r = reuse
        ? ProcessResult(0, 0, '', '')
        : await run('gregorio', ['$name.gabc']);
    if (r.exitCode != 0 || !File(p.join(work, '$name.gtex')).existsSync()) {
      warnings.add('GregoBase ${c.id}: gregorio failed: ${r.stderr}'.trim());
    } else {
      compiled.add(c);
    }
  }
  for (final MapEntry(key: w, value: cm) in chantWidths.entries) {
    final doc = 'chants-$w';
    if (!reuse) {
      File(p.join(work, '$doc.tex')).writeAsStringSync(
        [
          r'\documentclass{article}',
          '\\usepackage[paperwidth=${cm}cm,paperheight=500cm,margin=0.3cm]{geometry}',
          r'\usepackage{fontspec}',
          '\\setmainfont{EBGaramond.ttf}[Path=${p.normalize(p.absolute(fonts)).replaceAll(r'\', '/')}/, ItalicFont=EBGaramond-Italic.ttf, Ligatures={NoCommon, NoRare}]',
          r'\usepackage{gregoriotex}',
          r'\pagestyle{empty}',
          r'\begin{document}',
          for (final c in compiled) ...[
            '\\gregorioscore[n]{${c.id}.gtex}',
            r'\newpage',
          ],
          r'\end{document}',
        ].join('\n'),
      );
      final latex = await run('lualatex', [
        '--output-format=dvi',
        '-interaction=nonstopmode',
        '$doc.tex',
      ]);
      if (latex.exitCode != 0) {
        final log = File(p.join(work, '$doc.log'));
        final errors = log.existsSync()
            ? log
                  .readAsLinesSync()
                  .where((l) => l.startsWith('!'))
                  .take(5)
                  .join(' | ')
            : '${latex.stdout}';
        warnings.add('$doc: LuaLaTeX: $errors');
        if (!File(p.join(work, '$doc.dvi')).existsSync()) continue;
      }
      final svg = await run('dvisvgm', [
        '--page=1-',
        '--no-fonts',
        '--exact-bbox',
        '--optimize=all',
        '--precision=2',
        '--output=$doc-%p.svg',
        '$doc.dvi',
      ]);
      if (svg.exitCode != 0) {
        warnings.add('$doc: dvisvgm: ${svg.stderr}');
        continue;
      }
    }
    for (var k = 0; k < compiled.length; k++) {
      final c = compiled[k];
      // dvisvgm pads the page number to the width of the last one.
      final number = '${k + 1}'.padLeft('${compiled.length}'.length, '0');
      final page = File(p.join(work, '$doc-$number.svg'));
      if (!page.existsSync()) {
        warnings.add('GregoBase ${c.id}: no page ${k + 1} in $doc');
        continue;
      }
      try {
        final raw = page.readAsStringSync();
        final s = prepareChantSvg(raw);
        final file = '${c.id}.$w.score';
        final shared = glyphs.share(
          s.svg,
          (id) => warnings.add(
            'GregoBase ${c.id} ($doc): glyph $id has no outline, left out',
          ),
        );
        final wrong = sharedGlyphErrors(raw, shared, glyphs.elements);
        if (wrong.isNotEmpty) {
          throw StateError(
            'GregoBase ${c.id} ($doc): ${wrong.length} glyphs changed '
            'outline when shared (at ${wrong.take(3).join('; ')})',
          );
        }
        File(p.join(out.path, file)).writeAsStringSync(compactScore(shared));
        final files = scores[c.id]!['files'] as Map<String, Object?>;
        files[w] = {
          'file': file,
          'width': double.parse(s.width.toStringAsFixed(2)),
          'height': double.parse(s.height.toStringAsFixed(2)),
          'systems': [
            for (final (t, h) in s.systems) [t, h],
          ],
        };
      } on FormatException catch (e) {
        warnings.add('GregoBase ${c.id} ($doc): ${e.message}');
      }
    }
  }
  // What an earlier import left (a score dropped, an older format, the
  // Solesmes notation's `.s.` files).
  final written = {
    for (final s in scores.values)
      for (final f in (s['files'] as Map).values) (f as Map)['file'],
  };
  for (final f in out.listSync().whereType<File>()) {
    if (!written.contains(p.basename(f.path))) f.deleteSync();
  }
  return ChantImport(scores, warnings, glyphs.elements);
}

/// `chant.json`: the catalogue with what the app needs of each score.
String chantJson(Map<String, dynamic> catalog, ChantImport result) =>
    const JsonEncoder.withIndent(null).convert({
      // 2: one notation, `files` keyed by width (1: by notation, then width).
      'format': 2,
      'widths': chantWidths,
      'kyriale': catalog['kyriale'],
      'credo': catalog['credo'],
      'chants': catalog['chants'],
      'prefaces': catalog['prefaces'],
      'glyphs': result.glyphs,
      'scores': {
        for (final MapEntry(:key, :value) in result.scores.entries)
          '$key': value,
      },
    });

/// Fixes to GregoBase's GABC, by score: a pattern and its replacement.
/// The importer warns when one no longer finds its text.
final gabcFixes = <int, List<(RegExp, String)>>{
  // Christus vincit prays for the Pope by name: "N." as the books print a
  // name that changes, its notes kept for the name's syllables.
  3012: [
    (RegExp(r'F[Rr]an\(e\)cí\(gh\)sco\(h\)'), 'N.(e) (gh) (h)'),
    // A section's opening in capitals, a whole word (left by the rule
    // for AMEN): as the others, "Pax".
    (RegExp(r'PAX\('), 'Pax('),
  ],
};

/// [c]'s GABC with its [gabcFixes] applied; [missing] is told of a fix
/// that found nothing.
String fixedGabc(GregoBaseChant c, [void Function(String)? missing]) {
  var g = c.gabc;
  for (final (pattern, to) in gabcFixes[c.id] ?? const <(RegExp, String)>[]) {
    if (!pattern.hasMatch(g)) {
      missing?.call('GregoBase ${c.id}: fix ${pattern.pattern} found nothing');
    }
    g = g.replaceAll(pattern, to);
  }
  return g;
}
