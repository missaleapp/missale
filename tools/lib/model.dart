/// The data model the importer builds and writes to the app's JSON.
library;

/// Normalized line kinds written to the app's JSON.
enum Kind {
  rubric,
  heading,
  consecration,
  priest,
  server,
  deacon,
  all,
  versicle,
  response,
  text,
  antiphon,
  psalm,
  proper,
  include,
  separator,
}

extension KindSpoken on Kind {
  /// Said aloud or silently (as opposed to rubrics, headings and markers).
  bool get isSpoken => switch (this) {
    Kind.priest ||
    Kind.server ||
    Kind.deacon ||
    Kind.all ||
    Kind.versicle ||
    Kind.response ||
    Kind.text ||
    Kind.antiphon ||
    Kind.psalm ||
    Kind.consecration => true,
    _ => false,
  };
}

class Line {
  final Kind kind;
  final String text;
  const Line(this.kind, this.text);
  Map<String, Object> toJson() => {'k': kind.name, 't': text};
}

class Block {
  /// DO condition code, e.g. `D` (Requiem only), `nD`, `S` (solemn), `R`
  /// (low Mass), `SnD`, `&Introibo` (DO function), or null.
  final String? when;
  final List<Line> lines;

  /// Translation blocks only: sentence alignment with the Latin block, as
  /// (Latin spoken lines, translation spoken lines) pairs in order.
  List<(int, int)>? align;

  /// Propers: the number of lines at the end that are the prayer's
  /// conclusion ("Per Dominum..." and Amen), which commemorations leave out.
  int? conclusion;

  /// Where a text not taken from DO comes from (a Bible), for the reader.
  String? source;

  Block(this.when) : lines = [];
  Map<String, Object?> toJson() => {
    if (when != null) 'when': when,
    'lines': lines.map((l) => l.toJson()).toList(),
    if (align != null)
      'align': [
        for (final (a, b) in align!) [a, b],
      ],
    if (conclusion != null) 'conclusion': conclusion,
    if (source != null) 'source': source,
  };
}

class Section {
  final String title;

  /// Condition for the heading: a `!*COND` line directly before the `#`
  /// heading (e.g. the solemn incensation, the three Gospel forms). The
  /// first block gets the same condition; later blocks are unaffected.
  final String? when;
  final List<Block> blocks = [];
  Section(this.title, [this.when]);
}
