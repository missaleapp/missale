import 'package:missale_tools/litany.dart';
import 'package:test/test.dart';

void main() {
  test('Latin syllables as the chant books divide them', () {
    final cases = {
      'Sancte': 'San-cte',
      'Baptísta': 'Ba-ptí-sta',
      'Archángeli': 'Ar-chán-ge-li',
      'Kýrie': 'Ký-ri-e',
      'eléison': 'e-lé-i-son',
      'exáudi': 'ex-áu-di',
      'Matthǽe': 'Mat-thǽ-e',
      'Joánnes': 'Jo-án-nes',
      'Míchaël': 'Mí-cha-ël',
      'Hierónyme': 'Hi-e-ró-ny-me',
      'Omnes': 'O-mnes',
      'Agnus': 'A-gnus',
      'propinquórum': 'pro-pin-quó-rum',
      'pœniténtiam': 'pœ-ni-tén-ti-am',
      'Fabiáne': 'Fa-bi-á-ne',
      'audi': 'au-di',
      'Deus,': 'De-us,',
    };
    cases.forEach((w, s) => expect(latinSyllables(w).join('-'), s, reason: w));
  });

  test('the accent: as marked, else the Latin rule', () {
    expect(accentOf(['Pe', 'tre']), 0);
    expect(accentOf(['A', 'ga', 'tha']), 0);
    expect(accentOf(['Ma', 'rí', 'a']), 1);
    expect(accentOf(['nos']), isNull);
  });

  test('invocations sung as the Liber notates its examples', () {
    final g = litanyGabc('''
Pater de cælis, Deus, miserére nobis.
Sancta María, ora pro nobis.
Omnes sancti Ángeli et Archángeli, oráte pro nobis.
Propítius esto, parce nobis, Dómine.
Peccatóres, te rogámus, audi nos.
Agnus Dei, qui tollis peccáta mundi, parce nobis, Dómine.''');
    final lines = g.split('\n');
    expect(
      lines,
      contains(
        'San(h)cta(h) Ma(h)rí(i)a,(g.) (,) o(g)ra(f) pro(g) no(h)bis.(h.) (::)',
      ),
    );
    expect(
      lines,
      contains(
        'O(h)mnes(h) san(h)cti(h) Án(h)ge(h)li(h) et(h) Ar(h)chán(i)ge(g)li,(g.) '
        '(,) o(g)rá(g)te(f) pro(g) no(h)bis.(h.) (::)',
      ),
    );
    expect(
      lines,
      contains(
        'Pro(h)pí(h)ti(g)us(f) e(hi)sto,(i.) (,) par(g)ce(h) no(f)bis,(e) '
        'Dó(f)mi(e)ne.(d.) (::)',
      ),
    );
    expect(
      lines,
      contains(
        'Pec(h)ca(g)tó(ij)res,(j.) (,) te(h) ro(g)gá(f)mus,(e) au(f)di(g) '
        'nos.(h.) (::)',
      ),
    );
    expect(
      () => litanyGabc('Pater de cælis\nSancte Nemo, canta.\nAgnus Dei'),
      throwsFormatException,
    );
  });
}
