/// Shared helpers for the tests: the bundled data, and opening the reader.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/calendar.dart';
import 'package:missale/core/guide.dart';
import 'package:missale/core/mass.dart';
import 'package:missale/core/languages.dart';
import 'package:missale/core/line_store.dart';
import 'package:missale/core/ordo.dart';
import 'package:missale/core/rows.dart';
import 'package:missale/data/missal_repository.dart';
import 'package:missale/features/ordinary/ordinary_screen.dart';
import 'package:missale/features/settings/settings.dart';
import 'package:missale/l10n/app_localizations.dart';
import 'package:missale/main.dart';
import 'package:missale/ui/reader/paged_reader.dart';
import 'package:missale/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The translation codes, from the language registry.
final translationLangs = [for (final l in translationLanguages) l.code];

/// The bundled Ordinary in [lang], read directly from the assets.
Ordo readOrdo(String lang) => Ordo.fromJson(
  jsonDecode(File('assets/data/ordo.$lang.json').readAsStringSync())
      as Map<String, dynamic>,
);

/// The raw guide file, for checks on entries the model does not expose.
Map<String, dynamic> readGuideJson() =>
    jsonDecode(File('assets/guide/guide.json').readAsStringSync())
        as Map<String, dynamic>;

Guide readGuide() => Guide.fromJson(readGuideJson());

/// A data file as the app reads it (see `core/line_store.dart`).
LineStore readStore(String name) =>
    LineStore(File('assets/data/$name').readAsBytesSync());

/// The calendar, and every distinct day in it (a record of the store).
MissalCalendar readCalendar() => MissalCalendar(readStore('calendar.jsonl'));

List<Map<String, dynamic>> readCalendarDays() {
  final s = readStore('calendar.jsonl');
  return [
    for (var i = 0; i < s.length; i++) s.record(i) as Map<String, dynamic>,
  ];
}

/// The Propers of [lang], as the app loads them.
PropersBook readPropers(String lang) =>
    PropersBook(lang, readStore('propers.$lang.jsonl'));

/// All rows of a section for [form], as the reader builds them; `true`
/// marks the first row of a block.
List<(ReaderRow, bool)> sectionRows(
  OrdoSection la,
  OrdoSection? tr,
  String? lang,
  MassForm form,
) => [
  for (var j = 0; j < la.blocks.length; j++)
    if (conditionHolds(la.blocks[j].when, form))
      for (final (k, r) in buildRows(
        la.blocks[j],
        tr?.blocks[j],
        lang,
        showRubrics: true,
      ).indexed)
        (r, k == 0),
];

/// Settings starting from [values] (as stored by shared_preferences).
Future<Settings> testSettings([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return Settings.load();
}

/// Starts the app at [size] and opens the Ordinary of the Mass.
Future<void> openOrdinary(
  WidgetTester tester,
  Settings s, {
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Asset loading is real I/O, which pumpAndSettle does not wait for.
  final repo = MissalRepository();
  await tester.runAsync(() async {
    await Future.wait(['la', ...translationLangs].map(repo.load));
    await repo.loadGuide();
  });
  // Start from an empty tree so a second call in the same test really
  // reopens the app (otherwise the old navigator and screen survive).
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(MissaleApp(settings: s, repository: repo));
  // The day's Mass comes first; the Ordinary may be below the fold.
  await tester.scrollUntilVisible(find.text('Ordo Missæ'), 200);
  await tester.ensureVisible(find.text('Ordo Missæ'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Ordo Missæ'));
  await tester.pump();
  // The cached futures completed in the real zone; let their listeners run.
  await tester.runAsync(() async {});
  await tester.pumpAndSettle();
}

/// Finds text (plain or rich) containing [s].
Finder textContaining(String s) => find.byWidgetPredicate(
  (w) => w is RichText && w.text.toPlainText().contains(s),
  skipOffstage: false,
);

/// The page counter, e.g. "3 / 41".
String pageLabel(WidgetTester tester) => (tester
    .widgetList<Text>(find.byType(Text))
    .firstWhere((t) => RegExp(r'^\d+ / \d+$').hasMatch(t.data ?? ''))
    .data)!;

/// Opens the day's Mass (Missa hodierna) of [date] at [size].
Future<void> openDayMass(
  WidgetTester tester,
  Settings s,
  DateTime date, {
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = MissalRepository();
  await tester.runAsync(() async {
    await Future.wait(['la', ...translationLangs].map(repo.load));
    await Future.wait(['la', ...translationLangs].map(repo.loadPropers));
    await repo.loadGuide();
    await repo.loadCalendar();
    await repo.loadChant();
  });
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(s.theme, s.font),
      locale: Locale(s.appLanguage),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: OrdinaryScreen(
        settings: s,
        repository: repo,
        dayMass: true,
        initialDate: date,
      ),
    ),
  );
  // The screen awaits several cached loads in turn; each completes in the
  // real zone.
  for (var i = 0; i < 10 && find.byType(PagedReader).evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}
