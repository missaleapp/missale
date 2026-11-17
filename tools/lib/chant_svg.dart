/// A score as dvisvgm draws it from Gregorio's DVI output, made ready for
/// the app: drawn in `currentColor` (the themes recolour it), its width from
/// the glyphs' ink, and the vertical band of each system (line of music),
/// so that the app draws and paginates it line by line.
///
/// In dvisvgm's SVG the staff lines are `<rect>`s (four long ones per
/// staff), glyphs `<use x y>` of shared `<defs>`. A glyph of the notes'
/// font (the font most of whose glyphs sit on the staves) belongs to the
/// nearest staff; words and initials to the staff above them.
library;

import 'dart:math';

class ChantSvg {
  ChantSvg(this.svg, this.width, this.height, this.systems);

  /// The score, its viewBox from 0, 0 to [width], [height].
  final String svg;
  final double width, height;

  /// Each system's band: its top and height, in the viewBox's units.
  final List<(double, double)> systems;
}

/// The glyphs of all the scores, each outline once: a score keeps only the
/// placements of its glyphs (`<use>`), by the ids of this table, and the app
/// puts the outlines it uses in its `<defs>` when it draws it (`chant.json`:
/// `glyphs`). There are only a couple of hundred: the neumes and the
/// letters of one font.
class GlyphTable {
  final _ids = <String, String>{}; // the glyph's content -> its id
  final elements = <String, String>{}; // id -> its element, for <defs>

  /// [svg]'s glyphs moved into the table: the score without its `<defs>`,
  /// its `<use>`s pointing at the table's ids.
  String share(String svg, [void Function(String id)? undefined]) {
    final defs = RegExp(r'<defs>(.*?)</defs>', dotAll: true).firstMatch(svg);
    if (defs == null) return svg;
    final local = <String, String>{}; // the page's id -> the table's
    final elementOf = <String, String>{
      for (final m in RegExp(
        r"<(?:path|use) id='([^']+)'[^>]*/>",
      ).allMatches(defs[1]!))
        m[1]!: m[0]!,
    };
    String idOf(String pageId) {
      final known = local[pageId];
      if (known != null) return known;
      final e = elementOf[pageId];
      if (e == null) return '';
      final a = _attrs(e);
      final ref = a['xlink:href'];
      // A glyph is its outline, or a reference to one with its transform.
      final content = ref != null
          ? 'u ${idOf(ref.substring(1))} ${a['transform'] ?? ''}'
          : 'p ${a['d']}';
      final id = _ids.putIfAbsent(content, () {
        final id = _shortId(_ids.length);
        elements[id] = ref != null
            ? "<use id='$id' xlink:href='#${idOf(ref.substring(1))}'"
                  "${a['transform'] == null ? '' : " transform='${a['transform']}'"}/>"
            : "<path id='$id' d='${a['d']}'/>";
        return id;
      });
      return local[pageId] = id;
    }

    // A glyph dvisvgm could not draw (no outline in its font) is left out.
    final body = svg.replaceRange(defs.start, defs.end, '').replaceAllMapped(
      RegExp(r"<use [^>]*xlink:href='#([^']+)'[^>]*/>"),
      (m) {
        final id = idOf(m[1]!);
        if (id.isEmpty) {
          undefined?.call(m[1]!);
          return '';
        }
        return m[0]!.replaceFirst("#${m[1]}'", "#$id'");
      },
    );
    return body;
  }
}

/// Ids a, b, ... z, A ... Z, aa, ab ...: short, as a score names thousands.
String _shortId(int n) {
  const letters = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';
  var s = '';
  do {
    s = letters[n % letters.length] + s;
    n = n ~/ letters.length - 1;
  } while (n >= 0);
  return s;
}

final _attr = RegExp(r"(\w[\w:-]*)='([^']*)'");
Map<String, String> _attrs(String tag) => {
  for (final m in _attr.allMatches(tag)) m[1]!: m[2]!,
};

/// [svg] (one page of dvisvgm's output) for the app.
ChantSvg prepareChantSvg(String svg) {
  final defsMatch = RegExp(r'<defs>(.*?)</defs>', dotAll: true).firstMatch(svg);
  final defs = <String, String>{};
  for (final m in RegExp(
    r"<(path|use) id='([^']+)'[^>]*/>",
  ).allMatches(defsMatch?[1] ?? '')) {
    defs[m[2]!] = m[0]!;
  }
  final body = defsMatch == null ? svg : svg.substring(defsMatch.end);
  final uses = [
    for (final m in RegExp(r'<use [^>]*/>').allMatches(body)) m[0]!,
  ];
  final rects = [
    for (final m in RegExp(r'<rect [^>]*/>').allMatches(body)) m[0]!,
  ];
  final rs = [for (final r in rects) _attrs(r)];
  if (rs.isEmpty) throw const FormatException('no staff lines');
  double num(Map<String, String> a, String k) => double.parse(a[k] ?? '0');

  // Staves: the 4-line groups of the long rects.
  final maxW = rs.map((a) => num(a, 'width')).reduce(max);
  final lines = [
    for (final a in rs)
      if (num(a, 'width') > maxW * 0.5) num(a, 'y'),
  ]..sort();
  final staves = [
    for (var i = 0; i + 3 < lines.length; i += 4) (lines[i], lines[i + 3]),
  ];
  int nearest(double y) {
    var best = 0;
    var d = double.infinity;
    for (var i = 0; i < staves.length; i++) {
      final (top, bottom) = staves[i];
      final dist = y < top ? top - y : (y > bottom ? y - bottom : 0.0);
      if (dist < d) {
        d = dist;
        best = i;
      }
    }
    return best;
  }

  int above(double y) {
    var s = 0;
    for (var i = 0; i < staves.length; i++) {
      if (staves[i].$1 <= y) s = i;
    }
    return s;
  }

  // The notes' font: most of its glyphs sit on the staves.
  String font(String href) => href.substring(1).split('-').first;
  final on = <String, int>{}, all = <String, int>{};
  for (final u in uses) {
    final a = _attrs(u);
    final f = font(a['xlink:href']!);
    final y = num(a, 'y');
    final (top, bottom) = staves[nearest(y)];
    all.update(f, (n) => n + 1, ifAbsent: () => 1);
    if (y >= top - 1 && y <= bottom + 1) {
      on.update(f, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  final noteFonts = {
    for (final f in all.keys)
      if ((on[f] ?? 0) > all[f]! / 2) f,
  };

  // Words belong to the staff above them; a label over a staff (`Schola`,
  // `Choir`), below the words of the line above, to that staff. The words
  // are the font most of the other glyphs are in; [words] holds the lowest
  // baseline of each line's words.
  final textCount = <String, int>{
    for (final f in all.keys)
      if (!noteFonts.contains(f)) f: all[f]!,
  };
  final wordFont = textCount.isEmpty
      ? null
      : (textCount.entries.toList()..sort((a, b) => b.value - a.value))
            .first
            .key;
  final words = List<double?>.filled(staves.length, null);
  for (final u in uses) {
    final a = _attrs(u);
    if (font(a['xlink:href']!) != wordFont) continue;
    final y = num(a, 'y'), s = above(y);
    words[s] = max(words[s] ?? y, y);
  }
  int textStaff(double y) {
    final s = above(y);
    if (s + 1 >= staves.length || words[s] == null) return s;
    return y > words[s]! + 1 && y < staves[s + 1].$1 ? s + 1 : s;
  }

  // The glyphs' ink, from their outlines (dvisvgm's box is the fonts'
  // character boxes: the custos at a line's end sticks out of it).
  final inkX = <String, (double, double)>{};
  final inkY = <String, (double, double)>{};
  void inkOf(String id) {
    if (inkX.containsKey(id)) return;
    final d = defs[id];
    if (d == null) {
      inkX[id] = inkY[id] = (0, 0);
      return;
    }
    final a = _attrs(d);
    final ref = a['xlink:href'];
    if (ref != null) {
      inkOf(ref.substring(1));
      final s =
          double.tryParse(
            RegExp(r'scale\(([\d.]+)').firstMatch(a['transform'] ?? '')?[1] ??
                '1',
          ) ??
          1;
      final (ax, bx) = inkX[ref.substring(1)]!;
      final (ay, by) = inkY[ref.substring(1)]!;
      inkX[id] = (ax * s, bx * s);
      inkY[id] = (ay * s, by * s);
      return;
    }
    final xs = <double>[], ys = <double>[];
    for (final m in RegExp(
      r'([MLCQSTHVZ])([^MLCQSTHVZ]*)',
      caseSensitive: false,
    ).allMatches(a['d'] ?? '')) {
      final n = [
        for (final v in RegExp(r'-?\d*\.?\d+').allMatches(m[2]!))
          double.parse(v[0]!),
      ];
      switch (m[1]!.toUpperCase()) {
        case 'H':
          xs.addAll(n);
        case 'V':
          ys.addAll(n);
        case 'Z':
          break;
        default:
          for (var k = 0; k + 1 < n.length; k += 2) {
            xs.add(n[k]);
            ys.add(n[k + 1]);
          }
      }
    }
    inkX[id] = xs.isEmpty ? (0, 0) : (xs.reduce(min), xs.reduce(max));
    inkY[id] = ys.isEmpty ? (0, 0) : (ys.reduce(min), ys.reduce(max));
  }

  final top = [for (final s in staves) s.$1];
  final bottom = [for (final s in staves) s.$2];
  var left = double.infinity, right = -double.infinity;
  for (final u in uses) {
    final a = _attrs(u);
    final id = a['xlink:href']!.substring(1);
    inkOf(id);
    final x = num(a, 'x'), y = num(a, 'y');
    final s = noteFonts.contains(font(a['xlink:href']!))
        ? nearest(y)
        : textStaff(y);
    top[s] = min(top[s], y + inkY[id]!.$1);
    bottom[s] = max(bottom[s], y + inkY[id]!.$2);
    left = min(left, x + inkX[id]!.$1);
    right = max(right, x + inkX[id]!.$2);
  }
  for (final a in rs) {
    final y = num(a, 'y');
    final s = nearest(y);
    top[s] = min(top[s], y);
    bottom[s] = max(bottom[s], y + num(a, 'height'));
    left = min(left, num(a, 'x'));
    right = max(right, num(a, 'x') + num(a, 'width'));
  }
  // A little space round the ink: after the custos, so it never sits
  // against the edge; between systems, halfway into the gap.
  const pad = 2.0, after = 4.0;
  final x0 = left - pad, width = right - left + pad + after;
  final bands = <(double, double)>[];
  for (var i = 0; i < staves.length; i++) {
    final from = i == 0 ? top[i] - pad : (bottom[i - 1] + top[i]) / 2;
    final to = i == staves.length - 1
        ? bottom[i] + pad
        : (bottom[i] + top[i + 1]) / 2;
    bands.add((from, to - from));
  }
  final y0 = bands.first.$1;
  final height = bands.last.$1 + bands.last.$2 - y0;
  String f(double v) => v.toStringAsFixed(2);
  final out =
      "<svg xmlns='http://www.w3.org/2000/svg' "
      "xmlns:xlink='http://www.w3.org/1999/xlink' "
      "viewBox='${f(x0)} ${f(y0)} ${f(width)} ${f(height)}' "
      "fill='currentColor'>"
      '${defsMatch?[0] ?? ''}'
      '${[...rects, ...uses].join()}'
      '</svg>';
  return ChantSvg(out, width, height, [
    for (final (t, h) in bands) (double.parse(f(t - y0)), double.parse(f(h))),
  ]);
}

/// The glyphs of [page] (dvisvgm's) whose outline differs in [shared] (the
/// same score after [GlyphTable.share], drawn with [table]'s elements): each
/// glyph, found by its position, must resolve to the same outline and
/// transforms. Empty when the sharing kept every glyph.
List<String> sharedGlyphErrors(
  String page,
  String shared,
  Map<String, String> table,
) {
  final defs = RegExp(r'<defs>.*?</defs>', dotAll: true);
  String resolve(Map<String, String> elements, String id) {
    final e = elements[id];
    if (e == null) return '?';
    final a = _attrs(e);
    final ref = a['xlink:href'];
    return ref == null
        ? 'd=${a['d']}'
        : '${a['transform'] ?? ''}>${resolve(elements, ref.substring(1))}';
  }

  Map<String, String> glyphs(String svg, Map<String, String> elements) => {
    for (final m in RegExp(
      r"<use [^>]*/>",
    ).allMatches(svg.replaceFirst(defs, '')))
      if (_attrs(m[0]!) case {
        'x': final x,
        'y': final y,
        'xlink:href': final h,
      })
        '$x,$y': resolve(elements, h.substring(1)),
  };
  final own = {
    for (final m in RegExp(
      r"<(?:path|use) id='([^']+)'[^>]*/>",
    ).allMatches(defs.firstMatch(page)?[0] ?? ''))
      m[1]!: m[0]!,
  };
  final before = glyphs(page, own), after = glyphs(shared, table);
  return [
    for (final MapEntry(:key, :value) in after.entries)
      if (before[key] != value) key,
  ];
}

/// A score as the app stores it (`ID[.s].n|w.score`): [svg] (prepared and
/// shared: only `<rect>`s and `<use>`s of the table's glyphs) as text, about
/// a quarter of the SVG's size. The first line is the viewBox; then a line
/// per staff-line rect, `dx dy width height`; an empty line; a line per
/// glyph, `id dx dy`. Numbers are hundredths of the viewBox's units, x and y
/// as steps from the previous rect or glyph (so they stay short).
String compactScore(String svg) {
  final view = RegExp(r"viewBox='([^']*)'").firstMatch(svg);
  if (view == null) throw const FormatException('no viewBox');
  final body = svg.substring(svg.indexOf('>') + 1, svg.lastIndexOf('</svg>'));
  final rects = <String>[], glyphs = <String>[];
  int q(String? v) => (double.parse(v ?? '0') * 100).round();
  var rx = 0, ry = 0, gx = 0, gy = 0;
  for (final m in RegExp(r'<(\w+) [^>]*/>|\S').allMatches(body)) {
    final a = _attrs(m[0]!);
    final x = q(a['x']), y = q(a['y']);
    switch (m[1]) {
      case 'rect':
        rects.add('${x - rx} ${y - ry} ${q(a['width'])} ${q(a['height'])}');
        (rx, ry) = (x, y);
      case 'use':
        glyphs.add('${a['xlink:href']!.substring(1)} ${x - gx} ${y - gy}');
        (gx, gy) = (x, y);
      default:
        throw FormatException('not a rect or a glyph: ${m[0]}');
    }
  }
  return [view[1], ...rects, '', ...glyphs, ''].join('\n');
}
