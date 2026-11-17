import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/calendar.dart';
import '../core/labels.dart';
import '../core/mass.dart';
import '../features/settings/settings.dart';
import '../ui/theme.dart';
import 'missal_repository.dart';

/// Each reading font's files, which the widget draws with; no italic: slanted.
const widgetFonts = {
  'EB Garamond': (
    'assets/fonts/EBGaramond.ttf',
    'assets/fonts/EBGaramond-Italic.ttf',
  ),
  'Cormorant Garamond': (
    'assets/fonts/CormorantGaramond.ttf',
    'assets/fonts/CormorantGaramond-Italic.ttf',
  ),
  'Libertinus Serif': (
    'assets/fonts/LibertinusSerif-Regular.ttf',
    'assets/fonts/LibertinusSerif-Italic.ttf',
  ),
  'Junicode': (
    'assets/fonts/Junicode-Regular.ttf',
    'assets/fonts/Junicode-Italic.ttf',
  ),
  'Grenze Gotisch': ('assets/fonts/GrenzeGotisch.ttf', ''),
};

/// Feeds the Android home-screen widget (`DayWidget.kt`, channel
/// `missale/widget`). The widget runs without the app, so it is given the
/// Masses of the days ahead, as the top of the day's Mass words them, and
/// the app's font and colours.
class DayWidget {
  DayWidget._();

  static const _channel = MethodChannel('missale/widget');

  /// How many days are given, and how few left before giving them again.
  static const _ahead = 400, _renewBelow = 300;

  /// The key of [d] in the widget's data.
  static String dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// The Masses of [count] days from [from], as the widget stores them, in
  /// the labels of [lang]; [translated] gives a Mass's title in the
  /// translation shown. A slow reader stays responsive: the work yields as
  /// it goes.
  static Future<Map<String, Map<String, String>>> days(
    MissalCalendar calendar,
    DateTime from,
    int count, {
    required String lang,
    String? Function(MassDay mass)? translated,
  }) async {
    final out = <String, Map<String, String>>{};
    for (var i = 0; i < count; i++) {
      final date = DateTime(from.year, from.month, from.day + i);
      if (!calendar.covers(date.year)) break;
      if (i % 30 == 29) await Future<void>.delayed(Duration.zero);
      final day = calendar.day(date);
      final masses = [day, ...day.otherMasses];
      final mass = masses[defaultMass(masses)];
      final other = translated?.call(mass);
      out[dateKey(date)] = {
        'date': dateLabel(date, lang),
        'title': mass.title,
        if (other != null && other != mass.title) 'translated': other,
        'rank': rankAndColor(mass.rank, mass.color.name, lang),
        'color': mass.color.name,
      };
    }
    return out;
  }

  /// What the days given depend on: the widget gets them again when it changes.
  static String _key(Settings s) => '${s.appLanguage}/${s.showTranslation}';

  /// The font and colours of the app's theme.
  static String _look(Settings s) {
    final p = paletteFor(s.theme);
    final (font, italic) = widgetFonts[s.font]!;
    return jsonEncode({
      'font': font,
      'italic': italic,
      'page': p.page.toARGB32(),
      'ink': p.ink.toARGB32(),
      'rubric': p.rubric.toARGB32(),
      'muted': p.muted.toARGB32(),
      'monochrome': p.monochrome,
    });
  }

  /// Gives the widget its look (now and when it changes) and, if it is
  /// running out or they are in another language, the days ahead. Does
  /// nothing where there is no widget.
  static void follow(Settings settings, MissalRepository repository) {
    var look = _look(settings), key = _key(settings), latest = 0;

    Future<void> give() async {
      final mine = ++latest, forKey = key;
      final now = DateTime.now();
      final until = DateTime.tryParse(
        await _channel.invokeMethod<String>('until', forKey) ?? '',
      );
      if (until != null && until.difference(now).inDays > _renewBelow) return;
      final latin = await repository.loadPropers('la');
      final book = settings.showTranslation
          ? await repository.loadPropers(settings.translation)
          : null;
      final given = await days(
        await repository.loadCalendar(),
        now,
        _ahead,
        lang: settings.appLanguage,
        translated: book == null
            ? null
            : (m) => MassPropers(
                day: m,
                latin: latin,
                other: book,
              ).title(book.lang),
      );
      if (given.isEmpty || mine != latest) return;
      await _channel.invokeMethod('setDays', {
        'days': jsonEncode(given),
        'until': given.keys.last,
        'key': forKey,
      });
    }

    settings.addListener(() {
      if (_look(settings) != look) {
        look = _look(settings);
        _guarded(() => _channel.invokeMethod('setLook', look));
      }
      if (_key(settings) != key) {
        key = _key(settings);
        _guarded(give);
      }
    });
    _guarded(() async {
      await _channel.invokeMethod('setLook', look);
      await give();
    });
  }

  static Future<void> _guarded(Future<void> Function() call) async {
    try {
      await call();
    } on MissingPluginException {
      // Not on Android.
    } on PlatformException {
      // The widget is a convenience: the app goes on without it.
    }
  }
}
