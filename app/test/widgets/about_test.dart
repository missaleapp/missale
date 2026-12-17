import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/data/licenses.dart';
import 'package:missale/features/about/about_screen.dart';
import 'package:missale/features/settings/settings.dart';
import 'package:missale/l10n/app_localizations.dart';
import 'package:missale/ui/theme.dart';

void main() {
  test('the version shown is the pubspec\'s', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final m = RegExp(
      r'^version:\s*([^+\s]+)\+(\d+)',
      multiLine: true,
    ).firstMatch(pubspec)!;
    expect(appVersion, m[1]);
    expect(appBuild, int.parse(m[2]!));
  });

  test('the app\'s own licences are the repository\'s', () {
    expect(
      File('assets/licenses/Missale-MIT.txt').readAsStringSync(),
      File('../LICENSE').readAsStringSync(),
    );
    expect(
      File('assets/licenses/Missale-CC-BY-4.0.txt').readAsStringSync(),
      File('../LICENSE-TEXTS').readAsStringSync(),
    );
  });

  test('every bundled font and the Divinum Officium texts have a licence', () {
    // A licence file for each font file shipped, and none missing on disk.
    for (final asset in bundledLicenses.keys) {
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
    final shipped = File('pubspec.yaml')
        .readAsStringSync()
        .split('\n')
        .map(
          (l) =>
              RegExp(r'asset: assets/fonts/([A-Za-z]+?)(-|\.)').firstMatch(l),
        )
        .nonNulls
        .map((m) => m[1]!)
        .toSet();
    final licensed = bundledLicenses.keys
        .map((a) => a.split('/').last.split('-').first)
        .toSet();
    for (final family in shipped) {
      expect(
        licensed.any((l) => family.startsWith(l)),
        isTrue,
        reason: 'no licence for $family',
      );
    }
  });

  testWidgets('the licences are registered and the About screen opens them', (
    tester,
  ) async {
    registerLicenses();
    final packages = await tester.runAsync(
      () async => {
        await for (final e in LicenseRegistry.licenses) ...e.packages,
      },
    );
    for (final names in bundledLicenses.values) {
      expect(packages, containsAll(names));
    }

    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(AppTheme.classic, 'EB Garamond'),
        locale: Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AboutScreen(),
      ),
    );
    expect(find.text('Sobre'), findsOneWidget);
    expect(find.text('Divinum Officium'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Licenças'), 200);
    // Wholly on screen, not at its edge (the list of sources grows).
    await tester.ensureVisible(find.text('Licenças'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Licenças'));
    // The page loads the licences with a spinner: it never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
