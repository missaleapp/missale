// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get homeOrdo =>
      'Nur die Teile, die in jeder Messe gesprochen werden, ohne die Lesungen und Gebete des Tages';

  @override
  String get homeToday =>
      'Die vollständige Messe des Tages: Lesungen, Gebete und Gesänge';

  @override
  String get homeChant => 'Die Gesänge der Messe, Antiphonen und Hymnen';

  @override
  String get homeOccasions =>
      'Messen ohne eigenes Datum: Totenmessen, Votivmessen, die Chrisammesse, die Commune der Heiligen';

  @override
  String get homeSettings => 'Einstellungen: Sprache, Design, Schrift';

  @override
  String get settings => 'Einstellungen';

  @override
  String get previousDay => 'Vorheriger Tag';

  @override
  String get nextDay => 'Nächster Tag';

  @override
  String get home => 'Startseite';

  @override
  String get massForm => 'Form der Messe';

  @override
  String loadError(String error) {
    return 'Die Texte konnten nicht geladen werden: $error';
  }

  @override
  String get appLanguage => 'Sprache';

  @override
  String get appLanguageNote =>
      'Die Sprache der Menüs und der Übersetzung neben dem Latein.';

  @override
  String get showTranslation => 'Übersetzung';

  @override
  String get showTranslationNote =>
      'Die Übersetzung neben dem Latein zeigen. Aus: nur Latein.';

  @override
  String get rubricsOnly => 'Nur Rubriken';

  @override
  String get rubricsOnlyNote =>
      'Nur die Rubriken, Überschriften und Hinweise übersetzen: die Gebete nur lateinisch.';

  @override
  String get appearance => 'Darstellung';

  @override
  String get themeClassic => 'Klassisch';

  @override
  String get themeNight => 'Nacht';

  @override
  String get themeOled => 'Schwarz (OLED)';

  @override
  String get themeEink => 'E-Ink';

  @override
  String get einkNote =>
      'Schwarz auf Weiß, ohne Animationen. Rubriken erscheinen kursiv statt rot.';

  @override
  String get layout => 'Anordnung';

  @override
  String get layoutAuto => 'Automatisch';

  @override
  String get layoutSideBySide => 'Nebeneinander';

  @override
  String get layoutStacked => 'Untereinander';

  @override
  String get font => 'Schrift';

  @override
  String get textSize => 'Textgröße';

  @override
  String get uiScale => 'Größe der Oberfläche';

  @override
  String get uiScaleAuto => 'Automatisch';

  @override
  String get uiScaleNote =>
      'Menüs und Titel folgen der Textgröße. Hier lassen sie sich weiter anpassen: Automatisch vergrößert sie auf Bildschirmen, die Text klein darstellen, wie manche E-Reader.';

  @override
  String get homeTodayPropers =>
      'Nur die Eigentexte des Tages: Lesungen und Gebete';

  @override
  String get boldResponses => 'Antworten des Volkes fett';

  @override
  String get boldResponsesNote =>
      'Was Ministrant und Volk antworten, fett drucken, im Latein und in der Übersetzung.';

  @override
  String get justifyText => 'Blocksatz';

  @override
  String get justifyTextNote =>
      'Gerader linker und rechter Rand, wie in einem gedruckten Messbuch.';

  @override
  String get compactText => 'Kompakter Text';

  @override
  String get compactTextNote =>
      'Ein wörtlich wiederholtes Gebet erscheint einmal, mit seiner Anzahl: (3×) Dómine, non sum dignus.';

  @override
  String get propersOnly => 'Nur die Eigentexte des Tages';

  @override
  String get propersOnlyNote =>
      'Für alle, die das Ordinarium schon kennen: Die Messe des Tages zeigt nur, was sich täglich ändert (Introitus, Kirchengebet, Lesungen, Präfation...). Das Ordo Missæ bleibt vollständig.';

  @override
  String get reading => 'Lesen';

  @override
  String get showRubrics => 'Rubriken zeigen';

  @override
  String get showRubricsNote =>
      'Die Anweisungen für den Priester, rot gedruckt';

  @override
  String get hideSilent => 'Stille Gebete ausblenden';

  @override
  String get hideSilentNote =>
      'Nur zeigen, was laut gesprochen wird. Die Gebete, die der Priester still spricht (Opferung, Kanon, vor der Kommunion), werden zu einer kurzen Markierung, damit Sie nicht auf etwas warten, das schon geschehen ist.';

  @override
  String get pageMode => 'Seitenmodus';

  @override
  String get pageModeNote =>
      'Blättern statt scrollen: rechts auf den Bildschirm tippen (links für zurück) oder die Lautstärke- / Blättertasten verwenden.';

  @override
  String get guide => 'Hilfe für Neulinge';

  @override
  String get showActions => 'Haltung der Gläubigen';

  @override
  String get showActionsNote =>
      'Wann man kniet, steht oder sitzt, sich bekreuzigt, an die Brust schlägt… Die Haltungen folgen dem verbreiteten Brauch; die Praxis vor Ort kann abweichen.';

  @override
  String get actionSignsNote =>
      'In den Gebeten zeigen diese Zeichen die Gesten des Volkes an der Stelle, wo sie geschehen:';

  @override
  String get explanations => 'Erklärungen';

  @override
  String get explanationsNote => 'Was in jedem Teil der Messe geschieht.';

  @override
  String get chant => 'Gesang';

  @override
  String get chantMode => 'Gesang in der Messe';

  @override
  String get chantOff => 'Aus';

  @override
  String get chantLinks => 'Verweise';

  @override
  String get chantInline => 'Noten im Text';

  @override
  String get chantModeNote =>
      'Verweise: ein ♪ bei jedem gesungenen Teil öffnet die Noten des Tages. Noten im Text: die Noten stehen vor den Worten.';

  @override
  String get hideChantText => 'Text der gesungenen Teile ausblenden';

  @override
  String get hideChantTextNote =>
      'Die Noten enthalten bereits die lateinischen Worte: Der Text danach und seine Übersetzung werden nicht angezeigt.';

  @override
  String get chantLibrary => 'Gregorianischer Choral';

  @override
  String get chantKyriale => 'Kyriale';

  @override
  String get chantCredo => 'Credo';

  @override
  String get chantRequiem => 'Totenmesse';

  @override
  String get chantTones => 'Töne der Messe';

  @override
  String get chantAntiphons => 'Marianische Antiphonen';

  @override
  String get chantHymns => 'Hymnen und Sequenzen';

  @override
  String get chantPrefaces => 'Präfationen';

  @override
  String chantSource(String source) {
    return 'Quelle: $source';
  }

  @override
  String chantMode1(String mode) {
    return '$mode. Ton';
  }

  @override
  String get chantToday => 'Die Gesänge des Tages';

  @override
  String get chantOtherMass => 'Eine andere Messe';

  @override
  String get addedPrayers => 'Der Messe hinzugefügte Gebete';

  @override
  String get addedJoined => 'Unter einem Schluss mit dem Gebet der Messe';

  @override
  String get addedVotive => 'Ein Votivgebet, nach den Kommemorationen';

  @override
  String get addedNone => 'Keines';

  @override
  String get chantChoice => 'Gesänge der Messe';

  @override
  String get chantChoiceNote =>
      'Die Zuordnung des Kyriale ist ein Brauch, keine Rubrik: wählen Sie, was Ihr Chor singt. Herkömmlich gehört die Messe I zur Osterzeit, die XVII zu den Sonntagen im Advent und in der Fastenzeit, IX und X zu Unserer Lieben Frau; die IV wird oft an Apostelfesten gesungen.';

  @override
  String chantByRubrics(String mass) {
    return 'Nach dem Kyriale ($mass)';
  }

  @override
  String get knowledge => 'Über die Messe';

  @override
  String get homeKnowledge =>
      'Die Formen der Messe, die Haltungen der Gläubigen, das Kirchenjahr, die Ministranten, der Gesang';

  @override
  String get addedVotiveNotAllowed =>
      'Nur in einer stillen Messe an einem Tag der IV. Klasse.';

  @override
  String get about => 'Über';

  @override
  String get aboutNote => 'Quellen, Lizenzen, Version';

  @override
  String get aboutIntro =>
      'Ein Messbuch der überlieferten lateinischen Messe (Missale Romanum 1962), zum Lesen ohne Internet. Seine Texte stammen aus den folgenden Quellen; was keine von ihnen bietet, wurde für dieses Messbuch übersetzt.';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutTexts => 'Texte';

  @override
  String get aboutChant => 'Choral';

  @override
  String get aboutFonts => 'Schriften';

  @override
  String get aboutDo =>
      'Das Latein, der Kalender und die meisten Übersetzungen';

  @override
  String get aboutLasance =>
      'Englische Gebete und Gesänge, die Divinum Officium fehlen';

  @override
  String get aboutDouay => 'Englische Lesungen, die Divinum Officium fehlen';

  @override
  String get aboutScio =>
      'Spanische Lesungen (Neues Testament), die Divinum Officium fehlen';

  @override
  String get aboutTorresAmat =>
      'Spanische Lesungen aus dem Alten Testament, die Divinum Officium fehlen';

  @override
  String get aboutSpanishMissals =>
      'Spanische Gebete und Gesänge, die Divinum Officium fehlen, aus Scans der Bücher gelesen';

  @override
  String get aboutGueranger =>
      'Französische Gebete und Gesänge, die Divinum Officium fehlen';

  @override
  String get aboutGlaire =>
      'Französische Lesungen, die Divinum Officium fehlen';

  @override
  String get aboutAllioli => 'Deutsche Lesungen';

  @override
  String get aboutGermanMissals => 'Deutsche Gebete und Gesänge';

  @override
  String get aboutOwn =>
      'Was keine Quelle übersetzt, die Handlungen der Gläubigen und die Erklärungen';

  @override
  String get aboutGregobase => 'Übertragungen der Gesänge';

  @override
  String get aboutGregorio => 'Der Notensatz und die Notenschrift Greciliae';

  @override
  String get aboutFontList => 'Die Leseschriften; Junicode auch für ℣ ℟ ✠';

  @override
  String get publicDomain => 'Gemeinfrei';

  @override
  String get aboutLicences => 'Lizenzen';

  @override
  String get aboutOwnLicence =>
      'Der Code der App steht unter der MIT-Lizenz, die für dieses Messbuch geschriebenen Texte unter der Lizenz Creative Commons Namensnennung 4.0 (CC BY 4.0).';

  @override
  String get feedback => 'Fehler melden oder Verbesserung vorschlagen';

  @override
  String get feedbackNote =>
      'Öffnet ein Formular; die Angaben der App werden kopiert, damit Sie sie dort einfügen';

  @override
  String get feedbackCopied =>
      'Die Angaben der App sind kopiert: Fügen Sie sie in das Formular ein.';

  @override
  String feedbackByEmail(String email) {
    return 'Die Angaben der App sind kopiert. Schreiben Sie an $email und fügen Sie sie in Ihre Nachricht ein.';
  }

  @override
  String feedbackNoBrowser(String url, String email) {
    return 'Es ließ sich kein Browser öffnen. Besuchen Sie $url oder schreiben Sie an $email und fügen Sie die kopierten Angaben ein.';
  }
}
