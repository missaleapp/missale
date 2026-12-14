/// Masses for occasions: Masses the Missal gives for no date of its own (a
/// Requiem, the votive Masses, the Chrism Mass, the Commons of the Saints),
/// each as it would be said on a given day: the season decides the Tract or
/// the Paschaltide Gradual, the Preface and the Paschaltide alleluias.
///
/// Only the Masses whose texts the Propers have: Divinum Officium's, and
/// this missal's own from the Missal of 1962 (the weekly votive Masses, the
/// Nuptial Mass, the Requiems of burial and anniversary). The Masses for
/// various needs are not there yet.
library;

import 'calendar.dart';
import 'labels.dart';
import 'mass.dart';

/// A group of Masses for occasions; [key] names it in `labels.dart`
/// (`occasions-KEY`).
class OccasionGroup {
  const OccasionGroup(this.key, this.masses);

  final String key;
  final List<OccasionMass> masses;
}

/// One Mass for an occasion: the Mass, and what tells it apart from the
/// others of its kind (a Common's Introit: "Statuit").
class OccasionMass {
  const OccasionMass(this.mass, {this.incipit, this.note, this.date});

  final MassDay mass;

  /// The date it is said on, for a feast of a particular calendar (as it is
  /// next said: commemorations and season are that day's).
  final DateTime? date;

  /// The Introit's first words, for Commons with more than one Mass.
  final String? incipit;

  /// The `labels.dart` key of what it is said for, where its title does not
  /// say (the Holy Spirit's, for Confirmation).
  final String? note;
}

/// The Proper parts of a Mass, in order.
const _parts = [
  'Introitus', 'Oratio', 'Lectio', 'Graduale', 'Sequentia', //
  'Evangelium', 'Offertorium', 'Secreta', 'Communio', 'Postcommunio',
];

/// The Commons of the Saints shown, in the Missal's order, with the key of
/// their title in `labels.dart` (`votive-common-KEY`); a second Mass of a
/// Common (`-1`) shares its title and is told apart by its Introit.
const _commons = <String, String>{
  'Commune/C1v': 'vigil-apostle',
  'Commune/C2': 'martyr-bishop',
  'Commune/C2-1': 'martyr-bishop',
  'Commune/C2a': 'martyr',
  'Commune/C2a-1': 'martyr',
  'Commune/C2b': 'pope-martyr',
  'Commune/C2b-1': 'pope-martyr',
  'Commune/C3': 'martyrs-bishops',
  'Commune/C3a': 'martyrs',
  'Commune/C3a-1': 'martyrs',
  'Commune/C3b': 'popes-martyrs',
  'Commune/C4': 'confessor-bishop',
  'Commune/C4-1': 'confessor-bishop',
  'Commune/C4a': 'doctor-bishop',
  'Commune/C4b': 'pope-confessor',
  'Commune/C4b-1': 'pope-confessor',
  'Commune/C4b-2': 'doctor-pope',
  'Commune/C4b-3': 'popes-confessors',
  'Commune/C4c': 'confessors-bishops',
  'Commune/C5': 'confessor',
  'Commune/C5-1': 'confessor',
  'Commune/C5a': 'doctor',
  'Commune/C5b': 'abbot',
  'Commune/C5c': 'confessors',
  'Commune/C5c-1': 'confessors',
  'Commune/C6': 'virgin-martyr',
  'Commune/C6-1': 'virgin-martyr',
  'Commune/C6a': 'virgin',
  'Commune/C6a-1': 'virgin',
  'Commune/C6b': 'virgins-martyrs',
  'Commune/C7': 'martyr-woman',
  'Commune/C7a': 'holy-woman',
  'Commune/C7b': 'martyrs-women',
  'Commune/C11': 'bvm-feasts',
};

/// The votive Masses the Missal assigns to the days of the week (its "Missae
/// votivae de mysteriis Domini aut de Angelis vel Sanctis"), Monday to
/// Friday, with the key of their title and their colour; Our Lady's are
/// Saturday's. This missal's own files, from the Missal of 1962.
const weeklyVotives = <(String, String, String)>[
  ('Commune/Trinitas', 'trinity', 'white'),
  ('Commune/Angeli', 'angels', 'white'),
  ('Commune/Joseph', 'joseph', 'white'),
  ('Commune/PetrusPaulus', 'peter-paul', 'red'),
  ('Commune/Apostoli', 'apostles', 'red'),
  ('Commune/SpiritusSanctus', 'holy-spirit', 'red'),
  ('Commune/Eucharistia', 'eucharist', 'white'),
  ('Commune/Sacerdos', 'high-priest', 'white'),
  ('Commune/Crux', 'cross', 'red'),
  ('Commune/Passio', 'passion', 'red'),
  ('Commune/CorJesu', 'sacred-heart', 'white'),
];

/// The other votive Masses of the mysteries of the Lord and of Our Lady the
/// rubrics allow (nn. 308-309): their feasts' Masses, each in this missal's
/// own file taking the feast's sections, with the Tract after Septuagesima,
/// the Paschaltide alleluias and the Offertory or Communion without its
/// alleluia that the Missal prints for votive use.
const feastVotives = <(String, String, String)>[
  ('Commune/NomenJesu', 'holy-name', 'white'),
  ('Commune/PretiosissimusSanguis', 'precious-blood', 'red'),
  ('Commune/ChristusRex', 'christ-king', 'white'),
  ('Commune/SanctaFamilia', 'holy-family', 'white'),
  ('Commune/ConceptioImmaculata', 'immaculate', 'white'),
];

/// The votive Masses for various needs ("Missae votivae ad diversa"), in the
/// Missal's order, with the key of their title and their colour. This
/// missal's own files, from the Missal of 1962.
const needsVotives = <(String, String, String)>[
  ('Commune/EligendoPapa', 'election', 'red'),
  ('Commune/AnniversariumEpiscopi', 'bishop-anniversary', 'white'),
  ('Commune/ProfessioReligiosorum', 'profession-men', 'white'),
  ('Commune/ProfessioReligiosarum', 'profession-women', 'white'),
  ('Commune/VocationesPetendas', 'vocations-ask', 'white'),
  ('Commune/VocationesServandae', 'vocations-keep', 'white'),
  ('Commune/VocationesReligiosae', 'vocations-religious', 'white'),
  ('Commune/DefensioEcclesiae', 'church-defence', 'violet'),
  ('Commune/UnitasEcclesiae', 'church-unity', 'violet'),
  ('Commune/Bellum', 'war', 'violet'),
  ('Commune/Pax', 'peace', 'violet'),
  ('Commune/Mortalitas', 'plague', 'violet'),
  ('Commune/RemissioPeccatorum', 'remission', 'violet'),
  ('Commune/Peregrini', 'travellers', 'violet'),
  ('Commune/Infirmi', 'sick', 'violet'),
  ('Commune/BeneMoriendi', 'good-death', 'violet'),
  ('Commune/Necessitas', 'necessity', 'violet'),
];

/// A Mass's other sets of prayers (Collect, Secret, Postcommunion `…1`,
/// `…2`…), each offered as a Mass of its own, with the key of its title: the
/// Holy Spirit's "to ask for the grace of the Holy Spirit", the Apostles' Mass
/// said for one Apostle, the sick's for one sick person and for the dying.
/// The votive Masses of the II class among these (nn. 342, 362-365, 370-372):
/// a bishop's anniversary, religious profession; the others are of the IV.
const _secondClass = {
  'Commune/AnniversariumEpiscopi',
  'Commune/ProfessioReligiosorum',
  'Commune/ProfessioReligiosarum',
};

const _otherPrayers = <String, List<String>>{
  'Commune/SpiritusSanctus': ['holy-spirit-grace'],
  'Commune/Apostoli': ['apostle'],
  'Commune/Infirmi': ['sick-one', 'sick-dying', 'sick-dying-plures'],
};

/// Our Lady's votive Masses, one for each part of the year (the Missal's
/// "Missae de Sancta Maria"), with the key of their title.
const _ladyMasses = <String, String>{
  'Commune/C10a': 'bvm-adv',
  'Commune/C10b': 'bvm-nat',
  'Commune/C10c': 'bvm-purif',
  'Commune/C10Pasc': 'bvm-pasc',
  'Commune/C10': 'bvm-pent',
};

/// The Masses for occasions as they would be said on [date], grouped: for
/// the dead, votive Masses, Holy Week's Chrism Mass, the Commons.
List<OccasionGroup> occasionMasses(
  MissalCalendar calendar,
  PropersBook latin,
  DateTime date,
) {
  final d = DateTime.utc(date.year, date.month, date.day);
  final day = calendar.day(d);
  final e = easter(d.year);
  int fromEaster(DateTime x) => x.difference(e).inDays;
  final n = fromEaster(d);
  // Septuagesima to Holy Saturday: the Tract; Easter to the Saturday after
  // Pentecost: the Paschaltide Gradual and alleluias.
  final tract = n >= -63 && n < 0;
  final paschal = n >= 0 && n <= 55;
  // A Mass without a Preface of its own takes the season's (as the
  // calendar's feasts do), else the common one.
  final seasonPreface = switch (n) {
    _ when day.week.startsWith('Adv') => 'Adv',
    _ when (d.month == 12 && d.day >= 25) || (d.month == 1 && d.day <= 5) =>
      'Nat',
    _ when d.month == 1 && d.day <= 13 => 'Epi',
    >= -46 && < -14 => 'Quad',
    >= -14 && < 0 => 'Quad5',
    >= 0 && < 39 => 'Pasch',
    >= 39 && < 49 => 'Asc',
    >= 49 && <= 55 => 'Spiritu',
    _ => 'Communis',
  };

  /// The record of [file]'s Mass, its parts taken from [from] (the file by
  /// default) with the season's Gradual; [overrides] last.
  Map<String, dynamic> record(
    String file,
    String key, {
    String? from,
    String rank = 'IV. classis',
    String color = 'white',
    Map<String, dynamic> overrides = const {},
    Map<String, String> sections = const {},
  }) {
    from ??= file;
    final rules = latin.rules(from);
    String? rule(String name) {
      for (final r in rules) {
        if (r.startsWith('$name=')) return r.substring(name.length + 1);
      }
      return null;
    }

    final preface = rule('Prefatio')?.split('=');
    // The season's form of a part: in Paschaltide `PartP` (the Paschaltide
    // Gradual, a votive Mass's Paschaltide Introit or Collect); after
    // Septuagesima the Tract, and `PartS` (the Holy Spirit's Offertory
    // without its alleluia).
    String section(String part) {
      if (sections[part] case final s?) return s;
      if (paschal && latin.has(from!, '${part}P')) return '${part}P';
      if (tract) {
        if (part == 'Graduale' && latin.has(from!, 'Tractus')) return 'Tractus';
        if (latin.has(from!, '${part}S')) return '${part}S';
      }
      return part;
    }

    return {
      'week': day.week,
      'winner': file,
      'commune': from,
      'title': massLabel('votive-$key', 'la'),
      'rank': rank,
      'color': color,
      'gloria': !rules.contains('no Gloria'),
      'credo': rules.contains('Credo'),
      'preface': preface?.first ?? seasonPreface,
      if (preface != null && preface.length > 1 && preface[1].isNotEmpty)
        'prefaceInsert': preface[1],
      'communicantes': day.communicantes,
      'hancIgitur': day.hancIgitur,
      'dismissal': 'ite',
      'paschaltide': paschal,
      'passiontide': day.passiontide,
      'propers': {
        for (final p in _parts)
          if (latin.has(from, section(p))) p: '$from|${section(p)}',
      },
      'votive': key,
      ...overrides,
    };
  }

  OccasionMass mass(Map<String, dynamic> r, {String? incipit}) =>
      OccasionMass(MassDay.fromRecord(d, r), incipit: incipit);

  // For the dead: the daily Requiem with each of its three sets of prayers,
  // and All Souls' three Masses as the calendar gives them this year.
  const requiem = {
    'requiem': true,
    'gloria': false,
    'credo': false,
    'preface': 'Defunctorum',
    'dismissal': 'requiescant',
    'passiontide': false,
  };

  /// A Requiem of the daily Mass's chants with [own] parts (part →
  /// `file|section`): the Mass of the day of burial, of the anniversary;
  /// followed by the absolution in [absolution]'s `Post Missam` (with the
  /// body present after the burial Mass, without it after the others).
  OccasionMass requiemWith(
    String file,
    String key,
    Map<String, String> own, {
    String? absolution,
  }) {
    final r = record('Commune/C9', key, color: 'black', overrides: requiem)
      ..remove('prefaceInsert')
      ..['winner'] = file;
    if (absolution != null && latin.has(absolution, 'Post Missam')) {
      r['postMissam'] = '$absolution|Post Missam';
      // "Finita Missa exsequiali, ultimo Evangelio omisso".
      r['omit'] = [...?(r['omit'] as List?), 'LastGospel'];
    }
    (r['propers'] as Map<String, dynamic>).addAll(own);
    return mass(r);
  }

  Map<String, String> parts(String file, String n, {String? readings}) => {
    'Oratio': '$file|Oratio$n',
    'Lectio': '${readings ?? file}|Lectio',
    'Evangelium': '${readings ?? file}|Evangelium',
    'Secreta': '$file|Secreta$n',
    'Postcommunio': '$file|Postcommunio$n',
  };

  final dead = [
    if (latin.has('Commune/Obitus', 'Oratio')) ...[
      requiemWith(
        'Commune/Obitus',
        'requiem-obitus',
        parts('Commune/Obitus', ''),
        absolution: 'Commune/Obitus',
      ),
      requiemWith(
        'Commune/Obitus',
        'requiem-tertio',
        parts('Commune/Obitus', '1'),
        absolution: 'Commune/Anniversarium',
      ),
    ],
    // The anniversary's readings are All Souls' second Mass's.
    if (latin.has('Commune/Anniversarium', 'Oratio')) ...[
      requiemWith(
        'Commune/Anniversarium',
        'requiem-anniv',
        parts('Commune/Anniversarium', '', readings: 'Sancti/11-02m2'),
        absolution: 'Commune/Anniversarium',
      ),
      requiemWith(
        'Commune/Anniversarium',
        'requiem-anniv-plures',
        parts('Commune/Anniversarium', '1', readings: 'Sancti/11-02m2'),
        absolution: 'Commune/Anniversarium',
      ),
    ],
    for (final (key, n) in const [
      ('requiem', ''),
      ('requiem-priests', '1'),
      ('requiem-brethren', '2'),
    ])
      mass(
        record(
          'Commune/C9',
          key,
          color: 'black',
          overrides: requiem,
          sections: {
            'Oratio': 'Oratio$n',
            'Secreta': 'Secreta$n',
            'Postcommunio': 'Postcommunio$n',
          },
        )..remove('prefaceInsert'),
      ),
    // All Souls is on 2 November, or the 3rd when the 2nd is a Sunday.
    for (final m in () {
      final souls = calendar.day(DateTime.utc(d.year, 11, 2));
      final day = souls.winner.startsWith('Sancti/11-02')
          ? souls
          : calendar.day(DateTime.utc(d.year, 11, 3));
      return [day, ...day.otherMasses];
    }())
      OccasionMass(m),
  ];

  /// The Masses of [list], each followed by its other sets of prayers.
  List<OccasionMass> withOtherPrayers(List<(String, String, String)> list) => [
    for (final (file, key, color) in list)
      if (latin.has(file, 'Introitus')) ...[
        mass(
          record(
            file,
            key,
            color: color,
            rank: _secondClass.contains(file) ? 'II. classis' : 'IV. classis',
          ),
        ),
        for (final (i, other) in (_otherPrayers[file] ?? const []).indexed)
          mass(
            record(
              file,
              other,
              color: color,
              sections: {
                for (final p in ['Oratio', 'Secreta', 'Postcommunio'])
                  p: '$p${i + 1}',
              },
            ),
          ),
      ],
  ];

  final votive = [
    ...withOtherPrayers(weeklyVotives),
    ...withOtherPrayers(feastVotives),
    for (final MapEntry(key: file, value: key) in _ladyMasses.entries)
      if (latin.has(file, 'Introitus'))
        mass(
          record(
            file,
            key,
            overrides: {
              'gloria': false,
              'credo': false,
              'preface': 'Maria',
              'prefaceInsert': 'veneratione',
            },
          ),
        ),
    mass(
      record(
        'Commune/Coronatio',
        'pope',
        rank: 'II. classis',
        overrides: {'preface': 'Apostolis'},
      ),
    ),
    mass(
      record(
        'Commune/Propaganda',
        'propagation',
        rank: 'II. classis',
        color: 'violet',
        overrides: {'gloria': false, 'credo': false},
      ),
    ),
    mass(record('Commune/C8', 'dedication', rank: 'I. classis')),
  ];

  // Holy Thursday's Chrism Mass, as the calendar gives it this year.
  final thursday = calendar.day(e.subtract(const Duration(days: 3)));
  final chrism = [
    for (final m in [thursday, ...thursday.otherMasses])
      if (m.winner.contains('Quad6-4rm1')) OccasionMass(m),
  ];

  final commons = <OccasionMass>[];
  for (final MapEntry(key: file, value: key) in _commons.entries) {
    // In Paschaltide a Common's Paschaltide Mass, where it has one.
    final from = paschal && latin.has('${file}p', 'Introitus')
        ? '${file}p'
        : file;
    if (!latin.has(from, 'Introitus')) continue;
    final martyrs = RegExp(r'C2|C3|C6$|C6-1|C6b|C7$|C7b').hasMatch(file);
    commons.add(
      mass(
        record(
          file,
          'common-$key',
          from: from,
          rank: file == 'Commune/C1v' ? 'IV. classis' : 'III. classis',
          color: file == 'Commune/C1v'
              ? 'violet'
              : martyrs
              ? 'red'
              : 'white',
        ),
        incipit: _incipit(latin, from),
      ),
    );
  }

  // The Nuptial Mass, its blessing said inside the Ordinary; among the
  // Masses for various needs, where the Missal has it (after the bishop's
  // anniversary, before the professions).
  final nuptial = latin.has('Commune/Sponsis', 'Introitus')
      ? mass(
          record(
            'Commune/Sponsis',
            'sponsis',
            rank: 'II. classis',
            overrides: {
              'insert': {
                'Líbera nos, quǽsumus': [
                  'Commune/Sponsis|BenedictioNuptialis',
                  'Commune/Sponsis|BenedictioNuptialis1',
                ],
                'Pláceat tibi': ['Commune/Sponsis|BenedictioNuptialis2'],
              },
            },
          ),
        )
      : null;
  final needs = withOtherPrayers(needsVotives);
  if (nuptial != null) {
    final i = needs.indexWhere((o) => o.mass.votive == 'bishop-anniversary');
    needs.insert(i + 1, nuptial);
  }

  // The Masses most often asked for, first, as well as in their places:
  // the Nuptial Mass, the Requiem of burial, the Holy Spirit's (said when
  // Confirmation is given at Mass: the Missal has no Mass of its own for it).
  final all = [...dead, ...votive, ...needs];
  final frequent = [
    for (final (key, note) in const [
      ('sponsis', null),
      ('requiem-obitus', null),
      ('holy-spirit', 'occasions-confirmation'),
    ])
      if (all.where((o) => o.mass.votive == key).firstOrNull case final o?)
        OccasionMass(o.mass, incipit: o.incipit, note: note),
  ];

  // The feasts of particular calendars, each as it is next said (a date on
  // which the rubrics let it be said, within twelve years), in date order.
  final local = <OccasionMass>[];
  for (final file in calendar.localFeasts.keys) {
    for (var y = d.year; y < d.year + 12 && calendar.covers(y); y++) {
      final date = _localDate(file, y);
      if (date == null || date.isBefore(d)) continue;
      final found = calendar
          .day(date)
          .otherMasses
          .where((m) => m.winner == file)
          .firstOrNull;
      if (found == null) continue;
      local.add(OccasionMass(found, note: 'local-${found.local}', date: date));
      break;
    }
  }
  local.sort((a, b) => a.date!.compareTo(b.date!));

  return [
    if (frequent.isNotEmpty) OccasionGroup('frequent', frequent),
    OccasionGroup('dead', dead),
    OccasionGroup('votive', votive),
    if (needs.isNotEmpty) OccasionGroup('needs', needs),
    if (chrism.isNotEmpty) OccasionGroup('rites', chrism),
    OccasionGroup('commons', commons),
    if (local.isNotEmpty) OccasionGroup('local', local),
  ];
}

/// The date in [year] of a feast of a particular calendar: its file's
/// `MM-DD`, or for one of the Temporal after Pentecost (`Tempora/Pent03-4br`,
/// the Thursday of the third week) its day counted from Easter.
DateTime? _localDate(String file, int year) {
  if (RegExp(r'^Sancti/(\d\d)-(\d\d)').firstMatch(file) case final m?) {
    return DateTime.utc(year, int.parse(m[1]!), int.parse(m[2]!));
  }
  if (RegExp(r'^Tempora/Pent(\d\d)-(\d)').firstMatch(file) case final m?) {
    return easter(year).add(
      Duration(days: 49 + 7 * int.parse(m[1]!) + int.parse(m[2]!)),
    );
  }
  return null;
}

/// The first words of [file]'s Introit ("Statuit ei Dóminus"), without its
/// verse marks.
String? _incipit(PropersBook latin, String file) {
  final block = latin.block(ProperRef(file, 'Introitus'));
  if (block == null) return null;
  for (final l in block.lines) {
    if (!l.kind.isSpoken) continue;
    final words = l.text
        .replaceAll(RegExp(r'^\s*[vVrR℣℟]\.\s*'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(3)
        .join(' ');
    return words.replaceAll(RegExp(r'[,:;.]+$'), '');
  }
  return null;
}
