import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/pagination.dart';

void main() {
  group('paginate', () {
    List<ReaderPage> pages(
      List<Span> units, {
      List<Span> lines = const [],
      List<double> sections = const [],
      double viewport = 800,
      required double height,
    }) => paginate(
      units: units,
      lines: lines,
      sectionStarts: sections,
      viewport: viewport,
      contentHeight: height,
      margin: 0,
    );

    test('breaks between units, never inside one', () {
      final p = pages([
        (0, 300),
        (300, 700),
        (700, 900),
        (900, 1500),
      ], height: 1500);
      expect([for (final x in p) x.start], [0, 700]);
      expect(p.first.end, 700);
    });

    test('breaks a tall unit between lines, not through one', () {
      // One 2000px unit made of 50px lines.
      final lines = [for (var y = 0.0; y < 2000; y += 50) (y + 5, y + 45)];
      final p = pages([(0, 2000)], lines: lines, height: 2000);
      for (final page in p) {
        for (final (top, bottom) in lines) {
          final cut = top < page.end - 0.5 && bottom > page.end + 0.5;
          expect(cut, isFalse, reason: 'line $top-$bottom cut at ${page.end}');
        }
      }
      expect(p.length, 3);
    });

    test('a break must be clean in both columns (side by side)', () {
      // Latin lines every 50px, translation (smaller) lines every 40px:
      // the columns only share a gap now and then.
      final lines = [
        for (var y = 0.0; y < 1600; y += 50) (y, y + 40),
        for (var y = 0.0; y < 1600; y += 40) (y, y + 30),
      ];
      final p = pages([(0, 1600)], lines: lines, height: 1600);
      for (final page in p.take(p.length - 1)) {
        expect(
          lines.any((l) => l.$1 < page.end - 0.5 && l.$2 > page.end + 0.5),
          isFalse,
          reason: 'break at ${page.end}',
        );
      }
    });

    test('a heading never ends a page; it moves with its text', () {
      // Heading 600-700, then a 300px prayer that does not fit.
      final p = pages([(0, 600), (600, 700), (700, 1000)], height: 1000);
      expect(p.first.end, 700); // without keep-with-next: heading alone
      final glued = paginate(
        units: [(0, 600), (600, 700), (700, 1000)],
        lines: const [],
        sectionStarts: const [],
        keepWithNext: [(600, 700)],
        viewport: 800,
        contentHeight: 1000,
        margin: 0,
      );
      expect(glued.first.end, 600);
      expect(glued[1].start, 600);
    });

    test('a heading followed by a long text fills the page by lines', () {
      // Page starts with a heading; the prayer after it is taller than a page.
      final lines = [for (var y = 100.0; y < 2000; y += 50) (y, y + 40)];
      final p = paginate(
        units: [(0, 100), (100, 2000)],
        lines: lines,
        sectionStarts: const [],
        keepWithNext: [(0, 100)],
        viewport: 800,
        contentHeight: 2000,
        margin: 0,
      );
      expect(p.first.end, greaterThan(700)); // not just the heading
    });

    test('each section starts a page', () {
      final p = pages(
        [(0, 100), (100, 200), (200, 300)],
        sections: [100, 200],
        height: 300,
      );
      expect([for (final x in p) x.start], [0, 100, 200]);
    });

    test(
      'the last pages scroll only as far as possible and still end the text',
      () {
        final p = pages([(0, 700), (700, 1000)], height: 1000);
        expect(p.last.end, 1000);
        expect(p.last.offset, 200); // 1000 - 800: the scroll limit
        expect(p.last.start, 700); // the band 200-700 is masked
      },
    );

    test(
      'with blank space after the text, the last page starts at the top',
      () {
        final p = paginate(
          units: [(0, 700), (700, 1000)],
          lines: const [],
          sectionStarts: const [],
          viewport: 800,
          contentHeight: 1000,
          maxOffset: 1000, // the reader adds a blank screen after the text
          margin: 0,
        );
        expect(p.last.start, 700);
        expect(p.last.offset, 700);
      },
    );

    test('pageAt finds the page showing a position', () {
      final p = pages(
        [(0, 500), (500, 1000), (1000, 1500)],
        viewport: 600,
        height: 1500,
      );
      expect(pageAt(p, 0), 0);
      expect(pageAt(p, 1200), p.length - 1);
    });
  });
}
