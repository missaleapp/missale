/// Converts a two-column missal scan's hOCR (archive.org `_hocr.html`) to
/// the text `import_propers.dart --missal` reads (see lib/hocr_missal.dart).
///
///   dart run bin/hocr_to_missal.dart missal_hocr.html missal.txt
library;

import 'dart:io';

import 'package:missale_tools/hocr_missal.dart';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('usage: hocr_to_missal.dart <hocr.html> <out.txt>');
    exit(64);
  }
  final text = hocrToMissalText(File(args[0]).readAsStringSync());
  File(args[1]).writeAsStringSync(text);
  stdout.writeln(
    'Wrote ${args[1]} (${'\n['.allMatches(text).length + RegExp(r'^\s+\[', multiLine: true).allMatches(text).length} entries).',
  );
}
