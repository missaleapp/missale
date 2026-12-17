// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get homeOrdo =>
      'Only the parts said at every Mass, without the day\'s readings and prayers';

  @override
  String get homeToday =>
      'Today\'s complete Mass: its readings, prayers and chants';

  @override
  String get homeChant => 'The chants of the Mass, antiphons and hymns';

  @override
  String get homeOccasions =>
      'Masses with no date of their own: for the dead, votive Masses, the Chrism Mass, the Commons of the Saints';

  @override
  String get homeSettings => 'Settings: language, theme, font';

  @override
  String get settings => 'Settings';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get home => 'Home';

  @override
  String get massForm => 'Form of the Mass';

  @override
  String loadError(String error) {
    return 'Could not load the texts: $error';
  }

  @override
  String get appLanguage => 'Language';

  @override
  String get appLanguageNote =>
      'The language of the menus, and of the translation beside the Latin.';

  @override
  String get showTranslation => 'Translation';

  @override
  String get showTranslationNote =>
      'Show the translation beside the Latin. Off: Latin only.';

  @override
  String get rubricsOnly => 'Rubrics only';

  @override
  String get rubricsOnlyNote =>
      'Translate only the rubrics, headings and guide: the prayers in Latin alone.';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeClassic => 'Classic';

  @override
  String get themeNight => 'Night';

  @override
  String get themeOled => 'Black (OLED)';

  @override
  String get themeEink => 'E-ink';

  @override
  String get einkNote =>
      'Black on white, no animations. Rubrics appear in italic instead of red.';

  @override
  String get layout => 'Layout';

  @override
  String get layoutAuto => 'Automatic';

  @override
  String get layoutSideBySide => 'Side by side';

  @override
  String get layoutStacked => 'Stacked';

  @override
  String get font => 'Font';

  @override
  String get textSize => 'Text size';

  @override
  String get uiScale => 'Interface size';

  @override
  String get uiScaleAuto => 'Automatic';

  @override
  String get uiScaleNote =>
      'Menus and titles follow the text size. This adjusts them further: Automatic enlarges them on screens that draw text small, such as some e-readers.';

  @override
  String get homeTodayPropers =>
      'Only today\'s own texts: its readings and prayers';

  @override
  String get boldResponses => 'People\'s answers in bold';

  @override
  String get boldResponsesNote =>
      'Print what the server and the people answer in bold, in the Latin and in the translation.';

  @override
  String get justifyText => 'Justified text';

  @override
  String get justifyTextNote =>
      'Straight left and right edges, as in a printed missal.';

  @override
  String get compactText => 'Compact text';

  @override
  String get compactTextNote =>
      'A prayer repeated word for word is shown once, with its count: (3×) Dómine, non sum dignus.';

  @override
  String get propersOnly => 'Only the day\'s own texts';

  @override
  String get propersOnlyNote =>
      'For those who know the Ordinary by heart: the day\'s Mass shows only what changes from day to day (Introit, Collect, readings, Preface...). The Ordo Missæ stays complete.';

  @override
  String get reading => 'Reading';

  @override
  String get showRubrics => 'Show rubrics';

  @override
  String get showRubricsNote => 'The priest\'s instructions, printed in red';

  @override
  String get hideSilent => 'Hide silent prayers';

  @override
  String get hideSilentNote =>
      'Show only what is said aloud. Prayers the priest says in silence (Offertory, Canon, before Communion) become a short marker, so you don\'t wait for something that already happened.';

  @override
  String get pageMode => 'Page mode';

  @override
  String get pageModeNote =>
      'Turn pages instead of scrolling: tap the right of the screen (or the left to go back), or use the volume / page buttons.';

  @override
  String get guide => 'Guide for newcomers';

  @override
  String get showActions => 'People\'s actions';

  @override
  String get showActionsNote =>
      'When to kneel, stand or sit, make the sign of the cross, strike the breast... Postures follow common custom; local practice varies.';

  @override
  String get actionSignsNote =>
      'Inside the prayers, these signs show the people\'s actions where they happen:';

  @override
  String get explanations => 'Explanations';

  @override
  String get explanationsNote => 'What happens in each part of the Mass.';

  @override
  String get chant => 'Chant';

  @override
  String get chantMode => 'Chant in the Mass';

  @override
  String get chantOff => 'Off';

  @override
  String get chantLinks => 'Links';

  @override
  String get chantInline => 'Scores in the text';

  @override
  String get chantModeNote =>
      'Links: a ♪ on each sung part opens the day\'s score. Scores in the text: the score is shown before the words.';

  @override
  String get hideChantText => 'Hide the text of sung parts';

  @override
  String get hideChantTextNote =>
      'The score already carries the Latin words, so the text after it and its translation are left out.';

  @override
  String get chantLibrary => 'Gregorian chant';

  @override
  String get chantKyriale => 'Kyriale';

  @override
  String get chantCredo => 'Credo';

  @override
  String get chantRequiem => 'Mass for the dead';

  @override
  String get chantTones => 'Tones of the Mass';

  @override
  String get chantAntiphons => 'Marian antiphons';

  @override
  String get chantHymns => 'Hymns and sequences';

  @override
  String get chantPrefaces => 'Prefaces';

  @override
  String chantSource(String source) {
    return 'Source: $source';
  }

  @override
  String chantMode1(String mode) {
    return 'Mode $mode';
  }

  @override
  String get chantToday => 'Today\'s chants';

  @override
  String get chantOtherMass => 'Another Mass';

  @override
  String get addedPrayers => 'Prayers added to this Mass';

  @override
  String get addedJoined => 'Under one conclusion with the Mass\'s prayer';

  @override
  String get addedVotive => 'A votive prayer, after the commemorations';

  @override
  String get addedNone => 'None';

  @override
  String get chantChoice => 'Chants of the Mass';

  @override
  String get chantChoiceNote =>
      'The Kyriale\'s choice is a custom, not a rubric: choose what your choir sings. By custom Mass I belongs to Paschaltide, XVII to the Sundays of Advent and Lent, IX and X to Our Lady; IV is often sung for the Apostles.';

  @override
  String chantByRubrics(String mass) {
    return 'As the Kyriale assigns ($mass)';
  }

  @override
  String get knowledge => 'About the Mass';

  @override
  String get homeKnowledge =>
      'The forms of the Mass, the people\'s postures, the liturgical year, the servers, the chant';

  @override
  String get addedVotiveNotAllowed =>
      'Only at a low Mass on a day of the IV class.';

  @override
  String get about => 'About';

  @override
  String get aboutNote => 'Sources, licences, version';

  @override
  String get aboutIntro =>
      'A missal of the Traditional Latin Mass (Missale Romanum 1962), made to be read offline. Its texts come from the sources below; what none of them gives was translated for this missal.';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutTexts => 'Texts';

  @override
  String get aboutChant => 'Chant';

  @override
  String get aboutFonts => 'Fonts';

  @override
  String get aboutDo => 'The Latin, the calendar and most of the translations';

  @override
  String get aboutLasance =>
      'English prayers and chants Divinum Officium lacks';

  @override
  String get aboutDouay => 'English readings Divinum Officium lacks';

  @override
  String get aboutScio =>
      'Spanish readings (New Testament) Divinum Officium lacks';

  @override
  String get aboutTorresAmat =>
      'Spanish Old Testament readings Divinum Officium lacks';

  @override
  String get aboutSpanishMissals =>
      'Spanish prayers and chants Divinum Officium lacks, read from scans of the books';

  @override
  String get aboutGueranger =>
      'French prayers and chants Divinum Officium lacks';

  @override
  String get aboutGlaire => 'French readings Divinum Officium lacks';

  @override
  String get aboutAllioli => 'German readings';

  @override
  String get aboutGermanMissals => 'German prayers and chants';

  @override
  String get aboutOwn =>
      'What no source translates, the people\'s actions and the explanations';

  @override
  String get aboutGregobase => 'Transcriptions of the chants';

  @override
  String get aboutGregorio =>
      'The scores\' engraving, and the notes\' font, Greciliae';

  @override
  String get aboutFontList => 'The reading fonts; Junicode also for ℣ ℟ ✠';

  @override
  String get publicDomain => 'Public domain';

  @override
  String get aboutLicences => 'Licences';

  @override
  String get aboutOwnLicence =>
      'The app\'s code is under the MIT License; the texts written for this missal under the Creative Commons Attribution 4.0 License (CC BY 4.0).';

  @override
  String get feedback => 'Report a problem or suggest an improvement';

  @override
  String get feedbackNote =>
      'Opens a form; the app\'s details are copied for you to paste there';

  @override
  String get feedbackCopied =>
      'The app\'s details are copied: paste them into the form.';

  @override
  String feedbackByEmail(String email) {
    return 'The app\'s details are copied. Write to $email and paste them into your message.';
  }

  @override
  String feedbackNoBrowser(String url, String email) {
    return 'No browser could be opened. Go to $url or write to $email, and paste the details copied.';
  }
}
