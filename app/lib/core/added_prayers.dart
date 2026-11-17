/// Prayers the priest adds to the day's Mass, chosen for one Mass at a time
/// (1960 rubrics, nn. 433-465):
///
/// - [joinedPrayers], said under one conclusion with the Mass's own Collect,
///   Secret and Postcommunion (nn. 444-453): the ritual prayers of a
///   consecration or blessing (n. 447: these exclude every other prayer but
///   the privileged commemorations, n. 448), the prayer for the Pope or the
///   bishop on their anniversaries (n. 449), for the propagation of the
///   Faith (n. 453), of thanksgiving (as the Missal adds it on a wedding
///   anniversary);
/// - [votivePrayers], one prayer at choice under its own conclusion, last
///   among the commemorations, at a low Mass of a day of the IV class
///   (nn. 461-463): from the Masses said as votive Masses, or for the dead.
library;

import 'calendar.dart';
import 'mass.dart';
import 'occasions.dart';

/// A set of prayers (Collect, Secret, Postcommunion) added to a Mass: the
/// file's sections, with a [variant] suffix (`Oratio1`...), titled by
/// `labels.dart`'s [label].
class AddedPrayer {
  const AddedPrayer(
    this.label,
    this.file, {
    this.variant = '',
    this.ritual = false,
  });

  /// The key of its title in `labels.dart`.
  final String label;
  final String file;
  final String variant;

  /// A ritual prayer (n. 447): only privileged commemorations beside it.
  final bool ritual;

  ProperRef ref(String section) => ProperRef(file, '$section$variant');

  @override
  bool operator ==(Object other) =>
      other is AddedPrayer && other.file == file && other.variant == variant;

  @override
  int get hashCode => Object.hash(file, variant);
}

/// The prayers said under one conclusion with the Mass's own, in the
/// Missal's order.
const joinedPrayers = [
  AddedPrayer('added-pope', 'Commune/Coronatio'),
  AddedPrayer('added-bishop', 'Commune/AnniversariumEpiscopi'),
  AddedPrayer(
    'added-bishop-consecration',
    'Commune/ConsecratioEpiscopi',
    ritual: true,
  ),
  AddedPrayer('added-ordinations', 'Commune/CollatioOrdinum', ritual: true),
  AddedPrayer('added-abbot', 'Commune/BenedictioAbbatis', ritual: true),
  AddedPrayer('added-abbess', 'Commune/BenedictioAbbatissae', ritual: true),
  AddedPrayer('added-virgin', 'Commune/ConsecratioVirginum', ritual: true),
  AddedPrayer(
    'added-virgins',
    'Commune/ConsecratioVirginum',
    variant: '1',
    ritual: true,
  ),
  AddedPrayer('added-cemetery', 'Commune/BenedictioCoemeterii', ritual: true),
  AddedPrayer(
    'added-reconciliation',
    'Commune/ReconciliatioEcclesiae',
    ritual: true,
  ),
  AddedPrayer('added-propagation', 'Commune/Propaganda'),
  AddedPrayer('added-thanksgiving', 'Commune/GratiarumActio'),
  // A priest's own ordination anniversary (n. 451): the Oratio diversa
  // "pro seipso sacerdote".
  AddedPrayer('diversae-8', 'Commune/OrationesDiversae', variant: '8'),
];

/// The prayers of the votive Masses, any one of which may be added as the
/// votive prayer (n. 462), titled as their Masses (`votive-KEY`).
final votivePrayers = [
  for (final (file, key, _) in [
    ...weeklyVotives,
    ...feastVotives,
    ...needsVotives,
  ])
    // The II class Masses of an occasion (a bishop's anniversary,
    // profession) are not prayers for any day.
    if (!const {
      'Commune/AnniversariumEpiscopi',
      'Commune/ProfessioReligiosorum',
      'Commune/ProfessioReligiosarum',
      'Commune/EligendoPapa',
    }.contains(file))
      AddedPrayer('votive-$key', file),
  ...diversaePrayers,
  ...deadPrayers,
];

/// The Orationes diversae for the living (Missal pp. [103]-[115]), in its
/// order: 2a is the second when the Mass is of Our Lady, 32a the prayer for
/// one captive.
final diversaePrayers = [
  for (final n in [
    '1',
    '2',
    '2a',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    '11',
    '12',
    '13',
    '14',
    '15',
    '16',
    '17',
    '18',
    '19',
    '20',
    '21',
    '22',
    '23',
    '24',
    '25',
    '26',
    '27',
    '28',
    '29',
    '30',
    '31',
    '32',
    '32a',
    '33',
    '34',
    '35',
  ])
    AddedPrayer('diversae-$n', 'Commune/OrationesDiversae', variant: n),
];

/// The prayers of the Masses for the dead, which may also be the votive
/// prayer (n. 462), titled as their Masses: the daily Mass's three sets,
/// the day of burial, the third, seventh and thirtieth day, the anniversary;
/// then the Orationes diversae for the dead (Missal pp. [122]-[128]; `p` for
/// several), without the two the daily Mass already gives (2 and 13).
final deadPrayers = [
  AddedPrayer('votive-requiem', 'Commune/C9'),
  AddedPrayer('votive-requiem-priests', 'Commune/C9', variant: '1'),
  AddedPrayer('votive-requiem-brethren', 'Commune/C9', variant: '2'),
  AddedPrayer('votive-requiem-obitus', 'Commune/Obitus'),
  AddedPrayer('votive-requiem-tertio', 'Commune/Obitus', variant: '1'),
  AddedPrayer('votive-requiem-anniv', 'Commune/Anniversarium'),
  AddedPrayer(
    'votive-requiem-anniv-plures',
    'Commune/Anniversarium',
    variant: '1',
  ),
  for (final n in [
    '1',
    '3',
    '4',
    '4p',
    '5',
    '5p',
    '6',
    '6p',
    '7',
    '7p',
    '8',
    '8p',
    '9',
    '9p',
    '10',
    '11',
    '12',
    '14',
    '15',
    '16',
  ])
    AddedPrayer('defunctorum-$n', 'Commune/OrationesDefunctorum', variant: n),
];

/// Whether [a] may be added to [day]'s Mass, by the Missal's notes on each
/// prayer, beside [joined] (the prayer under one conclusion already chosen):
///
/// - no prayer is said twice: not one whose text is among the day's own
///   prayers or its commemorations (so the Oratio diversa for the Church's
///   freedom not on Pentecost XXIII and the weekdays that take its Mass,
///   whose Postcommunion it is; "pro quacumque necessitate" not on
///   Pentecost XXII), nor the same as [joined] (the Pope's twice);
/// - the second prayer for the Saints' intercession in its form without
///   Our Lady when the Mass or a commemoration is of her, and only then;
/// - the prayer for the Bishop not with the Pope's;
/// - a priest's ordination anniversary not on the days the Missal names
///   (Christmas, the Epiphany, the Triduum, Easter, the Ascension,
///   Pentecost, the Trinity, Corpus Christi, the Sacred Heart, Christ the
///   King, All Souls): it is then moved to the next free day.
bool addedPrayerAllowed(
  AddedPrayer a,
  MassDay day,
  PropersBook latin, {
  AddedPrayer? joined,
}) {
  // A prayer by its petition (after the first colon): the same prayer can
  // open with another address ("Quǽsumus, Dómine Deus noster" and
  // "Quǽsumus, omnípotens Deus", Pentecost XXIII's Postcommunion).
  String? text(ProperRef r) {
    final t = latin.block(r)?.lines.firstOrNull?.text;
    if (t == null) return null;
    final colon = t.indexOf(':');
    return (colon < 0 ? t : t.substring(colon)).replaceAll(RegExp(r'\W'), '');
  }

  const parts = ['Oratio', 'Secreta', 'Postcommunio'];
  final days = {
    for (final p in parts) ...[
      if (day.propers[p] case final r?) text(r),
      for (final c in day.commemorationsOf(p)) text(c.text),
    ],
    if (joined != null && joined != a)
      for (final p in parts) text(joined.ref(p)),
  }..remove(null);
  if (parts.any((p) => days.contains(text(a.ref(p))))) return false;

  if (a.label == 'diversae-2' || a.label == 'diversae-2a') {
    final ofOurLady =
        <String>[
          day.title,
          for (final c in day.commemorationsOf('Oratio'))
            latin.title(c.office) ?? '',
        ].any(
          (t) =>
              RegExp(r'Mari[aæ]|B\. ?M\. ?V', caseSensitive: false).hasMatch(t),
        ) ||
        day.winner.startsWith('Commune/C10');
    return (a.label == 'diversae-2a') == ofOurLady;
  }
  if (a.label == 'diversae-7' && joined?.label == 'added-pope') return false;
  if (a.label == 'diversae-8') return !_priestFeasts.hasMatch(day.winner);
  return true;
}

/// The days a priest's ordination anniversary prayer is not said (n. 451).
final _priestFeasts = RegExp(
  r'^(Sancti/(12-25|01-06|10-DU|11-02)|'
  r'Tempora/(Quad6-[456]|Pasc0-0|Pasc5-4|Pasc7-0|Pent01-0|Pent01-4|Pent02-5))',
);

/// Whether [day]'s Mass may have a prayer under one conclusion: not a Mass
/// of the dead (n. 449).
bool allowsJoinedPrayer(MassDay day) => !day.requiem;

/// Whether [day]'s Mass may have a votive prayer: a low Mass, not of the
/// dead, on a day or a votive Mass of the IV class (nn. 434 d, 461).
bool allowsVotivePrayer(MassDay day) =>
    !day.requiem && day.rank.startsWith('IV');
