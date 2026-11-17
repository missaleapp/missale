/// Sentence alignment between the Latin and a translation (Gale & Church,
/// "A Program for Aligning Sentences in Bilingual Corpora", 1993).
///
/// Translations in Divinum Officium usually have one line per Latin line,
/// but some split a long prayer in two or three (the Portuguese Confiteor)
/// or join lines (the English Creed). Aligning by length, plus who speaks,
/// pairs them as "beads": (Latin lines, translation lines).
library;

import 'dart:math';

import 'do_parser.dart';

typedef Bead = (int latin, int other);

/// Allowed bead shapes and their prior probabilities.
const _beads = <Bead, double>{
  (1, 1): 0.89,
  (1, 0): 0.005,
  (0, 1): 0.005,
  (2, 1): 0.045,
  (1, 2): 0.045,
  (2, 2): 0.011,
  (3, 1): 0.004,
  (1, 3): 0.004,
  (4, 1): 0.001,
  (1, 4): 0.001,
};

/// With `verses`: a hymn the Latin has in one line, a translation in a line
/// per verse (the French Gloria and Credo in the Ordinary). Not in the
/// Propers, where a reading's verses would pair with the wrong lines.
const _verseBeads = <Bead, double>{
  (1, 5): 0.0005,
  (1, 6): 0.0005,
  (1, 7): 0.0005,
  (1, 8): 0.0005,
};

/// Variance of the length difference per Latin character (Gale & Church).
const _s2 = 6.8;

/// Cost added when the two sides of a bead are spoken by different parties.
const _speakerPenalty = 6.0;

/// Text length without inline rubrics, which differ freely between languages.
int textLength(Line l) => l.text.replaceAll(_inlineRubric, '').length;

final _inlineRubric = RegExp(
  '$inlineRubricOpen[^$inlineRubricClose]*$inlineRubricClose',
);

/// Which side speaks: the priest's (P) or the server's/people's (R).
/// As a bit (P 1, R 2; 0 for neither), so a run of lines' sides is an or.
int _side(Kind k) => switch (k) {
  Kind.priest || Kind.versicle || Kind.deacon => 1,
  Kind.server || Kind.response || Kind.all => 2,
  _ => 0,
};

double _normalCdf(double x) {
  // Abramowitz & Stegun 26.2.17.
  final t = 1 / (1 + 0.2316419 * x.abs());
  final d = 0.3989423 * exp(-x * x / 2);
  final p =
      d *
      t *
      (0.3193815 +
          t * (-0.3565638 + t * (1.781478 + t * (-1.821256 + t * 1.330274))));
  return x >= 0 ? 1 - p : p;
}

/// How unlikely it is that texts of these lengths translate each other
/// (negative log probability; above ~7 is suspicious).
double lengthCost(int l1, int l2, double ratio) {
  if (l1 == 0 && l2 == 0) return 0;
  final mean = max((l1 + l2 / ratio) / 2, 1.0);
  final z = (l2 - l1 * ratio) / sqrt(mean * _s2);
  final p = 2 * (1 - _normalCdf(z.abs()));
  return -log(max(p, 1e-12));
}

/// Aligns the spoken lines [la] and [tr]; [ratio] is the translation's
/// average length per Latin character; [verses] allows a Latin line to pair
/// with up to eight lines of the translation.
List<Bead> alignLines(
  List<Line> la,
  List<Line> tr,
  double ratio, {
  bool verses = false,
}) {
  final shapes = verses ? {..._beads, ..._verseBeads} : _beads;
  final n = la.length, m = tr.length;
  // Lengths as prefix sums, sides per line: each cell of the table looks
  // at runs of up to eight lines.
  List<int> sums(List<Line> ls) {
    final s = List.filled(ls.length + 1, 0);
    for (var k = 0; k < ls.length; k++) {
      s[k + 1] = s[k] + textLength(ls[k]);
    }
    return s;
  }

  final lenA = sums(la), lenB = sums(tr);
  final sideA = [for (final l in la) _side(l.kind)];
  final sideB = [for (final l in tr) _side(l.kind)];
  int sides(List<int> s, int from, int to) {
    var bits = 0;
    for (var k = from; k < to; k++) {
      bits |= s[k];
    }
    return bits;
  }

  const inf = double.infinity;
  final cost = List.generate(n + 1, (_) => List.filled(m + 1, inf));
  final back = List.generate(n + 1, (_) => List<Bead?>.filled(m + 1, null));
  cost[0][0] = 0;
  for (var i = 0; i <= n; i++) {
    for (var j = 0; j <= m; j++) {
      if (cost[i][j] == inf) continue;
      for (final MapEntry(key: bead, value: prior) in shapes.entries) {
        final (a, b) = bead;
        if (i + a > n || j + b > m) continue;
        var c =
            cost[i][j] -
            log(prior) +
            lengthCost(lenA[i + a] - lenA[i], lenB[j + b] - lenB[j], ratio);
        final sa = sides(sideA, i, i + a), sb = sides(sideB, j, j + b);
        if (sa != 0 && sb != 0 && sa != sb) c += _speakerPenalty;
        if (c < cost[i + a][j + b]) {
          cost[i + a][j + b] = c;
          back[i + a][j + b] = bead;
        }
      }
    }
  }
  final beads = <Bead>[];
  var i = n, j = m;
  while (i > 0 || j > 0) {
    final bead = back[i][j]!;
    i -= bead.$1;
    j -= bead.$2;
    // A 2:2 bead whose halves match one-to-one is two 1:1 beads; it only
    // won because of a speaker-label disagreement in the source.
    if (bead == (2, 2) &&
        lengthCost(lenA[i + 1] - lenA[i], lenB[j + 1] - lenB[j], ratio) < 2.5 &&
        lengthCost(
              lenA[i + 2] - lenA[i + 1],
              lenB[j + 2] - lenB[j + 1],
              ratio,
            ) <
            2.5) {
      beads
        ..add((1, 1))
        ..add((1, 1));
    } else {
      beads.add(bead);
    }
  }
  return beads.reversed.toList();
}
