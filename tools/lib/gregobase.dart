/// GregoBase (gregobase.selapa.net), the database of chant transcriptions in
/// GABC, read from its SQL dump (`gregobase_online.sql`, on
/// github.com/gregorio-project/GregoBase): each score with its GABC,
/// transcriber and source books. Transcriptions are public domain (CC0).
library;

import 'dart:convert';
import 'dart:io';

class GregoBaseSource {
  const GregoBaseSource(this.year, this.title, this.editor, this.page)
    : note = null;

  /// A source told in words (a score of this project's).
  const GregoBaseSource.note(String this.note)
    : year = null,
      title = '',
      editor = '',
      page = '';
  final int? year;
  final String title, editor, page;
  final String? note;

  @override
  String toString() => note ?? '$title ($year), p. $page';
}

class GregoBaseChant {
  GregoBaseChant({
    required this.id,
    required this.incipit,
    required this.officePart,
    required this.mode,
    required this.version,
    required this.transcriber,
    required this.initial,
    required this.gabc,
    required this.copyrighted,
    required this.sources,
    this.gabcVerses = '',
    this.texVerses = '',
  });

  final int id;
  final String incipit;

  /// `ky` (Kyriale), `an` (antiphon), `hy` (hymn), `pr` (preface)...
  final String? officePart;
  final String? mode;

  /// `Vatican`, `Solesmes`, `Solesmes 1961`...
  final String? version;
  final String? transcriber;

  /// Lines the large initial spans (0: none).
  final int initial;

  /// The notes and words (the body of the GABC file, without its header).
  final String gabc;
  final bool copyrighted;
  final List<GregoBaseSource> sources;

  /// A hymn's further stanzas: as GABC (sung to the same notes), or as
  /// TeX text printed under the score.
  final String gabcVerses, texVerses;

  /// Whether the score comes from a Vatican edition (Graduale 1908,
  /// Antiphonale 1912, Missale 1962), public domain, rather than a later
  /// Solesmes book with its rhythmic signs.
  /// (A score of this project's, `own`, has one notation too.)
  bool get vatican =>
      version == 'Vatican' ||
      version == 'own' ||
      sources.any(
        (s) =>
            (s.year == 1908 && s.title == 'Graduale Romanum') ||
            (s.year == 1912 && s.title == 'Antiphonale Romanum') ||
            (s.year == 1962 && s.title == 'Missale Romanum'),
      );
}

/// Every score in a GregoBase SQL dump, by id.
Map<int, GregoBaseChant> readGregoBase(String sql) {
  final tables = _inserts(sql);
  final sources = {
    for (final r
        in tables['gregobase_sources'] ?? const <Map<String, Object?>>[])
      r['id']: r,
  };
  final ofChant = <Object?, List<GregoBaseSource>>{};
  for (final r
      in tables['gregobase_chant_sources'] ?? const <Map<String, Object?>>[]) {
    final s = sources[r['source']];
    if (s == null) continue;
    (ofChant[r['chant_id']] ??= []).add(
      GregoBaseSource(
        s['year'] as int?,
        '${s['title']}',
        '${s['editor']}',
        '${r['page']}',
      ),
    );
  }
  return {
    for (final r
        in tables['gregobase_chants'] ?? const <Map<String, Object?>>[])
      if (r['duplicateof'] == null || r['duplicateof'] == 0)
        r['id'] as int: GregoBaseChant(
          id: r['id'] as int,
          incipit: '${r['incipit']}',
          officePart: r['office-part'] as String?,
          mode: r['mode']?.toString(),
          version: r['version'] as String?,
          transcriber: r['transcriber'] as String?,
          initial: (r['initial'] as int?) ?? 1,
          gabc: _gabcBody(r['gabc'] as String?),
          copyrighted: r['copyrighted'] == 1,
          sources: ofChant[r['id']] ?? const [],
          gabcVerses: (r['gabc_verses'] as String? ?? '')
              .replaceAll('\r\n', '\n')
              .trim(),
          texVerses: (r['tex_verses'] as String? ?? '').trim(),
        ),
  };
}

/// GregoBase stores the GABC as JSON: a string, or a list of `["gabc", ...]`
/// and `["tex", ...]` pieces (the TeX ones are layout tweaks, left out).
String _gabcBody(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  final v = jsonDecode(raw);
  final body = v is String
      ? v
      : [
          for (final p in v as List)
            if ((p as List)[0] == 'gabc') p[1] as String,
        ].join('\n');
  return body.replaceAll('\r\n', '\n').trim();
}

/// The GABC in the Vatican edition's notation: the rhythmic signs the
/// Solesmes books add (dots, horizontal and vertical episemas) removed from
/// the notes; the neumes and the words as they are, and what the notes put
/// in brackets (a spacing `/[-0.5]`, a brace `[oh:+2.8mm{]`, a text above
/// the staff `[alt:…]`).
String withoutRhythmicSigns(String gabc) => gabc.replaceAllMapped(
  RegExp(r'\(([^)]*)\)'),
  (m) =>
      '(${m[1]!.splitMapJoin(RegExp(r'\[[^\]]*\]'), onNonMatch: (s) => s.replaceAll(RegExp(r"\.+[01]?|_[0-5]*|'[01]?"), ''))})',
);

/// Rows of every `INSERT INTO \`table\` (cols) VALUES (...),...;`, by
/// table, each row keyed by its column names.
Map<String, List<Map<String, Object?>>> _inserts(String sql) {
  final out = <String, List<Map<String, Object?>>>{};
  final head = RegExp(r'INSERT INTO `(\w+)` \(([^)]*)\) VALUES\s*');
  var pos = 0;
  while (true) {
    final at = sql.indexOf('INSERT INTO', pos);
    if (at < 0) break;
    final m = head.matchAsPrefix(sql, at);
    if (m == null) {
      pos = at + 11;
      continue;
    }
    final cols = [
      for (final c in m[2]!.split(',')) c.trim().replaceAll('`', ''),
    ];
    final rows = out[m[1]!] ??= [];
    var i = m.end;
    while (true) {
      while (' \r\n,'.contains(sql[i])) {
        i++;
      }
      if (sql[i] == ';') {
        i++;
        break;
      }
      i++; // (
      final row = <Object?>[];
      while (true) {
        while (sql[i] == ' ') {
          i++;
        }
        if (sql[i] == "'") {
          final b = StringBuffer();
          i++;
          while (true) {
            final c = sql[i];
            if (c == r'\') {
              final n = sql[i + 1];
              b.write(switch (n) {
                'n' => '\n',
                'r' => '\r',
                't' => '\t',
                '0' => '\x00',
                _ => n,
              });
              i += 2;
            } else if (c == "'" && sql[i + 1] == "'") {
              b.write("'");
              i += 2;
            } else if (c == "'") {
              i++;
              break;
            } else {
              b.write(c);
              i++;
            }
          }
          row.add(b.toString());
        } else {
          final start = i;
          while (sql[i] != ',' && sql[i] != ')') {
            i++;
          }
          final v = sql.substring(start, i).trim();
          row.add(v == 'NULL' ? null : int.tryParse(v) ?? v);
        }
        while (sql[i] == ' ') {
          i++;
        }
        if (sql[i++] == ')') break;
      }
      rows.add({for (var k = 0; k < cols.length; k++) cols[k]: row[k]});
    }
    pos = i;
  }
  return out;
}

/// The scores this project writes itself, read like GregoBase's: each
/// `ID.gabc` in [dir] (ids from 1000000 on, above GregoBase's), its header
/// giving `name` and `source` (in words).
Map<int, GregoBaseChant> readOwnChants(Directory dir) {
  if (!dir.existsSync()) return {};
  final out = <int, GregoBaseChant>{};
  for (final f in dir.listSync().whereType<File>()) {
    final m = RegExp(r'(\d+)\.gabc$').firstMatch(f.path);
    if (m == null) continue;
    final text = f.readAsStringSync().replaceAll('\r\n', '\n');
    final split = text.indexOf('%%');
    final header = {
      for (final h in RegExp(
        r'^([\w-]+):(.*);$',
        multiLine: true,
      ).allMatches(text.substring(0, split)))
        h[1]!: h[2]!.trim(),
    };
    final id = int.parse(m[1]!);
    out[id] = GregoBaseChant(
      id: id,
      incipit: header['name'] ?? '$id',
      officePart: null,
      mode: header['mode'],
      version: 'own',
      transcriber: 'this missal',
      initial: int.tryParse(header['initial-style'] ?? '') ?? 1,
      gabc: text.substring(split + 2).trim(),
      copyrighted: false,
      sources: [if (header['source'] case final s?) GregoBaseSource.note(s)],
    );
  }
  return out;
}
