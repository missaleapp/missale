/// Reports which liturgical/Latin glyphs each bundled font covers.
///
/// Usage: dart run bin/check_glyphs.dart ../app/assets/fonts
library;

import 'dart:io';
import 'dart:typed_data';

const glyphs = {
  'æ': 0x00E6,
  'Æ': 0x00C6,
  'œ': 0x0153,
  'Œ': 0x0152,
  'ǽ': 0x01FD,
  'á': 0x00E1,
  'é': 0x00E9,
  'í': 0x00ED,
  'ó': 0x00F3,
  'ú': 0x00FA,
  'ý': 0x00FD,
  '℣': 0x2123,
  '℟': 0x211F,
  '✠': 0x2720,
  '†': 0x2020,
  '☩': 0x2629,
};

void main(List<String> args) {
  final dir = Directory(args.isEmpty ? '../app/assets/fonts' : args.first);
  final fonts = dir.listSync().whereType<File>().where(
    (f) => f.path.endsWith('.ttf') || f.path.endsWith('.otf'),
  );
  for (final f in fonts) {
    final cmap = readCmap(f.readAsBytesSync());
    final missing = glyphs.entries.where((e) => !cmap.contains(e.value));
    final name = f.uri.pathSegments.last;
    print(
      missing.isEmpty
          ? '$name: all present'
          : '$name: missing ${missing.map((e) => e.key).join(' ')}',
    );
  }
}

/// Returns the set of code points mapped by the font's Unicode cmap
/// (formats 4 and 12).
Set<int> readCmap(Uint8List bytes) {
  final d = ByteData.sublistView(bytes);
  final numTables = d.getUint16(4);
  int? cmapOff;
  for (var i = 0; i < numTables; i++) {
    final rec = 12 + i * 16;
    if (String.fromCharCodes(bytes.sublist(rec, rec + 4)) == 'cmap') {
      cmapOff = d.getUint32(rec + 8);
    }
  }
  if (cmapOff == null) return {};
  final result = <int>{};
  final n = d.getUint16(cmapOff + 2);
  for (var i = 0; i < n; i++) {
    final sub = cmapOff + d.getUint32(cmapOff + 4 + i * 8 + 4);
    final format = d.getUint16(sub);
    if (format == 4) {
      final segX2 = d.getUint16(sub + 6);
      final ends = sub + 14, starts = ends + segX2 + 2;
      for (var s = 0; s < segX2; s += 2) {
        final start = d.getUint16(starts + s), end = d.getUint16(ends + s);
        for (var c = start; c <= end && c != 0xFFFF; c++) {
          result.add(c);
        }
      }
    } else if (format == 12) {
      final groups = d.getUint32(sub + 12);
      for (var g = 0; g < groups; g++) {
        final o = sub + 16 + g * 12;
        final start = d.getUint32(o), end = d.getUint32(o + 4);
        if (end - start < 0x10000) {
          for (var c = start; c <= end; c++) {
            result.add(c);
          }
        }
      }
    }
  }
  return result;
}
