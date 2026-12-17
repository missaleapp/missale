// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get homeOrdo =>
      'Seulement les parties dites à chaque messe, sans les lectures ni les oraisons du jour';

  @override
  String get homeToday =>
      'La messe du jour complète : ses lectures, ses oraisons et ses chants';

  @override
  String get homeChant => 'Les chants de la messe, antiennes et hymnes';

  @override
  String get homeOccasions =>
      'Messes sans date propre : des défunts, votives, la Messe chrismale, le Commun des Saints';

  @override
  String get homeSettings => 'Options : langue, thème, police';

  @override
  String get settings => 'Options';

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String get home => 'Accueil';

  @override
  String get massForm => 'Forme de la messe';

  @override
  String loadError(String error) {
    return 'Impossible de charger les textes : $error';
  }

  @override
  String get appLanguage => 'Langue';

  @override
  String get appLanguageNote =>
      'La langue des menus, et de la traduction à côté du latin.';

  @override
  String get showTranslation => 'Traduction';

  @override
  String get showTranslationNote =>
      'Afficher la traduction à côté du latin. Désactivé : latin seul.';

  @override
  String get rubricsOnly => 'Rubriques seules';

  @override
  String get rubricsOnlyNote =>
      'Ne traduire que les rubriques, les titres et le guide : les prières en latin seul.';

  @override
  String get appearance => 'Apparence';

  @override
  String get themeClassic => 'Classique';

  @override
  String get themeNight => 'Nuit';

  @override
  String get themeOled => 'Noir (OLED)';

  @override
  String get themeEink => 'Encre électronique';

  @override
  String get einkNote =>
      'Noir sur blanc, sans animations. Les rubriques sont en italique au lieu du rouge.';

  @override
  String get layout => 'Disposition';

  @override
  String get layoutAuto => 'Automatique';

  @override
  String get layoutSideBySide => 'Côte à côte';

  @override
  String get layoutStacked => 'L’un sous l’autre';

  @override
  String get font => 'Police';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get uiScale => 'Taille de l’interface';

  @override
  String get uiScaleAuto => 'Automatique';

  @override
  String get uiScaleNote =>
      'Les menus et les titres suivent la taille du texte. Ce réglage les ajuste encore : Automatique les agrandit sur les écrans qui affichent le texte petit, comme certaines liseuses.';

  @override
  String get homeTodayPropers =>
      'Seulement les textes propres du jour : lectures et oraisons';

  @override
  String get boldResponses => 'Réponses du peuple en gras';

  @override
  String get boldResponsesNote =>
      'Imprimer en gras ce que répondent le servant et le peuple, en latin et dans la traduction.';

  @override
  String get justifyText => 'Texte justifié';

  @override
  String get justifyTextNote =>
      'Bords gauche et droit alignés, comme dans un missel imprimé.';

  @override
  String get compactText => 'Texte compact';

  @override
  String get compactTextNote =>
      'Une prière répétée mot pour mot n’apparaît qu’une fois, avec son nombre : (3×) Dómine, non sum dignus.';

  @override
  String get propersOnly => 'Seulement les textes propres du jour';

  @override
  String get propersOnlyNote =>
      'Pour qui connaît déjà l’ordinaire : la messe du jour ne montre que ce qui change chaque jour (introït, collecte, lectures, préface...). L’Ordo Missæ reste complet.';

  @override
  String get reading => 'Lecture';

  @override
  String get showRubrics => 'Afficher les rubriques';

  @override
  String get showRubricsNote =>
      'Les indications pour le prêtre, imprimées en rouge';

  @override
  String get hideSilent => 'Masquer les prières silencieuses';

  @override
  String get hideSilentNote =>
      'N’afficher que ce qui est dit à voix haute. Les prières que le prêtre dit en silence (offertoire, canon, avant la communion) deviennent un court repère, pour ne pas attendre ce qui a déjà eu lieu.';

  @override
  String get pageMode => 'Mode page';

  @override
  String get pageModeNote =>
      'Tourner les pages au lieu de faire défiler : touchez la droite de l’écran (ou la gauche pour revenir), ou utilisez les boutons de volume / de page.';

  @override
  String get guide => 'Guide pour les débutants';

  @override
  String get showActions => 'Gestes des fidèles';

  @override
  String get showActionsNote =>
      'Quand s’agenouiller, se lever ou s’asseoir, faire le signe de la croix, se frapper la poitrine… Les attitudes suivent l’usage courant ; la pratique locale varie.';

  @override
  String get actionSignsNote =>
      'Dans les prières, ces signes indiquent les gestes des fidèles à l’endroit où ils se font :';

  @override
  String get explanations => 'Explications';

  @override
  String get explanationsNote => 'Ce qui se passe à chaque partie de la messe.';

  @override
  String get chant => 'Chant';

  @override
  String get chantMode => 'Le chant dans la messe';

  @override
  String get chantOff => 'Désactivé';

  @override
  String get chantLinks => 'Liens';

  @override
  String get chantInline => 'Partitions dans le texte';

  @override
  String get chantModeNote =>
      'Liens : un ♪ sur chaque partie chantée ouvre la partition du jour. Partitions dans le texte : la partition est affichée avant les paroles.';

  @override
  String get hideChantText => 'Masquer le texte des parties chantées';

  @override
  String get hideChantTextNote =>
      'La partition porte déjà les paroles latines : le texte qui la suit et sa traduction ne sont pas affichés.';

  @override
  String get chantLibrary => 'Chant grégorien';

  @override
  String get chantKyriale => 'Kyriale';

  @override
  String get chantCredo => 'Credo';

  @override
  String get chantRequiem => 'Messe des défunts';

  @override
  String get chantTones => 'Tons de la messe';

  @override
  String get chantAntiphons => 'Antiennes mariales';

  @override
  String get chantHymns => 'Hymnes et séquences';

  @override
  String get chantPrefaces => 'Préfaces';

  @override
  String chantSource(String source) {
    return 'Source : $source';
  }

  @override
  String chantMode1(String mode) {
    return 'Mode $mode';
  }

  @override
  String get chantToday => 'Les chants du jour';

  @override
  String get chantOtherMass => 'Une autre messe';

  @override
  String get addedPrayers => 'Oraisons ajoutées à cette Messe';

  @override
  String get addedJoined =>
      'Sous une seule conclusion avec l’oraison de la Messe';

  @override
  String get addedVotive => 'Une oraison votive, après les commémoraisons';

  @override
  String get addedNone => 'Aucune';

  @override
  String get chantChoice => 'Chants de la messe';

  @override
  String get chantChoiceNote =>
      'Le choix du Kyriale est une coutume, non une rubrique : choisissez ce que chante votre chœur. Par tradition, la messe I est propre au temps pascal, la XVII aux dimanches de l’Avent et du Carême, la IX et la X à Notre-Dame ; la IV se chante souvent aux fêtes des Apôtres.';

  @override
  String chantByRubrics(String mass) {
    return 'Selon le Kyriale ($mass)';
  }

  @override
  String get knowledge => 'À propos de la messe';

  @override
  String get homeKnowledge =>
      'Les formes de la messe, les attitudes des fidèles, l’année liturgique, les servants, le chant';

  @override
  String get addedVotiveNotAllowed =>
      'Seulement à une Messe basse, un jour de IVe classe.';

  @override
  String get about => 'À propos';

  @override
  String get aboutNote => 'Sources, licences, version';

  @override
  String get aboutIntro =>
      'Un missel de la messe traditionnelle en latin (Missale Romanum 1962), fait pour être lu hors ligne. Ses textes viennent des sources ci-dessous ; ce qu’aucune ne donne a été traduit pour ce missel.';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutTexts => 'Textes';

  @override
  String get aboutChant => 'Chant';

  @override
  String get aboutFonts => 'Polices';

  @override
  String get aboutDo => 'Le latin, le calendrier et la plupart des traductions';

  @override
  String get aboutLasance =>
      'Prières et chants anglais absents de Divinum Officium';

  @override
  String get aboutDouay => 'Lectures anglaises absentes de Divinum Officium';

  @override
  String get aboutScio =>
      'Lectures espagnoles (Nouveau Testament) absentes de Divinum Officium';

  @override
  String get aboutTorresAmat =>
      'Lectures espagnoles de l\'Ancien Testament absentes de Divinum Officium';

  @override
  String get aboutSpanishMissals =>
      'Prières et chants espagnols absents de Divinum Officium, lus sur des numérisations des livres';

  @override
  String get aboutGueranger =>
      'Prières et chants français absents de Divinum Officium';

  @override
  String get aboutGlaire => 'Lectures françaises absentes de Divinum Officium';

  @override
  String get aboutAllioli => 'Lectures allemandes';

  @override
  String get aboutGermanMissals => 'Prières et chants allemands';

  @override
  String get aboutOwn =>
      'Ce qu’aucune source ne traduit, les gestes des fidèles et les explications';

  @override
  String get aboutGregobase => 'Transcriptions des chants';

  @override
  String get aboutGregorio =>
      'La gravure des partitions et la police des notes, Greciliae';

  @override
  String get aboutFontList =>
      'Les polices de lecture ; Junicode aussi pour ℣ ℟ ✠';

  @override
  String get publicDomain => 'Domaine public';

  @override
  String get aboutLicences => 'Licences';

  @override
  String get aboutOwnLicence =>
      'Le code de l’application est sous licence MIT ; les textes écrits pour ce missel, sous licence Creative Commons Attribution 4.0 (CC BY 4.0).';

  @override
  String get feedback => 'Signaler un problème ou suggérer une amélioration';

  @override
  String get feedbackNote =>
      'Ouvre un formulaire ; les informations de l’application sont copiées pour que vous les y colliez';

  @override
  String get feedbackCopied =>
      'Les informations de l’application sont copiées : collez-les dans le formulaire.';

  @override
  String feedbackByEmail(String email) {
    return 'Les informations de l’application sont copiées. Écrivez à $email et collez-les dans votre message.';
  }

  @override
  String feedbackNoBrowser(String url, String email) {
    return 'Aucun navigateur n’a pu s’ouvrir. Allez sur $url ou écrivez à $email, et collez les informations copiées.';
  }
}
