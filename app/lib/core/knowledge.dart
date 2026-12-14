/// The articles about the Mass (`assets/guide/knowledge.json`,
/// hand-written): its forms, the people's postures, the liturgical year,
/// the servers, the chant.
library;

import 'languages.dart';
import 'ordo.dart';

/// The text in [lang], or in [guideFallback] when there is none.
String _pick(Map<String, dynamic> texts, String lang) =>
    (texts[lang] ?? texts[guideFallback] ?? '') as String;

sealed class KnowledgeBlock {
  const KnowledgeBlock();

  factory KnowledgeBlock.fromJson(Map<String, dynamic> j) => switch (j) {
    {'h': final Map<String, dynamic> h} => KnowledgeHeading(h),
    {'p': final Map<String, dynamic> p} => KnowledgeParagraph(p),
    {'table': 'postures'} => const PosturesTable(),
    _ => throw FormatException('unknown block: $j'),
  };
}

class KnowledgeHeading extends KnowledgeBlock {
  const KnowledgeHeading(this._text);
  final Map<String, dynamic> _text;
  String text(String lang) => _pick(_text, lang);
}

class KnowledgeParagraph extends KnowledgeBlock {
  const KnowledgeParagraph(this._text);
  final Map<String, dynamic> _text;
  String text(String lang) => _pick(_text, lang);
}

/// The table of the people's postures ([Knowledge.postures]).
class PosturesTable extends KnowledgeBlock {
  const PosturesTable();
}

class KnowledgeArticle {
  const KnowledgeArticle(this.id, this._title, this.blocks);

  final String id;
  final Map<String, dynamic> _title;
  final List<KnowledgeBlock> blocks;

  String title(String lang) => _pick(_title, lang);

  /// Every text of the article, by language (for the tests).
  Iterable<Map<String, dynamic>> get texts => [
    _title,
    for (final b in blocks)
      if (b
          case KnowledgeHeading(:final _text) ||
              KnowledgeParagraph(:final _text))
        _text,
  ];
}

/// A part of the Mass and the people's posture at it in each form
/// ([PostureRow.postures] by [Knowledge.postureForms]; null where the part
/// is not done in that form): a `guide.json` action.
class PostureRow {
  const PostureRow(this._label, this.postures);
  final Map<String, dynamic> _label;
  final List<String?> postures;
  String label(String lang) => _pick(_label, lang);
  Map<String, dynamic> get labels => _label;
}

class Knowledge {
  const Knowledge(this.articles, this.postureForms, this.postures);

  final List<KnowledgeArticle> articles;

  /// The table's columns.
  final List<MassForm> postureForms;
  final List<PostureRow> postures;

  factory Knowledge.fromJson(Map<String, dynamic> j) {
    final table = j['postures'] as Map<String, dynamic>;
    return Knowledge(
      [
        for (final a in j['articles'] as List)
          KnowledgeArticle(
            (a as Map<String, dynamic>)['id'] as String,
            a['title'] as Map<String, dynamic>,
            [
              for (final b in a['blocks'] as List)
                KnowledgeBlock.fromJson(b as Map<String, dynamic>),
            ],
          ),
      ],
      [
        for (final f in table['columns'] as List)
          MassForm.values.byName(f as String),
      ],
      [
        for (final r in table['rows'] as List)
          PostureRow(
            (r as Map<String, dynamic>)['label'] as Map<String, dynamic>,
            [for (final v in r['v'] as List) v as String?],
          ),
      ],
    );
  }
}
