/// Engraves the chants of the catalogue for the app (see
/// `lib/chant_import.dart`).
///
/// Usage:
///   dart run bin/import_chant.dart GREGOBASE_SQL ../app/assets [--tex DIR]
///
/// GREGOBASE_SQL is GregoBase's dump (`gregobase_online.sql`, from
/// github.com/gregorio-project/GregoBase); DIR the folder of `gregorio`,
/// `lualatex` and `dvisvgm` if they are not on the PATH (MiKTeX:
/// %LOCALAPPDATA%/Programs/MiKTeX/miktex/bin/x64). Writes `assets/chant/`
/// and `assets/data/chant.json`; the GABC of each score is kept in
/// `data/chant/gabc/`. About 10 minutes.
library;

import 'dart:convert';
import 'dart:io';

import 'package:missale_tools/chant_import.dart';
import 'package:missale_tools/gregobase.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> argv) async {
  String? tex;
  var reuse = false;
  final args = <String>[];
  for (var i = 0; i < argv.length; i++) {
    if (argv[i] == '--tex' && i + 1 < argv.length) {
      tex = argv[++i];
    } else if (argv[i] == '--reuse') {
      reuse = true;
    } else {
      args.add(argv[i]);
    }
  }
  if (args.length < 2) {
    stderr.writeln(
      'usage: import_chant.dart GREGOBASE_SQL ASSETS_DIR [--tex DIR]',
    );
    exit(64);
  }
  final tools = p.dirname(p.dirname(Platform.script.toFilePath()));
  final catalog =
      jsonDecode(
            File(
              p.join(tools, 'data', 'chant', 'catalog.json'),
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final base = {
    ...readGregoBase(File(args[0]).readAsStringSync()),
    // The scores this project writes itself (`make_litany.dart`).
    ...readOwnChants(Directory(p.join(tools, 'data', 'chant', 'own'))),
  };
  // The GABC used, kept with the tools (so a score can be checked or fixed
  // without the dump), as engraved: without the Solesmes rhythmic signs,
  // which are not ours to publish.
  final gabcDir = Directory(p.join(tools, 'data', 'chant', 'gabc'))
    ..createSync(recursive: true);
  final used = catalogScores(catalog);
  for (final id in used) {
    final c = base[id];
    if (c != null) {
      File(p.join(gabcDir.path, '$id.gabc')).writeAsStringSync(gabcFile(c));
    }
  }
  // A score the catalogue no longer uses.
  for (final f in gabcDir.listSync().whereType<File>()) {
    final id = int.tryParse(p.basenameWithoutExtension(f.path));
    if (id != null && !used.contains(id)) f.deleteSync();
  }
  final assets = args[1];
  final result = await importChant(
    catalog,
    base,
    assets,
    p.join(p.dirname(tools), '.cache', 'chant'),
    p.join(assets, 'fonts'),
    tex: tex,
    reuse: reuse,
  );
  result.warnings.forEach(stderr.writeln);
  File(
    p.join(assets, 'data', 'chant.json'),
  ).writeAsStringSync(chantJson(catalog, result));
  final files = result.scores.values
      .map((s) => (s['files'] as Map).length)
      .fold<int>(0, (a, b) => a + b);
  stdout.writeln(
    'Wrote ${result.scores.length} scores ($files files) to $assets/chant '
    '(${result.warnings.length} warnings).',
  );
}
