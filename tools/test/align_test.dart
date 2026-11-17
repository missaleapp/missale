import 'package:missale_tools/align.dart';
import 'package:missale_tools/do_parser.dart';
import 'package:test/test.dart';

Line t(String s, [Kind k = Kind.text]) => Line(k, s);

void main() {
  test('one line per sentence aligns one-to-one', () {
    final la = [
      t('Introíbo ad altáre Dei.', Kind.priest),
      t('Ad Deum, qui lætíficat juventútem meam.', Kind.server),
    ];
    final pt = [
      t('Eu irei até ao altar de Deus.', Kind.priest),
      t('Até Deus, que é a alegria da minha juventude.', Kind.server),
    ];
    expect(alignLines(la, pt, 1.1), [(1, 1), (1, 1)]);
  });

  test('a translation split in three is one bead', () {
    final latin =
        'Confíteor Deo omnipoténti, beátæ Maríæ semper Vírgini, beáto Michaéli Archángelo, '
        'beáto Joánni Baptístæ, sanctis Apóstolis Petro et Paulo, ómnibus Sanctis, et vobis, fratres: '
        'quia peccávi nimis cogitatióne, verbo et ópere: mea culpa, mea culpa, mea máxima culpa. '
        'Ideo precor beátam Maríam semper Vírginem, beátum Michaélem Archángelum, beátum Joánnem '
        'Baptístam, sanctos Apóstolos Petrum et Paulum, omnes Sanctos, et vos, fratres, oráre pro me ad '
        'Dóminum, Deum nostrum.';
    final la = [
      t(latin),
      t(
        'Misereátur tui omnípotens Deus, et, dimíssis peccátis tuis, perdúcat te ad vitam ætérnam.',
        Kind.server,
      ),
    ];
    final pt = [
      t(
        'Eu me confesso a Deus, todo-poderoso, à bem-aventurada sempre Virgem Maria, ao bem-aventurado '
        'S. Miguel Arcanjo, ao bem-aventurado S. João Baptista, aos Santos Apóstolos S. Pedro e S. Paulo, '
        'a todos os santos, e a vós, irmãos: que pequei muitas vezes por pensamentos, palavras e obras:',
      ),
      t('Por minha culpa, por minha culpa, por minha tão grande culpa.'),
      t(
        'Portanto, rogo à bem-aventurada sempre Virgem Maria, ao bem-aventurado S. Miguel Arcanjo, ao '
        'bem-aventurado S. João Baptista, aos Santos Apóstolos S. Pedro e S. Paulo, a todos os Santos e a '
        'vós, irmãos, que rogueis por mim a Deus, Nosso Senhor.',
      ),
      t(
        'Compadeça-se de ti o Senhor omnipotente; perdoe os teus pecados e te guie até à vida eterna.',
        Kind.server,
      ),
    ];
    expect(alignLines(la, pt, 1.1), [(1, 3), (1, 1)]);
  });

  test('inline rubrics do not count towards the length', () {
    expect(
      textLength(t('Pax ⟦Signat ter super Calicem⟧ tecum.')),
      'Pax  tecum.'.length,
    );
  });

  test('inline rubrics are marked, text alternatives are kept', () {
    expect(
      markInlineRubrics('meum (Percutit sibi pectus ter, dicens:) mea culpa'),
      'meum ⟦Percutit sibi pectus ter, dicens:⟧ mea culpa',
    );
    expect(
      markInlineRubrics('de mánibus tuis (vel meis) ad laudem'),
      'de mánibus tuis (vel meis) ad laudem',
    );
  });

  test('stray crosses and punctuation are normalized', () {
    expect(normalizeText('Por Ele +, com Ele'), 'Por Ele ✠, com Ele');
    expect(normalizeText('o celebrante diz::'), 'o celebrante diz:');
    expect(
      normalizeText('(Sacerdos secrete dicit :)'),
      '(Sacerdos secrete dicit:)',
    );
  });
}
