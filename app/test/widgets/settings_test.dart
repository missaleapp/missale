import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/data/missal_repository.dart';
import 'package:missale/features/settings/settings.dart';
import 'package:missale/features/settings/settings_screen.dart';
import 'package:missale/main.dart';

import '../helpers.dart';

void main() {
  test('choices made before the app language are kept', () async {
    // The translation chosen became the app's language; "Latin only" a
    // translation turned off.
    final s = await testSettings({'translation': 'pt', 'layout': 'latinOnly'});
    expect(s.appLanguage, 'pt');
    expect(s.translation, 'pt');
    expect(s.showTranslation, isFalse);
    expect(s.layout, BilingualLayout.auto);
    final fresh = await testSettings();
    expect(fresh.showTranslation, isTrue);
    expect(fresh.appLanguage, 'en'); // the test device's language
  });

  testWidgets('the menus follow the app language', (tester) async {
    final s = await testSettings({'appLanguage': 'pt'});
    await tester.pumpWidget(
      MissaleApp(settings: s, repository: MissalRepository()),
    );
    expect(
      find.text(
        'Apenas as partes comuns a toda Missa, sem as leituras e orações do dia',
      ),
      findsOneWidget,
    );
    s.appLanguage = 'es';
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Solo las partes comunes a toda Misa, sin las lecturas ni oraciones del día',
      ),
      findsOneWidget,
    );
  });

  Future<void> openSettings(WidgetTester tester, Settings s) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MissaleApp(settings: s, repository: MissalRepository()),
    );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(builder: (_) => SettingsScreen(settings: s)),
        );
    await tester.pumpAndSettle();
  }

  // A Text.rich's span, inside the root span with the inherited style.
  TextStyle spanStyle(WidgetTester tester, String text) {
    final rich = tester
        .widgetList<RichText>(find.byType(RichText))
        .firstWhere((t) => t.text.toPlainText().contains(text));
    return ((rich.text as TextSpan).children!.first as TextSpan).style!;
  }

  double sampleSize(WidgetTester tester) =>
      spanStyle(tester, 'consectetur').fontSize!;

  testWidgets('the sample follows the font and the size chosen', (
    tester,
  ) async {
    final s = await testSettings();
    await openSettings(tester, s);
    await tester.scrollUntilVisible(
      find.text('Lorem ipsum'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Lorem ipsum'), findsOneWidget);
    await tester.ensureVisible(find.text('Junicode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Junicode'));
    await tester.pumpAndSettle();
    expect(s.font, 'Junicode');
    expect(spanStyle(tester, 'consectetur').fontFamily, 'Junicode');

    // Dragging moves the sample at once; the setting when let go.
    final before = sampleSize(tester);
    await tester.ensureVisible(find.byType(Slider));
    await tester.pumpAndSettle();
    final slider = tester.getCenter(find.byType(Slider));
    final gesture = await tester.startGesture(slider);
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(sampleSize(tester), greaterThan(before));
    expect(s.textScale, 1.0);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(s.textScale, greaterThan(1.0));
    expect(sampleSize(tester), closeTo(19 * s.textScale, 0.01));
  });

  testWidgets('the people\'s answers are in bold when asked', (tester) async {
    FontWeight? weight(WidgetTester tester, String text) =>
        spanStyle(tester, text).fontWeight;

    await openOrdinary(tester, await testSettings({'boldResponses': true}));
    expect(weight(tester, 'Ad Deum, qui lætíficat'), FontWeight.w700);
    expect(weight(tester, 'Introíbo ad altáre Dei'), isNot(FontWeight.w700));

    await openOrdinary(tester, await testSettings());
    expect(weight(tester, 'Ad Deum, qui lætíficat'), isNot(FontWeight.w700));
  });

  testWidgets('compact text shows the count with the speakers', (tester) async {
    await openOrdinary(
      tester,
      await testSettings({'compactText': true, 'showTranslation': false}),
    );
    expect(textContaining('S./M. (3×) Kýrie, eléison.'), findsNWidgets(2));
    expect(textContaining('M./S. (3×) Christe, eléison.'), findsOneWidget);
    expect(textContaining('(2×) Agnus Dei'), findsOneWidget);
  });

  testWidgets(
    'only the day\'s own texts: no Ordinary in the text or the menu',
    (tester) async {
      final s = await testSettings({'propersOnly': true});
      await openDayMass(tester, s, DateTime(2024, 12, 4));
      expect(textContaining('Petrum Chrysólogum'), findsWidgets);
      expect(textContaining('Kýrie, eléison'), findsNothing);
      expect(textContaining('Sursum corda'), findsNothing);
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(find.text('Oratio'), findsWidgets);
      expect(find.text('Kyrie'), findsNothing);
      expect(find.text('Incipit'), findsNothing);
    },
  );

  testWidgets('the translation is switched on and off in the settings', (
    tester,
  ) async {
    final s = await testSettings({'appLanguage': 'es'});
    await tester.pumpWidget(
      MissaleApp(settings: s, repository: MissalRepository()),
    );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(builder: (_) => SettingsScreen(settings: s)),
        );
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Disposición'), findsOneWidget); // the layout, shown
    await tester.ensureVisible(find.text('Traducción'));
    await tester.tap(find.text('Traducción'));
    await tester.pumpAndSettle();
    expect(s.showTranslation, isFalse);
    expect(find.text('Disposición'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Português'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(s.appLanguage, 'pt');
    expect(find.text('Tradução'), findsOneWidget);
  });
}
