/// What the day's Mass sings, by the Kyriale's rubrics (Graduale Romanum,
/// 1961) for the 1962 calendar: which Mass of the Kyriale, which Credo,
/// the Asperges or Vidi aquam, the dismissal, the preface's and the Pater
/// noster's tones; a Requiem its own chants.
library;

import 'calendar.dart';
import 'chant.dart';

/// The parts of the Mass that may have a score, in their order.
const chantParts = [
  'asperges',
  'introitus',
  'kyrie',
  'gloria',
  'graduale',
  'tractus',
  'sequentia',
  'credo',
  'offertorium',
  'preface',
  'sanctus',
  'pater',
  'agnus',
  'communio',
  'ite',
  // The absolution after a Requiem (its `postMissam`).
  'libera',
  'paradisum',
];

class DayChants {
  const DayChants(this.mass, this.scores, {this.credo});

  /// The Kyriale's Mass (null at a Requiem).
  final KyrialeMass? mass;

  /// The Credo's number (`III`) when the day has one.
  final String? credo;

  /// Part ([chantParts]) → score.
  final Map<String, int> scores;
}

/// The Kyriale's Mass for [day] (`I` … `XVIII`), by its rubrics.
String kyrialeMassFor(MassDay day) {
  final sunday = day.date.weekday == DateTime.sunday;
  final title = day.title.toLowerCase();
  // Our Lady's feasts, her Common and votive Masses (the Immaculate
  // Conception's); not the Holy Family, whose title names her.
  final marian =
      (day.winner.startsWith('Sancti/') || day.winner.startsWith('Commune/')) &&
      !title.contains('famili') &&
      RegExp(
        // No \b after "æ", which Dart does not count as a word letter.
        r'mari(æ|ae)|b\. ?m\. ?v',
        caseSensitive: false,
      ).hasMatch(day.title);
  final classOf = switch (day.rank) {
    final r
        when r.contains('I. classis') &&
            !r.contains('II') &&
            !r.contains('IV') =>
      1,
    final r when r.startsWith('II.') => 2,
    final r when r.startsWith('III.') => 3,
    _ => 4,
  };
  final penitential = const {'Adv', 'Quadp', 'Quad'}.any(day.week.startsWith);
  // Our Lady on Saturday, and her votive Mass: Mass X.
  if (day.votive == 'bvm' || day.winner.startsWith('Commune/C10')) return 'X';
  if (marian && title.contains('sabbato')) return 'X';
  if (marian) return classOf <= 2 ? 'IX' : 'X';
  if (day.paschaltide) return 'I';
  if (sunday) return penitential ? 'XVII' : (classOf == 1 ? 'II' : 'XI');
  if (title.contains('infra octavam')) return 'XIV';
  if (title.contains('vigilia') || day.ember > 0) return 'XVIII';
  return switch (classOf) {
    1 => 'II',
    2 => 'IV',
    3 => 'XII',
    _ when day.winner.startsWith('Tempora/') => penitential ? 'XVIII' : 'XVI',
    _ => 'XV',
  };
}

/// The Credo the Kyriale gives every day that has one.
const defaultCredo = 'III';

/// The scores [day] sings, from [book] in its parts' order. The Kyriale's
/// assignments are customary, not binding: a choir may sing another Mass
/// ([kyriale], `I` … `XVIII`) or Credo ([credo], `I` … `VI`).
DayChants dayChants(
  MassDay day,
  ChantBook book, {
  String? kyriale,
  String? credo,
}) {
  final sunday = day.date.weekday == DateTime.sunday;
  final scores = <String, int>{};
  // The solemn tones on Sundays and feasts, the ferial ones on ferias.
  final solemn = sunday || !day.rank.startsWith('IV.');
  int? libraryChant(String key) =>
      book.chants.where((c) => c.key == key).firstOrNull?.score;

  if (day.requiem) {
    for (final c in book.chants.where((c) => c.category == 'requiem')) {
      if (c.part != null) scores[c.part!] = c.score;
    }
    // The absolution's Libera me; In paradisum with the body present.
    if (day.postMissam case final ref?) {
      if (libraryChant('libera-me') case final id?) scores['libera'] = id;
      if (ref.file == 'Commune/Obitus') {
        if (libraryChant('in-paradisum') case final id?) {
          scores['paradisum'] = id;
        }
      }
    }
    return DayChants(null, {
      for (final p in chantParts)
        if (scores[p] != null) p: scores[p]!,
    });
  }

  final byRubrics = book.mass(kyrialeMassFor(day));
  final mass = (kyriale == null ? null : book.mass(kyriale)) ?? byRubrics;
  if (sunday) {
    scores['asperges'] =
        libraryChant(day.paschaltide ? 'vidi-aquam' : 'asperges') ?? 0;
  }
  if (mass != null) {
    if (mass.parts['kyrie'] case final id?) scores['kyrie'] = id;
    if (day.gloria) {
      // A Mass without its own Gloria (XVI–XVIII) on a day that has one:
      // the Gloria of Mass XV.
      final gloria = mass.parts['gloria'] ?? book.mass('XV')?.parts['gloria'];
      if (gloria != null) scores['gloria'] = gloria;
    }
    if (mass.parts['sanctus'] case final id?) scores['sanctus'] = id;
    if (mass.parts['agnus'] case final id?) scores['agnus'] = id;
    // The dismissal with its alleluias has one tone, Mass I's; a Mass
    // without a Benedicamus takes the day's.
    final ite = switch (day.dismissal) {
      'alleluia' =>
        mass.parts['iteAlleluia'] ??
            book.mass('I')?.parts['iteAlleluia'] ??
            mass.parts['ite'],
      'benedicamus' =>
        mass.parts['benedicamus'] ?? byRubrics?.parts['benedicamus'],
      _ => mass.parts['ite'],
    };
    if (ite != null) scores['ite'] = ite;
  }
  // The sequences of Easter and Pentecost.
  final sequence = switch (day.week) {
    final w when w.startsWith('Pasc0') => libraryChant('victimae-paschali'),
    final w when w.startsWith('Pasc7') => libraryChant('veni-sancte-spiritus'),
    _ => null,
  };
  if (sequence != null) scores['sequentia'] = sequence;
  final credoSung = book.credos[credo] != null ? credo! : defaultCredo;
  if (day.credo && book.credos[credoSung] != null) {
    scores['credo'] = book.credos[credoSung]!;
  }
  final tones = book.prefaces[day.preface];
  if (tones != null) {
    final id = tones[solemn ? 'solemnis' : 'ferialis'] ?? tones.values.first;
    scores['preface'] = id;
  }
  final pater = libraryChant(solemn ? 'pater-noster' : 'pater-noster-ferialis');
  if (pater != null) scores['pater'] = pater;
  scores.removeWhere((_, id) => id == 0 || book.scores[id] == null);
  return DayChants(mass, {
    for (final p in chantParts)
      if (scores[p] != null) p: scores[p]!,
  }, credo: day.credo ? credoSung : null);
}
