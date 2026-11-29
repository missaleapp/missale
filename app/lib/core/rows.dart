/// Turns a Latin block and its translation into display rows.
///
/// The importer aligns spoken lines sentence by sentence (`OrdoBlock.align`,
/// Gale–Church): usually one Latin line to one translated line, sometimes
/// one to several (the Portuguese Confiteor) or several to one (the
/// blessing). Each such group becomes one [PairRow].
///
/// Rubrics are shown only once, in the "rubric language": the translation
/// when there is one, Latin otherwise.
library;

import 'ordo.dart';

sealed class ReaderRow {
  const ReaderRow();

  /// Latin lines in this row, used to anchor guide cues and silent prayers.
  Iterable<OrdoLine> get latinLines;
}

/// A rubric, heading, separator or proper placeholder, in [lang].
class SingleRow extends ReaderRow {
  const SingleRow(this.line, this.lang, {this.latin});
  final OrdoLine line;
  final String lang;

  /// The Latin counterpart, if known (for anchoring cues on placeholders).
  final OrdoLine? latin;

  @override
  Iterable<OrdoLine> get latinLines => [?latin, if (lang == 'la') line];
}

/// Latin sentence(s) with their translation (empty when Latin only).
class PairRow extends ReaderRow {
  const PairRow(
    this.latin,
    this.other, {
    this.anchor,
    this.times = 1,
    this.alternate,
    this.source,
  });
  final List<OrdoLine> latin, other;

  /// Where the translation comes from when not from Divinum Officium (a
  /// Bible, a hand missal, this missal's own), on the last row of its text:
  /// shown as a small mark after the translation, which names it when
  /// touched.
  final String? source;

  /// How many times the row is said (compact text: see `compactRows`).
  final int times;

  /// Compact text, a repeat said in turns (the Kyrie): the other speaker's
  /// kind.
  final LineKind? alternate;

  /// For a row of the day's Proper: the Ordinary's slot it fills (e.g.
  /// `secreta`), so guide cues and silent prayers anchored there still apply.
  final OrdoLine? anchor;

  @override
  Iterable<OrdoLine> get latinLines => [...latin, ?anchor];
}

List<ReaderRow> buildRows(
  OrdoBlock latin,
  OrdoBlock? other,
  String? otherLang, {
  required bool showRubrics,
  bool translateSpoken = true,
}) {
  bool keep(OrdoLine l) => showRubrics || l.kind != LineKind.rubric;

  if (other == null || otherLang == null) {
    return [
      for (final l in latin.lines.where(keep))
        l.kind.isSpoken ? PairRow([l], const []) : SingleRow(l, 'la'),
    ];
  }

  final ls = latin.lines.where((l) => l.kind.isSpoken).toList();
  final ts = other.lines.where((l) => l.kind.isSpoken).toList();
  final beads =
      _validBeads(other.align, ls.length, ts.length) ??
      [(ls.length, ts.length)];

  // Which bead each translation spoken line belongs to.
  final beadOf = <int>[];
  for (var b = 0; b < beads.length; b++) {
    for (var k = 0; k < beads[b].$2; k++) {
      beadOf.add(b);
    }
  }
  final latinStart = <int>[0];
  final otherStart = <int>[0];
  for (final (a, t) in beads) {
    latinStart.add(latinStart.last + a);
    otherStart.add(otherStart.last + t);
  }
  // With [translateSpoken] off, only the translation's rubrics and headings
  // are shown: the prayers stay in Latin alone.
  PairRow pair(int b) => PairRow(
    ls.sublist(latinStart[b], latinStart[b + 1]),
    translateSpoken
        ? ts.sublist(otherStart[b], otherStart[b + 1])
        : const <OrdoLine>[],
  );

  // Walk the translation so its rubrics stay where it puts them. Beads
  // with no translated line (Latin only) are emitted before the next bead.
  final latinMarkers = latin.lines
      .where((l) => !l.kind.isSpoken && l.kind != LineKind.rubric)
      .iterator;
  final rows = <ReaderRow>[];
  var nextBead = 0, spoken = 0;
  void emitUpTo(int b) {
    for (; nextBead <= b && nextBead < beads.length; nextBead++) {
      rows.add(pair(nextBead));
    }
  }

  for (final l in other.lines.where(keep)) {
    if (l.kind.isSpoken) {
      emitUpTo(beadOf[spoken++]);
    } else if (l.kind == LineKind.rubric) {
      rows.add(SingleRow(l, otherLang));
    } else {
      rows.add(
        SingleRow(
          l,
          otherLang,
          latin: latinMarkers.moveNext() ? latinMarkers.current : null,
        ),
      );
    }
  }
  emitUpTo(beads.length - 1);
  return rows;
}

/// The importer's alignment, if it covers exactly these lines.
List<(int, int)>? _validBeads(List<(int, int)>? beads, int nLatin, int nOther) {
  if (beads == null) return null;
  final a = beads.fold(0, (s, b) => s + b.$1),
      t = beads.fold(0, (s, b) => s + b.$2);
  return a == nLatin && t == nOther ? beads : null;
}
