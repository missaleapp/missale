/// Bible texts for the readings Divinum Officium has not translated: a
/// public-domain Bible in USFM (as published by ebible.org), and the
/// Vulgate-style references of the Missal (`Luc 1:26-38`, `3 Reg 17:8-16`,
/// `Joannes 15:26-27; 16:1-4`, `Eccli 44:16-27; 45, 3-20`).
library;

import 'dart:io';

/// USFM book ids by the Missal's (Vulgate) abbreviations, lowercased and
/// without dots. Numbered books are written `1 cor`, `3 reg`...
const _books = {
  'gen': 'GEN', 'exod': 'EXO', 'ex': 'EXO', 'lev': 'LEV', 'levit': 'LEV', //
  'num': 'NUM', 'deut': 'DEU', 'jos': 'JOS', 'josue': 'JOS', 'judic': 'JDG',
  'ruth': 'RUT', '1 reg': '1SA', '2 reg': '2SA', '3 reg': '1KI', '4 reg': '2KI',
  '1 par': '1CH',
  '2 par': '2CH',
  '1 esdr': 'EZR',
  '2 esdr': 'NEH',
  'neh': 'NEH',
  'tob': 'TOB', 'judith': 'JDT', 'jud': 'JDT', 'esth': 'EST', 'job': 'JOB',
  'ps': 'PSA', 'prov': 'PRO', 'eccl': 'ECC', 'eccles': 'ECC', 'cant': 'SNG',
  'sap': 'WIS', 'eccli': 'SIR', 'is': 'ISA', 'isa': 'ISA', 'isai': 'ISA',
  'jer': 'JER', 'lam': 'LAM', 'thren': 'LAM', 'bar': 'BAR', 'ezech': 'EZK',
  'dan': 'DAN', 'osee': 'HOS', 'joel': 'JOL', 'joël': 'JOL', 'amos': 'AMO',
  'abd': 'OBA', 'jon': 'JON', 'jonæ': 'JON', 'mich': 'MIC', 'nah': 'NAM',
  'hab': 'HAB', 'soph': 'ZEP', 'agg': 'HAG', 'zach': 'ZEC', 'mal': 'MAL',
  'malach': 'MAL', '1 mach': '1MA', '2 mach': '2MA', //
  'matt': 'MAT', 'mt': 'MAT', 'marc': 'MRK', 'mc': 'MRK', 'luc': 'LUK',
  'lc': 'LUK', 'joann': 'JHN', 'joannes': 'JHN', 'joh': 'JHN', 'jo': 'JHN',
  'act': 'ACT', 'acts': 'ACT', 'rom': 'ROM', '1 cor': '1CO', '2 cor': '2CO',
  'gal': 'GAL', 'eph': 'EPH', 'ephes': 'EPH', 'phil': 'PHP', 'philipp': 'PHP',
  'col': 'COL', '1 thess': '1TH', '2 thess': '2TH', '1 tim': '1TI',
  '2 tim': '2TI', 'tit': 'TIT', 'philem': 'PHM', 'hebr': 'HEB', 'heb': 'HEB',
  'jac': 'JAS', 'jas': 'JAS', 'jc': 'JAS', '1 pet': '1PE', '1 petr': '1PE',
  '1 petri': '1PE', '2 pet': '2PE', '2 petr': '2PE', '2 petri': '2PE',
  '1 joann': '1JN', '1 jo': '1JN', '2 joann': '2JN', '3 joann': '3JN',
  'judæ': 'JUD', 'apoc': 'REV',
  // Some Latin files use English abbreviations.
  'john': 'JHN', '1 john': '1JN', '2 john': '2JN', '3 john': '3JN', //
  'luke': 'LUK', 'mark': 'MRK', 'rev': 'REV', 'sir': 'SIR', 'wis': 'WIS',
};

/// A passage: verses of one book, as (chapter, verse) ranges.
class Passage {
  Passage(this.book, this.ranges);

  /// USFM book id (`LUK`).
  final String book;
  final List<((int, int), (int, int))> ranges;

  @override
  String toString() => '$book $ranges';
}

/// Parses a Missal reference; null if it is not one (or names an unknown
/// book).
Passage? parseReference(String reference) {
  final m = RegExp(
    r'^\s*((?:[1-4]\.?\s*)?[A-Za-zæÆëé]+)\.?\s+(\d.*?)\.?\s*$',
  ).firstMatch(reference);
  if (m == null) return null;
  final name = m[1]!
      .toLowerCase()
      .replaceAll('.', '')
      .replaceAllMapped(RegExp(r'^(\d)\s*'), (n) => '${n[1]} ');
  final book = _books[name];
  if (book == null) return null;
  final ranges = <((int, int), (int, int))>[];
  int? chapter;
  for (var part in m[2]!.split(';')) {
    part = part.trim();
    // "16:1-4", "45, 3-20" (chapter, verses) or "10" (verses only).
    final c = RegExp(r'^(\d+)\s*[:,]\s*(.*)$').firstMatch(part);
    if (c != null) {
      chapter = int.parse(c[1]!);
      part = c[2]!;
    }
    if (chapter == null) return null;
    for (final item in part.split(',')) {
      final r = RegExp(
        r'^\s*(\d+)\s*(?:-\s*(?:(\d+):)?(\d+))?\s*$',
      ).firstMatch(item);
      if (r == null) return null;
      final ch = chapter!;
      final from = (ch, int.parse(r[1]!));
      final toChapter = r[2] != null ? int.parse(r[2]!) : ch;
      final to = (toChapter, int.parse(r[3] ?? r[1]!));
      ranges.add((from, to));
      chapter = toChapter;
    }
  }
  return ranges.isEmpty ? null : Passage(book, ranges);
}

/// A Bible read from a folder of USFM files.
class Bible {
  Bible(this.name, this._verses, {this.latin});

  /// How the source is named to the reader, e.g. `Douay-Rheims (1899)`.
  final String name;

  /// Book id → chapter → verse → text.
  final Map<String, Map<int, Map<int, String>>> _verses;

  /// The Latin it was translated from, verse by verse, if it comes with it
  /// (Allioli's: a `latin/` folder beside the USFM), to choose the verses of
  /// a reading that skips some.
  final Bible? latin;

  factory Bible.fromUsfm(String dir, String name) {
    final latin = Directory('$dir/latin');
    return Bible(
      name,
      _readUsfm(dir),
      latin: latin.existsSync()
          ? Bible('$name (Latin)', _readUsfm(latin.path))
          : null,
    );
  }

  static Map<String, Map<int, Map<int, String>>> _readUsfm(String dir) {
    final books = <String, Map<int, Map<int, String>>>{};
    for (final f in Directory(dir).listSync().whereType<File>()) {
      if (!f.path.endsWith('.usfm') && !f.path.endsWith('.SFM')) continue;
      _parseUsfm(f.readAsStringSync(), books);
    }
    return books;
  }

  /// Whether [word], written with a capital where a verse begins, is a word
  /// written in lower case inside a sentence ("Disant", "Et"), not a name
  /// ("Jésus", "Seigneur"): this Bible writes it in lower case far more often
  /// than with a capital after a lower-case word.
  bool isCommonWord(String word) {
    final w = word.toLowerCase();
    final (lower, capital) = _caseCounts[w] ?? (0, 0);
    return lower > 0 && capital * 20 < lower;
  }

  /// Each word (lower case) → (written in lower case, written with a capital
  /// after a lower-case word).
  late final Map<String, (int, int)> _caseCounts = () {
    final counts = <String, (int, int)>{};
    final word = RegExp(r'(?<=(\p{Ll}) |)(\p{L}+)', unicode: true);
    for (final book in _verses.values) {
      for (final chapter in book.values) {
        for (final text in chapter.values) {
          for (final m in word.allMatches(text)) {
            final w = m[2]!;
            final key = w.toLowerCase();
            final (l, c) = counts[key] ?? (0, 0);
            if (w == key) {
              counts[key] = (l + 1, c);
            } else if (m[1] != null) {
              counts[key] = (l, c + 1);
            }
          }
        }
      }
    }
    return counts;
  }();

  /// The text of [passage], verses joined, or null if any verse is absent.
  String? text(Passage passage) => verses(passage)?.values.join(' ');

  /// The verses of [passage] by (chapter, verse), or null if any is absent
  /// (or the passage has none).
  Map<(int, int), String>? verses(Passage passage) {
    final book = _verses[passage.book];
    if (book == null) return null;
    final out = <(int, int), String>{};
    for (final ((c1, v1), (c2, v2)) in passage.ranges) {
      for (var c = c1; c <= c2; c++) {
        final chapter = book[c];
        if (chapter == null) return null;
        final first = c == c1 ? v1 : 1;
        final last = c == c2
            ? v2
            : chapter.keys.reduce((a, b) => a > b ? a : b);
        for (var v = first; v <= last; v++) {
          final t = chapter[v];
          if (t == null) return null;
          out[(c, v)] = t;
        }
      }
    }
    return out.isEmpty ? null : out;
  }

  /// A chapter's verses by number, or null if it has no such chapter.
  Map<int, String>? chapter(String book, int chapter) =>
      _verses[book]?[chapter];

  bool get isEmpty => _verses.isEmpty;

  /// All its verses (to learn the language's words).
  Iterable<String> get allVerses => [
    for (final b in _verses.values)
      for (final c in b.values) ...c.values,
  ];

  @override
  String toString() => '$name (${_verses.length} books)';
}

void _parseUsfm(String usfm, Map<String, Map<int, Map<int, String>>> books) {
  final id = RegExp(r'\\id\s+(\w+)').firstMatch(usfm)?[1];
  if (id == null) return;
  final book = books[id] = {};
  // Titles, headings and introductions are not verse text; nor are notes
  // and cross-references.
  final text = usfm
      .replaceAll(
        RegExp(
          r'^\\(id|ide|h|toc\d*|mt\d*|ms\d*|mr|s\d*|sr|r|rem|cl|sp|imt\d*|ip|is\d*|io\d*|iot|ie)\b.*$',
          multiLine: true,
        ),
        '',
      )
      .replaceAll(RegExp(r'\\f\s.*?\\f\*', dotAll: true), '')
      .replaceAll(RegExp(r'\\x\s.*?\\x\*', dotAll: true), '')
      // \w word|strong="..."\w*  →  word
      .replaceAllMapped(
        RegExp(r'\\\+?w\s+([^|\\]*?)(?:\|[^\\]*)?\\\+?w\*'),
        (m) => m[1]!,
      );
  var chapter = 0;
  int? verse;
  final buf = StringBuffer();
  void flush() {
    if (verse != null) {
      (book[chapter] ??= {})[verse] = buf
          .toString()
          .replaceAll(RegExp(r'\\[a-z]+\d*\*?'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAllMapped(RegExp(r'\s+([,.;:!?])'), (m) => m[1]!)
          .trim();
    }
    buf.clear();
  }

  for (final token in RegExp(
    r'\\(c|v)\s+(\d+)\w*|[^\\]+|\\[^\s\\]*',
  ).allMatches(text)) {
    final s = token[0]!;
    if (token[1] == 'c') {
      flush();
      chapter = int.parse(token[2]!);
      verse = null;
    } else if (token[1] == 'v') {
      flush();
      verse = int.parse(token[2]!);
    } else if (s.startsWith(r'\')) {
      // Paragraph and poetry markers between verses: a space.
      if (verse != null) buf.write(' ');
      // Titles and headings (\s1, \mt1, \h...) are not verse text.
    } else if (verse != null) {
      buf.write(s);
    }
  }
  flush();
}
