import 'package:missale_tools/chant_svg.dart';
import 'package:missale_tools/chant_import.dart';
import 'package:missale_tools/gregobase.dart';
import 'package:test/test.dart';

/// Two staves (four long rects each), a note on each, a word under each,
/// as dvisvgm draws a score: glyphs `<use>`d from `<defs>`.
const _page = """<svg viewBox='0 0 100 100'><defs>
<path id='g2-1' d='M0 0H2V-2H0Z'/>
<path id='g0-5' d='M0 0H3V-5H0Z'/>
<use id='g3-5' xlink:href='#g0-5' transform='scale(.5)'/>
</defs>
<rect x='0' y='10' height='.4' width='90'/><rect x='0' y='15' height='.4' width='90'/>
<rect x='0' y='20' height='.4' width='90'/><rect x='0' y='25' height='.4' width='90'/>
<rect x='0' y='50' height='.4' width='90'/><rect x='0' y='55' height='.4' width='90'/>
<rect x='0' y='60' height='.4' width='90'/><rect x='0' y='65' height='.4' width='90'/>
<use x='10' y='15' xlink:href='#g2-1'/><use x='20' y='20' xlink:href='#g2-1'/>
<use x='89' y='25' xlink:href='#g2-1'/>
<use x='10' y='33' xlink:href='#g3-5'/>
<use x='10' y='55' xlink:href='#g2-1'/><use x='30' y='60' xlink:href='#g2-1'/>
<use x='10' y='73' xlink:href='#g3-5'/>
</svg>""";

void main() {
  test('the Vatican notation drops the Solesmes rhythmic signs only', () {
    expect(
      withoutRhythmicSigns("Ký(df!gh)ri(gf)e(ed..) *(fvDC'd) e(kv.jkh.1ixgh_)"),
      'Ký(df!gh)ri(gf)e(ed) *(fvDCd) e(kvjkhixgh)',
    );
    // What the brackets hold is not a sign: a spacing, a brace, a text.
    expect(
      withoutRhythmicSigns(
        "te,(ghi!jvIHG./[-0.5]hie'//fvE'DC.) a(f[uh:l-0.5mm]g[alt:Hic genuflectitur.]h.)",
      ),
      'te,(ghi!jvIHG/[-0.5]hie//fvEDC) a(f[uh:l-0.5mm]g[alt:Hic genuflectitur.]h)',
    );
  });

  test('a score is split into its systems; the custos keeps a margin', () {
    final s = prepareChantSvg(_page);
    expect(s.systems, hasLength(2));
    // Each band holds its staff and its words; the second starts in the gap.
    final (top1, h1) = s.systems[0];
    final (top2, _) = s.systems[1];
    expect(top1, 0);
    expect(top1 + h1, closeTo(top2, .01));
    expect(top2, greaterThan(33 - 10)); // below the first line's words
    // The last note (x 89, 2 wide) ends at 91: the width leaves room after it.
    expect(s.width, greaterThan(91));
    expect(s.svg, contains("fill='currentColor'"));
  });

  test('scores share their glyphs: each outline once, by a short id', () {
    final table = GlyphTable();
    final a = table.share(prepareChantSvg(_page).svg);
    final b = table.share(prepareChantSvg(_page).svg);
    expect(table.elements, hasLength(3)); // two outlines, one scaled use
    expect(a, b);
    expect(a, isNot(contains('<defs>')));
    expect(a, isNot(contains('g2-1')));
    // A glyph without an outline is left out and reported.
    final missing = <String>[];
    table.share(
      _page.replaceFirst(
        "</svg>",
        "<use x='1' y='1' xlink:href='#g9-9'/></svg>",
      ),
      missing.add,
    );
    expect(missing, ['g9-9']);
  });

  test('GregoBase rows are read from the SQL dump', () {
    const sql = r"""
INSERT INTO `gregobase_sources` (`id`, `year`, `period`, `editor`, `title`, `description`, `caption`, `pages`, `urls`) VALUES
(3, 1908, NULL, 'Vatican', 'Graduale Romanum', '', '', NULL, NULL);
INSERT INTO `gregobase_chants` (`id`, `cantusid`, `version`, `incipit`, `initial`, `office-part`, `mode`, `mode_var`, `transcriber`, `commentary`, `headers`, `gabc`, `gabc_verses`, `tex_verses`, `remarks`, `copyrighted`, `duplicateof`) VALUES
(3466, NULL, 'Vatican', 'Asperges me', 1, 'an', '7', NULL, 'A. H.', NULL, NULL, '"(c2) AS(cd)PÉR(fvED)GES(ef) me,(g) *(,) it\'s"', NULL, NULL, NULL, 0, NULL),
(9, NULL, 'Vatican', 'Copy', 1, 'an', '7', NULL, NULL, NULL, NULL, '""', NULL, NULL, NULL, 0, 3466);
INSERT INTO `gregobase_chant_sources` (`chant_id`, `source`, `page`, `sequence`, `extent`) VALUES
(3466, 3, '1*', 1, 1);
""";
    final base = readGregoBase(sql);
    expect(base.keys, [3466]); // the duplicate left out
    final c = base[3466]!;
    expect(c.gabc, "(c2) AS(cd)PÉR(fvED)GES(ef) me,(g) *(,) it's");
    expect(c.vatican, isTrue);
    expect('${c.sources.single}', 'Graduale Romanum (1908), p. 1*');
  });

  test('a hymn keeps its further stanzas, each on a new line', () {
    expect(
      withVerses('A(f)men.(f.) (::)', '2. Qui(e) dí(f)\n3. Tu(e) se(f)'),
      'A(f)men.(f.) (::) (z)\n2. Qui(e) dí(f) (::) (z)\n3. Tu(e) se(f)',
    );
    // A stanza that ends with its own line break keeps it.
    expect(
      withVerses('R/. At(c)(::) ( Z-)', '2. Déx(e)'),
      'R/. At(c)(::) ( Z-)\n2. Déx(e)',
    );
    expect(withVerses('A(f)', ''), 'A(f)');
  });

  test('shared glyphs keep their outlines (checked against the page)', () {
    final table = GlyphTable();
    for (var i = 0; i < 2; i++) {
      final shared = table.share(prepareChantSvg(_page).svg);
      expect(sharedGlyphErrors(_page, shared, table.elements), isEmpty);
    }
    // A glyph pointed at another outline is found.
    final shared = table.share(prepareChantSvg(_page).svg);
    final swapped = shared.replaceFirst(
      RegExp(r"<use x='10' y='33' xlink:href='#[^']+'"),
      "<use x='10' y='33' xlink:href='#${table.elements.keys.first}'",
    );
    expect(sharedGlyphErrors(_page, swapped, table.elements), ['10,33']);
  });

  test(
    'a label over a staff goes with it; words, however close, with theirs',
    () {
      // A label (another font) just over the second staff (50 to 65), below
      // the first line's words (y 33).
      final label = prepareChantSvg(
        _page
            .replaceFirst(
              '</defs>',
              "<use id='g4-5' xlink:href='#g0-5' transform='scale(.5)'/></defs>",
            )
            .replaceFirst(
              '</svg>',
              "<use x='40' y='49' xlink:href='#g4-5'/></svg>",
            ),
      );
      final (top2, _) = label.systems[1];
      // Bands start at the score's top, 8 (the first staff, 10, less 2).
      expect(top2, lessThan(49 - 2.5 - 8)); // its ink (2.5 high) in the band
      expect(top2, greaterThan(33 - 8));
      // Words of the first line, low enough to be just over the second staff
      // (lines set close), stay in the first band, and so does a tall initial.
      final close = prepareChantSvg(
        _page
            .replaceFirst(
              "y='33' xlink:href='#g3-5'",
              "y='48' xlink:href='#g3-5'",
            )
            .replaceFirst(
              '</svg>',
              "<use x='0' y='48' xlink:href='#g0-5'/></svg>",
            ),
      );
      final (t, h) = close.systems[0];
      expect(t + h, greaterThanOrEqualTo(48 - 8));
    },
  );

  test(
    'section openings in capitals are set in lower case after the first word',
    () {
      expect(
        withoutSectionCapitals(
          '(c4) <alt>Schola</alt>CHris(f)tus(g) (::) <alt>Choir</alt>EX(f)áu(g)di,(h) '
          'ECclé(f)si(g)ae(h) REx(f) AMEN(g) <sp>R/</sp>.(h) Tu(f)',
        ),
        '(c4) <alt>Schola</alt>CHris(f)tus(g) (::) <alt>Choir</alt>Ex(f)áu(g)di,(h) '
        'Ecclé(f)si(g)ae(h) Rex(f) AMEN(g) <sp>R/</sp>.(h) Tu(f)',
      );
    },
  );

  test('a score is stored compact: rects and glyphs as steps', () {
    final table = GlyphTable();
    final shared = table.share(prepareChantSvg(_page).svg);
    final lines = compactScore(shared).split('\n');
    expect(lines.first, '-2.00 8.00 97.00 67.00'); // the viewBox
    // Eight staff lines, then the glyphs: the first at x 10, y 15.
    expect(lines[1], '0 1000 9000 40');
    expect(lines[2], '0 500 9000 40');
    expect(lines[9], '');
    expect(lines[10], 'a 1000 1500');
    expect(lines[11], 'a 1000 500'); // the next, 10 right and 5 down
    expect(
      () => compactScore("<svg viewBox='0 0 1 1'><path d='M0 0'/></svg>"),
      throwsFormatException,
    );
  });

  test('a line does not repeat the clef in force; breaks keep their custos', () {
    expect(
      withoutRepeatedClefs(
        '(c4) RO(f)rá(gh)te(h.) (::) (Z-)\n(c4) 1. Ne(f) (::) (Z-)\n(c3) 2. Pec(f) (c4) et(g)',
      ),
      '(c4) RO(f)rá(gh)te(h.) (::) (Z)\n1. Ne(f) (::) (Z)\n(c3) 2. Pec(f) (c4) et(g)',
    );
  });

  test(
    'the Pope named "N."; the initial alone, the word goes on in lower case',
    () {
      expect(
        withoutSectionCapitals('(c4) A(f)Dé(ff)ste(c) fi(f)dé(ge)les,(c.)'),
        '(c4) A(f)dé(ff)ste(c) fi(f)dé(ge)les,(c.)',
      );
    },
  );
}
