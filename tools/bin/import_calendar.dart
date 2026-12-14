/// Builds the app's calendar (`calendar.jsonl`) by running Divinum Officium's
/// own engine (`tools/do/golden.pl`) for one year of each of the 70 kinds of
/// year, and checks a second year of each kind where there is one.
///
/// Usage:
///   dart run bin/import_calendar.dart DO_ROOT/web/cgi-bin ../app/assets/data [CACHE_DIR [PERL_LIB]]
///
/// Needs Perl and the CGI module (PERL_LIB, default
/// ../.cache/perl5/CGI-4.67/lib: download CGI from CPAN and unpack it there). DO's output per year is kept
/// in CACHE_DIR (default `../.cache/golden`); delete it after updating DO.
library;

import 'dart:convert';
import 'dart:io';

import 'package:missale_tools/calendar_import.dart';
import 'package:missale_tools/line_store.dart';
import 'package:missale_tools/local_feasts.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> args) async {
  if (args.length < 2) {
    stderr.writeln(
      'usage: import_calendar.dart <DO cgi-bin> <out-dir> [cache-dir]',
    );
    exit(64);
  }
  final cgi = p.absolute(args[0]);
  final cache = Directory(
    args.length > 2 ? args[2] : p.join('..', '.cache', 'golden'),
  )..createSync(recursive: true);
  final script = p.absolute(
    p.join(p.dirname(Platform.script.toFilePath()), '..', 'do', 'golden.pl'),
  );

  // CGI.pm for DO; relative, as Cygwin Perl splits a PERL5LIB at the drive colon.
  final perlLib = args.length > 3
      ? args[3]
      : p.join('..', '.cache', 'perl5', 'CGI-4.67', 'lib');

  // The feasts of particular calendars (`local_feasts.dart`), with this
  // missal's own [Rank]s for them; DO's output is run again when they change.
  // Relative: golden.pl (Cygwin's Perl) makes them absolute its own way.
  final overlay = p.join('data', 'do', 'missa');
  final localJson = jsonEncode(localFeastsByDate());
  final stamp = [
    localJson,
    for (final f in localFeasts.keys)
      if (File(p.join(overlay, 'Latin', '$f.txt')) case final o
          when o.existsSync())
        // Only what golden.pl reads of them.
        o
            .readAsStringSync()
            .split(RegExp(r'^(?=\[)', multiLine: true))
            .where((s) => RegExp(r'^\[(Rank|Rule|Officium)\]').hasMatch(s))
            .join(),
  ].join('\n');
  final stampFile = File(p.join(cache.path, 'local.stamp'));
  if (!stampFile.existsSync() || stampFile.readAsStringSync() != stamp) {
    for (final f in cache.listSync().whereType<File>()) {
      if (f.path.endsWith('.jsonl')) f.deleteSync();
    }
    stampFile.writeAsStringSync(stamp);
  }
  final localFile = File(p.join(cache.path, 'local.json'))
    ..writeAsStringSync(localJson);

  final kinds = yearsByKind();
  final wanted = {for (final ys in kinds.values) ...ys.take(2)}.toList()
    ..sort();

  Future<List<Map<String, Object?>>> run(int year) async {
    final file = File(p.join(cache.path, '$year.jsonl'));
    if (!file.existsSync()) {
      final r = await Process.run(
        'perl',
        ['-I', perlLib, script, cgi, '$year'],
        environment: {
          'MISSALE_LOCAL': p.relative(localFile.path),
          'MISSALE_OVERLAY': overlay,
        },
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      if (r.exitCode != 0) throw StateError('golden.pl $year: ${r.stderr}');
      if ((r.stderr as String).trim().isNotEmpty) stderr.write(r.stderr);
      file.writeAsStringSync(r.stdout as String);
    }
    return [
      for (final l in file.readAsLinesSync())
        if (l.isNotEmpty) (jsonDecode(l) as Map).cast<String, Object?>(),
    ];
  }

  // A few DO processes at a time.
  final records = <int, List<Map<String, Object?>>>{};
  final queue = [...wanted];
  await Future.wait([
    for (var w = 0; w < Platform.numberOfProcessors.clamp(1, 8); w++)
      () async {
        while (queue.isNotEmpty) {
          final y = queue.removeLast();
          records[y] = await run(y);
        }
      }(),
  ]);

  var problems = 0;
  for (final MapEntry(key: kind, value: ys) in kinds.entries) {
    if (ys.length < 2) continue;
    final diffs = compareYears(records[ys[0]]!, records[ys[1]]!);
    for (final d in diffs) {
      stderr.writeln('$kind ${ys[0]}/${ys[1]}: $d');
    }
    problems += diffs.length;
  }

  final data = buildCalendar({
    for (final MapEntry(key: kind, value: ys) in kinds.entries)
      kind: records[ys.first]!,
  });
  final out = File(p.join(args[1], 'calendar.jsonl'));
  out.writeAsStringSync(encodeCalendar(data.toJson()));
  stdout.writeln(
    'Wrote ${out.path}: ${data.years.length} kinds of year, ${data.days.length} distinct days '
    '(${wanted.length} years run; $problems differences between years of the same kind).',
  );
}
