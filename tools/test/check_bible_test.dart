import 'package:test/test.dart';

import '../bin/check_bible.dart';

void main() {
  test('Latin is compared without accents, diphthongs or small words', () {
    expect(
      latinWords('Cœli enárrant glóriam Dei: et ópera mánuum ejus.'),
      containsAll(['celi', 'enarrant', 'gloriam', 'opera', 'manuum']),
    );
    expect(latinWords('qui tua non sunt ⦅Allelúja⦆'), isEmpty);
  });

  test('German is compared by its first letters, without small words', () {
    final a = germanStems('Der Gerechte freut sich im Herrn');
    final b = germanStems('Der Gerechte erfreut sich in dem Herrn');
    expect(a.intersection(b), containsAll(['rech', 'herr']));
    expect(germanStems('seine deine meine'), isEmpty);
    // "ge-" comes off a participle.
    expect(germanStems('gesalbt'), germanStems('salbte'));
  });
}
