import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/chant.dart';
import 'package:missale/data/missal_repository.dart';
import 'package:missale/features/ordinary/section_view.dart';
import 'package:missale/main.dart';
import 'package:missale/ui/reader/paged_reader.dart';
import 'package:missale/ui/screen_metrics.dart';
import 'package:missale/ui/widgets/row_view.dart';

import '../helpers.dart';

ChantScore _score() {
  ChantFile f(String key, double width) =>
      ChantFile('1.$key.score', width, 100, const [(0, 100)]);
  return ChantScore(
    id: 1,
    incipit: 'x',
    mode: null,
    source: null,
    transcriber: null,
    vatican: true,
    files: {'n': f('n', 9), 'm': f('m', 12), 'w': f('w', 15)},
  );
}

void main() {
  test('an engraving is chosen by the column\'s real width', () {
    final s = _score();
    String pick(double cm) => s.fileFor(cm * 63, pxPerCm: 63)!.file;
    expect(pick(6), '1.n.score'); // a phone: the narrowest, smaller
    expect(pick(9.5), '1.n.score'); // a 7" reader: at its printed size
    expect(pick(10.5), '1.m.score'); // the middle one at 87%
    expect(pick(13), '1.w.score');
    // The same 680 logical pixels are 10.8 cm on a nominal screen but under
    // 7 cm on a reader whose logical pixels are small.
    expect(s.fileFor(680)!.file, '1.m.score');
    expect(s.fileFor(680, pxPerCm: 100)!.file, '1.n.score');
  });

  test('the interface grows where logical pixels are small', () {
    expect(ScreenMetrics.autoScale(ScreenMetrics.nominalPxPerCm), 1.0);
    expect(ScreenMetrics.autoScale(30), 1.0); // never smaller
    expect(ScreenMetrics.autoScale(80), closeTo(1.27, 0.01));
    expect(ScreenMetrics.autoScale(200), 1.6); // within reason
  });

  testWidgets('the interface size scales menus, not the reader\'s text', (
    tester,
  ) async {
    final s = await testSettings({'uiScale': 1.5});
    await openOrdinary(tester, s);
    final reader = tester.element(find.byType(PagedReader));
    final inside = tester.element(
      find
          .descendant(
            of: find.byType(PagedReader),
            matching: find.byType(RichText),
          )
          .first,
    );
    expect(MediaQuery.textScalerOf(reader).scale(10), 15);
    expect(MediaQuery.textScalerOf(inside).scale(10), 10);
  });

  test('the interface follows the text size, within limits', () {
    expect(ScreenMetrics.interfaceScale(1, 1), 1);
    expect(ScreenMetrics.interfaceScale(1.2, 1.5), closeTo(1.8, 0.001));
    expect(ScreenMetrics.interfaceScale(1, 0.6), 0.8);
    expect(ScreenMetrics.interfaceScale(1.6, 2), 2);
  });

  testWidgets('the text size scales menus and titles, once in the reader', (
    tester,
  ) async {
    final s = await testSettings({'textScale': 1.5});
    await openOrdinary(tester, s);
    final reader = tester.element(find.byType(PagedReader));
    expect(MediaQuery.textScalerOf(reader).scale(10), 15);
    // The body's size is its own; only a title is scaled.
    final title = tester.element(find.byType(Masthead));
    expect(MediaQuery.textScalerOf(title).scale(10), 15);
    final body = tester.element(
      find
          .descendant(
            of: find.byType(PagedReader),
            matching: find.byType(RowView),
          )
          .first,
    );
    expect(MediaQuery.textScalerOf(body).scale(10), 10);
  });

  for (final lang in translationLangs) {
    testWidgets('$lang: the largest text size fits the screens', (
      tester,
    ) async {
      final s = await testSettings({'appLanguage': lang, 'textScale': 2.0});
      await openOrdinary(tester, s);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.byType(Slider),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('home opens on the day\'s Mass; the Mass has a way home', (
    tester,
  ) async {
    final s = await testSettings();
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = MissalRepository();
    await tester.runAsync(repo.loadCalendar);
    await tester.pumpWidget(MissaleApp(settings: s, repository: repo));
    await tester.runAsync(() async {});
    await tester.pump();
    // The day's Mass comes before the Ordinary.
    final today = tester.getTopLeft(find.text('Missa hodierna'));
    final ordo = tester.getTopLeft(find.text('Ordo Missæ'));
    expect(today.dy, lessThan(ordo.dy));

    await openOrdinary(tester, s);
    expect(find.byTooltip('Home'), findsOneWidget);
    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Ordo Missæ'), findsOneWidget);
    expect(find.byType(PagedReader), findsNothing);
  });
}
