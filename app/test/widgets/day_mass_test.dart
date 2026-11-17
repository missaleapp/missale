import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  goodFridayTests();
  testWidgets("a Saint's day: title, class, colour and Propers", (
    tester,
  ) async {
    await openDayMass(
      tester,
      await testSettings({'appLanguage': 'pt'}),
      DateTime(2024, 12, 4),
    );
    expect(
      find.text(
        'S. Petri Chrysologi Episcopi Confessoris et Ecclesiæ Doctoris',
      ),
      findsOneWidget,
    );
    expect(find.text('3.ª classe · branco'), findsOneWidget);
    expect(find.text('Quarta-feira, 4 de dezembro de 2024'), findsOneWidget);
    expect(textContaining('Petrum Chrysólogum'), findsOneWidget);
    expect(textContaining('Comemoração de'), findsWidgets);
  });

  testWidgets('the next day, and back to the chosen date', (tester) async {
    await openDayMass(tester, await testSettings(), DateTime(2024, 12, 4));
    await tester.tap(find.byTooltip('Next day'));
    await tester.pumpAndSettle();
    expect(find.text('Feria V infra Hebdomadam I Adventus'), findsOneWidget);
    expect(find.text('Thursday, 5 December 2024'), findsOneWidget);
  });

  testWidgets('Christmas offers its three Masses', (tester) async {
    await openDayMass(tester, await testSettings(), DateTime(2024, 12, 25));
    expect(find.byType(ChoiceChip), findsNWidgets(3));
    expect(textContaining('Dóminus dixit ad me'), findsWidgets);
    await tester.tap(
      find.widgetWithText(ChoiceChip, 'In die Nativitatis Domini'),
    );
    await tester.pumpAndSettle();
    expect(textContaining('Puer natus est nobis'), findsWidgets);
    expect(textContaining('Dóminus dixit ad me'), findsNothing);
  });

  testWidgets('Holy Thursday opens on the evening Mass', (tester) async {
    await openDayMass(tester, await testSettings(), DateTime(2025, 4, 17));
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Feria Quinta in Cœna Domini'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('All Souls is a Requiem', (tester) async {
    await openDayMass(tester, await testSettings(), DateTime(2024, 11, 2));
    expect(textContaining('Réquiem ætérnam'), findsWidgets);
    expect(find.byTooltip('Form of the Mass'), findsNothing);
  });
}

void goodFridayTests() {
  testWidgets('Good Friday shows its liturgy, not a Mass', (tester) async {
    await openDayMass(
      tester,
      await testSettings({'showTranslation': false}),
      DateTime(2026, 4, 3),
    );
    expect(textContaining('Solemnis Actio liturgica'), findsWidgets);
    expect(find.text('Kyrie'), findsNothing);
    expect(textContaining('Pater, si non potest'), findsNothing);
  });
}
