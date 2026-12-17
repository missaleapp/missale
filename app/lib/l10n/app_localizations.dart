import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
  ];

  /// Subtitle of 'Ordo Missæ' on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Only the parts said at every Mass, without the day\'s readings and prayers'**
  String get homeOrdo;

  /// Subtitle of 'Missa hodierna' on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Today\'s complete Mass: its readings, prayers and chants'**
  String get homeToday;

  /// No description provided for @homeChant.
  ///
  /// In en, this message translates to:
  /// **'The chants of the Mass, antiphons and hymns'**
  String get homeChant;

  /// Subtitle of 'Missæ votivæ' on the home screen: the Masses for occasions.
  ///
  /// In en, this message translates to:
  /// **'Masses with no date of their own: for the dead, votive Masses, the Chrism Mass, the Commons of the Saints'**
  String get homeOccasions;

  /// No description provided for @homeSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings: language, theme, font'**
  String get homeSettings;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @massForm.
  ///
  /// In en, this message translates to:
  /// **'Form of the Mass'**
  String get massForm;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the texts: {error}'**
  String loadError(String error);

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get appLanguage;

  /// No description provided for @appLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'The language of the menus, and of the translation beside the Latin.'**
  String get appLanguageNote;

  /// No description provided for @showTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get showTranslation;

  /// No description provided for @showTranslationNote.
  ///
  /// In en, this message translates to:
  /// **'Show the translation beside the Latin. Off: Latin only.'**
  String get showTranslationNote;

  /// No description provided for @rubricsOnly.
  ///
  /// In en, this message translates to:
  /// **'Rubrics only'**
  String get rubricsOnly;

  /// No description provided for @rubricsOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Translate only the rubrics, headings and guide: the prayers in Latin alone.'**
  String get rubricsOnlyNote;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get themeClassic;

  /// No description provided for @themeNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get themeNight;

  /// No description provided for @themeOled.
  ///
  /// In en, this message translates to:
  /// **'Black (OLED)'**
  String get themeOled;

  /// No description provided for @themeEink.
  ///
  /// In en, this message translates to:
  /// **'E-ink'**
  String get themeEink;

  /// No description provided for @einkNote.
  ///
  /// In en, this message translates to:
  /// **'Black on white, no animations. Rubrics appear in italic instead of red.'**
  String get einkNote;

  /// No description provided for @layout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layout;

  /// No description provided for @layoutAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get layoutAuto;

  /// No description provided for @layoutSideBySide.
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get layoutSideBySide;

  /// No description provided for @layoutStacked.
  ///
  /// In en, this message translates to:
  /// **'Stacked'**
  String get layoutStacked;

  /// No description provided for @font.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get font;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @uiScale.
  ///
  /// In en, this message translates to:
  /// **'Interface size'**
  String get uiScale;

  /// No description provided for @uiScaleAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get uiScaleAuto;

  /// No description provided for @uiScaleNote.
  ///
  /// In en, this message translates to:
  /// **'Menus and titles follow the text size. This adjusts them further: Automatic enlarges them on screens that draw text small, such as some e-readers.'**
  String get uiScaleNote;

  /// No description provided for @homeTodayPropers.
  ///
  /// In en, this message translates to:
  /// **'Only today\'s own texts: its readings and prayers'**
  String get homeTodayPropers;

  /// No description provided for @boldResponses.
  ///
  /// In en, this message translates to:
  /// **'People\'s answers in bold'**
  String get boldResponses;

  /// No description provided for @boldResponsesNote.
  ///
  /// In en, this message translates to:
  /// **'Print what the server and the people answer in bold, in the Latin and in the translation.'**
  String get boldResponsesNote;

  /// No description provided for @justifyText.
  ///
  /// In en, this message translates to:
  /// **'Justified text'**
  String get justifyText;

  /// No description provided for @justifyTextNote.
  ///
  /// In en, this message translates to:
  /// **'Straight left and right edges, as in a printed missal.'**
  String get justifyTextNote;

  /// No description provided for @compactText.
  ///
  /// In en, this message translates to:
  /// **'Compact text'**
  String get compactText;

  /// No description provided for @compactTextNote.
  ///
  /// In en, this message translates to:
  /// **'A prayer repeated word for word is shown once, with its count: (3×) Dómine, non sum dignus.'**
  String get compactTextNote;

  /// No description provided for @propersOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the day\'s own texts'**
  String get propersOnly;

  /// No description provided for @propersOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'For those who know the Ordinary by heart: the day\'s Mass shows only what changes from day to day (Introit, Collect, readings, Preface...). The Ordo Missæ stays complete.'**
  String get propersOnlyNote;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get reading;

  /// No description provided for @showRubrics.
  ///
  /// In en, this message translates to:
  /// **'Show rubrics'**
  String get showRubrics;

  /// No description provided for @showRubricsNote.
  ///
  /// In en, this message translates to:
  /// **'The priest\'s instructions, printed in red'**
  String get showRubricsNote;

  /// No description provided for @hideSilent.
  ///
  /// In en, this message translates to:
  /// **'Hide silent prayers'**
  String get hideSilent;

  /// No description provided for @hideSilentNote.
  ///
  /// In en, this message translates to:
  /// **'Show only what is said aloud. Prayers the priest says in silence (Offertory, Canon, before Communion) become a short marker, so you don\'t wait for something that already happened.'**
  String get hideSilentNote;

  /// No description provided for @pageMode.
  ///
  /// In en, this message translates to:
  /// **'Page mode'**
  String get pageMode;

  /// No description provided for @pageModeNote.
  ///
  /// In en, this message translates to:
  /// **'Turn pages instead of scrolling: tap the right of the screen (or the left to go back), or use the volume / page buttons.'**
  String get pageModeNote;

  /// No description provided for @guide.
  ///
  /// In en, this message translates to:
  /// **'Guide for newcomers'**
  String get guide;

  /// No description provided for @showActions.
  ///
  /// In en, this message translates to:
  /// **'People\'s actions'**
  String get showActions;

  /// No description provided for @showActionsNote.
  ///
  /// In en, this message translates to:
  /// **'When to kneel, stand or sit, make the sign of the cross, strike the breast... Postures follow common custom; local practice varies.'**
  String get showActionsNote;

  /// No description provided for @actionSignsNote.
  ///
  /// In en, this message translates to:
  /// **'Inside the prayers, these signs show the people\'s actions where they happen:'**
  String get actionSignsNote;

  /// No description provided for @explanations.
  ///
  /// In en, this message translates to:
  /// **'Explanations'**
  String get explanations;

  /// No description provided for @explanationsNote.
  ///
  /// In en, this message translates to:
  /// **'What happens in each part of the Mass.'**
  String get explanationsNote;

  /// No description provided for @chant.
  ///
  /// In en, this message translates to:
  /// **'Chant'**
  String get chant;

  /// No description provided for @chantMode.
  ///
  /// In en, this message translates to:
  /// **'Chant in the Mass'**
  String get chantMode;

  /// No description provided for @chantOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get chantOff;

  /// No description provided for @chantLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get chantLinks;

  /// No description provided for @chantInline.
  ///
  /// In en, this message translates to:
  /// **'Scores in the text'**
  String get chantInline;

  /// No description provided for @chantModeNote.
  ///
  /// In en, this message translates to:
  /// **'Links: a ♪ on each sung part opens the day\'s score. Scores in the text: the score is shown before the words.'**
  String get chantModeNote;

  /// No description provided for @hideChantText.
  ///
  /// In en, this message translates to:
  /// **'Hide the text of sung parts'**
  String get hideChantText;

  /// No description provided for @hideChantTextNote.
  ///
  /// In en, this message translates to:
  /// **'The score already carries the Latin words, so the text after it and its translation are left out.'**
  String get hideChantTextNote;

  /// No description provided for @chantLibrary.
  ///
  /// In en, this message translates to:
  /// **'Gregorian chant'**
  String get chantLibrary;

  /// No description provided for @chantKyriale.
  ///
  /// In en, this message translates to:
  /// **'Kyriale'**
  String get chantKyriale;

  /// No description provided for @chantCredo.
  ///
  /// In en, this message translates to:
  /// **'Credo'**
  String get chantCredo;

  /// No description provided for @chantRequiem.
  ///
  /// In en, this message translates to:
  /// **'Mass for the dead'**
  String get chantRequiem;

  /// No description provided for @chantTones.
  ///
  /// In en, this message translates to:
  /// **'Tones of the Mass'**
  String get chantTones;

  /// No description provided for @chantAntiphons.
  ///
  /// In en, this message translates to:
  /// **'Marian antiphons'**
  String get chantAntiphons;

  /// No description provided for @chantHymns.
  ///
  /// In en, this message translates to:
  /// **'Hymns and sequences'**
  String get chantHymns;

  /// No description provided for @chantPrefaces.
  ///
  /// In en, this message translates to:
  /// **'Prefaces'**
  String get chantPrefaces;

  /// No description provided for @chantSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String chantSource(String source);

  /// No description provided for @chantMode1.
  ///
  /// In en, this message translates to:
  /// **'Mode {mode}'**
  String chantMode1(String mode);

  /// No description provided for @chantToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s chants'**
  String get chantToday;

  /// No description provided for @chantOtherMass.
  ///
  /// In en, this message translates to:
  /// **'Another Mass'**
  String get chantOtherMass;

  /// No description provided for @addedPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers added to this Mass'**
  String get addedPrayers;

  /// No description provided for @addedJoined.
  ///
  /// In en, this message translates to:
  /// **'Under one conclusion with the Mass\'s prayer'**
  String get addedJoined;

  /// No description provided for @addedVotive.
  ///
  /// In en, this message translates to:
  /// **'A votive prayer, after the commemorations'**
  String get addedVotive;

  /// No description provided for @addedNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get addedNone;

  /// No description provided for @chantChoice.
  ///
  /// In en, this message translates to:
  /// **'Chants of the Mass'**
  String get chantChoice;

  /// No description provided for @chantChoiceNote.
  ///
  /// In en, this message translates to:
  /// **'The Kyriale\'s choice is a custom, not a rubric: choose what your choir sings. By custom Mass I belongs to Paschaltide, XVII to the Sundays of Advent and Lent, IX and X to Our Lady; IV is often sung for the Apostles.'**
  String get chantChoiceNote;

  /// No description provided for @chantByRubrics.
  ///
  /// In en, this message translates to:
  /// **'As the Kyriale assigns ({mass})'**
  String chantByRubrics(String mass);

  /// No description provided for @knowledge.
  ///
  /// In en, this message translates to:
  /// **'About the Mass'**
  String get knowledge;

  /// No description provided for @homeKnowledge.
  ///
  /// In en, this message translates to:
  /// **'The forms of the Mass, the people\'s postures, the liturgical year, the servers, the chant'**
  String get homeKnowledge;

  /// No description provided for @addedVotiveNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Only at a low Mass on a day of the IV class.'**
  String get addedVotiveNotAllowed;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutNote.
  ///
  /// In en, this message translates to:
  /// **'Sources, licences, version'**
  String get aboutNote;

  /// No description provided for @aboutIntro.
  ///
  /// In en, this message translates to:
  /// **'A missal of the Traditional Latin Mass (Missale Romanum 1962), made to be read offline. Its texts come from the sources below; what none of them gives was translated for this missal.'**
  String get aboutIntro;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutTexts.
  ///
  /// In en, this message translates to:
  /// **'Texts'**
  String get aboutTexts;

  /// No description provided for @aboutChant.
  ///
  /// In en, this message translates to:
  /// **'Chant'**
  String get aboutChant;

  /// No description provided for @aboutFonts.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get aboutFonts;

  /// No description provided for @aboutDo.
  ///
  /// In en, this message translates to:
  /// **'The Latin, the calendar and most of the translations'**
  String get aboutDo;

  /// No description provided for @aboutLasance.
  ///
  /// In en, this message translates to:
  /// **'English prayers and chants Divinum Officium lacks'**
  String get aboutLasance;

  /// No description provided for @aboutDouay.
  ///
  /// In en, this message translates to:
  /// **'English readings Divinum Officium lacks'**
  String get aboutDouay;

  /// No description provided for @aboutScio.
  ///
  /// In en, this message translates to:
  /// **'Spanish readings (New Testament) Divinum Officium lacks'**
  String get aboutScio;

  /// No description provided for @aboutTorresAmat.
  ///
  /// In en, this message translates to:
  /// **'Spanish Old Testament readings Divinum Officium lacks'**
  String get aboutTorresAmat;

  /// No description provided for @aboutSpanishMissals.
  ///
  /// In en, this message translates to:
  /// **'Spanish prayers and chants Divinum Officium lacks, read from scans of the books'**
  String get aboutSpanishMissals;

  /// No description provided for @aboutGueranger.
  ///
  /// In en, this message translates to:
  /// **'French prayers and chants Divinum Officium lacks'**
  String get aboutGueranger;

  /// No description provided for @aboutGlaire.
  ///
  /// In en, this message translates to:
  /// **'French readings Divinum Officium lacks'**
  String get aboutGlaire;

  /// No description provided for @aboutAllioli.
  ///
  /// In en, this message translates to:
  /// **'German readings'**
  String get aboutAllioli;

  /// No description provided for @aboutGermanMissals.
  ///
  /// In en, this message translates to:
  /// **'German prayers and chants'**
  String get aboutGermanMissals;

  /// No description provided for @aboutOwn.
  ///
  /// In en, this message translates to:
  /// **'What no source translates, the people\'s actions and the explanations'**
  String get aboutOwn;

  /// No description provided for @aboutGregobase.
  ///
  /// In en, this message translates to:
  /// **'Transcriptions of the chants'**
  String get aboutGregobase;

  /// No description provided for @aboutGregorio.
  ///
  /// In en, this message translates to:
  /// **'The scores\' engraving, and the notes\' font, Greciliae'**
  String get aboutGregorio;

  /// No description provided for @aboutFontList.
  ///
  /// In en, this message translates to:
  /// **'The reading fonts; Junicode also for ℣ ℟ ✠'**
  String get aboutFontList;

  /// No description provided for @publicDomain.
  ///
  /// In en, this message translates to:
  /// **'Public domain'**
  String get publicDomain;

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get aboutLicences;

  /// No description provided for @aboutOwnLicence.
  ///
  /// In en, this message translates to:
  /// **'The app\'s code is under the MIT License; the texts written for this missal under the Creative Commons Attribution 4.0 License (CC BY 4.0).'**
  String get aboutOwnLicence;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Report a problem or suggest an improvement'**
  String get feedback;

  /// No description provided for @feedbackNote.
  ///
  /// In en, this message translates to:
  /// **'Opens a form; the app\'s details are copied for you to paste there'**
  String get feedbackNote;

  /// No description provided for @feedbackCopied.
  ///
  /// In en, this message translates to:
  /// **'The app\'s details are copied: paste them into the form.'**
  String get feedbackCopied;

  /// No description provided for @feedbackByEmail.
  ///
  /// In en, this message translates to:
  /// **'The app\'s details are copied. Write to {email} and paste them into your message.'**
  String feedbackByEmail(String email);

  /// No description provided for @feedbackNoBrowser.
  ///
  /// In en, this message translates to:
  /// **'No browser could be opened. Go to {url} or write to {email}, and paste the details copied.'**
  String feedbackNoBrowser(String url, String email);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
