/// A whole SWORD Bible module (zText or zText4, both Testaments) as USFM,
/// one file per book, read by its versification's table in SWORD's sources
/// (`include/canon_vulg.h`, `canon_catholic.h`, `canon.h` for KJV...). For
/// the Bibles `bin/check_readings.dart` compares the readings with.
///
///     dart run bin/sword_bible_to_usfm.dart MODULE_DIR CANON_H OUT_DIR [--zip] [--wide]
///
/// `--zip`: the module's blocks are zlib (CompressType=ZIP), not LZSS;
/// `--wide`: a zText4 module.
library;

import 'dart:io';

import 'package:missale_tools/sword.dart';

void main(List<String> arguments) {
  final args = [...arguments];
  final zip = args.remove('--zip'), wide = args.remove('--wide');
  if (args.length != 3) {
    stderr.writeln(
      'usage: sword_bible_to_usfm.dart MODULE_DIR CANON_H OUT_DIR [--zip] [--wide]',
    );
    exit(64);
  }
  final [module, canon, out] = args;
  final plans = planFromCanon(canon);
  Directory(out).createSync(recursive: true);
  var books = 0, verses = 0;
  for (final (prefix, plan) in [('ot', plans.ot), ('nt', plans.nt)]) {
    if (!File('$module/$prefix.bzs').existsSync()) continue;
    final text = readZText(module, prefix, plan, lzss: !zip, wide: wide);
    for (final MapEntry(key: code, value: chapters) in text.entries) {
      if (!osisToUsfm.containsValue(code)) continue;
      final usfm = StringBuffer('\\id $code\n');
      for (final c in chapters.keys.toList()..sort()) {
        usfm.writeln('\\c $c');
        for (final v in chapters[c]!.keys.toList()..sort()) {
          final t = _plain(chapters[c]![v]!);
          if (t.isEmpty) continue;
          usfm.writeln('\\v $v $t');
          verses++;
        }
      }
      File('$out/$code.usfm').writeAsStringSync(usfm.toString());
      books++;
    }
  }
  stdout.writeln('$books books, $verses verses');
}

/// A verse's text without its OSIS/ThML markup: notes and titles dropped.
String _plain(String osis) => osis
    .replaceAll(RegExp(r'<note\b.*?</note>', dotAll: true), ' ')
    .replaceAll(RegExp(r'<title\b.*?</title>', dotAll: true), ' ')
    .replaceAll(RegExp(r'<scripRef\b.*?</scripRef>', dotAll: true), ' ')
    .replaceAll(RegExp(r'<[^>]+>'), ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll(r'\', ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAllMapped(RegExp(r'\s+([,.;:!?])'), (m) => m[1]!)
    .trim();
