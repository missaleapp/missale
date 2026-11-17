/// DO's German Propers are mostly only the Masses' titles: the readings this
/// missal fills from Allioli's Bible (`reading_fill.dart`) take their titles
/// from the Latin's, in German ([germanLine]), worded as the German hand
/// missals before the Council word them ("Lesung aus dem Propheten Isaias",
/// "✠ Aus dem heiligen Evangelium nach Lukas"), with the Vulgate's names, as
/// Allioli writes them.
library;

import 'latin_titles.dart';

/// The German of [line] when it is a Latin reading title or label, else
/// null.
String? germanLine(String line) => switch (parseLatinTitle(line)) {
  LabelTitle(:final label) => _labels[label],
  GospelTitle(:final evangelist, :final initium) =>
    switch (_evangelists[evangelist]) {
      final who? =>
        initium
            ? '✠ Anfang des heiligen Evangeliums nach $who.'
            : '✠ Aus dem heiligen Evangelium nach $who.',
      null => null,
    },
  EpistleTitle(:final apostle, :final to, :final number) => _epistle(
    apostle,
    to,
    number,
  ),
  BookTitle(:final book) => switch (_books[book]) {
    final b? => 'Lesung aus dem Buche $b.',
    null => null,
  },
  ProphetTitle(:final prophet) => switch (_prophets[prophet]) {
    final p? => 'Lesung aus dem Propheten $p.',
    null => null,
  },
  ActsTitle() => 'Lesung aus der Apostelgeschichte.',
};

String? _epistle(String apostle, String? to, int? number) {
  final who = _apostles[apostle];
  final addressee = to == null ? '' : _addressees[to];
  if (who == null || addressee == null) return null;
  final which = switch (number) {
    1 => 'ersten ',
    2 => 'zweiten ',
    _ => '',
  };
  return 'Lesung aus dem ${which}Briefe des heiligen Apostels $who'
      '${addressee.isEmpty ? '' : ' $addressee'}.';
}

const _labels = {
  'oratio super populum': 'Gebet über das Volk',
  'alleluja, alleluja': 'Alleluja, alleluja.',
  'alleluia, alleluia': 'Alleluja, alleluja.',
  'sacerdos respondet': 'Der Priester antwortet:',
  'alia antiphona': 'Andere Antiphon.',
  'antiphona': 'Antiphon',
};

const _evangelists = {
  'matthaeum': 'Matthäus',
  'mattheum': 'Matthäus', // DO's spelling, once
  'marcum': 'Markus',
  'lucam': 'Lukas',
  'joannem': 'Johannes',
};

const _apostles = {
  'pauli': 'Paulus',
  'petri': 'Petrus',
  'jacobi': 'Jakobus',
  'joannis': 'Johannes',
  'joanni': 'Johannes', // DO's misspelling, once
  'judae': 'Judas',
};

const _addressees = {
  'romanos': 'an die Römer',
  'corinthios': 'an die Korinther',
  'galatas': 'an die Galater',
  'ephesios': 'an die Epheser',
  'philippenses': 'an die Philipper',
  'colossenses': 'an die Kolosser',
  'thessalonicenses': 'an die Thessalonicher',
  'timotheum': 'an Timotheus',
  'titum': 'an Titus',
  'philemonem': 'an Philemon',
  'hebraeos': 'an die Hebräer',
};

/// "Léctio libri …" → "Lesung aus dem Buche …".
const _books = {
  'sapientiae': 'der Weisheit',
  'ecclesiastici': 'Ecclesiasticus',
  'proverbiorum': 'der Sprichwörter',
  'canticorum': 'des Hohenliedes',
  'genesis': 'Genesis',
  'exodi': 'Exodus',
  'levitici': 'Levitikus',
  'numeri': 'Numeri',
  'numerorum': 'Numeri',
  'deuteronomii': 'Deuteronomium',
  'josue': 'Josue',
  'judicum': 'der Richter',
  'ruth': 'Ruth',
  'regum': 'der Könige',
  'paralipomenon': 'Paralipomenon',
  'esdrae': 'Esdras',
  'tobiae': 'Tobias',
  'judith': 'Judith',
  'esther': 'Esther',
  'job': 'Job',
  'machabaeorum': 'der Makkabäer',
  'apocalypsis beati joannis apostoli':
      'der Geheimen Offenbarung des heiligen Apostels Johannes',
};

/// "Léctio … Prophétæ" → "Lesung aus dem Propheten …".
const _prophets = {
  'isaiae': 'Isaias',
  'jeremiae': 'Jeremias',
  'baruch': 'Baruch',
  'ezechielis': 'Ezechiel',
  'danielis': 'Daniel',
  'osee': 'Osee',
  'joelis': 'Joel',
  'amos': 'Amos',
  'abdiae': 'Abdias',
  'jonae': 'Jonas',
  'michaeae': 'Michäas',
  'nahum': 'Nahum',
  'habacuc': 'Habakuk',
  'sophoniae': 'Sophonias',
  'aggaei': 'Aggäus',
  'zachariae': 'Zacharias',
  'malachiae': 'Malachias',
};
