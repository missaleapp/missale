import 'dart:convert';
import 'dart:io';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/chant.dart';

/// Every system of every score draws: the SVG library refuses a drawing
/// with more than 1000 references, which a whole Credo or Gloria has.
void main() {
  testWidgets('every system of every score draws, none empty', (tester) async {
    final book = ChantBook.fromJson(
      jsonDecode(File('assets/data/chant.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final failed = <String>[];
    var count = 0;
    for (final score in book.scores.values) {
      for (final f in score.files.values) {
        final svgs = book.systems(
          File('assets/chant/${f.file}').readAsStringSync(),
          f,
        );
        if (svgs.length != f.bands.length) failed.add('${f.file}: count');
        for (final (i, svg) in svgs.indexed) {
          count++;
          if (!svg.contains('<use')) failed.add('${f.file} #$i: empty');
          await tester.runAsync(() async {
            try {
              await vg.loadPicture(SvgStringLoader(svg), null);
            } catch (e) {
              failed.add('${f.file} #$i: $e');
            }
          });
        }
      }
    }
    expect(failed, isEmpty);
    expect(count, greaterThan(1000));
  });
}
