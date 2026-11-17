import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/calendar.dart';

import '../helpers.dart';

/// Checks on the generated calendar against the generated Propers.
void main() {
  final propers = readPropers('la');
  final calendar = readCalendar();

  bool exists(ProperRef r) => propers.has(r.file, r.section);

  test('every text a day refers to is in the Latin Propers', () {
    final missing = <String>{};
    // One year of each kind covers every distinct day.
    final kinds = <String>{};
    for (var y = 1583; y <= 4099; y++) {
      if (!kinds.add(yearKind(y))) continue;
      for (
        var d = DateTime.utc(y);
        d.year == y;
        d = d.add(const Duration(days: 1))
      ) {
        final first = calendar.day(d);
        for (final day in [first, ...first.otherMasses]) {
          for (final r in day.propers.values) {
            if (!exists(r)) missing.add('$r');
          }
          for (final cs in day.commemorations.values) {
            for (final c in cs) {
              if (!exists(c.text)) missing.add('${c.text}');
              if (!propers.has(c.office)) missing.add(c.office);
            }
          }
          if (!propers.has(day.winner)) missing.add(day.winner);
          for (final r in [?day.prelude, ?day.postMissam]) {
            if (!exists(r)) missing.add('$r');
          }
        }
      }
    }
    expect(missing, isEmpty);
  });

  test('every Mass has the essential parts', () {
    final masses = [
      for (final d in readCalendarDays()) ...[
        d,
        ...?((d as Map)['otherMasses'] as List?),
      ],
    ];
    for (final (i, d) in masses.indexed) {
      if ((d as Map)['fullText'] == true) continue; // its own liturgy
      final p = d['propers'] as Map;
      for (final part in [
        'Introitus',
        'Oratio',
        'Lectio',
        'Evangelium',
        'Secreta',
        'Postcommunio',
      ]) {
        expect(
          (p[part] as String?) ?? '',
          isNotEmpty,
          reason: 'day $i (${d['winner']}): $part',
        );
      }
    }
  });
}
