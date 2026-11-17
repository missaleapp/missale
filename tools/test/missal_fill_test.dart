import 'package:missale_tools/missal_fill.dart';
import 'package:missale_tools/missal_fixes.dart';
import 'package:missale_tools/model.dart';
import 'package:missale_tools/propers_import.dart';
import 'package:missale_tools/reading_fill.dart' show FillResult;
import 'package:test/test.dart';

/// A page of a hand missal, as `pdftotext -layout` gives it.
const _missal = '''
                                Septuagesima Sunday

GRADUAL - Psalm 9. 10-11, 19-20

ADJUTOR in opportunitatibus, in tribulatione: sperent
in te, qui noverunt te. V. Quoniam non in finem.

         [A helper in due time in tribulation: let them trust in Thee.
         V. For the poor man shall not be forgotten.]

TRACT - Psalm 129. 1-4
DE profundis clamavi ad te, Domine: Domine, exaudi
vocem meam.

         [Out of the depths I have cried to Thee, O Lord.]

SECRET

MUNERIBUS nostris, quaesumus, Domine, precibusque
susceptis: et caelestibus nos munda mysteriis.

         [Having received our offerings and prayers, we beseech Thee, O
         Lord, cleanse us by these heavenly mysteries. Through our Lord.]
''';

Block _block(List<Line> lines, {int? conclusion}) => Block(null)
  ..lines.addAll(lines)
  ..conclusion = conclusion;

void main() {
  looseTests();
  chantTests();
  fixTests();
  test('the missal reads as heading, Latin, translation', () {
    final e = parseMissal(_missal);
    expect(e.map((x) => x.heading), ['GRADUAL', 'TRACT', 'SECRET']);
    expect(e.first.latin, startsWith('ADJUTOR in opportunitatibus'));
    expect(e.first.translation, endsWith('shall not be forgotten.'));
    expect(e.last.translation, startsWith('Having received our offerings'));
  });

  test('texts are matched by their Latin and laid out like it', () {
    const per = [
      Line(Kind.text, 'Per Dóminum nostrum.'),
      Line(Kind.response, 'Amen.'),
    ];
    const through = [
      Line(Kind.text, 'Through Jesus Christ.'),
      Line(Kind.response, 'Amen.'),
    ];
    final latin = {
      'Tempora/Quadp1-0': ProperFile('Tempora/Quadp1-0')
        ..sections.addAll({
          'Graduale': _block(const [
            Line(Kind.rubric, 'Ps 9:10-11'),
            Line(
              Kind.text,
              'Adjútor in opportunitátibus, in tribulatióne: sperent in te, qui novérunt te.',
            ),
            Line(Kind.versicle, 'Quóniam non in finem.'),
            Line(Kind.rubric, 'Tractus'),
            Line(
              Kind.text,
              'De profúndis clamávi ad te, Dómine: Dómine, exáudi vocem meam.',
            ),
          ]),
          'Secreta': _block(const [
            Line(
              Kind.text,
              'Munéribus nostris, quǽsumus, Dómine, precibúsque suscéptis: et cœléstibus nos munda mystériis.',
            ),
            ...per,
          ], conclusion: 2),
        }),
    };
    final translated = <String, ProperFile>{};
    final r = fillFromMissal(
      'en',
      'Test Missal',
      parseMissal(_missal),
      latin,
      translated,
      {'Per Dominum': per},
      {'Per Dominum': through},
    );
    expect(r.filled, [
      'Tempora/Quadp1-0 [Graduale]',
      'Tempora/Quadp1-0 [Secreta]',
    ]);
    final s = translated['Tempora/Quadp1-0']!.sections;
    // The Gradual takes the Tract that follows it in the missal.
    expect(
      s['Graduale']!.lines.where((l) => l.kind.isSpoken).map((l) => l.text),
      [
        'A helper in due time in tribulation: let them trust in Thee.',
        'For the poor man shall not be forgotten.',
        'Out of the depths I have cried to Thee, O Lord.',
      ],
    );
    // The prayer ends with the translation's own full conclusion.
    expect(s['Secreta']!.lines.map((l) => l.text), [
      'Having received our offerings and prayers, we beseech Thee, O Lord, '
          'cleanse us by these heavenly mysteries.',
      'Through Jesus Christ.',
      'Amen.',
    ]);
    expect(s['Secreta']!.source, 'Test Missal');
  });
}

void looseTests() {
  const per = [
    Line(Kind.text, 'Per Dóminum nostrum.'),
    Line(Kind.response, 'Amen.'),
  ];
  const through = [
    Line(Kind.text, 'Through Jesus Christ.'),
    Line(Kind.response, 'Amen.'),
  ];
  MissalEntry entry(String latin, String english) =>
      MissalEntry('SECRET', latin, english);
  Map<String, ProperFile> latinFile(String id, String latin) => {
    id: ProperFile(id)
      ..sections['Secreta'] = (Block(null)
        ..lines.addAll([Line(Kind.text, latin), ...per])
        ..conclusion = 2),
  };

  test('a text whose opening the scan damaged is found by its whole Latin', () {
    final translated = <String, ProperFile>{};
    final r = fillFromMissal(
      'en',
      'Test',
      [
        // The first words are lost to the scan's debris.
        entry(
          'Wl nobis succúrrat humánitas: ut, qui natus de Vírgine, '
              'matris integritátem non mínuit, sed sacrávit.',
          'Let the humanity of Thine only-begotten Son succor us, O Lord.',
        ),
      ],
      latinFile(
        'Sancti/09-08',
        'Unigéniti tui, Dómine, nobis succúrrat humánitas: ut, qui natus de '
            'Vírgine, matris integritátem non minuit, sed sacrávit.',
      ),
      translated,
      {'Per Dominum': per},
      {'Per Dominum': through},
    );
    expect(r.filled, ['Sancti/09-08 [Secreta]']);
    expect(r.loose, hasLength(1));
  });

  test("a Saint's prayer does not fill a Common's (N.)", () {
    final translated = <String, ProperFile>{};
    final r = fillFromMissal(
      'en',
      'Test',
      [
        entry(
          'Deus, qui nos beáti Petri Confessóris tui ánnua solemnitáte lætíficas: '
              'concéde propítius; ut, cujus natalítia cólimus.',
          'O God, Who dost gladden us by the yearly feast of blessed Peter.',
        ),
      ],
      latinFile(
        'Commune/C5',
        'Deus, qui nos beáti N. Confessóris tui ánnua solemnitáte lætíficas: '
            'concéde propítius; ut, cujus natalítia cólimus.',
      ),
      translated,
      {'Per Dominum': per},
      {'Per Dominum': through},
    );
    expect(r.filled, isEmpty);
  });
}

void chantTests() {
  test("an Introit's leftovers: Paschaltide alleluias, references, Gloria", () {
    const missal = '''
INTROIT

JUSTUS ut palma florébit: sicut cedrus Líbani multiplicábitur: plantátus in domo Dómini, in átriis domus Dei nostri. Ps. Bonum est confitéri Dómino: et psállere nómini tuo, Altíssime.

         [The just shall flourish like the palm tree: he shall grow up like the cedar of Libanus: planted in the house of the Lord. (T.P. Alleluia, alleluia) Ps.,,. It is good to give praise to the Lord. F. Glory.]
''';
    final latin = {
      'Commune/C5': ProperFile('Commune/C5')
        ..sections['Introitus'] = _block(const [
          Line(Kind.rubric, 'Ps 91:13-14'),
          Line(
            Kind.text,
            'Justus ut palma florébit: sicut cedrus Líbani multiplicábitur: '
            'plantátus in domo Dómini, in átriis domus Dei nostri. '
            '⦅Allelúja, allelúja.⦆',
          ),
          Line(Kind.rubric, 'Ps 91:2'),
          Line(
            Kind.versicle,
            'Bonum est confitéri Dómino: et psállere nómini tuo, Altíssime.',
          ),
          Line(Kind.include, 'Gloria'),
          Line(Kind.text, 'Justus ut palma florébit.'),
        ]),
    };
    final translated = <String, ProperFile>{};
    fillFromMissal(
      'en',
      'Test',
      parseMissal(missal),
      latin,
      translated,
      {},
      {},
    );
    final lines = translated['Commune/C5']!.sections['Introitus']!.lines
        .where((l) => l.kind.isSpoken)
        .map((l) => l.text);
    expect(lines.first, endsWith('house of the Lord. ⦅Alleluia, alleluia.⦆'));
    expect(lines.elementAt(1), 'It is good to give praise to the Lord.');
  });

  test('a chant missing a verse, or cut at a page break, is held back', () {
    final latin = {
      'Sancti/03-24': ProperFile('Sancti/03-24')
        ..sections['Graduale'] = _block(const [
          Line(Kind.rubric, 'Ps 102:20'),
          Line(
            Kind.text,
            'Benedícite Dóminum, omnes Angeli ejus: poténtes virtúte, qui fácitis verbum ejus.',
          ),
          Line(Kind.text, 'Allelúja, allelúja.'),
          Line(Kind.rubric, 'Ps 102:21'),
          Line(
            Kind.text,
            'Benedícite Dómino, omnes virtútes ejus: ministri ejus, qui fácitis voluntátem ejus. Allelúja.',
          ),
        ]),
    };
    for (final english in [
      // The Alleluia verse is on the next page.
      'Bless the Lord all ye His Angels: you that are mighty in strength.',
      // All there, the last verse cut short.
      'Bless the Lord all ye His Angels: you that are mighty in strength. '
          'V. Alleluia, alleluia. V. Bless the Lord, all ye His hosts: ye',
    ]) {
      final translated = <String, ProperFile>{};
      final r = fillFromMissal(
        'en',
        'Test',
        [
          MissalEntry(
            'GRADUAL',
            'Benedícite Dóminum, omnes Angeli ejus: poténtes virtúte, qui '
                'fácitis verbum ejus. Allelúja, allelúja. Benedícite Dómino, '
                'omnes virtútes ejus: ministri ejus, qui fácitis voluntátem '
                'ejus. Allelúja.',
            english,
          ),
        ],
        latin,
        translated,
        {},
        {},
      );
      expect(r.filled, isEmpty, reason: english);
      expect(r.skipped.single, contains('could not be laid out'));
    }
  });

  test("a chant with another chant's verse is not used", () {
    // The Chrism Mass's Gradual: Pentecost XI's respond, its own verse.
    final latin = {
      'Tempora/Quad6-4m1': ProperFile('Tempora/Quad6-4m1')
        ..sections['Graduale'] = _block(const [
          Line(Kind.rubric, 'Ps 27:7-8'),
          Line(
            Kind.text,
            'In Deo sperávit cor meum, et adjútus sum. Et reflóruit caro mea: '
            'et ex voluntáte mea confitébor ei.',
          ),
          Line(
            Kind.versicle,
            'Dóminus fortitúdo plebis suæ: et protéctor salvatiónum Christi '
            'sui est.',
          ),
        ]),
    };
    final r = fillFromMissal(
      'en',
      'Test',
      [
        MissalEntry(
          'GRADUAL',
          'In Deo sperávit cor meum, et adjútus sum: et reflóruit caro mea, '
              'et ex voluntáte mea confitébor illi. Ad te, Dómine, clamávi: '
              'Deus meus, ne síleas, ne discédas a me.',
          'In God hath my heart confided, and I have been helped; and my '
              'flesh hath flourished again; and with my will I will give '
              'praise to Him. V. Unto Thee will I cry, O Lord: O my God, be '
              'not Thou silent; depart not from me.',
        ),
      ],
      latin,
      <String, ProperFile>{},
      {},
      {},
    );
    expect(r.filled, isEmpty);
  });
}

void fixTests() {
  test('corrections apply wherever their text is; unused ones are told', () {
    final unused = <String>[];
    final out = applyMissalFixes(
      [
        MissalEntry(
          'SECRET',
          'Munéribus',
          'their principality s strong',
          ocr: true,
        ),
        MissalEntry(
          'SECRET',
          'Munéribus',
          'their principality s weak',
          ocr: true,
        ),
      ],
      const [('principality s', 'principality is'), ('nowhere', 'here')],
      unused,
    );
    expect(out.map((e) => e.translation), [
      'their principality is strong',
      'their principality is weak',
    ]);
    expect(out.first.ocr, isTrue);
    expect(unused, ['nowhere']);
  });
  test('a block of rubrics alone fills only its own section', () {
    // The Chrism Mass's ceremony is one rubric; a Common's Collect that is
    // only "Oratio propria." has no spoken words either.
    final latin = {
      'Tempora/Quad6-4rm1': ProperFile('Tempora/Quad6-4rm1')
        ..sections['Prelude'] = _block(const [
          Line(Kind.rubric, 'Benedictio olei peragitur.'),
        ]),
      'Commune/C1': ProperFile('Commune/C1')
        ..sections['Oratio'] = _block(const [
          Line(Kind.rubric, 'Oratio propria.'),
        ]),
    };
    final translated = <String, ProperFile>{};
    final unused = <String>[];
    fillAssembled(
      'own',
      {
        'Tempora/Quad6-4rm1 [Prelude]': ['The oil is blessed.'],
      },
      latin,
      translated,
      const {},
      const {},
      const {},
      FillResult(),
      unused,
      ownRubrics: true,
    );
    expect(unused, isEmpty);
    expect(translated.keys, ['Tempora/Quad6-4rm1']);
    expect(
      translated['Tempora/Quad6-4rm1']!.sections['Prelude']!.lines.single.text,
      'The oil is blessed.',
    );
  });
}
