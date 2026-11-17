/// Pairs each translation block with its Latin block sentence by sentence
/// (see `align.dart`), and reports alignments worth a human look.
library;

import 'align.dart';
import 'do_parser.dart';

List<Line> spokenLines(Block b) => [
  for (final l in b.lines)
    if (l.kind.isSpoken) l,
];

/// Average translation length per Latin character, from block pairs whose
/// spoken lines already correspond one-to-one.
double lengthRatio(Iterable<(Block, Block)> pairs) {
  var l = 0, t = 0;
  for (final (la, tr) in pairs) {
    final a = spokenLines(la), b = spokenLines(tr);
    if (a.length != b.length) continue;
    l += a.fold(0, (s, x) => s + textLength(x));
    t += b.fold(0, (s, x) => s + textLength(x));
  }
  return l == 0 ? 1 : t / l;
}

/// Sets [Block.align] on each translation block of [pairs] (Latin block,
/// translation block). Blocks whose alignment is not all one-to-one, or
/// looks suspicious, are described in [report] under [label]. [verses]: see
/// [alignLines].
void alignBlocks(
  List<(Block, Block)> pairs,
  double ratio, {
  StringBuffer? report,
  String Function(int index)? label,
  bool verses = false,
}) {
  for (final (j, (la, tr)) in pairs.indexed) {
    final a = spokenLines(la), b = spokenLines(tr);
    final beads = alignLines(a, b, ratio, verses: verses);
    tr.align = beads;
    if (report != null &&
        (beads.any((x) => x != (1, 1)) || _suspicious(beads, a, b, ratio))) {
      _describe(report, label?.call(j) ?? 'block $j', beads, a, b);
    }
  }
}

/// A one-to-one pair whose lengths differ too much may be misaligned.
bool _suspicious(List<Bead> beads, List<Line> la, List<Line> tr, double ratio) {
  var a = 0, b = 0;
  for (final (x, y) in beads) {
    if (x == 1 &&
        y == 1 &&
        lengthCost(textLength(la[a]), textLength(tr[b]), ratio) > 7) {
      return true;
    }
    a += x;
    b += y;
  }
  return false;
}

void _describe(
  StringBuffer r,
  String label,
  List<Bead> beads,
  List<Line> la,
  List<Line> tr,
) {
  String cut(String s) => s.length > 60 ? '${s.substring(0, 60)}…' : s;
  r.writeln('-- $label: $beads');
  var a = 0, b = 0;
  for (final (x, y) in beads) {
    r.writeln('  [$x:$y]');
    for (var k = 0; k < x; k++) {
      r.writeln('    LA ${la[a + k].kind.name}: ${cut(la[a + k].text)}');
    }
    for (var k = 0; k < y; k++) {
      r.writeln('    TR ${tr[b + k].kind.name}: ${cut(tr[b + k].text)}');
    }
    a += x;
    b += y;
  }
}
