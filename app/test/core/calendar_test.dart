import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/calendar.dart';
import 'package:missale/core/ordo.dart';

import '../helpers.dart';

void main() {
  test('Easter and the kind of year', () {
    expect(easter(2024), DateTime.utc(2024, 3, 31));
    expect(easter(2025), DateTime.utc(2025, 4, 20));
    expect(easter(2038), DateTime.utc(2038, 4, 25)); // latest possible
    expect(easter(2285), DateTime.utc(2285, 3, 22)); // earliest possible
    expect(yearKind(2024), '0331L');
    expect(yearKind(2026), '0405');
  });

  final calendar = readCalendar();
  MassDay day(int y, int m, int d) => calendar.day(DateTime(y, m, d));

  test('every year DO covers can be shown', () {
    for (var y = 1583; y <= 4099; y++) {
      expect(calendar.covers(y), isTrue, reason: '$y');
    }
    expect(() => calendar.day(DateTime(1500)), throwsArgumentError);
  });

  test('a Sunday of Advent', () {
    final d = day(2024, 12, 1);
    expect(d.winner, 'Tempora/Adv1-0');
    expect(d.title, 'Dominica I Adventus');
    expect(d.rank, 'I. classis');
    expect(d.color, LiturgicalColor.violet);
    expect((d.gloria, d.credo, d.preface), (false, true, 'Adv'));
    expect(
      d.propers['Introitus'],
      const ProperRef('Tempora/Adv1-0', 'Introitus'),
    );
  });

  test('a Saint in Advent: Common, commemorations in order', () {
    final d = day(2024, 12, 4);
    expect(d.winner, 'Sancti/12-04');
    expect(d.propers['Oratio'], const ProperRef('Sancti/12-04', 'Oratio'));
    expect(d.propers['Secreta'], const ProperRef('Commune/C4a', 'Secreta'));
    final c = d.commemorationsOf('Oratio');
    expect(c.map((x) => x.office), ['Tempora/Adv1-3', 'Sancti/12-04o']);
    // The Advent feria takes its Sunday's prayer; St Barbara her Common's.
    expect(c.map((x) => x.text), const [
      ProperRef('Tempora/Adv1-0', 'Oratio'),
      ProperRef('Commune/C6', 'Oratio'),
    ]);
    expect((d.gloria, d.credo, d.color), (true, false, LiturgicalColor.white));
  });

  test('the Immaculate Conception outranks the 2nd Sunday of Advent', () {
    final d = day(2024, 12, 8); // a Sunday
    expect(d.winner, 'Sancti/12-08');
    expect(d.commemorationsOf('Oratio').single.office, 'Tempora/Adv2-0');
    expect((d.preface, d.prefaceInsert), ('Maria', 'Conceptióne immaculáta'));
  });

  test('Easter', () {
    final d = day(2025, 4, 20);
    expect(d.winner, 'Tempora/Pasc0-0');
    expect(d.propers.keys, contains('Sequentia'));
    expect(d.dismissal, 'alleluia');
    expect(
      (d.communicantes, d.hancIgitur, d.paschaltide),
      ('Pasc', true, true),
    );
  });

  test('Passiontide, Good Friday, All Souls', () {
    expect(day(2024, 3, 17).passiontide, isTrue);
    expect(day(2024, 3, 29).color, LiturgicalColor.black);
    final souls = day(2024, 11, 2);
    expect(souls.requiem, isTrue);
    expect(souls.dismissal, 'requiescant');
    expect(
      (souls.gloria, souls.credo, souls.color),
      (false, false, LiturgicalColor.black),
    );
  });

  test('days with several Masses', () {
    final christmas = day(2024, 12, 25);
    expect(
      [christmas.winner, ...christmas.otherMasses.map((m) => m.winner)],
      ['Sancti/12-25m1', 'Sancti/12-25m2', 'Sancti/12-25m3'],
    );
    final souls = day(2025, 11, 3); // moved from Sunday the 2nd
    expect(souls.otherMasses, hasLength(2));
    expect(souls.otherMasses.every((m) => m.requiem), isTrue);
    final thursday = day(2025, 4, 17);
    expect(thursday.title, 'De missa chrismatis');
    final evening = thursday.otherMasses.single;
    expect(evening.title, 'Feria Quinta in Cœna Domini');
    expect((evening.agnusTer, evening.omits('Pax')), (true, true));
  });

  test('the Christmas octave days take the Mass of Christmas Day', () {
    // DO's Tempora/Nat28 names Sancti/12-25, which has no texts.
    final d = day(2024, 12, 28);
    expect(d.propers['Oratio'], const ProperRef('Sancti/12-25m3', 'Oratio'));
  });

  test('a Sunday with the commemoration of a II class feast', () {
    final d = day(2026, 10, 11);
    expect(d.winner, 'Tempora/Pent20-0');
    expect(d.color, LiturgicalColor.green);
    expect(d.commemorationsOf('Oratio').single.office, 'Sancti/10-11');
  });

  test('Good Friday is its own liturgy: no Mass, no Sunday propers', () {
    final d = day(2026, 4, 3);
    expect(d.fullText, isTrue);
    expect(d.prelude, const ProperRef('Tempora/Quad6-5r', 'Prelude'));
    expect(d.propers, isEmpty);
    final palms = day(2026, 3, 29);
    expect((palms.fullText, palms.prelude?.section), (false, 'Prelude'));
  });

  test("the day's rubrics decide the Ordinary's conditional parts", () {
    final passion = day(2024, 3, 17), feria = day(2024, 12, 5);
    expect(conditionHolds('&Introibo', MassForm.low, passion), isFalse);
    expect(conditionHolds('&Introibo', MassForm.low, feria), isTrue);
    expect(conditionHolds('&GloriaM', MassForm.low, feria), isFalse);
    expect(conditionHolds('&Credo', MassForm.low, passion), isTrue);
    expect(conditionHolds('&Credo', MassForm.low, feria), isFalse);
    expect(conditionHolds('&CheckUltimaEv', MassForm.low, feria), isTrue);
    // Without a day, the Ordinary alone shows everything but Requiem omissions.
    expect(conditionHolds('&GloriaM', MassForm.low), isTrue);
    expect(conditionHolds('&GloriaM', MassForm.requiem), isFalse);
  });

  test(
    'a feria of the IV class offers a votive Mass and the daily Requiem',
    () {
      // The first IV class feria after Pentecost 2026.
      var d = day(2026, 6, 1);
      while (!(d.rank == 'IV. classis' && d.winner.startsWith('Tempora/'))) {
        d = day(d.date.year, d.date.month, d.date.day + 1);
      }
      final [lady, requiem] = d.otherMasses;
      expect(lady.votive, 'bvm');
      expect(lady.commune, startsWith('Commune/C10'));
      expect((lady.gloria, lady.credo), (false, false)); // n. 389
      expect(requiem.votive, 'requiem');
      expect(requiem.requiem, isTrue);
      expect(
        requiem.propers['Lectio'],
        const ProperRef('Commune/C9', 'Lectio'),
      );
      expect(requiem.color, LiturgicalColor.black);
    },
  );

  test('no votive Mass on a higher day, nor the Requiem in Christmastide', () {
    expect(day(2026, 10, 11).otherMasses, isEmpty); // a Sunday
    expect(day(2026, 12, 8).otherMasses, isEmpty); // a I class feast
    final christmastide = day(2027, 1, 12);
    expect(
      christmastide.otherMasses.where((m) => m.votive == 'requiem'),
      isEmpty,
    );
  });
}
