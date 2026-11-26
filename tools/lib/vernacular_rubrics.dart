/// Rubrics and labels DO's English, Portuguese and Spanish Propers leave in
/// Latin (Ash Wednesday, Holy Week, the Tracts' label), translated for this
/// missal (2026-11; to be reviewed). By the Latin line, exactly as DO writes
/// it; the French ones are in `french_rubrics.dart`.
library;

import 'latin_titles.dart';

const englishRubrics = <String, String>{
  'Tractus': 'Tract',
  'Antiphona': 'Antiphon',
  'Antiphona.': 'Antiphon.',
  'Antiphone': 'Antiphon',
  'Alia Antiph.': 'Another antiphon',
  'Responsorium': 'Responsory',
  'Hymnus': 'Hymn',
  'Pro rogationibus': 'For the Rogations',
  'Pro Dominica infra Octavam Epiphaniæ.':
      'For the Sunday within the Octave of the Epiphany.',
  'Ab hac die usque ad Sabbatum Quatuor Temporum Pentecostes inclusive, in omnibus':
      'From this day until the Ember Saturday of Pentecost inclusive, in all',
  'In Epiphania Domini et per Octavam dicitur:':
      'On the Epiphany of the Lord and throughout its Octave is said:',
  'In Ascensione Domini et per Octavam dicitur:':
      'On the Ascension of the Lord and throughout its Octave is said:',
  'In Epiphania Domini dicitur:': 'On the Epiphany of the Lord is said:',
  'In Ascensione Domini dicitur:': 'On the Ascension of the Lord is said:',
  'Tenens manus expansas super Oblata, dicit:':
      'Holding his hands spread over the offerings, he says:',
  'Postea Sacerdos dicit:': 'Then the priest says:',
  'Post sumptionem Sacramenti, pro Vesperis in Choro cantatur Antiphona:':
      'After the Communion, for Vespers this antiphon is sung in choir:',
  'Et Sacerdos dicto Pláceat tibi, sancta Trinitas, dat benedictionem more solito':
      'And the priest, having said Placeat tibi, sancta Trinitas, gives the blessing as usual',
  'Benedictio olei catechumenorum et infirmorum, et confectio sacri chrismatis peraguntur secundum ordinem in Pontificali Romano descriptum.':
      'The blessing of the oil of catechumens and of the sick, and the consecration of the holy chrism, are carried out according to the order described in the Roman Pontifical.',
  'Postea Celebrans, imposito incenso in thuribulo, ter aspergit cineres aqua benedícta, dicendo Antiphonam Aspérges, sine cantu et sine Psalmo, et ter adolet incenso. Deinde dignior Sacerdos ex Clero accedens ad Altare, imponit cineres Celebranti non genuflexo. Si vero non adsit alius Sacerdos, ipsemet Celebrans, genibus flexis coram Altari, sibi ipsi cineres imponit in capite, nihil dicens, et cantatur statim a choro:':
      'Then the celebrant, having put incense into the thurible, sprinkles the ashes thrice with holy water, saying the antiphon Asperges, without chant and without the psalm, and incenses them thrice. Then the most worthy priest of the clergy comes to the altar and puts ashes on the celebrant, who does not kneel. If no other priest is present, the celebrant himself, kneeling before the altar, puts ashes on his own head, saying nothing, and the choir at once sings:',
  'Sacerdos vero, dum cantantur Antiphonæ et Responsorium, detecto capite, primo imponit cineres digniori Sacerdoti, a quo ipse accepit, deinde Ministris paratis, genibus flexis coram Altari, dicens:':
      'While the antiphons and the responsory are sung, the priest, with head uncovered, first puts ashes on the most worthy priest, from whom he received them, then on the vested ministers, kneeling before the altar, saying:',
};

const portugueseRubrics = <String, String>{
  // Holy Thursday's headings.
  'De lotione pedum': 'Lava-pés',
  'Denudatione altaris': 'Desnudamento dos altares',
  'Tractus': 'Trato',
  'Antiphona': 'Antífona',
  'Antiphona.': 'Antífona.',
  'Alia Antiphona': 'Outra antífona',
  'Alia Antiphona.': 'Outra antífona.',
  'Alia Antiph.': 'Outra antífona',
  'Responsorium': 'Responsório',
  'Hymnus': 'Hino',
  'Canticum beatæ Mariæ Virginis.': 'Cântico da bem-aventurada Virgem Maria.',
  'Commemoratio S. Pauli': 'Comemoração de São Paulo',
  'Commemoratio pro vivis': 'Comemoração dos vivos',
  'Commemoratio pro defunctis': 'Comemoração dos defuntos',
  'Infra Actionem.': 'Dentro da Ação.',
  'Pro Dominica infra Octavam Epiphaniæ.':
      'Pelo domingo dentro da oitava da Epifania.',
  'In Ascensione Domini et per Octavam dicitur:':
      'Na Ascensão do Senhor e durante a oitava diz-se:',
  'Pro Ecclesia': 'Pela Igreja',
  'Pro papa': 'Pelo papa',
  'Pro clerici et populo': 'Pelo clero e pelo povo',
  'Pro Imperatore': 'Pelo imperador',
  'Pro catechumenis': 'Pelos catecúmenos',
  'Contra errores': 'Contra os erros',
  'Pro hæreticis et schismaticis': 'Pelos hereges e cismáticos',
  'Pro paganis': 'Pelos pagãos',
  'Postea Sacerdos dicit:': 'Depois o sacerdote diz:',
  'Deinde Sacerdos absolute dicit:': 'Depois o sacerdote diz simplesmente:',
  'Et Sacerdos dicto Pláceat tibi, sancta Trinitas, dat benedictionem more solito':
      'E o sacerdote, dito o Placeat tibi, sancta Trinitas, dá a bênção do modo costumado',
  'Et totum decantat ter, elevando vocem gradatim: et Chorus post quamlibet vicem, in eodem tono repetit illud idem.':
      'E canta tudo três vezes, elevando a voz gradualmente: e o coro, depois de cada vez, repete o mesmo no mesmo tom.',
  'Quo dicto, si est Missa sollemnis, Diaconus porrigit Celebranti Patenam cum Hostia: si privata, Sacerdos ipse accipit Patenam cum Hostia, quam offerens, dicit:':
      'Dito isto, se é Missa solene, o diácono apresenta ao celebrante a patena com a hóstia: se é privada, o próprio sacerdote toma a patena com a hóstia e, oferecendo-a, diz:',
  'Deinde Sacerdos in cornu Epistolæ, non vertens se ad populum, manibus junctis (quod servatur etiam in orationibus omnium benedictionum quoad manus junctas) dicit:':
      'Depois o sacerdote, no lado da Epístola, sem se voltar para o povo, com as mãos juntas (o que se observa também nas orações de todas as bênçãos quanto às mãos juntas), diz:',
  'Et Diaconus, si in officio Diaconatus serviat versus ad populum, junctis manibus, dicit. Alioquin ipse Sacerdos, stans in eodem loco ante librum, et non vertens se ad populum.':
      'E o diácono, se serve no ofício de diácono, voltado para o povo, com as mãos juntas, diz. De outro modo, o próprio sacerdote, de pé no mesmo lugar diante do livro, e sem se voltar para o povo.',
  'Postea Celebrans, imposito incenso in thuribulo, ter aspergit cineres aqua benedícta, dicendo Antiphonam Aspérges, sine cantu et sine Psalmo, et ter adolet incenso. Deinde dignior Sacerdos ex Clero accedens ad Altare, imponit cineres Celebranti non genuflexo. Si vero non adsit alius Sacerdos, ipsemet Celebrans, genibus flexis coram Altari, sibi ipsi cineres imponit in capite, nihil dicens, et cantatur statim a choro:':
      'Depois o celebrante, posto incenso no turíbulo, asperge três vezes as cinzas com água benta, dizendo a antífona Asperges, sem canto e sem o salmo, e incensa-as três vezes. Depois o sacerdote mais digno do clero, aproximando-se do altar, impõe as cinzas ao celebrante, que não se ajoelha. Se não houver outro sacerdote, o próprio celebrante, de joelhos diante do altar, impõe a si mesmo as cinzas na cabeça, sem nada dizer, e o coro canta logo:',
  'Sacerdos vero, dum cantantur Antiphonæ et Responsorium, detecto capite, primo imponit cineres digniori Sacerdoti, a quo ipse accepit, deinde Ministris paratis, genibus flexis coram Altari, dicens:':
      'Enquanto se cantam as antífonas e o responsório, o sacerdote, com a cabeça descoberta, impõe primeiro as cinzas ao sacerdote mais digno, de quem as recebeu, depois aos ministros paramentados, de joelhos diante do altar, dizendo:',
  'Postea veniunt alii, primo Clerus per ordinem, deinde populus: et genibus flexis ante Altare, singulatim recipiunt cinerem a Sacerdote, ut dictum est de Ministris. Completa cinerum impositione, Sacerdos dicit:':
      'Depois vêm os outros, primeiro o clero por ordem, depois o povo: e, de joelhos diante do altar, recebem um a um a cinza do sacerdote, como se disse dos ministros. Terminada a imposição das cinzas, o sacerdote diz:',
};

const spanishRubrics = <String, String>{
  'Tractus': 'Tracto',
  'Commemoratio S. Pauli': 'Conmemoración de San Pablo',
  'Ab hac die usque ad Sabbatum Quatuor Temporum Pentecostes inclusive, in omnibus':
      'Desde este día hasta el sábado de las Témporas de Pentecostés inclusive, en todas',
};

/// The English of [line] when it is one of [englishRubrics], else null.
String? englishLine(String line) => englishRubrics[line.trim()];

/// The Portuguese of [line] when it is one of [portugueseRubrics].
String? portugueseLine(String line) => portugueseRubrics[line.trim()];

/// The Spanish of [line] when it is one of [spanishRubrics].
String? spanishLine(String line) =>
    spanishRubrics[line.trim()] ?? _spanishTitle(line);

/// A Latin title of an Old Testament reading in Spanish, as DO's Spanish
/// words them ("Lectura del libro de la Sabiduría", "Lectura del profeta
/// Jeremías"): for the readings this missal fills from Torres Amat's Bible,
/// whose Latin DO's Spanish never titled.
String? _spanishTitle(String line) => switch (parseLatinTitle(line)) {
  BookTitle(:final book) => switch (_spanishBooks[book]) {
    final b? => 'Lectura del libro $b.',
    null => null,
  },
  ProphetTitle(:final prophet) => switch (_spanishProphets[prophet]) {
    final p? => 'Lectura del profeta $p.',
    null => null,
  },
  _ => null,
};

/// An Epistle's title in Spanish as DO's Spanish words them ("Lección de la
/// primera carta del Apóstol San Pedro"), for a reading filled from Scío
/// whose Latin title DO's Spanish never translated (St James's, St John's):
/// only where DO has no title of its own for it (`reading_fill.dart`).
String? spanishEpistleTitle(String line) => switch (parseLatinTitle(line)) {
  EpistleTitle(:final apostle, :final to, :final number) => _spanishEpistle(
    apostle,
    to,
    number,
  ),
  _ => null,
};

String? _spanishEpistle(String apostle, String? to, int? number) {
  final who = _spanishApostles[apostle];
  final addressee = to == null ? '' : _spanishAddressees[to];
  if (who == null || addressee == null) return null;
  final which = switch (number) {
    1 => 'primera ',
    2 => 'segunda ',
    _ => '',
  };
  return 'Lección de la ${which}carta del Apóstol $who'
      '${addressee.isEmpty ? '' : ' $addressee'}.';
}

const _spanishApostles = {
  'pauli': 'San Pablo',
  'petri': 'San Pedro',
  'jacobi': 'Santiago',
  'joannis': 'San Juan',
  'judae': 'San Judas',
};

const _spanishAddressees = {
  'romanos': 'a los Romanos',
  'corinthios': 'a los Corintios',
  'galatas': 'a los Gálatas',
  'ephesios': 'a los Efesios',
  'philippenses': 'a los Filipenses',
  'colossenses': 'a los Colosenses',
  'thessalonicenses': 'a los Tesalonicenses',
  'timotheum': 'a Timoteo',
  'titum': 'a Tito',
  'philemonem': 'a Filemón',
  'hebraeos': 'a los Hebreos',
};

const _spanishBooks = {
  'sapientiae': 'de la Sabiduría',
  'ecclesiastici': 'del Eclesiástico',
  'proverbiorum': 'de los Proverbios',
  'canticorum': 'del Cantar de los Cantares',
  'genesis': 'del Génesis',
  'exodi': 'del Éxodo',
  'levitici': 'del Levítico',
  'numeri': 'de los Números',
  'numerorum': 'de los Números',
  'deuteronomii': 'del Deuteronomio',
  'josue': 'de Josué',
  'judicum': 'de los Jueces',
  'ruth': 'de Rut',
  'regum': 'de los Reyes',
  'paralipomenon': 'de los Paralipómenos',
  'esdrae': 'de Esdras',
  'tobiae': 'de Tobías',
  'judith': 'de Judit',
  'esther': 'de Ester',
  'job': 'de Job',
  'machabaeorum': 'de los Macabeos',
};

const _spanishProphets = {
  'isaiae': 'Isaías',
  'jeremiae': 'Jeremías',
  'baruch': 'Baruc',
  'ezechielis': 'Ezequiel',
  'danielis': 'Daniel',
  'osee': 'Oseas',
  'joelis': 'Joel',
  'amos': 'Amós',
  'abdiae': 'Abdías',
  'jonae': 'Jonás',
  'michaeae': 'Miqueas',
  'nahum': 'Nahúm',
  'habacuc': 'Habacuc',
  'sophoniae': 'Sofonías',
  'aggaei': 'Ageo',
  'zachariae': 'Zacarías',
  'malachiae': 'Malaquías',
};
