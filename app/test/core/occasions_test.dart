import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/calendar.dart';
import 'package:missale/core/display.dart';
import 'package:missale/core/labels.dart';
import 'package:missale/core/mass.dart';
import 'package:missale/core/occasions.dart';
import 'package:missale/core/ordo.dart';
import 'package:missale/core/rows.dart';

import '../helpers.dart';

void main() {
  final calendar = readCalendar();
  final latin = readPropers('la');

  // A day in each part of the year whose texts differ: after Pentecost,
  // Advent, Lent (the Tract), Passiontide, Paschaltide (the Paschaltide
  // Gradual, a Common's Paschaltide Mass).
  final dates = [
    DateTime(2026, 7, 14),
    DateTime(2026, 12, 8),
    DateTime(2026, 3, 3),
    DateTime(2026, 3, 25),
    DateTime(2026, 4, 21),
  ];

  test('every feast of a particular calendar is offered, as it is next said', () {
    final local = occasionMasses(
      calendar,
      latin,
      DateTime(2026, 12, 14),
    ).firstWhere((g) => g.key == 'local');
    // A feast always in Lent (St Clement Hofbauer, 15 March) is said only in
    // a rare year: those said within twelve years.
    final listed = local.masses.map((o) => o.mass.winner).toSet();
    expect(calendar.localFeasts.keys, containsAll(listed));
    expect(listed.length, greaterThan(calendar.localFeasts.length - 5));
    expect(
      listed,
      containsAll([
        'Sancti/12-12n',
        'Sancti/05-03pl',
        'Sancti/10-12br',
        'Tempora/Pent03-4br',
      ]),
    );
    for (final o in local.masses) {
      final m = o.mass;
      expect(m.local, calendar.localFeasts[m.winner]);
      // On its own date, which shows it beside the day's Mass.
      if (m.winner.startsWith('Sancti/')) {
        expect(m.date.month, int.parse(m.winner.substring(7, 9)));
        expect(m.date.day, int.parse(m.winner.substring(10, 12)));
      }
      expect(
        calendar.day(m.date).otherMasses.map((x) => x.winner),
        contains(m.winner),
      );
      for (final lang in ['la', ...translationLangs]) {
        expect(
          massLabel('local-${m.local}', lang),
          isNot('local-${m.local}'),
          reason: '$lang ${m.local}',
        );
      }
    }
  });

  test('every Mass for an occasion has its Latin parts and a title', () {
    for (final date in dates) {
      final groups = occasionMasses(calendar, latin, date);
      expect(
        groups.map((g) => g.key),
        containsAll(['dead', 'votive', 'commons']),
      );
      for (final g in groups) {
        expect(g.masses, isNotEmpty, reason: '$date ${g.key}');
        for (final lang in ['la', ...translationLangs]) {
          expect(
            massLabel('occasions-${g.key}', lang),
            isNot('occasions-${g.key}'),
            reason: '$lang ${g.key}',
          );
        }
        for (final o in g.masses) {
          final m = o.mass;
          for (final p in ['Introitus', 'Oratio', 'Lectio', 'Evangelium']) {
            expect(m.propers[p], isNotNull, reason: '$date ${m.title} $p');
          }
          for (final MapEntry(key: p, value: ref) in m.propers.entries) {
            expect(
              latin.block(ref),
              isNotNull,
              reason: '$date ${m.title} $p $ref',
            );
          }
          if (m.votive case final v?) {
            for (final lang in ['la', ...translationLangs]) {
              expect(
                massLabel('votive-$v', lang),
                isNot('votive-$v'),
                reason: '$lang votive-$v',
              );
            }
          }
        }
      }
    }
  });

  test(
    'the season decides the Gradual, the Paschaltide Mass and the Preface',
    () {
      MassDay find(DateTime date, String key) =>
          occasionMasses(calendar, latin, date)
              .expand((g) => g.masses)
              .map((o) => o.mass)
              .firstWhere((m) => m.votive == key);
      // Lent: the Tract and Lent's Preface.
      final lent = find(DateTime(2026, 3, 3), 'common-martyr-bishop');
      expect(lent.propers['Graduale']!.section, 'Tractus');
      expect(lent.preface, 'Quad');
      // Paschaltide: the Common's Paschaltide Mass and Easter's Preface.
      final easter = find(DateTime(2026, 4, 21), 'common-martyr-bishop');
      expect(easter.propers['Introitus']!.file, 'Commune/C2p');
      expect(easter.paschaltide, isTrue);
      expect(easter.preface, 'Pasch');
      // A Preface of its own whatever the season; a Requiem's.
      expect(find(DateTime(2026, 3, 3), 'pope').preface, 'Apostolis');
      final requiem = find(DateTime(2026, 4, 21), 'requiem-priests');
      expect(requiem.requiem, isTrue);
      expect(requiem.preface, 'Defunctorum');
      expect(
        requiem.propers['Oratio'],
        const ProperRef('Commune/C9', 'Oratio1'),
      );
    },
  );

  test('the weekly votive Masses take the season\'s parts', () {
    MassDay find(DateTime date, String key) =>
        occasionMasses(calendar, latin, date)
            .expand((g) => g.masses)
            .map((o) => o.mass)
            .firstWhere((m) => m.votive == key);
    final summer = DateTime(2026, 7, 14);
    final lent = DateTime(2026, 3, 3);
    final easter = DateTime(2026, 4, 21);
    // In the Missal's order, Monday to Friday, before Our Lady's.
    final votive = occasionMasses(calendar, latin, summer)
        .firstWhere((g) => g.key == 'votive')
        .masses
        .map((o) => o.mass.votive)
        .toList();
    expect(votive.take(13), [
      'trinity', 'angels', 'joseph', 'peter-paul', 'apostles', 'apostle', //
      'holy-spirit', 'holy-spirit-grace', 'eucharist', 'high-priest',
      'cross', 'passion', 'sacred-heart',
    ]);
    // Then the votive Masses taken from feasts, then Our Lady's.
    expect(votive.skip(13).take(5), [
      'holy-name', 'precious-blood', 'christ-king', 'holy-family', //
      'immaculate',
    ]);
    expect(votive[18], 'bvm-adv');
    // A feast's votive Mass: the Tract after Septuagesima, the Holy Name's
    // Offertory without its alleluia, its own Preface.
    final name = find(lent, 'holy-name');
    expect(name.propers['Graduale']!.section, 'Tractus');
    expect(name.propers['Offertorium']!.section, 'OffertoriumS');
    expect(name.preface, 'Nat');
    expect(
      find(easter, 'christ-king').propers['Graduale']!.section,
      'GradualeP',
    );
    // IV class: no Gloria but the Angels', no Credo; their own Preface.
    expect(find(summer, 'trinity').gloria, isFalse);
    expect(find(summer, 'angels').gloria, isTrue);
    expect(find(summer, 'angels').credo, isFalse);
    expect(find(summer, 'trinity').preface, 'Trinitate');
    expect(find(summer, 'eucharist').preface, 'Communis');
    expect(find(summer, 'passion').color, LiturgicalColor.red);
    // Paschaltide: the Paschaltide Introit and Collect where they have one.
    final peter = find(easter, 'peter-paul');
    expect(peter.propers['Introitus']!.section, 'IntroitusP');
    expect(peter.propers['Graduale']!.section, 'GradualeP');
    expect(peter.propers['Communio']!.section, 'CommunioP');
    expect(find(easter, 'cross').propers['Oratio']!.section, 'OratioP');
    expect(find(summer, 'cross').propers['Oratio']!.section, 'Oratio');
    // After Septuagesima: the Tract, and the Holy Spirit's Offertory and
    // Communion without their alleluia.
    final spirit = find(lent, 'holy-spirit');
    expect(spirit.propers['Graduale']!.section, 'Tractus');
    expect(spirit.propers['Offertorium']!.section, 'OffertoriumS');
    expect(spirit.propers['Communio']!.section, 'CommunioS');
    expect(
      find(summer, 'holy-spirit').propers['Offertorium']!.section,
      'Offertorium',
    );
    // The other prayers: to ask for the grace of the Holy Spirit.
    final grace = find(summer, 'holy-spirit-grace');
    expect(grace.propers['Oratio']!.section, 'Oratio1');
    expect(grace.propers['Introitus']!.section, 'Introitus');
  });

  test('the Masses for various needs, with the sick\'s other prayers', () {
    final needs = occasionMasses(
      calendar,
      latin,
      DateTime(2026, 7, 14),
    ).firstWhere((g) => g.key == 'needs').masses.map((o) => o.mass).toList();
    expect(needs.map((m) => m.votive), [
      'election', 'bishop-anniversary', 'sponsis', 'profession-men', //
      'profession-women', 'vocations-ask', 'vocations-keep',
      'vocations-religious', 'church-defence', 'church-unity', 'war', 'peace',
      'plague', 'remission', 'travellers', 'sick', 'sick-one', 'sick-dying',
      'sick-dying-plures', 'good-death', 'necessity',
    ]);
    // The II class (a bishop's anniversary, profession) have the Gloria.
    const second = {'bishop-anniversary', 'profession-men', 'profession-women'};
    const white = {
      ...second,
      'vocations-ask',
      'vocations-keep',
      'vocations-religious',
    };
    // The Nuptial Mass among them has its own rules (tested above).
    for (final m in needs.where((m) => m.votive != 'sponsis')) {
      expect(m.gloria, second.contains(m.votive), reason: m.votive);
      expect(m.credo, isFalse, reason: m.votive);
      expect(
        m.color,
        m.votive == 'election'
            ? LiturgicalColor.red
            : white.contains(m.votive)
            ? LiturgicalColor.white
            : LiturgicalColor.violet,
        reason: m.votive,
      );
    }
    final dying = needs.firstWhere((m) => m.votive == 'sick-dying-plures');
    expect(dying.propers['Oratio']!.section, 'Oratio3');
    expect(dying.propers['Postcommunio']!.section, 'Postcommunio3');
    // "(fámula tua infírma, pro qua)" is the other form of the text, not a
    // rubric.
    final one = latin.block(
      needs.firstWhere((m) => m.votive == 'sick-one').propers['Oratio']!,
    )!;
    expect(one.lines.first.text, contains('(fámula tua infírma, pro qua)'));
  });

  test('the Nuptial Mass says its blessing inside the Ordinary', () {
    final sponsis = occasionMasses(calendar, latin, DateTime(2026, 7, 14))
        .expand((g) => g.masses)
        .map((o) => o.mass)
        .firstWhere((m) => m.votive == 'sponsis');
    final ordo = readOrdo('la');
    final rows = sectionDisplay(
      ordo,
      null,
      ReadingOptions(form: MassForm.low, guideLang: 'en', day: sponsis),
      readGuide(),
      mass: MassPropers(day: sponsis, latin: latin),
    ).expand((s) => s).map((r) => r.row).nonNulls.map(_text).join('\n');
    final blessing = rows.indexOf('Propitiáre, Dómine, supplicatiónibus');
    final paterNoster = rows.indexOf('Pater noster, qui es in cælis');
    final liberaNos = rows.indexOf('Líbera nos, quǽsumus, Dómine');
    expect(blessing, greaterThan(paterNoster));
    expect(blessing, lessThan(liberaNos));
    expect(
      rows.indexOf('Deus, qui potestáte virtútis tuæ'),
      lessThan(liberaNos),
    );
    final abraham = rows.indexOf('Deus Abraham, Deus Isaac');
    expect(abraham, greaterThan(liberaNos));
    expect(abraham, lessThan(rows.indexOf('Pláceat tibi, sancta Trínitas')));
  });

  test('All Souls and the Chrism Mass come from the calendar', () {
    final groups = occasionMasses(calendar, latin, DateTime(2026, 7, 14));
    final dead = groups.firstWhere((g) => g.key == 'dead').masses;
    expect(
      dead.where((o) => o.mass.winner.startsWith('Sancti/11-02')),
      hasLength(3),
    );
    final rites = groups.firstWhere((g) => g.key == 'rites').masses;
    expect(rites.single.mass.preface, 'Chrismatis');
  });

  test('every Mass for an occasion fills its parts in every language', () {
    for (final lang in translationLangs) {
      final other = readPropers(lang);
      for (final g in occasionMasses(calendar, latin, DateTime(2026, 7, 14))) {
        for (final o in g.masses) {
          final propers = MassPropers(day: o.mass, latin: latin, other: other);
          expect(propers.title(lang), isNotEmpty);
          for (final ref in o.mass.propers.values) {
            expect(
              () => propers.part(ref),
              returnsNormally,
              reason: '$lang ${o.mass.title} $ref',
            );
          }
        }
      }
    }
  });

  test('the Masses most used come first, and stay in their places', () {
    final groups = occasionMasses(calendar, latin, DateTime(2026, 7, 14));
    expect(groups.first.key, 'frequent');
    expect(groups.first.masses.map((o) => o.mass.votive), [
      'sponsis',
      'requiem-obitus',
      'holy-spirit',
    ]);
    expect(groups.first.masses.last.note, 'occasions-confirmation');
    final rest = groups
        .skip(1)
        .expand((g) => g.masses)
        .map((o) => o.mass.votive);
    expect(rest, containsAll(['sponsis', 'requiem-obitus', 'holy-spirit']));
  });
}

/// The Latin of a row.
String _text(ReaderRow r) => switch (r) {
  SingleRow(:final line, :final latin) => (latin ?? line).text,
  PairRow(:final latin) => latin.map((l) => l.text).join(' '),
};
