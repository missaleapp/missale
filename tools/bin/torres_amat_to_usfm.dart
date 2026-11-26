/// Torres Amat's Bible (*La Sagrada Biblia nuevamente traducida al español*,
/// Madrid 1836, the Princeton Theological Seminary's copy on archive.org:
/// `lasagradabiblianNNtorr`, public domain) from its OCR (`_djvu.txt`) to
/// USFM, in today's spelling (`modernSpanish`), for the Old Testament
/// readings Scío's New Testament cannot give.
///
/// Each page has a running head: the book's name on the left page ("56 LA
/// PROFECÍA DE ISAÍAS."), the chapter on the right ("CAPÍTULO X. 55"). A
/// verse is a paragraph opening with its number; a paragraph without one
/// continues the verse (across a page) or is a chapter's summary. The notes
/// stand at a page's foot after two blank lines, each opening with its
/// number, to the next running head; their markers in the text are read as
/// stray marks ("concepto ' :"). A book starts at its first chapter (the
/// verses numbered from 1 again before any running head of the new book);
/// a chapter when the verses start again from 1.
///
/// Each chapter's verse count is compared with the Clementine Vulgate's
/// (USFM, numbered as the Vulgate): the chapters that differ are listed, and
/// left out unless they differ by one verse at most and lack two at most (a
/// reading needing a verse not read cannot be filled from it).
///
///   dart run bin/torres_amat_to_usfm.dart [--keep-all] [--near-headings] OUT_DIR VULGATE_USFM_DIR OCR...
library;

import 'dart:io';

import 'package:missale_tools/orthography.dart';
import 'package:path/path.dart' as p;

/// The running head's words → USFM book id (the first that matches).
const _books = [
  // The single volume of Subirana's 2nd edition (c. 1894) has the whole Old
  // Testament and spells some names as today ("ECLESIÁSTICO", "MACABEOS").
  ('GENESIS', 'GEN'),
  ('EXODO', 'EXO'),
  ('LEVITICO', 'LEV'),
  ('NUMEROS', 'NUM'),
  ('DEUTERONOMIO', 'DEU'),
  ('JOSU', 'JOS'),
  ('JUECES', 'JDG'),
  ('RUTH', 'RUT'),
  ('DE RUT', 'RUT'),
  ('PRIMERO DE LOS REYES', '1SA'),
  ('SEGUNDO DE LOS REYES', '2SA'),
  ('TERCERO DE LOS REYES', '1KI'),
  ('CUARTO DE LOS REYES', '2KI'),
  ('PRIMERO DEL PARALIP', '1CH'),
  ('SEGUNDO DEL PARALIP', '2CH'),
  ('PRIMERO DE ESDRAS', 'EZR'),
  ('SEGUNDO DE ESDRAS', 'NEH'),
  ('NEHEM', 'NEH'),
  ('TOB', 'TOB'),
  ('JUDIT', 'JDT'),
  ('ESTHER', 'EST'),
  ('DE ESTER', 'EST'),
  ('JOB', 'JOB'),
  ('SALMOS', 'PSA'),
  ('PROVERBIOS', 'PRO'),
  ('ECCLESIASTES', 'ECC'),
  ('ECLESIASTES', 'ECC'),
  ('ECCLESIASTIC', 'SIR'),
  ('ECCLESUSTIC', 'SIR'),
  ('ECLESIASTIC', 'SIR'),
  ('SABIDUR', 'WIS'),
  ('CANTAR', 'SNG'),
  ('ISAIAS', 'ISA'),
  ('LAMENTACIONES', 'LAM'),
  ('JEREMIAS', 'JER'),
  ('BARUC', 'BAR'),
  ('EZECH', 'EZK'),
  ('EZEQU', 'EZK'),
  ('DANIEL', 'DAN'),
  ('OSEAS', 'HOS'),
  ('JOEL', 'JOL'),
  ('AMOS', 'AMO'),
  ('ABDIAS', 'OBA'),
  ('JONAS', 'JON'),
  ('MIQUEAS', 'MIC'),
  ('NAHUM', 'NAM'),
  ('HABACUC', 'HAB'),
  ('SOFONIAS', 'ZEP'),
  ('AGGEO', 'HAG'),
  ('AGEO', 'HAG'),
  ('ZACARIAS', 'ZEC'),
  ('MALAQUIAS', 'MAL'),
  ('PRIMERO DE LOS MACHAB', '1MA'),
  ('SEGUNDO DE LOS MACHAB', '2MA'),
  ('PRIMERO DE LOS MACAB', '1MA'),
  ('SEGUNDO DE LOS MACAB', '2MA'),
];

String _plain(String s) => s
    .toUpperCase()
    .replaceAll(RegExp('[ÁÀ]'), 'A')
    .replaceAll(RegExp('[ÉÈ]'), 'E')
    .replaceAll(RegExp('[ÍÌ]'), 'I')
    .replaceAll(RegExp('[ÓÒ]'), 'O')
    .replaceAll(RegExp('[ÚÙÜ]'), 'U')
    .replaceAll(RegExp(r'\s+'), ' ');

String? _bookOf(String head) {
  final h = _plain(head);
  for (final (words, id) in _books) {
    if (h.contains(words)) return id;
  }
  return null;
}

final _verse = RegExp(r'^\W{0,2}(\d{1,3})\s+(\S.*)$');

class _Token {
  _Token.head(this.head) : text = null, blanks = 0;
  _Token.paragraph(this.blanks, this.text) : head = null;
  final String? head;
  final String? text;
  final int blanks;
}

/// A head: a short line mostly in capitals (the OCR garbles some: "LIBRO DEL
/// IWiÌTEROKÌMlO"), or a chapter's heading.
bool _isHead(String t) {
  if (RegExp(r'^\W*CAP[IÍ1l]TULO\b').hasMatch(t)) return true;
  final letters = t.replaceAll(RegExp(r'[^A-Za-zÁÉÍÓÚÑáéíóúñ]'), '');
  if (letters.length < 6 || t.length > 70) return false;
  final upper = letters.replaceAll(RegExp(r'[^A-ZÁÉÍÓÚÑ]'), '').length;
  return upper / letters.length >= 0.75;
}

/// A chapter heading's number: "PRIMERO", or Roman numerals as the OCR reads
/// them ("XXIV", "XXlV", "X1"); null if unreadable.
int? _chapterNumber(String head) {
  if (RegExp('PRIMERO').hasMatch(head)) return 1;
  final m = RegExp(r'TULO\s+([IVXLCivxlc1|]+)').firstMatch(head);
  if (m == null) return null;
  final r = m[1]!.toUpperCase().replaceAll(RegExp('[1|]'), 'I');
  const values = {'I': 1, 'V': 5, 'X': 10, 'L': 50, 'C': 100};
  var total = 0;
  for (var i = 0; i < r.length; i++) {
    final v = values[r[i]]!;
    final next = i + 1 < r.length ? values[r[i + 1]]! : 0;
    total += v < next ? -v : v;
  }
  return total > 0 ? total : null;
}

String _joined(List<String> lines) {
  var text = '';
  for (final t in lines) {
    if (text.endsWith('-') && RegExp(r'^[a-záéíóúñ]').hasMatch(t)) {
      text = text.substring(0, text.length - 1) + t;
    } else {
      text = text.isEmpty ? t : '$text $t';
    }
  }
  return text;
}

String _clean(String verse) {
  var t = verse
      // A note's marker read as a stray mark ("profética ^", "pecadora',"),
      // or a lone digit.
      .replaceAll(RegExp(r'[\^*\«»"“”]'), ' ')
      // Subirana's note markers read as "?" after a space ("pueblo ? va").
      .replaceAll(RegExp(r'\s\?(?=[\s,.;:]|$)'), ' ')
      .replaceAllMapped(
        RegExp(r"([a-záéíóúñ])['’‘`]+(?=[\s,.;:!?)]|$)"),
        (m) => m[1]!,
      )
      .replaceAll(RegExp(r"\s+['’‘`]+(?=\s|[,.;:!?)]|$)"), '')
      .replaceAll(RegExp(r'\s+\d{1,2}(?=\s*[,.;:!?)]|\s|$)'), '')
      .replaceAll(RegExp(r'^\W+'), '')
      .replaceAllMapped(RegExp(r'\s+([,.;:!?)])'), (m) => m[1]!)
      .replaceAllMapped(RegExp(r'([¿¡(])\s+'), (m) => m[1]!)
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return modernSpanish(t);
}

Map<String, Map<int, int>> _vulgateCounts(String dir) {
  final out = <String, Map<int, int>>{};
  for (final f in Directory(dir).listSync().whereType<File>()) {
    if (!f.path.endsWith('.usfm')) continue;
    final s = f.readAsStringSync();
    final id = RegExp(r'\\id\s+(\w+)').firstMatch(s)?[1];
    if (id == null) continue;
    var c = 0;
    final book = out[id] = {};
    for (final m in RegExp(r'\\(c|v)\s+(\d+)').allMatches(s)) {
      final n = int.parse(m[2]!);
      if (m[1] == 'c') {
        c = n;
      } else if (n > (book[c] ?? 0)) {
        book[c] = n;
      }
    }
  }
  return out;
}

void main(List<String> args) {
  // --keep-all: every chapter written, verses past the Vulgate's count left
  // out, for a merge that checks each chapter against another Bible
  // (`tools/ocr/bible_merge.py --check`).
  final keepAll = args.contains('--keep-all');
  // --near-headings: a heading believed only within three chapters of the
  // count (the older rule); a second conversion of the same OCR, which
  // gives some chapters the other loses (`bible_merge.py` takes both).
  final nearHeadings = args.contains('--near-headings');
  final [outDir, vulgateDir, ...ocr] = [
    for (final a in args)
      if (a != '--keep-all' && a != '--near-headings') a,
  ];
  final vulgate = _vulgateCounts(vulgateDir);
  // book → chapter → verse → text
  final books = <String, Map<int, Map<int, String>>>{};
  for (final path in ocr) {
    // The OCR as a stream: heads (a running head, a book's title, a chapter's
    // heading) and paragraphs (with the blank lines before them).
    final tokens = <_Token>[];
    var cur = <String>[];
    var blanks = 0;
    void flush() {
      if (cur.isEmpty) return;
      tokens.add(_Token.paragraph(blanks, _joined(cur)));
      cur = [];
      blanks = 0;
    }

    for (final l in File(path).readAsLinesSync()) {
      final t = l.trim();
      if (t.isEmpty) {
        flush();
        blanks++;
      } else if (_isHead(t)) {
        flush();
        tokens.add(_Token.head(t));
      } else {
        // A line opening with a number starts a verse (or a note) even
        // where the OCR left no blank line before it; a stray letter before
        // the number ("i 3 Será") dropped.
        final numbered = RegExp(
          r'^\W{0,3}(?:[a-zA-Z]\s{2,})?(\d{1,3}\s+\S.*)$',
        ).firstMatch(t);
        if (numbered != null) {
          flush();
          cur.add(numbered[1]!);
        } else {
          cur.add(t);
        }
      }
    }
    flush();

    // The book the heads name ahead of each token.
    final ahead = List<String?>.filled(tokens.length + 1, null);
    for (var i = tokens.length - 1; i >= 0; i--) {
      final h = tokens[i].head;
      ahead[i] = (h == null ? null : _bookOf(h)) ?? ahead[i + 1];
    }

    String? book;
    var chapter = 0, last = 0;
    var armed = false, notes = false;
    int? headed; // the number the last chapter heading printed
    var lastHeading = 0; // the last heading's number taken as the chapter's
    var headedChapter = false; // the current chapter began at a heading
    for (final (i, tok) in tokens.indexed) {
      if (tok.head != null) {
        notes = false;
        // A chapter's heading in the text (not a right page's running head,
        // which ends with its page number).
        if (RegExp(r'^\W*CAP[IÍ1l]TULO\s+[\wÍ.]+\s*$').hasMatch(tok.head!) ||
            RegExp(r'^\W*CAP[IÍ1l]TULO\s+PRIMERO').hasMatch(tok.head!)) {
          armed = true;
          headed = _chapterNumber(tok.head!);
        }
        continue;
      }
      var text = tok.text!;
      // A verse number the OCR split or read as letters ("1 1", "ll" for 11):
      // taken only where it is the next verse.
      final split = RegExp(
        r'^\W{0,2}([0-9lIi|](?: ?[0-9lIi|]){1,2})\s+(\S.*)$',
      ).firstMatch(text);
      if (split != null && _verse.firstMatch(text)?[1] != '${last + 1}') {
        final digits = split[1]!
            .replaceAll(' ', '')
            .replaceAll(RegExp('[lIi|]'), '1');
        final n = int.tryParse(digits);
        if (n != null && (n == last + 1 || n == last + 2) && n > 9) {
          text = '$n ${split[2]}';
        }
      }
      final v = _verse.firstMatch(text);
      if (v == null) {
        // A verse going on (across a page), else a chapter's summary.
        if (!notes &&
            book != null &&
            chapter > 0 &&
            last > 0 &&
            RegExp(r'^[a-záéíóúñ¿¡(;,]').hasMatch(text)) {
          final b = books[book]![chapter]!;
          // A word hyphenated across a column or a page ("Se-" … "ñor").
          b[last] = b[last]!.endsWith('-')
              ? '${b[last]!.substring(0, b[last]!.length - 1)}$text'
              : '${b[last]} $text';
        }
        continue;
      }
      final n = int.parse(v[1]!);
      // The chapter is complete by the Vulgate's count: a "1" starts the next
      // even where the OCR lost its heading.
      final want = book == null ? null : vulgate[book]?[chapter];
      final complete = want != null && last >= want - 1;
      if (n == 1 && (armed || complete || book == null)) {
        final b = ahead[i];
        if (b != null && b != book) {
          book = b;
          chapter = 0;
          lastHeading = 0;
        } else if (armed && chapter > 0 && !headedChapter) {
          // This chapter was started without a heading (by a note's "1" after
          // a complete chapter): the heading shows where it really starts.
          chapter--;
        }
        final atHeading = armed;
        armed = false;
        notes = false;
        if (book == null) continue;
        // The heading's own number, where it reads as a chapter near this
        // one (also behind it: a chapter started too early, by a stray "1",
        // would shift all the rest); else the next.
        // A heading past the last one taken, of a chapter the Vulgate has, is
        // believed however far the count has drifted (a clean scan's headings).
        final h = headed;
        headed = null;
        final known = vulgate[book]?.containsKey(h) ?? false;
        chapter =
            h != null &&
                h > 0 &&
                ((h - chapter).abs() <= 3 ||
                    (!nearHeadings && known && h > lastHeading))
            ? h
            : chapter + 1;
        if (h != null && h == chapter) lastHeading = h;
        books[book]?.remove(chapter);
        headedChapter = atHeading;
        last = 0;
      } else if (notes && n == last + 1 && n > 4) {
        notes = false; // past a running head the OCR lost
      } else if (notes || (n != last + 1 && n != last + 2)) {
        notes = true; // the page's notes, to the next head
        continue;
      }
      if (book == null || chapter == 0) continue;
      (books[book] ??= {})[chapter] ??= {};
      books[book]![chapter]![n] = v[2]!;
      last = n;
      armed = false;
    }
  }

  Directory(outDir).createSync(recursive: true);
  final report = StringBuffer();
  var kept = 0, dropped = 0;
  for (final MapEntry(key: id, value: chapters) in books.entries) {
    final out = StringBuffer('\\id $id\n');
    for (final MapEntry(key: c, value: verses) in chapters.entries) {
      final want = vulgate[id]?[c];
      final have = verses.keys.fold(0, (a, b) => a > b ? a : b);
      final missing = [
        for (var v = 1; v <= have; v++)
          if (!verses.containsKey(v)) v,
      ];
      if (keepAll && want != null) {
        kept++;
        out.writeln('\\c $c');
        for (final MapEntry(key: v, value: t) in verses.entries) {
          if (v <= want) out.writeln('\\v $v ${_clean(t)}');
        }
        continue;
      }
      if (want == null || (want - have).abs() > 1 || missing.length > 2) {
        report.writeln(
          '$id $c: $have verses (Vulgate ${want ?? '-'})'
          '${missing.isEmpty ? '' : ', missing ${missing.join(',')}'}',
        );
        dropped++;
        continue;
      }
      kept++;
      out.writeln('\\c $c');
      for (final MapEntry(key: v, value: t) in verses.entries) {
        out.writeln('\\v $v ${_clean(t)}');
      }
    }
    File(p.join(outDir, '$id.usfm')).writeAsStringSync(out.toString());
  }
  File(p.join(outDir, 'report.txt')).writeAsStringSync(report.toString());
  stdout.writeln(
    '${books.length} books, $kept chapters kept, $dropped left out '
    '(${p.join(outDir, 'report.txt')})',
  );
}
