import 'package:missale_tools/do_parser.dart';
import 'package:missale_tools/do_source.dart';
import 'package:missale_tools/french.dart';
import 'package:test/test.dart';

void main() {
  test('the readings\' Latin titles in French', () {
    expect(
      frenchLine('Sequéntia ✠ sancti Evangélii secúndum Lucam.'),
      'Suite ✠ du saint Évangile selon saint Luc.',
    );
    expect(
      frenchLine('Sequéntia Sancti evangélii secúndum Joánnem'),
      'Suite ✠ du saint Évangile selon saint Jean.',
    );
    expect(
      frenchLine('Léctio Epístolæ beáti Pauli Apóstoli ad Hebrǽos.'),
      'Lecture de l’Épître de saint Paul Apôtre aux Hébreux.',
    );
    expect(
      frenchLine('Lectio prima Sancti Pauli apóstoli ad Thessalonicénses.'),
      'Lecture de la première Épître de saint Paul Apôtre aux Thessaloniciens.',
    );
    expect(frenchLine('Léctio Isaíæ Prophétæ.'), 'Lecture du prophète Isaïe.');
    expect(
      frenchLine('Léctio libri Sapiéntiæ'),
      'Lecture du livre de la Sagesse.',
    );
    expect(
      frenchLine('Léctio Actuum Apostolórum.'),
      'Lecture des Actes des Apôtres.',
    );
    expect(frenchLine('Oratio super populum'), 'Oraison sur le peuple');
    expect(frenchLine('Pro Judæis'), 'Pour les Juifs'); // a Holy Week rubric
    // Not a title, or an unknown book: left alone.
    expect(frenchLine('Seigneur, ayez pitié.'), isNull);
    expect(frenchLine('Léctio libri Ignoti'), isNull);
  });

  test('French punctuation', () {
    String t(String s) => frenchTypography(s).replaceAll(' ', '_');
    expect(t('en disant:'), 'en disant_:');
    expect(t('Seigneur ; et'), 'Seigneur_; et');
    expect(t('« Louange »'), '«_Louange_»');
    expect(t('⟦en disant:⟧ vos'), '⟦en disant_:⟧ vos');
    expect(t('Ps 91:13'), 'Ps 91:13'); // a reference
  });

  test('DO markup the French uses: !x!, ligatures, HTML', () {
    final fr = speakerMaps['Francais']!;
    final x = parseLine('!x!M. Que le Dieu tout-puissant', fr)!;
    expect(x.kind, Kind.server);
    expect(x.text, 'Que le Dieu tout-puissant');
    expect(parseLine('!x!!Le prêtre répond :', fr)!.kind, Kind.rubric);
    expect(normalizeText('gloriﬁons'), 'glorifions');
    expect(normalizeText('G<em>loire</em> à Dieu'), 'Gloire à Dieu');
    expect(normalizeText('SÜNDEN&period;'), 'SÜNDEN.');
    expect(normalizeText('qu&#509;sumus'), 'quǽsumus');
  });

  test('this missal\'s own sections replace DO\'s of the same name', () {
    const base = '[A]\nv. one\n\n[B]\nv. English\n\n[C]\nv. three\n';
    const own = '[B]\nv. Deutsch\n\n[D]\nv. new\n';
    final out = overlaySections(base, own);
    expect(out, contains('v. one'));
    expect(out, contains('v. Deutsch'));
    expect(out, isNot(contains('English')));
    expect(out, contains('v. three'));
    expect(out, contains('[D]\nv. new'));
    expect(out.indexOf('[B]'), lessThan(out.indexOf('[C]')));
  });

  test("the French Ordinary is this missal's, in place of DO's", () {
    // A file without [Section]s replaces DO's whole.
    final ordo = readDo(
      '../.cache/divinum-officium/web/www',
      'missa/Francais/Ordo/Ordo.txt',
    );
    if (ordo == null) return; // no DO checkout
    expect(ordo, contains('Je m’approcherai de l’autel de Dieu.'));
    expect(ordo, isNot(contains("J'entrerai à l'autel de Dieu")));
    final prayers = readDo(
      '../.cache/divinum-officium/web/www',
      'missa/Francais/Ordo/Prayers.txt',
    )!;
    expect(prayers, contains('qui, étant Dieu, vit et règne avec vous'));
  });
}
