// ignore_for_file: avoid_print
/// The texts the Masses for occasions (the votive Masses screen) and the
/// prayers added to a Mass show that a translation lacks, over a year's
/// seasons: what `translation_gaps.dart`, which follows the calendar, misses.
///
///   cd app && dart run tool/occasion_gaps.dart
library;

import 'dart:io';

import 'package:missale/core/added_prayers.dart';
import 'package:missale/core/calendar.dart';
import 'package:missale/core/line_store.dart';
import 'package:missale/core/mass.dart';
import 'package:missale/core/occasions.dart';
import 'package:missale/core/ordo.dart';

void main() {
  LineStore read(String f) =>
      LineStore(File('assets/data/$f').readAsBytesSync());
  final calendar = MissalCalendar(read('calendar.jsonl'));
  final latin = PropersBook('la', read('propers.la.jsonl'));
  final refs = <ProperRef, Set<String>>{};
  // Advent, Christmastide, Septuagesima, Lent, Passiontide, Paschaltide,
  // after Pentecost.
  for (final d in [
    DateTime.utc(2026, 12, 7),
    DateTime.utc(2026, 1, 3),
    DateTime.utc(2026, 2, 3),
    DateTime.utc(2026, 3, 2),
    DateTime.utc(2026, 3, 24),
    DateTime.utc(2026, 4, 28),
    DateTime.utc(2026, 7, 14),
  ]) {
    for (final g in occasionMasses(calendar, latin, d)) {
      for (final o in g.masses) {
        final p = MassPropers(
          day: o.mass,
          latin: latin,
          onText: (r) => (refs[r] ??= {}).add(o.mass.votive ?? o.mass.title),
        );
        for (final slot in MassPropers.slots) {
          p.fill(OrdoLine(LineKind.proper, slot));
        }
        for (final s in [
          ...o.mass.insertions.values.expand((l) => l),
          ?o.mass.prelude,
          ?o.mass.postMissam,
        ]) {
          (refs[s] ??= {}).add(o.mass.votive ?? '');
        }
      }
    }
  }
  for (final a in [...joinedPrayers, ...votivePrayers]) {
    for (final s in ['Oratio', 'Secreta', 'Postcommunio']) {
      (refs[a.ref(s)] ??= {}).add(a.label);
    }
  }
  for (final lang in ['en', 'pt', 'es', 'fr', 'de']) {
    final book = PropersBook(lang, read('propers.$lang.jsonl'));
    final missing = [
      for (final r in refs.keys)
        if (latin.block(r) != null && book.block(r) == null) r,
    ];
    print('$lang ${missing.length}');
    for (final r in missing) {
      print('  ${r.file} [${r.section}]  ${refs[r]!.take(3).join(', ')}');
    }
  }
}
