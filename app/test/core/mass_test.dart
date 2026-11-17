import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/added_prayers.dart';
import 'package:missale/core/calendar.dart';
import 'package:missale/core/display.dart';
import 'package:missale/core/mass.dart';
import 'package:missale/core/occasions.dart';
import 'package:missale/core/ordo.dart';
import 'package:missale/core/rows.dart';

import '../helpers.dart';

void main() {
  final calendar = readCalendar();
  final guide = readGuide();
  final la = readOrdo('la');
  final books = {
    for (final l in ['la', 'en', 'pt', 'es']) l: readPropers(l),
  };

  /// The day's Mass as the reader shows it: section title → rows, with
  /// Latin and translation texts.
  Map<String, List<(String, String)>> mass(
    DateTime date, {
    String? lang = 'pt',
    MassForm form = MassForm.low,
  }) {
    final day = calendar.day(date);
    final propers = MassPropers(
      day: day,
      latin: books['la']!,
      other: lang == null ? null : books[lang],
      fallback: lang == 'en' ? null : books['en'],
    );
    final displays = sectionDisplay(
      la,
      lang == null ? null : readOrdo(lang),
      ReadingOptions(
        form: day.requiem ? MassForm.requiem : form,
        guideLang: lang ?? 'en',
        day: day,
      ),
      guide,
      mass: propers,
    );
    // Some titles repeat (the three forms of the Gospel): join their rows.
    final out = <String, List<(String, String)>>{};
    for (var i = 0; i < la.sections.length; i++) {
      (out[la.sections[i].title] ??= []).addAll([
        for (final d in displays[i])
          switch (d.row) {
            PairRow(:final latin, :final other) => (
              latin.map((l) => l.text).join(' '),
              other.map((l) => l.text).join(' '),
            ),
            SingleRow(:final line) => ('', line.text),
            null => ('', '…'),
          },
      ]);
    }
    return out;
  }

  String latinOf(List<(String, String)> rows) =>
      rows.map((r) => r.$1).join('\n');
  String otherOf(List<(String, String)> rows) =>
      rows.map((r) => r.$2).join('\n');

  test('the 1st Sunday of Advent fills every slot', () {
    final m = mass(DateTime(2024, 12, 1));
    expect(latinOf(m['Introitus']!), contains('Ad te levávi'));
    // Gloria Patri inside the Introit, then the antiphon again.
    expect(latinOf(m['Introitus']!), contains('Glória Patri'));
    expect(latinOf(m['Oratio']!), contains('Excita, quǽsumus'));
    expect(latinOf(m['Oratio']!), contains('Orémus.'));
    expect(otherOf(m['Oratio']!), contains('manifestai o vosso poder'));
    expect(latinOf(m['Evangelium']!), contains('Evangélii secundum Lucam'));
    expect(latinOf(m['Evangelium']!), isNot(contains('secúndum N.')));
    expect(latinOf(m['Præfatio']!), contains('Quem pérdito hóminum'));
    // No Gloria on a Sunday of Advent; the Credo is said.
    expect(latinOf(m['Kyrie']!), isNot(contains('Glória in excélsis')));
    expect(latinOf(m['Credo']!), contains('Credo in unum Deum'));
    // DO's Portuguese lacks the Advent Preface: the missal's own
    // translation, which says so.
    expect(otherOf(m['Præfatio']!), contains('Fonte: Tradução deste missal.'));
    expect(otherOf(m['Præfatio']!), contains('prometestes como Salvador'));
  });

  test('commemorations: heading, Orémus once, one conclusion at the end', () {
    final rows = mass(DateTime(2024, 12, 4))['Oratio']!; // St Peter Chrysologus
    final text = latinOf(rows), other = otherOf(rows);
    expect(text, contains('Petrum Chrysólogum'));
    expect('Orémus.'.allMatches(text), hasLength(2));
    // St Barbara, from the Common of Virgin Martyrs: her name for N.
    expect(other, contains('Comemoração de'));
    expect(text, contains('Bárbaræ'));
    expect(text, isNot(contains(' N.')));
    expect(
      'Per Dóminum nostrum'.allMatches(text).length +
          'Qui vivis'.allMatches(text).length +
          'Qui tecum'.allMatches(text).length,
      2, // the Collect's own and the last commemoration's
    );
  });

  test('Paschaltide alleluias and the octave prayers', () {
    final easter = mass(DateTime(2025, 4, 20));
    expect(latinOf(easter['Introitus']!), contains('allelúja'));
    expect(latinOf(easter['Graduale']!), contains('Víctimæ pascháli'));
    expect(
      latinOf(easter['Canon']!),
      contains('quam tibi offérimus pro his quoque'),
    );
    final lent = mass(DateTime(2025, 3, 12));
    expect(latinOf(lent['Introitus']!), isNot(contains('⦅')));
  });

  test('Passiontide: no Gloria Patri, no Judica', () {
    final m = mass(DateTime(2024, 3, 18));
    expect(latinOf(m['Introitus']!), isNot(contains('Glória Patri')));
    expect(latinOf(m['Incipit']!), isNot(contains('Júdica me')));
    expect(
      latinOf(mass(DateTime(2024, 3, 11))['Incipit']!),
      contains('Júdica me'),
    );
  });

  test('a Requiem: All Souls', () {
    final m = mass(DateTime(2024, 11, 2));
    expect(latinOf(m['Introitus']!), contains('Réquiem ætérnam'));
    expect(latinOf(m['Graduale']!), contains('Dies iræ'));
  });

  test('Ember Saturday: the lessons after the first Collect', () {
    final rows = mass(DateTime(2024, 12, 21), lang: null)['Oratio']!;
    // 21 Dec 2024 is St Thomas; the Ember Saturday is the 21st only in
    // some years, so look for the day that is.
    expect(rows, isNotEmpty);
    final ember = mass(DateTime(2025, 12, 20), lang: null)['Oratio']!;
    final text = latinOf(ember);
    expect('Flectámus génua'.allMatches(text).length, greaterThan(2));
  });

  test('a text DO lacks comes from a public-domain source, and says so', () {
    // A day (2026–2030) with a text DO's English lacks (filled from
    // Lasance), and with one DO's Portuguese or Spanish lacks (translated
    // for this missal);
    // which days have one depends on the year.
    String? find(String lang, String note) {
      for (
        var d = DateTime(2026);
        d.year <= 2030;
        d = d.add(const Duration(days: 1))
      ) {
        for (final rows in mass(d, lang: lang).values) {
          final text = otherOf(rows);
          if (text.contains(note)) return text;
        }
      }
      return null;
    }

    expect(find('en', 'Source: New Roman Missal (Lasance, 1945).'), isNotNull);
    expect(find('pt', 'Fonte: Tradução deste missal.'), isNotNull);
    // No Portuguese text is shown in English any more.
    expect(find('pt', 'em inglês.'), isNull);
    expect(find('es', 'Fuente: Traducción de este misal.'), isNotNull);
  });
  test('Latin only shows no translation notes', () {
    final m = mass(DateTime(2024, 12, 1), lang: null);
    expect(otherOf(m['Præfatio']!), isNot(contains('inglês')));
  });

  test('the rows keep the anchors of the guide', () {
    // The Secret is said in silence; the slot's cues still find it.
    final day = calendar.day(DateTime(2024, 12, 1));
    final rows = MassPropers(
      day: day,
      latin: books['la']!,
    ).fill(const OrdoLine(LineKind.proper, 'secreta'))!;
    expect(
      rows.every((r) => r.$1.latinLines.any((l) => l.text == 'secreta')),
      isTrue,
    );
  });
  group('prayers added to the Mass', () {
    String collect(
      DateTime d, {
      AddedPrayer? joined,
      AddedPrayer? votive,
      String slot = 'collect',
    }) => MassPropers(
      day: calendar.day(d),
      latin: books['la']!,
      other: books['pt'],
      joined: joined,
      votivePrayer: votive,
    ).fill(OrdoLine(LineKind.proper, slot))!.map((r) => _text(r.$1)).join('\n');

    AddedPrayer joinedOf(String label) =>
        joinedPrayers.firstWhere((a) => a.label == label);

    test('under one conclusion with the Mass\'s own', () {
      final advent = DateTime(2024, 12, 1);
      final text = collect(advent, joined: joinedOf('added-thanksgiving'));
      final excita = text.indexOf('Excita, quǽsumus');
      final added = text.indexOf('Deus, cujus misericórdiæ');
      expect(excita, isNonNegative);
      expect(added, greaterThan(excita));
      expect(text, contains('Em ação de graças'));
      // The Collect's own conclusion goes: one conclusion, the added one's.
      expect(text.substring(excita, added), isNot(contains('Qui vivis')));
      expect('Per Dóminum nostrum'.allMatches(text), hasLength(1));
      // The translation too.
      expect(text, contains('Ó Deus, cuja misericórdia não tem número'));
      // At the Secret and Postcommunion as well.
      expect(
        collect(
          advent,
          joined: joinedOf('added-thanksgiving'),
          slot: 'secreta',
        ),
        contains('Odórem, Dómine'),
      );
      expect(
        collect(
          advent,
          joined: joinedOf('added-thanksgiving'),
          slot: 'postcommunio',
        ),
        contains('Deus, qui néminem'),
      );
    });

    test('a ritual prayer keeps only the privileged commemorations', () {
      final d = DateTime(2024, 12, 4); // St Peter Chrysologus, St Barbara
      expect(collect(d), contains('Bárbaræ'));
      final ritual = collect(d, joined: joinedOf('added-ordinations'));
      expect(ritual, isNot(contains('Bárbaræ')));
      expect(ritual, contains('Exáudi, quǽsumus, Dómine, súpplicum preces'));
      // The Pope's prayer is not ritual: the commemorations stay.
      expect(collect(d, joined: joinedOf('added-pope')), contains('Bárbaræ'));
    });

    test('a votive prayer, last, under its own conclusion', () {
      // A feria of the IV class with no commemoration.
      var d = DateTime(2026, 7, 1);
      while (!(calendar.day(d).rank.startsWith('IV') &&
          calendar.day(d).commemorationsOf('Oratio').isEmpty)) {
        d = d.add(const Duration(days: 1));
      }
      expect(allowsVotivePrayer(calendar.day(d)), isTrue);
      final peace = votivePrayers.firstWhere((a) => a.label == 'votive-peace');
      final text = collect(d, votive: peace);
      expect(text, contains('Oração votiva: Missa pela paz'));
      expect('Orémus.'.allMatches(text), hasLength(2));
      expect(
        'Per Dóminum nostrum'.allMatches(text).length +
            'Qui vivis'.allMatches(text).length +
            'Qui tecum'.allMatches(text).length,
        2,
      );
      // Not on a Sunday (II class).
      expect(allowsVotivePrayer(calendar.day(DateTime(2024, 12, 1))), isFalse);
    });

    test('a prayer for the dead as the votive prayer', () {
      var d = DateTime(2026, 7, 1);
      while (!allowsVotivePrayer(calendar.day(d))) {
        d = d.add(const Duration(days: 1));
      }
      final text = collect(d, votive: deadPrayers.first);
      expect(text, contains('Oração pelos defuntos: Missa'));
      expect(text, contains('Fidélium, Deus, ómnium Cónditor'));
    });

    test('an Oratio diversa as the votive prayer, and the priest\'s own', () {
      var d = DateTime(2026, 7, 1);
      while (!allowsVotivePrayer(calendar.day(d))) {
        d = d.add(const Duration(days: 1));
      }
      final rain = diversaePrayers.firstWhere((a) => a.label == 'diversae-16');
      final text = collect(d, votive: rain);
      expect(text, contains('Oração votiva: Para pedir chuva'));
      expect(text, contains('Deus, in quo vívimus, movémur et sumus'));
      // The priest's ordination anniversary, under one conclusion.
      final own = joinedPrayers.firstWhere((a) => a.label == 'diversae-8');
      expect(
        collect(DateTime(2024, 12, 1), joined: own),
        contains('Omnípotens et miséricors Deus, humilitátis meæ preces'),
      );
    });

    test('an Oratio diversa for the dead keeps its alternatives as text', () {
      var d = DateTime(2026, 7, 1);
      while (!allowsVotivePrayer(calendar.day(d))) {
        d = d.add(const Duration(days: 1));
      }
      final parents = deadPrayers.firstWhere(
        (a) => a.label == 'defunctorum-10',
      );
      final text = collect(d, votive: parents);
      expect(text, contains('Oração pelos defuntos: Pelo pai e pela mãe'));
      expect(text, contains('matris meæ (paréntum nostrórum)'));
      expect(text, isNot(contains('⟦')));
    });

    test('the Missal\'s limits on each added prayer', () {
      final latin = books['la']!;
      AddedPrayer diversa(String n) =>
          diversaePrayers.firstWhere((a) => a.label == 'diversae-$n');
      // The Church's freedom: its Postcommunion is Pentecost XXIII's, so not
      // on a weekday that takes that Sunday's Mass.
      var d = DateTime(2026, 1, 1);
      MassDay day() => calendar.day(d);
      while (day().propers['Postcommunio']?.file != 'Tempora/Pent23-0') {
        d = d.add(const Duration(days: 1));
      }
      expect(addedPrayerAllowed(diversa('3'), day(), latin), isFalse);
      expect(addedPrayerAllowed(diversa('4'), day(), latin), isTrue);
      // The second prayer for the Saints: without Our Lady on her feasts.
      final assumption = calendar.day(DateTime(2026, 8, 15));
      expect(addedPrayerAllowed(diversa('2'), assumption, latin), isFalse);
      expect(addedPrayerAllowed(diversa('2a'), assumption, latin), isTrue);
      expect(addedPrayerAllowed(diversa('2a'), day(), latin), isFalse);
      // The Bishop not with the Pope; the Pope's not twice.
      final pope = joinedPrayers.firstWhere((a) => a.label == 'added-pope');
      expect(
        addedPrayerAllowed(diversa('7'), day(), latin, joined: pope),
        isFalse,
      );
      expect(
        addedPrayerAllowed(diversa('5'), day(), latin, joined: pope),
        isFalse,
      );
      // A priest's anniversary not on Pentecost.
      final own = joinedPrayers.firstWhere((a) => a.label == 'diversae-8');
      expect(
        addedPrayerAllowed(own, calendar.day(DateTime(2026, 5, 24)), latin),
        isFalse,
      );
      expect(addedPrayerAllowed(own, day(), latin), isTrue);
    });

    test('the absolution follows the Requiems of burial and anniversary', () {
      final dead = occasionMasses(
        calendar,
        books['la']!,
        DateTime(2026, 7, 14),
      ).expand((g) => g.masses).map((o) => o.mass);
      MassDay of(String key) => dead.firstWhere((m) => m.votive == key);
      expect(of('requiem-obitus').postMissam?.file, 'Commune/Obitus');
      expect(of('requiem-anniv').postMissam?.file, 'Commune/Anniversarium');
      expect(of('requiem').postMissam, isNull);
      // The Last Gospel is left out when the absolution follows.
      expect(of('requiem-obitus').omits('LastGospel'), isTrue);
      expect(of('requiem').omits('LastGospel'), isFalse);
      final rite = books['la']!.block(of('requiem-obitus').postMissam!)!;
      expect(
        rite.lines.map((l) => l.text).join('\n'),
        allOf(contains('Non intres in judícium'), contains('In paradísum')),
      );
    });

    test('every added prayer has its three prayers in every language', () {
      // Not Spanish for now: DO's Spanish taken from Lefebvre's missals is
      // left out (tools/data/excluded/es.txt), so some of these show in Latin
      // until they are translated (see the to-do list in docs/).
      for (final lang in ['la', 'en', 'pt', 'fr', 'de']) {
        final book = books[lang] ?? readPropers(lang);
        for (final a in [...joinedPrayers, ...votivePrayers]) {
          for (final s in ['Oratio', 'Secreta', 'Postcommunio']) {
            expect(
              book.block(a.ref(s)),
              isNotNull,
              reason: '$lang ${a.file} $s${a.variant}',
            );
          }
        }
      }
    });
  });

  test('a sung Mass keeps one privileged commemoration only', () {
    int commemorations(DateTime d, {required bool sung}) {
      final p = MassPropers(
        day: calendar.day(d),
        latin: books['la']!,
        sung: sung,
      );
      return p
          .fill(const OrdoLine(LineKind.proper, 'collect'))!
          .where(
            (r) =>
                r.$1 is SingleRow &&
                (r.$1 as SingleRow).line.text.startsWith('Commemoratio'),
          )
          .length;
    }

    // A Sunday with St Mary's Motherhood (II class): an ordinary one.
    final sunday = DateTime(2026, 10, 11);
    expect(commemorations(sunday, sung: false), 1);
    expect(commemorations(sunday, sung: true), 0);
    // The Immaculate Conception with the Advent feria: privileged.
    expect(
      calendar.day(DateTime(2026, 12, 8)).commemorationsOf('Oratio'),
      isNotEmpty,
    );
    final feast = MassPropers(
      day: calendar.day(DateTime(2026, 12, 8)),
      latin: books['la']!,
      sung: true,
    ).fill(const OrdoLine(LineKind.proper, 'collect'))!;
    final low = MassPropers(
      day: calendar.day(DateTime(2026, 12, 8)),
      latin: books['la']!,
    ).fill(const OrdoLine(LineKind.proper, 'collect'))!;
    expect(feast.length, low.length);
  });
}

/// A row's Latin and translation.
String _text(ReaderRow r) => switch (r) {
  SingleRow(:final line, :final latin) => [?latin?.text, line.text].join(' '),
  PairRow(:final latin, :final other) => [
    ...latin,
    ...other,
  ].map((l) => l.text).join(' '),
};
