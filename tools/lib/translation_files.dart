/// The project's translation files, `tools/data/translations/LANG.json`:
/// what neither Divinum Officium nor a public-domain source gives, by
/// language. Each key is "file [section]" of DO's Latin; its value is
///
/// - the block's lines translated from the Latin (without the conclusion,
///   which is DO's): every line, references and rubrics as the language
///   writes them; or only the spoken lines, references then kept as the
///   Latin writes them and other rubrics translated by `_rubrics`;
/// - or `{"do": [...]}`: a block composed of DO's own wording from other
///   Masses (its lines), or `{"do": "file [section]"}`: DO's text of that
///   section taken as it is (the same Latin but a stop or a capital).
///
/// Keys starting with "_" are notes, but for `_rubrics` (Latin rubric →
/// this language). A new language needs no code here: its file and its
/// `DoLanguage.ownTranslation`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'languages.dart';

class OwnTranslations {
  OwnTranslations(this.name, this.texts, this.rubrics, this.compositions);

  /// How the reader names them ("Tradução deste missal").
  final String name;

  /// "file [section]" → the block's lines, translated for this missal.
  final Map<String, List<String>> texts;

  /// Latin rubrics in this language, for texts that give only the spoken
  /// lines.
  final Map<String, String> rubrics;

  /// "file [section]" → DO's lines from other Masses, or "file [section]"
  /// of DO's text to take as it is.
  final Map<String, Object> compositions;

  factory OwnTranslations.fromJson(String name, Map<String, dynamic> json) {
    List<String> lines(Object? v) => [for (final l in v as List) l as String];
    return OwnTranslations(
      name,
      {
        for (final MapEntry(:key, :value) in json.entries)
          if (!key.startsWith('_') && value is List) key: lines(value),
      },
      {
        for (final MapEntry(:key, :value)
            in ((json['_rubrics'] as Map?) ?? const {}).entries)
          key as String: value as String,
      },
      {
        for (final MapEntry(:key, :value) in json.entries)
          if (value is Map && value['do'] != null)
            key: value['do'] is String
                ? value['do'] as String
                : lines(value['do']),
      },
    );
  }
}

/// The translation files in [dir], by language code (of the languages the
/// importer knows).
Map<String, OwnTranslations> readOwnTranslations(String dir) {
  final d = Directory(dir);
  if (!d.existsSync()) return const {};
  return {
    for (final f in d.listSync().whereType<File>())
      if (f.path.endsWith('.json'))
        if (doLanguages
                .where((l) => l.code == p.basenameWithoutExtension(f.path))
                .firstOrNull
            case final lang?)
          lang.code: OwnTranslations.fromJson(
            lang.ownTranslation,
            jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
          ),
  };
}
