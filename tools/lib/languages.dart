/// Every language the importer handles, with what differs per language in
/// Divinum Officium (DO). Adding a translation starts here: add an entry,
/// run `dart test` (it lists anything missing), then the importer.
library;

import 'french.dart';
import 'german.dart';
import 'model.dart';
import 'orthography.dart';
import 'vernacular_rubrics.dart';

class DoLanguage {
  const DoLanguage({
    required this.code,
    required this.folder,
    required this.speakers,
    required this.gospelAnnouncement,
    this.spelling,
    this.bible,
    this.secondBible,
    this.booksBeforeOwn = false,
    this.missal,
    this.ownTranslation = 'Translation for this missal',
    this.fromLatin,
  });

  /// The app's language code (`la`, `en`, ...).
  final String code;

  /// DO's folder for the language under `web/www/missa/`.
  final String folder;

  /// The speaker prefixes DO uses in this language (`S.` Sacerdos, `M.`
  /// Minister in Latin; `P.` Priest, `S.` Server in English...). `V.`, `R.`
  /// and `v.` are the same everywhere and need no entry.
  final Map<String, Kind> speakers;

  /// The Gospel announcement; DO takes it from each day's Gospel text, with
  /// the evangelist's name. Wording as in DO (Tempora/Adv1-0.txt).
  final String gospelAnnouncement;

  /// The spelling the app shows, if not DO's (DO's Portuguese is European,
  /// before 1990; the app's is Brazilian): applied to every text.
  final String Function(String)? spelling;

  /// How the reader names the public-domain Bible that fills the readings DO
  /// lacks (`import_propers.dart --bible`), if one is known.
  final String? bible;

  /// A second Bible for the readings the first cannot give (`--bible2`): its
  /// name to the reader. Spanish: Torres Amat's Old Testament, where Scío's
  /// is only the New.
  final String? secondBible;

  /// Whether the public-domain books of `tools/data/translations/LANG.NAME.json`
  /// fill a section DO lacks before this missal's own translation does: a
  /// translator's work of the time before ours. French: Guéranger's.
  final bool booksBeforeOwn;

  /// How the reader names the public-domain hand missal that fills the
  /// texts DO lacks (`--missal`, `--missal-ocr`), if one is known.
  final String? missal;

  /// How the reader names the project's own translations from the Latin
  /// (`data/translations/LANG.json`), in this language.
  final String ownTranslation;

  /// A line DO's translation leaves in Latin (a reading's title) in this
  /// language, or null: applied to the Propers as they are imported.
  final String? Function(String line)? fromLatin;
}

/// Latin first: every translation is aligned with it.
const doLanguages = [
  DoLanguage(
    code: 'la',
    folder: 'Latin',
    speakers: {
      'S': Kind.priest,
      'M': Kind.server,
      'D': Kind.deacon,
      'O': Kind.all,
    },
    gospelAnnouncement: 'Sequéntia ✠ sancti Evangélii secúndum N.',
  ),
  DoLanguage(
    code: 'en',
    folder: 'English',
    speakers: {
      'P': Kind.priest,
      'S': Kind.server,
      'M': Kind.server,
      'D': Kind.deacon,
      'A': Kind.all,
      'O': Kind.all,
    },
    gospelAnnouncement: 'Continuation ✠ of the Holy Gospel according to N.',
    bible: 'Douay-Rheims Bible (1899)',
    missal: 'New Roman Missal (Lasance, 1945)',
    fromLatin: englishLine,
  ),
  DoLanguage(
    code: 'pt',
    folder: 'Portugues',
    speakers: {
      'P': Kind.priest,
      'S': Kind.server,
      'M': Kind.server,
      'D': Kind.deacon,
      'A': Kind.all,
      'O': Kind.all,
    },
    gospelAnnouncement: 'Continuação ✠ do santo Evangelho segundo N.',
    spelling: brazilianSpelling,
    ownTranslation: 'Tradução deste missal',
    fromLatin: portugueseLine,
  ),
  DoLanguage(
    code: 'es',
    folder: 'Espanol',
    speakers: {
      'S': Kind.priest,
      'P': Kind.priest,
      'M': Kind.server,
      'D': Kind.deacon,
      'T': Kind.all,
      // Spanish marks responses said by all as "r. T. ...".
      'r': Kind.response,
    },
    gospelAnnouncement: 'Continuación ✠ del Santo Evangelio según N.',
    bible: 'Nuevo Testamento de Scío (1797)',
    secondBible: 'Sagrada Biblia de Torres Amat (1836)',
    spelling: modernSpanishAccents,
    ownTranslation: 'Traducción de este misal',
    fromLatin: spanishLine,
  ),
  DoLanguage(
    code: 'fr',
    folder: 'Francais',
    speakers: {
      'S': Kind.priest,
      'M': Kind.server,
      'D': Kind.deacon,
      'O': Kind.all,
    },
    gospelAnnouncement: 'Suite ✠ du saint Évangile selon N.',
    bible: 'Bible de Glaire',
    booksBeforeOwn: true,
    ownTranslation: 'Traduction de ce missel',
    fromLatin: frenchLine,
    spelling: frenchTypography,
  ),
  DoLanguage(
    code: 'de',
    folder: 'Deutsch',
    speakers: {
      'S': Kind.priest,
      'M': Kind.server,
      'D': Kind.deacon,
      'O': Kind.all,
    },
    // As DO's German Ordinary announces it.
    gospelAnnouncement: '✠ Aus dem heiligen Evangelium nach N.',
    bible: 'Allioli-Bibel (1914)',
    ownTranslation: 'Übersetzung dieses Messbuchs',
    fromLatin: germanLine,
  ),
];

DoLanguage languageByCode(String code) =>
    doLanguages.firstWhere((l) => l.code == code);

/// Speaker prefixes per DO language folder (what the parser looks up).
final speakerMaps = {for (final l in doLanguages) l.folder: l.speakers};
