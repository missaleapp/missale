import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/data/missal_repository.dart';
import 'package:missale/main.dart';

import '../helpers.dart';

void main() {
  testWidgets('the articles about the Mass open from home, with the postures', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = await testSettings({'appLanguage': 'pt', 'translation': 'pt'});
    final repo = MissalRepository();
    await tester.runAsync(() async {
      await repo.loadGuide();
      await repo.loadKnowledge();
    });
    await tester.pumpWidget(MissaleApp(settings: s, repository: repo));
    await tester.scrollUntilVisible(find.text('De Missa'), 200);
    await tester.tap(find.text('De Missa'));
    await tester.pump();
    await tester.runAsync(() async {});
    await tester.pumpAndSettle();
    expect(find.text('As formas da Missa'), findsOneWidget);

    await tester.tap(find.text('As posturas dos fiéis'));
    await tester.pump();
    await tester.runAsync(() async {});
    await tester.pumpAndSettle();
    // The table: the forms as columns, each part a row, the guide's signs.
    expect(find.text('Dialogata'), findsOneWidget);
    expect(find.text('Orações ao pé do altar'), findsOneWidget);
    expect(find.text('▼'), findsWidgets);
    expect(find.textContaining('De joelhos'), findsWidgets); // the legend
  });
}
