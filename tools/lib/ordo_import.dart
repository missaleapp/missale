/// Imports the Ordinary of the Mass (`Ordo/Ordo.txt`) in every language:
/// resolves DO includes, applies source fixes, keeps the block structure
/// identical across languages and aligns translations with the Latin.
library;

import 'do_parser.dart';
import 'do_source.dart';
import 'languages.dart';
import 'line_hash.dart';
import 'translation_align.dart';

/// DO include names in Ordo.txt -> entry names in Prayers.txt.
const includeAliases = {
  'DominusVobiscum': 'Dominus vobiscum',
  'Gloria': 'Gloria',
  'Ultimaev': 'Ultima Evangelium',
  'Communio_Populi': 'Communio_Populi',
};

/// Corrections to the source text, per language (after normalization).
/// Corrections inside lines, found by reading the Ordinary against the
/// Latin (2026-11). Matched in DO's own spelling (the Portuguese is made
/// Brazilian afterwards).
const phraseFixes = <String, List<(String, String)>>{
  // The signs of the cross the rubrics call for, which the Missal prints
  // and DO's Latin leaves out (its Gloria has its own).
  'la': [
    ('Et vitam ventúri sæculi. Amen.', 'Et vitam ✠ ventúri sæculi. Amen.'),
    (
      'Benedíctus, qui venit in nómine Dómini.',
      'Benedíctus ✠ qui venit in nómine Dómini.',
    ),
  ],
  'en': [
    ('Clease my heart', 'Cleanse my heart'),
    ('Giving the censor', 'Giving the censer'),
    ('wonderous works', 'wondrous works'),
    ('middle of the alter', 'middle of the altar'),
    ('rises; than bowing', 'rises; then bowing'),
    // The consecration of the chalice: "item tibi grátias agens".
    (
      'He blessed ✠, and gave it to His disciples, saying: Take and drink',
      'again giving thanks to Thee, He blessed ✠ it, and gave it to His disciples, saying: Take and drink',
    ),
    // "per manus sancti Angeli tui".
    (
      'by the hands of Thy holy Angels to Thine altar',
      'by the hands of Thy holy Angel to Thine altar',
    ),
    (
      'In Masses for the Dead, he says twice, instead of Miserere nobis: have mercy on us. Grant them rest. And lastly: Grant them eternal rest.',
      'In Masses for the Dead, instead of have mercy on us he says twice grant them rest, and the third time grant them eternal rest.',
    ),
    ('the world, Grant them rest.', 'the world, grant them rest.'),
    (
      'the world, Grant them eternal rest.',
      'the world, grant them eternal rest.',
    ),
    (
      'After which the priest communicates those who are to communicate, if there be any, saying:',
      'The priest genuflects again and, with his hands joined, turning to the people at the Gospel side, says:',
    ),
  ],
  'de': [
    ('dem heiligen Johannes des Täufer', 'dem heiligen Johannes dem Täufer'),
    ('den heiligen Johannes des Täufer', 'den heiligen Johannes den Täufer'),
    (
      'Ehre sei Gott in der Höhe Und auf Erden',
      'Ehre sei Gott in der Höhe. Und auf Erden',
    ),
    (
      'du allein der Höchste, Jesus Christus',
      'du allein der Herr, du allein der Höchste, Jesus Christus',
    ), // Tu solus Dóminus
    ('Beim sagen des', 'Beim Sagen des'),
    ('beziechnet er sich', 'bezeichnet er sich'),
    ('die Art der Messer vorschreibt', 'die Art der Messe vorschreibt'),
    (
      'Ich glaube an den einen Gott. Den allmächtigen Vater',
      'Ich glaube an den einen Gott, den allmächtigen Vater',
    ),
    (
      'Gekreuzigt wurde er sogar für uns',
      'Gekreuzigt wurde er auch für uns',
    ), // étiam
    (
      'wunderbar erschaffen und noch wunderbarer erschaffen und noch wunderbarer erneuert',
      'wunderbar erschaffen und noch wunderbarer erneuert',
    ),
    ('⟦Tunc, detecto Calice, dicit:⟧ v. ', ''),
    (
      'unterschreibt ihn mit der rechten Hand mit dem Kreuzzeichen',
      'bezeichnet ihn mit der rechten Hand mit dem Kreuzzeichen',
    ),
    (
      'Der Friede des Herrn sei allezeit mit euch.',
      'Der Friede ✠ des Herrn sei ✠ allezeit mit ✠ euch.',
    ),
    ('der Welt: Gib uns den Frieden.', 'der Welt: gib uns den Frieden.'),
    ('gnädig Frieden Einheit', 'gnädig Frieden und Einheit'),
    ('hochheiliges Fleich und Blut', 'hochheiliges Fleisch und Blut'),
    ('in der Einheit des Hl. Geiste,', 'in der Einheit des Hl. Geistes,'),
    ('eingehst unter meinem Dache', 'eingehst unter mein Dach'),
    ('Herr, daß laß uns', 'Herr, das laß uns'),
    ('laß keine Sündenmakel', 'laß keinen Sündenmakel'),
    ('für die es darbrachte', 'für die ich es dargebracht habe'),
    // The Amens of the Leonine prayers, each at its own prayer's end.
    (
      'Durch Ihn, Christus, unsern Herrn.',
      'Durch Christus, unsern Herrn. Amen.',
    ),
    ('Amen. Heiliger Erzengel Michael', 'Heiliger Erzengel Michael'),
  ],
  'pt': [
    (
      'perdoar os nossos pecados',
      'perdoar todos os meus pecados',
    ), // ómnia peccáta mea
    // The Munda cor: "purificai" (munda), and its conclusion.
    (
      'Ó omnipotente Deus, assim como purificastes os lábios do Profeta Isaías com uma brasa de fogo, assim também purificais agora o meu coração e os meus lábios. Dignai-Vos, pela vossa benigna misericórdia, purificar-me inteiramente, para que possa',
      'Purificai o meu coração e os meus lábios, ó omnipotente Deus, que purificastes os lábios do Profeta Isaías com uma brasa ardente; dignai-Vos, pela vossa benigna misericórdia, purificar-me de tal modo que possa',
    ),
    (
      'o vosso Evangelho. Por Cristo Nosso Senhor. Amém.',
      'o vosso santo Evangelho. Por Cristo, Nosso Senhor. Amém.',
    ),
    (
      'anunciar o vosso Evangelho. Amém.',
      'anunciar o vosso santo Evangelho. Por Cristo, Nosso Senhor. Amém.',
    ),
    (
      'o vosso Evangelho. Amém.',
      'o vosso santo Evangelho. Por Cristo, Nosso Senhor. Amém.',
    ),
    // The blessing of the deacon: one Amen, at the end.
    (
      'possas digna e devidamente anunciar o seu Evangelho. Amém.',
      'possas digna e devidamente anunciar o seu Evangelho:',
    ),
    ('exalta os fiéis', 'exorta os fiéis'),
    ('Não deixes que o meu coração', 'Não deixeis que o meu coração'),
    ('Hossana nas alturas', 'Hosana nas alturas'),
    ('Consagração do Hóstia', 'Consagração da Hóstia'),
    ('afastadas, contínua', 'afastadas, continua'),
    // "Submittit Patenam Hostiæ, discooperit Calicem, genuflectit, surgit,
    // accipit Hostiam, et eam super Calicem tenens utraque manu, frangit".
    (
      'O Sacerdote descobre o Cálice, genuflecte, que ergue até ao cimo do cálice.',
      'O Sacerdote põe a patena sob a Hóstia, descobre o Cálice, genuflete, levanta-se, toma a Hóstia e, segurando-a com ambas as mãos sobre o Cálice, parte-a ao meio, dizendo:',
    ),
    // "líbera me … ab ómnibus iniquitátibus meis, et univérsis malis".
    (
      'livrai-nos de todos os males por este vosso sacrossanto Corpo e Sangue.',
      'livrai-me, por este vosso sacrossanto Corpo e Sangue, de todas as minhas iniquidades e de todos os males.',
    ),
    ('o vosso sangue, que bebi', 'o vosso Sangue, que bebi'),
    (
      'a homenagem da minha escravidão',
      'a homenagem da minha servidão',
    ), // servitútis
    ('seja aceite por Vós', 'seja aceito por Vós'),
    (
      'e pela exaltação da santa Madre',
      'e pela liberdade e exaltação da santa Madre',
    ),
    ('para perdição das almas.', 'para perdição das almas. Amém.'),
    ('dos séculos. Amen.', 'dos séculos. Amém.'),
    ('para a vida eterna. Amen.', 'para a vida eterna. Amém.'),
  ],
  'fr': [
    ('Je crois en un seul Dieu. Le Père', 'Je crois en un seul Dieu, le Père'),
    ('Je crois l’Église', 'Je crois en l’Église'),
    (
      'pour chercher des excuses au péché,',
      'pour chercher des excuses au péché.',
    ),
    // The Indulgentiam over the communicants: vobis, vestrórum.
    (
      "nous accorde ✠ le pardon, ✠ l'absolution et la rémission de nos péchés",
      'vous accorde ✠ le pardon, ✠ l’absolution et la rémission de vos péchés',
    ),
    // The Amens of the Leonine prayers, each at its own prayer's end.
    (
      'notre Sainte Mère l’Église. Par le même Christ notre Seigneur.',
      'notre Sainte Mère l’Église. Par le même Christ notre Seigneur. Ainsi soit-il.',
    ),
    (
      'Ainsi soit-il. Saint Michel Archange, défendez nous',
      'Saint Michel Archange, défendez-nous',
    ),
    (
      'les autre esprits mauvais qui rodent',
      'les autres esprits mauvais qui rôdent',
    ),
    ('en vue de perdre les âmes.', 'en vue de perdre les âmes. Ainsi soit-il.'),
    ('Ainsi soit-il. Cœur Sacré de Jésus,', 'Cœur Sacré de Jésus,'),
    ('sur le milieur de', 'sur le milieu de'),
    ('Au messes des défunts', 'Aux messes des défunts'),
    ('à la Cène du Seigneur inclu,', 'à la Cène du Seigneur inclus,'),
    ('Il les joints devant', 'Il les joint devant'),
    ('pour lequels il', 'pour lesquels il'),
    ('les index et les pouves', 'les index et les pouces'),
    ('aux messes pointificales', 'aux messes pontificales'),
    ('un sur son froont', 'un sur son front'),
    ('; ! les fidèles', '; les fidèles'),
  ],
  'es': [
    (
      'padeció y fue sepultado bajo el poder de Poncio Pilato',
      'padeció bajo el poder de Poncio Pilato y fue sepultado',
    ),
    ('Creo en un solo Dios. Padre', 'Creo en un solo Dios, Padre'),
    ('Por Jesucrito', 'Por Jesucristo'),
    ('que Vos has bendecido', 'que Vos habéis bendecido'),
    ('no hay más que crimer', 'no hay más que crimen'),
    (
      'En cambio yo he amado la inocencia',
      'Mas yo he andado en mi inocencia',
    ), // ingréssus sum
    ('Pedro y pablo', 'Pedro y Pablo'),
    ('All acabar', 'Al acabar'),
    ('En segudia', 'En seguida'),
    ('se descrubre', 'se descubre'),
    ('sello dela fe', 'sello de la fe'),
    ('purificarrla', 'purificarla'),
    ('trres golpes', 'tres golpes'),
    ('no miréis nuestros pecados', 'no miréis mis pecados'), // peccáta mea
    ('las dos mitados', 'las dos mitades'),
    ('el que va a comulga dice', 'el que va a comulgar dice'),
    ('Sacramentos. vos que', 'Sacramentos. Vos que'),
    ('Idos, La misa ha terminado.', 'Idos, la Misa ha terminado.'),
    ('Hace la Signo de la Cruz', 'Hace el signo de la Cruz'),
    ('⟦Prosternarse⟧', '⟦Aquí se hace genuflexión⟧'), // genuflectit
    ('Amén._', 'Amén.'),
    (
      'Señor, muéstranos tu misericordia.',
      'Mostradnos, Señor, vuestra misericordia.',
    ),
    ('El Señor sea con vosotros.', 'El Señor esté con vosotros.'),
    ('Bendice, reverendo padre.', 'Bendecid, reverendo padre.'),
  ],
};

/// Corrections of the translation's line at the place of a Latin line (the
/// Latin's opening → the line), where the translation repeats one text for
/// two Latin ones: DO's Spanish gives the server's Confiteor and
/// Misereatur for the priest's.
const pairedFixes = <String, Map<String, String>>{
  'es': {
    'Confíteor Deo omnipoténti, beátæ Maríæ semper Vírgini, beáto Michaéli Archángelo, beáto Joánni Baptístæ, sanctis Apóstolis Petro et Paulo, ómnibus Sanctis, et vobis, fratres':
        'Yo pecador me confieso a Dios todopoderoso, a la bienaventurada siempre Virgen María, al bienaventurado San Miguel Arcángel, al bienaventurado San Juan Bautista, a los santos Apóstoles San Pedro y San Pablo, a todos los Santos y a vosotros, hermanos, que pequé mucho con el pensamiento, palabra y obra; ⟦dándose en el pecho tres veces⟧ por mi culpa, por mi culpa, por mi grandísima culpa. Por tanto, ruego a la bienaventurada siempre Virgen María, al bienaventurado San Miguel Arcángel, al bienaventurado San Juan Bautista, a los Santos Apóstoles San Pedro y San Pablo, a todos los Santos y a vosotros, hermanos, que roguéis por mí a Dios Nuestro Señor.',
    'Misereátur tui':
        'Dios todopoderoso tenga misericordia de ti y, perdonados tus pecados, te lleve a la vida eterna.',
    'Pax tecum': 'La paz sea contigo.',
  },
  // DO's French gives the priest's Confiteor ("à vous, mes frères") for the
  // server's (tibi, pater).
  'fr': {
    'Confíteor Deo omnipoténti, beátæ Maríæ semper Vírgini, beáto Michaéli Archángelo, beáto Joánni Baptístæ, sanctis Apóstolis Petro et Paulo, ómnibus Sanctis, et tibi, pater':
        'Je confesse à Dieu tout-puissant, à la bienheureuse Marie toujours vierge, à saint Michel Archange, à saint Jean-Baptiste, aux saints apôtres Pierre et Paul, à tous les saints, et à vous, mon Père, que j’ai beaucoup péché, en pensée, en parole et par action. ⟦On se frappe trois fois la poitrine en disant :⟧ C’est ma faute, c’est ma faute, c’est ma très grande faute. C’est pourquoi je supplie la bienheureuse Marie toujours vierge, saint Michel Archange, saint Jean-Baptiste, les saints apôtres Pierre et Paul, tous les saints et vous, mon Père, de prier pour moi le Seigneur notre Dieu.',
  },
};

const textFixes = {
  // The Missal prints three crosses here (made over the chalice with the
  // particle); DO's Latin omits them while its translations keep them.
  'la': {
    'Pax Dómini sit semper vobíscum.': 'Pax ✠ Dómini sit ✠ semper vobís ✠ cum.',
  },
  'pt': {
    // A heading DO's Portuguese leaves in English.
    'Psalm 25. 6-12': 'Salmo 25, 6-12',
    'Amen': 'Amém',
    'Em nome do Pai, e do Filho, e do Espírito Santo. Amém.':
        'em nome do Pai, e do Filho, ✠ e do Espírito Santo. Amém.',
    // DO's Portuguese follows its English ("if there be any"); from the
    // Latin: "Sacerdos iterum genuflectit, et manibus junctis vertens se ad
    // populum in cornu Evangelii, dicit".
    'Depois o Padre dá a Comunhão aos que estão para comungar, se alguns, dizendo:':
        'O sacerdote genuflete novamente e, de mãos juntas, voltando-se para o povo do lado do Evangelho, diz:',
  },
  'es': {
    'Amen': 'Amén',
    // "Dóminus sit in corde tuo … ut … annúnties": the priest blesses the
    // deacon (the priest's own "Bendecidme, Señor. El Señor esté en mi
    // corazón…" stays); one Amen, at the end.
    'El Señor esté en mi corazón y en mis labios para anunciar dignamente y como es debido su santo Evangelio. Amén.':
        'El Señor esté en tu corazón y en tus labios, para que anuncies dignamente y como es debido su santo Evangelio:',
    'En el Nombre del Padre, y del Hijo y del Espíritu Santo. Amén.':
        'en el nombre del Padre, y del Hijo, ✠ y del Espíritu Santo. Amén.',
    // Five prayers DO's Spanish words as Ribera's Misal diario (1957, under
    // copyright) does and the public-domain missals do not (data/SOURCES.md,
    // "The translations of the Ordinary"): translated from the Latin for this
    // missal (2026-11). DO's had the prayer for peace's "peccata mea" as
    // "nuestros pecados" and the Placeat's "obsequium servitutis meae" as
    // "el tributo de vuestro sacerdote".
    'hash:4d7593fd59749732':
        'Limpiad mi corazón y mis labios, Dios todopoderoso, que limpiasteis con una brasa encendida los labios del profeta Isaías: dignaos limpiarme con vuestra benigna misericordia de tal modo que pueda anunciar dignamente vuestro santo Evangelio. Por Cristo nuestro Señor. Amén.',
    'hash:7f2da7d15ecc7ed4':
        'Entre los inocentes lavaré mis manos, y rodearé vuestro altar, Señor, para oír la voz de alabanza y contar todas vuestras maravillas. Señor, he amado la hermosura de vuestra casa y el lugar donde habita vuestra gloria. No perdáis, oh Dios, mi alma con los impíos, ni mi vida con los hombres sanguinarios, en cuyas manos está la iniquidad, y cuya diestra está llena de dádivas. Mas yo he andado en mi inocencia: rescatadme y tened misericordia de mí. Mi pie se ha mantenido en el camino recto: en las asambleas os bendeciré, Señor.',
    'hash:0caf848ad7bda244':
        'Sobre ellos dignaos mirar con rostro propicio y sereno, y tenerlos por gratos, así como tuvisteis a bien tener por gratos los dones de vuestro siervo, el justo Abel, y el sacrificio de nuestro patriarca Abrahán, y el que os ofreció vuestro sumo sacerdote Melquisedec: santo sacrificio, hostia inmaculada.',
    'hash:f7d983efa6150eea':
        'Señor Jesucristo, que dijisteis a vuestros Apóstoles: La paz os dejo, mi paz os doy; no miréis mis pecados, sino la fe de vuestra Iglesia, y dignaos pacificarla y congregarla en la unidad según vuestra voluntad. Que vivís y reináis, Dios, por todos los siglos de los siglos. Amén.',
    'hash:19c9c37acb250973':
        'Séaos grato, Trinidad santa, el homenaje de mi servidumbre, y haced que el sacrificio que yo, indigno, he ofrecido a los ojos de vuestra majestad, os sea aceptable, y que, por vuestra misericordia, sea propiciatorio para mí y para todos aquellos por quienes lo he ofrecido. Por Cristo nuestro Señor. Amén.',
    // Rubrics DO's Spanish takes word for word from Ribera's explanatory
    // notes (the same book): translated from the Latin rubrics instead.
    'hash:2dfbde8da7e66d3e':
        'Después besa el altar en el medio y, vuelto hacia el pueblo, dice:',
    'hash:70bd67c4d2c79622':
        'Después, haciendo una cruz con la misma patena, deja la Hostia sobre el corporal. El diácono sirve el vino y el subdiácono el agua en el cáliz; o, si la Misa es rezada, el sacerdote echa uno y otra, y bendice con la señal de la cruz el agua que ha de mezclarse en el cáliz (en las Misas de difuntos no la bendice), diciendo:',
    'hash:28336e32715b6e10':
        'Después toma el cáliz y lo ofrece, diciendo:',
    'hash:6db59020aa7a3984':
        'Erguido, extiende las manos y, elevándolas, las junta; alza los ojos al cielo, los baja en seguida y dice:',
    'hash:7e83cf45ee2488d3':
        'Después besa el altar y, vuelto hacia el pueblo, extendiendo y juntando las manos, dice en voz un poco elevada:',
    'hash:ffd7986e2b6538e7':
        'Teniendo las manos extendidas sobre las ofrendas, dice:',
    'hash:6e96adef1e02197d':
        'Después, con las manos separadas, dice:',
    'hash:1e68091d8ab4e882':
        'Deja la Hostia, cubre el cáliz con la palia, hace genuflexión, se levanta y dice en voz inteligible o canta:',
    'hash:4c3ea8e5003d167e':
        'Pone la patena bajo la Hostia, descubre el cáliz, hace genuflexión, se levanta, toma la Hostia y, teniéndola con ambas manos sobre el cáliz, la parte por la mitad, diciendo:',
    'hash:f382293852fb2a00':
        'Pone sobre la patena la mitad que tiene en la mano derecha. Después, de la parte que le quedó en la izquierda, parte una partícula, diciendo:',
    'hash:b57b051aa59dd555':
        'Después, con las manos juntas sobre el altar e inclinado, dice en secreto las oraciones siguientes:',
    'hash:db73b4dda92faaf5':
        'Después, signándose con la Hostia sobre la patena, dice:',
    'hash:a289f8e57b3776ac':
        'Después descubre el cáliz, hace genuflexión, recoge los fragmentos, si los hay, y limpia la patena sobre el cáliz, diciendo entretanto:',
    'hash:70b494054dbde226':
        'Toma el cáliz con la mano derecha y, signándose con él, dice:',
    'hash:e0ddd899784f6c8c':
        'Entretanto presenta el cáliz al ministro, que echa en él un poco de vino, con el que se purifica; después prosigue:',
  },
  'fr': {
    'Que le Seigneur soit dans mon cœur et sur mes lèvres, afin que j’annonce dignement et convenablement son Évangile. Ainsi soit-il. Au nom du Père, du Fils, ✠ et du Saint-Esprit. Ainsi soit-il.':
        'Que le Seigneur soit dans ton cœur et sur tes lèvres, afin que tu annonces dignement et convenablement son Évangile : au nom du Père, du Fils, ✠ et du Saint-Esprit. Ainsi soit-il.',
    // Rubrics DO's French leaves in Latin.
    'Postea Sacerdos, junctis manibus, facit absolutionem, dicens:':
        'Puis le prêtre, les mains jointes, donne l’absolution, en disant:',
    'Et extendens ac jungens manus, clara voce dicit:':
        'Puis, étendant et joignant les mains, il dit à voix haute:',
    'Commemoratio pro vivis': 'Mémento des vivants',
    'Joann. 1, 1-14': 'Jean 1, 1-14',
    // The passages it names are in italics in DO, which the app does not
    // keep (its italics mean "translation"): named instead.
    'On incline la tête quand il dit les passages en italiques. Si la messe est lue, les fidèles peuvent le réciter avec le célébrant.':
        'On incline la tête à « Dieu » au début, à « nous vous adorons », '
        '« nous vous rendons grâces », « Jésus-Christ » et « accueillez notre '
        'prière ». Si la messe est lue, les fidèles peuvent le réciter avec '
        'le célébrant.',
  },
  // Prayers DO's German leaves in Latin (the Canon among them), translated
  // from the Latin for this missal (2026-11; to be reviewed), and typos in
  // its German. The inline rubric stays as the Latin
  // writes it: a translation's own copy is not shown.
  'de': {
    'In Missis Defunctorum, et in Missis de Tempore a Dominica Passionis usque ad Sabbatum sanctum exclusive, omittitur Psalmus Júdica me, Deus, cum Glória Patri, et repetitione Antiphonæ, sed dicto In nómine Patris, Introíbo, et Adjutórium, fit conféssio, ut sequitur:':
        'In den Totenmessen und in den Messen der Zeit vom Passionssonntag bis zum Karsamstag ausschließlich werden der Psalm Júdica me, Deus mit dem Glória Patri und die Wiederholung der Antiphon ausgelassen; nach dem In nómine Patris, dem Introíbo und dem Adjutórium folgt das Schuldbekenntnis wie unten:',
    'Sacerdos, accedit ad cornu Epistolae et, signans se signo crucis, intelligibili voce incipit antiphonam ad Introitum:':
        'Der Priester geht zur Epistelseite, bezeichnet sich mit dem Kreuzzeichen und beginnt mit vernehmlicher Stimme die Antiphon zum Introitus:',
    'Et pronuntians: Aus dem heiligen Evangelium nach N., pollice dexteræ manus signat librum in principio Evangelii, quod est lecturus, deinde seipsum in fronte, ore et pectore: et dum Ministri respondent Glória tibi, Dómine, incensat ter librum, postea prosequitur Evangelium junctis manibus. Quo finito, Subdiaconus defert librum Sacerdoti, qui osculatur Evangelium, dicens:':
        'Bei den Worten „Aus dem heiligen Evangelium nach N.“ bezeichnet er mit dem Daumen der rechten Hand das Buch am Anfang des Evangeliums, das er lesen wird, dann sich selbst auf Stirn, Mund und Brust; und während die Altardiener antworten „Ehre sei Dir, o Herr“, beräuchert er das Buch dreimal und fährt dann mit gefalteten Händen im Evangelium fort. Danach bringt der Subdiakon das Buch dem Priester, der das Evangelium küsst und spricht:',
    'Si vero Sacerdos sine Diacono et Subdiacono celebrat, de-lato libro ad aliud cornu Altaris, inclinatus in medio, junctis manibus dicit:':
        'Zelebriert der Priester aber ohne Diakon und Subdiakon, so spricht er, nachdem das Buch auf die andere Seite des Altars gebracht ist, in der Mitte geneigt, mit gefalteten Händen:',
    'Et pronuntians: Aus dem heiligen Evangelium nach N., signat librum, et se in fronte, ore et pectore, et legit Evangelium, ut dictum est. Quo finito, respondet Minister: Laus tibi, Christe, et Sacerdos osculatur Evangelium, dicens: per evangelica dicta, ut supra.':
        'Bei den Worten „Aus dem heiligen Evangelium nach N.“ bezeichnet er das Buch und sich selbst auf Stirn, Mund und Brust und liest das Evangelium, wie gesagt. Danach antwortet der Ministrant: „Lob sei Dir, o Christus“, und der Priester küsst das Evangelium und spricht: „Durch die Worte des Evangeliums…“, wie oben.',
    'Quo dicto. si est Missa sollemnis, Diaconus porrigit Celebranti Patenam cum Hostia: si privata, Sacerdos ipse accipit Patenam cum Hostia, quam offerens, dicit:':
        'Danach reicht im Hochamt der Diakon dem Zelebranten die Patene mit der Hostie; in der stillen Messe nimmt der Priester selbst die Patene mit der Hostie, opfert sie auf und spricht:',
    'Erectus expandit manus, easque in altum porrectas jungens, elevátis ad coelum oculis et statim demissis, dicit:':
        'Aufgerichtet breitet er die Hände aus, erhebt und faltet sie, blickt zum Himmel auf und sogleich wieder nieder und spricht:',
    'Quibus finitis, cum pervenerit ad conclusionem, clara voce dicit: Per ómnia saecula sæculórum, cum Præfatione, ut in sequentibus. Præfationem incipit ambabus manibus positis hinc inde super Altare: quas aliquantulum elevat, cum dicit: Sursum corda. Jungit eas ante pectus, et caput inclinat, cum dicit: Grátias agamus Dómino, Deo nostro. Deinde disjungit manus, et disjunctas tenet usque ad finem Præfationis: qua finita, iterum jungit eas, et inclinatus dicit: Sanctus. Et cum dicit: Benedíctus, qui venit, signum crucis sibi producit a fronte ad pectus.':
        'Sind sie beendet, spricht er beim Schluss mit lauter Stimme „Von Ewigkeit zu Ewigkeit“ und die Präfation wie folgt. Die Präfation beginnt er, beide Hände zu beiden Seiten auf den Altar gelegt; er erhebt sie ein wenig bei „Erhebet die Herzen“, faltet sie vor der Brust und neigt das Haupt bei „Lasset uns danken dem Herrn, unserm Gott“. Dann breitet er die Hände aus und hält sie ausgebreitet bis zum Ende der Präfation; danach faltet er sie wieder und spricht geneigt „Heilig“. Bei „Hochgelobt sei, der da kommt“ bezeichnet er sich mit dem Kreuzzeichen von der Stirn zur Brust.',
    'Deinde faciens crucem cum eadem Patena, deponit Hostiam super Corporale. Diaconus ministrat vinum, Subdiaconus aquam in Calice: vel si privata est Missa, utrumque infundií Sacerdos, et aquam miscendam in Calice benedicit signo crucis, dicens:':
        'Dann macht er mit der Patene das Kreuzzeichen und legt die Hostie auf das Korporale. Der Diakon gießt Wein, der Subdiakon Wasser in den Kelch; in der stillen Messe gießt der Priester beides ein und segnet das Wasser, das beigemischt wird, mit dem Kreuzzeichen und spricht:',
    'Elevans parum Calicem cum Hostia, dicit:':
        'Er erhebt den Kelch mit der Hostie ein wenig und spricht:',
    'In Missis Defunctorum non datur pax, neque dicitur Oratio Domine Jesu Christe, qui dixisti.':
        'In den Totenmessen wird der Friede nicht gegeben und das Gebet „Herr Jesus Christus, der Du gesagt hast“ nicht gesprochen.',
    'Osculatur Altare': 'Er küsst den Altar und spricht, zum Volk gewandt:',
    'Deinde Sacerdos in cornu Evangelii, junctis manibus dicit:':
        'Dann spricht der Priester auf der Evangelienseite mit gefalteten Händen:',
    'Amen,': 'Amen.',
    'Und mit deinem Geiste,': 'Und mit deinem Geiste.',
    'Benedícite, pater reverénde': 'Segnet, hochwürdiger Vater.',
    'Jube, Dómine, benedícere. Dóminus sit in corde meo et in lábiis meis: ut digne et competénter annúntiem Evangélium suum. Amen.':
        'Herr, gib mir den Segen. Der Herr sei in meinem Herzen und auf '
        'meinen Lippen, damit ich würdig und recht sein Evangelium verkünde. '
        'Amen.',
    'Per intercessiónem beáti Michaélis Archángeli, stantis a dextris altáris incénsi, et ómnium electórum suórum, incénsum istud dignétur Dóminus bene ✠ dícere, et in odórem suavitátis accípere. Per Christum, Dóminum nostrum. Amen.':
        'Auf die Fürsprache des heiligen Erzengels Michael, der zur Rechten '
        'des Rauchopferaltars steht, und aller seiner Auserwählten möge der '
        'Herr diesen Weihrauch seg ✠ nen und als lieblichen Wohlgeruch '
        'annehmen. Durch Christus, unsern Herrn. Amen.',
    'Incénsum istud a te benedíctum ascéndat ad te, Dómine: et descéndat super nos misericórdia tua.':
        'Dieser von Dir gesegnete Weihrauch steige zu Dir empor, o Herr, und '
        'auf uns komme herab Dein Erbarmen.',
    'Dirigátur, Dómine, orátio mea, sicut incénsum, in conspéctu tuo: elevátio mánuum meárum sacrifícium vespertínum. Pone, Dómine, custódiam ori meo, et óstium circumstántiæ lábiis meis: ut non declínet cor meum in verba malítiæ, ad excusándas excusatiónes in peccátis.':
        'Wie Weihrauch steige mein Gebet vor Dir auf, o Herr; das Erheben '
        'meiner Hände sei wie das Abendopfer. Stelle, o Herr, eine Wache vor '
        'meinen Mund und eine schützende Tür vor meine Lippen, damit mein '
        'Herz sich nicht zu bösen Worten neige, um Ausflüchte zu suchen für '
        'die Sünden.',
    'Accéndat in nobis Dóminus ignem sui amóris, et flammam ætérnæ caritátis. Amen.':
        'Der Herr entzünde in uns das Feuer seiner Liebe und die Flamme der '
        'ewigen Liebe. Amen.',
    'Meménto, Dómine, famulórum famularúmque tuarum N. et N. ⟦Jungit manus, orat aliquantulum pro quibus orare intendit: deinde manibus extensis prosequitur:⟧ et ómnium circumstántium, quorum tibi fides cógnita est et nota devótio, pro quibus tibi offérimus: vel qui tibi ófferunt hoc sacrifícium laudis, pro se suísque ómnibus: pro redemptióne animárum suárum, pro spe salútis et incolumitátis suæ: tibíque reddunt vota sua ætérno Deo, vivo et vero.':
        'Gedenke, o Herr, Deiner Diener und Dienerinnen N. und N. ⟦Jungit '
        'manus, orat aliquantulum pro quibus orare intendit: deinde manibus '
        'extensis prosequitur:⟧ und aller Umstehenden, deren Glauben und '
        'Andacht Dir bekannt sind, für die wir Dir darbringen oder die Dir '
        'dieses Lobopfer darbringen für sich und alle die Ihrigen, zur '
        'Erlösung ihrer Seelen, in der Hoffnung auf ihr Heil und ihre '
        'Wohlfahrt, und die Dir, dem ewigen, lebendigen und wahren Gott, '
        'ihre Gelübde darbringen.',
    'Dóminus vobíscum.': 'Der Herr sei mit euch.',
    'Ab illo bene ✠ dicáris, in cujus honore cremáberis. Amen.':
        'Sei geseg ✠ net von Ihm, zu dessen Ehre du verbrannt wirst. Amen.',
    'Munda cor meum ac labia mea, omnípotens Deus, qui labia Isaíæ Prophétæ cálculo mundásti igníto: ita me tua grata miseratióne dignáre mundáre, ut sanctum Evangélium tuum digne váleam nuntiáre. Per Christum, Dóminum nostrum. Amen.':
        _mundaCor,
    'Munda cor meum, ac labia mea, omnípotens Deus, qui labia Isaíæ Prophétæ cálculo mundásti igníto: ita me tua grata miseratióne dignáre mundáre, ut sanctum Evangélium tuum digne váleam nuntiáre. Per Christum, Dóminum nostrum. Amen.':
        _mundaCor,
    'Jube, domne, benedicere.': 'Herr, gib den Segen.',
    'Dóminus sit in corde tuo et in lábiis tuis: ut digne et cpmpeténter annúnties Evangélium suum: In nómine Patris, et Fílii, ✠ et Spíritus Sancti. Amen.':
        'Der Herr sei in deinem Herzen und auf deinen Lippen, damit du würdig '
        'und recht Sein Evangelium verkündest: Im Namen des Vaters und des '
        'Sohnes ✠ und des Heiligen Geistes. Amen.',
    'Lavábo inter innocéntes manus meas: et circúmdabo altáre tuum. Dómine: Ut áudiam vocem laudis, et enárrem univérsa mirabília tua. Dómine, diléxi decórem domus tuæ et locum habitatiónis glóriæ tuæ. Ne perdas cum ímpiis, Deus, ánimam meam, et cum viris sánguinum vitam meam: In quorum mánibus iniquitátes sunt: déxtera eórum repléta est munéribus. Ego autem in innocéntia mea ingréssus sum: rédime me et miserére mei. Pes meus stetit in dirécto: in ecclésiis benedícam te, Dómine.':
        'Ich wasche meine Hände unter den Unschuldigen und umschreite Deinen '
        'Altar, o Herr, um die Stimme des Lobes zu hören und alle Deine Wunder '
        'zu verkünden. Herr, ich liebe die Zierde Deines Hauses und den Ort, '
        'da Deine Herrlichkeit wohnt. Raffe, o Gott, meine Seele nicht hin mit '
        'den Gottlosen und mein Leben nicht mit den Blutmenschen, an deren '
        'Händen Frevel klebt und deren Rechte voll ist von Bestechung. Ich '
        'aber wandle in meiner Unschuld; erlöse mich und erbarme Dich meiner. '
        'Mein Fuß steht auf rechtem Wege; in den Versammlungen will ich Dich '
        'preisen, o Herr.',
    'Te igitur, clementíssime Pater, per Jesum Christum, Fílium tuum, Dóminum nostrum, súpplices rogámus, ac pétimus, ⟦osculatur Altare et, junctis manibus ante pectus, dicit:⟧ uti accepta habeas et benedícas, ⟦Signat ter super Hostiam et Calicem simul, dicens:⟧ hæc ✠ dona, hæc ✠ múnera, hæc ✠ sancta sacrifícia illibáta, ⟦Extensis manibus prosequitur:⟧ in primis, quæ tibi offérimus pro Ecclésia tua sancta cathólica: quam pacificáre, custodíre, adunáre et régere dignéris toto orbe terrárum: una cum fámulo tuo Papa nostro N.p et Antístite nostro N.b et ómnibus orthodóxis, atque cathólicæ et apostólicae fídei cultóribus.':
        'Dich, gütigster Vater, bitten und flehen wir demütig an durch Jesus '
        'Christus, Deinen Sohn, unsern Herrn, ⟦osculatur Altare et, junctis '
        'manibus ante pectus, dicit:⟧ Du wollest annehmen und segnen ⟦Signat '
        'ter super Hostiam et Calicem simul, dicens:⟧ diese ✠ Gaben, diese ✠ '
        'Geschenke, diese ✠ heiligen, makellosen Opfer, ⟦Extensis manibus '
        'prosequitur:⟧ die wir Dir vor allem darbringen für Deine heilige '
        'katholische Kirche; ihr wollest Du auf dem ganzen Erdkreis Frieden '
        'schenken, sie behüten, einen und leiten, samt Deinem Diener, unserem '
        'Papste N.p, und unserem Bischof N.b und allen Rechtgläubigen, die den '
        'katholischen und apostolischen Glauben pflegen.',
    'et beatórum Apostolórum ac Mártyrum tuórum, Petri et Pauli, Andréæ, Jacóbi, Joánnis, Thomæ, Jacóbi, Philíppi, Bartholomaei, Matthaei, Simónis et Thaddaei: Lini, Cleti, Cleméntis, Xysti, Cornélii, Cypriáni, Lauréntii, Chrysógoni, Joánnis et Pauli, Cosmæ et Damiáni: et ómnium Sanctórum tuórum; quorum méritis precibúsque concédas, ut in ómnibus protectiónis tuæ muniámur auxílio. ⟦Jungit manus⟧ Per eúndem Christum, Dóminum nostrum. Amen.':
        'und Deiner heiligen Apostel und Martyrer Petrus und Paulus, Andreas, '
        'Jakobus, Johannes, Thomas, Jakobus, Philippus, Bartholomäus, '
        'Matthäus, Simon und Thaddäus, Linus, Kletus, Klemens, Xystus, '
        'Kornelius, Cyprianus, Laurentius, Chrysogonus, Johannes und Paulus, '
        'Kosmas und Damianus und aller Deiner Heiligen; um ihrer Verdienste '
        'und Fürbitten willen gewähre, dass wir in allem durch die Hilfe '
        'Deines Schutzes beschirmt werden. ⟦Jungit manus⟧ Durch denselben '
        'Christus, unsern Herrn. Amen.',
    'Hanc igitur oblatiónem servitutis nostræ, sed et cunctae famíliæ tuæ,':
        'Diese Opfergabe also, die wir, Deine Diener, und Deine ganze Familie '
        'Dir darbringen,',
    'quaesumus, Dómine, ut placátus accípias: diésque nostros in tua pace dispónas, atque ab ætérna damnatióne nos éripi, et in electórum tuórum júbeas grege numerári. ⟦Jungit manus⟧ Per Christum, Dóminum nostrum. Amen.':
        'nimm, wir bitten Dich, o Herr, versöhnt an; ordne unsere Tage in '
        'Deinem Frieden, bewahre uns vor der ewigen Verdammnis und lass uns '
        'gezählt werden zur Schar Deiner Auserwählten. ⟦Jungit manus⟧ Durch '
        'Christus, unsern Herrn. Amen.',
    'Quam oblatiónem tu, Deus, in ómnibus, quaesumus, ⟦Signat ter super Oblata,⟧ bene ✠ díctam, adscríp ✠ tam, ra ✠ tam, rationábilem, acceptabilémque fácere dignéris: ⟦Signat semel super Hostiam,⟧ ut nobis Cor ✠ pus, ⟦et semel super Calicem,⟧ et San ✠ guis fiat dilectíssimi Fílii tui, ⟦Jungit manus,⟧ Dómini nostri Jesu Christi.':
        'Diese Opfergabe wollest Du, o Gott, wir bitten Dich, in allem '
        '⟦Signat ter super Oblata,⟧ geseg ✠ net, zu ✠ eigen, gül ✠ tig, '
        'geistig und wohlgefällig machen, ⟦Signat semel super Hostiam,⟧ damit '
        'sie uns werde Leib ✠ ⟦et semel super Calicem,⟧ und Blut ✠ Deines '
        'vielgeliebten Sohnes, ⟦Jungit manus,⟧ unseres Herrn Jesus Christus.',
    'Qui prídie quam paterétur, ⟦Accipit Hostiam,⟧ accépit panem in sanctas ac venerábiles manus suas, ⟦Elevat oculos ad coelum,⟧ elevátis óculis in coelum ad te Deum, Patrem suum omnipoténtem, ⟦Caput inclinat,⟧ tibi grátias agens, ⟦Signat super Hostiam,⟧ bene ✠ dixit, fregit, dedítque discípulis suis, dicens: Accípite, et manducáte ex hoc omnes.':
        'Er nahm am Tage vor Seinem Leiden ⟦Accipit Hostiam,⟧ Brot in Seine '
        'heiligen und ehrwürdigen Hände, ⟦Elevat oculos ad coelum,⟧ erhob die '
        'Augen zum Himmel, zu Dir, Gott, Seinem allmächtigen Vater, ⟦Caput '
        'inclinat,⟧ sagte Dir Dank, ⟦Signat super Hostiam,⟧ seg ✠ nete es, '
        'brach es und gab es Seinen Jüngern und sprach: Nehmet hin und esset '
        'alle davon.',
    'Unde et mémores, Dómine, nos servi tui, sed et plebs tua sancta, ejusdem Christi Fílii tui, Dómini nostri, tam beátæ passiónis, nec non et ab ínferis resurrectiónis, sed et in coelos gloriósæ ascensiónis: offérimus præcláræ majestáti tuæ de tuis donis ac datis, ⟦Jungit manus, et signat ter super Hostiam, et Calicem simul, dicens:⟧ Hóstiam ✠ puram, Hóstiam ✠ sanctam, Hóstiam ✠ immaculátam, ⟦Signat semel super Hostiam, dicens:⟧ Panem ✠ sanctum vitæ ætérnæ, ⟦et semel super Calicem, dicens:⟧ et Calicem ✠ salútis perpétuæ.':
        'Darum, o Herr, eingedenk des seligen Leidens, der Auferstehung von '
        'den Toten und der glorreichen Himmelfahrt eben dieses Christus, '
        'Deines Sohnes, unseres Herrn, bringen wir, Deine Diener, und Dein '
        'heiliges Volk Deiner erhabenen Majestät von Deinen Geschenken und '
        'Gaben dar ⟦Jungit manus, et signat ter super Hostiam, et Calicem '
        'simul, dicens:⟧ das reine ✠ Opfer, das heilige ✠ Opfer, das '
        'makellose ✠ Opfer, ⟦Signat semel super Hostiam, dicens:⟧ das heilige '
        '✠ Brot des ewigen Lebens ⟦et semel super Calicem, dicens:⟧ und den '
        'Kelch ✠ des immerwährenden Heiles.',
    '⟦Extensis manibus prosequitur:⟧ v. Supra quæ propítio ac seréno vultu respícere dignéris: et accépta habére, sicúti accépta habére dignátus es múnera púeri tui justi Abel, et sacrifícium Patriárchæ nostri Abrahæ: et quod tibi óbtulit summus sacérdos tuus Melchísedech, sanctum sacrifícium, immaculátam hóstiam.':
        '⟦Extensis manibus prosequitur:⟧ Blicke darauf mit gnädigem und '
        'mildem Angesichte und nimm es wohlgefällig an, wie Du die Gaben '
        'Deines gerechten Dieners Abel, das Opfer unseres Patriarchen Abraham '
        'und das heilige Opfer, die makellose Opfergabe, die Dir Dein '
        'Hoherpriester Melchisedech dargebracht hat, wohlgefällig anzunehmen '
        'Dich gewürdigt hast.',
    'Súpplices te rogámus, omnípotens Deus: jube hæc perférri per manus sancti Angeli tui in sublíme altáre tuum, in conspéctu divínæ majestátis tuæ: ut, quotquot ⟦Osculatur Altare,⟧ ex hac altáris participatióne sacrosánctum Fílii tui ⟦Jungit manus, et signat semel super Hostiam, et semel super Calicem,⟧ Cor ✠ pus, et Sán ✠ guinem sumpsérimus, ⟦Seipsum signat, dicens:⟧ omni benedictióne coelésti et grátia repleámur. ⟦Jungit manus.⟧ Per eúndem Christum, Dóminum nostrum. Amen.':
        'Demütig bitten wir Dich, allmächtiger Gott: befiehl, dass dies durch '
        'die Hände Deines heiligen Engels auf Deinen erhabenen Altar vor das '
        'Angesicht Deiner göttlichen Majestät getragen werde, damit wir alle, '
        'die wir ⟦Osculatur Altare,⟧ durch die Teilnahme an diesem Altare den '
        'hochheiligen ⟦Jungit manus, et signat semel super Hostiam, et semel '
        'super Calicem,⟧ Leib ✠ und das Blut ✠ Deines Sohnes empfangen, '
        '⟦Seipsum signat, dicens:⟧ mit allem himmlischen Segen und aller Gnade '
        'erfüllt werden. ⟦Jungit manus.⟧ Durch denselben Christus, unsern '
        'Herrn. Amen.',
    'Meménto étiam, Dómine, famulórum famularúmque tuárum N. et N., qui nos præcessérunt cum signo fídei, et dórmiunt in somno pacis. ⟦Jungit manus, orat aliquántulum pro iis defunctis, pro quibus orare intendit, deinde extensis manibus prosequitur:⟧ Ipsis, Dómine, et ómnibus in Christo quiescéntibus locum refrigérii, lucis pacis ut indúlgeas, deprecámur. ⟦Jungit manus, et caput inclinat, dicens:⟧ Per eúndem Christum, Dóminum nostrum. Amen.':
        'Gedenke auch, o Herr, Deiner Diener und Dienerinnen N. und N., die '
        'uns mit dem Zeichen des Glaubens vorausgegangen sind und im Schlafe '
        'des Friedens ruhen. ⟦Jungit manus, orat aliquántulum pro iis '
        'defunctis, pro quibus orare intendit, deinde extensis manibus '
        'prosequitur:⟧ Ihnen, o Herr, und allen, die in Christus ruhen, gewähre, '
        'so bitten wir, den Ort der Erquickung, des Lichtes und des Friedens. '
        '⟦Jungit manus, et caput inclinat, dicens:⟧ Durch denselben Christus, '
        'unsern Herrn. Amen.',
    'Nobis quoque peccatóribus ⟦Extensis manibus ut prius, secrete prosequitur:⟧ fámulis tuis, de multitúdine miseratiónum tuárum sperántibus, partem áliquam et societátem donáre dignéris, cum tuis sanctis Apóstolis et Martýribus: cum Joánne, Stéphano, Matthía, Bárnaba, Ignátio, Alexándro, Marcellíno, Petro, Felicitáte, Perpétua, Agatha, Lúcia, Agnéte, Cæcília, Anastásia, et ómnibus Sanctis tuis: intra quorum nos consórtium, non æstimátor mériti, sed véniæ, quaesumus, largítor admítte. ⟦Jungit manus.⟧ Per Christum, Dóminum nostrum.':
        'Auch uns sündigen ⟦Extensis manibus ut prius, secrete prosequitur:⟧ '
        'Dienern, die wir auf die Fülle Deiner Erbarmungen hoffen, wollest Du '
        'einen Anteil und Gemeinschaft schenken mit Deinen heiligen Aposteln '
        'und Martyrern: mit Johannes, Stephanus, Matthias, Barnabas, Ignatius, '
        'Alexander, Marcellinus, Petrus, Felizitas, Perpetua, Agatha, Luzia, '
        'Agnes, Cäcilia, Anastasia und allen Deinen Heiligen; in ihre '
        'Gemeinschaft nimm uns auf, wir bitten Dich, nicht als Wäger des '
        'Verdienstes, sondern als Spender der Verzeihung. ⟦Jungit manus.⟧ '
        'Durch Christus, unsern Herrn.',
    'Per quem hæc ómnia, Dómine, semper bona creas, ⟦Signat ter super Hostiam, et Calicem simul, dicens:⟧ sancti ✠ ficas, viví ✠ ficas, bene ✠ dícis et præstas nobis.':
        'Durch Ihn erschaffst Du, o Herr, all diese Gaben immerdar als gut, '
        '⟦Signat ter super Hostiam, et Calicem simul, dicens:⟧ heiligst ✠ sie, '
        'belebst ✠ sie, seg ✠ nest sie und spendest sie uns.',
    'Per Ip ✠ sum, et cum Ip ✠ so, et in Ip ✠ so, ⟦Cum ipsa Hostia signat bis inter se et Calicem, dicens:⟧ est tibi Deo Patri omnipotenti, in unitáte Spíritus ✠ Sancti,':
        'Durch ✠ Ihn und mit ✠ Ihm und in ✠ Ihm ⟦Cum ipsa Hostia signat bis '
        'inter se et Calicem, dicens:⟧ ist Dir, Gott, dem allmächtigen Vater, '
        'in der Einheit des Heiligen ✠ Geistes',
    'omnis honor, et glória.': 'alle Ehre und Verherrlichung.',
    'Per omnia saecula saecolorum.': 'Von Ewigkeit zu Ewigkeit.',
    'Agnus Dei, qui tollis peccáta mundi: dona eis requiem.':
        'Lamm Gottes, Du nimmst hinweg die Sünden der Welt: gib ihnen die Ruhe.',
    'Agnus Dei, qui tollis peccáta mundi: dona eis requiem sempiternam.':
        'Lamm Gottes, Du nimmst hinweg die Sünden der Welt: gib ihnen die '
        'ewige Ruhe.',
    'Et cum spíritu tuo,': 'Und mit deinem Geiste,',
    // Rubrics DO's German leaves in Latin.
    'In Missa sollemni, Celebrans, antequam legat Introitum, antequam incipiat antiphonam ad Introitum, incensat altare.':
        'Im Hochamt beräuchert der Zelebrant, bevor er den Introitus liest '
        'und bevor die Antiphon zum Introitus begonnen wird, den Altar.',
    'Diaconus, parum inclinatus versum sacerdotem, dicit:':
        'Der Diakon, ein wenig zum Priester geneigt, spricht:',
    'Sacerdos benedicit incensum, dicens:':
        'Der Priester segnet den Weihrauch und spricht:',
    'Et, accepto thuribulo a Diacono, incensat Altare, nihil dicens.':
        'Und er nimmt vom Diakon das Rauchfass und beräuchert den Altar, ohne '
        'etwas zu sagen.',
    'Postea Diaconus, recepto thuribulo a Celebrante, incensat illum tantum.':
        'Dann nimmt der Diakon das Rauchfass vom Zelebranten zurück und '
        'beräuchert nur ihn.',
    'His finitis, si est Missa sollemnis, Diaconus deponit librum Evangeliorum super medium Altaris, et Celebrans benedicit incensum, ut supra: deinde Diaconus genuflexus ante Altare, manibus junctis, dicit:':
        'Danach legt im Hochamt der Diakon das Evangelienbuch auf die Mitte '
        'des Altars, und der Zelebrant segnet den Weihrauch wie oben; dann '
        'spricht der Diakon, vor dem Altar kniend, mit gefalteten Händen:',
    'Postea accipit librum de Altari, et rursus genuflexus petit benedictionem a Sacerdote, dicens:':
        'Dann nimmt er das Buch vom Altar, kniet wieder nieder und erbittet '
        'den Segen vom Priester mit den Worten:',
    'Sacerdos respondet:': 'Der Priester antwortet:',
    'Et, accepta benedictione, osculatur manum Celebrantis: et cum aliis Ministris, incenso et luminaribus accedens ad locum Evangelii, stans junctis manibus, dicit:':
        'Und nachdem er den Segen empfangen hat, küsst er die Hand des '
        'Zelebranten; mit den übrigen Altardienern, mit Weihrauch und Lichtern '
        'zum Ort des Evangeliums gehend, spricht er stehend mit gefalteten '
        'Händen:',
    'Deinde Sacerdos incensatur a Diacono.':
        'Dann wird der Priester vom Diakon beräuchert.',
    'Deinde, conversus ad librum, junctis manibus, dicit:':
        'Dann spricht er, zum Buche gewandt, mit gefalteten Händen:',
    'In Missis Defunctorum dicitur Munda cor meum, sed non petitur benedictio, non deferuntur luminaria, nec Celebrans osculatur librum.':
        'In den Totenmessen wird das „Reinige mein Herz“ gesagt, aber der '
        'Segen wird nicht erbeten, die Lichter werden nicht getragen, und der '
        'Zelebrant küsst das Buch nicht.',
    'Deinde ad medium Altaris extendens, elevans et jungens manus, dicit, si dicendum est, Credo in unum Deum, et prosequitur junctis manibus. Cum dicit Deum, caput Cruci inclinat: quod similiter facit, cum dicit Jesum Christum, et simul adorátur. Ad illa autem verba Et incarnátus est, genuflectit usque dum dicatur Et homo factus est. In fine ad Et vitam ventúri sæculi, signat se signo crucis a fronte ad pectus.':
        'Dann breitet er in der Mitte des Altars die Hände aus, erhebt und '
        'faltet sie und spricht, wenn es zu sagen ist, das Credo und fährt '
        'mit gefalteten Händen fort. Bei dem Wort „Gott“ neigt er das Haupt '
        'zum Kreuz, ebenso bei „Jesus Christus“ und bei „zugleich angebetet“. '
        'Bei den Worten „Und hat Fleisch angenommen“ kniet er nieder, bis '
        '„und ist Mensch geworden“ gesagt ist. Am Ende, bei „und das Leben '
        'der zukünftigen Welt“, bezeichnet er sich mit dem Kreuzzeichen von '
        'der Stirn zur Brust.',
    'Deinde osculatur Altare, et versus ad populum, dicit:':
        'Dann küsst er den Altar und spricht, zum Volk gewandt:',
    'Postea dicit: Orémus, et Offertorium.':
        'Dann spricht er: Lasset uns beten, und das Offertorium.',
    'In Missis Defunctorum dicitur prædicta Oratio: sed aqua non benedicitur.':
        'In den Totenmessen wird das vorstehende Gebet gesagt, aber das Wasser '
        'wird nicht gesegnet.',
    'Postea accipit Calicem, et offert dicens:':
        'Dann nimmt er den Kelch und opfert ihn auf mit den Worten:',
    'Deinde facit signum crucis cum Calice, et illum ponit super Corporale, et Palla cooperit: tum, junctis manibus super Altare, aliquantulum inclinatus, dicit:':
        'Dann macht er mit dem Kelch das Kreuzzeichen, stellt ihn auf das '
        'Korporale und bedeckt ihn mit der Palla; darauf spricht er, die '
        'gefalteten Hände auf dem Altar, ein wenig geneigt:',
    'Postea, si sollemniter celebrat, benedicit incensum, dicens:':
        'Dann segnet er, wenn er feierlich zelebriert, den Weihrauch mit den '
        'Worten:',
    'Et, accepto thuribulo a Diacono, incensat Oblata, modo in Rubricis generalibus præscripto, dicens:':
        'Und er nimmt vom Diakon das Rauchfass und beräuchert die Opfergaben '
        'auf die in den allgemeinen Rubriken vorgeschriebene Weise mit den '
        'Worten:',
    'Deinde incensat Altare, dicens:':
        'Dann beräuchert er den Altar mit den Worten:',
    'Dum reddit thuribulum Diacono, dicit:':
        'Während er das Rauchfass dem Diakon zurückgibt, spricht er:',
    'Postea incensatur Sacerdos a Diacono, deinde alii per ordinem.':
        'Dann wird der Priester vom Diakon beräuchert, danach die übrigen der '
        'Reihe nach.',
    'Sacerdos lavat manus, dicens:':
        'Der Priester wäscht die Hände und spricht:',
    'Deinde, aliquantulum inclinatus in medio Altaris, junctis manibus super eo, dicit:':
        'Dann spricht er, in der Mitte des Altars ein wenig geneigt, die '
        'gefalteten Hände auf ihm:',
    'Postea osculatur Altare, et versus ad populum extendens, et jungens manus, voce paululum elevata, dicit:':
        'Dann küsst er den Altar, wendet sich zum Volk, breitet die Hände aus '
        'und faltet sie und spricht mit ein wenig erhobener Stimme:',
    'Minister, seu circumstantes respondent: alioquin ipsemet Sacerdos:':
        'Der Ministrant oder die Umstehenden antworten, andernfalls der '
        'Priester selbst:',
    'Sacerdos submissa voce dicit:': 'Der Priester spricht mit leiser Stimme:',
    'Deinde, manibus extensis, absolute sine Orémus subjungit Orationes secretas.':
        'Dann fügt er mit ausgebreiteten Händen ohne Einleitung und ohne '
        '„Lasset uns beten“ die Stillgebete an.',
    'Commemoratio pro vivis': 'Gedächtnis der Lebenden',
    'Tenens manus expansas super Oblata, dicit:':
        'Die Hände über die Opfergaben ausgebreitet, spricht er:',
    'Tenens ambabus manibus Hostiam inter indices et pollices, profert verba consecrationis secrete, distincte et attente super Hostiam, et simul super omnes, si plures sint consecrandæ.':
        'Die Hostie mit beiden Händen zwischen Zeigefingern und Daumen '
        'haltend, spricht er die Worte der Wandlung leise, deutlich und '
        'aufmerksam über die Hostie und zugleich über alle, wenn mehrere zu '
        'konsekrieren sind.',
    'Quibus verbis prolatis, statim Hostiam consecratam genuflexus adorat: surgit, ostendit populo, reponit super Corporale, et genuflexus iterum adorat: nec amplius pollices et indices disjungit, nisi quando Hostia tractanda est, usque ad ablutionem digitorum.':
        'Sobald diese Worte gesprochen sind, betet er kniend die konsekrierte '
        'Hostie an, erhebt sich, zeigt sie dem Volk, legt sie wieder auf das '
        'Korporale und betet kniend nochmals an; von nun an hält er Daumen und '
        'Zeigefinger geschlossen, außer wenn er die Hostie berühren muss, bis '
        'zur Abwaschung der Finger.',
    'Profert verba consecrationis super Calicem, attente, continuate, et secrete, tenens illum parum elevatum.':
        'Er spricht die Worte der Wandlung über den Kelch, aufmerksam, ohne '
        'Unterbrechung und leise, und hält ihn ein wenig erhoben.',
    'Quibus verbis prolatis, deponit Calicem super Corporale, et dicens secrete:':
        'Sobald diese Worte gesprochen sind, stellt er den Kelch auf das '
        'Korporale und spricht leise:',
    'Genuflexus adorat: surgit, ostendit populo, deponit, cooperit, et genuflexus iterum adorat.':
        'Er betet kniend an, erhebt sich, zeigt ihn dem Volk, stellt ihn '
        'nieder, bedeckt ihn und betet kniend nochmals an.',
    'Deinde disjunctis manibus dicit:':
        'Dann spricht er mit ausgebreiteten Händen:',
    'Profunde inclinatus, junctis manibus et super Altare positis, dicit:':
        'Tief geneigt, die gefalteten Hände auf den Altar gelegt, spricht er:',
    'Commemoratio pro defunctis': 'Gedächtnis der Verstorbenen',
    'Manu dextera percutit sibi pectus, elata aliquantulum voce dicens:':
        'Mit der rechten Hand schlägt er an die Brust und spricht mit ein '
        'wenig erhobener Stimme:',
    'Discooperit Calicem, genuflectit, accipit Hostiam inter pollicem et indicem manus dexteræ: et tenens sinistra Calicem, cum Hostia signat ter a labio ad labium Calicis, dicens:':
        'Er deckt den Kelch auf, kniet nieder, nimmt die Hostie zwischen '
        'Daumen und Zeigefinger der rechten Hand, hält mit der linken den '
        'Kelch und macht mit der Hostie dreimal das Kreuzzeichen von Rand zu '
        'Rand des Kelches mit den Worten:',
    'ponit Hostiam, Calicem Palla cooperit, genuflectit, surgit, et dicit intellegibili voce vel cantat:':
        'legt die Hostie nieder, bedeckt den Kelch mit der Palla, kniet '
        'nieder, erhebt sich und spricht vernehmlich oder singt:',
    'Deinde manu dextera accipit inter indicem et medium digitos Patenam, quam tenens super Altare erectam, dicit secrete:':
        'Dann nimmt er mit der rechten Hand die Patene zwischen Zeige- und '
        'Mittelfinger, hält sie aufrecht über dem Altar und spricht leise:',
    'Submittit Patenam Hostiæ, discooperit Calicem, genuflectit, surgit, accipit Hostiam, et eam super Calicem tenens utraque manu, frangit per medium, dicens:':
        'Er schiebt die Patene unter die Hostie, deckt den Kelch auf, kniet '
        'nieder, erhebt sich, nimmt die Hostie, hält sie mit beiden Händen '
        'über den Kelch und bricht sie in der Mitte mit den Worten:',
    'Et mediam partem, quam in dextera manu tenet, ponit super Patenam. Deinde ex parte, quæ in sinistra remanserat, frangit particulam, dicens:':
        'Und die Hälfte, die er in der rechten Hand hält, legt er auf die '
        'Patene. Dann bricht er von dem Teil, der in der linken geblieben '
        'war, ein Teilchen ab mit den Worten:',
    'Aliam mediam partem, quam in sinistra manu habet, adjungit mediæ super Patenam positæ, et particulam parvam dextera retinens super Calicem, quem sinistra per nodum infra cuppam tenet, dicit intellegibili voce vel cantat:':
        'Die andere Hälfte, die er in der linken Hand hat, legt er zu der '
        'Hälfte auf der Patene, und das kleine Teilchen mit der rechten über '
        'dem Kelch haltend, den die linke am Knauf unter der Cuppa hält, '
        'spricht er vernehmlich oder singt:',
    'Cum ipsa particula signat ter super Calicem, dicens:':
        'Mit dem Teilchen macht er dreimal das Kreuzzeichen über den Kelch '
        'mit den Worten:',
    'Particulam ipsam immittit in Calicem, dicens secrete:':
        'Das Teilchen senkt er in den Kelch und spricht leise:',
    'Cooperit Calicem, genuflectit, surgit, et inclinatus Sacramento, junctis manibus, et ter pectus percutiens, intellegibili voce dicit:':
        'Er bedeckt den Kelch, kniet nieder, erhebt sich und spricht, zum '
        'Sakrament geneigt, mit gefalteten Händen und dreimal an die Brust '
        'schlagend, vernehmlich:',
    'In Missis Defunctorum non dicitur miserére nobis, sed ejus loco dona eis requiem, et in tertio additur sempitérnam.':
        'In den Totenmessen wird nicht „erbarme Dich unser“ gesagt, sondern '
        'an seiner Stelle „gib ihnen die Ruhe“, und beim dritten Mal wird '
        '„ewige“ hinzugefügt.',
    'Deinde, junctis manibus super Altare, inclinatus dicit secrete sequentes Orationes:':
        'Dann spricht er, die gefalteten Hände auf dem Altar, geneigt und '
        'leise die folgenden Gebete:',
    'Si danda est pax, osculatur Altare, et dans pacem, dicit:':
        'Wenn der Friedenskuss zu geben ist, küsst er den Altar und spricht, '
        'indem er den Frieden gibt:',
    'Genuflectit, surgit, et dicit:':
        'Er kniet nieder, erhebt sich und spricht:',
    'Deinde parum inclinatus, accipit ambas partes Hostiæ inter pollicem et indicem sinistræ manus, et Patenam inter eundem indicem et medium supponit, et dextera tribus vicibus percutiens pectus, elata aliquantulum voce, ter dicit devote et humiliter:':
        'Dann nimmt er, ein wenig geneigt, beide Teile der Hostie zwischen '
        'Daumen und Zeigefinger der linken Hand, legt die Patene zwischen '
        'denselben Zeigefinger und den Mittelfinger darunter und spricht, '
        'dreimal mit der rechten an die Brust schlagend, mit ein wenig '
        'erhobener Stimme dreimal andächtig und demütig:',
    'Postea dextera se signans cum Hostia super Patenam, dicit:':
        'Dann bezeichnet er sich mit der Rechten mit der Hostie über der '
        'Patene und spricht:',
    'Et se inclinans, reverenter sumit ambas partes Hostiæ: quibus sumptis, deponit Patenam super Corporale, et erigens se jungit manus, et quiescit aliquantulum in meditatione Sanctissimi Sacramenti.':
        'Und sich neigend, empfängt er ehrfürchtig beide Teile der Hostie; '
        'danach legt er die Patene auf das Korporale, richtet sich auf, '
        'faltet die Hände und verweilt eine Weile in der Betrachtung des '
        'Allerheiligsten Sakramentes.',
    'Deinde discooperit Calicem, genuflectit, colligit fragmenta, si quæ sint, extergit Patenam super Calicem, interim dicens:':
        'Dann deckt er den Kelch auf, kniet nieder, sammelt die Teilchen, '
        'wenn welche da sind, wischt die Patene über dem Kelch ab und spricht '
        'währenddessen:',
    'Accipit Calicem manu dextera, et eo se signans, dicit:':
        'Er nimmt den Kelch mit der rechten Hand, bezeichnet sich mit ihm und '
        'spricht:',
    'Et sinistra supponens Patenam Calici, reverenter sumit totum Sanguinem cum particula. Quo sumpto, si qui sunt communicandi, eos communicet, antequam se purificet':
        'Und mit der linken die Patene unter den Kelch haltend, empfängt er '
        'ehrfürchtig das ganze Blut mit dem Teilchen. Danach reicht er, wenn '
        'welche zu kommunizieren sind, ihnen die Kommunion, bevor er sich '
        'purifiziert',
    'Postea dicit:': 'Dann spricht er:',
    'Interim porrigit Calicem ministro, qui infundit in eo parum vini, quo se purificat: deinde prosequitur:':
        'Inzwischen reicht er den Kelch dem Ministranten, der ein wenig Wein '
        'eingießt, mit dem er sich purifiziert; dann fährt er fort:',
    'Abluit et extergit digitos, ac sumit ablutionem: extergit os et Calicem, quem, plicato Corporali, operit et collocat in Altari ut prius: deinde prosequitur Missam.':
        'Er wäscht und trocknet die Finger und nimmt die Ablution; er trocknet '
        'den Mund und den Kelch, bedeckt ihn, nachdem er das Korporale '
        'zusammengefaltet hat, und stellt ihn wie vorher auf den Altar; dann '
        'setzt er die Messe fort.',
    'Dicto, post ultimam Orationem,': 'Nach dem letzten Gebet',
    'dicit pro Missæ qualitate, vel Ite, Missa est, vel Benedicámus Dómino. Deo grátias.':
        'spricht er, je nach der Art der Messe, entweder „Gehet hin, ihr seid '
        'entlassen“ oder „Lasset uns preisen den Herrn. Dank sei Gott.“',
    'In Missis Defunctorum dicit: Requiescant in pace. Amen.':
        'In den Totenmessen spricht er: Sie mögen ruhen in Frieden. Amen.',
    'Deinde osculatur Altare: et elevatis oculis, extendens, elevans et jungens manus, caputque Cruci inclínans, dicit:':
        'Dann küsst er den Altar, erhebt die Augen, breitet die Hände aus, '
        'erhebt und faltet sie, neigt das Haupt zum Kreuz und spricht:',
    'et versus ad populum, semel tantum benedícens, etiam in Missis sollemnibus; In Missa Pontificali ter benedicitur, ut in Pontificali habetur. Deinde prosequitur:':
        'und zum Volk gewandt, segnet er nur einmal, auch im Hochamt; im '
        'Pontifikalamt wird dreimal gesegnet, wie es im Pontifikale steht. '
        'Dann fährt er fort:',
    'In Missis Defunctorum non datur benedíctio, sed dicto Requiéscant in pace, dicit: Pláceat tibi, sancta Trinitas; deinde osculato Altari, legit Evangelium sancti Joannis.':
        'In den Totenmessen wird der Segen nicht gegeben, sondern nach „Sie '
        'mögen ruhen in Frieden“ spricht er das „Lass Dir wohlgefallen, '
        'heilige Dreifaltigkeit“; dann küsst er den Altar und liest das '
        'Evangelium des heiligen Johannes.',
    'Et signans signo crucis primum Altare vel librum, deinde se in fronte, ore et pectore, dicit:':
        'Und er bezeichnet mit dem Kreuzzeichen zuerst den Altar oder das '
        'Buch, dann sich auf Stirn, Mund und Brust und spricht:',
    'Finito Evangelio sancti Joannis, discedens ab Altari, pro gratiarum actione dicit Ant. Trium puerórum, cum reliquis, ut habetur in principio Missalis.':
        'Nach dem Evangelium des heiligen Johannes spricht er, vom Altar '
        'weggehend, zur Danksagung die Antiphon „Der drei Jünglinge“ mit dem '
        'Übrigen, wie es am Anfang des Messbuchs steht.',
    // DO's German Gloria leaves out "Tu solus Dominus"; its typos.
    'Ehre sei Gott in der Höhe Und auf Erden Frieden den Menschen, die guten Willens sind. Wir loben dich. Wir preisen dich. Wir beten dich an. Wir verherrlichen dich. Wir sagen dir Dank ob deiner großen Herrlichkeit. Herr und Gott, König des Himmels, Gott, allmächtiger Vater! Herr Jesus Christus, eingeborener Sohn! Herr und Gott, Lamm Gottes, Sohn des Vaters! Du nimmst hinweg die Sünden der Welt: erbarme dich unser. Du nimmst hinweg die Sünden der Welt: nimm unser Flehen gnädig auf. Du sitzest zur Rechten des Vaters: erbarme dich unser. Denn du allein bist der Heilige, du allein der Höchste, Jesus Christus, mit dem Heiligen Geiste, in der Herrlichkeit Gottes des Vaters. Amen..':
        'Ehre sei Gott in der Höhe. Und auf Erden Frieden den Menschen, die '
        'guten Willens sind. Wir loben dich. Wir preisen dich. Wir beten dich '
        'an. Wir verherrlichen dich. Wir sagen dir Dank ob deiner großen '
        'Herrlichkeit. Herr und Gott, König des Himmels, Gott, allmächtiger '
        'Vater! Herr Jesus Christus, eingeborener Sohn! Herr und Gott, Lamm '
        'Gottes, Sohn des Vaters! Du nimmst hinweg die Sünden der Welt: '
        'erbarme dich unser. Du nimmst hinweg die Sünden der Welt: nimm unser '
        'Flehen gnädig auf. Du sitzest zur Rechten des Vaters: erbarme dich '
        'unser. Denn du allein bist der Heilige, du allein der Herr, du allein '
        'der Höchste, Jesus Christus, mit dem Heiligen Geiste, in der '
        'Herrlichkeit Gottes des Vaters. Amen.',
    'Gegrüßet seist du, Maria, voll der Gnade; der Herr ist mit dir; du bist gebenedeit unter den Weibern, und gebendeit ist die Frucht deines Leibes, Jesus.':
        'Gegrüßet seist du, Maria, voll der Gnade; der Herr ist mit dir; du '
        'bist gebenedeit unter den Weibern, und gebenedeit ist die Frucht '
        'deines Leibes, Jesus.',
    'Gegrüßet seist du, Königin, Mutter der Barmherzigkeit; unser Lebn, unsre Süßigkeit und unsre Hoffnung, sei gegrüßt. Zu dir rufen wir elende Kinder Evas. Zu dir seufzen wir trauernd und weinend in diesem Tale der Tränen. Wohlan denn, unsre Fürsprecherin! Wende deine barmherzigen Augen zu uns, und nach diesem Elend zeige uns Jesus, die gebenedeite Fruch deines Leibes. O gütige, o milde, o süße Jungfrau Maria.':
        'Gegrüßet seist du, Königin, Mutter der Barmherzigkeit; unser Leben, '
        'unsre Süßigkeit und unsre Hoffnung, sei gegrüßt. Zu dir rufen wir '
        'elende Kinder Evas. Zu dir seufzen wir trauernd und weinend in diesem '
        'Tale der Tränen. Wohlan denn, unsre Fürsprecherin! Wende deine '
        'barmherzigen Augen zu uns, und nach diesem Elend zeige uns Jesus, die '
        'gebenedeite Frucht deines Leibes. O gütige, o milde, o süße Jungfrau '
        'Maria.',
  },
};

/// Lines whose kind the source gets wrong, per language.
const kindFixes = {
  // A rubric written as spoken text.
  'es': {'Dicho de rodillas en las Misas ordinarias:': Kind.rubric},
  // The French gives the Salve Regina's verses to priest and people in
  // turn, and its versicle to the people: all say the antiphon, the
  // priest the versicle.
  'fr': {
    'Enfants d’Ève exilés, nous crions vers vous.': Kind.all,
    'Ô vous, notre avocate, tournez donc vers nous vos regards miséricordieux.':
        Kind.all,
    'Ô clémente, ô miséricordieuse, ô douce Vierge Marie.': Kind.all,
    'Priez pour nous, sainte Mère de Dieu.': Kind.priest,
    'Afin que nous soyons rendus dignes des promesses du Christ.': Kind.all,
  },
};

/// The result of an import: sections per language, and what to review.
class OrdoImport {
  OrdoImport(this.sections, this.warnings, this.alignmentReport);

  /// Language code -> sections; every language has the same structure.
  final Map<String, List<Section>> sections;

  /// Structure mismatches between a translation and the Latin.
  final List<String> warnings;

  /// Every alignment that is not one-to-one, or looks suspicious.
  final String alignmentReport;

  /// The app's JSON for [lang] (`assets/data/ordo.LANG.json`).
  Map<String, Object?> toJson(String lang) {
    final latin = sections['la']!, secs = sections[lang]!;
    return {
      'source':
          'Divinum Officium (MIT) — missa/${languageByCode(lang).folder}/Ordo/Ordo.txt',
      'lang': lang,
      'sections': [
        for (var i = 0; i < secs.length; i++)
          {
            'title': secs[i].title,
            if (latin[i].when != null) 'when': latin[i].when,
            'blocks': [for (final b in secs[i].blocks) b.toJson()],
          },
      ],
    };
  }
}

OrdoImport importOrdo(DoSource source) {
  final parsed = <String, List<Section>>{};
  final warnings = <String>[];
  for (final DoLanguage(:code, folder: dir) in doLanguages) {
    String read(String file) => source.read(code, 'Ordo/$file');
    final prayers = parseNamed(read('Prayers.txt'), dir);
    // The faithful's Communion (DO's German lacks it: this missal's,
    // `data/do/missa/Deutsch/Ordo/Communio.txt`).
    if (source.exists(code, 'Ordo/Communio.txt')) {
      prayers['Communio_Populi'] = [
        for (final s in parseOrdo(read('Communio.txt'), dir))
          for (final b in s.blocks) ...b.lines,
      ];
    } else {
      warnings.add('$code: no Ordo/Communio.txt (the faithful\'s Communion)');
    }
    final secs = parseOrdo(read('Ordo.txt'), dir);
    for (final s in secs) {
      final resolved = [
        for (final b in s.blocks) ..._resolve(b, prayers, code),
      ];
      s.blocks
        ..clear()
        ..addAll(resolved);
      for (final b in s.blocks) {
        _applyFixes(
          b,
          textFixes[code] ?? const {},
          kindFixes[code] ?? const {},
          phraseFixes[code] ?? const [],
        );
      }
    }
    parsed[code] = secs;
  }

  final latin = parsed['la']!;
  for (final MapEntry(key: code, value: secs) in parsed.entries) {
    if (secs.length != latin.length) {
      warnings.add(
        '$code: ${secs.length} sections vs ${latin.length} in Latin',
      );
      continue;
    }
    for (var i = 0; i < secs.length; i++) {
      if (secs[i].when != latin[i].when) {
        warnings.add(
          '$code §$i: section condition ${secs[i].when} vs ${latin[i].when}',
        );
      }
      final a = latin[i].blocks, b = secs[i].blocks;
      _padMissingConditionals(a, b);
      for (var j = 0; j < a.length && j < b.length; j++) {
        _applyPairedFixes(a[j], b[j], pairedFixes[code] ?? const {});
      }
      final ca = a.map((x) => x.when ?? '-').join(','),
          cb = b.map((x) => x.when ?? '-').join(',');
      if (ca != cb) {
        warnings.add('$code §$i "${latin[i].title}": blocks [$ca] vs [$cb]');
      }
    }
  }

  final report = StringBuffer();
  for (final MapEntry(key: code, value: secs) in parsed.entries) {
    if (code == 'la' || secs.length != latin.length) continue;
    final pairs = [
      for (var i = 0; i < secs.length; i++)
        for (var j = 0; j < secs[i].blocks.length; j++)
          (latin[i].blocks[j], secs[i].blocks[j]),
    ];
    final labels = [
      for (var i = 0; i < secs.length; i++)
        for (var j = 0; j < secs[i].blocks.length; j++)
          '${latin[i].title}, block $j',
    ];
    final ratio = lengthRatio(pairs);
    report.writeln('==== $code (length ratio ${ratio.toStringAsFixed(2)})');
    alignBlocks(
      pairs,
      ratio,
      report: report,
      label: (k) => labels[k],
      verses: true,
    );
  }
  return OrdoImport(parsed, warnings, report.toString());
}

void _applyFixes(
  Block b,
  Map<String, String> texts,
  Map<String, Kind> kinds,
  List<(String, String)> phrases,
) {
  for (var k = 0; k < b.lines.length; k++) {
    final l = b.lines[k];
    // A fix is keyed by the line, or by its hash where the line is not to
    // be quoted (text DO took from a protected book: line_hash.dart).
    var t = texts[l.text] ?? texts['hash:${lineHash(l.text)}'] ?? l.text;
    for (final (from, to) in phrases) {
      t = t.replaceAll(from, to);
    }
    // DO marks the Pope's and the bishop's names "N.p" and "N.b" (Te igitur):
    // the plain "N." the reader shows.
    t = t.replaceAll(RegExp(r'\bN\.[pb](?=[\s,.;:]|$)'), 'N.');
    b.lines[k] = Line(kinds[l.text] ?? l.kind, t);
  }
}

bool _spoken(Line l) => !const {
  Kind.rubric,
  Kind.heading,
  Kind.separator,
  Kind.include,
  Kind.proper,
}.contains(l.kind);

/// [pairedFixes]: the translation's spoken line at the place of a Latin line
/// that begins so.
void _applyPairedFixes(Block latin, Block other, Map<String, String> fixes) {
  final la = latin.lines.where(_spoken).toList();
  final tr = [
    for (var k = 0; k < other.lines.length; k++)
      if (_spoken(other.lines[k])) k,
  ];
  for (final MapEntry(:key, :value) in fixes.entries) {
    for (var i = 0; i < la.length && i < tr.length; i++) {
      if (la[i].text.startsWith(key)) {
        other.lines[tr[i]] = Line(other.lines[tr[i]].kind, value);
      }
    }
  }
}

/// Where Latin has a conditional block the translation lacks (e.g. a
/// one-line Requiem rubric), inserts an empty block so indices stay aligned.
void _padMissingConditionals(List<Block> latin, List<Block> other) {
  for (var j = 0; j < latin.length; j++) {
    final w = latin[j].when;
    if (w != null &&
        (j >= other.length || other[j].when != w) &&
        other.length < latin.length) {
      other.insert(j, Block(w));
    }
  }
}

/// Replaces known includes with the prayer text and adds what DO generates
/// in code; leaves proper slots as markers.
List<Block> _resolve(Block b, Map<String, List<Line>> prayers, String lang) {
  // The dismissal: DO picks one of four in code. Without a calendar we keep
  // "Ite, missa est" for every Mass except Requiems ("Requiescant in pace").
  // The alleluia (Easter octave) and Benedicamus Domino (no Gloria) forms
  // will come with the calendar.
  if (b.lines.length == 1 && b.lines.single.text == 'itemissaest') {
    final ite = prayers['IteMissa']!;
    return [
      Block('nD')..lines.addAll(ite.sublist(0, 2)),
      Block('D')..lines.addAll(ite.sublist(6, 8)),
    ];
  }
  // The Asperges precedes only the principal sung Mass on Sundays; DO
  // decides that in code, so mark it solemn-only here.
  final asperges = b.lines.length == 1 && b.lines.single.text == 'Vidiaquam';
  final r = Block(asperges ? (b.when ?? 'S') : b.when);
  for (final l in b.lines) {
    final isRef = l.kind == Kind.include || l.kind == Kind.proper;
    final target = isRef ? prayers[includeAliases[l.text]] : null;
    // DO adds the fixed responses around the readings in code
    // (propers.pl): Deo gratias after the Epistle; the announcement with
    // Gloria tibi before the Gospel, Laus tibi (and the priest's Per
    // evangelica dicta) after it.
    if (l.kind == Kind.proper && l.text == 'evangelium') {
      r.lines
        ..add(Line(Kind.versicle, languageByCode(lang).gospelAnnouncement))
        ..addAll(prayers['Gloria tibi']!)
        ..add(l)
        ..addAll(prayers['Laus tibi']!);
    } else if (l.kind == Kind.proper && l.text == 'lectio') {
      r.lines
        ..add(l)
        ..addAll(prayers['Deo gratias']!);
    } else {
      r.lines.addAll(target ?? [l]);
    }
  }
  return [r];
}

/// The Munda cor in German (DO's German has it in Latin, in two spellings).
const _mundaCor =
    'Reinige mein Herz und meine Lippen, allmächtiger Gott, der Du die Lippen '
    'des Propheten Isaias mit glühender Kohle gereinigt hast; so würdige Dich '
    'auch, mich in Deiner gnädigen Erbarmung zu reinigen, damit ich Dein '
    'heiliges Evangelium würdig verkünden könne. Durch Christus, unsern Herrn. '
    'Amen.';
