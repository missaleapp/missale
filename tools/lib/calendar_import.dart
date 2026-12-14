/// The calendar of the 1962 Missal, taken from Divinum Officium's own engine.
///
/// Under the 1960 rubrics a year's calendar depends only on the date of
/// Easter and on whether the year is a leap year (Easter fixes the weekday
/// of every date, and DO's transfer tables are keyed by exactly that). So
/// there are 70 kinds of year. `tools/do/golden.pl` runs DO for one year of
/// each kind; this module checks that a second year of the same kind gives
/// the same Masses, and writes the result for the app: every distinct day
/// once, and per kind of year the list of its days.
library;

import 'dart:convert';

import 'local_feasts.dart';

/// Easter Sunday (Gregorian), as in DO's `geteaster` (Date::Easter).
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

bool isLeap(int year) => (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

/// The kind of year: Easter's date as `MMDD`, plus `L` in a leap year.
String yearKind(int year) {
  final e = easter(year);
  final mmdd =
      '${e.month.toString().padLeft(2, '0')}${e.day.toString().padLeft(2, '0')}';
  return isLeap(year) ? '${mmdd}L' : mmdd;
}

/// Years of each kind between [from] and [to], nearest to [near] first.
Map<String, List<int>> yearsByKind({
  int from = 1583,
  int to = 4099,
  int near = 2025,
}) {
  final kinds = <String, List<int>>{};
  for (var y = from; y <= to; y++) {
    (kinds[yearKind(y)] ??= []).add(y);
  }
  for (final ys in kinds.values) {
    ys.sort((a, b) => (a - near).abs().compareTo((b - near).abs()));
  }
  return kinds;
}

/// Fields of a day that the app does not need, or that depend on the year.
const _dropped = {'date', 'rule'};

/// Parts of the Ordinary a day's rule leaves out (DO's `Check...` functions
/// in `missa/propers.pl`), by the app's name for them.
const omissionRules = {
  'LastGospel': 'no Ultima Evangelium',
  'QuiDixisti': 'no Qui Dixisti',
  'Pax': 'no Pax',
  'Blessing': 'no Benedictio',
};

/// Mass titles DO writes wrong (its `[Rank]`), as the Missal has them.
const _titleFixes = {
  'In Nativitatis Domini in aurora': 'In Nativitate Domini in aurora',
};

/// Commemorations DO takes from another Common than the Missal's, by the
/// office commemorated: its Common → the Missal's. St Mark, Pope, on the
/// Rosary: DO's rank says "vide C4" (Confessor Bishops), the Missal has the
/// Common of Supreme Pontiffs ("Gregem tuum").
const _commemorationFixes = {'Sancti/10-07t': ('Commune/C4|', 'Commune/C4b|')};

Map<String, Object?> _fixCommemorations(Map<String, Object?> c) => {
  for (final MapEntry(:key, :value) in c.entries)
    key: [
      for (final x in value as List)
        if (_commemorationFixes[(x as Map)['of']] case (
          final from,
          final to,
        ) when (x['text'] as String).startsWith(from))
          {...x, 'text': (x['text'] as String).replaceFirst(from, to)}
        else
          x,
    ],
};

/// A day as stored for the app: DO's record without its date and rule,
/// plus its colour and the parts of the Ordinary its rule leaves out.
///
/// Days with several Masses (Christmas, All Souls, Holy Thursday) list the
/// others, in DO's order, under `otherMasses`.
Map<String, Object?> dayEntry(Map<String, Object?> record) {
  final rule = ((record['rule'] as List?) ?? const []).join('\n').toLowerCase();
  final omit = [
    for (final MapEntry(:key, :value) in omissionRules.entries)
      if (rule.contains(value.toLowerCase())) key,
  ];
  // DO's "Full text" days (Good Friday, the Easter Vigil) are a liturgy of
  // their own, written whole in [Prelude]: no Ordinary, and none of the
  // Sunday's propers DO's lookup would otherwise fall back on. "Prelude"
  // comes before the Mass (blessing of palms, ashes, candles), "Post
  // Missam" after it (stripping of the altars).
  final winner = record['winner'] as String;
  final fullText = rule.contains('full text');
  // The feasts of particular calendars DO would say this day, but not one
  // over a feast of the general calendar of a higher class (DO, given the
  // local feast as the day's, only commemorates the general one).
  final locals = [
    for (final m in (record['localMasses'] as List?) ?? const [])
      if (_classOf((m as Map)['rank']) <= _classOf(record['rank']))
        {
          ...dayEntry({'week': record['week'], ...m.cast<String, Object?>()}),
          'local': localFeasts[m['winner']] ?? 'local',
        },
  ];
  return {
    if (fullText) 'fullText': true,
    if (fullText || RegExp(r'^\s*prelude\s*$', multiLine: true).hasMatch(rule))
      'prelude': '$winner|Prelude',
    if (rule.contains('post missam')) 'postMissam': '$winner|Post Missam',
    for (final MapEntry(:key, :value) in record.entries)
      if (!_dropped.contains(key) &&
          key != 'localMasses' &&
          !(fullText && (key == 'propers' || key == 'commemorations')))
        key: key == 'title'
            ? _titleFixes[value] ?? value
            : key == 'commemorations'
            ? _fixCommemorations((value as Map).cast<String, Object?>())
            : key == 'otherMasses'
            ? [
                for (final m in value as List)
                  dayEntry({
                    'week': record['week'],
                    ...(m as Map).cast<String, Object?>(),
                  }),
              ]
            : value,
    'color': liturgicalColor(record),
    if (omit.isNotEmpty) 'omit': omit,
    // Holy Thursday: "miserere nobis" thrice at the Agnus Dei.
    if (rule.contains('ter miserere')) 'agnusTer': true,
    if (locals.isNotEmpty) 'localMasses': locals,
  };
}

/// I to IV for a class as DO names it (`II. classis`); 5 for anything else.
int _classOf(Object? rank) =>
    switch (RegExp(r'^(I{1,3}|IV)\. classis').firstMatch('$rank')?[1]) {
      'I' => 1,
      'II' => 2,
      'III' => 3,
      'IV' => 4,
      _ => 5,
    };

class CalendarData {
  CalendarData(this.days, this.years);

  /// Every distinct day.
  final List<Map<String, Object?>> days;

  /// Kind of year → index into [days] for each day of the year.
  final Map<String, List<int>> years;

  /// The feasts of particular calendars some day offers: file → region
  /// (`localFeasts`), for the app's list of them.
  Map<String, String> get local => {
    for (final d in days)
      for (final m in (d['localMasses'] as List?) ?? const [])
        (m as Map)['winner'] as String: m['local'] as String,
  };

  Map<String, Object?> toJson() => {
    'days': days,
    'years': years,
    'local': Map.fromEntries(
      local.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    ),
  };
}

/// [record] with each office commemorated at the Collect also at the Secret
/// and Postcommunion, from the sources of its own feast ([feasts]), where
/// DO gives the Collect alone: on the Vigil of the Ascension DO leaves out
/// a commemorated Saint's Secret and Postcommunion when they come from his
/// Common (St John Baptist de la Salle, St Ubald, St Bernardine).
Map<String, Object?> _completeCommemorations(
  Map<String, Object?> record,
  Map<String, Map> feasts,
) {
  final c = record['commemorations'];
  if (c is! Map || c['Oratio'] is! List) return record;
  final fixed = {...c.cast<String, Object?>()};
  for (final x in c['Oratio'] as List) {
    final office = (x as Map)['of'] as String;
    for (final section in ['Secreta', 'Postcommunio']) {
      final list = (fixed[section] as List?) ?? const [];
      if (list.any((y) => (y as Map)['of'] == office)) continue;
      final source = feasts[office]?[section];
      if (source == null) continue;
      fixed[section] = [
        ...list,
        {'of': office, 'text': source},
      ];
    }
  }
  // An office at the Secret and Postcommunion and not at the Collect: on
  // the Vigil of the Ascension that falls on May 10, DO gives St Antoninus's
  // Collect but the Secret and Postcommunion of Sts Gordian and Epimachus
  // (Sancti/05-10o), whom the 1962 rubrics leave out.
  final offices = {for (final x in c['Oratio'] as List) (x as Map)['of']};
  for (final section in ['Secreta', 'Postcommunio']) {
    if (fixed[section] case final List list) {
      fixed[section] = [
        for (final y in list)
          if (offices.contains((y as Map)['of'])) y,
      ];
    }
  }
  return {...record, 'commemorations': fixed};
}

/// [record] with its feasts of particular calendars' commemorations
/// completed too.
Map<String, Object?> _completeLocal(
  Map<String, Object?> record,
  Map<String, Map> feasts,
) => switch (record['localMasses']) {
  final List locals => {
    ...record,
    'localMasses': [
      for (final m in locals)
        _completeCommemorations((m as Map).cast<String, Object?>(), feasts),
    ],
  },
  _ => record,
};

/// Builds the app's calendar from DO's records, one list of days (in date
/// order) per kind of year.
CalendarData buildCalendar(
  Map<String, List<Map<String, Object?>>> recordsByKind,
) {
  final days = <Map<String, Object?>>[];
  final index = <String, int>{};
  final years = <String, List<int>>{};
  // Each office's own Mass, as DO gives it on its feast.
  final feasts = <String, Map>{
    for (final rs in recordsByKind.values)
      for (final r in rs)
        if (r['propers'] case final Map p) r['winner'] as String: p,
  };
  for (final kind in recordsByKind.keys.toList()..sort()) {
    years[kind] = [
      for (final r0 in recordsByKind[kind]!)
        if (_completeLocal(_completeCommemorations(r0, feasts), feasts)
            case final r)
          index.putIfAbsent(jsonEncode(dayEntry(r)), () {
            days.add(dayEntry(r));
            return days.length - 1;
          }),
    ];
  }
  return CalendarData(days, years);
}

/// Differences between two years of the same kind, ignoring the year.
List<String> compareYears(
  List<Map<String, Object?>> a,
  List<Map<String, Object?>> b,
) {
  if (a.length != b.length) return ['${a.length} days vs ${b.length}'];
  return [
    for (var i = 0; i < a.length; i++)
      if (jsonEncode(dayEntry(a[i])) != jsonEncode(dayEntry(b[i])))
        '${a[i]['date']} vs ${b[i]['date']}: ${a[i]['winner']} / ${b[i]['winner']}',
  ];
}

// ---------------------------------------------------------------------------
// Liturgical colour (1960 rubrics). DO's own colour is a rough guess from
// the title, so the colour is decided here.
// ---------------------------------------------------------------------------

/// Colour of a Common: Apostles, Martyrs, Virgin Martyrs and Holy Women
/// Martyrs red; Confessors, Virgins, Holy Women, Dedication, Our Lady white.
String? _communeColor(String commune) {
  final m = RegExp(r'^Commune/C(\d+)([a-z]?)').firstMatch(commune);
  if (m == null) return null;
  final n = int.parse(m[1]!), letter = m[2]!;
  if (n <= 3 || (n == 6 || n == 7) && letter != 'a') return 'red';
  if (n == 9) return 'black';
  return 'white';
}

final _redTitle = RegExp(
  r'Martyr|Apostol|Evangelist|Cruc|Sanguinis|Decollatione|Innocentium|'
  r'Petri et Pauli|Commemoratione S\. Pauli',
  caseSensitive: false,
);

/// Feasts whose title would otherwise read as red (Apostle, Martyr...), and
/// the white feasts and seasons of the Temporal.
final _whiteTitle = RegExp(
  r'Joannis Apostoli et Evangelist|Conversione|Cathedra|Trinitatis|Corporis|Cordis|'
  r'Familiæ|Regis|Ascensio|Nativitat|Epiphania Domini|Paschæ|Resurrection|Albis|'
  r'Pascha|Transfiguratione|Circumcisione|Nominis|Baptismatis|Januarii|Omnium Sanctorum',
  caseSensitive: false,
);

/// `white`, `red`, `green`, `violet`, `rose` or `black`.
String liturgicalColor(Map<String, Object?> day) {
  final winner = day['winner'] as String;
  final title = (day['title'] as String?) ?? '';
  final week = (day['week'] as String?) ?? '';
  final commune = day['commune'] as String?;
  if (day['requiem'] == true || winner.startsWith('Tempora/Quad6-5')) {
    return 'black';
  }
  if (winner.startsWith('Tempora/Quad6-4')) return 'white';
  // Pentecost, its Vigil and octave (with its Ember days).
  if (RegExp(r'^Tempora/(Pasc7|Pasc6-6)').hasMatch(winner)) return 'red';
  if (RegExp(
        r'Vigilia|Quatt?uor Temporum|Rogation',
        caseSensitive: false,
      ).hasMatch(title) &&
      !RegExp('Ascensionis|Epiphan', caseSensitive: false).hasMatch(title)) {
    return 'violet';
  }
  if (winner.startsWith('Tempora/')) {
    if (RegExp(r'^Tempora/(Adv3-0|Quad4-0)').hasMatch(winner)) return 'rose';
    if (_whiteTitle.hasMatch(title)) return 'white';
    if (RegExp(r'^(Adv|Quadp|Quad)').hasMatch(week)) return 'violet';
    if (RegExp(r'^(Pasc|Nat)').hasMatch(week)) return 'white';
    return 'green';
  }
  if (winner.startsWith('Commune/')) return _communeColor(winner) ?? 'white';
  if (_whiteTitle.hasMatch(title)) return 'white';
  if (commune == null ? null : _communeColor(commune) case final c?) return c;
  return _redTitle.hasMatch(title) ? 'red' : 'white';
}
