/// The app's data files as line stores (`propers.LANG.jsonl`,
/// `calendar.jsonl`): a header line of JSON, then one JSON record per line.
/// The app decodes the header when it opens a file and a record only when
/// it is shown (one block of a day's Mass, one day of the calendar), so a
/// language costs about its file's size in memory, not its decoded maps.
/// JSON escapes line breaks, so a record never spans two lines.
///
/// Propers: the header maps each file to its title, name, rank, rules and
/// sections (section → record number); identical blocks (a Common's prayer
/// in every Saint's Mass that takes it) are stored once. A block record is
/// `{"l": [[kind, text], ...], "w": when, "a": align, "c": conclusion,
/// "s": source}`. Calendar: the header holds the kinds of year (`years`),
/// each record one day. Read in the app by `lib/core/line_store.dart`.
library;

import 'dart:convert';
import 'dart:io';

/// The version written in each header; the app refuses another.
const lineStoreFormat = 2;

/// A header and its records, one JSON value per line.
String encodeLineStore(Map<String, Object?> header, List<Object?> records) {
  final out = StringBuffer()
    ..writeln(jsonEncode({'format': lineStoreFormat, ...header}));
  for (final r in records) {
    out.writeln(jsonEncode(r));
  }
  return out.toString();
}

/// The header and records of a line store.
(Map<String, dynamic>, List<dynamic>) decodeLineStore(String text) {
  final lines = const LineSplitter().convert(text);
  final header = jsonDecode(lines.first) as Map<String, dynamic>;
  if (header['format'] != lineStoreFormat) {
    throw FormatException('not a line store of format $lineStoreFormat');
  }
  return (header, [for (final l in lines.skip(1)) jsonDecode(l)]);
}

/// The Propers of one language, from the importer's shape (file id →
/// `{title, name, rank, rule, sections: {name: block}}`, a block as
/// `Block.toJson` writes it) to a line store, identical blocks once.
String encodePropers(Map files) {
  final records = <Object?>[];
  final index = <String, int>{};
  int recordOf(Map block) {
    final r = _compactBlock(block);
    return index.putIfAbsent(jsonEncode(r), () {
      records.add(r);
      return records.length - 1;
    });
  }

  final header = {
    for (final MapEntry(key: id as String, value: f as Map) in files.entries)
      id: {
        for (final MapEntry(:key, :value) in f.entries)
          if (key != 'sections') key as String: value,
        'sections': {
          for (final MapEntry(:key, :value) in (f['sections'] as Map).entries)
            key as String: recordOf(value as Map),
        },
      },
  };
  return encodeLineStore({'files': header}, records);
}

/// The Propers of a line store in the importer's shape again (file id →
/// `{title, ..., sections: {name: {lines: [{k, t}], ...}}}`), for the
/// tools that check the app's data.
Map<String, dynamic> decodePropers(String text) {
  final (header, records) = decodeLineStore(text);
  return {
    for (final MapEntry(key: id, value: f as Map<String, dynamic>)
        in (header['files'] as Map<String, dynamic>).entries)
      id: {
        for (final MapEntry(:key, :value) in f.entries)
          if (key != 'sections') key: value,
        'sections': {
          for (final MapEntry(:key, :value)
              in (f['sections'] as Map<String, dynamic>).entries)
            key: _expandBlock(records[value as int] as Map<String, dynamic>),
        },
      },
  };
}

/// [decodePropers] of the file at [path].
Map<String, dynamic> readPropers(String path) =>
    decodePropers(File(path).readAsStringSync());

/// The calendar (`{days, years}`, as `CalendarData.toJson` writes it) as a
/// line store: the kinds of year in the header, a day per record.
String encodeCalendar(Map<String, Object?> calendar) => encodeLineStore({
  'years': calendar['years'],
  if (calendar['local'] case final Map local when local.isNotEmpty)
    'local': local,
}, calendar['days'] as List<Object?>);

Map<String, Object?> _compactBlock(Map b) => {
  'l': [
    for (final l in b['lines'] as List) [(l as Map)['k'], l['t']],
  ],
  if (b['when'] != null) 'w': b['when'],
  if (b['align'] != null) 'a': b['align'],
  if (b['conclusion'] != null) 'c': b['conclusion'],
  if (b['source'] != null) 's': b['source'],
};

Map<String, dynamic> _expandBlock(Map<String, dynamic> r) => {
  if (r['w'] != null) 'when': r['w'],
  'lines': [
    for (final l in r['l'] as List) {'k': (l as List)[0], 't': l[1]},
  ],
  if (r['a'] != null) 'align': r['a'],
  if (r['c'] != null) 'conclusion': r['c'],
  if (r['s'] != null) 'source': r['s'],
};
