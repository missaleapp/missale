/// Writes the Litany of the Saints as a score, `data/chant/own/1000001.gabc`,
/// from DO's text sung to the Liber's tones (`lib/litany.dart`).
///
/// Usage:
///   dart run bin/make_litany.dart DO/web/www/horas/Latin/Psalterium/Special/Preces.txt
/// (DO: a checkout of Divinum Officium)
library;

import 'dart:io';

import 'package:missale_tools/litany.dart';
import 'package:path/path.dart' as p;

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('usage: make_litany.dart PRECES_TXT');
    exit(64);
  }
  final text = File(args.single).readAsStringSync().replaceAll('\r\n', '\n');
  final start = text.indexOf('[Litania]');
  final end = text.indexOf('\n[', start + 1);
  final section = text.substring(start, end < 0 ? text.length : end);
  final tools = p.dirname(p.dirname(Platform.script.toFilePath()));
  File(p.join(tools, 'data', 'chant', 'own', '1000001.gabc')).writeAsStringSync(
    [
      'name:Litaniae Sanctorum;',
      'source:The Liber Usualis (1961), pp. 835-838: its tones, sung to the 1962 text (Divinum Officium);',
      'initial-style:1;',
      '%%',
      litanyGabc(section),
      '',
    ].join('\n'),
  );
}
