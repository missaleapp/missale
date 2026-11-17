import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/main.dart';
import 'package:missale/data/missal_repository.dart';

import '../helpers.dart';

void main() {
  testWidgets('the Masses for occasions open from home, without a date', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = await testSettings({'appLanguage': 'en', 'translation': 'en'});
    final repo = MissalRepository();
    await tester.runAsync(() async {
      await Future.wait(['la', 'en'].map(repo.load));
      await Future.wait(['la', 'en'].map(repo.loadPropers));
      await repo.loadGuide();
      await repo.loadCalendar();
      await repo.loadChant();
    });
    await tester.pumpWidget(MissaleApp(settings: s, repository: repo));
    await tester.scrollUntilVisible(find.text('Missæ votivæ'), 200);
    await tester.tap(find.text('Missæ votivæ'));
    await tester.pump();
    await tester.runAsync(() async {});
    await tester.pumpAndSettle();

    // The most used first, then grouped as the Missal groups them.
    expect(find.text('Missæ frequentiores'), findsOneWidget);
    expect(find.text('Missa votiva pro Sponsis'), findsOneWidget);
    final daily = find.text('Missa quotidiana Defunctorum');
    await tester.scrollUntilVisible(
      daily,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Missæ Defunctorum'), findsOneWidget);
    expect(find.text('Masses for the Dead'), findsOneWidget);
    // A Mass the calendar names has its title in the app's language too.
    await tester.scrollUntilVisible(
      find.text('All Souls: First Mass'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.scrollUntilVisible(
      daily,
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(daily);
    await tester.pumpAndSettle();
    await tester.tap(daily);
    // The screen's loads complete in the real zone, one await after another.
    for (var i = 0; i < 5; i++) {
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    }
    await tester.pumpAndSettle();

    // The Mass, with its title and no date or day navigation.
    expect(find.text('Missa quotidiana Defunctorum'), findsWidgets);
    expect(find.byTooltip('Previous day'), findsNothing);
    expect(textContaining('Réquiem ætérnam'), findsWidgets);
  });
}
