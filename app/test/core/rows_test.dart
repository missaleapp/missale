import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/ordo.dart';
import 'package:missale/core/rows.dart';

void main() {
  OrdoBlock block(List<(LineKind, String)> lines, [List<(int, int)>? align]) =>
      OrdoBlock(null, [for (final (k, t) in lines) OrdoLine(k, t)], align);

  group('buildRows', () {
    final latin = block([
      (LineKind.rubric, 'Signat se, dicens:'),
      (LineKind.versicle, 'Adjutórium nostrum'),
      (LineKind.response, 'Qui fecit cælum et terram.'),
    ]);
    final english = block(
      [
        (LineKind.rubric, 'The priest signs himself:'),
        (LineKind.priest, 'Our help is in the Name of the Lord.'),
        (LineKind.server, 'Who made heaven and earth.'),
      ],
      [(1, 1), (1, 1)],
    );

    test('pairs sentences and keeps rubrics only in the translation', () {
      final rows = buildRows(latin, english, 'en', showRubrics: true);
      expect(rows, hasLength(3));
      expect((rows[0] as SingleRow).line.text, 'The priest signs himself:');
      final pair = rows[1] as PairRow;
      expect(pair.latin.single.text, 'Adjutórium nostrum');
      expect(pair.other.single.text, 'Our help is in the Name of the Lord.');
    });

    test('follows the alignment when a translation splits a sentence', () {
      final split = block(
        [
          (LineKind.priest, 'Our help is'),
          (LineKind.priest, 'in the Name of the Lord.'),
          (LineKind.server, 'Who made heaven and earth.'),
        ],
        [(1, 2), (1, 1)],
      );
      final rows = buildRows(latin, split, 'en', showRubrics: false);
      expect(rows, hasLength(2));
      expect((rows[0] as PairRow).other, hasLength(2));
      expect(
        (rows[1] as PairRow).other.single.text,
        'Who made heaven and earth.',
      );
    });

    test('Latin only keeps the Latin rubrics', () {
      final rows = buildRows(latin, null, null, showRubrics: true);
      expect((rows[0] as SingleRow).lang, 'la');
      expect(rows.whereType<PairRow>().every((r) => r.other.isEmpty), isTrue);
    });

    test('hiding rubrics removes them', () {
      final rows = buildRows(latin, english, 'en', showRubrics: false);
      expect(rows.whereType<SingleRow>(), isEmpty);
    });
  });
}
