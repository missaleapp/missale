import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/features/feedback/feedback.dart';
import 'package:missale/features/settings/settings_screen.dart';
import 'package:missale/l10n/app_localizations.dart';
import 'package:missale/ui/theme.dart';

import '../helpers.dart';

void main() {
  test('the report holds the settings and what is read', () async {
    final s = await testSettings({'appLanguage': 'pt', 'pageMode': true});
    final r = buildReport(
      settings: s,
      device: {'model': 'Boox', 'android': '11', 'sdk': 30, 'version': '0.1.0'},
      reading: {'screen': 'dayMass', 'date': '2026-12-11'},
      now: DateTime(2026, 12, 11, 9),
    );
    expect(r['format'], reportFormat);
    expect(r['today'], '2026-12-11');
    expect((r['app'] as Map)['version'], '0.1.0');
    expect((r['device'] as Map)['model'], 'Boox');
    final settings = r['settings'] as Map;
    expect(settings['appLanguage'], 'pt');
    expect(settings['pageMode'], isTrue);
    expect((r['reading'] as Map)['date'], '2026-12-11');

    // Copied as a line, then JSON the site can cut out.
    final text = reportText(r);
    final json = text.substring(text.indexOf('{'), text.lastIndexOf('}') + 1);
    expect(jsonDecode(json), jsonDecode(jsonEncode(r)));

    // In the form's address after "#r=", with the language as a parameter.
    expect(reportUrl(r, 'pt', form: ''), isNull);
    final url = reportUrl(r, 'pt', form: 'https://example.org/report?x=1')!;
    expect(url.queryParameters, {'x': '1', 'lang': 'pt'});
    expect(url.fragment, startsWith('r='));
    expect(url.fragment.substring(2), isNot(contains('='))); // no padding
    expect(decodeReportFragment(url.fragment), jsonDecode(jsonEncode(r)));
  });

  testWidgets('Settings copies the report and says where to write', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    // An e-reader without a browser.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('missale/device'),
      (call) async => switch (call.method) {
        'info' => {'model': 'Boox', 'android': '11', 'sdk': 30},
        _ => false,
      },
    );
    final s = await testSettings();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(s.theme, s.font),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(
          settings: s,
          reading: () => {'screen': 'dayMass', 'date': '2026-12-08'},
        ),
      ),
    );
    final entry = find.text('Report a problem or suggest an improvement');
    await tester.scrollUntilVisible(entry, 300);
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(copied, startsWith('Missale Romanum — report details'));
    expect(copied, contains('"date": "2026-12-08"'));
    expect(copied, contains('"model": "Boox"'));
    // No form yet (or no browser): the address to write to.
    expect(find.textContaining(feedbackEmail), findsOneWidget);
  });
}
