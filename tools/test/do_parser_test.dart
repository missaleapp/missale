import 'package:missale_tools/do_parser.dart';
import 'package:test/test.dart';

void main() {
  test('speaker prefixes are normalized per language', () {
    final la = parseLine('S. Introíbo ad altáre Dei.', speakerMaps['Latin']!)!;
    final en = parseLine(
      'S. To God who giveth joy to my youth.',
      speakerMaps['English']!,
    )!;
    expect(la.kind, Kind.priest);
    expect(en.kind, Kind.server);
    expect(parseLine('R. Amen.', speakerMaps['Latin']!)!.kind, Kind.response);
    expect(parseLine('r. T. Amén.', speakerMaps['Espanol']!)!.text, 'Amén.');
  });

  test('sign-of-the-cross markers become ✠', () {
    expect(
      normalizeText('In nómine Patris, + et Fílii'),
      'In nómine Patris, ✠ et Fílii',
    );
    expect(normalizeText('Inítium ++ sancti'), 'Inítium ✠ sancti');
    expect(normalizeText('a + b'), 'a ✠ b');
  });

  test('blocks, conditions and section conditions', () {
    const src = '''
&Vidiaquam

# Incipit
!rubric
v. text

!*D
!only for Requiem
!*&Introibo
S. psalm

!*S
# Incensatio
!incense
''';
    final secs = parseOrdo(src, 'Latin');
    expect(secs.map((s) => s.title), ['', 'Incipit', 'Incensatio']);
    expect(secs[0].blocks.single.lines.single.kind, Kind.include);
    expect(secs[1].blocks.map((b) => b.when), [null, 'D', '&Introibo']);
    expect(secs[2].when, 'S');
    expect(secs[2].blocks.single.when, 'S');
  });

  test('~ joins a line with the next; !&Hook lines are dropped', () {
    final secs = parseOrdo(
      '# X\nv. Creo en un solo Dios~\ny en Jesucristo.\n!&AgnusHook\n',
      'Espanol',
    );
    final lines = secs[1].blocks.single.lines;
    expect(lines.single.text, 'Creo en un solo Dios y en Jesucristo.');
  });

  test('a section condition covers only its first block', () {
    const src =
        '# Offertorium\nv. Suscipe\n\n!*S\n# Incensatio\nv. Incensum\n\nv. Lavabo\n';
    final secs = parseOrdo(src, 'Latin');
    expect(secs[2].when, 'S');
    expect(secs[2].blocks.map((b) => b.when), ['S', null]);
    expect(secs[2].blocks.last.lines.single.text, 'Lavabo');
  });

  test('stray markup is cleaned', () {
    expect(parseLine('v.Per Ipsum', speakerMaps['Latin']!)!.text, 'Per Ipsum');
    expect(
      normalizeText('N. et N. wait10 (Jungit manus)'),
      'N. et N. (Jungit manus)',
    );
  });

  test('one-line conditional keeps its text as a rubric', () {
    final secs = parseOrdo(
      '# X\n!*D In Missis Defunctorum: Requiescant.\n',
      'Latin',
    );
    final b = secs[1].blocks.single;
    expect(b.when, 'D');
    expect(b.lines.single.kind, Kind.rubric);
  });
}
