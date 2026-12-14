/// Imports the Propers of the Mass from Divinum Officium into the app.
///
/// Usage:
///   dart run bin/import_propers.dart DO_ROOT/web/www ../app/assets/data [REPORT]
///       [--missal LANG=MISSAL.txt ...] [--missal-ocr LANG=SCAN.txt ...]
///       [--witness LANG=SECOND_OCR ...] [--bible LANG=USFM_DIR ...]
///       [--public-domain-first LANG ...]
///
/// Writes `propers.LANG.jsonl` per language (see `lib/propers_import.dart`,
/// `lib/line_store.dart`). The optional REPORT file lists every alignment
/// that is not one-to-one, and what each source filled. `--bible
/// en=../.cache/bibles/engDRA` fills the readings DO lacks in that language
/// from a public-domain Bible (see `lib/reading_fill.dart`,
/// `data/SOURCES.md`). `--missal en=lasance.txt` first fills what it can from
/// a public-domain hand missal (`pdftotext -layout` text; see
/// `lib/missal_fill.dart`). The sources' names, as the reader shows them,
/// are in `lib/languages.dart`; the project's own translations are read from
/// `data/translations/` (`lib/translation_files.dart`).
library;

import 'dart:convert';
import 'dart:io';

import 'package:missale_tools/day_titles.dart';
import 'package:missale_tools/do_source.dart';
import 'package:missale_tools/bible.dart';
import 'package:missale_tools/languages.dart';
import 'package:missale_tools/line_store.dart';
import 'package:missale_tools/missal_fill.dart';
import 'package:missale_tools/missal_fixes.dart';
import 'package:missale_tools/orthography.dart';
import 'package:missale_tools/german_missal.dart';
import 'package:missale_tools/holy_week.dart' show ordinaryGerman;
import 'package:missale_tools/propers_import.dart';
import 'package:missale_tools/reading_fill.dart';
import 'package:missale_tools/saint_names.dart';
import 'package:missale_tools/translation_files.dart';
import 'package:path/path.dart' as p;

/// The language of a `--bible`, `--missal`... option, which must name its
/// source in `languages.dart`.
DoLanguage _language(String code, String? Function(DoLanguage) source) {
  final lang = doLanguages.where((l) => l.code == code).firstOrNull;
  if (lang == null || source(lang) == null) {
    stderr.writeln('no such source is named for "$code" (see languages.dart)');
    exit(64);
  }
  return lang;
}

void main(List<String> argv) {
  // This missal's own texts laid over DO's (tools/data/do).
  ownDoDir = p.join(
    p.dirname(p.dirname(Platform.script.toFilePath())),
    'data',
    'do',
  );
  final args = <String>[];
  final publicDomainFirst = <String>{};
  final bibles = <String, Bible>{};
  final secondBibles = <String, Bible>{};
  final missals = <String, (String, List<MissalEntry>)>{};
  final witnesses = <String, Set<String>>{};
  final witnessPages = <String, List<String>>{};
  final bibleDirs = <String, String>{};
  final germanMissals = <(String, MissalBook)>[];
  String? germanReport;
  for (var i = 0; i < argv.length; i++) {
    if (argv[i] == '--bible' && i + 1 < argv.length) {
      final [lang, dir] = argv[++i].split('=');
      bibleDirs[lang] = dir;
      bibles[lang] = Bible.fromUsfm(
        dir,
        _language(lang, (l) => l.bible).bible!,
      );
    } else if (argv[i] == '--bible2' && i + 1 < argv.length) {
      final [lang, dir] = argv[++i].split('=');
      secondBibles[lang] = Bible.fromUsfm(
        dir,
        _language(lang, (l) => l.secondBible).secondBible!,
      );
    } else if ((argv[i] == '--missal' || argv[i] == '--missal-ocr') &&
        i + 1 < argv.length) {
      // --missal-ocr: a scan's OCR; its texts are used only if every word
      // is known English (see fillFromMissal).
      final ocr = argv[i] == '--missal-ocr';
      final [lang, path] = argv[++i].split('=');
      final name = _language(lang, (l) => l.missal).missal!;
      // Several missals for a language are tried in the order given.
      final entries = parseMissal(File(path).readAsStringSync(), ocr: ocr);
      missals[lang] = (name, [...?missals[lang]?.$2, ...entries]);
    } else if (argv[i] == '--pachtler' && i + 1 < argv.length) {
      // Missals of the time, for this missal's German translations, the
      // first given replacing first.
      germanMissals.add((argv[++i], pachtlerBook));
    } else if (argv[i] == '--schott' && i + 1 < argv.length) {
      germanMissals.add((argv[++i], schottBook));
    } else if (argv[i] == '--wickel' && i + 1 < argv.length) {
      germanMissals.add((argv[++i], wickelBook));
    } else if (argv[i] == '--german-report' && i + 1 < argv.length) {
      germanReport = argv[++i];
    } else if (argv[i] == '--public-domain-first' && i + 1 < argv.length) {
      // DO's Propers of that language replaced wherever a public-domain
      // source gives them (importPropers' publicDomainFirst).
      publicDomainFirst.add(argv[++i]);
    } else if (argv[i] == '--witness' && i + 1 < argv.length) {
      // A second OCR of a --missal-ocr book (a file, or a folder of pages):
      // a word both OCRs read is a real word, not a misreading.
      final [lang, path] = argv[++i].split('=');
      final files = FileSystemEntity.isDirectorySync(path)
          ? (Directory(path).listSync().whereType<File>().toList()
              ..sort((a, b) => a.path.compareTo(b.path)))
          : [File(path)];
      final pages = [for (final f in files) f.readAsStringSync()];
      witnesses[lang] = {...?witnesses[lang], ...vocabularyOf(pages)};
      // Where our scan misread a word, this one may have read it rightly.
      witnessPages[lang] = [...?witnessPages[lang], ...pages];
    } else {
      args.add(argv[i]);
    }
  }
  // The scans' known OCR errors, corrected (lib/missal_fixes.dart).
  for (final MapEntry(key: lang, value: (name, entries))
      in missals.entries.toList()) {
    final unused = <String>[];
    missals[lang] = (
      name,
      applyMissalFixes(entries, missalFixes[lang] ?? const [], unused),
    );
    for (final u in unused) {
      stderr.writeln('missal fix for "$lang" found nothing: "$u"');
    }
  }
  if (args.length < 2) {
    stderr.writeln(
      'usage: import_propers.dart <www-dir> <out-dir> [report] '
      '[--bible LANG=USFM_DIR ...]',
    );
    exit(64);
  }
  final out = args[1];
  // Hymns, sequences and the Litany in Schott 1894's German, by their Latin.
  final schott1894 = () {
    final f = File(
      p.join(
        p.dirname(p.dirname(Platform.script.toFilePath())),
        'data',
        'translations',
        'de_schott1894.json',
      ),
    );
    if (!f.existsSync()) return (lines: const <String, String>{}, source: '');
    final j = jsonDecode(f.readAsStringSync()) as Map;
    return (
      lines: (j['lines'] as Map).cast<String, String>(),
      source: j['source'] as String,
    );
  }();
  final result = importPropers(
    args[0],
    bibles: bibles,
    secondBibles: secondBibles,
    missals: missals,
    witnessWords: witnesses,
    witnessPages: witnessPages,
    holyWeekGerman: () {
      final f = File(
        p.join(
          p.dirname(p.dirname(Platform.script.toFilePath())),
          'data',
          'translations',
          'de_holy_week.json',
        ),
      );
      return f.existsSync()
          ? (jsonDecode(f.readAsStringSync()) as Map).cast<String, String>()
          : const <String, String>{};
    }(),
    // The German Ordinary, written by import_ordo.dart in the same folder.
    holyWeekOrdinary: () {
      final la = File(p.join(out, 'ordo.la.json')),
          de = File(p.join(out, 'ordo.de.json'));
      return la.existsSync() && de.existsSync()
          ? ordinaryGerman(
              jsonDecode(la.readAsStringSync()) as Map<String, dynamic>,
              jsonDecode(de.readAsStringSync()) as Map<String, dynamic>,
            )
          : const <String, String>{};
    }(),
    schottGerman: schott1894.lines,
    schottSource: schott1894.source,
    germanMissals: germanMissals,
    germanBible: bibleDirs['de'],
    own: readOwnTranslations(
      p.join(
        p.dirname(p.dirname(Platform.script.toFilePath())),
        'data',
        'translations',
      ),
    ),
    excluded: readExcluded(
      p.join(
        p.dirname(p.dirname(Platform.script.toFilePath())),
        'data',
        'excluded',
      ),
    ),
    replaced: readReplaced(
      p.join(
        p.dirname(p.dirname(Platform.script.toFilePath())),
        'data',
        'excluded',
      ),
    ),
    publicDomainFirst: publicDomainFirst,
  );
  // The German Holy Week lines taken whole from the Bible or the Ordinary,
  // for app/tool/review_data.dart (which leaves them out of the review).
  File(
    p.join(
      p.dirname(p.dirname(p.dirname(Platform.script.toFilePath()))),
      'docs',
      'checks',
      'german-holy-week.json',
    ),
  ).writeAsStringSync(
    const JsonEncoder.withIndent(
      ' ',
    ).convert({'trusted': (result.holyWeekTrusted.toList()..sort())}),
  );
  if (germanReport != null) {
    File(germanReport).writeAsStringSync(
      [
        for (final (book, r) in result.germanMissals) ...[
          '# ${book.source}',
          '',
          '${r.filled.length} sections now read as it has them.',
          '',
          '## Replaced, beside this missal\'s translation',
          ...r.compared.map((c) => '```\n$c\n```'),
          '',
          '## Damaged words another book or ours vouched for',
          ...r.witnessed.map((w) => '- $w'),
          '',
          '## Words mended',
          ...r.mended.map((m) => '- $m'),
          '',
          '## In the book, left to this missal\'s translation',
          ...r.held.map((h) => '- $h'),
          '',
        ],
      ].join('\n'),
    );
  }
  result.warnings.forEach(stderr.writeln);
  if (args.length > 2) {
    final report = StringBuffer(result.alignmentReport);
    for (final MapEntry(key: lang, value: notes) in result.paschal.entries) {
      report.writeln('==== $lang: Paschaltide alleluias');
      notes.forEach(report.writeln);
    }
    for (final MapEntry(key: lang, value: filled) in result.sameLatin.entries) {
      report.writeln('==== $lang: filled from its own text of the same Latin');
      filled.forEach(report.writeln);
    }
    for (final MapEntry(key: lang, value: fill) in result.sameLines.entries) {
      report.writeln(
        '==== $lang: composed line by line of the same Latin lines',
      );
      fill.filled.forEach(report.writeln);
    }
    for (final MapEntry(key: lang, value: fill)
        in result.ownTranslations.entries) {
      report.writeln('==== $lang: the project\'s own translations');
      fill.filled.forEach(report.writeln);
    }
    for (final MapEntry(key: lang, value: fill) in result.missalFills.entries) {
      report.writeln('==== $lang: texts filled from ${missals[lang]!.$1}');
      fill.filled.forEach(report.writeln);
      report.writeln('==== $lang: found by the looser, whole-text match');
      fill.loose.forEach(report.writeln);
      report.writeln(
        '==== $lang: misread words read rightly by the second OCR',
      );
      fill.merged.forEach(report.writeln);
      report.writeln('==== $lang: assembled by hand from the two OCRs');
      fill.assembled.forEach(report.writeln);
      report.writeln('==== $lang: OCR texts used after automatic repair');
      fill.repaired.forEach(report.writeln);
      report.writeln('==== $lang: texts held back');
      fill.skipped.forEach(report.writeln);
      report.writeln('==== $lang: held-back texts');
      fill.heldText.forEach((k, t) => report.writeln('$k\t$t'));
    }
    for (final MapEntry(key: lang, value: fill) in result.secondFills.entries) {
      report.writeln(
        '==== $lang: readings filled from ${secondBibles[lang]!.name}',
      );
      fill.filled.forEach(report.writeln);
      report.writeln(
        '==== $lang: readings ${secondBibles[lang]!.name} could not give',
      );
      fill.skipped.forEach(report.writeln);
    }
    for (final MapEntry(key: lang, value: fill) in result.fills.entries) {
      report.writeln('==== $lang: readings filled from ${bibles[lang]!.name}');
      fill.filled.forEach(report.writeln);
      report.writeln('==== $lang: readings of some of their verses');
      fill.chosen.forEach(report.writeln);
      report.writeln('==== $lang: openings changed by rule (before → after)');
      fill.opened.forEach(report.writeln);
      report.writeln(
        '==== $lang: readings ended inside their last verse, as the Missal',
      );
      fill.ended.forEach(report.writeln);
      report.writeln('==== $lang: readings that could not be filled');
      fill.skipped.forEach(report.writeln);
      report.writeln("==== $lang: DO's readings kept, the Bible lacking them");
      fill.keptDo.forEach(report.writeln);
    }
    File(args[2]).writeAsStringSync(report.toString());
  }

  // A Saint's name for a translation whose file has none (saint_names.dart):
  // else the app puts the Latin's ("Robértum") into the translated text.
  final latinFiles = result.files['la']!;
  for (final MapEntry(key: lang, value: files) in result.files.entries) {
    if (lang == 'la') continue;
    for (final MapEntry(key: id, value: names) in saintNames.entries) {
      final name = names[lang];
      if (name == null || latinFiles[id]?.name == null) continue;
      (files[id] ??= ProperFile(id)).name ??= name;
    }
  }
  // A day's title in each translation (day_titles.dart), in one style for
  // every day: DO's translations mostly copy the Latin, or have none, and
  // word the rest each its own way. A title no rule knows stays DO's.
  var titled = 0;
  for (final MapEntry(key: lang, value: files) in result.files.entries) {
    if (lang == 'la') continue;
    for (final MapEntry(key: id, value: la) in latinFiles.entries) {
      // The calendar's title is its [Rank]'s, else its [Officium].
      final rankTitle = la.rank?.first.trim();
      final title = [
        if (rankTitle != null && rankTitle.isNotEmpty) rankTitle,
        ?la.title,
      ].map((t) => dayTitle(t, lang)).nonNulls.firstOrNull;
      if (title == null) continue;
      (files[id] ??= ProperFile(id)).title = title;
      titled++;
    }
  }
  stdout.writeln('Day titles made from the Latin: $titled.');
  for (final id in saintNames.keys) {
    if (latinFiles[id]?.name == null) {
      stderr.writeln('saint name for $id: the Latin has no [Name]');
    }
  }

  Directory(out).createSync(recursive: true);
  for (final lang in result.files.keys) {
    // In the spelling the app shows (Brazilian Portuguese, see languages.dart).
    final spelling = doLanguages.where((l) => l.code == lang).first.spelling;
    final json = result.toJson(lang);
    File(p.join(out, 'propers.$lang.jsonl')).writeAsStringSync(
      encodePropers(
        (spelling == null ? json : respellJson(json, spelling)) as Map,
      ),
    );
    // The format before line stores, if still there.
    final old = File(p.join(out, 'propers.$lang.json'));
    if (old.existsSync()) old.deleteSync();
  }
  // Brazilian phrases that found nothing here, nor in the Ordinary.
  final ordoPt = File(p.join(out, 'ordo.pt.json'));
  final ordoText = ordoPt.existsSync() ? ordoPt.readAsStringSync() : '';
  for (final (from, to) in [...brazilianPhrases, ...portugueseTypos]) {
    if (!brazilianPhrasesUsed.contains(from) && !ordoText.contains(to)) {
      stderr.writeln('Brazilian phrase found nothing: "$from"');
    }
  }
  for (final from in unusedOpenings()) {
    stderr.writeln('Bible opening found nothing: "$from"');
  }
  stdout.writeln(
    'Wrote ${result.files.length} languages to $out: '
    '${[for (final MapEntry(:key, :value) in result.files.entries) '$key ${value.length}'].join(', ')} files '
    '(${result.warnings.length} warnings).',
  );
  for (final MapEntry(key: lang, value: fill) in result.sameLines.entries) {
    if (fill.filled.isEmpty) continue;
    stdout.writeln(
      '$lang: ${fill.filled.length} sections composed line by line of its '
      'own text of the same Latin lines.',
    );
  }
  for (final MapEntry(key: lang, value: filled) in result.sameLatin.entries) {
    if (filled.isEmpty) continue;
    stdout.writeln(
      '$lang: ${filled.length} sections filled from its own text of the '
      'same Latin in another file.',
    );
  }
  for (final MapEntry(key: lang, value: fill)
      in result.ownTranslations.entries) {
    stdout.writeln(
      '$lang: ${fill.filled.length} sections filled from the project\'s own '
      'translations.',
    );
  }
  for (final MapEntry(key: lang, value: fill) in result.missalFills.entries) {
    stdout.writeln(
      '$lang: ${fill.filled.length} texts filled from '
      '${missals[lang]!.$1} (${missals[lang]!.$2.length} entries read), '
      '${fill.repaired.length} of them repaired, '
      '${fill.skipped.length} held back.',
    );
  }
  for (final MapEntry(key: lang, value: fill) in result.fills.entries) {
    stdout.writeln(
      '$lang: ${fill.filled.length} readings filled from '
      '${bibles[lang]!.name}, ${fill.skipped.length} could not be'
      '${fill.keptDo.isEmpty ? '' : ' (${fill.keptDo.length} of them DO\'s, kept)'}.',
    );
  }
  for (final MapEntry(key: lang, value: fill) in result.secondFills.entries) {
    stdout.writeln(
      '$lang: ${fill.filled.length} more readings filled from '
      '${secondBibles[lang]!.name}, ${fill.skipped.length} could not be.',
    );
  }
}
