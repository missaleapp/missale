import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/calendar.dart';
import 'package:missale/core/mass.dart';
import 'package:missale/data/day_widget.dart';
import 'package:missale/data/missal_repository.dart';
import 'package:missale/features/settings/settings.dart';

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('missale/widget');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('each day ahead has its Mass, across the end of the year', () async {
    final days = await DayWidget.days(
      readCalendar(),
      DateTime(2026, 12, 31),
      3,
      lang: 'en',
    );
    expect(days.keys, ['2026-12-31', '2027-01-01', '2027-01-02']);
    expect(days['2027-01-01']!['title'], 'In Circumcisione Domini');
    expect(days['2027-01-01']!['date'], 'Friday, 1 January 2027');
    expect(days['2027-01-01']!['rank'], 'Second class · white');
    expect(days['2027-01-01']!['color'], 'white');
    expect(days['2027-01-01']!.containsKey('translated'), isFalse);
  });

  test('a translated title is given only when it differs', () async {
    final date = DateTime(2026, 11, 8);
    final same = await DayWidget.days(
      readCalendar(),
      date,
      1,
      lang: 'pt',
      translated: (m) => m.title,
    );
    expect(same['2026-11-08']!.containsKey('translated'), isFalse);
    final other = await DayWidget.days(
      readCalendar(),
      date,
      1,
      lang: 'pt',
      translated: (_) => 'Título',
    );
    expect(other['2026-11-08']!['translated'], 'Título');
  });

  test('every reading font has its files', () {
    expect(widgetFonts.keys.toSet(), readingFonts.toSet());
    for (final (font, italic) in widgetFonts.values) {
      expect(File(font).existsSync(), isTrue, reason: font);
      if (italic.isNotEmpty) {
        expect(File(italic).existsSync(), isTrue, reason: italic);
      }
    }
  });

  test('Holy Thursday is the evening Mass, as the reader opens it', () async {
    final days = await DayWidget.days(
      readCalendar(),
      DateTime(2027, 3, 25),
      1,
      lang: 'en',
    );
    expect(days['2027-03-25']!['title'], 'Feria Quinta in Cœna Domini');
  });

  test('the days a year stops being covered are left out', () async {
    final calendar = readCalendar();
    expect(calendar.covers(4100), isFalse);
    final days = await DayWidget.days(
      calendar,
      DateTime(4099, 12, 31),
      3,
      lang: 'en',
    );
    expect(days.keys, ['4099-12-31']);
  });

  group('follow', () {
    Future<List<MethodCall>> run(
      String? until,
      Map<String, Object> prefs,
      void Function(dynamic settings) act,
    ) async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return call.method == 'until' ? until : null;
      });
      final s = await testSettings(prefs);
      final repo = _Repo();
      DayWidget.follow(s, repo);
      await _settle(calls);
      act(s);
      await pumpEventQueue();
      return calls;
    }

    test('gives the days when the widget has none', () async {
      final calls = await run(null, {'appLanguage': 'pt'}, (_) {});
      expect(calls.map((c) => c.method), ['setLook', 'until', 'setDays']);
      expect(calls[1].arguments, 'pt/true');
      final args = calls.last.arguments as Map;
      expect(args['key'], 'pt/true');
      final days = jsonDecode(args['days'] as String) as Map;
      expect(days.length, 400);
      expect(args['until'], days.keys.last);
    });

    test('leaves them while it has plenty', () async {
      final far = DateTime.now().add(const Duration(days: 350));
      final calls = await run(DayWidget.dateKey(far), const {}, (_) {});
      expect(calls.map((c) => c.method), ['setLook', 'until']);
    });

    test('asks for the days again when the language changes', () async {
      final far = DateTime.now().add(const Duration(days: 350));
      final calls = await run(DayWidget.dateKey(far), {
        'appLanguage': 'en',
      }, (s) => s.appLanguage = 'fr');
      expect(calls.last.method, 'until');
      expect(calls.last.arguments, 'fr/true');
    });

    test('takes the theme and font along', () async {
      final far = DateTime.now().add(const Duration(days: 350));
      final calls = await run(DayWidget.dateKey(far), const {}, (s) {
        s.theme = AppTheme.oled;
        s.font = 'Grenze Gotisch';
      });
      final look = jsonDecode(calls.last.arguments as String) as Map;
      expect(calls.last.method, 'setLook');
      expect(look['page'], 0xFF000000);
      expect(look['font'], 'assets/fonts/GrenzeGotisch.ttf');
      expect(look['italic'], '');
      expect(look['monochrome'], isFalse);
    });

    test('tells it when the theme has no colour', () async {
      final far = DateTime.now().add(const Duration(days: 350));
      final calls = await run(
        DayWidget.dateKey(far),
        const {},
        (s) => s.theme = AppTheme.eink,
      );
      final look = jsonDecode(calls.last.arguments as String) as Map;
      expect(look['monochrome'], isTrue);
    });
  });
}

/// A repository whose texts are read from the files directly.
class _Repo extends MissalRepository {
  @override
  Future<MissalCalendar> loadCalendar() async => readCalendar();

  @override
  Future<PropersBook> loadPropers(String lang) async => readPropers(lang);
}

/// Waits for the first exchanges with the widget, which yield as they go.
Future<void> _settle(List<MethodCall> calls) async {
  for (var i = 0; i < 40; i++) {
    await pumpEventQueue();
    if (calls.any((c) => c.method == 'setDays')) return;
    if (calls.length >= 2 && i > 5) return;
  }
}
