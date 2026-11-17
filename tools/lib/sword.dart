/// A Bible module of the SWORD project (CrossWire) read into verses: the
/// "zText" format, blocks compressed with LZSS or zlib, indexed verse by
/// verse in the module's versification. Used for Bibles found only in that
/// form (Scío's New Testament).
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// A book of a versification: its USFM code and verses per chapter.
typedef BookPlan = ({String code, List<int> verses});

/// The verses of a zText module's testament ([prefix] `ot` or `nt`), read
/// in [plan] order: book → chapter → verse → text (markup left in).
///
/// The index has an entry for every verse, and before them one for the
/// testament, one for each book and one for each chapter (their headings).
Map<String, Map<int, Map<int, String>>> readZText(
  String dir,
  String prefix,
  List<BookPlan> plan, {
  bool lzss = true,
  bool wide = false,
}) {
  final bzs = File('$dir/$prefix.bzs').readAsBytesSync(),
      bzv = File('$dir/$prefix.bzv').readAsBytesSync(),
      bzz = File('$dir/$prefix.bzz').readAsBytesSync();
  final blocks = ByteData.sublistView(bzs), verses = ByteData.sublistView(bzv);
  final cache = <int, Uint8List>{};
  Uint8List block(int n) => cache.putIfAbsent(n, () {
    final offset = blocks.getUint32(n * 12, Endian.little),
        size = blocks.getUint32(n * 12 + 4, Endian.little);
    final data = bzz.sublist(offset, offset + size);
    return lzss ? _lzssDecode(data) : Uint8List.fromList(zlib.decode(data));
  });
  // zText: 4-byte block, 4-byte start, 2-byte size; zText4 ([wide]): a
  // 4-byte size.
  final step = wide ? 12 : 10;
  String entry(int i) {
    if ((i + 1) * step > verses.lengthInBytes) return '';
    final b = verses.getUint32(i * step, Endian.little),
        start = verses.getUint32(i * step + 4, Endian.little),
        size = wide
            ? verses.getUint32(i * step + 8, Endian.little)
            : verses.getUint16(i * step + 8, Endian.little);
    if (size == 0) return '';
    final bytes = block(b);
    return _utf8(bytes.sublist(start, start + size));
  }

  final out = <String, Map<int, Map<int, String>>>{};
  // 0: the module's heading; 1: the testament's.
  var i = 2;
  for (final (:code, :verses) in plan) {
    i++; // the book's heading
    for (var c = 1; c <= verses.length; c++) {
      i++; // the chapter's heading
      for (var v = 1; v <= verses[c - 1]; v++) {
        final t = entry(i++);
        if (t.trim().isNotEmpty) ((out[code] ??= {})[c] ??= {})[v] = t;
      }
    }
  }
  return out;
}

String _utf8(List<int> b) => String.fromCharCodes(
  // Most modules are UTF-8; decode leniently.
  const Utf8Decoder(allowMalformed: true).convert(b).runes,
);

/// SWORD's LZSS (Okumura's: a 4096-byte ring buffer filled with spaces,
/// flag bytes read low bit first, matches of 3 to 18 bytes).
Uint8List _lzssDecode(List<int> input) {
  const n = 4096, f = 18, threshold = 3;
  final ring = List<int>.filled(n, 0x20);
  var r = n - f, flags = 0, p = 0;
  final out = BytesBuilder(copy: false);
  final buffer = <int>[];
  while (p < input.length) {
    flags >>= 1;
    if ((flags & 256) == 0) {
      flags = input[p++] | 0xff00;
    }
    if (p >= input.length) break;
    if ((flags & 1) != 0) {
      final c = input[p++];
      buffer.add(c);
      ring[r] = c;
      r = (r + 1) & (n - 1);
    } else {
      if (p + 1 >= input.length) break;
      var i = input[p++];
      var j = input[p++];
      i |= (j & 0xf0) << 4;
      j = (j & 0x0f) + threshold;
      for (var k = 0; k < j; k++) {
        final c = ring[(i + k) & (n - 1)];
        buffer.add(c);
        ring[r] = c;
        r = (r + 1) & (n - 1);
      }
    }
  }
  out.add(buffer);
  return out.takeBytes();
}

/// The versification of the books in a USFM folder (verses per chapter):
/// a module's plan, from a Bible in that versification (KJV for most).
List<BookPlan> planFromUsfm(String dir, List<String> codes) {
  final counts = <String, Map<int, int>>{};
  for (final f in Directory(dir).listSync().whereType<File>()) {
    if (!f.path.endsWith('.usfm')) continue;
    String? book;
    var chapter = 0;
    for (final line in f.readAsLinesSync()) {
      final id = RegExp(r'^\\id (\w+)').firstMatch(line);
      if (id != null) book = id[1];
      final c = RegExp(r'^\\c (\d+)').firstMatch(line);
      if (c != null) chapter = int.parse(c[1]!);
      for (final v in RegExp(r'\\v (\d+)').allMatches(line)) {
        if (book == null || chapter == 0) continue;
        final m = counts[book] ??= {};
        m[chapter] = int.parse(v[1]!) > (m[chapter] ?? 0)
            ? int.parse(v[1]!)
            : m[chapter]!;
      }
    }
  }
  return [
    for (final code in codes)
      if (counts[code] case final c?)
        (code: code, verses: [for (var k = 1; k <= c.length; k++) c[k] ?? 0]),
  ];
}

/// USFM book ids by SWORD's (OSIS) names; books without one (the Prayer of
/// Manasses, 3 and 4 Esdras...) are kept in a plan under their OSIS name.
const osisToUsfm = {
  'Gen': 'GEN', 'Exod': 'EXO', 'Lev': 'LEV', 'Num': 'NUM', 'Deut': 'DEU', //
  'Josh': 'JOS', 'Judg': 'JDG', 'Ruth': 'RUT', '1Sam': '1SA', '2Sam': '2SA',
  '1Kgs': '1KI', '2Kgs': '2KI', '1Chr': '1CH', '2Chr': '2CH', 'Ezra': 'EZR',
  'Neh': 'NEH', 'Tob': 'TOB', 'Jdt': 'JDT', 'Esth': 'EST', 'Job': 'JOB',
  'Ps': 'PSA', 'Prov': 'PRO', 'Eccl': 'ECC', 'Song': 'SNG', 'Wis': 'WIS',
  'Sir': 'SIR', 'Isa': 'ISA', 'Jer': 'JER', 'Lam': 'LAM', 'Bar': 'BAR',
  'Ezek': 'EZK', 'Dan': 'DAN', 'Hos': 'HOS', 'Joel': 'JOL', 'Amos': 'AMO',
  'Obad': 'OBA', 'Jonah': 'JON', 'Mic': 'MIC', 'Nah': 'NAM', 'Hab': 'HAB',
  'Zeph': 'ZEP', 'Hag': 'HAG', 'Zech': 'ZEC', 'Mal': 'MAL', '1Macc': '1MA',
  '2Macc': '2MA', 'Matt': 'MAT', 'Mark': 'MRK', 'Luke': 'LUK', 'John': 'JHN',
  'Acts': 'ACT', 'Rom': 'ROM', '1Cor': '1CO', '2Cor': '2CO', 'Gal': 'GAL',
  'Eph': 'EPH', 'Phil': 'PHP', 'Col': 'COL', '1Thess': '1TH', '2Thess': '2TH',
  '1Tim': '1TI', '2Tim': '2TI', 'Titus': 'TIT', 'Phlm': 'PHM', 'Heb': 'HEB',
  'Jas': 'JAS', '1Pet': '1PE', '2Pet': '2PE', '1John': '1JN', '2John': '2JN',
  '3John': '3JN', 'Jude': 'JUD', 'Rev': 'REV',
};

/// A versification from SWORD's own table of it (`include/canon_*.h`: the
/// books of each testament with their chapters, then the verses of every
/// chapter in order): the plans of the Old and the New Testament.
({List<BookPlan> ot, List<BookPlan> nt}) planFromCanon(String header) {
  final src = File(header).readAsStringSync();
  // The Catholic tables list only the Old Testament's books: the New's are
  // KJV's (`canon.h`, beside them).
  List<(String, int)> books(String which) {
    RegExpMatch? find(String s) => RegExp(
      which + r'books\w*\[\]\s*=\s*\{(.*?)\n\};',
      dotAll: true,
    ).firstMatch(s);
    final m =
        find(src) ??
        find(File('${File(header).parent.path}/canon.h').readAsStringSync())!;
    return [
      for (final b in RegExp(
        r'\{"[^"]*",\s*"([^"]*)",\s*"[^"]*",\s*(\d+)\}',
      ).allMatches(m[1]!))
        if (b[2] != '0') (b[1]!, int.parse(b[2]!)),
    ];
  }

  final vm = RegExp(r'int vm\w*\[\]\s*=\s*\{(.*?)\n\};', dotAll: true)
      .firstMatch(src)![1]!
      .replaceAll(RegExp(r'//.*'), '');
  final counts = [
    for (final n in RegExp(r'\d+').allMatches(vm)) int.parse(n[0]!),
  ];
  var at = 0;
  List<BookPlan> plan(List<(String, int)> bs) => [
    for (final (osis, chapters) in bs)
      (
        code: osisToUsfm[osis] ?? osis,
        verses: counts.sublist(at, at += chapters),
      ),
  ];
  final ot = plan(books('ot')), nt = plan(books('nt'));
  if (at != counts.length) {
    throw FormatException('$header: ${counts.length} chapters, $at planned');
  }
  return (ot: ot, nt: nt);
}
