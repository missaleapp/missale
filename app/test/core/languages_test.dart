import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/labels.dart';
import 'package:missale/core/languages.dart';
import 'package:missale/l10n/app_localizations.dart';

import '../helpers.dart';

/// Every text in the guide that must be translated: the maps that have an
/// English entry (cue notes, explanations, action labels...), with where
/// they are, for the failure message.
Iterable<(String, Map<String, dynamic>)> guideTexts(
  Object? node, [
  String path = '',
]) sync* {
  if (node is Map<String, dynamic>) {
    if (node[guideFallback] is String) {
      yield (path, node);
      return;
    }
    for (final MapEntry(:key, :value) in node.entries) {
      yield* guideTexts(value, '$path/$key');
    }
  } else if (node is List) {
    for (final (i, value) in node.indexed) {
      yield* guideTexts(value, '$path[$i]');
    }
  }
}

/// Adding a translation: add it to `core/languages.dart`, and these tests
/// list everything still missing for it.
void main() {
  test('the guide fallback is one of the translations', () {
    expect(isTranslation(guideFallback), isTrue);
  });

  for (final lang in [latin, ...translationLanguages]) {
    group(lang.code, () {
      test('has its texts in the app (run tools/bin/import_ordo.dart)', () {
        expect(File('assets/data/ordo.${lang.code}.json').existsSync(), isTrue);
        expect(readOrdo(lang.code).lang, lang.code);
        expect(
          File('assets/data/propers.${lang.code}.jsonl').existsSync(),
          isTrue,
        );
      });

      if (lang.code != latin.code) {
        test("has the app's menus (lib/l10n/app_${lang.code}.arb)", () {
          final file = File('lib/l10n/app_${lang.code}.arb');
          expect(file.existsSync(), isTrue);
          Set<String> keys(File f) => {
            for (final k in (jsonDecode(
              f.readAsStringSync(),
            ) as Map).keys.cast<String>())
              if (!k.startsWith('@')) k,
          };
          expect(
            keys(File('lib/l10n/app_en.arb')).difference(keys(file)),
            isEmpty,
          );
          expect(
            AppLocalizations.supportedLocales.map((l) => l.languageCode),
            contains(lang.code),
          );
        });
      }

      test('has every label (core/labels.dart)', () {
        expect(missingLabels(lang.code), isEmpty);
        expect(missingMassLabels(lang.code), isEmpty);
      });

      if (lang.code != latin.code && lang.hasGuide) {
        test('has every guide text translated (assets/guide/guide.json)', () {
          final missing = [
            for (final (path, texts) in guideTexts(readGuideJson()))
              if ((texts[lang.code] as String?)?.isNotEmpty != true) path,
          ];
          expect(missing, isEmpty, reason: 'or set hasGuide: false');
        });
      }
    });
  }
}
