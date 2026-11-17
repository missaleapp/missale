/// Portuguese as DO writes it (European, before the 1990 agreement:
/// "protecção", "baptismo", "género", "há-de") in Brazilian spelling
/// ("proteção", "batismo", "gênero", "há de"). Word by word from a reviewed
/// list, not by blind rules: Brazil still writes the consonant it says
/// ("convicção", "corrupção", "aspecto", "recepção").
library;

/// Each word in lower case, as DO writes it → in Brazilian spelling.
const _words = {
  'abdénago': 'abdênago',
  // DO's Portuguese keeps the Latin in its conclusions and some chants.
  'alleluia': 'aleluia',
  'alleluja': 'aleluia',
  'allelúja': 'aleluia',
  'amen': 'amém',
  'súbdita': 'súdita',
  'súbditas': 'súditas',
  'súbdito': 'súdito',
  'súbditos': 'súditos',
  'angélicamente': 'angelicamente',
  'heróico': 'heroico',
  'humidade': 'umidade',
  'jóias': 'joias',
  'solícitamente': 'solicitamente',
  'abjecção': 'abjeção',
  'activos': 'ativos',
  'acto': 'ato',
  'actos': 'atos',
  'actual': 'atual',
  'acção': 'ação',
  'acções': 'ações',
  'adoptivos': 'adotivos',
  'adopção': 'adoção',
  'afecto': 'afeto',
  'afectos': 'afetos',
  'amicto': 'amito',
  'antónio': 'antônio',
  'apolónia': 'apolônia',
  'atractivos': 'atrativos',
  'atónita': 'atônita',
  'atónitas': 'atônitas',
  'atónito': 'atônito',
  'atónitos': 'atônitos',
  'babilónia': 'babilônia',
  'babilónios': 'babilônios',
  'blasfémia': 'blasfêmia',
  'blasfémias': 'blasfêmias',
  'carácter': 'caráter',
  'ceptro': 'cetro',
  'cerimónia': 'cerimônia',
  'colecta': 'coleta',
  'conducta': 'conduta',
  'connosco': 'conosco',
  'correcção': 'correção',
  'cousa': 'coisa',
  'cousas': 'coisas',
  'demoónios': 'demônios',
  'demónio': 'demônio',
  'demónios': 'demônios',
  'deuteronómio': 'deuteronômio',
  'dilecto': 'dileto',
  'dilectos': 'diletos',
  'dilectíssimos': 'diletíssimos',
  'predilecto': 'predileto',
  'directores': 'diretores',
  'direcção': 'direção',
  'efectivamente': 'efetivamente',
  'egipto': 'egito',
  'eslavónia': 'eslavônia',
  'espectáculo': 'espetáculo',
  'estupefactas': 'estupefatas',
  'estupefacto': 'estupefato',
  'eufémia': 'eufêmia',
  'exactidão': 'exatidão',
  'excepto': 'exceto',
  'facto': 'fato',
  'fracção': 'fração',
  'genuflecte': 'genuflete',
  'genuflectir': 'genufletir',
  'geuflecte': 'genuflete',
  'getsémani': 'getsêmani',
  'gorgónio': 'gorgônio',
  'género': 'gênero',
  'génesis': 'gênesis',
  'icónia': 'icônia',
  'idóneos': 'idôneos',
  'incómodo': 'incômodo',
  'jerónimo': 'jerônimo',
  'jónatas': 'jônatas',
  'macedónia': 'macedônia',
  'mónica': 'mônica',
  'objecto': 'objeto',
  'património': 'patrimônio',
  'primogénita': 'primogênita',
  'primogénito': 'primogênito',
  'primogénitos': 'primogênitos',
  'projectará': 'projetará',
  'projecte': 'projete',
  'projectos': 'projetos',
  'protector': 'protetor',
  'protectora': 'protetora',
  'protecção': 'proteção',
  'prémio': 'prêmio',
  'prémios': 'prêmios',
  'recta': 'reta',
  'rectas': 'retas',
  'recto': 'reto',
  'rectos': 'retos',
  'rectidão': 'retidão',
  'secção': 'seção',
  'secções': 'seções',
  'sicómoro': 'sicômoro',
  'sidónia': 'sidônia',
  'tectos': 'tetos',
  'telónio': 'telônio',
  'tracto': 'trato',
  'trémula': 'trêmula',
  'trémulas': 'trêmulas',
  'trémulos': 'trêmulos',
  'unigénito': 'unigênito',
  'víctimas': 'vítimas',
  'ónus': 'ônus',
  'pêlo': 'pelo',
  'vêem': 'veem',
  'crêem': 'creem',
  'dêem': 'deem',
  'lêem': 'leem',
};

final _word = RegExp(r'[A-Za-zÀ-ÿ]+');

/// [s] in Brazilian spelling.
String brazilianSpelling(String s) => _brazilianUsage(
  s
      // "há-de", "hão-de": the Brazilian norm writes no hyphen.
      .replaceAllMapped(
        RegExp(r'\b(hei|há|hás|hão|havemos|haveis)-de\b', caseSensitive: false),
        (m) => '${m[1]} de',
      )
      .replaceAllMapped(_word, (m) => _respell(m[0]!)),
);

/// The European contractions of two pronouns (te + o = "to", lhe + os =
/// "lhos", vos + o = "vo-lo"...) that Brazilian usage does not write, each
/// phrase rewritten in its context as a Brazilian reader says it; reviewed
/// one by one (2026-10). Matched in Brazilian spelling. The future with the
/// pronoun inside ("dar-te-ei") is kept: Brazilian formal and liturgical
/// writing uses it. Also a word DO's text splits ("oves lhas"), and the
/// European progressive ("estar a olhar": Brazil says "estar olhando").
const brazilianPhrases = <(String, String)>[
  ('porque estais a olhar, admirados,', 'por que estais olhando, admirados,'),
  ('estávamos a atar molhos', 'estávamos atando molhos'),
  ('o meu cálice está a transbordar', 'o meu cálice está transbordando'),
  ('tornámo-nos', 'tornamo-nos'),
  ('olhámo-lo', 'olhamo-lo'),
  ('E trouxeram-lho.', 'E o trouxeram a ele.'),
  ('a enxugar-lhos com os cabelos', 'a enxugá-los com os cabelos'),
  ('Eu vo-lo repito:', 'Eu vos repito:'),
  ('partindo-o, apresentou-lho.', 'partindo-o, apresentou-o a eles.'),
  ('tomou os restos e deu-lhos.', 'tomou os restos e deu-os a eles.'),
  ('e vo-lo anunciará.', 'e vos anunciará.'),
  ('Ele vo-la dará.', 'Ele vos dará.'),
  ('àqueles que lho pedirem', 'àqueles que lhe pedirem'),
  ('e Vós mos destes;', 'e Vós os destes a mim;'),
  ('Eu lhas dei e as receberam', 'Eu as dei a eles, e eles as receberam'),
  ('vos lembreis de que vo-las disse.', 'vos lembreis de que eu vos disse.'),
  ('como no-lo prometeu vosso Filho.', 'como nos prometeu vosso Filho.'),
  ('tal como vo-lo anunciei;', 'tal como vos anunciei;'),
  ('como já vo-lo disse', 'como já vos disse'),
  ('Eu vo-lo anuncio, desde já.', 'Eu vos anuncio, desde já.'),
  ('apresentar-lha-eis, para que', 'vós a apresentareis a eles, para que'),
  ('não pertence a mim conceder-vo-lo', 'não pertence a mim concedê-lo a vós'),
  ('mas ninguém lhas dava', 'mas ninguém as dava a ele'),
  ('E tu lhos apresentarás', 'E tu os apresentarás a ele'),
  ('Jacob apresentou-lhos.', 'Jacob os apresentou a ele.'),
  ('e vesti-lho;', 'e vesti-o com ele;'),
  ('Já vo-lo disse e ouvistes;', 'Já vos disse e ouvistes;'),
  ('duas oves lhas.', 'duas ovelhas.'),
  ('Já vo-lo tenho dito;', 'Já vos tenho dito;'),
  ('deu graças e entregou-lho,', 'deu graças e entregou-o a eles,'),
  ('enxugando-lhos, depois,', 'enxugando-os, depois,'),
  ('e enxugou-lhos com a toalha', 'e enxugou-os com a toalha'),
  ('não to teríamos entregue', 'não o teríamos entregado a ti'),
  ('e no-los concedeis.', 'e nos concedeis.'),
  ('logo lha abram.', 'logo lhe abram.'),
  ('Eu vo-lo digo:', 'Eu vos digo:'),
  ('eu vo-lo digo:', 'eu vos digo:'),
  ('já vo-lo tinha dito', 'já vos tinha dito'),
  ('em meu nome, vo-lo farei', 'em meu nome, eu o farei'),
  ('vo-lo tenho feito conhecer.', 'vos tenho dado a conhecer.'),
  ('mas para vo-las dar a conhecer', 'mas para dá-las a conhecer a vós'),
  ('outros que to disseram de mim?', 'outros que te disseram isso de mim?'),
  (
    'pediu-Vos a vida e concedestes-lha.',
    'pediu-Vos a vida e Vós a concedestes.',
  ),
];

/// Typos in DO's Portuguese, found by a spell check against LibreOffice's
/// Portuguese dictionary (2026-10, `.cache/spell/check.dart`), each read in
/// its context; matched in Brazilian spelling, like [brazilianPhrases].
const portugueseTypos = <(String, String)>[
  // Seven Dolours: "gloriósis méritis et précibus ómnium Sanctórum Cruci
  // fidéliter astántium intercedéntibus", left out.
  (
    'celebrando devotadamente a memória das suas dores, alcancemos',
    'celebrando devotadamente a memória das suas dores, pela intercessão dos gloriosos méritos e preces de todos os Santos que estiveram fielmente junto à Cruz, alcancemos',
  ),
  // Found by LanguageTool's grammar check (2026-11).
  ('Todas os Santos e Santas de Deus', 'Todos os Santos e Santas de Deus'),
  ('conservando aos mãos juntas', 'conservando as mãos juntas'),
  ('Meus irmão:', 'Meus irmãos:'),
  ('Naquele dias', 'Naqueles dias'),
  ('todas as adversidade.', 'todas as adversidades.'),
  ('imolamos esta vítimas', 'imolamos estas vítimas'),
  ('As minhas mão estão', 'As minhas mãos estão'),
  ('as mãos contínua:', 'as mãos continua:'),
  ('os humildes no céus e na terra', 'os humildes no céu e na terra'),
  ('dos nosso pecados', 'dos nossos pecados'),
  ('que segura pelo nós,', 'que segura pelo nó,'),
  ('pela honra do vosso nomes', 'pela honra do vosso nome'),
  ('Só tu fostes digno de segurar', 'Só tu foste digno de segurar'),
  (
    'Revesti-vos de todas armas de Deus',
    'Revesti-vos de todas as armas de Deus',
  ),
  ('a todos nossos benfeitores', 'a todos os nossos benfeitores'),
  ('a todos seus discípulos', 'a todos os seus discípulos'),
  ('de todos vossos fiéis', 'de todos os vossos fiéis'),
  ('a todos vossos Santos', 'a todos os vossos Santos'),
  // Questions: "por que" (cur), not "porque" (quia).
  (
    'olhai para mim, porque me abandonastes?',
    'olhai para mim, por que me abandonastes?',
  ),
  (
    'quanto ao vestir, porque vos inquietais?',
    'quanto ao vestir, por que vos inquietais?',
  ),
  (
    'Levantai-Vos, Senhor, porque dormis?',
    'Levantai-Vos, Senhor, por que dormis?',
  ),
  ('Meu filho, porque procedestes', 'Meu filho, por que procedestes'),
  ('Meu Filho, porque procedestes', 'Meu Filho, por que procedestes'),
  (
    'sois a minha fortaleza, porque me repelistes?',
    'sois a minha fortaleza, por que me repelistes?',
  ),
  ('porque vos indignais comigo', 'por que vos indignais comigo'),
  ('nem algum Profeta, porque batizas?', 'nem algum Profeta, por que batizas?'),
  ('Mulher, porque choras?', 'Mulher, por que choras?'),
  // DO's Portuguese Commons write some Paschal alleluias in French.
  ('Alléluia, alléluia.', 'Aleluia, aleluia.'),
  // Found reading the major feasts beside their Latin (2026-11).
  (
    'Senhor reina e revestiu-se de majestade',
    'O Senhor reina e revestiu-se de majestade',
  ),
  // neque ex voluntáte viri, sed ex Deo
  (
    'nem do desejo da carne, mas somente da vontade de Deus',
    'nem do desejo da carne, nem da vontade do homem, mas de Deus',
  ),
  ('trazendo ouro em incenso', 'trazendo ouro e incenso'),
  ('Eis que apareceu soberano Senhor', 'Eis que apareceu o soberano Senhor'),
  ('com grande alegria e jubilo', 'com grande alegria e júbilo'),
  (
    'As virgens serão apresentados ao Rei',
    'As virgens serão apresentadas ao Rei',
  ),
  (
    'e o seu reino não terá fim. Porém, Maria',
    'e o seu reino não terá fim». Porém, Maria',
  ),
  ('se não conheço varão?», O Anjo', 'se não conheço varão?». O Anjo'),
  (
    'pisados não muitos dias',
    'passados não muitos dias',
  ), // non post multos hos dies
  ('vos tornareis meus testemunhos', 'vos tornareis minhas testemunhas'),
  (
    '«Varões galileus, porque estais admirados',
    '«Varões galileus, por que estais admirados',
  ),
  ('O teu Principe e Pastor!', 'O teu Príncipe e Pastor!'),
  (
    'Quem O receba uma só pessoa, quer O recebam mil',
    'Quer O receba uma só pessoa, quer O recebam mil',
  ),
  ('Aclamai com júbilo Deus de Jacob', 'Aclamai com júbilo o Deus de Jacob'),
  ('do B. Ap. Paulo aos Efésios', 'do B. Ap.º Paulo aos Efésios'),
  ('vieram para ser circuncidado o menino', 'vieram para circuncidar o menino'),
  ('Naquele tempo: Isabel ficou cheia', 'Naquele tempo, Isabel ficou cheia'),
  // Aram, not Aaron; Salathiel, Zorobabel, Eliud.
  ('Esron gerou Aarão. Aarão gerou', 'Esron gerou Arão. Arão gerou'),
  ('Salátiel', 'Salatiel'),
  ('Zoróbabel', 'Zorobabel'),
  ('Éliude', 'Eliude'),
  ('Vos torne agradável à nossa oferta', 'Vos torne agradável a nossa oferta'),
  ('da terra! V. Adorá-l’O-ão', 'da terra! Adorá-l’O-ão'),
  // peccáti vúlnere disgregátæ
  (
    'livres da chaga do pecado, se submetam',
    'desagregadas pela chaga do pecado, se submetam',
  ),
  (
    'o primogênito de todos os mortais',
    'o primogênito dentre os mortos',
  ), // ex mórtuis
  (
    'ó vós, que sois os seus Anjos',
    'ó vós, que sois os seus Santos',
  ), // omnes Sancti ejus
  ('deitado num presépio», E no mesmo', 'deitado num presépio». E no mesmo'),
  // The conclusion follows ("Qui tecum vivit").
  (
    'as delícias de que é origem Aquele que,',
    'as delícias de que é origem Aquele',
  ),
  // Found reading the Sunday Masses beside their Latin (2026-11).
  (
    'pensamentos de paz e não de ira',
    'pensamentos de paz e não de aflição',
  ), // non afflictiónis
  ('seus ramos», Depois', 'seus ramos». Depois'),
  ('dará «o seu fruto»', 'dará o seu fruto'),
  (
    'Reuniu em torno d’Ele os seus santos',
    'Reuni junto d’Ele os seus santos',
  ), // Congregáte
  ('glória de Deus, Pois digo-vos', 'glória de Deus. Pois digo-vos'),
  ('Dizei:«Pusilânimes', 'Dizei: «Pusilânimes'),
  ('respondeu-lhes: a «Eu batizo', 'respondeu-lhes: «Eu batizo'),
  ('o caminho de Senhor', 'o caminho do Senhor'),
  ('vossa modéstia, Pois o Senhor', 'vossa modéstia, pois o Senhor'),
  ('vícios, nos Preparem', 'vícios, nos preparem'),
  (
    'toda a planície será elevada',
    'todo o vale será aterrado',
  ), // Omnis vallis implébitur
  ('a profetiza Ana', 'a profetisa Ana'),
  ('expulsar estes espírito?', 'expulsar este espírito?'),
  (
    'regozije aquela que te gerou',
    'regozije aquela que Vos gerou',
  ), // génuit te, beside "vosso Pai"
  ('de meu Pai?», Porém eles', 'de meu Pai?» Porém eles'),
  (
    'o que Jesus lhes disse, Então, desceu',
    'o que Jesus lhes disse. Então desceu',
  ),
  ('bodas em Caná, de Galileia', 'bodas em Caná da Galileia'),
  (
    'livrastes o vosso povo os filhos de Israel',
    'livrastes o vosso povo, os filhos de Israel',
  ),
  (
    'e sob as suas asas vos esperará',
    'e sob as suas asas esperareis',
  ), // sperábis
  ('e só a Ele servirás», Logo', 'e só a Ele servirás»». Logo'),
  ('«não tentareis ao Senhor, teu Deus»', '«não tentarás o Senhor, teu Deus»'),
  (
    'Pois livrastes-me do laço do caçador',
    'Pois Ele me livrou do laço do caçador',
  ), // liberávit me
  ('estava Jesus a expulsar um demônio', 'estava Jesus expulsando um demônio'),
  (
    'e quem não economiza, dissipa',
    'e quem não ajunta comigo, dispersa',
  ), // qui non cólligit mecum, dispérgit
  ('uma mulher, que estava a ouvi-l’O', 'uma mulher, que O estava ouvindo'),
  ('se volvem e fixam em o Senhor', 'se volvem e fixam no Senhor'),
  ('«Avós respondeu Ele, é dado', '«A vós, respondeu Ele, é dado'),
  (
    'com medo de que acreditem e sejam A semente',
    'com medo de que acreditem e sejam salvos. A semente',
  ),
  ('sabe que não minto, Em Damasco', 'sabe que não minto. Em Damasco'),
  (
    'Dos judeus recebi chicotadas, em cinco quarenta vezes menos uma',
    'Dos judeus recebi cinco vezes quarenta chicotadas menos uma',
  ),
  (
    'impuro ou avarento o que é idolatra terá',
    'impuro ou avarento (que é um idólatra) terá',
  ),
  ('dos judeus, estava. Próxima.', 'dos judeus, estava próxima.'),
  (
    'cinquenta anos e vistes Abraão? Jesus',
    'cinquenta anos e vistes Abraão?» Jesus',
  ),
  (
    'Se vos digo a verdade, porque não me acreditais',
    'Se vos digo a verdade, por que não me acreditais',
  ),
  (
    'maior e mais que não foi fabricado',
    'maior e mais perfeito, que não foi fabricado',
  ),
  (
    'perpétuo auxílio aqueles a quem restaurastes',
    'perpétuo auxílio àqueles a quem restaurastes',
  ),
  // The Passion of Palm Sunday.
  (
    'aproximou-se do Mestre e disse-Lhe: S. E osculou-O.',
    'aproximou-se do Mestre e disse-Lhe: S. «Salve, Mestre». C. E osculou-O.',
  ),
  (
    'ensinando no templo, e não me prendestes?! C.',
    'ensinando no templo, e não me prendestes?!» C.',
  ),
  ('C.Jesus, porém', 'C. Jesus, porém'),
  ('chorou amargamente!.', 'chorou amargamente!'),
  (
    'C. Respondeu-lhe Jesus: «Tu o dizes». ✠ E, sendo',
    'C. Respondeu-lhe Jesus: ✠ «Tu o dizes». C. E, sendo',
  ),
  ('C. as Ele não respondeu', 'C. Mas Ele não respondeu'),
  ('lamma sabatáni? C. Isto é', 'lamma sabatáni?» C. Isto é'),
  ('meu Deus, porque me abandonastes', 'meu Deus, por que me abandonastes'),
  (
    'Meu rei durante o dia e não me ouvi Deus, clama reis; clamarei durante a noite',
    'Meu Deus, clamarei durante o dia, e não me ouvireis; clamarei durante a noite',
  ), // Deus meus, clamábo per diem, nec exáudies
  ('Diz-nos, ó Maria', 'Dize-nos, ó Maria'),
  // Paschaltide.
  (
    'tão grande gozo; concedei-lhe, também o fruto',
    'tão grande gozo, concedei-lhe também o fruto',
  ),
  (
    'Eu sou o bom Pastor, aleluia; conheço as minhas ovelhas, e elas conhecem-me, aleluia.',
    'Eu sou o bom Pastor, aleluia; conheço as minhas ovelhas, e elas conhecem-me, aleluia, aleluia.',
  ),
  (
    'Quando o Consolador o Espírito da verdade vier',
    'Quando vier o Consolador, o Espírito da verdade,',
  ),
  (
    'Quando o Consolador Espírito da verdade vier',
    'Quando vier o Consolador, o Espírito da verdade,',
  ),
  (
    'porque receberá do que é meu, e vos anunciará.',
    'porque receberá do que é meu, e vos anunciará».',
  ),
  (
    'procedendo dignamente em os nossos costumes',
    'procedendo dignamente nos nossos costumes',
  ),
  ('engana o seu Próprio coração', 'engana o seu próprio coração'),
  (
    'para com o nosso Deus ai consiste',
    'para com Deus Pai consiste',
  ), // apud Deum et Patrem
  (
    'da parte do Pai Espírito da verdade, que procede do Pai Ele dará',
    'da parte do Pai, o Espírito da verdade, que procede do Pai, Ele dará',
  ),
  (
    'Digo-Vos estas coisas para que, quando chegar a hora, vos lembreis de que eu vos disse.',
    'Digo-vos estas coisas para que, quando chegar a hora, vos lembreis de que eu vos disse».',
  ),
  (
    'O Senhor reina em todos Os povos: Deus está sentado sobre o seu trono Sagrado',
    'O Senhor reina em todos os povos: Deus está sentado sobre o seu trono sagrado',
  ),
  ('Ó Senhor é a minha luz', 'O Senhor é a minha luz'),
  (
    'não guarda os meus ensinos». A doutrina',
    'não guarda os meus ensinos. A doutrina',
  ),
  (
    'procedo conforme o que o Pai me mandou.',
    'procedo conforme o que o Pai me mandou».',
  ),
  (
    'Porém o Paráclito o Espírito Santo que o Pai vos enviará em meu nome, ensinar-vos-á',
    'Porém o Paráclito, o Espírito Santo, que o Pai vos enviará em meu nome, ensinar-vos-á',
  ),
  (
    'corno o Espírito Santo lhes concedia',
    'como o Espírito Santo lhes concedia',
  ),
  ('os de Creta e da Arábia ouvimos', 'os de Creta e da Arábia, ouvimos'),
  // After Pentecost.
  (
    'rogo-te, pois, me dês como escusado, segundo disse:',
    'rogo-te, pois, que me dês por escusado. O segundo disse:',
  ),
  (
    'Respondeu ele ao servo: «Vai pelos caminhos',
    'Respondeu ele ao servo: Vai pelos caminhos',
  ),
  (
    'nenhum do que haviam sido convidados',
    'nenhum dos que haviam sido convidados',
  ),
  ('dons sacratíssimos. Vos imploramos', 'dons sacratíssimos, Vos imploramos'),
  ('(que não somente essas)', '(e não somente elas)'),
  ('J. Cristo', 'Jesus Cristo'),
  (
    'Aproximai-Vos d’Ele e ficareis iluminados',
    'Aproximai-vos d’Ele e ficareis iluminados',
  ),
  ('aqueles que confiam em vós, Senhor', 'aqueles que confiam em Vós, Senhor'),
  (
    'Permiti, Senhor, que a ação medicinal',
    'Permiti, Senhor, que a vossa ação medicinal',
  ),
  (
    'as diferentes hóstia da antiga lei em um sacrifício único e Perfeito',
    'as diferentes hóstias da antiga lei em um sacrifício único e perfeito',
  ),
  (
    '«Toma a tua obrigação disse-lhe o feitor e escreve oitenta»',
    '«Toma a tua obrigação, disse-lhe o feitor, e escreve oitenta»',
  ),
  ('e o nosso corpo» a fim', 'e o nosso corpo, a fim'),
  (
    '«Minha casa é casa de oração, fizestes dela caverna de ladrões!»',
    '«Minha casa é casa de oração»; mas vós fizestes dela caverna de ladrões!',
  ),
  ('«Ő Deus', '«Ó Deus'),
  (
    'desprezando os outros: «dois homens',
    'desprezando os outros: «Dois homens',
  ),
  (
    'como a pupila olhos: acolhei-me à sombra das vossas o Senhor.',
    'como a pupila dos olhos: acolhei-me à sombra das vossas asas.',
  ),
  (
    'A Vós elevei a minha alma. O Deus, confio em Vós: não permitireis que e confundido e envergonhado: nem vencido meus inimigos;',
    'A Vós, Senhor, elevei a minha alma. Ó meu Deus, confio em Vós: não ficarei envergonhado, nem de mim escarnecerão os meus inimigos;',
  ),
  ('todos este dons', 'todos estes dons'),
  ('fostes Vós que permitindo-nos', 'fostes Vós que, permitindo-nos,'),
  (
    'Então, apresentaram-lhe um surdo-mudo',
    'Então, apresentaram-Lhe um surdo-mudo',
  ),
  ('Ele fez bem tudo, fez ouvir', 'Ele fez tudo bem: fez ouvir'),
  (
    'meus inimigos escarnecem de mim. Clamei por Vós, Senhor, e curaste-me!',
    'meus inimigos escarnecessem de mim. Clamei por Vós, Senhor, e curastes-me!',
  ),
  ('e amar reis ao vosso próximo', 'e amareis ao vosso próximo'),
  (
    'Respondeste com retidão. Fale assim',
    'Respondeste com retidão. Faze assim',
  ),
  (
    '«Ora perguntou Jesus ao doutor qual destes',
    '«Ora, perguntou Jesus ao doutor, qual destes',
  ),
  ('«Senhor, porque estais irritado', '«Senhor, por que estais irritado'),
  (
    'dar a posse da terra, onde. Correm leite e mel». Então o Senhor aplacou-se afastou',
    'dar a posse da terra onde correm leite e mel». Então o Senhor aplacou-se e afastou',
  ),
  ('foram curados, Então um deles', 'foram curados. Então um deles'),
  ('a tua fé te salvo.', 'a tua fé te salvou».'),
  (
    'Lembrai-vos, Senhor, da vossa aliança',
    'Lembrai-Vos, Senhor, da vossa aliança',
  ),
  (
    'De geração em geração, Senhor tendes sido',
    'De geração em geração, Senhor, tendes sido',
  ),
  ('quais são: a cópula,', 'quais são: a fornicação,'),
  (
    'e não tereis os desejos da carne; Pois a carne',
    'e não satisfareis os desejos da carne; pois a carne',
  ),
  (
    'O pão que Vos darei para a vida do mundo',
    'O pão que vos darei para a vida do mundo',
  ),
  ('e muito Povo.', 'e muito povo.'),
  ('encheu-se de Compaixão', 'encheu-se de compaixão'),
  (
    'Senhor é o excelso Deus e o excelso Rei',
    'O Senhor é o excelso Deus e o excelso Rei',
  ),
  (
    'tudo o que Ele fazia, Estava diante dele um homem hidrópico, Então',
    'tudo o que Ele fazia. Estava diante dele um homem hidrópico. Então',
  ),
  (
    'a escabelo dos teu pés»? Se, pois David',
    'a escabelo dos teus pés»? Se, pois, David',
  ),
  (
    'E ninguém pode responder-Lhe uma palavra',
    'E ninguém pôde responder-Lhe uma palavra',
  ),
  ('que o meu clamor chegue até vós', 'que o meu clamor chegue até Vós'),
  (
    'e o sopro da sua boca criou os espíritos celestiais.',
    'e o sopro da sua boca criou os espíritos celestiais. Aleluia, aleluia.',
  ),
  (
    'os que o caminho da Lei do Senhor',
    'os que andam no caminho da Lei do Senhor',
  ),
  ('vai para tua casal', 'vai para tua casa'),
  ('a um rei que, que rendo celebrar', 'a um rei que, querendo celebrar'),
  ('pecamos e não Obedecemos', 'pecamos e não obedecemos'),
  ('Hipócritas, porque me tentais', 'Hipócritas, por que me tentais'),
  (
    'sem vos preocupardes com quem quer que seja',
    'sem Vos preocupardes com quem quer que seja',
  ),
  (
    'por toda a barba de Aarão!',
    'por toda a barba de Aarão! Aleluia, aleluia. Os que temem o Senhor esperem n’Ele: Ele é o seu auxílio e o seu protetor. Aleluia.',
  ), // Qui timent Dóminum sperent in eo: adjútor et protéctor eórum est.
  ('Levantando-se então, Jesus segui-o', 'Levantando-se então, Jesus seguiu-o'),
  ('prestes a ser mães: ou a amamentar', 'prestes a ser mães ou a amamentar'),
  (
    'e nos livrou do poder das trevas, para nos transportarmos ao reino',
    'e nos livrou do poder das trevas, e nos transportou ao reino',
  ),
  (
    'Tal foi, ó Caná, de Galileia, o primeiro milagre',
    'Tal foi, em Caná da Galileia, o primeiro milagre',
  ),
  ('Levantai os corções', 'Levantai os corações'),
  ('C. ouco depois', 'C. Pouco depois'),
  ('C. chavam-se também', 'C. Achavam-se também'),
  ('depois que safram da terra', 'depois que saíram da terra'),
  ('Vos dignas-tes', 'Vos dignastes'),
  ('amá-los-ei di íntimo', 'amá-los-ei do íntimo'),
  ('de mode que compreendessem', 'de modo que compreendessem'),
  ('semelhante aoseu corpo', 'semelhante ao seu corpo'),
  ('Despois faz o sinal', 'Depois faz o sinal'),
  ('e celebando o dia', 'e celebrando o dia'),
  ('de Jabob', 'de Jacob'),
  ('de Jacób', 'de Jacob'),
  ('hinos de júblio', 'hinos de júbilo'),
  ('opróbio dos homens', 'opróbrio dos homens'),
  ('brilhante de gloória', 'brilhante de glória'),
  ('ao Espiríto Santo', 'ao Espírito Santo'),
  ('com o incesário', 'com o incensário'),
  ('não basterem', 'não bastarem'),
  ('onde se prostam', 'onde se prostram'),
  ('prostemo-nos', 'prostremo-nos'),
  ('prosta-se diante', 'prostra-se diante'),
  ('as ladaínhas', 'as ladainhas'),
  ('olhai favorávelmente', 'olhai favoravelmente'),
  ('canta a Liçao', 'canta a Lição'),
  ('adeantando-se', 'adiantando-se'),
  ('sobre os pulpitos', 'sobre os púlpitos'),
  ('no Coro Vêsperas', 'no Coro Vésperas'),
  ('o Clero reune-se', 'o Clero reúne-se'),
  ('Evêncio, Teodolo e Juvenal', 'Evêncio, Teódulo e Juvenal'),
  ('Mártires Mauricio e', 'Mártires Maurício e'),
  // Found by a spelling and grammar check with LanguageTool (2026-11) and
  // by looking for rare words one usual misreading of a scan turns into a
  // common word (rn/m, In/m, c/e), each read against the Latin.
  ('desfeita esta Inorada terrena', 'desfeita esta morada terrena'), // domo
  ('sujeitas aoseu império', 'sujeitas ao seu império'),
  ('ao Inundo para condenar', 'ao mundo para condenar'),
  ('crê n’Elc', 'crê n’Ele'),
  ('comela o Glória', 'começa o Glória'),
  ('afim de que', 'a fim de que'),
  ('paraseu louvor', 'para seu louvor'),
  ('pois elos vigiam', 'pois eles vigiam'),
  ('Eu serei sen Pai', 'Eu serei seu Pai'),
  ('Eu son o Deus', 'Eu sou o Deus'),
  ('maior socorro e alegreia', 'maior socorro e alegria'),
  ('Bem-aventuradourado', 'Bem-aventurado'),
  ('Ó pecado cie, Adão', 'Ó pecado de Adão'), // Adæ peccátum
  ('em vossa clemnência', 'em vossa clemência'),
  ('culto não consite', 'culto não consiste'),
  ('extendendo as mãos', 'estendendo as mãos'),
  ('no seu femur', 'no seu fêmur'),
  ('quaisquer fragramentos estiverem', 'quaisquer fragmentos que estiverem'),
  ('nos grangeie', 'nos granjeie'),
  ('suplicando-Vos humildement,', 'suplicando-Vos humildemente,'),
  ('rito da incensão', 'rito da incensação'),
  ('desde manhão até', 'desde a manhã até'),
  ('de mode algum', 'de modo algum'),
  ('conduzir à perfeiçãi', 'conduzir à perfeição'),
  ('mãe; pis está escrito', 'mãe; pois está escrito'),
  ('reprovarei a prodência', 'reprovarei a prudência'),
  ('se prostam ante', 'se prostram ante'),
  ('reconhceram', 'reconheceram'),
  ('vos regosijardes', 'vos regozijardes'),
  ('a remomende', 'a recomende'),
  ('torna a reverdescer', 'torna a reverdecer'),
  ('Meus rmãos', 'Meus irmãos'),
  ('dignamente este sacríficio', 'dignamente este sacrifício'),
  ('de que modo que imitemos tambe´m', 'de modo que imitemos também'),
  ('entregou voluntariemente', 'entregou voluntariamente'),
  ('aumentar o xervor', 'aumentar o fervor'),
  ('louvam unisonamente', 'louvam unissonamente'),
  // Found by comparing the translations of the same Latin, and odd characters.
  ('viverei e nanarei', 'viverei e narrarei'),
  (
    'Premunistes-lo com bênção de doçura',
    'Premuniste-lo com bênçãos de doçura',
  ),
  ('de preferências às', 'de preferência às'),
  ('nós, vosso servos', 'nós, vossos servos'),
  ('J0 12:10-36', 'Jo 12:10-36'),
  ('juntar-se a eles2 ainda', 'juntar-se a eles; ainda'),
  ('tudo o, que é justo', 'tudo o que é justo'),
  ('Lição Lição do Profeta', 'Lição do Profeta'),
  ('Naquele Naquele tempo', 'Naquele tempo'),
  ('eternidade.\\nPor Nosso Senhor', 'eternidade. Por Nosso Senhor'),
];

/// The [brazilianPhrases] and [portugueseTypos] found so far (the importers
/// report the others).
final brazilianPhrasesUsed = <String>{};

/// A sentence that asks why ("Porque me procuráveis?"): Brazilian usage
/// writes "Por que"; one that answers ("Porque ninguém nos ajustou.") keeps
/// "Porque".
final _whyQuestion = RegExp(
  r'(^|[«“"—(]\s*|[.!?;:]\s+)Porque(?=\s[^.!?»”]*\?)',
);

String _brazilianUsage(String s) {
  s = s.replaceAllMapped(_whyQuestion, (m) => '${m[1]}Por que');
  for (final (from, to) in [...brazilianPhrases, ...portugueseTypos]) {
    if (s.contains(from)) {
      s = s.replaceAll(from, to);
      brazilianPhrasesUsed.add(from);
    }
  }
  return s;
}

String _respell(String w) {
  final lower = w.toLowerCase();
  String? to = _words[lower];
  // Families: "baptismo", "baptizar"...; "mystério"; "abysmo".
  to ??= lower.startsWith('bapti')
      ? 'bati${lower.substring(5)}'
      : lower.startsWith('mystéri')
      ? 'mistéri${lower.substring(7)}'
      : lower.startsWith('abysm')
      ? 'abism${lower.substring(5)}'
      // The past tense: "celebrámos" → "celebramos".
      : lower.endsWith('ámos') && lower.length > 5
      ? '${lower.substring(0, lower.length - 4)}amos'
      : null;
  if (to == null) return w;
  if (w == w.toUpperCase() && w.length > 1) return to.toUpperCase();
  if (w[0] == w[0].toUpperCase()) return to[0].toUpperCase() + to.substring(1);
  return to;
}

/// [json] with [spelling] applied to every text in it (map values and list
/// items; not map keys, which are ids and section names).
Object? respellJson(Object? json, String Function(String) spelling) =>
    switch (json) {
      String s => spelling(s),
      List l => [for (final x in l) respellJson(x, spelling)],
      Map m => {
        for (final e in m.entries) e.key: respellJson(e.value, spelling),
      },
      _ => json,
    };

/// Spanish of the 18th century, as Scío's Bible (1797) writes it ("dixo",
/// "fué", "predicáron", "Jesu-Christo", "phariséos"), in modern spelling
/// ("dijo", "fue", "predicaron", "Jesucristo", "fariseos").
String modernSpanish(String s) => s
    .replaceAll(RegExp(r'Jesu[- ]Christo'), 'Jesucristo')
    // A word split in the module (Rev 7:8).
    .replaceAll('señalad os', 'señalados')
    // Misprints in the module, found by LanguageTool (John 10:38; 15:4; 17:9).
    .replaceAll('Y sino creedlo', 'Y si no, creedlo')
    .replaceAll('sino estuviere en la vid', 'si no estuviere en la vid')
    .replaceAll('porque tuyos sor:', 'porque tuyos son:')
    .replaceAllMapped(RegExp(r'[A-Za-zÀ-ÿ]+'), (m) => _modernWord(m[0]!));

/// DO's Spanish in today's spelling: the one-syllable past tenses written
/// with an accent before 1959 ("fué", "dió", "vió").
String modernSpanishAccents(String s) => s.replaceAllMapped(
  RegExp(r'(?<![A-Za-zÀ-ÿ])([Ff]ué|[Ff]uí|[DdVv]ió)(?![A-Za-zÀ-ÿ])'),
  (m) {
    final w = m[0]!, to = _monosyllables[w.toLowerCase()]!;
    return w[0] == w[0].toUpperCase()
        ? to[0].toUpperCase() + to.substring(1)
        : to;
  },
);

/// One-syllable words modern spelling writes without an accent. Those it
/// keeps to tell words apart (dé, sé, sí, tú, él, más, mí, té) stay.
const _monosyllables = {
  'á': 'a',
  'ó': 'o',
  'é': 'e',
  'ú': 'u',
  'fué': 'fue',
  'fuí': 'fui',
  'fé': 'fe',
  'dió': 'dio',
  'vió': 'vio',
  'dá': 'da',
  'vá': 'va',
  'vé': 've',
  'ví': 'vi',
  'dí': 'di',
  'há': 'ha',
  'tál': 'tal',
  'fáz': 'faz',
  'már': 'mar',
  'cón': 'con',
  'pór': 'por',
  'nó': 'no',
  'yó': 'yo',
  'ír': 'ir',
  'lá': 'la',
  'tí': 'ti',
  'tén': 'ten',
  'vén': 'ven',
  'dón': 'don',
  'dén': 'den',
  'dés': 'des',
  'vás': 'vas',
  'vés': 'ves',
  'és': 'es',
  'rá': 'ra',
  'piés': 'pies',
  'pié': 'pie',
};

/// Words with an x modern spelling writes as j though it does not follow
/// the rule below (an x after "e" at the start), and names in their modern
/// form.
const _spanishWords = {
  'exemplo': 'ejemplo',
  'exemplos': 'ejemplos',
  'joseph': 'josé',
  'jerusalem': 'jerusalén',
  'jerusalém': 'jerusalén',
  'israél': 'israel',
  'd': 'id', // Mk 16:15, "Id por todo el mundo" (the initial lost)
  'exámen': 'examen',
  'hácia': 'hacia',
  // Misprints or misreadings of Scío's text (2026-11).
  'hálle': 'halle',
  'mne': 'me',
  'poseyéndo': 'poseyendo',
  'puestra': 'nuestra',
  'yerdaderas': 'verdaderas',
  'ménos': 'menos',
  'muger': 'mujer',
  'mugeres': 'mujeres',
  'linage': 'linaje',
  'viage': 'viaje',
  'ageno': 'ajeno',
  'psalmo': 'salmo',
  'psalmos': 'salmos',
  'harpa': 'arpa',
  'harpas': 'arpas',
  'trahed': 'traed',
  'trahian': 'traían',
  'reprehendidas': 'reprendidas',
  'irreprehensibles': 'irreprensibles',
  'comprehender': 'comprender',
  'esplicaba': 'explicaba',
  'alhagado': 'halagado',
  'melchisedech': 'melquisedec',
  'eunucho': 'eunuco',
  'eunuchó': 'eunuco',
  'quotidiano': 'cotidiano',
  'betlehém': 'belén',
  'nazarét': 'nazaret',
  'genesarét': 'genesaret',
  'estevan': 'esteban',
  'natanaél': 'natanael',
  'abél': 'abel',
  'asér': 'aser',
  'issacár': 'isacar',
  'manná': 'maná',
  'imágen': 'imagen',
  'dijó': 'dijo',
  'córazon': 'corazón',
  'jesus': 'jesús',
  'despues': 'después',
  'tambien': 'también',
  'angeles': 'ángeles',
  'tenian': 'tenían',
  'podia': 'podía',
  'dejaria': 'dejaría',
  'crujian': 'crujían',
  'fria': 'fría',
  'etiopia': 'etiopía',
  'paralitico': 'paralítico',
  'paraliticos': 'paralíticos',
  'didimo': 'dídimo',
  'llamára': 'llamara',
  'alleluya': 'aleluya',
  'querais': 'queráis',
  'oisteis': 'oísteis',
  'mias': 'mías',
};

/// Old accents modern spelling drops, by whole word ("entónces").
const _spanishUnaccented = {
  'entónces': 'entonces',
  'órden': 'orden',
  'ésto': 'esto',
  'tóme': 'tome',
  'quéde': 'quede',
  'quíse': 'quise',
  'llóro': 'lloro',
  'repóso': 'reposo',
  'ligéra': 'ligera',
  'ciélo': 'cielo',
  'júdas': 'judas',
  'hécho': 'hecho',
  'trájo': 'trajo',
  'díles': 'diles',
  'apénas': 'apenas',
  'aprendéd': 'aprended',
  'traéd': 'traed',
  'sinagogás': 'sinagogas',
  'léjos': 'lejos',
};

String _modernWord(String w) {
  var l = w.toLowerCase();
  var to = _monosyllables[l] ?? _spanishWords[l];
  if (to == null) {
    var t = l
        // ch read as k (marked with a circumflex): "Châldéos" → "Caldeos".
        .replaceAllMapped(RegExp('ch([âêîôû])'), (m) => 'c${m[1]}')
        .replaceAll('â', 'a')
        .replaceAll('ê', 'e')
        .replaceAll('î', 'i')
        .replaceAll('ô', 'o')
        .replaceAll('û', 'u')
        .replaceAll('qü', 'cu')
        .replaceAll('chr', 'cr')
        .replaceAll('ph', 'f')
        .replaceAll('mf', 'nf')
        .replaceAll('th', 't')
        // y between consonants, as in Greek names: "Cyrenéo" → "Cireneo".
        .replaceAllMapped(
          RegExp('(?<=[bcdfghjklmnpqrstvz])y(?=[bcdfghjklmnpqrstvz])'),
          (m) => 'i',
        )
        // The past tense: "predicáron", "dixéron", "viniéron".
        .replaceAllMapped(
          RegExp(r'([áé])ron$'),
          (m) => '${m[1] == 'á' ? 'a' : 'e'}ron',
        )
        .replaceAllMapped(
          RegExp(r'([áé])ronl'),
          (m) => '${m[1] == 'á' ? 'a' : 'e'}ronl',
        )
        // "-éo", "-éa" ("Galiléa", "phariséos"): no accent now.
        .replaceAllMapped(RegExp(r'é([oa]s?)$'), (m) => 'e${m[1]}');
    // x for the j sound: between vowels (or after n), but not in learned
    // words ("examinar", "exhortar", "excelente") nor a few others.
    if (!const {
      'sexto',
      'sexta',
      'próximo',
      'próxima',
      'proximo',
      'felix',
      'polux',
      'arfaxad',
    }.contains(t)) {
      final learned =
          RegExp('^(in)?ex').hasMatch(t) &&
          !RegExp('^ex(er|ecut|ércit)').hasMatch(t);
      t = t.replaceAllMapped(
        RegExp('(?<=[aeiouáéíóún])x(?=[aeiouáéíóú])'),
        (m) => learned && m.start <= 2 ? 'x' : 'j',
      );
      if (RegExp('^ex(er|ecut|ércit)').hasMatch(t)) t = 'ej${t.substring(2)}';
      // "extrangero": the g of the time is a j now.
      t = t.replaceAll('extrang', 'extranj');
    }
    t = _spanishUnaccented[t] ?? _spanishWords[t] ?? _modernAccents(t);
    if (t != l) to = t;
  }
  if (to == null) return w;
  if (w.length > 1 && w == w.toUpperCase()) return to.toUpperCase();
  if (w[0] != w[0].toLowerCase()) return to[0].toUpperCase() + to.substring(1);
  return to;
}

int _syllables(String w) => RegExp('[aeiouáéíóú]+').allMatches(w).length;

/// The old spelling's accents and letters that modern Spanish writes
/// otherwise, by regular rules (lower-case [w]).
String _modernAccents(String w) {
  var t = w
      // "quando", "qual", "quatro": qu before a or o is cu.
      .replaceAllMapped(RegExp('qu([aáoó])'), (m) => 'cu${m[1]}')
      // "reyno", "deleytes", "ayrarse": y after a vowel, before a
      // consonant, is i.
      .replaceAllMapped(
        RegExp('(?<=[aeou])y(?=[bcdfgjklmnprstvz])'),
        (m) => 'i',
      )
      // The future subjunctive and others the time accented: "creyére",
      // "recibiére", "fuére", "estuviéreis"; "matásteis"; "resucitáse".
      .replaceAllMapped(
        RegExp(r'([áéí])(re|ren|reis|remos|steis|se|sen|seis)$'),
        (m) => '${_plainVowel(m[1]!)}${m[2]}',
      )
      .replaceAll(RegExp('rémos\$'), 'remos');
  if (RegExp('[áéíóú]').hasMatch(t)) return t;
  // Words modern spelling accents and the old did not.
  if (t.length >= 5 && RegExp(r'(?<=[^aeiou])ion$').hasMatch(t)) {
    return '${t.substring(0, t.length - 3)}ión'; // "consolacion"
  }
  if (t == 'creeis' || t == 'leeis') return '${t.substring(0, 3)}éis';
  if (t.length >= 5 &&
      RegExp(r'[^aeiouy](ais|eis)$').hasMatch(t) &&
      // Not where the stress is before the ending: "estuviereis",
      // "fuisteis", "fueseis", "erais".
      !RegExp(r'(r|st|s)(ais|eis)$').hasMatch(t) &&
      !const {'seis'}.contains(t)) {
    // The second person plural: "sabeis", "temais".
    final last = t.length - 3;
    return '${t.substring(0, last)}${t[last] == 'a' ? 'á' : 'é'}is';
  }
  if (_syllables(t) >= 2 &&
      RegExp(r'[^aeiou](on|in|un)$').hasMatch(t) &&
      // Not the past tense: "dijeron", "predicaron".
      !RegExp(r'[ae]ron$').hasMatch(t)) {
    // "corazon", "galardon", "algun", "celemin".
    final last = t.length - 2;
    return '${t.substring(0, last)}${_accented(t[last])}${t.substring(last + 1)}';
  }
  return t;
}

String _plainVowel(String v) =>
    {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u'}[v] ?? v;

String _accented(String v) =>
    {'a': 'á', 'e': 'é', 'i': 'í', 'o': 'ó', 'u': 'ú'}[v] ?? v;

/// Scío's imperfects without their accent ("habia", "decian"), written as
/// the same text writes them elsewhere ("había", "decían"): a word ending in
/// -ia, -ias, -ian, -iamos or -iais, with no other accent, takes the
/// accented form when [texts] have it. Nouns ("gloria", "Asia") never occur
/// accented, so they are left alone; a plain form commoner than the
/// accented one is too. Returns the texts so mended.
List<String> spanishImperfectAccents(List<String> texts) {
  final word = RegExp(r'[A-Za-zÀ-ÿ]+');
  final seen = <String, int>{};
  for (final t in texts) {
    for (final m in word.allMatches(t)) {
      seen.update(m[0]!.toLowerCase(), (n) => n + 1, ifAbsent: () => 1);
    }
  }
  final ending = RegExp(r'^([a-zñü]*[^aeiouí])i(a|as|an|amos|ais)$');
  String mend(String w) {
    final l = w.toLowerCase();
    final m = ending.firstMatch(l);
    if (m == null || RegExp('[áéíóú]').hasMatch(l)) return w;
    final to = '${m[1]}í${m[2]}';
    // The plural of "gloria", not "(te) glorías".
    if (l == 'glorias') return w;
    // A word that is also a word of its own ("media", half; "medía",
    // measured) is left as it is when the plain form is the commoner.
    if ((seen[to] ?? 0) < (seen[l] ?? 0)) return w;
    return w[0] == w[0].toUpperCase()
        ? to[0].toUpperCase() + to.substring(1)
        : to;
  }

  return [for (final t in texts) t.replaceAllMapped(word, (m) => mend(m[0]!))];
}
