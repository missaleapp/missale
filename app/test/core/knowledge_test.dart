import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/knowledge.dart';
import 'package:missale/core/languages.dart';

import '../helpers.dart';

Knowledge readKnowledge() => Knowledge.fromJson(
  jsonDecode(File('assets/guide/knowledge.json').readAsStringSync())
      as Map<String, dynamic>,
);

void main() {
  test('every article and posture is in every language', () {
    final k = readKnowledge();
    final missing = <String>[];
    for (final a in k.articles) {
      for (final t in a.texts) {
        for (final l in translationLanguages) {
          if ((t[l.code] as String?)?.isNotEmpty != true) {
            missing.add('${a.id} (${l.code}): ${t['en']}');
          }
        }
      }
    }
    for (final r in k.postures) {
      for (final l in translationLanguages) {
        if (r.labels[l.code] == null) {
          missing.add('${r.labels['en']} (${l.code})');
        }
      }
    }
    expect(missing, isEmpty);
  });

  test("the postures table uses the guide's actions, one per form", () {
    final k = readKnowledge();
    final guide = readGuide();
    for (final r in k.postures) {
      expect(r.postures, hasLength(k.postureForms.length));
      for (final a in r.postures.nonNulls) {
        expect(guide.actionSymbol(a), isNotNull, reason: a);
      }
    }
    expect(
      k.articles.expand((a) => a.blocks).whereType<PosturesTable>(),
      hasLength(1),
    );
  });
}
