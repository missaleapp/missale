import 'dart:io';

/// Turns `pdftotext -layout` of a two-column missal into running text: each
/// page cut at its gutter (the column, near the middle, that the fewest
/// lines use), each line at the space nearest the gutter; the left column,
/// then the right.
///
///   dart run bin/layout_columns.dart layout.txt columns.txt
void main(List<String> args) {
  final pages = File(
    args[0],
  ).readAsStringSync().replaceAll('\r', '').split('\f');
  final out = StringBuffer();
  for (final (n, page) in pages.indexed) {
    final lines = page.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) continue;
    final width = lines.map((l) => l.length).reduce((a, b) => a > b ? a : b);
    final used = List.filled(width + 1, 0);
    for (final l in lines) {
      for (var i = 0; i < l.length; i++) {
        if (l[i] != ' ') used[i]++;
      }
    }
    // The gutter: the least used column in the middle third.
    var gutter = width ~/ 2, best = 1 << 30;
    for (var i = width * 3 ~/ 10; i <= width * 7 ~/ 10; i++) {
      // A run of three: a real gap, not one space between words.
      final c =
          used[i] +
          (i + 1 <= width ? used[i + 1] : 0) +
          (i > 0 ? used[i - 1] : 0);
      if (c < best) {
        best = c;
        gutter = i;
      }
    }
    final left = StringBuffer(), right = StringBuffer();
    for (final l in lines) {
      if (l.length <= gutter) {
        left.writeln(l.trim());
        continue;
      }
      // The space nearest the gutter.
      var cut = -1;
      for (var d = 0; d < 12 && cut < 0; d++) {
        for (final i in [gutter - d, gutter + d]) {
          if (i > 0 && i < l.length && l[i] == ' ') {
            cut = i;
            break;
          }
        }
      }
      if (cut < 0) {
        // A heading across the page.
        left.writeln(l.trim());
        continue;
      }
      final a = l.substring(0, cut).trim(), b = l.substring(cut).trim();
      if (a.isNotEmpty) left.writeln(a);
      if (b.isNotEmpty) right.writeln(b);
    }
    out
      ..writeln('=== page ${n + 1}')
      ..write(left)
      ..write(right);
  }
  File(args[1]).writeAsStringSync(out.toString());
}
