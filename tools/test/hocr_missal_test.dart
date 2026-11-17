import 'package:missale_tools/hocr_missal.dart';
import 'package:missale_tools/missal_fill.dart';
import 'package:test/test.dart';

/// One word of hOCR at (x0, y0)–(x1, y1).
String _w(int x0, int y0, int x1, int y1, String t) =>
    '<span class="ocrx_word" title="bbox $x0 $y0 $x1 $y1; x_wconf 90">$t</span>';

/// A page of two columns whose OCR lines run across both, as in the scans:
/// a centred heading, then Latin on the left and English on the right on
/// the same rows; then a page where the sides are swapped.
final _hocr = [
  '<div class="ocr_page" title="bbox 0 0 2000 3000">',
  // Running head, at the top.
  _w(700, 100, 1300, 160, 'JAN. 31—ST. JOHN BOSCO'),
  // "Prayer", centred over the gutter.
  _w(900, 400, 1100, 460, 'Prayer'),
  _w(200, 500, 300, 560, 'EUS,'), _w(320, 500, 420, 560, 'qui'),
  _w(440, 500, 800, 560, 'sanctum'),
  _w(1100, 500, 1200, 560, 'cop,'), _w(1220, 500, 1320, 560, 'who'),
  _w(1340, 500, 1500, 560, 'hath'), _w(1520, 500, 1700, 560, 'raised'),
  _w(200, 570, 500, 630, 'Joánnem'), _w(520, 570, 900, 630, 'excitásti'),
  _w(1100, 570, 1300, 630, 'up'), _w(1320, 570, 1500, 630, 'Saint'),
  _w(1520, 570, 1700, 630, 'John'),
  // More rows, as on a real page (the gutter is where rows leave a gap).
  for (var y = 640; y < 1200; y += 70) ...[
    _w(200, y, 900, y + 60, 'et'),
    _w(1100, y, 1700, y + 60, 'and'),
  ],
  _w(800, 2900, 1000, 2950, 'Google'),
  '</div>',
  '<div class="ocr_page" title="bbox 0 0 2000 3000">',
  // The paragraph goes on overleaf, English now on the left.
  _w(200, 300, 400, 360, 'Bosco'), _w(420, 300, 600, 360, 'of'),
  _w(620, 300, 800, 360, 'youth.'),
  _w(1100, 300, 1400, 360, 'adolescéntium'),
  _w(1420, 300, 1700, 360, 'patrem.'),
  '</div>',
].join('\n');

void main() {
  test('columns are rebuilt from the words, across pages', () {
    final entries = parseMissal(hocrToMissalText(_hocr), ocr: true);
    expect(entries, hasLength(1));
    final e = entries.single;
    expect(e.heading, 'COLLECT');
    expect(e.latin, startsWith('EUS, qui sanctum Joánnem excitásti et'));
    expect(e.latin, endsWith('adolescéntium patrem.'));
    // The misread initial ("cop" for "O God") is restored; the running
    // head and the watermark are left out.
    expect(
      e.translation,
      startsWith('O God, who hath raised up Saint John and'),
    );
    expect(e.translation, endsWith('Bosco of youth.'));
    expect(e.ocr, isTrue);
  });

  test('lost initials and capitals at the start of a text', () {
    expect(restoreInitial('ND God gave'), 'And God gave');
    expect(restoreInitial('N THY loving kindness'), 'In Thy loving kindness');
    expect(restoreInitial('GRACIOUSLY hear'), 'Graciously hear');
    expect(restoreInitial('HE shall rule'), 'He shall rule'); // a word itself
    expect(restoreInitial('HE LORD is'), 'The Lord is'); // T lost
    expect(restoreInitial('N Continuation of'), 'Continuation of');
  });

  test('an OCR text is held back when a word is not English', () {
    final known = vocabularyOf([
      'To me Thy friends O God are made exceedingly honorable',
    ]);
    expect(
      unknownWords(
        'To me Thy friends, O God, are made exceedingly honorable',
        known,
      ),
      isEmpty,
    );
    expect(
      unknownWords(
        'Me Thy friends, O God, Im are made exceedingly o norable',
        known,
      ),
      ['Im', 'norable'],
    );
    expect(unknownWords('Thy friends II are made', known), ['II']);
  });
}
