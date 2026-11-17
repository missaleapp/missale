/// Checks this missal's own German translations against the old missals.
///
/// A text too damaged by the OCR to be shown can still vouch for ours: same
/// Latin (or, in a book without Latin, the same Mass), and the words ours uses
/// are there. Each of ours is compared with what every book prints for it,
/// and, as a control, with what the books print for an unrelated text of the
/// same kind: prayers share their stock phrases, so the control shows what
/// mere chance scores. A low score is no evidence of an error: a book without
/// Latin may give another Saint's prayer of a Mass with the same readings.
///
///     dart run bin/check_old_missals.dart ../app/assets/data OUT.md OUT.json \
///       --bible DIR --schott DIR --pachtler DIR --wickel DIR
library;

import 'dart:convert';
import 'dart:io';

import 'package:missale_tools/german_missal.dart';
import 'package:missale_tools/german_missal_fill.dart';
import 'package:missale_tools/line_store.dart';
import 'package:missale_tools/missal_fill.dart' show missalLetters;
import 'package:missale_tools/model.dart';
import 'package:missale_tools/propers_import.dart' show ProperFile;

import 'check_bible.dart' show germanStems;

const _ownNote = 'Übersetzung dieses Messbuchs';

/// How much of a text of ours the books must have.
const confirmedAt = 0.6;

/// Said in almost every prayer: no evidence of which prayer it is.
const _stock = {
  'herr',
  'gott',
  'bitt',
  'verl',
  'gewa',
  'allm',
  'ewig',
  'dies',
  'dass',
  'welc',
  'dami',
  'alle',
  'lass',
  'wolle',
  'heil',
};

Set<String> stems(String t) => germanStems(t).difference(_stock);

Map<String, ProperFile> _load(String path) {
  final j = readPropers(path);
  return {
    for (final MapEntry(:key, :value) in j.entries)
      key: ProperFile(key)
        ..sections.addAll({
          for (final MapEntry(key: s, value: b)
              in ((value as Map)['sections'] as Map).entries)
            s as String: Block(null)
              ..lines.addAll([
                for (final l in (b as Map)['lines'] as List)
                  Line(
                    Kind.values.byName((l as Map)['k'] as String),
                    l['t'] as String,
                  ),
              ])
              ..conclusion = b['conclusion'] as int?
              ..source = b['source'] as String?,
        }),
  };
}

class Text {
  Text(this.id, this.section, this.letters, this.ours);
  final String id, section, letters, ours;
  final refs = <String>[];
  late List<(String, int, String)> witnesses;
  late double score;
}

double _share(Set<String> a, Set<String> b) =>
    a.isEmpty ? 0 : a.intersection(b).length / a.length;

void main(List<String> argv) {
  String opt(String name) => argv[argv.indexOf(name) + 1];
  final latin = _load('${argv[0]}/propers.la.jsonl');
  final german = _load('${argv[0]}/propers.de.jsonl');
  final books = readGermanMissals(
    [
      (opt('--schott'), schottBook),
      (opt('--pachtler'), pachtlerBook),
      (opt('--wickel'), wickelBook),
    ],
    opt('--bible'),
    latin,
    german,
    ownNote: _ownNote,
  );
  final witnesses = MissalWitnesses(books, latin);
  final bibleFile = File('../docs/checks/german-bible.json');
  final bible = bibleFile.existsSync()
      ? jsonDecode(bibleFile.readAsStringSync()) as Map
      : const {};
  bool vouched(String r) =>
      const {'agrees', 'read'}.contains((bible[r] as Map?)?['status']);

  final byText = <String, Text>{};
  for (final MapEntry(key: id, value: f) in german.entries) {
    for (final MapEntry(key: name, value: b) in f.sections.entries) {
      if (b.source != _ownNote) continue;
      final la = latin[id]?.sections[name];
      if (la == null || witnesses.partOf(name) == null) continue;
      final n = la.conclusion ?? 0;
      final spoken = la.lines
          .sublist(0, la.lines.length - n)
          .where((l) => l.kind.isSpoken)
          .map((l) => l.text)
          .join(' ');
      final ours = b.lines
          .sublist(0, b.lines.length - n)
          .where((l) => l.kind.isSpoken)
          .map((l) => l.text)
          .join(' ');
      (byText['$spoken|$ours'] ??= Text(
        id,
        name,
        missalLetters(spoken),
        ours,
      )).refs.add('$id [$name]');
    }
  }
  final texts = byText.values.where((t) => !t.refs.every(vouched)).toList()
    ..sort((a, b) => a.refs.first.compareTo(b.refs.first));
  final prayer = RegExp('Oratio|Secreta|Postcommunio|Super');
  for (final t in texts) {
    t.witnesses = witnesses.find(t.id, t.section, t.letters, t.ours.length);
    final all = stems(t.witnesses.map((w) => witnesses.mended(w.$3)).join(' '));
    t.score = _share(stems(t.ours), all);
  }
  final found = texts.where((t) => t.witnesses.isNotEmpty).toList();

  // The control: each text against the witnesses of an unrelated one.
  List<int> histogram(Iterable<double> v) {
    final h = List.filled(11, 0);
    for (final x in v) {
      h[(x * 10).floor().clamp(0, 10)]++;
    }
    return h;
  }

  for (final kind in const [true, false]) {
    final group = found
        .where((t) => prayer.hasMatch(t.section) == kind)
        .toList();
    final control = <double>[];
    for (var i = 0; i < group.length; i++) {
      for (final step in const [7, 31, 97]) {
        final other = group[(i + step) % group.length];
        control.add(
          _share(
            stems(group[i].ours),
            stems(other.witnesses.map((w) => witnesses.mended(w.$3)).join(' ')),
          ),
        );
      }
    }
    final above = control.where((c) => c >= confirmedAt).length;
    stdout
      ..writeln(
        '${kind ? 'prayers' : 'chants'}: ${group.length} have a witness',
      )
      ..writeln('  real    ${histogram(group.map((t) => t.score))}')
      ..writeln('  control ${histogram(control)}')
      ..writeln(
        '  chance of reaching $confirmedAt: '
        '${(100 * above / control.length).toStringAsFixed(1)}%',
      );
  }

  final confirmed = found.where((t) => t.score >= confirmedAt).toList();
  final doubtful = found.where((t) => t.score < confirmedAt).toList()
    ..sort((a, b) => a.score.compareTo(b.score));
  final out = StringBuffer()
    ..writeln('# This missal\'s German against the old missals')
    ..writeln()
    ..writeln(
      '${texts.length} texts not yet vouched for; ${found.length} have a '
      'witness; ${confirmed.length} confirmed '
      '(at least $confirmedAt of our words).',
    );
  void section(String title, List<Text> list) {
    out
      ..writeln()
      ..writeln('## $title');
    for (final t in list) {
      out
        ..writeln()
        ..writeln('### ${t.refs.first} (${t.score.toStringAsFixed(2)})')
        ..writeln('- ours: ${t.ours}');
      for (final (book, page, text) in t.witnesses) {
        out.writeln('- $book, p. $page: ${witnesses.mended(text)}');
      }
    }
  }

  section('No evidence either way', doubtful);
  section('Confirmed', confirmed);
  File(argv[1]).writeAsStringSync(out.toString());
  File(argv[2]).writeAsStringSync(
    const JsonEncoder.withIndent(' ').convert({
      for (final t in found)
        for (final r in t.refs)
          r: {
            'status': t.score >= confirmedAt ? 'confirmed' : 'unconfirmed',
            'score': double.parse(t.score.toStringAsFixed(2)),
            'books': t.witnesses.map((w) => w.$1).toSet().toList(),
          },
    }),
  );
  stdout.writeln(
    'texts ${texts.length}, witness ${found.length}, '
    'confirmed ${confirmed.length}, unconfirmed ${doubtful.length}, '
    'no witness ${texts.length - found.length}',
  );
}
