/// A two-column hand missal scanned with OCR (hOCR: every word with its
/// position on the page), turned into the text `missal_fill.dart` reads:
/// a heading, the Latin, the translation in [brackets].
///
/// The OCR's own lines often run across both columns, so the page is
/// rebuilt from the words: the gutter between the columns is where the
/// fewest words lie; words are grouped into rows by height; a row that
/// crosses the gutter is a heading or rubric across the page. Between such
/// rows, each column holds one paragraph; which is Latin and which the
/// translation is told by the text itself, as the side changes from page to
/// page. A paragraph cut by the page end continues on the next page.
library;

import 'dart:math';

class _Word {
  _Word(this.x0, this.y0, this.x1, this.y1, this.text);
  final int x0, y0, x1, y1;
  final String text;
  double get yc => (y0 + y1) / 2;
}

class _Page {
  _Page(this.width, this.height);
  final int width, height;
  final words = <_Word>[];
}

final _pageRe = RegExp(r'class="ocr_page"[^>]*?bbox 0 0 (\d+) (\d+)');
final _wordRe = RegExp(
  r'class="ocrx_word"[^>]*?title="bbox (\d+) (\d+) (\d+) (\d+)[^"]*"[^>]*>([^<]*)<',
);

String _unescape(String s) => s
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#x27;', "'")
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>');

List<_Page> _pages(String hocr) {
  final pages = <_Page>[];
  for (final line in hocr.split('\n')) {
    final p = _pageRe.firstMatch(line);
    if (p != null) {
      pages.add(_Page(int.parse(p[1]!), int.parse(p[2]!)));
      continue;
    }
    if (pages.isEmpty) continue;
    for (final w in _wordRe.allMatches(line)) {
      final text = _unescape(w[5]!).trim();
      if (text.isEmpty) continue;
      pages.last.words.add(
        _Word(
          int.parse(w[1]!),
          int.parse(w[2]!),
          int.parse(w[3]!),
          int.parse(w[4]!),
          text,
        ),
      );
    }
  }
  return pages;
}

/// The x of the gutter: in the middle third of the page, where the fewest
/// words lie (the middle of the emptiest stretch).
int _gutter(_Page page) {
  final from = page.width * 0.35, to = page.width * 0.65;
  const step = 8;
  final counts = <int>[];
  for (var x = from; x <= to; x += step) {
    counts.add(page.words.where((w) => w.x0 <= x && w.x1 >= x).length);
  }
  final least = counts.reduce(min);
  // The longest run of the least-covered bins.
  var bestStart = 0, bestLen = 0, start = -1;
  for (var i = 0; i <= counts.length; i++) {
    if (i < counts.length && counts[i] == least) {
      if (start < 0) start = i;
    } else if (start >= 0) {
      if (i - start > bestLen) (bestStart, bestLen) = (start, i - start);
      start = -1;
    }
  }
  return (from + (bestStart + bestLen / 2) * step).round();
}

/// Kinds of part, from the heading row ("Introit. Ps. 24, 1-3", "Prayer").
String? _heading(String row) {
  final w = row.toLowerCase().replaceAll(RegExp('[^a-z ]'), ' ').trim();
  for (final (prefix, heading) in const [
    ('introit', 'INTROIT'),
    ('prayer', 'COLLECT'),
    ('collect', 'COLLECT'),
    ('epistle', 'EPISTLE'),
    ('lesson', 'EPISTLE'),
    ('gradual', 'GRADUAL'),
    ('tract', 'TRACT'),
    ('alleluia', 'ALLELUIA'),
    ('sequence', 'SEQUENCE'),
    ('gospel', 'GOSPEL'),
    ('offertory', 'OFFERTORY'),
    ('secret', 'SECRET'),
    ('communion', 'COMMUNION'),
    ('postcommunion', 'POSTCOMMUNION'),
    ('post communion', 'POSTCOMMUNION'),
  ]) {
    if (w.startsWith(prefix) && w.length < prefix.length + 40) return heading;
  }
  return null;
}

/// Running heads and page numbers: short, in capitals or digits.
bool _runningHead(String s) {
  final letters = s.replaceAll(RegExp(r'[^A-Za-z]'), '');
  if (letters.isEmpty) return true;
  final upper = letters.replaceAll(RegExp('[^A-Z]'), '').length;
  return upper / letters.length > 0.8 && letters.length >= 6 || s == 'Google';
}

/// Marks the large initial of a paragraph in the rebuilt text, until
/// [restoreInitial] decides what it was.
const initialMark = '\u0001';

enum _Side { left, right, across }

/// One line of one column (or across the gutter), words in reading order.
class _Line {
  _Line(this.side, this.words, this.y);
  final _Side side;
  final List<_Word> words;

  /// Where the line is: its words' middle, or the top of a large initial.
  final double y;
  String get text => words.map((w) => w.text).join(' ');
}

/// The rows of a page, top to bottom: each the lines of the two columns
/// (or across) at the same height. Each column's lines are found on their
/// own, as the two columns' lines are seldom at quite the same height: a
/// line is cut where a word is lower than the line's words so far.
List<List<_Line>> _rows(List<_Word> words, int gutter, int lineHeight) {
  final lines = <_Line>[];
  for (final side in _Side.values) {
    final mine = [
      for (final w in words)
        if (_sideOf(w, gutter) == side) w,
    ]..sort((a, b) => a.yc.compareTo(b.yc));
    // A large initial spans two or three lines: it goes before the first.
    bool initial(_Word w) =>
        w.y1 - w.y0 > lineHeight * 1.7 && w.text.length <= 3;
    var current = <_Word>[];
    var sum = 0.0;
    void close() {
      if (current.isEmpty) return;
      lines.add(
        _Line(
          side,
          current..sort((a, b) => a.x0.compareTo(b.x0)),
          sum / current.length,
        ),
      );
      current = [];
      sum = 0;
    }

    for (final w in mine) {
      if (initial(w)) {
        lines.add(
          _Line(side, [
            _Word(w.x0, w.y0, w.x1, w.y1, '$initialMark${w.text}'),
          ], w.y0.toDouble()),
        );
        continue;
      }
      if (current.isNotEmpty && w.yc - sum / current.length > lineHeight / 2) {
        close();
      }
      current.add(w);
      sum += w.yc;
    }
    close();
  }
  lines.sort((a, b) => a.y.compareTo(b.y));
  // Lines of the two columns at about the same height make one row.
  final rows = <List<_Line>>[];
  for (final l in lines) {
    if (rows.isNotEmpty && l.y - rows.last.first.y < lineHeight * 0.6) {
      rows.last.add(l);
    } else {
      rows.add([l]);
    }
  }
  return rows;
}

_Side _sideOf(_Word w, int gutter) => w.x1 <= gutter + 4
    ? _Side.left
    : w.x0 >= gutter - 4
    ? _Side.right
    : _Side.across;

/// Converts hOCR to the missal text `parseMissal` reads.
String hocrToMissalText(String hocr) {
  final out = StringBuffer();
  var heading = 'OTHER';
  final latin = StringBuffer(), english = StringBuffer();

  void emit() {
    final la = latin.toString().trim(), en = english.toString().trim();
    if (la.isNotEmpty && en.isNotEmpty) {
      out
        ..writeln(heading)
        ..writeln(
          la.replaceAll(initialMark, '').replaceAll(RegExp(r'\s+'), ' '),
        )
        ..writeln()
        ..writeln('         [${_cleanTranslation(en)}]')
        ..writeln();
    }
    latin.clear();
    english.clear();
  }

  for (final page in _pages(hocr)) {
    if (page.words.isEmpty) continue;
    final gutter = _gutter(page);
    // The scanner's watermark is not text.
    final words = [
      for (final w in page.words)
        if (w.text != 'Google') w,
    ]..sort((a, b) => a.yc.compareTo(b.yc));
    if (words.isEmpty) continue;
    final heights = [for (final w in words) w.y1 - w.y0]..sort();
    final lineHeight = heights[heights.length ~/ 2];
    final rows = _rows(words, gutter, lineHeight);

    final left = <String>[], right = <String>[];
    double? lastY;
    void closeBlock({required bool paragraphEnds}) {
      final l = left.join(' ').trim(), r = right.join(' ').trim();
      if (l.isNotEmpty && r.isNotEmpty) {
        // Side by side, the more English column is the translation (even a
        // short last line such as "of youth.").
        final leftIsEnglish = _englishness(l) >= _englishness(r);
        (leftIsEnglish ? english : latin).write(' $l');
        (leftIsEnglish ? latin : english).write(' $r');
      } else if (l.isNotEmpty || r.isNotEmpty) {
        final side = l.isNotEmpty ? l : r;
        (_englishness(side) > 0 ? english : latin).write(' $side');
      }
      left.clear();
      right.clear();
      if (paragraphEnds) emit();
    }

    for (final lines in rows) {
      final row = [for (final l in lines) ...l.words]
        ..sort((a, b) => a.x0.compareTo(b.x0));
      final text = row.map((w) => w.text).join(' ');
      final top = row.first.yc < page.height * 0.12;
      // Across the page: a word over the gutter, or a short centred row (a
      // heading such as "Introit. 3 Kings 4, 29" has a gap at the gutter).
      final x0 = row.first.x0, x1 = row.map((w) => w.x1).reduce(max);
      final centred =
          x0 < gutter &&
          x1 > gutter &&
          x1 - x0 < page.width * 0.55 &&
          ((x0 + x1) / 2 - gutter).abs() < page.width * 0.08;
      final crosses =
          centred || row.any((w) => w.x0 < gutter - 4 && w.x1 > gutter + 4);
      if (crosses) {
        if (top && _runningHead(text)) continue;
        closeBlock(paragraphEnds: true);
        heading = _heading(text) ?? heading;
        lastY = row.first.yc;
        continue;
      }
      // A wide gap between rows ends a paragraph.
      if (lastY != null && row.first.yc - lastY > lineHeight * 2.6) {
        closeBlock(paragraphEnds: true);
      }
      lastY = row.first.yc;
      String side(_Side s) => [
        for (final l in lines)
          if (l.side == s) l.text,
      ].join(' ');
      final l = side(_Side.left), r = side(_Side.right);
      if (l.isNotEmpty && !(top && _runningHead(l))) left.add(l);
      if (r.isNotEmpty && !(top && _runningHead(r))) right.add(r);
    }
    // The page ends; the paragraph may go on overleaf.
    closeBlock(paragraphEnds: false);
  }
  emit();
  return out.toString().replaceAllMapped(
    RegExp(r'(\w)- (\w)'),
    (m) => '${m[1]}${m[2]}',
  );
}

/// The large initial of a translation is often lost or misread by the OCR
/// ("ND God gave" for "AND God gave", "N THY" for "IN THY", "cop, Who" for
/// "O God, Who"), and the first words are set in capitals: restore the
/// initial and write those words in ordinary case.
String restoreInitial(String s) {
  // A lone capital before an ordinary word is a stray from the other
  // column's initial ("N Continuation"); before a word in capitals it is a
  // lost initial ("N THY" for "IN THY").
  s = s.replaceFirst(RegExp(r'^[B-HJ-NP-Z] (?=[A-Z][a-z])'), '');
  // The large initial, read on its own (marked by hocrToMissalText): a
  // capital joins the rest of its word ("M ost" → "Most"); "O", "A", "I"
  // are words; anything else was misread ("Xd ost") and goes, leaving the
  // word without its initial, which the repair may find.
  final mark = RegExp('^$initialMark(\\S*)\\s*').firstMatch(s);
  if (mark != null) {
    final t = mark[1]!, rest = s.substring(mark.end);
    if (const {'O', 'A', 'I'}.contains(t)) {
      // "O cop," is "O GOD," with the capitals misread.
      s = rest.startsWith(RegExp(r'cop\b')) ? rest : '$t $rest';
    } else if (RegExp(r'^[A-Z]$').hasMatch(t) &&
        rest.startsWith(RegExp('[a-z]'))) {
      return '$t$rest';
    } else {
      s = rest;
    }
  }
  s = s.replaceAll(initialMark, '');
  if (s.startsWith(RegExp(r'cop,?\s'))) {
    return s.replaceFirst(RegExp(r'^cop'), 'O God');
  }
  final caps = RegExp(r"^((?:[A-Z]+'?[A-Z]*\b[,;:]?\s*)+)").firstMatch(s);
  if (caps == null) return s;
  final words = caps[1]!.trim().split(RegExp(r'\s+'));
  final first = words.first.replaceAll(RegExp(r'[,;:]$'), '');
  for (final w in _initials) {
    // "O", "A" and "I" are words, not what is left of one; so is "HE" when
    // the capitals end with it ("HE shall rule"; a lost T leaves "HE LORD").
    if (const {'O', 'A', 'I'}.contains(first)) break;
    if (words.length == 1 &&
        const {
          'HE',
          'WE',
          'ME',
          'MY',
          'BE',
          'BY',
          'IN',
          'ON',
          'TO',
          'SO',
          'AS',
          'IT',
          'IS',
        }.contains(first)) {
      break;
    }
    if (w.length == first.length + 1 && w.substring(1) == first) {
      words[0] = words.first.replaceFirst(first, w);
      break;
    }
  }
  String cased(String w) =>
      w.length == 1 || w == 'I' ? w : w[0] + w.substring(1).toLowerCase();
  // Divine names and pronouns keep their capital, as the book writes them.
  return '${words.map(cased).join(' ')} ${s.substring(caps[1]!.length)}'.trim();
}

const _initials = [
  'AND',
  'ALMIGHTY',
  'GRANT',
  'WE',
  'BEHOLD',
  'LET',
  'MAY',
  'BLESSED',
  'THE',
  'LORD',
  'GOD',
  'ALL',
  'HEAR',
  'REJOICE',
  'COME',
  'SING',
  'GIVE',
  'PROTECT',
  'RECEIVE',
  'BRETHREN',
  'DEARLY',
  'IN',
  'AT',
  'THOU',
  'THY',
  'HAVING',
  'BEING',
  'KEEP',
  'LOOK',
  'TO',
  'BE',
  'SAVE',
  'PRAISE',
  'O',
  'GLORY',
  'JUDGE',
  'DELIVER',
  'POUR',
  'STIR',
  'DIRECT',
  'SANCTIFY',
  'BY',
  'ACCEPT',
  'BESTOW',
  'ASSIST',
  'CAUSE',
  'DEFEND',
  'FILL',
  'GRACIOUSLY',
  'HAVE',
  'MERCIFULLY',
  'NOURISHED',
  'PURIFY',
  'REFRESHED',
  'STRENGTHEN',
  'THROUGH',
  'UNTO',
  'WHO',
  'WITH',
  'YE',
  'MY',
  'OUR',
  'OF',
  'FOR',
  'SEE',
];

/// A translation as the OCR gives it, tidied: the book's cross-references
/// ("Kyrie, page 761"), ℣ read as "Y", and the initial capitals lost at the
/// start and after a reading's title ("Lesson from... RETHREN").
String _cleanTranslation(String s) {
  var t = s
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(
        RegExp(r'(\b(Kyrie|Gloria|Credo)\b,?\s*)?\bpage \d+[;,.]?'),
        '',
      )
      .replaceAll(RegExp(r'(?<=[\s.])Y\.?(?=\s)'), ' V.');
  t = restoreInitial(t.trim());
  final title = RegExp(
    r'^((?:\S{1,3}\s+)?(?:Lesson|Continuation|Beginning|Sequel)[^.]*\.\s*)(.*)$',
  ).firstMatch(t);
  if (title != null) t = '${title[1]}${restoreInitial(title[2]!)}';
  return t.replaceAll(initialMark, '').replaceAll(RegExp(r'\s+'), ' ').trim();
}

const _englishWords = {
  'the',
  'and',
  'of',
  'to',
  'thy',
  'thou',
  'thee',
  'which',
  'with',
  'that',
  'is',
  'be',
  'unto',
  'his',
  'who',
  'we',
  'our',
  'us',
  'he',
  'they',
  'him',
  'may',
  'all',
  'by',
  'for',
  'from',
  'hath',
  'have',
  'shall',
  'this',
  'o',
};

/// How English a text looks: English words per word, less Latin accents
/// (á é í ó ú ǽ) per word.
double _englishness(String s) {
  final words = RegExp(
    r"[A-Za-zÀ-ÿǽæœ]+",
  ).allMatches(s).map((m) => m[0]!.toLowerCase()).toList();
  if (words.isEmpty) return 0;
  final english = words.where(_englishWords.contains).length;
  final accents = RegExp('[áéíóúǽ]').allMatches(s).length;
  return (english - accents) / words.length;
}
