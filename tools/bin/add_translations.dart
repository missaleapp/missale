/// Adds entries to a translation file, `data/translations/LANG.json`,
/// keeping its layout: each "file [section]" not there yet is appended at
/// its end; one already there is left as it is (and reported).
///
///   cd tools && dart run bin/add_translations.dart LANG ENTRIES.json...
///
/// ENTRIES.json is an object in the file's own format ("file [section]" →
/// lines, or `{"do": ...}`), as `translation_todo.dart` writes what it
/// finds. Rubrics for a spoken-only language go in the file's `_rubrics`,
/// by hand.
library;

import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('usage: add_translations.dart LANG ENTRIES.json...');
    exit(64);
  }
  final target = File('data/translations/${args[0]}.json');
  final text = target.readAsStringSync();
  final existing = jsonDecode(text) as Map<String, dynamic>;
  final entries = <String, dynamic>{
    for (final path in args.skip(1))
      ...jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>,
  };
  const enc = JsonEncoder.withIndent('  ');
  final out = StringBuffer(text.replaceFirst(RegExp(r'\n\}\s*$'), ''));
  var added = 0;
  for (final MapEntry(:key, :value) in entries.entries) {
    if (existing.containsKey(key)) {
      print('already there: $key');
      continue;
    }
    final json = enc.convert(value).replaceAll('\n', '\n  ');
    out.write(',\n  ${jsonEncode(key)}: $json');
    added++;
  }
  out.write('\n}\n');
  jsonDecode(out.toString()); // still valid JSON
  target.writeAsStringSync(out.toString());
  print('${args[0]}: $added entries added');
}
