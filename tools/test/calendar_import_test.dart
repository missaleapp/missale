import 'package:missale_tools/calendar_import.dart';
import 'package:test/test.dart';

void main() {
  test('kinds of year', () {
    expect(easter(2024), DateTime.utc(2024, 3, 31));
    expect(yearKind(2024), '0331L');
    expect(yearKind(2025), '0420');
    final kinds = yearsByKind();
    // 35 Easter dates, leap or not; an Easter on 22 March never falls in a
    // leap year between 1583 and 4099.
    expect(kinds, hasLength(69));
    expect(kinds['0331L']!.first, 2024);
  });

  test('a day keeps what the app needs, plus colour and omissions', () {
    final e = dayEntry({
      'date': '2025-04-17',
      'week': 'Quad6',
      'winner': 'Tempora/Quad6-4rm2',
      'title': 'Feria Quinta in Cœna Domini',
      'rule': ['Gloria', 'Ter miserere', 'no Pax', 'no Ultima Evangelium'],
    });
    expect(e.containsKey('date'), isFalse);
    expect(e.containsKey('rule'), isFalse);
    expect(e['omit'], ['LastGospel', 'Pax']);
    expect(e['agnusTer'], isTrue);
    expect(e['color'], 'white');
  });

  group('liturgical colour', () {
    String color(
      String winner,
      String title, {
      String week = 'Pent05',
      String? commune,
    }) => liturgicalColor({
      'winner': winner,
      'title': title,
      'week': week,
      'commune': ?commune,
    });

    test('seasons', () {
      expect(
        color('Tempora/Adv1-0', 'Dominica I Adventus', week: 'Adv1'),
        'violet',
      );
      expect(
        color('Tempora/Adv3-0', 'Dominica III Adventus', week: 'Adv3'),
        'rose',
      );
      expect(color('Tempora/Pent05-0', 'Dominica V Post Pentecosten'), 'green');
      expect(
        color('Tempora/Epi2-0', 'Dominica II post Epiphaniam', week: 'Epi2'),
        'green',
      );
      expect(
        color('Tempora/Pasc7-0', 'Dominica Pentecostes', week: 'Pasc7'),
        'red',
      );
      expect(color('Tempora/Pasc2-3', 'Feria Quarta', week: 'Pasc2'), 'white');
      expect(
        color(
          'Tempora/Quad6-5r',
          'Feria Sexta in Passione et Morte Domini',
          week: 'Quad6',
        ),
        'black',
      );
      expect(
        color(
          'Tempora/Pent01-0',
          'Dominica Sanctissimæ Trinitatis',
          week: 'Pent01',
        ),
        'white',
      );
    });

    test('saints by their Common, and by title', () {
      expect(
        color(
          'Sancti/01-20',
          'Ss. Fabiani et Sebastiani Martyrum',
          commune: 'Commune/C3',
        ),
        'red',
      );
      expect(
        color(
          'Sancti/02-10',
          'S. Scholasticæ Virginis',
          commune: 'Commune/C6a',
        ),
        'white',
      );
      expect(
        color(
          'Sancti/08-15',
          'In Assumptione Beatæ Mariæ Virginis',
          commune: 'Commune/C11',
        ),
        'white',
      );
      expect(
        color(
          'Sancti/12-27',
          'S. Joannis Apostoli et Evangelistæ',
          commune: 'Commune/C1',
        ),
        'white',
      );
      expect(
        color('Sancti/11-01', 'Omnium Sanctorum', commune: 'Commune/C3'),
        'white',
      );
      expect(color('Sancti/09-14', 'In Exaltatione Sanctæ Crucis'), 'red');
      expect(
        color('Sancti/06-28', 'In Vigilia Ss. Petri et Pauli Apostolorum'),
        'violet',
      );
    });
  });
}
