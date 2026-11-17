/// Latin-German missals of the time (Pachtler's "Meßbuch für das katholische
/// Pfarrkind", Mainz 1863; Schott's "Das Meßbuch der hl. Kirche", Freiburg
/// 1894), as plain OCR: a text file per page, the two columns run together
/// line by line, or one after the other.
///
/// Each line is cut where its Latin ends and its German begins (by the words
/// known in each language), and the two columns are cut at the headings of
/// the Mass's parts; a Latin part is paired with the nearest German part of
/// the same kind.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// Letters as compared in a vocabulary: lower case, Latin's i for j and e
/// for its diphthongs, no accents.
String latinWord(String w) => w
    .toLowerCase()
    .replaceAll(RegExp('[áàâä]'), 'a')
    .replaceAll(RegExp('[éèëê]'), 'e')
    .replaceAll(RegExp('[íìîï]'), 'i')
    .replaceAll(RegExp('[óòôö]'), 'o')
    .replaceAll(RegExp('[úùûü]'), 'u')
    .replaceAll('ý', 'y')
    .replaceAll(RegExp('[ǽæœ]'), 'e')
    .replaceAll('oe', 'e')
    .replaceAll('ae', 'e')
    .replaceAll('j', 'i');

String germanWord(String w) => w.toLowerCase().replaceAll('ſ', 's');

final _word = RegExp(r'\p{L}+', unicode: true);

Iterable<String> wordsOf(String t) => _word.allMatches(t).map((m) => m[0]!);

/// A line of a page, as its two columns.
class BookLine {
  BookLine(this.page, this.latin, this.german);
  final int page;
  final String latin, german;
}

/// A missal of the time, as its OCR reads.
class MissalBook {
  const MissalBook(
    this.source,
    this.pageOffset,
    this.germanHeadings, {
    this.germanOnly = false,
  });

  /// How the reader names it.
  final String source;

  /// The printed page is the scan's less this.
  final int pageOffset;

  /// A part's heading at the start of a German line.
  final Map<Part, RegExp> germanHeadings;

  /// One column, no Latin: a Mass is known by the references of its readings,
  /// and a running head is the page's number alone.
  final bool germanOnly;
}

/// A page's lines without its running head: a number (the page's) and the
/// title beside it, on one line or two.
List<String> withoutHead(
  List<String> lines,
  int printed, {
  bool titled = true,
}) {
  final number = RegExp('(^|\\s)$printed(\\s|\$)');
  // The appendix's pages are numbered in brackets of their own: "[26] ...".
  if (lines.isNotEmpty && RegExp(r'^\[\d+\]').hasMatch(lines.first)) {
    return lines.sublist(1);
  }
  for (var i = 0; i < 3 && i < lines.length; i++) {
    if (!number.hasMatch(lines[i])) continue;
    final alone = lines[i].trim() == '$printed';
    if (alone && !titled) return lines.sublist(i + 1);
    if (!alone) return lines.sublist(i + 1); // "564 Dritte Messe..."
    if (i > 0) return lines.sublist(i + 1); // the title, then the number
    return lines.sublist(lines.length > 1 ? 2 : 1); // the number, the title
  }
  return lines;
}

/// Cuts [line] where the Latin ends: the cut (of its pieces) that puts the
/// most known Latin words before it and known German words after it.
(String, String) splitColumns(
  String line,
  Set<String> latin,
  Set<String> german,
) {
  // The columns may touch: "no-ist,", "est:,,Ich".
  final spaced = line
      .replaceAll('|', ' ')
      .replaceAllMapped(RegExp(r'([:;,.])(,,|„)'), (m) => '${m[1]} ${m[2]}')
      .replaceAllMapped(
        RegExp(r'(\p{L})-(\p{L})', unicode: true),
        (m) => '${m[1]}- ${m[2]}',
      );
  final tokens = spaced.trim().split(RegExp(r'\s+'));
  if (tokens.length == 1 && tokens.first.isEmpty) return ('', '');
  double la(String t) {
    var s = 0.0;
    for (final w in wordsOf(t)) {
      final l = latin.contains(latinWord(w));
      final g = german.contains(germanWord(w));
      s += l && g ? 0.2 : (l ? 1 : (g ? -1 : 0));
    }
    return s;
  }

  double de(String t) {
    var s = 0.0;
    for (final w in wordsOf(t)) {
      final l = latin.contains(latinWord(w));
      final g = german.contains(germanWord(w));
      s += l && g ? 0.2 : (g ? 1 : (l ? -1 : 0));
    }
    // German's umlauts and long s are no Latin of this book.
    if (RegExp('[äöüßſ„]').hasMatch(t)) s += 1;
    return s;
  }

  final las = tokens.map(la).toList(), des = tokens.map(de).toList();
  var best = 0, bestScore = double.negativeInfinity;
  var right = des.fold(0.0, (a, b) => a + b), left = 0.0;
  for (var k = 0; k <= tokens.length; k++) {
    final score = left + right;
    if (score > bestScore + 1e-9) {
      bestScore = score;
      best = k;
    }
    if (k < tokens.length) {
      left += las[k];
      right -= des[k];
    }
  }
  // A word the Latin column broke at its end stands just before the German;
  // the German's own broken word ends the line.
  while (best < tokens.length - 1 && RegExp(r'[-=]$').hasMatch(tokens[best])) {
    best++;
  }
  // The German's verse mark ("V.", read "B." in Fraktur) begins its column.
  if (best > 0 && RegExp(r'^[VB]\.$').hasMatch(tokens[best - 1])) best--;
  return (tokens.take(best).join(' '), tokens.skip(best).join(' '));
}

/// A line's letters, to compare running heads.
String _headKey(String l) =>
    germanWord(l).replaceAll(RegExp(r'[^\p{L}]', unicode: true), '');

bool _nearly(String a, String b) {
  if (a == b) return true;
  if ((a.length - b.length).abs() > 2 || a.length < 8) return false;
  var same = 0;
  for (var i = 0; i < a.length && i < b.length; i++) {
    if (a[i] == b[i]) same++;
  }
  return same >= a.length - 2;
}

/// The book's lines from its folder of pages.
List<BookLine> readBook(
  String folder,
  MissalBook missal,
  Set<String> latin,
  Set<String> german,
) {
  final files = Directory(folder).listSync().whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final pages = <int, List<String>>{};
  final heads = <int, Set<String>>{};
  for (final f in files) {
    final scan = int.parse(
      RegExp(r'(\d+)$').firstMatch(p.basenameWithoutExtension(f.path))![1]!,
    );
    final lines = f
        .readAsStringSync()
        .split(RegExp(r'\r?\n'))
        .where((l) => RegExp(r'\p{L}', unicode: true).hasMatch(l))
        .toList();
    final body = withoutHead(
      lines,
      scan - missal.pageOffset,
      titled: !missal.germanOnly,
    );
    // The notes at a page's foot ("1 Dem Perserkönig...").
    final notes = body.indexed
        .where(
          (e) =>
              e.$1 > body.length / 2 &&
              RegExp(r'^[1-9¹²³⁴⁵]\s+\p{L}', unicode: true).hasMatch(e.$2),
        )
        .firstOrNull;
    pages[scan] = notes == null ? body : body.sublist(0, notes.$1);
    heads[scan] = {
      for (final l in lines.take(lines.length - body.length))
        if (_headKey(l).length >= 6) _headKey(l),
    };
  }
  final out = <BookLine>[];
  for (final MapEntry(key: scan, value: lines) in pages.entries) {
    // A head the OCR moved into the text, or whose number it misread: the
    // same as a neighbouring page's.
    final near = {for (var k = scan - 3; k <= scan + 3; k++) ...?heads[k]};
    for (final l in lines) {
      final key = _headKey(l);
      if (key.length < 45 && near.any((h) => _nearly(h, key))) continue;
      final (la, de) = missal.germanOnly
          ? ('', l.trim())
          : splitColumns(l, latin, german);
      out.add(BookLine(scan - missal.pageOffset, la, de));
    }
  }
  return out;
}

/// The parts of a Mass.
enum Part {
  introit,
  collect,
  lesson,
  gradual,
  gospel,
  offertory,
  secret,
  communion,
  postcommunion,
  overPeople,
  tract,
  sequence,
}

/// A part's heading at the start of a column's line.
final _latinHeadings = <Part, RegExp>{
  Part.introit: RegExp(r'^Introitus\b\.?'),
  Part.collect: RegExp(r'^Oratio\b\.?'),
  Part.lesson: RegExp(r'^Lectio\b'),
  Part.gradual: RegExp(r'^Graduale\b\.?'),
  Part.tract: RegExp(r'^Tractus\b\.?'),
  Part.sequence: RegExp(r'^(Sequentia\.|Prosa\b)'),
  Part.gospel: RegExp(r'^(\+ ?)?(Sequentia s|Initium s|Evangelium\b)'),
  Part.offertory: RegExp(r'^Offertorium\b\.?'),
  Part.secret: RegExp(r'^Secreta?\b\.?'),
  Part.communion: RegExp(r'^Communio\b\.?'),
  Part.postcommunion: RegExp(r'^Postcommunio\b\.?'),
  Part.overPeople: RegExp(r'^Super populum\b\.?'),
};

final _schottHeadings = <Part, RegExp>{
  Part.introit: RegExp(r'^(Eingang|Introitus)\b[.:]?'),
  Part.collect: RegExp(r'^(Gebet|Kirchengebet)\b[.:]?'),
  Part.lesson: RegExp(r'^(Epistel|Lesung)\b[.:]?'),
  Part.gradual: RegExp(r'^Graduale\b[.:]?'),
  Part.tract: RegExp(r'^Tractus\b[.:]?'),
  Part.sequence: RegExp(r'^Sequenz\b[.:]?'),
  Part.gospel: RegExp(r'^(\+ ?)?Evangelium\b[.:]?'),
  Part.offertory: RegExp(r'^(Opferung|Offertorium)\b[.:]?'),
  Part.secret: RegExp(r'^(Stillgebet|Secret)\b[.:]?'),
  Part.communion: RegExp(r'^(Communion|Communio|Kommunion)\b[.:]?'),
  Part.postcommunion: RegExp(
    r'^(Schlußgebet|Schlussgebet|Postcommunion)\b[.:]?',
  ),
  Part.overPeople: RegExp(r'^Gebet über das Volk\b[.:]?'),
};

final _wickelHeadings = <Part, RegExp>{
  Part.overPeople: RegExp(r'^Gebet über das Volk\b[.:]?'),
  Part.introit: RegExp(r'^Eingang\b[.:]?'),
  Part.collect: RegExp(r'^Gebet\b[.:]?'),
  Part.lesson: RegExp(r'^(Epistel|Lesung)\b[.:]?'),
  Part.gradual: RegExp(r'^Graduale\b[.:]?'),
  Part.sequence: RegExp(r'^Sequenz\b[.:]?'),
  Part.gospel: RegExp(r'^Evangelium\b[.:]?'),
  Part.offertory: RegExp(r'^(Aufopferung|Opferung)\b[.:]?'),
  Part.secret: RegExp(r'^Stillgebet\b[.:]?'),
  Part.communion: RegExp(r'^Communion\b[.:]?'),
  Part.postcommunion: RegExp(r'^Schlußgebet\b[.:]?'),
};

final _pachtlerHeadings = <Part, RegExp>{
  Part.introit: RegExp(r'^(Eingang|Introitus)\b\.?'),
  Part.collect: RegExp(r'^(Collecte|Kollekte)\b\.?'),
  Part.lesson: RegExp(r'^(Epistel|Lection|Lektion|Lesung)\b'),
  Part.gradual: RegExp(r'^Graduale\b\.?'),
  Part.tract: RegExp(r'^Tractus\b\.?'),
  Part.sequence: RegExp(r'^(Sequenz|Prosa)\b\.?'),
  Part.gospel: RegExp(r'^(\+ ?)?Evangelium\b'),
  Part.offertory: RegExp(r'^(Opferung|Offertorium)\b\.?'),
  Part.secret: RegExp(r'^(Secret|Stillgebet|Geheimgebet)\b\.?'),
  Part.communion: RegExp(r'^(Communion|Communio|Kommunion)\b\.?'),
  Part.postcommunion: RegExp(
    r'^(Postcommunion|Poſtcommunion|Nachcommunion|Schlußgebet)\b\.?',
  ),
  Part.overPeople: RegExp(r'^(Gebet über das Volk)\b\.?'),
};

/// P. G. M. Pachtler, S. J., Meßbuch für das katholische Pfarrkind (1863).
final pachtlerBook = MissalBook(
  'Messbuch von P. Pachtler (1863)',
  36,
  _pachtlerHeadings,
);

/// P. Anselm Schott, O. S. B., Das Meßbuch der hl. Kirche, 4th ed. (1894).
final schottBook = MissalBook(
  'Messbuch von P. Schott (1894)',
  38,
  _schottHeadings,
);

/// M. A. Wickel, Das Meßbuch der römisch-katholischen Kirche, 2nd ed.
/// (Frankfurt: Sauerländer, 1845).
final wickelBook = MissalBook(
  'Messbuch von M. A. Wickel (1845)',
  40,
  _wickelHeadings,
  germanOnly: true,
);

/// A stretch of one column under a heading.
class Segment {
  Segment(this.part, this.line, this.page, this.text);
  final Part part;
  final int line, page;
  final String text;
}

/// A column's text joined up: a word broken at the line's end made whole.
String joinColumn(Iterable<String> lines) {
  var s = '';
  for (final l in lines) {
    final t = l.trim();
    if (t.isEmpty) continue;
    if (RegExp(r'[-=¬]$').hasMatch(s)) {
      s = '${s.substring(0, s.length - 1)}$t';
    } else {
      s = s.isEmpty ? t : '$s $t';
    }
  }
  return s;
}

List<Segment> segments(
  List<BookLine> book,
  String Function(BookLine) column,
  Map<Part, RegExp> headings, {
  Map<int, Part> extra = const {},
  Set<int> skip = const {},
}) {
  final out = <Segment>[];
  Part? part;
  var start = 0, page = 0;
  var text = <String>[];
  void close() {
    if (part case final p?) out.add(Segment(p, start, page, joinColumn(text)));
  }

  for (var i = 0; i < book.length; i++) {
    var c = column(book[i]);
    final hit = skip.contains(i)
        ? null
        : headings.entries.where((e) => e.value.hasMatch(c)).firstOrNull;
    if (extra[i] case final part0?) {
      close();
      part = part0;
      start = i;
      page = book[i].page;
      text = [];
    }
    if (hit != null) {
      close();
      part = hit.key;
      start = i;
      page = book[i].page;
      text = [];
      c = c.replaceFirst(hit.value, '').trim();
    }
    text.add(c);
  }
  close();
  return out;
}

/// A part of the book in both languages.
class Pair {
  Pair(this.part, this.page, this.latin, this.german, {this.mass});
  final Part part;
  final int page;
  final String latin, german;

  /// In a book without Latin: the Mass, as "epistle|gospel" ("3:4|1:1",
  /// chapter and first verse of each reading; empty if not printed).
  final String? mass;
}

/// Chapter and first verse of a reading, from its opening words: "Aus
/// Johannes 1, 1-15", "Aus dem 3. Hauptst. ... an Titus, 4-8".
String _readingKey(String text) {
  final head = text.length > 120 ? text.substring(0, 120) : text;
  final m =
      RegExp(r'(\d+)\.?\s*Hauptst[^,]*,\s*(\d+)').firstMatch(head) ??
      RegExp(r'(\d+)\s*,\s*(\d+)').firstMatch(head);
  return m == null ? '' : '${m[1]}:${m[2]}';
}

/// Each Latin part with the nearest German part of its kind, within [reach]
/// lines (the columns may be printed one after the other).
List<Pair> pairParts(List<BookLine> book, MissalBook missal, {int reach = 45}) {
  // "Graduale" and "Tractus" are words of both languages: the second of two
  // close together in the Latin column is the German's heading.
  final extra = <int, Part>{};
  final first = segments(book, (l) => l.latin, _latinHeadings);
  for (var k = 0; k + 1 < first.length; k++) {
    final a = first[k], b = first[k + 1];
    if (a.part == b.part &&
        const {Part.gradual, Part.tract}.contains(a.part) &&
        b.line - a.line <= reach &&
        !extra.containsKey(a.line)) {
      extra[b.line] = b.part;
    }
  }
  final la = segments(
    book,
    (l) => l.latin,
    _latinHeadings,
    skip: extra.keys.toSet(),
  );
  final de = segments(
    book,
    (l) => l.german,
    missal.germanHeadings,
    extra: extra,
  );
  final used = <int>{};
  final out = <Pair>[];
  for (final s in la) {
    var best = -1, dist = reach + 1;
    for (var k = 0; k < de.length; k++) {
      if (used.contains(k) || de[k].part != s.part) continue;
      final d = (de[k].line - s.line).abs();
      if (d < dist) {
        dist = d;
        best = k;
      }
    }
    if (best < 0) continue;
    used.add(best);
    out.add(Pair(s.part, s.page, s.text, de[best].text));
  }
  if (missal.germanOnly) {
    // A Mass runs from one Introit to the next.
    final masses = <int, String>{};
    var first = 0;
    void close(int end) {
      final inMass = de.sublist(first, end);
      String key(Part p) =>
          _readingKey(inMass.where((s) => s.part == p).firstOrNull?.text ?? '');
      final mass = '${key(Part.lesson)}|${key(Part.gospel)}';
      for (var k = first; k < end; k++) {
        masses[k] = mass;
      }
    }

    for (var k = 1; k < de.length; k++) {
      if (de[k].part == Part.introit) {
        close(k);
        first = k;
      }
    }
    close(de.length);
    return [
      for (final (k, s) in de.indexed)
        Pair(s.part, s.page, '', s.text, mass: masses[k]),
    ];
  }
  // Some Masses are printed in German only: no Latin to match them by.
  for (var k = 0; k < de.length; k++) {
    if (!used.contains(k)) {
      out.add(Pair(de[k].part, de[k].page, '', de[k].text));
    }
  }
  return out;
}
