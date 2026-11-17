import 'dart:io';

import 'package:missale_tools/do_parser.dart';
import 'package:missale_tools/model.dart';
import 'package:missale_tools/orthography.dart';
import 'package:missale_tools/propers_import.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  englishTests();
  sameLatinTests();
  spellingTests();
  test('an excluded line hashes alike as DO writes it and as the app stores it', () {
    // The hashes in tools/data/excluded/ were made from the stored lines: the
    // markup, accents, alleluias and one-letter words make no difference.
    expect(
      lineHash('Oh Dios, que consagraste (Aleluya.) el día ⟦se inclina⟧ y ÉL.'),
      lineHash('oh dios que consagraste ⦅Aleluya.⦆ el dia el'),
    );
    expect(lineHash('oh dios que consagraste el dia el'), '543fc25a7362acb0');
    // An unsigned hash, even where the 64-bit sum is negative as a signed int.
    expect(
      lineHash(
        'Haz, Señor, te rogamos, que esta hostia nos purifique de todos nuestros '
        'pecados, y santifique los cuerpos y almas de tus siervos, para celebrar '
        'dignamente este sacrificio.',
      ),
      'c3af14ae87de3089',
    );
  });
  test('Mass sections, not the Office ones of the Commons', () {
    for (final s in [
      'Introitus',
      'Oratio',
      'GradualeP',
      'Tractus',
      'LectioL3',
      'Commemoratio Oratio',
      'Oratio 2 loco',
    ]) {
      expect(isMassSection(s), isTrue, reason: s);
    }
    for (final s in [
      'Lectio1',
      'Lectio Prima',
      'Oratio Completorium',
      'Oratio 21',
      'Ant 1',
      'Rank',
      'Officium',
    ]) {
      expect(isMassSection(s), isFalse, reason: s);
    }
  });

  test('conclusions lose the red-initial marker and become one line', () {
    final c = conclusions(
      '[Per Dominum]\nr. Por Nosso Senhor,\npor todos os séculos.\n\n[Qui vivis]\nr. Qui vivis.\nR. Amen.\n',
      'Portugues',
    );
    expect(c['Per Dominum']!.map((l) => (l.kind, l.text)), [
      (Kind.text, 'Por Nosso Senhor, por todos os séculos.'),
    ]);
    expect(c['Qui vivis']!.map((l) => l.kind), [Kind.text, Kind.response]);
  });

  group('parseProper', () {
    final prayers = {
      'Per Dominum': [
        const Line(Kind.text, 'Per Dóminum.'),
        const Line(Kind.response, 'Amen.'),
      ],
    };
    List<(Kind, String)> parse(String text, [List<String>? unknown]) => [
      for (final l in parseProper(
        text,
        'Latin',
        prayers,
        (m) => unknown?.add(m),
      ).lines)
        (l.kind, l.text),
    ];

    test('expands conclusions, also misspelt ones', () {
      expect(parse('Deus, qui...\n\$Per Dominum.'), [
        (Kind.text, 'Deus, qui...'),
        (Kind.text, 'Per Dóminum.'),
        (Kind.response, 'Amen.'),
      ]);
      expect(parse(r'$Per Dominium'), hasLength(2));
      final unknown = <String>[];
      parse(r'$Nescio', unknown);
      expect(unknown, ['Nescio']);
    });

    test('marks the Paschaltide alleluias apart from inline rubrics', () {
      expect(parse('Gaudeámus, (Allelúja, allelúja.)'), [
        (Kind.text, 'Gaudeámus, ⦅Allelúja, allelúja.⦆'),
      ]);
      expect(
        parse('Alegrai-vos (T. P. Aleluia.)').single.$2,
        'Alegrai-vos ⦅Aleluia.⦆',
      );
      expect(
        parse('Ecce (Hic genuflectitur) Dóminus').single.$2,
        'Ecce ⟦Hic genuflectitur⟧ Dóminus',
      );
    });

    test('citations, verses, Gloria Patri and literal parentheses', () {
      expect(
        parse(
          '!Ps 24:1-3\nAd te levávi\nV.Dóminus\n&Gloria\nvidéte ((ait)) illos',
        ),
        [
          (Kind.rubric, 'Ps 24:1-3'),
          (Kind.text, 'Ad te levávi'),
          (Kind.versicle, 'Dóminus'),
          (Kind.include, 'Gloria'),
          (Kind.text, 'vidéte (ait) illos'),
        ],
      );
    });
  });

  final www = p.join('..', '.cache', 'divinum-officium', 'web', 'www');
  group(
    'DO Propers',
    skip: !Directory(www).existsSync() ? 'no DO checkout in .cache' : null,
    () {
      late final PropersImport result = importPropers(
        www,
        ids: [
          'Tempora/Adv1-0',
          'Tempora/Pasc0-0',
          'Sancti/12-04',
          'Commune/C4a',
        ],
      );
      ProperFile file(String lang, String id) => result.files[lang]![id]!;
      String first(String lang, String id, String section) => file(
        lang,
        id,
      ).sections[section]!.lines.firstWhere((l) => l.kind.isSpoken).text;

      test('the 1st Sunday of Advent', () {
        final f = file('la', 'Tempora/Adv1-0');
        expect(f.title, 'Dominica I Adventus');
        expect(f.rank, ['', 'Semiduplex', '6.9']);
        expect(
          first('la', 'Tempora/Adv1-0', 'Introitus'),
          startsWith('Ad te levávi'),
        );
        expect(
          first('la', 'Tempora/Adv1-0', 'Oratio'),
          startsWith('Excita, quǽsumus'),
        );
        expect(
          f.sections.keys,
          containsAll([
            'Lectio',
            'Graduale',
            'Evangelium',
            'Offertorium',
            'Secreta',
            'Communio',
            'Postcommunio',
          ]),
        );
        // Copies of English in the Spanish Communicantes are noted, not errors.
        expect(result.warnings.where((w) => !w.contains('left out')), isEmpty);
      });

      test('Easter: the Sequence, Credo and Paschal preface', () {
        final f = file('la', 'Tempora/Pasc0-0');
        expect(f.sections.keys, contains('Sequentia'));
        expect(f.rule, containsAll(['Sequentia', 'Credo', 'Prefatio=Pasch']));
        expect(first('pt', 'Tempora/Pasc0-0', 'Sequentia'), contains('Pascal'));
      });

      test('a Saint: the proper Collect, the rest from the Common', () {
        final f = file('la', 'Sancti/12-04');
        expect(f.rank!.last, 'vide C4a');
        expect(f.sections.keys, isNot(contains('Secreta')));
        expect(file('la', 'Commune/C4a').sections.keys, contains('Secreta'));
        expect(
          first('la', 'Sancti/12-04', 'Oratio'),
          contains('Petrum Chrysólogum'),
        );
        expect(
          first('pt', 'Sancti/12-04', 'Oratio'),
          isNot(first('pt', 'Commune/C4a', 'Oratio')),
        );
      });

      test(
        'translations carry their sentence alignment; metadata only in Latin',
        () {
          expect(file('en', 'Tempora/Adv1-0').sections['Oratio']!.align, [
            (1, 1), // the prayer
            (1, 1), // its conclusion
            (1, 1), // Amen
          ]);
          expect(file('en', 'Tempora/Adv1-0').rank, isNull);
        },
      );
    },
  );
}

void englishTests() {
  test('a Portuguese or Spanish text in English is recognised', () {
    expect(
      looksEnglish(
        'O God, the strength of all them that put their trust in thee, '
        'mercifully accept our prayers.',
      ),
      isTrue,
    );
    expect(
      looksEnglish(
        'Ó Deus, fortaleza dos que em Vós esperam, atendei propício às '
        'nossas súplicas.',
      ),
      isFalse,
    );
    expect(
      looksEnglish(
        'Oh Dios, fortaleza de los que en ti esperan, atiende propicio '
        'nuestras súplicas.',
      ),
      isFalse,
    );
  });

  test('# heads a part of a long liturgy', () {
    final b = parseProper('#Benedictio Palmorum\n!Rubric', 'Latin', {}, (_) {});
    expect(b.lines.first.kind, Kind.heading);
    expect(b.lines.first.text, 'Benedictio Palmorum');
  });
}

void sameLatinTests() {
  test("a section takes the translation's own text of the same Latin", () {
    Block block(List<Line> lines, {String? source}) => Block(null)
      ..lines.addAll(lines)
      ..source = source;
    const salve = Line(Kind.text, 'Salve, sancta parens.');
    final latin = {
      'Commune/C10': ProperFile('Commune/C10')
        ..sections['Introitus'] = block([salve])
        ..sections['Oratio'] = block([const Line(Kind.text, 'Concéde nos.')]),
      'Commune/C11': ProperFile('Commune/C11')
        ..sections['Introitus'] = block([salve])
        ..sections['Oratio'] = block([const Line(Kind.text, 'Concéde nos.')]),
    };
    final pt = {
      'Commune/C11': ProperFile('Commune/C11')
        ..sections['Introitus'] = block([
          const Line(Kind.text, 'Salve, ó Santa Maria.'),
        ])
        // Filled from another source: not DO's own, not copied.
        ..sections['Oratio'] = block([
          const Line(Kind.text, 'Concedei.'),
        ], source: 'Some missal'),
    };
    final filled = fillFromSameLatin(latin, pt);
    expect(filled, ['Commune/C10 [Introitus] ← Commune/C11 [Introitus]']);
    expect(
      pt['Commune/C10']!.sections['Introitus']!.lines.single.text,
      'Salve, ó Santa Maria.',
    );
    expect(pt['Commune/C10']!.sections['Oratio'], isNull);
  });
}

void spellingTests() {
  test('Portuguese in Brazilian spelling', () {
    expect(
      brazilianSpelling(
        'A vossa protecção, no baptismo, há-de vir connosco; celebrámos o Unigénito.',
      ),
      'A vossa proteção, no batismo, há de vir conosco; celebramos o Unigênito.',
    );
    // What Brazil still writes with the consonant stays.
    expect(
      brazilianSpelling('corrupção, aspecto, recepção'),
      'corrupção, aspecto, recepção',
    );
  });
}
