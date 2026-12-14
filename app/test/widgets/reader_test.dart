import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/ordo.dart';
import 'package:missale/features/ordinary/ordinary_screen.dart';

import '../helpers.dart';

void main() {
  testWidgets('each Latin sentence is followed by its translation', (
    tester,
  ) async {
    await openOrdinary(tester, await testSettings({'appLanguage': 'pt'}));
    final latin = tester.getTopLeft(
      textContaining('Introíbo ad altáre Dei').first,
    );
    final pt = tester.getTopLeft(
      textContaining('Eu irei até ao altar de Deus').first,
    );
    final nextLatin = tester.getTopLeft(
      textContaining('Ad Deum, qui lætíficat').first,
    );
    expect(pt.dy, greaterThan(latin.dy));
    expect(nextLatin.dy, greaterThan(pt.dy));
  });

  testWidgets('rubrics appear only in the translation language', (
    tester,
  ) async {
    await openOrdinary(tester, await testSettings({'appLanguage': 'pt'}));
    expect(textContaining('Sacerdos paratus cum ingreditur'), findsNothing);
    expect(
      textContaining('De pé, diante dos degraus do altar'),
      findsOneWidget,
    );
  });

  testWidgets('rubrics only: Latin prayers, translated rubrics', (
    tester,
  ) async {
    await openOrdinary(
      tester,
      await testSettings({'appLanguage': 'pt', 'rubricsOnly': true}),
    );
    expect(textContaining('Introíbo ad altáre Dei'), findsWidgets);
    expect(textContaining('Eu irei até ao altar de Deus'), findsNothing);
    expect(textContaining('Sacerdos paratus cum ingreditur'), findsNothing);
    expect(
      textContaining('De pé, diante dos degraus do altar'),
      findsOneWidget,
    );
  });

  testWidgets("the people's actions are marked inside the prayers", (
    tester,
  ) async {
    await openOrdinary(tester, await testSettings({'appLanguage': 'en'}));
    expect(textContaining('● mea culpa'), findsWidgets);
    // Kneeling is the reverence at the foot of the altar: no bow added.
    expect(textContaining('↓ Glória Patri'), findsNothing);
    // Kneeling at Et incarnatus, standing again at Crucifixus.
    expect(textContaining('▼ Et incarnátus est'), findsWidgets);
    expect(textContaining('▲ Crucifíxus'), findsWidgets);
  });

  testWidgets('Latin only shows the Latin rubrics', (tester) async {
    await openOrdinary(tester, await testSettings({'showTranslation': false}));
    expect(textContaining('Sacerdos paratus cum ingreditur'), findsOneWidget);
  });

  testWidgets('no Divinum Officium markup leaks into the text', (tester) async {
    for (final lang in translationLangs) {
      await openOrdinary(tester, await testSettings({'translation': lang}));
      expect(textContaining('~'), findsNothing, reason: lang);
      expect(textContaining('&'), findsNothing, reason: lang);
      expect(textContaining('wait1'), findsNothing, reason: lang);
    }
  });

  testWidgets('Low Mass keeps the Lavabo and Orate fratres', (tester) async {
    await openOrdinary(tester, await testSettings());
    expect(textContaining('Lavábo inter innocéntes'), findsOneWidget);
    expect(textContaining('Oráte, fratres'), findsOneWidget);
  });

  testWidgets('Requiem form omits the psalm Judica me', (tester) async {
    final s = await testSettings();
    await openOrdinary(tester, s);
    expect(textContaining('discérne causam meam'), findsOneWidget);

    s.massForm = MassForm.requiem;
    await tester.pumpAndSettle();
    expect(textContaining('discérne causam meam'), findsNothing);
  });

  testWidgets('side by side, each sentence lines up with its translation', (
    tester,
  ) async {
    await openOrdinary(
      tester,
      await testSettings(),
      size: const Size(1200, 900),
    );
    for (final (la, en) in [
      ('Introíbo ad altáre Dei', 'I will go in to the altar of God'),
      ('Qui fecit cælum et terram', 'Who made heaven and earth'),
    ]) {
      final a = tester.getTopLeft(textContaining(la).first);
      final b = tester.getTopLeft(textContaining(en).first);
      expect(b.dx, greaterThan(a.dx));
      expect(b.dy, closeTo(a.dy, 1), reason: la);
    }
  });

  testWidgets("people's actions and explanations", (tester) async {
    final s = await testSettings({'appLanguage': 'pt'});
    await openOrdinary(tester, s);
    expect(textContaining('DE JOELHOS'), findsWidgets);
    expect(textContaining('Orações ao pé do altar'), findsNothing);

    s.showExplanations = true;
    s.showActions = false;
    await tester.pumpAndSettle();
    expect(textContaining('Orações ao pé do altar'), findsOneWidget);
    expect(textContaining('DE JOELHOS'), findsNothing);
  });

  testWidgets('the Home button in the menu returns to the home screen', (
    tester,
  ) async {
    await openOrdinary(tester, await testSettings());
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    // The app bar has one too (`screen_fit_test.dart`); this is the menu's.
    await tester.tap(find.byTooltip('Home').last);
    await tester.pumpAndSettle();
    // Back on the home screen, scrolled as it was left: at the entry that
    // opened the Ordinary (the title may be above the fold, not even built).
    expect(find.text('Ordo Missæ'), findsOneWidget);
    expect(find.byType(OrdinaryScreen), findsNothing);
  });

  testWidgets('silent prayers can be hidden', (tester) async {
    final s = await testSettings({'appLanguage': 'en'});
    await openOrdinary(tester, s);
    expect(textContaining('Te ígitur, clementíssime Pater'), findsOneWidget);

    s.hideSilent = true;
    await tester.pumpAndSettle();
    expect(textContaining('Te ígitur, clementíssime Pater'), findsNothing);
    expect(textContaining('The priest prays in silence.'), findsWidgets);
    expect(textContaining('HOC EST ENIM CORPUS MEUM'), findsOneWidget);
  });

  testWidgets('Latin inline rubrics show only in Latin-only mode', (
    tester,
  ) async {
    await openOrdinary(tester, await testSettings({'appLanguage': 'pt'}));
    expect(textContaining('Hic genuflectitur'), findsNothing);
    expect(textContaining('Percutit sibi pectus'), findsNothing);
    expect(textContaining('(genuflecte-se)'), findsNothing);
    expect(textContaining('(Aqui todos fazem genuflexão'), findsOneWidget);

    await openOrdinary(tester, await testSettings({'showTranslation': false}));
    expect(textContaining('(Hic genuflectitur)'), findsOneWidget);
  });

  testWidgets('the priest\'s actions appear translated inside the Latin', (
    tester,
  ) async {
    await openOrdinary(tester, await testSettings({'appLanguage': 'pt'}));
    // The Confiteor: the action sits in the Latin, in Portuguese...
    expect(
      textContaining('ópere: (Bate no peito três vezes, dizendo:) mea culpa'),
      findsWidgets,
    );
    // ...and is not repeated in the translation.
    expect(textContaining('(aqui baterá no peito'), findsNothing);
    expect(textContaining('Percutit sibi pectus'), findsNothing);
  });

  testWidgets('a Requiem says why there is no Gloria and no Credo', (
    tester,
  ) async {
    final s = await testSettings({'appLanguage': 'pt'});
    await openOrdinary(tester, s);
    expect(textContaining('Glória in excélsis'), findsOneWidget);
    expect(textContaining('não se diz o Glória'), findsNothing);

    s.massForm = MassForm.requiem;
    await tester.pumpAndSettle();
    expect(textContaining('Glória in excélsis'), findsNothing);
    expect(textContaining('Credo in unum Deum'), findsNothing);
    expect(
      textContaining('Nas Missas de defuntos não se diz o Glória.'),
      findsOneWidget,
    );
    expect(
      textContaining('Nas Missas de defuntos não se diz o Credo.'),
      findsOneWidget,
    );
  });

  testWidgets('e-ink and OLED themes', (tester) async {
    await openOrdinary(tester, await testSettings({'theme': 'eink'}));
    var theme = Theme.of(tester.element(find.text('Ordo Missæ').first));
    expect(theme.scaffoldBackgroundColor, const Color(0xFFFFFFFF));
    expect(theme.splashFactory, NoSplash.splashFactory);

    await openOrdinary(tester, await testSettings({'theme': 'oled'}));
    theme = Theme.of(tester.element(find.text('Ordo Missæ').first));
    expect(theme.scaffoldBackgroundColor, const Color(0xFF000000));
  });
}
