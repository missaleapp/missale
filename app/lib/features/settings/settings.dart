import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/display.dart';
import '../../core/languages.dart';
import '../../core/ordo.dart';

/// Night is dark gray; OLED is pure black (pixels off).
enum AppTheme { classic, dark, oled, eink }

/// How Latin and the translation are laid out (when the translation is
/// shown).
enum BilingualLayout { auto, sideBySide, stacked }

/// How the chant appears in the Mass (Settings).
enum ChantMode { off, links, inline }

/// Bundled reading fonts. All contain æ œ and accented vowels; Junicode
/// is also the glyph fallback for ℣ ℟ ✠.
const readingFonts = [
  'EB Garamond',
  'Cormorant Garamond',
  'Libertinus Serif',
  'Junicode',
  'Grenze Gotisch', // blackletter
];

/// Language code -> its own name, for the settings (see `core/languages.dart`).
final appLanguages = {for (final l in translationLanguages) l.code: l.name};

/// User preferences, persisted with shared_preferences.
class Settings extends ChangeNotifier {
  Settings._(this._prefs);

  final SharedPreferences _prefs;

  static Future<Settings> load() async =>
      Settings._(await SharedPreferences.getInstance());

  T _enum<T extends Enum>(String key, List<T> values, T fallback) {
    final name = _prefs.getString(key);
    return values.firstWhere((v) => v.name == name, orElse: () => fallback);
  }

  AppTheme get theme => _enum('theme', AppTheme.values, AppTheme.classic);
  set theme(AppTheme v) => _set('theme', v.name);

  String get font {
    final f = _prefs.getString('font');
    return readingFonts.contains(f) ? f! : readingFonts.first;
  }

  set font(String v) => _set('font', v);

  /// Multiplier on the base reading size; the interface follows it
  /// (`ScreenMetrics.interfaceScale`).
  double get textScale => _prefs.getDouble('textScale') ?? 1.0;
  set textScale(double v) {
    _prefs.setDouble('textScale', v);
    notifyListeners();
  }

  /// The interface's own adjustment (menus, settings, titles; not the
  /// reader's text), on top of [textScale]: 0 is automatic, by the screen's real density
  /// (`ScreenMetrics.autoScale`), else a multiplier.
  double get uiScale => _prefs.getDouble('uiScale') ?? 0;
  set uiScale(double v) {
    _prefs.setDouble('uiScale', v);
    notifyListeners();
  }

  /// The language of the app's menus and of the translation beside the
  /// Latin. At first the device's language, if the app has it; a choice of
  /// translation made before there was this setting is kept.
  String get appLanguage {
    final v =
        _prefs.getString('appLanguage') ?? _prefs.getString('translation');
    if (isTranslation(v)) return v!;
    final device = PlatformDispatcher.instance.locale.languageCode;
    return isTranslation(device) ? device : guideFallback;
  }

  set appLanguage(String v) => _set('appLanguage', v);

  /// The language of the translation (the app's); shown only if
  /// [showTranslation].
  String get translation => appLanguage;

  /// The translation beside the Latin, or the Latin alone. Off at first if
  /// "Latin only" was chosen before there was this setting.
  bool get showTranslation =>
      _prefs.getBool('showTranslation') ??
      _prefs.getString('layout') != 'latinOnly';
  set showTranslation(bool v) => _setBool('showTranslation', v);

  /// With the translation on, show of it only the rubrics and headings:
  /// the prayers in Latin alone.
  bool get rubricsOnly => _getBool('rubricsOnly', false);
  set rubricsOnly(bool v) => _setBool('rubricsOnly', v);

  /// Justify the reader's text (both edges straight).
  bool get justifyText => _getBool('justifyText', false);
  set justifyText(bool v) => _setBool('justifyText', v);

  BilingualLayout get layout =>
      _enum('layout', BilingualLayout.values, BilingualLayout.auto);
  set layout(BilingualLayout v) => _set('layout', v.name);

  /// How the chant appears in the Mass: not at all, a ♪ link to the score
  /// the day sings, or the score in place.
  ChantMode get chantMode =>
      _enum('chantMode', ChantMode.values, ChantMode.links);
  set chantMode(ChantMode v) => _set('chantMode', v.name);

  /// With scores in the text, leave out the words of what they sing.
  bool get hideChantText => _getBool('hideChantText', false);
  set hideChantText(bool v) => _setBool('hideChantText', v);

  MassForm get massForm =>
      _enum('massForm', MassForm.values, MassForm.dialogue);
  set massForm(MassForm v) => _set('massForm', v.name);

  bool get showRubrics => _getBool('showRubrics', true);
  set showRubrics(bool v) => _setBool('showRubrics', v);

  /// Turn pages with taps and hardware keys instead of scrolling.
  bool get pageMode => _getBool('pageMode', false);
  set pageMode(bool v) => _setBool('pageMode', v);

  /// Show the people's actions (kneel, stand, sign of the cross...).
  bool get showActions => _getBool('showActions', true);
  set showActions(bool v) => _setBool('showActions', v);

  /// Replace the prayers the priest says in silence with a short marker.
  bool get hideSilent => _getBool('hideSilent', false);
  set hideSilent(bool v) => _setBool('hideSilent', v);

  /// Show an explanation of each part of the Mass for newcomers.
  bool get showExplanations => _getBool('showExplanations', false);
  set showExplanations(bool v) => _setBool('showExplanations', v);

  /// Print the server's and the people's answers in bold.
  bool get boldResponses => _getBool('boldResponses', false);
  set boldResponses(bool v) => _setBool('boldResponses', v);

  /// Show a prayer repeated word for word once, with its count.
  bool get compactText => _getBool('compactText', false);
  set compactText(bool v) => _setBool('compactText', v);

  /// In the day's Mass, leave out the Ordinary: only the day's own texts.
  bool get propersOnly => _getBool('propersOnly', false);
  set propersOnly(bool v) => _setBool('propersOnly', v);

  bool _getBool(String key, bool fallback) => _prefs.getBool(key) ?? fallback;

  void _setBool(String key, bool value) {
    _prefs.setBool(key, value);
    notifyListeners();
  }

  /// The options that decide which rows of the Ordinary are shown.
  ReadingOptions get readingOptions => ReadingOptions(
    form: massForm,
    guideLang: translation,
    showRubrics: showRubrics,
    showActions: showActions,
    hideSilent: hideSilent,
    compact: compactText,
    propersOnly: propersOnly,
    translateSpoken: !rubricsOnly,
  );

  void _set(String key, String value) {
    _prefs.setString(key, value);
    notifyListeners();
  }
}
