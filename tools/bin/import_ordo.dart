/// Imports the Ordinary of the Mass from Divinum Officium into the app.
///
/// Usage:
///   dart run bin/import_ordo.dart DO_ROOT/web/www/missa ../app/assets/data [REPORT]
///
/// Writes `ordo.LANG.json` per language (see `lib/ordo_import.dart`). The
/// optional REPORT file lists every alignment that is not one-to-one, for
/// review.
library;

import 'dart:convert';
import 'dart:io';

import 'package:missale_tools/do_source.dart';
import 'package:missale_tools/languages.dart';
import 'package:missale_tools/ordo_import.dart';
import 'package:missale_tools/orthography.dart';
import 'package:path/path.dart' as p;

void main(List<String> args) {
  // This missal's own texts laid over DO's (tools/data/do).
  ownDoDir = p.join(
    p.dirname(p.dirname(Platform.script.toFilePath())),
    'data',
    'do',
  );
  if (args.length < 2) {
    stderr.writeln('usage: import_ordo.dart <missa-dir> <out-dir> [report]');
    exit(64);
  }
  final out = args[1];
  final result = importOrdo(DoSource(args[0]));
  result.warnings.forEach(stderr.writeln);
  if (args.length > 2) File(args[2]).writeAsStringSync(result.alignmentReport);

  Directory(out).createSync(recursive: true);
  for (final lang in result.sections.keys) {
    // In the spelling the app shows (Brazilian Portuguese, see languages.dart).
    final spelling = doLanguages.where((l) => l.code == lang).first.spelling;
    final json = result.toJson(lang);
    File(p.join(out, 'ordo.$lang.json')).writeAsStringSync(
      const JsonEncoder.withIndent(
        ' ',
      ).convert(spelling == null ? json : respellJson(json, spelling)),
    );
  }
  stdout.writeln(
    'Wrote ${result.sections.length} languages to $out '
    '(${result.warnings.length} structure warnings).',
  );
}
