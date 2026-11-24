import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/calendar.dart';
import 'package:missale/core/guide.dart';
import 'package:missale/core/languages.dart';
import 'package:missale/core/mass.dart';
import 'package:missale/core/ordo.dart';
import 'package:missale/core/rows.dart';

import '../helpers.dart';

/// Translations whose guide is translated (the others use the fallback).
final guideLangs = [
  for (final l in translationLanguages)
    if (l.hasGuide) l.code,
];

void main() {
  test('every guide cue and silent prayer anchors to a line; every section is explained', () {
    final guide = readGuide();
    final la = readOrdo('la');
    for (final cue in guide.cues) {
      final found = MassForm.values.where(cue.appliesTo).any((form) {
        return la.sections.where((s) => s.title == cue.section).any((s) {
          final rows = [
            for (final (r, _) in sectionRows(s, null, null, form)) r,
          ];
          return guide
              .cuesFor(s.title, rows, form)
              .values
              .any((cs) => cs.contains(cue));
        });
      });
      expect(found, isTrue, reason: 'cue "${cue.match}" in ${cue.section}');
      for (final a in cue.actions) {
        expect(guide.actionLabel(a, 'pt'), isNotEmpty, reason: 'label for $a');
      }
    }
    final silentJson = readGuideJson()['silent'] as List;
    for (final entry in silentJson) {
      final section = entry['section'] as String,
          match = entry['match'] as String;
      final found = la.sections
          .where((s) => s.title == section)
          .any(
            (s) =>
                s.blocks.any((b) => b.lines.any((l) => l.text.contains(match))),
          );
      expect(found, isTrue, reason: 'silent "$match" in $section');
    }
    for (final s in la.sections) {
      for (final lang in guideLangs) {
        expect(
          guide.explanation(s.title, lang),
          isNotEmpty,
          reason: '${s.title} ($lang)',
        );
      }
    }
  });

  test('every action inside a prayer finds its place', () {
    final guide = readGuide();
    final la = readOrdo('la');
    for (final mark in guide.marks) {
      final found = MassForm.values
          .where(mark.appliesTo)
          .any(
            (form) => la.sections
                .where((s) => s.title == mark.section)
                .expand((s) => s.blocks)
                .expand((b) => b.lines)
                .any(
                  (l) =>
                      guide.marksIn(mark.section, l.text, form).isNotEmpty &&
                      l.text.contains(mark.at),
                ),
          );
      expect(found, isTrue, reason: '"${mark.at}" in ${mark.section}');
      for (final lang in guideLangs) {
        expect(guide.actionLabel(mark.action, lang), isNotEmpty);
      }
    }
    // Three strokes of the breast in the server's Confiteor.
    final confiteor = la.sections
        .firstWhere((s) => s.title == 'Incipit')
        .blocks
        .expand((b) => b.lines)
        .firstWhere((l) => l.text.contains('et tibi, pater'));
    expect(
      guide.marksIn('Incipit', confiteor.text, MassForm.low),
      hasLength(3),
    );
    expect(guide.sermon, isNotNull);
    for (final lang in guideLangs) {
      expect(guide.sermon!.title(lang), isNotEmpty);
      expect(guide.sermon!.note(lang), isNotEmpty);
    }
  });

  test('hiding silent prayers collapses them and keeps their cues', () {
    final guide = readGuide();
    final la = readOrdo('la'), pt = readOrdo('pt');
    final i = la.sections.indexWhere((s) => s.title == 'Canon');
    final rows = sectionRows(
      la.sections[i],
      pt.sections[i],
      'pt',
      MassForm.low,
    );
    final shown = guide.displayRows(
      'Canon',
      rows,
      MassForm.low,
      showCues: true,
      hideSilent: true,
    );
    String latinOf(DisplayRow d) => d.row is PairRow
        ? (d.row! as PairRow).latin.map((l) => l.text).join()
        : '';
    expect(shown.where((d) => latinOf(d).contains('Te ígitur')), isEmpty);
    expect(
      shown.where((d) => latinOf(d).contains('HOC EST ENIM')),
      hasLength(1),
    );
    expect(
      shown.where((d) => latinOf(d).contains('Nobis quoque')),
      hasLength(1),
    );
    expect(
      shown.where((d) => latinOf(d).contains('Per ómnia sǽcula')),
      hasLength(1),
    );
    // The warning bell at Hanc igitur moves onto a silence marker.
    final markers = shown.where((d) => d.row == null);
    expect(markers.length, greaterThanOrEqualTo(2));
    expect(
      markers.expand((d) => d.cues).any((c) => c.match == 'Hanc ígitur'),
      isTrue,
    );
    // No rubric is left dangling before a hidden prayer.
    expect(shown.length, lessThan(rows.length));
  });

  test('the people are told every change of posture, in order', () {
    final guide = readGuide();
    final la = readOrdo('la');
    List<String> postures(MassForm form) => [
      for (final s in la.sections)
        if (s.blocks.any((b) => conditionHolds(b.when, form)))
          for (final cues
              in (guide
                  .cuesFor(s.title, [
                    for (final (r, _) in sectionRows(s, null, null, form)) r,
                  ], form)
                  .entries
                  .toList()
                ..sort((a, b) => a.key.compareTo(b.key))))
            for (final c in cues.value)
              for (final a in c.actions)
                if (a == 'kneel' || a == 'stand' || a == 'sit')
                  '${s.title}: $a',
    ];
    expect(postures(MassForm.low), [
      'Incipit: kneel', // prayers at the foot of the altar
      'Kyrie: kneel',
      'Oratio: kneel',
      'Lectio: sit',
      'Evangelium: stand',
      'Credo: stand',
      'Offertorium: sit',
      'Præfatio: kneel', // Sanctus
      'Conclusio: kneel', // blessing
      'Conclusio: stand', // Last Gospel
      'Orationes Leonis XIII: kneel',
    ]);
    expect(postures(MassForm.solemn), [
      ': stand', // Asperges
      'Incipit: kneel',
      'Kyrie: stand',
      'Oratio: stand',
      'Lectio: sit',
      'Evangelium: stand',
      'Credo: stand',
      'Offertorium: sit',
      'Incensatio: stand', // the people are incensed
      'Præfatio: stand',
      'Præfatio: kneel', // Sanctus
      'Postcommunio: stand',
      'Conclusio: kneel',
      'Conclusio: stand',
    ]);
    expect(postures(MassForm.requiem), [
      'Incipit: kneel',
      'Kyrie: kneel',
      'Oratio: kneel',
      'Lectio: sit',
      'Evangelium: stand',
      'Offertorium: sit',
      'Præfatio: kneel',
      'Conclusio: stand', // no blessing at a Requiem
      'Orationes Leonis XIII: kneel',
    ]);
  });

  test('every Latin action inside the text has a translation', () {
    final guide = readGuide();
    final missing = <String>{};
    for (final s in readOrdo('la').sections) {
      for (final b in s.blocks) {
        for (final l in b.lines) {
          for (final m in inlineRubric.allMatches(l.text)) {
            for (final lang in guideLangs) {
              if ((guide.inlineRubric(m[1]!, lang) ?? '').isEmpty) {
                missing.add('${m[1]} ($lang)');
              }
            }
          }
        }
      }
    }
    expect(missing, isEmpty);
  });

  test('every Latin action inside the Propers has a translation', () {
    final guide = readGuide();
    final store = readStore('propers.la.jsonl');
    final latin = PropersBook('la', store);
    final files = store.header['files'] as Map<String, dynamic>;
    // Parentheses DO's Latin keeps as words of the text: alternatives
    // ("commemoratiónem" for a commemoration), asides, psalm verse numbers.
    const words = {
      'ait paralýtico',
      'convícerat enim eos Dániel ex ore suo falsum dixísse testimónium',
      'seu olivárum aut aliarum arborum',
      'omnis quippe caro corrúperat viam suam super terram',
      'id est tránsitus',
      'commemoratiónem',
      'commemoratióne',
      'memória',
    };
    final missing = <String>{};
    for (final f in files.keys) {
      for (final s in ((files[f] as Map)['sections'] as Map).keys) {
        for (final l in latin.block(ProperRef(f, s as String))!.lines) {
          for (final m in inlineRubric.allMatches(l.text)) {
            final r = m[1]!;
            if (words.contains(r) || RegExp(r'^\d+:\d+$').hasMatch(r)) continue;
            for (final lang in guideLangs) {
              if ((guide.inlineRubric(r, lang) ?? '').isEmpty) {
                missing.add('$r ($lang) in $f [$s]');
              }
            }
          }
        }
      }
    }
    expect(missing, isEmpty);
  });
}
