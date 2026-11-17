import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

double _scrollOffset(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable).last).position.pixels;

void main() {
  testWidgets('page mode turns pages with volume keys and taps', (
    tester,
  ) async {
    await openOrdinary(tester, await testSettings({'pageMode': true}));
    expect(_scrollOffset(tester), 0);

    final handled = await tester.sendKeyEvent(
      LogicalKeyboardKey.audioVolumeDown,
    );
    await tester.pump();
    expect(handled, isTrue, reason: 'handled keys do not change the volume');
    final page2 = _scrollOffset(tester);
    expect(page2, greaterThan(600));

    await tester.tapAt(const Offset(350, 400)); // right side: next
    await tester.pump();
    expect(_scrollOffset(tester), greaterThan(page2));

    await tester.tapAt(const Offset(40, 400)); // left side: previous
    await tester.pump();
    expect(_scrollOffset(tester), closeTo(page2, 0.5));

    await tester.sendKeyEvent(LogicalKeyboardKey.audioVolumeUp);
    await tester.pump();
    expect(_scrollOffset(tester), 0);
    expect(find.textContaining(RegExp(r'^1 / [0-9]+$')), findsOneWidget);
  });

  testWidgets('volume keys are left alone when page mode is off', (
    tester,
  ) async {
    await openOrdinary(tester, await testSettings());
    expect(
      await tester.sendKeyEvent(LogicalKeyboardKey.audioVolumeDown),
      isFalse,
    );
  });

  for (final (name, prefs, size) in [
    ('stacked, Portuguese', {'appLanguage': 'pt'}, const Size(400, 800)),
    (
      'side by side, large text',
      {'appLanguage': 'en', 'layout': 'sideBySide', 'textScale': 1.6},
      const Size(420, 820),
    ),
  ]) {
    testWidgets('page mode ($name): no line cut at either edge, to the end', (
      tester,
    ) async {
      await openOrdinary(
        tester,
        await testSettings({'pageMode': true, ...prefs}),
        size: size,
      );
      await tester.pumpAndSettle();
      final total = int.parse(
        RegExp(r'/ (\d+)').firstMatch(pageLabel(tester))![1]!,
      );
      for (var page = 1; page <= total; page++) {
        expect(pageLabel(tester), '$page / $total');
        final top = tester
            .getBottomLeft(find.byKey(const Key('page-mask-top')))
            .dy;
        final bottom = tester.getTopLeft(find.byKey(const Key('page-mask'))).dy;
        for (final e in find.byType(RichText).evaluate()) {
          final o = e.renderObject;
          if (o is! RenderParagraph || !o.attached || !o.hasSize) continue;
          final dy = o.localToGlobal(Offset.zero).dy;
          final length = o.text.toPlainText().length;
          for (final b in o.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: length),
          )) {
            final (lt, lb) = (dy + b.top, dy + b.bottom);
            final crossesTop = lt < top - 0.5 && lb > top + 0.5;
            final crossesBottom = lt < bottom - 0.5 && lb > bottom + 0.5;
            expect(
              crossesTop || crossesBottom,
              isFalse,
              reason:
                  'page $page: "${o.text.toPlainText().substring(0, min(40, length))}"',
            );
          }
        }
        // A heading is never the last thing on its page: the text it
        // introduces starts on the same page.
        // Where a text starts and ends, if it starts on this page.
        (double, double)? span(Element e) {
          final box = e.renderObject! as RenderBox;
          final y = box.localToGlobal(Offset.zero).dy;
          return y >= top - 0.5 && y < bottom ? (y, y + box.size.height) : null;
        }

        final starts = [
          for (final e in find.byType(RichText).evaluate()) ?span(e)?.$1,
        ];
        for (final heading in ['Credo', 'Gloria', 'Canon', 'Kyrie']) {
          for (final e in find.text(heading).evaluate()) {
            final end = span(e)?.$2;
            if (end == null) continue;
            expect(
              starts.any((y) => y > end - 1),
              isTrue,
              reason: 'page $page: "$heading" is the last thing on the page',
            );
          }
        }
        if (page == total) {
          // The last page reaches the end of the Leonine prayers.
          final last = find.byWidgetPredicate(
            (w) =>
                w is RichText &&
                w.text.toPlainText().contains('Miserére nobis'),
          );
          expect(
            last.evaluate().any((e) {
              final box = e.renderObject! as RenderBox;
              final y = box.localToGlobal(Offset.zero).dy;
              return y >= top - 0.5 && y + box.size.height <= bottom + 0.5;
            }),
            isTrue,
            reason: 'the end of the Mass is visible on the last page',
          );
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('in page mode every section starts on a new page', (
    tester,
  ) async {
    await openOrdinary(tester, await testSettings({'pageMode': true}));
    await tester.pumpAndSettle();
    final total = int.parse(
      RegExp(r'/ (\d+)').firstMatch(pageLabel(tester))![1]!,
    );
    final seen = <String>{};
    for (var page = 1; page <= total; page++) {
      final top = tester
          .getBottomLeft(find.byKey(const Key('page-mask-top')))
          .dy;
      final bottom = tester.getTopLeft(find.byKey(const Key('page-mask'))).dy;
      // Section titles visible on this page: at most one, and it comes
      // first (nothing from another section above it).
      final titles = <(double, String)>[];
      for (final title in [
        'Kyrie',
        'Oratio',
        'Lectio',
        'Credo',
        'Canon',
        'Conclusio',
      ]) {
        for (final e in find.text(title).evaluate()) {
          final y = (e.renderObject! as RenderBox)
              .localToGlobal(Offset.zero)
              .dy;
          if (y >= top && y < bottom) titles.add((y, title));
        }
      }
      expect(
        titles.length,
        lessThanOrEqualTo(1),
        reason: 'page $page: $titles',
      );
      if (titles.isNotEmpty) {
        seen.add(titles.single.$2);
        expect(
          titles.single.$1 - top,
          lessThan(40),
          reason: '${titles.single.$2} starts page $page',
        );
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
    }
    expect(seen, containsAll(['Kyrie', 'Credo', 'Canon', 'Conclusio']));
  });
}
