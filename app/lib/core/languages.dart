/// The languages of the missal. Adding a translation starts here: add an
/// entry, import its texts (`tools/`), then run `flutter test`; the tests
/// list every label and guide text still missing for it.
library;

class Language {
  const Language(this.code, this.name, {this.hasGuide = true});

  /// `la`, `en`, `pt`... as in the data files (`ordo.CODE.json`).
  final String code;

  /// The language's own name, as shown in the settings.
  final String name;

  /// Whether the newcomers' guide (`guide.json`) is translated. Without it
  /// the guide shows in [guideFallback].
  final bool hasGuide;
}

const latin = Language('la', 'Latina');

/// The translations offered next to the Latin, in settings order.
const translationLanguages = [
  Language('en', 'English'),
  Language('pt', 'Português'),
  Language('es', 'Español'),
  Language('fr', 'Français'),
  Language('de', 'Deutsch'),
];

/// The default translation, and the guide's language for a translation
/// that has no guide.
const guideFallback = 'en';

bool isTranslation(String? code) =>
    translationLanguages.any((l) => l.code == code);
