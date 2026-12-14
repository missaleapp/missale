import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:missale/ui/widgets/row_view.dart';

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
    // The title, and the chip choosing it beside the Polish proper's
    // St Barbara.
    expect(
      find.text(
        'S. Petri Chrysologi Episcopi Confessoris et Ecclesiæ Doctoris',
      ),
      findsNWidgets(2),
    );
    expect(find.text('S. Barbaræ Virginis et Martyris'), findsOneWidget);
    expect(find.text('3.ª classe · branco'), findsOneWidget);
    expect(find.text('Quarta-feira, 4 de dezembro de 2024'), findsOneWidget);
    expect(textContaining('Petrum Chrysólogum'), findsOneWidget);
    expect(textContaining('Comemoração de'), findsWidgets);
    // The day's Gospel announcement keeps the Ordinary's ℣. (the priest
    // says it), the people's sign of the small crosses after it.
    expect(
      textContaining('℣. ⁺⁺⁺ Sequéntia ✠ sancti Evangélii'),
      findsOneWidget,
    );
  });

  testWidgets('the verses of the Gradual and Alleluia are ℣.', (tester) async {
    // DO writes no "V." where a verse follows its own reference.
    await openDayMass(
      tester,
      await testSettings({'appLanguage': 'en'}),
      DateTime(2026, 1, 11), // the Holy Family: Tempora/Epi1-0
    );
    expect(textContaining('℣. Beáti, qui hábitant'), findsOneWidget);
    expect(textContaining('℣. Vere tu es Rex'), findsOneWidget);
    // The Gradual's respond opens the chant: no sign.
    expect(textContaining('℣. Unam pétii'), findsNothing);
    expect(textContaining('Unam pétii'), findsOneWidget);
  });

  testWidgets('a text not from DO is marked, and the mark names its source', (
    tester,
  ) async {
    // Advent I: the Portuguese Preface is this missal's own.
    await openDayMass(
      tester,
      await testSettings({'appLanguage': 'pt'}),
      DateTime(2024, 12, 1),
    );
    // No note in the text...
    expect(textContaining('Fonte: Tradução deste missal.'), findsNothing);
    // ...but a mark, which names it when touched.
    final mark = find.byWidgetPredicate(
      (w) => w is SourceMark && w.source == 'Fonte: Tradução deste missal.',
      skipOffstage: false,
    );
    expect(mark, findsWidgets);
    await tester.ensureVisible(mark.first);
    await tester.pumpAndSettle();
    await tester.tap(mark.first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Fonte: Tradução deste missal.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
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

  testWidgets('a feast of a particular calendar is offered on its day', (
    tester,
  ) async {
    // 12 December 2026, a feria of Advent: Our Lady of Guadalupe beside it,
    // as DO's precedence would say her feast there, the feria commemorated.
    await openDayMass(
      tester,
      await testSettings({'appLanguage': 'pt'}),
      DateTime(2026, 12, 12),
    );
    final chip = find.widgetWithText(
      ChoiceChip,
      'Beatæ Mariæ Virginis de Guadalupe',
    );
    expect(chip, findsOneWidget);
    expect(find.text('Próprio das Américas'), findsNothing);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.text('Nossa Senhora de Guadalupe'), findsOneWidget);
    expect(find.text('Próprio das Américas'), findsOneWidget);
    expect(find.text('3.ª classe · branco'), findsOneWidget);
    expect(textContaining('Deus, qui sub beatíssimæ'), findsOneWidget);
    expect(textContaining('Salve, sancta parens'), findsWidgets);
    expect(textContaining('Comemoração de'), findsWidgets);
  });

  testWidgets('Our Lady Aparecida, from the Brazilian proper', (tester) async {
    // 12 October 2026, a feria: her Mass of the I class (Keckeisen's Latin,
    // this missal's Portuguese), the Immaculate Conception's chants.
    await openDayMass(
      tester,
      await testSettings({'appLanguage': 'pt'}),
      DateTime(2026, 10, 12),
    );
    await tester.tap(
      find.widgetWithText(
        ChoiceChip,
        'Beatæ Mariæ Virginis Immaculatæ de Apparecida, '
        'Brasiliæ Patronæ principalis',
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Nossa Senhora da Conceição Aparecida, Padroeira principal do Brasil',
      ),
      findsOneWidget,
    );
    expect(find.text('Próprio do Brasil'), findsOneWidget);
    expect(find.text('1.ª classe · branco'), findsOneWidget);
    expect(textContaining('Deus, qui per immaculátam'), findsOneWidget);
    expect(
      textContaining('pela imaculada Mãe do vosso Unigênito'),
      findsOneWidget,
    );
    expect(textContaining('Signum magnum'), findsWidgets);
    expect(textContaining('Gaudens gaudébo'), findsWidgets);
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
