import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/calendar.dart';
import 'package:missale/core/chant.dart';
import 'package:missale/core/kyriale.dart';
import 'package:missale/core/occasions.dart';

import '../helpers.dart';

void main() {
  final book = ChantBook.fromJson(
    jsonDecode(File('assets/data/chant.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final calendar = readCalendar();

  test('the chant data: every score drawn, its systems, its glyphs', () {
    expect(book.kyriale, hasLength(18));
    expect(book.credos.keys, containsAll(['I', 'III', 'IV']));
    for (final s in book.scores.values) {
      final file = s.fileFor(360);
      expect(file, isNotNull, reason: '${s.id} ${s.incipit}');
      expect(File('assets/chant/${file!.file}').existsSync(), isTrue);
      expect(file.bands, isNotEmpty);
    }
    // One notation: the Solesmes books' scores without their rhythmic signs.
    expect(
      Directory('assets/chant').listSync().where((f) => f.path.contains('.s.')),
      isEmpty,
    );
  });

  test('a score is drawn with the glyphs it uses', () {
    final file = book.scores[2976]!.fileFor(360)!;
    final stored = File('assets/chant/${file.file}').readAsStringSync();
    expect(stored, isNot(contains('<defs>')));
    final svg = book.svg(stored);
    expect(svg, contains('<defs><'));
    final used = RegExp(r"xlink:href='#([^']+)'")
        .allMatches(svg)
        .map((m) => m[1]);
    final defined = RegExp(r"id='([^']+)'")
        .allMatches(svg)
        .map((m) => m[1])
        .toSet();
    expect(used.where((u) => !defined.contains(u)), isEmpty);
  });

  test('the day sings the Mass of the Kyriale its rubrics assign', () {
    String massOn(int y, int m, int d) =>
        kyrialeMassFor(calendar.day(DateTime(y, m, d)));
    expect(massOn(2026, 8, 15), 'IX'); // the Assumption
    expect(massOn(2026, 11, 29), 'XVII'); // 1st Sunday of Advent
    expect(massOn(2026, 7, 12), 'XI'); // a Sunday after Pentecost
    expect(massOn(2026, 4, 5), 'I'); // Easter
    expect(massOn(2026, 12, 25), 'II'); // Christmas
    // Our Lady on Saturday and her votive Mass on a free day: Mass X.
    var free = calendar.day(DateTime(2026, 6, 1));
    while (!free.otherMasses.any((m) => m.votive == 'bvm')) {
      free = calendar.day(free.date.add(const Duration(days: 1)));
    }
    final votive = free.otherMasses.firstWhere((m) => m.votive == 'bvm');
    expect(kyrialeMassFor(votive), 'X');
    final souls = dayChants(calendar.day(DateTime(2026, 11, 2)), book);
    expect(souls.mass, isNull);
    expect(
      souls.scores.keys,
      containsAll(['introitus', 'sequentia', 'communio']),
    );
  });

  test(
    "a Sunday's chants: Asperges, Credo, preface and Pater in the solemn tone",
    () {
      final c = dayChants(calendar.day(DateTime(2026, 7, 12)), book);
      expect(c.scores['asperges'], 3466);
      expect(c.credo, 'III');
      expect(c.scores['credo'], book.credos['III']);
      expect(c.scores['preface'], book.prefaces['Trinitate']!['solemnis']);
      expect(c.scores['pater'], 18383);
      expect(c.scores['ite'], book.mass('XI')!.parts['ite']);
      final easter = dayChants(calendar.day(DateTime(2026, 4, 5)), book);
      expect(easter.scores['asperges'], 3744); // Vidi aquam
      expect(easter.scores['sequentia'], isNotNull); // Victimae paschali
    },
  );

  test(
    "the choir's own Mass of the Kyriale and Credo replace the Kyriale's",
    () {
      final sunday = calendar.day(DateTime(2026, 7, 12));
      final c = dayChants(sunday, book, kyriale: 'VIII', credo: 'I');
      expect(c.mass!.number, 'VIII');
      expect(c.scores['kyrie'], book.mass('VIII')!.parts['kyrie']);
      expect(c.scores['ite'], book.mass('VIII')!.parts['ite']);
      expect(c.credo, 'I');
      expect(c.scores['credo'], book.credos['I']);
      // In the Easter octave the dismissal keeps its alleluias, Mass I's tone.
      final easter = calendar.day(DateTime(2026, 4, 6));
      expect(
        dayChants(easter, book, kyriale: 'VIII').scores['ite'],
        book.mass('I')!.parts['iteAlleluia'],
      );
    },
  );

  test('the absolution sings the Libera me, and In paradisum at a burial', () {
    final latin = readPropers('la');
    final dead = occasionMasses(
      calendar,
      latin,
      DateTime(2026, 7, 14),
    ).expand((g) => g.masses).map((o) => o.mass);
    DayChants of(String key) =>
        dayChants(dead.firstWhere((m) => m.votive == key), book);
    expect(
      of('requiem-obitus').scores.keys,
      containsAll(['libera', 'paradisum']),
    );
    expect(of('requiem-anniv').scores.keys, contains('libera'));
    expect(of('requiem-anniv').scores.keys, isNot(contains('paradisum')));
    expect(of('requiem').scores.keys, isNot(contains('libera')));
    // Our Lady's Masses for occasions sing Mass X; the Holy Family does not.
    MassDay mass(String key) => dead.firstWhere((m) => m.votive == key);
    expect(kyrialeMassFor(mass('immaculate')), 'X');
    expect(kyrialeMassFor(mass('common-bvm-feasts')), 'X');
    expect(kyrialeMassFor(mass('holy-family')), 'XV');
  });
}
