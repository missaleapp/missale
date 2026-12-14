/// The calendar of the 1962 Missal: which Mass is said on a given day.
///
/// Divinum Officium's own engine decides (see `tools/lib/calendar_import.dart`).
/// Under the 1960 rubrics a year's calendar depends only on the date of
/// Easter and on whether it is a leap year, so `calendar.json` holds the
/// Masses for each of those kinds of year; this file finds a date's kind
/// of year and reads its day.
library;

import 'line_store.dart';
import 'ordo.dart';

/// Easter Sunday in the Gregorian calendar.
DateTime easter(int year) {
  final g = year % 19, c = year ~/ 100;
  final h = (c - c ~/ 4 - (8 * c + 13) ~/ 25 + 19 * g + 15) % 30;
  final i =
      h - (h ~/ 28) * (1 - (h ~/ 28) * (29 ~/ (h + 1)) * ((21 - g) ~/ 11));
  final j = (year + year ~/ 4 + i + 2 - c + c ~/ 4) % 7;
  final l = i - j;
  final month = 3 + (l + 40) ~/ 44;
  return DateTime.utc(year, month, l + 28 - 31 * (month ~/ 4));
}

bool isLeapYear(int year) =>
    (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

/// The kind of year: Easter's date as `MMDD`, plus `L` in a leap year.
String yearKind(int year) {
  final e = easter(year);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(e.month)}${two(e.day)}${isLeapYear(year) ? 'L' : ''}';
}

/// A text of the Propers: a file of `propers.LANG.json` and its section,
/// written `Tempora/Adv1-0|Oratio` in the data.
class ProperRef {
  const ProperRef(this.file, this.section);

  factory ProperRef.parse(String s) {
    final i = s.indexOf('|');
    return ProperRef(s.substring(0, i), s.substring(i + 1));
  }

  final String file;
  final String section;

  @override
  bool operator ==(Object other) =>
      other is ProperRef && other.file == file && other.section == section;

  @override
  int get hashCode => Object.hash(file, section);

  @override
  String toString() => '$file|$section';
}

/// A commemoration: the office commemorated, and where its prayer comes
/// from (the office itself, its Common, or its Sunday). The office's name
/// fills in a Common's `N.`.
class Commemoration {
  const Commemoration(this.office, this.text);

  final String office;
  final ProperRef text;
}

enum LiturgicalColor { white, red, green, violet, rose, black }

/// The Mass of one day, as decided by the rubrics.
class MassDay implements DayRubrics {
  MassDay._(this.date, Map<String, dynamic> j)
    : winner = j['winner'] as String,
      title = j['title'] as String,
      rank = j['rank'] as String? ?? '',
      week = j['week'] as String? ?? '',
      commune = j['commune'] as String?,
      color = LiturgicalColor.values.byName(j['color'] as String),
      propers = {
        for (final MapEntry(:key, :value)
            in ((j['propers'] as Map<String, dynamic>?) ?? {}).entries)
          if ((value as String).isNotEmpty) key: ProperRef.parse(value),
      },
      commemorations = {
        for (final MapEntry(:key, :value)
            in ((j['commemorations'] as Map<String, dynamic>?) ?? {}).entries)
          key: [
            for (final c in value as List)
              Commemoration(
                c['of'] as String,
                ProperRef.parse(c['text'] as String),
              ),
          ],
      },
      gloria = j['gloria'] as bool,
      credo = j['credo'] as bool,
      requiem = j['requiem'] as bool? ?? false,
      passiontide = j['passiontide'] as bool? ?? false,
      paschaltide = j['paschaltide'] as bool? ?? false,
      hancIgitur = j['hancIgitur'] as bool? ?? false,
      preface = j['preface'] as String,
      prefaceInsert = j['prefaceInsert'] as String?,
      communicantes = j['communicantes'] as String,
      dismissal = j['dismissal'] as String,
      ember = int.tryParse('${j['lessons'] ?? ''}') ?? 0,
      agnusTer = j['agnusTer'] as bool? ?? false,
      votive = j['votive'] as String?,
      local = j['local'] as String?,
      fullText = j['fullText'] as bool? ?? false,
      insertions = {
        for (final MapEntry(:key, :value)
            in ((j['insert'] as Map<String, dynamic>?) ?? {}).entries)
          key: [for (final r in value as List) ProperRef.parse(r as String)],
      },
      prelude = switch (j['prelude']) {
        final String s => ProperRef.parse(s),
        _ => null,
      },
      postMissam = switch (j['postMissam']) {
        final String s => ProperRef.parse(s),
        _ => null,
      },
      _omit = {...((j['omit'] as List?) ?? const []).cast<String>()},
      otherMasses = [
        for (final m in [
          ...?(j['localMasses'] as List?),
          ...?(j['otherMasses'] as List?),
        ])
          MassDay._(date, {'week': j['week'], ...m as Map<String, dynamic>}),
      ];

  /// A Mass not given by the calendar (a Mass for an occasion, `occasions.dart`)
  /// from a record of the calendar's shape, as it would be said on [date].
  factory MassDay.fromRecord(DateTime date, Map<String, dynamic> record) =>
      MassDay._(date, record);

  final DateTime date;

  /// The office whose Mass is said: `Tempora/Adv1-0`, `Sancti/12-04`...
  final String winner;

  /// Its Latin title, e.g. `Dominica I Adventus`.
  final String title;

  /// Its class in Latin: `I. classis` ... `IV. classis`.
  final String rank;

  /// DO's name of the liturgical week (`Adv1`, `Pasc0`, `Pent05`...).
  final String week;

  /// The Common the Mass takes missing parts from (`Commune/C4a`).
  final String? commune;
  final LiturgicalColor color;

  /// Where each proper part comes from (`Introitus`, `Oratio`, `Lectio`,
  /// `Graduale`, `Sequentia`, `Evangelium`, `Offertorium`, `Secreta`,
  /// `Communio`, `Postcommunio`, `Super populum`).
  final Map<String, ProperRef> propers;

  /// Commemorations after the `Oratio`, `Secreta` and `Postcommunio`.
  final Map<String, List<Commemoration>> commemorations;

  @override
  final bool gloria;
  @override
  final bool credo;
  final bool requiem;

  /// No Gloria Patri at the Introit and no Psalm Judica.
  @override
  final bool passiontide;

  /// The alleluias marked `⦅…⦆` in the Propers are said.
  final bool paschaltide;

  /// The proper Hanc igitur of the Easter and Pentecost octaves.
  final bool hancIgitur;

  /// DO's preface name (`Communis`, `Adv`, `Pasch`, `Apostolis`...), and
  /// the words some feasts insert into it.
  final String preface;
  final String? prefaceInsert;

  /// DO's Communicantes name (`common`, `Nat`, `Epi`, `Pasc`, `Asc`, `Pent`).
  final String communicantes;

  /// `ite`, `alleluia` (Ite, missa est, alleluia), `benedicamus`,
  /// `requiescant`.
  final String dismissal;

  /// Ember days: the number of extra lessons before the Epistle
  /// (`LectioL1`..`LectioL5`, with their Graduals and Collects).
  final int ember;

  /// Holy Thursday: "miserere nobis" thrice at the Agnus Dei.
  final bool agnusTer;

  /// A Mass the rubrics allow in place of the day's on a day of the IV
  /// class: `bvm` (votive of Our Lady) or `requiem` (the daily Mass for the
  /// Dead); null for the day's own.
  final String? votive;

  /// A feast of a particular calendar offered beside the day's Mass: the
  /// region it is kept for (`usa`, `america`, `poland`, `bohemia`, or
  /// `local`; `local-REGION` in `labels.dart`); null for the general
  /// calendar's.
  final String? local;

  /// The other Masses of the day, if it has several (the three Masses of
  /// Christmas and of All Souls; the Chrism Mass and the evening Mass of
  /// Holy Thursday; the feasts of particular calendars, first; the votive
  /// Masses of a day of the IV class). This is the first of them.
  final List<MassDay> otherMasses;

  /// A liturgy of its own, written whole in [prelude] (Good Friday, the
  /// Easter Vigil): no Ordinary of the Mass is shown.
  final bool fullText;

  /// Texts said inside the Ordinary where it has no slot for them, before
  /// the line of the Ordinary whose Latin begins with the key: the Nuptial
  /// Mass's blessing before "Líbera nos, quǽsumus", and its "Deus Abraham"
  /// before "Pláceat tibi".
  final Map<String, List<ProperRef>> insertions;

  /// What precedes the Mass (blessing of palms, ashes, candles), or the
  /// whole liturgy on a [fullText] day; and what follows it (stripping of
  /// the altars on Holy Thursday).
  final ProperRef? prelude, postMissam;
  final Set<String> _omit;

  @override
  bool omits(String part) => _omit.contains(part);

  List<Commemoration> commemorationsOf(String section) =>
      commemorations[section] ?? const [];
}

/// Which of a day's [masses] is shown by default: on Holy Thursday the
/// evening Mass rather than the Chrism Mass.
int defaultMass(List<MassDay> masses) {
  final i = masses.indexWhere((m) => !m.title.contains('chrismatis'));
  return i < 0 ? 0 : i;
}

/// The calendar, from `calendar.jsonl`: the kinds of year in the store's
/// header, each distinct day a record, decoded when its date is asked for.
class MissalCalendar {
  MissalCalendar(LineStore store)
    : _store = store,
      _years = {
        for (final MapEntry(:key, :value)
            in (store.header['years'] as Map<String, dynamic>).entries)
          key: (value as List).cast<int>(),
      };

  final LineStore _store;
  final Map<String, List<int>> _years;

  /// The feasts of particular calendars some day offers: file → region
  /// (`Sancti/12-12n` → `america`), in date order.
  late final Map<String, String> localFeasts = {
    for (final MapEntry(:key, :value)
        in ((_store.header['local'] as Map<String, dynamic>?) ?? {}).entries)
      key: value as String,
  };

  /// Whether [year] can be shown (DO's calendar covers 1583 to 4099).
  bool covers(int year) =>
      year >= 1583 && year <= 4099 && _years.containsKey(yearKind(year));

  /// The Mass of [date] (its year, month and day; the time is ignored).
  MassDay day(DateTime date) {
    final days = _years[yearKind(date.year)];
    if (days == null || !covers(date.year)) {
      throw ArgumentError.value(date, 'date', 'year not in the calendar');
    }
    final d = DateTime.utc(date.year, date.month, date.day);
    final index = d.difference(DateTime.utc(date.year)).inDays;
    final record = _store.record(days[index]) as Map<String, dynamic>;
    return MassDay._(d, _withVotives(d, index, days, record));
  }

  /// [record] with the Masses the rubrics allow instead of the day's on a
  /// day of the IV class (1960 rubrics, nn. 387-389, 423): a votive Mass of
  /// Our Lady (the season's, as DO gives it on the nearest Saturday of Our
  /// Lady; without Gloria and Credo) and, on a feria outside Christmastide,
  /// the daily Mass for the Dead.
  Map<String, dynamic> _withVotives(
    DateTime d,
    int index,
    List<int> days,
    Map<String, dynamic> record,
  ) {
    if (record['rank'] != 'IV. classis' ||
        record['fullText'] == true ||
        ((record['otherMasses'] as List?)?.isNotEmpty ?? false)) {
      return record;
    }
    final winner = record['winner'] as String;
    final votives = <Map<String, dynamic>>[];
    if (!winner.startsWith('Commune/C10')) {
      if (_ladyMass(index, days) case final lady?) {
        votives.add(
          {
            ...lady,
            'week': record['week'],
            'title': 'Missa votiva de Beata Maria Virgine',
            'gloria': false,
            'credo': false,
            'paschaltide': record['paschaltide'] ?? false,
            'votive': 'bvm',
          }..remove('commemorations'),
        );
      }
    }
    final christmastide =
        (d.month == 12 && d.day >= 25) || (d.month == 1 && d.day <= 13);
    if (winner.startsWith('Tempora/') && !christmastide) {
      votives.add({
        'week': record['week'],
        'winner': 'Commune/C9',
        'commune': 'Commune/C9',
        'title': 'Missa quotidiana Defunctorum',
        'rank': 'IV. classis',
        'color': 'black',
        'requiem': true,
        'gloria': false,
        'credo': false,
        'preface': 'Defunctorum',
        'communicantes': 'common',
        'dismissal': 'requiescant',
        'propers': {
          for (final s in const [
            'Introitus', 'Oratio', 'Lectio', 'Graduale', 'Sequentia', //
            'Evangelium', 'Offertorium', 'Secreta', 'Communio',
            'Postcommunio',
          ])
            s: 'Commune/C9|$s',
        },
        'votive': 'requiem',
      });
    }
    return votives.isEmpty ? record : {...record, 'otherMasses': votives};
  }

  /// The Saturday Mass of Our Lady DO gives nearest to day [index] of a
  /// year ([days]): its propers follow the season (C10b after Christmas,
  /// C10c from the Purification, C10Pasc in Paschaltide, C10 after
  /// Pentecost).
  Map<String, dynamic>? _ladyMass(int index, List<int> days) {
    for (var k = 0; k <= 45; k++) {
      for (final i in [index - k, index + k]) {
        if (i < 0 || i >= days.length) continue;
        final r = _store.record(days[i]) as Map<String, dynamic>;
        if ((r['winner'] as String).startsWith('Commune/C10')) return r;
      }
    }
    return null;
  }
}
