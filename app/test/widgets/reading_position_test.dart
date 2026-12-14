import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// The top of [finder]'s first widget on the screen.
double _top(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder.first).dy;

void main() {
  // A setting changed while reading keeps the reader at the same text.
  final prayer = textContaining('Credo in unum Deum');

  testWidgets('scrolling: the same text stays at the top after a change', (
    tester,
  ) async {
    final s = await testSettings({'appLanguage': 'en'});
    await openOrdinary(tester, s);
    await tester.scrollUntilVisible(prayer.first, 300);
    // The prayer's first line just below the top of the screen.
    await tester.drag(
      find.byType(Scrollable).last,
      Offset(0, 120 - _top(tester, prayer)),
    );
    await tester.pumpAndSettle();
    final before = _top(tester, prayer);

    for (final change in <void Function()>[
      () => s.textScale = 1.4,
      () => s.hideSilent = true,
      () => s.appLanguage = 'pt',
      () => s.showTranslation = false,
    ]) {
      change();
      await tester.runAsync(() async {});
      await tester.pumpAndSettle();
      // At its place, give or take what grows above it in its row (the
      // people's action).
      expect(_top(tester, prayer), closeTo(before, 100), reason: '$change');
    }
  });

  testWidgets('page mode: the page shows the same text after a change', (
    tester,
  ) async {
    final s = await testSettings({'appLanguage': 'en', 'pageMode': true});
    await openOrdinary(tester, s);
    final reader = find.byType(Scrollable).last;
    // The page keeps the unit at its top: here the Credo's heading, which
    // starts a page (the prayer itself may move to the next page as the
    // text grows).
    final heading = find.text('Credo', findRichText: true);
    bool atTop() {
      final y = _onPage(tester, heading, reader);
      return y != null && y < 200;
    }

    for (var i = 0; i < 145 && !atTop(); i++) {
      await tester.tapAt(const Offset(350, 400));
      await tester.pump();
    }
    expect(atTop(), isTrue);

    for (final change in <void Function()>[
      () => s.textScale = 1.4,
      () => s.appLanguage = 'pt',
      () => s.pageMode = false,
    ]) {
      change();
      await tester.runAsync(() async {});
      await tester.pumpAndSettle();
      expect(atTop(), isTrue, reason: '$change');
    }
  });
}

/// [finder]'s top if it is within the reader's view.
double? _onPage(WidgetTester tester, Finder finder, Finder reader) {
  final view = tester.getRect(reader);
  for (final e in finder.evaluate()) {
    final box = e.renderObject as RenderBox?;
    if (box == null || !box.hasSize) continue;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top >= view.top && top < view.bottom - 20) return top;
  }
  return null;
}
