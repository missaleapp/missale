/// The Ordinary of the Mass, as produced by `tools/bin/import_ordo.dart`.
///
/// Every language file has the same shape (sections -> blocks), so a
/// translation is paired with the Latin by section and block index.
library;

enum LineKind {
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
  separator;

  static LineKind parse(String s) =>
      values.firstWhere((k) => k.name == s, orElse: () => text);

  /// Spoken aloud (as opposed to rubrics, headings and markers).
  bool get isSpoken => switch (this) {
    priest ||
    server ||
    deacon ||
    all ||
    versicle ||
    response ||
    text ||
    antiphon ||
    psalm ||
    consecration => true,
    _ => false,
  };

  /// Said by the server or the people (the answers to follow).
  bool get isPeople => this == server || this == response || this == all;
}

class OrdoLine {
  final LineKind kind;
  final String text;
  const OrdoLine(this.kind, this.text);

  factory OrdoLine.fromJson(Map<String, dynamic> j) =>
      OrdoLine(LineKind.parse(j['k'] as String), j['t'] as String);
}

class OrdoBlock {
  final String? when;
  final List<OrdoLine> lines;

  /// Translation blocks: sentence alignment with the Latin block, as
  /// (Latin spoken lines, translated spoken lines) groups in order.
  final List<(int, int)>? align;

  /// Propers: how many lines at the end are the prayer's conclusion
  /// ("Per Dominum..." and Amen); commemorations leave them out.
  final int? conclusion;

  /// Where a text not taken from Divinum Officium comes from (a Bible).
  final String? source;

  const OrdoBlock(
    this.when,
    this.lines, [
    this.align,
    this.conclusion,
    this.source,
  ]);

  factory OrdoBlock.fromJson(Map<String, dynamic> j) => OrdoBlock(
    j['when'] as String?,
    [
      for (final l in j['lines'] as List)
        OrdoLine.fromJson(l as Map<String, dynamic>),
    ],
    switch (j['align']) {
      final List a => [for (final b in a) ((b as List)[0] as int, b[1] as int)],
      _ => null,
    },
    j['conclusion'] as int?,
    j['source'] as String?,
  );

  /// A block as the Propers' line store keeps it: `{"l": [[kind, text]],
  /// "w": when, "a": align, "c": conclusion, "s": source}`.
  factory OrdoBlock.fromRecord(Map<String, dynamic> r) => OrdoBlock(
    r['w'] as String?,
    [
      for (final l in r['l'] as List)
        OrdoLine(LineKind.parse((l as List)[0] as String), l[1] as String),
    ],
    switch (r['a']) {
      final List a => [for (final b in a) ((b as List)[0] as int, b[1] as int)],
      _ => null,
    },
    r['c'] as int?,
    r['s'] as String?,
  );
}

/// Inline rubrics inside spoken text are written `⟦…⟧` by the importer.
final inlineRubric = RegExp('⟦([^⟧]*)⟧');

class OrdoSection {
  final String title;
  final String? when;
  final List<OrdoBlock> blocks;
  const OrdoSection(this.title, this.when, this.blocks);

  factory OrdoSection.fromJson(Map<String, dynamic> j) =>
      OrdoSection(j['title'] as String, j['when'] as String?, [
        for (final b in j['blocks'] as List)
          OrdoBlock.fromJson(b as Map<String, dynamic>),
      ]);
}

class Ordo {
  final String lang;
  final List<OrdoSection> sections;
  const Ordo(this.lang, this.sections);

  factory Ordo.fromJson(Map<String, dynamic> j) => Ordo(j['lang'] as String, [
    for (final s in j['sections'] as List)
      OrdoSection.fromJson(s as Map<String, dynamic>),
  ]);
}

/// Which form of the Mass is being followed. Decides which conditional
/// blocks of the Ordinary are shown.
enum MassForm { low, solemn, requiem }

/// What a day's Mass decides about the Ordinary (implemented by the
/// calendar's `MassDay`).
abstract interface class DayRubrics {
  bool get gloria;
  bool get credo;

  /// No Psalm Judica at the foot of the altar.
  bool get passiontide;

  /// Whether the day's rule leaves out a part: `LastGospel`, `QuiDixisti`,
  /// `Pax`, `Blessing`.
  bool omits(String part);
}

/// Evaluates a Divinum Officium condition code for [form].
///
/// `D` Requiem, `S` solemn, `R` read (low) Mass, `n` negates the next
/// letter (`nD` = not Requiem; `SnD` = solemn and not Requiem).
/// `&Name` blocks are *skipped* when the DO function returns true (see
/// DO `missa/propers.pl`). Those functions depend on the day's Mass; without
/// a [day] (the Ordinary read on its own) they follow [form] alone.
bool conditionHolds(String? when, MassForm form, [DayRubrics? day]) {
  if (when == null) return true;
  if (when.startsWith('&')) {
    return !_skipFunction(when.substring(1), form, day);
  }
  final requiem = form == MassForm.requiem;
  final solemn = form == MassForm.solemn;
  var negate = false;
  for (final c in when.split('')) {
    if (c == 'n') {
      negate = true;
      continue;
    }
    final v = switch (c) {
      'D' => requiem,
      'S' => solemn,
      'R' => !solemn,
      _ => true,
    };
    if (v == negate) return false;
    negate = false;
  }
  return true;
}

bool _skipFunction(String name, MassForm form, DayRubrics? day) {
  final requiem = form == MassForm.requiem;
  bool omits(String part) => day?.omits(part) ?? false;
  return switch (name) {
    'Introibo' => requiem || (day?.passiontide ?? false),
    'GloriaM' => requiem || !(day?.gloria ?? true),
    'Credo' => requiem || !(day?.credo ?? true),
    'CheckQuiDixisti' => requiem || omits('QuiDixisti'),
    'CheckBlessing' => requiem || omits('Blessing'),
    'CheckPax' => form != MassForm.solemn || requiem || omits('Pax'),
    'CheckUltimaEv' => omits('LastGospel'),
    _ => false, // placeattibi: never omitted
  };
}
