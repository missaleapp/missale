import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/ordo.dart';
import 'package:missale/core/rows.dart';

import '../helpers.dart';

void main() {
  test("every Dominus vobiscum is the priest's ℣., its answer ℟.", () {
    // The Collect's section, by its place in the Latin (the translations
    // name it in their language).
    final collect = readOrdo('la').sections
        .indexWhere((s) => s.title == 'Oratio');
    for (final lang in ['la', ...translationLangs]) {
      final ordo = readOrdo(lang);
      final greeting = ordo.sections[collect].blocks
          .expand((b) => b.lines)
          .firstWhere((l) => l.kind == LineKind.versicle)
          .text;
      for (final b in ordo.sections.expand((s) => s.blocks)) {
        for (final (i, l) in b.lines.indexed) {
          if (l.text != greeting) continue;
          expect(l.kind, LineKind.versicle, reason: lang);
          final answer = b.lines
              .skip(i + 1)
              .firstWhere((a) => a.kind != LineKind.rubric);
          expect(
            answer.kind,
            LineKind.response,
            reason: '$lang: ${answer.text}',
          );
        }
      }
    }
  });

  test('every Latin and translated sentence appears exactly once', () {
    final la = readOrdo('la');
    for (final lang in translationLangs) {
      final t = readOrdo(lang);
      for (var i = 0; i < la.sections.length; i++) {
        for (var j = 0; j < la.sections[i].blocks.length; j++) {
          final lb = la.sections[i].blocks[j], tb = t.sections[i].blocks[j];
          expect(tb.align, isNotNull, reason: '$lang §$i b$j has no alignment');
          final rows = buildRows(lb, tb, lang, showRubrics: true);
          final pairs = rows.whereType<PairRow>();
          expect(
            [for (final p in pairs) ...p.latin],
            [
              for (final l in lb.lines)
                if (l.kind.isSpoken) l,
            ],
            reason: '$lang §$i b$j latin',
          );
          expect(
            [for (final p in pairs) ...p.other],
            [
              for (final l in tb.lines)
                if (l.kind.isSpoken) l,
            ],
            reason: '$lang §$i b$j translation',
          );
          // No Latin sentence is left without its translation.
          expect(
            pairs.where((p) => p.latin.isNotEmpty && p.other.isEmpty),
            isEmpty,
            reason: '$lang §$i b$j',
          );
        }
      }
    }
  });

  test('no Divinum Officium markup or stray characters remain', () {
    for (final lang in ['la', ...translationLangs]) {
      for (final s in readOrdo(lang).sections) {
        for (final b in s.blocks) {
          for (final l in b.lines) {
            expect(
              l.text,
              isNot(matches(r'[+~&$†]|::|wait\d')),
              reason: '$lang: ${l.text}',
            );
          }
        }
      }
    }
  });

  test('the Propers keep no mark of the Office (the Gospels\' "¶")', () {
    for (final lang in ['la', ...translationLangs]) {
      final text = File('assets/data/propers.$lang.jsonl').readAsStringSync();
      expect(text.contains('¶'), isFalse, reason: lang);
    }
  });

  test('the dismissal depends on the form of the Mass', () {
    final conclusio = readOrdo('la').sections
        .firstWhere((s) => s.title == 'Conclusio');
    List<String> said(MassForm f) => [
      for (final b in conclusio.blocks)
        if (conditionHolds(b.when, f))
          for (final l in b.lines)
            if (l.kind == LineKind.versicle) l.text,
    ];
    expect(said(MassForm.solemn), contains('Ite, Missa est.'));
    expect(said(MassForm.solemn), isNot(contains('Requiéscant in pace.')));
    expect(said(MassForm.requiem), contains('Requiéscant in pace.'));
    expect(said(MassForm.requiem), isNot(contains('Ite, Missa est.')));
  });

  test('the readings have their fixed responses', () {
    for (final lang in ['la', ...translationLangs]) {
      final o = readOrdo(lang);
      List<String> spoken(String title) => [
        for (final (i, s) in o.sections.indexed)
          if (readOrdo('la').sections[i].title == title)
            for (final b in s.blocks)
              for (final l in b.lines)
                if (l.kind.isSpoken) l.text,
      ];
      expect(spoken('Lectio'), isNotEmpty, reason: '$lang Deo gratias');
    }
    final la = readOrdo('la').sections;
    final gospel = la.firstWhere((s) => s.title == 'Evangelium');
    final texts = [for (final l in gospel.blocks.first.lines) l.text];
    expect(
      texts,
      containsAllInOrder([
        'Sequéntia ✠ sancti Evangélii secúndum N.',
        'Glória tibi, Dómine.',
        'evangelium',
        'Laus tibi, Christe.',
      ]),
    );
  });

  test('translations align with the Latin block by block', () {
    final la = readOrdo('la');
    for (final lang in translationLangs) {
      final t = readOrdo(lang);
      expect(t.sections, hasLength(la.sections.length), reason: lang);
      for (var i = 0; i < la.sections.length; i++) {
        expect(
          t.sections[i].blocks.map((b) => b.when),
          la.sections[i].blocks.map((b) => b.when),
          reason: '$lang section $i (${la.sections[i].title})',
        );
      }
    }
  });
}
