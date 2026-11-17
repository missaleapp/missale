import 'package:missale_tools/bible.dart';
import 'package:missale_tools/holy_week.dart';
import 'package:missale_tools/model.dart';
import 'package:missale_tools/propers_import.dart' show ProperFile;
import 'package:test/test.dart';

Bible _bible() {
  final latin = Bible('L', {
    'GEN': {
      1: {
        1: 'In principio creavit Deus caelum et terram.',
        2: 'Terra autem erat inanis et vacua, et tenebrae erant.',
        3: 'Dixitque Deus: Fiat lux. Et facta est lux.',
      },
    },
  });
  return Bible('G', {
    'GEN': {
      1: {
        1: 'Im Anfange schuf Gott.',
        2: 'Die Erde war wüste.',
        3: 'Es werde Licht.',
      },
    },
  }, latin: latin);
}

void main() {
  test('a reading on one line takes the verses from its first to its last', () {
    final text = readingFromBible(
      'In princípio creávit Deus cælum et terram. Terra autem erat inánis et '
      'vácua, et ténebræ erant. Dixítque Deus: Fiat lux. Et facta est lux.',
      parseReference('Gen 1:1-3')!,
      _bible(),
    );
    expect(text, 'Im Anfange schuf Gott. Die Erde war wüste. Es werde Licht.');
  });

  test('every line needs its German; a missing one is reported', () {
    final latin = {
      'Tempora/Quad6-5r': ProperFile('Tempora/Quad6-5r')
        ..sections['Prelude'] = (Block(null)
          ..lines.addAll(const [
            Line(Kind.rubric, 'Altare nudum sit.'),
            Line(Kind.versicle, 'Oremus.'),
            Line(Kind.separator, ''),
          ])),
    };
    final r = holyWeekTexts(
      {'Altare nudum sit.': 'Der Altar sei entblößt.'},
      latin,
      const {},
      null,
    );
    expect(r.texts['Tempora/Quad6-5r [Prelude]'], [
      'Der Altar sei entblößt.',
      'Oremus.',
    ]);
    expect(r.missing, {'Oremus.'});
  });
}
