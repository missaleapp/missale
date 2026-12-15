import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/labels.dart';
import 'package:missale/features/mass/day_masthead.dart';
import 'package:missale/features/settings/settings.dart';
import 'package:missale/l10n/app_localizations.dart';
import 'package:missale/ui/theme.dart';

import '../helpers.dart';

void main() {
  final date = DateTime(2026, 11, 8);

  Future<void> show(WidgetTester tester, AppTheme theme) {
    final mass = readCalendar().day(date);
    return tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(theme, 'EB Garamond'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DayMasthead(
            date: date,
            lang: 'en',
            titles: [mass.title],
            selected: 0,
            mass: mass,
            translatedTitle: null,
            onDate: (_) {},
            onPickDate: () {},
            onMass: (_) {},
          ),
        ),
      ),
    );
  }

  String rank() {
    final mass = readCalendar().day(date);
    return rankAndColor(mass.rank, mass.color.name, 'en');
  }

  testWidgets('the colour is shown by a chasuble beside its name', (
    tester,
  ) async {
    await show(tester, AppTheme.classic);
    expect(find.byType(VestmentIcon), findsOneWidget);
    expect(find.text(rank()), findsOneWidget);
  });

  testWidgets('e-ink has the name alone', (tester) async {
    await show(tester, AppTheme.eink);
    expect(find.byType(VestmentIcon), findsNothing);
    expect(find.text(rank()), findsOneWidget);
  });

  testWidgets('e-ink chips: black text, white on the selected one', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(AppTheme.eink, 'EB Garamond'),
        home: Scaffold(
          body: Row(
            children: [
              ChoiceChip(
                label: const Text('chosen'),
                selected: true,
                onSelected: (_) {},
              ),
              ChoiceChip(
                label: const Text('other'),
                selected: false,
                onSelected: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    Color? colorOf(String text) => DefaultTextStyle.of(
      tester.element(find.text(text)),
    ).style.color;
    expect(colorOf('chosen'), Colors.white);
    expect(colorOf('other'), Colors.black);
  });
}
