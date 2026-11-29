import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/display.dart';
import 'package:missale/core/guide.dart';
import 'package:missale/core/kyriale.dart';
import 'package:missale/core/mass.dart';
import 'package:missale/core/ordo.dart';
import 'package:missale/core/rows.dart';
import 'package:missale/data/missal_repository.dart';
import 'package:missale/features/chant/chant_in_mass.dart';
import 'package:missale/features/ordinary/section_view.dart';
import 'package:missale/features/settings/settings.dart';
import 'package:missale/features/chant/chant_screens.dart';
import 'package:missale/l10n/app_localizations.dart';
import 'package:missale/ui/theme.dart';
import 'package:missale/ui/reader/paged_reader.dart';
import 'package:missale/ui/widgets/guide_widgets.dart';
import 'package:missale/ui/widgets/reading_styles.dart';
import 'package:missale/ui/widgets/row_view.dart';
import 'package:missale/ui/widgets/score_view.dart';

import '../helpers.dart';

/// Lets the scores' drawings load (real I/O) until [count] systems show.
Future<void> _settle(WidgetTester tester, [int count = 1]) async {
  for (
    var i = 0;
    i < 30 && find.byType(ScoreSystem).evaluate().length < count;
    i++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

void main() {
  testWidgets('links: a ♪ before each sung part opens its score', (
    tester,
  ) async {
    final s = await testSettings({'chantMode': 'links'});
    await openDayMass(tester, s, DateTime(2026, 7, 12)); // a Sunday
    expect(find.byType(ScoreSystem), findsNothing);
    final kyrie = find.text('Kyrie · Missa XI · Orbis factor');
    expect(kyrie, findsOneWidget);
    expect(find.text('Credo III'), findsOneWidget);
    await tester.ensureVisible(kyrie);
    await tester.tap(kyrie);
    await tester.pumpAndSettle();
    await _settle(tester);
    expect(find.byType(ChantScoresScreen), findsOneWidget);
    expect(find.byType(ScoreSystem), findsWidgets);
  });

  testWidgets('scores in the text; none when chant is off', (tester) async {
    final s = await testSettings({'chantMode': 'inline'});
    await openDayMass(tester, s, DateTime(2026, 7, 12));
    await _settle(tester, 3);
    expect(find.byType(ScoreSystem), findsWidgets);
    // The scores shown, no link to them.
    expect(find.text('Kyrie · Missa XI · Orbis factor'), findsNothing);
    s.chantMode = ChantMode.off;
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.byType(ScoreSystem), findsNothing);
    expect(find.text('Kyrie · Missa XI · Orbis factor'), findsNothing);
  });

  group('scores in the text', () {
    /// A section's rows on [date], and its chants with every score drawn.
    Future<SectionView Function(ReaderUnit)> prepare(
      WidgetTester tester,
      String title,
      DateTime date,
      void Function(List<DisplayRow>, SectionChant) use, {
      bool hideWords = true,
      String lang = 'en',
      MassForm? form,
    }) async {
      final calendar = readCalendar();
      final repo = MissalRepository();
      final (book, guide) = (await tester.runAsync(
        () async => (await repo.loadChant(), await repo.loadGuide()),
      ))!;
      final day = calendar.day(date);
      final la = (await tester.runAsync(() => repo.load('la')))!;
      final tr = (await tester.runAsync(() => repo.load(lang)))!;
      final mass = MassPropers(
        day: day,
        latin: readPropers('la'),
        other: readPropers(lang),
      );
      final options = ReadingOptions(
        form: form ?? (day.requiem ? MassForm.requiem : MassForm.solemn),
        guideLang: lang,
        showRubrics: true,
        showActions: true,
        day: day,
      );
      final rows = sectionDisplay(la, tr, options, guide, mass: mass);
      final i = la.sections.indexWhere((s) => s.title == title);
      final chant = SectionChant(
        section: title,
        day: dayChants(day, book),
        book: book,
        inline: true,
        hideWords: hideWords,
        drawing: (s) => (s.files.values.first, const ['<svg/>']),
        open: (_, _) {},
        width: 300,
      );
      use(rows[i], chant);
      return (unit) => SectionView(
        latin: la.sections[i],
        other: tr.sections[i],
        otherLang: lang,
        options: options,
        showExplanation: false,
        sideBySide: false,
        guide: guide,
        styles: ReadingStyles(
          tester.element(find.byType(Navigator)),
          font: 'EB Garamond',
          scale: 1,
        ),
        unit: unit,
        display: rows[i],
        chant: chant,
      );
    }

    /// What [title]'s section keeps of its rows, a ♪ where a score goes.
    Future<(List<Widget>, List<Object>)> section(
      WidgetTester tester,
      String title,
      DateTime date, {
      bool hideWords = true,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppTheme.classic, 'EB Garamond'),
          home: const SizedBox(),
        ),
      );
      final context = tester.element(find.byType(Navigator));
      late List<DisplayRow> rows;
      late SectionChant chant;
      await prepare(tester, title, date, (r, c) {
        rows = r;
        chant = c;
      }, hideWords: hideWords);
      final scores = <Widget>[];
      final kept = <Object>[];
      Widget unit(Widget w, {bool keepWithNext = false, String? anchor}) => w;
      for (final d in rows) {
        final before = chant.before(d, unit, context);
        scores.addAll(before);
        if (before.isNotEmpty) kept.add('♪');
        if (!chant.inScore(d) && d.row != null) kept.add(d.row!);
      }
      return (scores, kept);
    }

    String latin(Object row) =>
        row is ReaderRow ? row.latinLines.map((l) => l.text).join(' ') : '$row';

    const sunday = (2026, 7, 12);
    final date = DateTime(sunday.$1, sunday.$2, sunday.$3);

    testWidgets('a rubric naming the chant comes before its score', (
      tester,
    ) async {
      final (_, kept) = await section(tester, 'Credo', date, hideWords: false);
      expect(kept.first, isA<SingleRow>());
      expect(kept[1], '♪');
      expect(latin(kept[2]), startsWith('Credo in unum Deum'));
    });

    testWidgets('a Requiem\'s Graduale keeps no marks between hidden stanzas', (
      tester,
    ) async {
      bool separator(Object r) =>
          r is SingleRow && r.line.kind == LineKind.separator;
      final allSouls = DateTime(2026, 11, 2);
      final (_, hidden) = await section(tester, 'Graduale', allSouls);
      expect(hidden.where(separator), isEmpty);
      expect(
        '♪'.allMatches(hidden.join()).length,
        3,
      ); // Gradual, Tract, Dies iræ
      // With the words shown, the Dies iræ's stanzas keep their marks.
      final (_, shown) = await section(
        tester,
        'Graduale',
        allSouls,
        hideWords: false,
      );
      expect(shown.where(separator), isNotEmpty);
    });

    testWidgets('the words the score carries are left out, and only those', (
      tester,
    ) async {
      final (_, kyrie) = await section(tester, 'Kyrie', date);
      expect(kyrie.whereType<PairRow>(), isEmpty);
      expect('♪'.allMatches(kyrie.join()).length, 2); // Kyrie and Gloria

      final (_, pater) = await section(tester, 'Preparatio Communionis', date);
      final words = pater.map(latin).join('\n');
      expect(words, contains('Præcéptis salutáribus'));
      expect(words, isNot(contains('Pater noster, qui es')));
      expect(words, isNot(contains('Sed líbera nos')));
      expect(words, contains('Amen'));
      expect(words, isNot(contains('Agnus Dei, qui tollis')));
      expect(words, contains('Dómine Jesu Christe, qui dixísti'));

      final (_, preface) = await section(tester, 'Præfatio', date);
      expect(preface.whereType<PairRow>(), isEmpty);

      final (_, offertory) = await section(tester, 'Offertorium', date);
      expect(offertory.map(latin).join(), contains('Súscipe, sancte Pater'));
    });

    testWidgets('kept when the option is off', (tester) async {
      final (_, kyrie) = await section(tester, 'Kyrie', date, hideWords: false);
      expect(kyrie.whereType<PairRow>(), isNotEmpty);
    });

    testWidgets('each proper chant goes before its own text', (tester) async {
      final (_, easter) = await section(
        tester,
        'Graduale',
        DateTime(2027, 3, 28),
      );
      final words = easter.map(latin).join('\n');
      expect('♪'.allMatches(words).length, 1);
      expect(words, contains('Hæc dies'));
      expect(words, isNot(contains('Víctimæ pascháli')));

      final souls = DateTime(2026, 11, 2);
      final (scores, requiem) = await section(tester, 'Graduale', souls);
      expect(requiem.whereType<PairRow>(), isEmpty);
      expect(scores, hasLength(greaterThanOrEqualTo(3)));
      final (_, offertory) = await section(tester, 'Offertorium', souls);
      final kept = offertory.map(latin).join('\n');
      expect(kept, contains('Dóminus vobíscum'));
      expect(kept, isNot(contains('Rex glóriæ')));
    });

    testWidgets('the people\'s action comes before the score', (tester) async {
      tester.view.physicalSize = const Size(400, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppTheme.classic, 'EB Garamond'),
          home: const Scaffold(),
        ),
      );
      final view = await prepare(
        tester,
        'Kyrie',
        date,
        (_, _) {},
        hideWords: false,
        form: MassForm.low,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppTheme.classic, 'EB Garamond'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Builder(
                builder: (_) => view((w, {keepWithNext = false, anchor}) => w),
              ),
            ),
          ),
        ),
      );
      double top(Finder f) => tester.getTopLeft(f.first).dy;
      expect(
        top(find.byType(CueStrip)),
        lessThan(top(find.byType(ScoreSystem))),
      );
      expect(
        top(find.byType(ScoreSystem)),
        lessThan(top(find.byType(RowView).at(1))),
      );
    });
  });

  testWidgets('a Mass of the Kyriale opens as its scores, line by line', (
    tester,
  ) async {
    final s = await testSettings();
    final repo = MissalRepository();
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final book = (await tester.runAsync(repo.loadChant))!;
    final ix = book.mass('IX')!;
    final items = [
      for (final MapEntry(:key, :value) in kyrialeParts.entries)
        if (ix.parts[key] case final id?) (value, id),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(s.theme, s.font),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChantScoresScreen(
          title: ix.title,
          items: items,
          settings: s,
          repository: repo,
        ),
      ),
    );
    // The drawings load as real I/O.
    for (
      var i = 0;
      i < 10 && find.byType(ScoreSystem).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(find.text('Kyrie'), findsOneWidget);
    expect(find.text('Gloria'), findsOneWidget);
    expect(find.byType(ScoreSystem), findsWidgets);
    // The narrow drawing at a phone's width.
    final system = tester.widget<ScoreSystem>(find.byType(ScoreSystem).first);
    expect(system.file.file, endsWith('.n.score'));
    expect(system.width, 400 - 2 * 18);
  });

  testWidgets('page mode keeps the score clear of the navigation bar', (
    tester,
  ) async {
    final s = await testSettings({'pageMode': true});
    final repo = MissalRepository();
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    // Android's three-button bar, drawn over the app (edge to edge).
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    final book = (await tester.runAsync(repo.loadChant))!;
    // Not Mass IX, whose drawings the test above already loaded.
    final viii = book.mass('VIII')!;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(s.theme, s.font),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChantScoresScreen(
          title: viii.title,
          items: [('Gloria', viii.parts['gloria']!)],
          settings: s,
          repository: repo,
        ),
      ),
    );
    // The drawings load as real I/O, then the pages are counted.
    final number = find.textContaining(RegExp(r'^\d+ / \d+$'));
    for (var i = 0; i < 200 && number.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(number, findsOneWidget);
    expect(tester.getRect(number).bottom, lessThanOrEqualTo(800 - 48));
    // The page ends (its mask starts) above the bar, and so does every
    // system the page shows.
    final mask = tester.getRect(find.byKey(const Key('page-mask'))).top;
    expect(mask, lessThanOrEqualTo(800 - 48));
    for (final e in find.byType(ScoreSystem).evaluate()) {
      final r = tester.getRect(find.byWidget(e.widget));
      if (r.top < mask) expect(r.bottom, lessThanOrEqualTo(mask + 0.5));
    }
  });
}
