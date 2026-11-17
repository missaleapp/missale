/// A SWORD Bible module (zText) as USFM, one file per book, for the Bible
/// fill (`lib/bible.dart`). The module's versification is taken from a USFM
/// Bible that has it (KJV for most modules).
///
/// Usage:
///   dart run bin/sword_to_usfm.dart MODULE_DIR nt KJV_USFM_DIR OUT_DIR [--modern-spanish]
///
/// e.g. Scío's New Testament (CrossWire SpaScioNT), in modern spelling:
///   dart run bin/sword_to_usfm.dart ../.cache/bibles/spaScioNT/modules/texts/ztext/spasciont \
///       nt ../.cache/bibles/engkjv ../.cache/bibles/spaScio --modern-spanish
library;

import 'dart:io';

import 'package:missale_tools/orthography.dart';
import 'package:missale_tools/sword.dart';
import 'package:path/path.dart' as p;

const _nt = [
  'MAT',
  'MRK',
  'LUK',
  'JHN',
  'ACT',
  'ROM',
  '1CO',
  '2CO',
  'GAL',
  'EPH',
  'PHP',
  'COL',
  '1TH',
  '2TH',
  '1TI',
  '2TI',
  'TIT',
  'PHM',
  'HEB',
  'JAS',
  '1PE',
  '2PE',
  '1JN',
  '2JN',
  '3JN',
  'JUD',
  'REV',
];

void main(List<String> args) {
  final modern = args.contains('--modern-spanish');
  final [module, testament, plan, out, ...] = args;
  if (testament != 'nt') {
    stderr.writeln('only the New Testament is planned (nt)');
    exit(64);
  }
  final verses = readZText(module, 'nt', planFromUsfm(plan, _nt));
  Directory(out).createSync(recursive: true);
  var n = 0;
  // Every verse's text first, so that Scío's imperfects can be mended from
  // the whole New Testament (see spanishImperfectAccents).
  final texts = <(String, int, int), String>{};
  for (final code in _nt) {
    final book = verses[code];
    if (book == null) continue;
    for (final c in book.keys) {
      for (final v in book[c]!.keys) {
        var text = book[c]![v]!
            .replaceAll(RegExp(r'<[^>]+>'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        // The module ends Revelation with "FIN DEL NUEVO TESTAMENTO".
        text = text.replaceFirst(RegExp(r'\s*FIN DEL NUEVO TESTAMENTO.*$'), '');
        if (modern) text = modernSpanish(text);
        texts[(code, c, v)] = text;
      }
    }
  }
  if (modern) {
    final keys = texts.keys.toList();
    final mended = spanishImperfectAccents([for (final k in keys) texts[k]!]);
    for (var i = 0; i < keys.length; i++) {
      texts[keys[i]] = mended[i];
    }
  }
  for (final code in _nt) {
    final book = verses[code];
    if (book == null) continue;
    final usfm = StringBuffer('\\id $code\n');
    for (final c in book.keys.toList()..sort()) {
      usfm.writeln('\\c $c');
      for (final v in book[c]!.keys.toList()..sort()) {
        final text = texts[(code, c, v)]!;
        usfm.writeln('\\v $v $text');
        n++;
      }
    }
    File(p.join(out, '$code.usfm')).writeAsStringSync(usfm.toString());
  }
  stdout.writeln('Wrote $n verses to $out.');
}
