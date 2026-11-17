/// DO's French Propers translate the texts but leave the readings' titles
/// in Latin ("Léctio Isaíæ Prophétæ", "Sequéntia ✠ sancti Evangélii
/// secúndum Lucam") and a few labels: [frenchLine] gives them in French, as
/// French hand missals word them.
library;

import 'french_holy_week_rubrics.dart';
import 'french_rubrics.dart';
import 'latin_titles.dart';

/// The French of [line] when it is a Latin reading title or label, else
/// null.
String? frenchLine(String line) =>
    frenchRubrics[line.trim()] ??
    _holyWeek[_plainRubric(line)] ??
    _fromTitle(line);

/// [frenchHolyWeekRubrics] by their words alone: DO's line as it reaches
/// the lookup (after this missal's fixes to it) may differ in its spacing
/// (French spaces before ":" and ";") and in the scan's "!" line breaks.
final _holyWeek = {
  for (final MapEntry(:key, :value) in frenchHolyWeekRubrics.entries)
    _plainRubric(key): value,
};

String _plainRubric(String s) => s
    .replaceAll(RegExp(r'[\s\u00a0\u202f!]+'), ' ')
    .replaceAll(RegExp(r' (?=[:;?])'), '')
    .trim();

String? _fromTitle(String line) => switch (parseLatinTitle(line)) {
  LabelTitle(:final label) => _labels[label],
  GospelTitle(:final evangelist, :final initium) =>
    switch (_evangelists[evangelist]) {
      final who? =>
        '${initium ? 'Commencement' : 'Suite'} ✠ du saint Évangile selon saint $who.',
      null => null,
    },
  EpistleTitle(:final apostle, :final to, :final number) => _epistle(
    apostle,
    to,
    number,
  ),
  BookTitle(:final book) => switch (_books[book]) {
    final b? => 'Lecture du livre $b.',
    null => null,
  },
  ProphetTitle(:final prophet) => switch (_prophets[prophet]) {
    final p? => 'Lecture du prophète $p.',
    null => null,
  },
  ActsTitle() => 'Lecture des Actes des Apôtres.',
};

String? _epistle(String apostle, String? to, int? number) {
  final who = _apostles[apostle];
  final addressee = to == null ? '' : _addressees[to];
  if (who == null || addressee == null) return null;
  final epistle = switch (number) {
    1 => 'la première Épître',
    2 => 'la seconde Épître',
    _ => 'l’Épître',
  };
  return 'Lecture de $epistle de saint $who Apôtre'
      '${addressee.isEmpty ? '' : ' $addressee'}.';
}

const _labels = {
  'oratio super populum': 'Oraison sur le peuple',
  'alleluja, alleluja': 'Alléluia, alléluia.',
  'alleluia, alleluia': 'Alléluia, alléluia.',
  'sacerdos respondet': 'Le prêtre répond:',
  'alia antiphona': 'Autre antienne.',
};

const _evangelists = {
  'matthaeum': 'Matthieu',
  'mattheum': 'Matthieu', // DO's spelling, once
  'marcum': 'Marc',
  'lucam': 'Luc',
  'joannem': 'Jean',
};

const _apostles = {
  'pauli': 'Paul',
  'petri': 'Pierre',
  'jacobi': 'Jacques',
  'joannis': 'Jean',
  'judae': 'Jude',
};

const _addressees = {
  'romanos': 'aux Romains',
  'corinthios': 'aux Corinthiens',
  'galatas': 'aux Galates',
  'ephesios': 'aux Éphésiens',
  'philippenses': 'aux Philippiens',
  'colossenses': 'aux Colossiens',
  'thessalonicenses': 'aux Thessaloniciens',
  'timotheum': 'à Timothée',
  'titum': 'à Tite',
  'philemonem': 'à Philémon',
  'hebraeos': 'aux Hébreux',
};

/// "Léctio libri …" → "Lecture du livre …".
const _books = {
  'sapientiae': 'de la Sagesse',
  'ecclesiastici': 'de l’Ecclésiastique',
  'proverbiorum': 'des Proverbes',
  'canticorum': 'du Cantique des cantiques',
  'genesis': 'de la Genèse',
  'exodi': 'de l’Exode',
  'levitici': 'du Lévitique',
  'numeri': 'des Nombres',
  'numerorum': 'des Nombres',
  'deuteronomii': 'du Deutéronome',
  'josue': 'de Josué',
  'judicum': 'des Juges',
  'ruth': 'de Ruth',
  'regum': 'des Rois',
  'paralipomenon': 'des Paralipomènes',
  'esdrae': 'd’Esdras',
  'tobiae': 'de Tobie',
  'judith': 'de Judith',
  'esther': 'd’Esther',
  'job': 'de Job',
  'machabaeorum': 'des Maccabées',
  'apocalypsis beati joannis apostoli': 'de l’Apocalypse de saint Jean Apôtre',
};

/// "Léctio … Prophétæ" → "Lecture du prophète …".
const _prophets = {
  'isaiae': 'Isaïe',
  'jeremiae': 'Jérémie',
  'baruch': 'Baruch',
  'ezechielis': 'Ézéchiel',
  'danielis': 'Daniel',
  'osee': 'Osée',
  'joelis': 'Joël',
  'amos': 'Amos',
  'abdiae': 'Abdias',
  'jonae': 'Jonas',
  'michaeae': 'Michée',
  'nahum': 'Nahum',
  'habacuc': 'Habacuc',
  'sophoniae': 'Sophonie',
  'aggaei': 'Aggée',
  'zachariae': 'Zacharie',
  'malachiae': 'Malachie',
};

/// French punctuation: a no-break space before `: ; ? !` and inside « »
/// (DO's French is inconsistent, and the importer's normalization drops
/// the space before a colon). A colon between digits (`Ps 91:13`) is a
/// reference, left alone.
String frenchTypography(String s) => s
    .replaceAllMapped(
      RegExp(
        r'([^\s\d'
        '$_nbsp'
        r'])[ '
        '$_nbsp'
        r']?([:;?!])(?=\s|$|[»)⟧])',
      ),
      (m) => '${m[1]}$_nbsp${m[2]}',
    )
    .replaceAll(RegExp('«[ $_nbsp]?'), '«$_nbsp')
    .replaceAll(RegExp('[ $_nbsp]?»'), '$_nbsp»');

const _nbsp = '\u00A0';
