import 'package:missale_tools/german_missal.dart';
import 'package:missale_tools/german_missal_fill.dart';
import 'package:test/test.dart';

void main() {
  const latin = {'qui', 'sedes', 'domine', 'super', 'excita', 'potentiam'};
  const german = {'der', 'du', 'sitzest', 'herr', 'über', 'den', 'erwecke'};

  test('a line is cut where the Latin ends', () {
    expect(
      splitColumns(
        'Qui sedes, Domine, super Der du sitzest, o Herr,',
        latin,
        german,
      ),
      ('Qui sedes, Domine, super', 'Der du sitzest, o Herr,'),
    );
    // A word the Latin column broke stays on its side.
    expect(
      splitColumns('excita po- Erwecke, o Herr,', latin, german).$2,
      'Erwecke, o Herr,',
    );
    // The German's verse mark begins its column.
    expect(splitColumns('excita V. Erwecke', latin, german).$2, 'V. Erwecke');
  });

  test('a running head is taken off with its page number', () {
    expect(withoutHead(['64', 'Advent.', 'text'], 64), ['text']);
    expect(withoutHead(['Advent.', '65', 'text'], 65), ['text']);
    expect(withoutHead(['564 Dritte Messe.', 'text'], 564), ['text']);
    expect(withoutHead(['text', 'more'], 70), ['text', 'more']);
    // A book whose head is the number alone.
    expect(withoutHead(['64', 'erste', 'zweite'], 64, titled: false), [
      'erste',
      'zweite',
    ]);
  });

  group('the German mended', () {
    final repair = GermanRepair({
      'sie': 500,
      'sein': 2900,
      'fein': 2,
      'dass': 4000,
      'daß': 14,
      'teil': 150,
      'himmel': 300,
      'speise': 80,
      'alte': 30,
    });

    test('in today\'s spelling, its misreadings undone', () {
      expect(repair.word('fie'), 'sie');
      expect(repair.word('Theil'), 'Teil');
      expect(repair.word('daß'), 'dass');
      // A real word that is usually a misreading.
      expect(repair.word('fein'), 'sein');
    });

    test('a compound of known words is a word; anything else is not', () {
      expect(repair.word('Himmelsspeise'), 'Himmelsspeise');
      expect(repair.word('qxzzy'), isNull);
    });

    test('debris of the Latin column goes', () {
      final m = mendGerman('dass sie Dom... et fein', repair, {'et'});
      expect(m.text, 'dass sie sein');
      expect(m.unknown, isEmpty);
    });
  });

  group('the other book as witness of a damaged word', () {
    final repair = GermanRepair({
      'qualen': 20,
      'himmel': 300,
      'feuer': 90,
      'lampen': 15,
    });

    test('takes a word one letter off', () {
      expect(closestWord('Dualen', 'die Qualen', repair), 'qualen');
    });

    test('takes two letters only where Fraktur confuses them', () {
      expect(closestWord('neuere', 'das Feuer', repair), isNull);
    });

    test('leaves another form of a word, and a short fragment', () {
      expect(closestWord('Himmeln', 'im Himmel', repair), isNull);
      expect(closestWord('Lam', 'die Lampen', repair), isNull);
    });
  });

  test('an elided word stands as it is', () {
    final m = mendGerman("Neig' dich", GermanRepair({'dich': 9}), const {});
    expect(m.unknown, isEmpty);
    expect(m.text, "Neig' dich");
  });

  test('a book printing references after the verse', () {
    expect(
      versesByReference(
        'Tauet, ihr Himmel! Isai. 45, 8. Du hast gesegnet. Ps. 84, 2. '
        'Ehre sei dem Vater.',
        3,
        true,
      ),
      ['Tauet, ihr Himmel!', 'Du hast gesegnet.', 'Tauet, ihr Himmel!'],
    );
    expect(
      versesByReference(
        'Saget zu den Kleinmütigen. Isai. 35, 4. In der österlichen Zeit '
        'wird: Alleluja! beigefügt.',
        1,
        false,
      ),
      ['Saget zu den Kleinmütigen.'],
    );
  });

  test('a chant is laid out in its verses', () {
    expect(
      chantVerses(
        'Pf. 79, 2. Der du sitzest. V. Lenker Israels. Allel.',
        2,
        false,
      ),
      ['Der du sitzest.', 'Lenker Israels. Alleluja.'],
    );
    expect(
      chantVerses(
        'Ps. 18, 2. Eins. Ps. 18, 3. Zwei. Ehre sei dem V...',
        3,
        true,
      ),
      ['Eins.', 'Zwei.', 'Eins.'],
    );
    expect(chantVerses('Eins.', 2, false), isNull);
  });

  test('God\'s pronouns are capitalized as this missal capitalizes them', () {
    expect(
      capitalsAs('O Gott, der Du lebst', 'Gott, der du deine Gnade gibst'),
      'Gott, der Du Deine Gnade gibst',
    );
    // A book that capitalizes all God's words, where ours does not.
    expect(
      capitalsAs(
        'Kommt zu mir, spricht der Herr',
        'Kommt zu Mir, spricht der Herr',
      ),
      'Kommt zu mir, spricht der Herr',
    );
    // A text that also speaks to a person is left as it is.
    expect(capitalsAs('Du segnest dich', 'du segnest dich'), 'du segnest dich');
  });

  test('a Communion printed without a heading follows the Secret', () {
    final pairs = splitPrayers([
      Pair(
        Part.secret,
        1,
        'Munera tibi. Per Dominum.',
        'Wir bringen dir die Gaben. Durch Jes. Christum. '
            'Euch aber, meinen Freunden, sage ich: Fürchtet euch nicht.',
      ),
    ]);
    expect(pairs.map((p) => p.part), [Part.communion, Part.secret]);
    expect(pairs.first.latin, isEmpty);
    expect(pairs.first.german, startsWith('Euch aber'));
    expect(pairs.last.german, 'Wir bringen dir die Gaben');
  });
}
