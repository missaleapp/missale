// Corrections the Propers importer applies to Divinum Officium's texts:
// fixes to its sections, letters its translations misread from their scans,
// and texts it left in another language. Data only; the code that applies
// them is in propers_import.dart.
part of 'propers_import.dart';

/// Source fixes to DO's Propers, by "Folder/file [section]": each a text as
/// DO has it and as the Missal reads it. Kept here, never in the generated
/// JSON; the importer warns when one no longer finds its text.
const _properFixes = <String, List<(String, String)>>{
  // Found by comparing each text's length with its Latin (2026-11).
  // The Holy Name's Paschaltide Alleluia: its second verse left in Latin.
  'Portugues/Sancti/01-03n [GradualeP]': [
    (
      '!Ps 144:1\nExaltábo te, Deus meus, Rex: et benedícam nómini sancto tuo, Jesu, in sǽculum, et in sǽculum sǽculi. Allelúja.',
      '!Sl 144:1\nExaltar-vos-ei, ó meu Deus e Rei: e bendirei o vosso santo nome, ó Jesus, pelos séculos e pelos séculos dos séculos. Aleluia.',
    ),
  ],
  'Portugues/Sancti/05-02 [Communio]': [
    (
      'Aquilo que vos digo ao ouvido pregai-o sobre os tectos, aleluia.',
      'Aquilo que vos digo nas trevas, dizei-o à luz, diz o Senhor; e o que ouvis ao ouvido, pregai-o sobre os tectos, aleluia.',
    ),
  ],
  // "Qui cum eódem Deo Patre et Spíritu Sancto vivis et regnas".
  'Portugues/Sancti/06-13 [Secreta]': [
    ('como hóstia viva.', 'como hóstia viva.\n\$Qui vivis'),
  ],
  'Francais/Sancti/01-20 [Offertorium]': [
    ('qui avez le cœur droit, alléluia, alléluia.', 'qui avez le cœur droit.'),
  ],
  'Francais/Sancti/08-08 [Offertorium]': [
    ('qui avez le cœur droit, alléluia, alléluia.', 'qui avez le cœur droit.'),
  ],
  // Ps 44:15, to "próximæ ejus afferéntur tibi".
  'Francais/Sancti/02-05 [Offertorium]': [
    (
      'vos compagnes seront présentées au milieu de la joie et de l’allégresse. On les conduira au temple du roi.',
      'vos compagnes vous seront présentées.',
    ),
  ],
  // Micah 7:18-20: the verses DO's Spanish leaves out.
  'Espanol/Tempora/093-6 [LectioL3]': [
    (
      'de las reliquias de tu herencia? Tú te mostrarás veraz a Jacob y misericordioso a Abraham, como lo juraste antiguamente a nuestros padres.',
      'de las reliquias de tu herencia? No desfogará más su furor, porque se complace en la misericordia. Volverá a compadecerse de nosotros: sepultará nuestras iniquidades y arrojará a lo profundo del mar todos nuestros pecados. Tú te mostrarás veraz a Jacob y misericordioso a Abraham, como lo juraste a nuestros padres desde los tiempos antiguos, oh Señor, Dios nuestro.',
    ),
  ],
  // The genuflection where the Latin has it, before "procidentes".
  'Portugues/Sancti/01-06 [Evangelium]': [
    (
      'sua mãe; e, de joelhos, O adoraram. (Ajoelhar) E, tendo',
      'sua mãe; (Ajoelhar) e, de joelhos, O adoraram. E, tendo',
    ),
  ],
  // The typical edition: "In illo témpore: Dixit Iesus Simóni Petro".
  'Latin/Sancti/09-03 [Evangelium]': [
    (
      'In illo témpore, dicit Jesus Simóni Petro',
      'In illo témpore: Dixit Jesus Simóni Petro',
    ),
  ],
  // Portuguese major feasts (2026-11).
  'Portugues/Sancti/03-19 [Introitus]': [
    ('((T. P. Aleluia, aleluia.))', '(T. P. Aleluia, aleluia.)'),
  ],
  // The Latin's Communion has no Paschal alleluia (Missale Romanum 1962).
  'Portugues/Sancti/03-25 [Communio]': [(' (T. P. Aleluia.)', '')],
  'Portugues/Sancti/03-25 [Introitus]': [
    ('(T. P. Aleluia, aleluia).', '(T. P. Aleluia, aleluia.)'),
  ],
  'Portugues/Sancti/06-24 [Offertorium]': [
    ('do Líbano. Aleluia.', 'do Líbano. (Aleluia.)'),
  ],
  'Portugues/Tempora/Pasc5-4 [Graduale]': [
    ('ao som da trombeta.\nAleluia.\n', 'ao som da trombeta. Aleluia.\n'),
  ],
  'Portugues/Tempora/Pent01-4 [Graduale]': [
    ('permanece em mim e Eu nele.', 'permanece em mim e Eu nele. Aleluia.'),
  ],
  'Portugues/Sancti/12-25m1 [Graduale]': [
    (
      'dos escolhidos.\nV. Eu Vos gerei no meu seio, antes da aurora. O soberano',
      'dos escolhidos: Eu Vos gerei no meu seio, antes da aurora.\nV. O soberano',
    ),
  ],
  // The Gospel is John 21:15-19 (to "clarificaturus esset Deum").
  'Latin/Sancti/06-28r [Evangelium]': [
    ('Joannes 21:15-10', 'Joannes 21:15-19'),
  ],
  // Our Lady of Mount Carmel: the Missal (and Lasance's Latin) reads "de
  // cujus solemnitáte gaudent Angeli"; "assumptione" is the old Assumption
  // Introit's. DO's own English has "for whose solemnity".
  // The stripping of the altars: the 1955 Holy Week's antiphon is Pius XII's
  // Psalter's (Missal of 1962, p. 161: "Dividunt sibi indumenta mea", the
  // rubric's "repetita antiphona Dividunt"), not the Vulgate's DO gives.
  'Latin/Tempora/Quad6-4rm2 [Post Missam]': [
    (
      'Divisérunt sibi vestiménta mea: et super vestem meam misérunt sortem.',
      'Dividunt sibi induménta mea, et de veste mea mittunt sortem.',
    ),
  ],
  'English/Tempora/Quad6-4rm2 [Post Missam]': [
    (
      'Ant. They parted my garments amongst them; and upon my vesture they cast lots.',
      'Ant. They divide my garments among them, and for my vesture they cast lots.',
    ),
  ],
  'Francais/Tempora/Quad6-4rm2 [Post Missam]': [
    (
      'Ant. Ils se sont partagé mes vêtements, et ils ont tiré au sort ma tunique.',
      'Ant. Ils se partagent mes vêtements, et ils tirent au sort ma tunique.',
    ),
  ],
  'Espanol/Tempora/Quad6-4rm2 [Post Missam]': [
    (
      'Ant. Se repartieron mis vestiduras, y sobre mi túnica echaron suertes.',
      'Ant. Se reparten mis vestiduras, y sobre mi túnica echan suertes.',
    ),
  ],
  'Latin/Sancti/07-16 [Introitus]': [
    (
      'de cujus assumptione gaudent, angeli, et collaudant',
      'de cujus solemnitáte gaudent Angeli, et colláudant',
    ),
  ],
  // Lines DO's Portuguese and Spanish leave in English inside a translated
  // block, translated from the Latin for this missal (2026-10).
  // The Latin's last word copied after the translated one.
  'Portugues/Tempora/Pent23-0 [Graduale]': [
    ('minha oração. Aleluia.\nAlleluia.', 'minha oração. Aleluia.'),
  ],
  // The Easter Gradual's alleluias where the Latin has them.
  'Portugues/Tempora/Pasc0-0 [Graduale]': [
    ('Aleluia, aleluia.\n!Sl.', '!Sl.'),
    ('alegremo-nos n’Ele.', 'alegremo-nos nele.'),
    (
      'a sua misericórdia é eterna.',
      'a sua misericórdia é eterna. Aleluia, aleluia.',
    ),
  ],
  'Portugues/Tempora/Pent03-0r [Graduale]': [
    ('V. eus é juiz', 'V. Deus é juiz'),
  ],
  // The conclusion before the prayer.
  'Francais/Tempora/Pasc1-0 [Secreta]': [
    (
      '\$Per Dominum.\nAccueillez, Seigneur, les présents de votre Église transportée d\'allégresse, et puisque vous lui avez donné un si grand sujet de joie, accordez-lui le bienfait d\'un bonheur sans fin.',
      'Accueillez, Seigneur, les présents de votre Église transportée d\'allégresse, et puisque vous lui avez donné un si grand sujet de joie, accordez-lui le bienfait d\'un bonheur sans fin.\n\$Per Dominum.',
    ),
  ],
  // The Easter Gradual has no Alleluia before "Hæc dies".
  'Francais/Tempora/Pasc0-0 [Graduale]': [('Alléluia, alléluia.\n!', '!')],
  'English/Tempora/Pasc0-0 [Graduale]': [('Alleluia, alleluia\n!', '!')],
  // Douay-Rheims's whole last verse where the Missal ends inside it,
  // checked in the 1962 Missal (bin/check_readings.dart): Easter Friday
  // (1 Peter 3:22, "qui est in déxtera Dei"), Easter III (2:19, "Hæc est
  // enim grátia: in Christo Jesu, Dómino nostro").
  // DO's Spanish stops short of the Missal (bin/check_readings.dart): St
  // Basil's Gospel without Luke 14:34-35 (here in Scío's words), the
  // Lesson of Tuesday in Passion Week without Daniel 14:41b-42 (Scío has no
  // Old Testament: this missal's own words, from the Missal's Latin).
  'Espanol/Sancti/06-14 [Evangelium]': [_basil],
  'Espanol/Tempora/Quad5-2 [Lectio]': [_daniel],
  'Espanol/Tempora/Quad5-2t [Lectio]': [_daniel],
  'English/Tempora/Pasc0-5 [Lectio]': [_easterFriday],
  'English/Tempora/Pasc0-5t [Lectio]': [_easterFriday],
  'English/Tempora/Pasc3-0 [Lectio]': [_easterIII],
  'English/Tempora/Pasc3-0r [Lectio]': [_easterIII],
  // Corpus Christi: the Alleluia verse's own alleluia.
  'Espanol/Tempora/Pent01-4 [Graduale]': [
    ('en mi permanece, y yo en él.', 'en mí permanece, y yo en él. Aleluya.'),
  ],
  // The Latin's "Initium sancti Evangélii" (the genealogy opens the book).
  'Espanol/Sancti/09-08 [Evangelium]': [
    ('Lectura + del Santo Evangelio', 'Comienzo + del Santo Evangelio'),
  ],
  // Christmas, Day: "Initium sancti Evangélii" (the genuflection before
  // "Et Verbum caro factum est" is in _misreadings: the Last Gospel too).
  'English/Sancti/12-25m3 [Evangelium]': [
    ('Continuation ++ of the Holy Gospel', 'Beginning ++ of the Holy Gospel'),
  ],
  'Espanol/Sancti/12-25m3 [Evangelium]': [
    ('Continuación ++ del santo Evangelio', 'Comienzo ++ del santo Evangelio'),
  ],
  // Vigil of St John Baptist (Luke 1:5) and St Joachim (Matthew 1:1):
  // "Initium sancti Evangélii".
  'English/Sancti/06-23 [Evangelium]': [
    ('Continuation + of the Holy Gospel', 'Beginning + of the Holy Gospel'),
  ],
  'English/Sancti/08-16 [Evangelium]': [
    ('Continuation + of the Holy Gospel', 'Beginning + of the Holy Gospel'),
  ],
  'Portugues/Sancti/12-25m3 [Evangelium]': [
    ('Continuação ++ do santo Evangelho', 'Início ++ do santo Evangelho'),
    (
      'E o Verbo fez-se carne (genuflecte-se) e habitou',
      '(genuflecte-se) E o Verbo fez-se carne e habitou',
    ),
  ],
  'Portugues/Sancti/12-25m2 [Lectio]': [('!Titus 3:4-7', '!Tt 3:4-7')],
  // The Latin's "Initium sancti Evangélii" (the genealogy opens the book).
  'English/Sancti/09-08 [Evangelium]': [
    ('Continuation + of the Holy Gospel', 'Beginning + of the Holy Gospel'),
  ],
  'English/Tempora/Pent01-4 [Graduale]': [
    ('abides in Me and I in him.', 'abides in Me and I in him. Alleluia.'),
  ],
  // The Alleluia verse's reference written as text.
  'English/Tempora/Pent22-0 [Graduale]': [('\nPs 113:11\n', '\n!Ps 113:11\n')],
  // Ps 90:4, "scuto circúmdabit te véritas ejus".
  'Francais/Tempora/Quad1-0 [Offertorium]': [
    (
      'sous ses ailes tu seras plein d’espoir.',
      'sous ses ailes tu seras plein d’espoir. Sa vérité t’environnera comme un bouclier.',
    ),
  ],
  // Ps 54:23, "Jacta cogitátum tuum in Dómino: et ipse te enútriet".
  'Francais/Tempora/Pent03-0r [Graduale]': [
    (
      'Tandis que je criais vers le Seigneur',
      'Remets ton souci au Seigneur, et il te nourrira. Tandis que je criais vers le Seigneur',
    ),
  ],
  // The Alleluia verse joined to its reference ("~"); Ps 54:17, "Dum
  // clamárem ad Dóminum, exaudívit vocem meam".
  'Portugues/Tempora/Quad1-1 [Graduale]': [
    (
      'O Lord, deal with us not according to our sins, nor requite us according to our crimes.',
      'Senhor, não nos trateis segundo os nossos pecados, nem nos retribuais segundo as nossas iniquidades.',
    ),
  ],
  'Portugues/Tempora/Quad6-0r [Evangelium]': [
    (
      'The Passion of Our Lord Jesus Christ according to Matthew.',
      'Paixão de Nosso Senhor Jesus Cristo, segundo S. Mateus.',
    ),
  ],
  'Portugues/Tempora/Quad6-0r [Communio]': [
    (
      'Father, if this cup cannot pass away, unless I drink it, Your will be done.',
      'Pai, se este cálice não pode passar sem que eu o beba, faça-se a vossa vontade.',
    ),
  ],
  'Portugues/Tempora/Quad6-0t [Prelude]': [
    ('!!GOSPEL', '!!EVANGELHO'),
    (
      'At the return of the procession two or four cantors go into the church and, shutting the door, stand facing towards the procession, singing the two first verses of the Gloria laus. These the priest repeats with those who are outside the church. The other verses, all or in part as may be found desirable, are then sung by those within, thoses remaining ourside answering Gloria, laus . . . after every second verse:',
      'Ao voltar a procissão, dois ou quatro cantores entram na igreja e, fechada a porta, voltados para a procissão, cantam os dois primeiros versos do Gloria laus, que o sacerdote repete com os que ficaram fora da igreja. Os outros versos, todos ou em parte, conforme pareça conveniente, são cantados pelos que estão dentro, e os que estão fora respondem Gloria, laus... depois de cada dois versos:',
    ),
    (
      'Here the celebrant puts incense into the thurible and sprinkles the palms thrice with holy water, reciting the anthem Asperges me without the psalm; then he incenses them thrice, and preceeds:',
      'Aqui o celebrante põe incenso no turíbulo e asperge os ramos três vezes com água benta, recitando a antífona Asperges me sem o salmo; depois incensa-os três vezes e prossegue:',
    ),
  ],
  'Portugues/Tempora/Quad6-4 [Post Missam]': [
    (
      'After the Maundy, the officiating priest washes his hands, and removes the cloth. Then returning to the place whence he came he puts on the cope and, standing with his head uncovered, he says:',
      'Terminado o Mandátum, o oficiante lava as mãos e tira a toalha. Depois, voltando ao lugar de onde veio, reveste-se do pluvial e, de pé e com a cabeça descoberta, diz:',
    ),
  ],
  'Portugues/Tempora/Quad5-5 [Oratio]': [
    (
      'O God, in Whose Passion the sword, according to the prophecy of blessed Simeon, pierced through the soul of Mary, the glorious Virgin and Mother, mercifully grant that we, who reverently commemorate her piercing through and her suffering, may, by the interceding glorious merits of all the saints faithfully standing by the Cross, obtain the abundant fruit of Your passion.',
      'Ó Deus, em cuja Paixão, segundo a profecia de Simeão, uma espada de dor transpassou a dulcíssima alma da gloriosa Virgem e Mãe Maria, concedei propício que, venerando a memória da sua transfixão e da sua dor, alcancemos o feliz efeito da vossa Paixão, pelos gloriosos méritos e preces de todos os Santos que estiveram fielmente junto à Cruz.',
    ),
  ],
  'Portugues/Tempora/Quad5-5 [Commemoratio Oratio]': [
    ('!For the Feria', '!Pela féria'),
    (
      'Graciously pour forth Your grace into our hearts, we beseech You, O Lord, that, keeping our sinful inclinations under control by self-denial, we may suffer for a brief while rather than be condemned to everlasting punishment.',
      'Infundi benigno, Senhor, Vos suplicamos, a vossa graça em nossos corações, para que, reprimindo os nossos pecados com a mortificação voluntária, soframos antes nesta vida do que sejamos condenados aos suplícios eternos.',
    ),
  ],
  // Short lines left in English: titles, headings, references.
  'Portugues/Tempora/093-6 [Lectio]': [
    ('Lesson\n', 'Lição da Epístola do B. Ap.º Paulo aos Hebreus\n'),
  ],
  'Portugues/Tempora/Adv3-6 [LectioL5]': [('!HYMN', '!HINO')],
  'Portugues/Tempora/Quad1-6 [LectioL5]': [('!HYMN', '!HINO')],
  'Portugues/Tempora/Quad3-1 [Lectio]': [('!4 Kings, 5:1-15', '!4 Rs 5:1-15')],
  'Portugues/Tempora/Quad3-6 [Introitus]': [('!Sl 5:4 To', '!Sl 5:4')],
  'Espanol/Tempora/Quad3-6 [Introitus]': [('!Ps 5:4 To', '!Ps 5:4')],
  'Portugues/Tempora/Quad3-6t [Introitus]': [('!Sl 5:4 To', '!Sl 5:4')],
  'Espanol/Tempora/Quad3-6t [Introitus]': [('!Ps 5:4 To', '!Ps 5:4')],
  'Espanol/Sancti/12-26 [Commemoratio Postcommunio]': [
    ('!For Octave of Nativity', '!Por la Octava de Navidad'),
  ],
  'Portugues/Tempora/Quad4-1 [Lectio]': [('!Kings 3:16-28', '!3 Rs 3:16-28')],
  'Francais/Commune/C6a-1 [Tractus]': [
    (
      'The king greatly desires thy beauty, since he is the Lord, your God.',
      'Car le Roi a désiré ta beauté, parce qu’il est le Seigneur ton Dieu.',
    ),
  ],
  // DO's Latin heads the Chrism Mass's Preface "special".
  'Latin/Ordo/Prefationes [Chrismatis]': [('!special', '!Chrismatis')],
  'Portugues/Commune/C6a-1 [Tractus]': [
    (
      'The king greatly desires thy beauty, since he is the Lord, your God.',
      'Porque o Rei se enamorou da tua beleza, pois Ele é o Senhor, teu Deus.',
    ),
    ('!Ps 44:12, 13 and 10', '!Sl 44:12, 13 e 10'),
  ],
  'Espanol/Tempora/Quad6-0 [Prelude]': [
    ..._spanishPalms,
    (
      'The priest still standing at the epistle corner, sings:',
      'El sacerdote, aún de pie en el lado de la Epístola, canta:',
    ),
  ],
  'Espanol/Tempora/Quad6-0t [Prelude]': [
    ..._spanishPalms,
    (
      'The priest still standing at the epistle corner, sings:',
      'El sacerdote, aún de pie en el lado de la Epístola, canta:',
    ),
  ],
};

/// Misread letters in DO's translations, applied to every section of the
/// language (each is found only where it is wrong). Found by looking for rare
/// words that one usual misreading turns into a common word of the same
/// texts (rn/m, In/m, c/e, t/f, words run together), each checked against
/// the Latin.
const _misreadings = <String, List<(String, String)>>{
  // DO's Latin: an accent elsewhere than the word's usual form (found by
  // comparing each word with its other forms), and misread letters.
  'Latin': [
    // Words run together (a space lost after a stop, two words
    // joined), found by scanning every text (2026-11).
    ('laDor labiórum', 'labor labiórum'),
    ('Creseat in nobis', 'Crescat in nobis'),
    ('efFéctus', 'efféctus'),
    ('magnum deI córem', 'magnum decórem'),
    ('estDóminus', 'est Dóminus'),
    // The Commons of an Apostle's vigil and of a Virgin (C1v, C6a-1): a
    // word broken by a semicolon, a stop for a comma.
    ('Dómine, quae; sumus', 'Dómine, quǽsumus'),
    ('quóniam bo; num est', 'quóniam bonum est'),
    (
      'N., quǽsumus. Dómine, supplicatióne',
      'N., quǽsumus, Dómine, supplicatióne',
    ),
    // The Common of several Martyrs' Secret (C3a; St Placid's, checked in
    // the 1962 Missal: "nostrae devotionis").
    (
      'Múnera tibi, Dómine, nostra devotiónis',
      'Múnera tibi, Dómine, nostræ devotiónis',
    ),
    // Found word by word against the 1962 Missal (missale62.pdf,
    // app/tool/compare_latin.dart): St John Capistran's Postcommunion,
    // Jer 1:5, Sts Abdon and Sennen's Collect, St Ignatius's Secret, Rom
    // 10:15, Ezek 18:8, Exod 32:12.
    ('spirituáli pópulo recreáti', 'spirituáli póculo recreáti'),
    ('sanctificári te, et prophétam', 'sanctificávi te, et prophétam'),
    ('adversitátibus liberáti', 'adversitátibus liberári'),
    ('in veritáte sanctíficet', 'in veritáte sanctíficent'),
    ('evangelizándum bona', 'evangelizántium bona'),
    ('ab iniquitáte avértent', 'ab iniquitáte avérterit'),
    ('Ne quæro dicant', 'Ne quæso dicant'),
    // Found against the Vulgate (2026-11): Apoc 19:5, Gal 6:16.
    ('Allelúja, tit vox de throno', 'Allelúja. Et vox de throno'),
    ('pax sin per illos', 'pax super illos'),
    // Citations, found against the translations' (app/tool/
    // check_translations.dart) and checked in the Vulgate.
    ('!Ps 7:26-27', '!Ps 117:26-27'),
    ('!Dan 3:31; 31:29; 31:35', '!Dan 3:31; 3:29; 3:35'),
    ('!Ps 128:7', '!Ps 123:7'),
    ('!Matt 6:18', '!Matt 16:18'),
    ('!Joann 15-16', '!Joann 15:16'),
    ('!Matt 25:20; 20:21', '!Matt 25:20-21'),
    ('!Dan 5:58', '!Dan 3:58'),
    ('!Ps 71:8; 78:11', '!Ps 71:8; 71:11'),
    ('!Ps 38:12, 6', '!Ps 33:12, 6'),
    ('!Ps 36:30-81', '!Ps 36:30-31'),
    // St Francis Caracciolo's Introit joins Ps 21:15 ("Factum est cor meum
    // tamquam cera") and 68:10.
    (
      '!Ps 68:10.\nv. Factum est cor meum',
      '!Ps 21:15; 68:10\nv. Factum est cor meum',
    ),
    // Hebrews 1:3, Christmas Day.
    ('figúra substántia? ejus', 'figúra substántiæ ejus'),
    // Corpus Christi: the Gospel's title without its cross.
    (
      'Sequéntia sancti Evangéli secúndum Joánnem',
      'Sequéntia + sancti Evangélii secúndum Joánnem',
    ),
    ('Adjúva me', 'Adjuva me'),
    ('Actuum Apostólorum', 'Actuum Apostolórum'),
    ('Confitéantur Dómino', 'Confiteántur Dómino'),
    ('Pater de cǽlis', 'Pater de cælis'),
    ('Déus, qui', 'Deus, qui'),
    ('excíta in omnem', 'excita in omnem'),
    ('fámiliam tuam', 'famíliam tuam'),
    ('pax hóminibus', 'pax homínibus'),
    ('ad láudem', 'ad laudem'),
    ('et láudis', 'et laudis'),
    ('Pange língua', 'Pange lingua'),
    ('Dei meì', 'Dei mei'),
    ('cœléstibus mýsteriis', 'cœléstibus mystériis'),
    ('sub pédibus nóstris', 'sub pédibus nostris'),
    ('obsécro', 'obsecro'),
    ('Prǽsta', 'Præsta'),
    ('ut quórum', 'ut quorum'),
    ('Vírginis Spónsi', 'Vírginis Sponsi'),
    ('pietátis sémper', 'pietátis semper'),
    ('ad Ábraham', 'ad Abraham'),
    ('neque ángeli', 'neque Angeli'),
    ('et ángelis', 'et angelis'),
    ('meæ ángelus', 'meæ angelus'),
    ('adapériat áures', 'adapériat aures'),
    ('secúndum Matthaéum', 'secúndum Matthǽum'),
    ('Mensae coelestis participles', 'Mensae coelestis participes'),
    ('aqua sapientæ', 'aqua sapientiæ'),
    ('flammis adiire', 'flammis adire'),
    ('gloriæ tuæ particepes', 'gloriæ tuæ participes'),
    ('Déinde post', 'Deinde post'),
    ('lectum Pasehæ', 'lectum Paschæ'),
    ('super earn', 'super eam'),
    ('oninípotens', 'omnípotens'),
    ('qui pétit', 'qui petit'),
    ('sanetórum', 'sanctórum'),
    ('posse, tune cæremonia', 'posse, tunc cæremonia'),
    ('flectunt; tune diaconus', 'flectunt; tunc diaconus'),
    ('qui tácitis verbum', 'qui fácitis verbum'), // Ps 102:20
    // Found by a Latin dictionary (Karl Zeiler's, accents and ligatures
    // set aside): misread letters, mostly in the Holy Week rubrics.
    ('sǽcula sæcolorum', 'sǽcula sæculórum'),
    ('sedére tecérunt', 'sedére fecérunt'),
    ('digne et cpmpeténter', 'digne et competénter'),
    ('utrumque infundií Sacerdos', 'utrumque infundit Sacerdos'),
    ('candela: etrursum', 'candela: et rursum'),
    ('abtantibus sibi', 'astantibus sibi'),
    ('divína instituti one formáti', 'divína institutióne formáti'),
    ('sicut et nos dimittibus', 'sicut et nos dimittimus'),
    ('institutióne formǽti', 'institutióne formáti'),
    ('orationis dominicse', 'orationis dominicæ'),
    ('seu alius ministranttiun', 'seu alius ministrantium'),
    ('Dum autem sanctse Crucis', 'Dum autem sanctæ Crucis'),
    ('Antequant incipiaty dicit', 'Antequam incipiat, dicit'),
    ('saltern in ordine', 'saltem in ordine'),
    ('Christum defriménta', 'Christum detriménta'),
    ('et exprobréverint', 'et exprobravérint'),
    (
      'Dia;ono præbente linteum ad absergendum',
      'Diacono præbente linteum ad abstergendum',
    ),
    ('hæc subicripta', 'hæc subscripta'),
    ('illorum pedem avat', 'illorum pedem lavat'),
    ('Subdiacono singuloum', 'Subdiacono singulorum'),
    ('aquam miniítrantibus', 'aquam ministrantibus'),
    ('per ordinem lispositis', 'per ordinem dispositis'),
    ('ad otionem pedum', 'ad lotionem pedum'),
    ('iisdem Diaono', 'iisdem Diacono'),
    ('pétii benedictionem', 'petit benedictionem'),
    (
      'astan tibus duobus Acolythis cum can delabris',
      'astantibus duobus Acolythis cum candelabris',
    ),
    ('in thuri bulo', 'in thuribulo'),
    ('librum Ev angeliorum', 'librum Evangeliorum'),
    ('usque adlocum', 'usque ad locum'),
    ('habéntem niitti', 'habéntem mitti'),
    ('luminaribus a ccedens', 'luminaribus accedens'),
    ('semper ilustrári', 'semper illustrári'),
    ('cuius præscibus', 'cuius précibus'),
    ('et æstimála est', 'et æstimáta est'),
    ('santificávi te', 'sanctificávi te'),
    ('per heec mystéria', 'per hæc mystéria'),
    ('etevertérunt sensum', 'et evertérunt sensum'),
    ('et fruc tum afferatis', 'et fructum afferatis'),
    ('montémque tumántem', 'montémque fumántem'),
    ('sicut dispósuii mihi', 'sicut dispósuit mihi'),
    ('quóies vólui', 'quóties vólui'),
    ('proféctus ráliquit', 'proféctus relíquit'),
    ('Martyris tu iet Episcopi', 'Martyris tui et Episcopi'),
    ('quasi cypresses in monte', 'quasi cypressus in monte'),
    ('notum vobisfacio', 'notum vobis fácio'),
    ('Improperium exspedtavit', 'Improperium exspectavit'),
    ('et sistinui qui', 'et sustinui qui'),
    ('eorum partier et', 'eorum pariter et'),
    ('gloriantes, parecipua', 'gloriantes, præcipua'),
    ('auxilium mirabliliter', 'auxilium mirabiliter'),
    ('pronite corda vestra', 'ponite corda vestra'), // Ps 47:14
    ('fiant patrocino', 'fiant patrocinio'),
    ('totus non capift orbis', 'totus non capit orbis'),
    ('continuáta pæsídia', 'continuáta præsídia'),
    ('minus fui ab its qui', 'minus fui ab iis qui'),
    ('praestas auditium', 'praestas auditum'),
    ('Initio congnovi', 'Initio cognovi'),
    ('virginitatis condore', 'virginitatis candore'),
    ('si sciret paterfamólias', 'si sciret paterfamílias'),
    ('glóriæ tuæ cántimus', 'glóriæ tuæ cánimus'),
    ('crucis cœcos', 'crucis cæcos'),
    ('Tensa lax víscera', 'Tensa laxa víscera'),
    ('Dómini, accés sit', 'Dómini, accéssit'),
    ('sine Orémus.subjungit', 'sine Orémus subjungit'),
    ('eórum\\, qui tibi', 'eórum, qui tibi'),
    // Found by comparing with the typical edition (1962) word by word.
    ('Non ut confúndant vos', 'Non ut confúndam vos'), // 1 Cor 4:14
    ('accéndat, cui Cor', 'accéndat, qui Cor'),
    ('annis cœléstibus', 'armis cœléstibus'),
    ('et saturári sunt', 'et saturáti sunt'),
    ('Inter dígitum tuum', 'Infer dígitum tuum'), // John 20:27
    ('jugo et vetústa servitúte', 'jugo ex vetústa servitúte'),
  ],
  'English': [
    // Words run together (a space lost after a stop, two words
    // joined), found by scanning every text (2026-11).
    ('this.The assembly', 'this. The assembly'),
    ('protection.And', 'protection. And'),
    ('not.Now this', 'not. Now this'),
    ('Beloved:Godliness', 'Beloved: Godliness'),
    // Citations other than the Latin's (app/tool/check_translations.dart).
    ('!Ps 4:1', '!Ps 104:1'),
    ('!Ps 65:1-2; 85:16', '!Ps 65:1-2; 65:16'),
    ('!Ps 61:1', '!Ps 16:1'),
    ('!Ps 33:12; 32:6', '!Ps 33:12; 33:6'),
    ('!Ps 39:18-19', '!Ps 33:18-19'),
    ('!Lev 21:41, 43', '!Lev 23:41, 43'),
    ('!Eccli 24:5; 14:7; 14:9-11; 24:30-31', '!Eccli 24:5, 7, 9-11, 30-31'),
    ('!Judith 13:22-25; 13:15; 13:10', '!Judith 13:22-25; 15:10'),
    ('Thy wonderous works', 'Thy wondrous works'),
    // Found by LanguageTool's grammar check (2026-11).
    ('may became yet more pleasing', 'may become yet more pleasing'),
    (
      'When the priest enter the baptistery',
      'When the priest enters the baptistery',
    ),
    (
      'these our offerings thy wondrous mystery of which',
      'these our offerings, the wondrous mystery of which',
    ),
    // The genuflection before "Et Verbum caro factum est" (John 1:14).
    (
      '. And the Word was made flesh (Genuflect), and dwelt',
      '. (Genuflect) And the Word was made flesh, and dwelt',
    ),
    // Paschal alleluias some Commons write in French.
    ('(Alléluia, alléluia.)', '(Alleluia, alleluia.)'),
    ('thoses remaining ourside', 'those remaining outside'),
    ('with the waterand with bis hands', 'with the water and with his hands'),
    ('two acoltyes', 'two acolytes'),
    ('secure us aeternal joys', 'secure us eternal joys'),
    ('alleluia, allleuia, alleluia', 'alleluia, alleluia, alleluia'),
    ('they begam to be abated', 'they began to be abated'),
    ('Dealy belovrd', 'Dearly beloved'),
    ('have beseiged me', 'have besieged me'),
    ('the paschal candel', 'the paschal candle'),
    ('they caried palm', 'they carried palm'),
    ('acolyte carring', 'acolyte carrying'),
    ('lays aside the casuble', 'lays aside the chasuble'),
    ('The proest pours', 'The priest pours'),
    ('oil of cathechumens', 'oil of catechumens'),
    ('Martyr, clease us', 'Martyr, cleanse us'),
    ('we may be conforted', 'we may be comforted'),
    ('living creaturs', 'living creatures'),
    ('Conqueror of dath', 'Conqueror of death'),
    ('despise all eartly things', 'despise all earthly things'),
    ('taught by a eavenly', 'taught by a heavenly'),
    ('hast drawn em out', 'hast drawn me out'), // extraxísti me
    ('was fiften cubits', 'was fifteen cubits'),
    ('through her intercesion', 'through her intercession'),
    ('may losen the bonds', 'may loosen the bonds'),
    ('Let no man shay', 'Let no man say'),
    ('this mindling of the chrism', 'this mingling of the chrism'),
    ('chrism of santification', 'chrism of sanctification'),
    ('there was not voice nor sense', 'there was no voice nor sense'),
    ('hast make us partekers', 'hast made us partakers'),
    ('thrice, and preceeds:', 'thrice, and proceeds:'),
    ('ever to rejoyce', 'ever to rejoice'),
    ('profit all to salvatlon', 'profit all to salvation'),
    ('thy setvants', 'thy servants'),
    ('he spinkles them', 'he sprinkles them'),
    ('with deed what he taight', 'with deed what he taught'),
    ('In illo termpore', 'In illo tempore'),
    ('with him in th eark', 'with him in the ark'),
    (
      'whi trust is the intercession of thyne',
      'whose trust is in the intercession of thine',
    ),
    ('Pláceat tihi', 'Pláceat tibi'),
    ('God, unchangable power', 'God, unchangeable power'),
    ('stir up thy might uppon', 'stir up thy might upon'),
    ('a sweet weigth', 'a sweet weight'),
    ('almighty God, wouchsafe', 'almighty God, vouchsafe'),
    ('end hast not withholden', 'and hast not withholden'),
    ('mouth; form the horns', 'mouth; from the horns'),
    // Found by comparing the translations of the same Latin.
    ('band the sea overwhelmed', 'and the sea overwhelmed'),
    ('the holy chanels of', 'the holy channels of'),
    ('with the virtute of', 'with the virtue of'),
    ('hast make us partakers', 'hast made us partakers'),
    ('make a horn to spout', 'make a horn to sprout'),
    (
      'the Mother of Jesus, has been betrothed',
      'the Mother of Jesus, had been betrothed',
    ),
    ('who greatly delight in His', 'who greatly delights in His'),
    (
      'because they know that He was the Christ',
      'because they knew that He was the Christ',
    ),
    ('for their is the kingdom', 'for theirs is the kingdom'),
    // Odd characters.
    ('will speak speak peace', 'will speak peace'),
    ('!Ps7 8:8-9', '!Ps 78:8-9'),
    ('V. Ps78:8-9 O Lord', 'V. Ps 78:8-9 O Lord'),
    ('forgiveness. \$Per Dominum', 'forgiveness.\n\$Per Dominum'),
    ('rejoicing. V} Although', 'rejoicing.\nV. Although'),
    ('from the lions mouth;', 'from the lion’s mouth;'),
    // Found reading the Sunday Masses beside their Latin (2026-11).
    // The Gospel's title without its cross.
    ('Continuation of the Holy Gospel', 'Continuation + of the Holy Gospel'),
    ('In that time:', 'At that time:'),
    ('In that time,', 'At that time,'),
    (
      'For You shall not commit adultery. You shall not kill. You shall not steal. You shall not bear false witness. You shall not covet;',
      'For, You shall not commit adultery; you shall not kill; you shall not steal; you shall not bear false witness; you shall not covet;',
    ),
    (
      'that with your help we may overcome',
      'that with Your help we may overcome',
    ),
    (
      'they will see the son of Man coming',
      'they will see the Son of Man coming',
    ),
    (
      'with great power and majesty. but when',
      'with great power and majesty. But when',
    ),
    // "Univérsi, qui te exspéctant, non confundéntur, Dómine".
    (
      'No one who waits for You shall be put to shame.\n',
      'No one who waits for You shall be put to shame, O Lord.\n',
    ),
    // Gal 4:6-7, "in corda vestra ... jam non est servus".
    (
      'the Spirit of His Son into our hearts, crying, Abba, Father. So that He is no longer a slave',
      'the Spirit of His Son into your hearts, crying, Abba, Father. So that he is no longer a slave',
    ),
    (
      'Happy they who dwell in Your house. O Lord! continually',
      'Happy they who dwell in Your house, O Lord; continually',
    ),
    // Ps 96:8, "exsultavérunt fíliæ Judæ".
    ('and the cities of Juda rejoice', 'and the daughters of Juda rejoice'),
    (
      'The right hand of the lord has wrought',
      'The right hand of the Lord has wrought',
    ),
    (
      'were resorting to Jesus. He said in a parable',
      'were resorting to Jesus, He said in a parable',
    ),
    // Ps 90:2-3, "Dicet Dómino ... a verbo áspero".
    (
      'Say to the Lord, My refuge and my fortress',
      'He shall say to the Lord, My refuge and my fortress',
    ),
    (
      'from the snare of the fowler, from the destroying pestilence.',
      'from the snare of the fowler, and from the harsh word.',
    ),
    // Ps 90:14, "prótegam eum".
    (
      'I will set him on high because he acknowledges My name',
      'I will protect him because he acknowledges My name',
    ),
    (
      'May these offerings, O Lord, we beseech You, wash away our sins; may it sanctify',
      'May this offering, O Lord, we beseech You, wash away our sins; may it sanctify',
    ),
    // Ps 30:4, "dux mihi eris, et enútries me".
    (
      'for Your name’s sake You will lead and guide me.',
      'for Your name’s sake You will lead me and nourish me.',
    ),
    // Lk 11:25, "scopis mundátam, et ornátam".
    (
      'he finds the place swept. Then',
      'he finds the place swept and garnished. Then',
    ),
    ('becomes worse that the first', 'becomes worse than the first'),
    // Ps 124:1, "non commovébitur in ætérnum, qui hábitat in Jerúsalem".
    (
      'are like Mount Sion, which is immovable; which forever stands.',
      'are like Mount Sion: he who dwells in Jerusalem shall never be moved.',
    ),
    (
      'with the son of the free woman.Therefore',
      'with the son of the free woman. Therefore',
    ),
    // Palm Sunday's Passion (Douay-Rheims).
    ('S.Art Thou the King', 'S. Art Thou the King'),
    (
      'Whither will you of the two to be released',
      'Whether will you of the two to be released',
    ),
    (
      'They all call: S. Let Him be crucified',
      'They all say: S. Let Him be crucified',
    ),
    // A stray C1 control (cp1252's closing quote) after the verse.
    (
      'let Him rescue him, if He loves him.\u0094',
      'let Him rescue him, if He loves him.',
    ),
    (
      'which Thou dost anticipate and inspire\n',
      'which Thou dost anticipate and inspire.\n',
    ),
    (
      'Thomas answered and said to Him: my Lord and my God',
      'Thomas answered and said to Him: My Lord and my God',
    ),
    (
      'Dearly beloved, Whatsoever is born of God',
      'Dearly beloved, whatsoever is born of God',
    ),
    (
      'He hath sent redemption to his people:',
      'He hath sent redemption to his people. Alleluia.',
    ),
    // Lk 24:26, "et ita intráre in glóriam suam".
    (
      'and to rise again from the dead, the third day.',
      'and to rise again from the dead, and so to enter into his glory.',
    ),
    // Ps 145:2, "psallam Deo meo, quámdiu ero".
    (
      'in my life I will praise the Lord:  as long as I shall be.',
      'in my life I will praise the Lord: I will sing to my God as long as I shall be.',
    ),
    // Jn 16:8, "Cum vénerit Paráclitus Spíritus veritátis".
    (
      'And when he is come, he will convince the world of sin, and of justice, and of judgment, alleluia',
      'When the Paraclete, the Spirit of truth, is come, he will convince the world of sin, and of justice, and of judgment, alleluia',
    ),
    (
      'Knowing that Christ rising again from the dead',
      'Christ rising again from the dead',
    ),
    // Ps 95:2, "Cantáte Dómino, allelúja".
    (
      'Sing ye to the Lord and bless his name: shew forth',
      'Sing ye to the Lord, alleluia: sing ye to the Lord and bless his name: shew forth',
    ),
    (
      'Dearly beloved: But be ye doers of the word',
      'Dearly beloved: Be ye doers of the word',
    ),
    (
      'they were all filled with the Holy spirit',
      'they were all filled with the Holy Spirit',
    ),
    (
      'over one sinner who repents, more then over',
      'over one sinner who repents, more than over',
    ),
    (
      'When I call upon the Lord, He heard my voice',
      'When I called upon the Lord, He heard my voice',
    ),
    // Ps 27:7, "et reflóruit caro mea".
    (
      'In God my heart trusts, and I find help; then my heart exults',
      'In God my heart trusts, and I find help; then my flesh flourishes again',
    ),
    (
      'At that time, Jesus was going to Jerusalem, He was passing',
      'At that time, as Jesus was going to Jerusalem, He was passing',
    ),
    ('No man serve two masters', 'No man can serve two masters'),
    // The major feasts, read beside their Latin (2026-11).
    (
      'have seen the salvation by our God',
      'have seen the salvation of our God',
    ),
    ('Alleluja', 'Alleluia'),
    // Purification, Postcommunion: "intercedénte beáta María semper Vírgine".
    (
      'may be made a saving remedy for us in this life',
      'may, through the intercession of blessed Mary ever Virgin, be made a saving remedy for us in this life',
    ),
    // St Joseph, Gradual: "corónam de lápide pretióso"; "justítia ejus".
    (
      'You placed on his head a crown of pure gold',
      'You placed on his head a crown of precious stones',
    ),
    ('his generosity shall endure forever', 'his justice shall endure forever'),
    // Annunciation, Communion: the Latin has no Paschal alleluia here.
    (
      'and shall name Him Emmanuel. (P.T. Alleluia.)',
      'and shall name Him Emmanuel.',
    ),
    (
      'shout unto God with the voice of joy,',
      'shout unto God with the voice of joy.',
    ),
    // Ascension, Gospel: "In illo témpore: Recumbéntibus úndecim discípulis, appáruit illis Jesus".
    (
      'At length he appeared to the eleven as they were at table',
      'At that time, Jesus appeared to the eleven as they were at table',
    ),
    // St John Baptist, Collect: "in beáti Joánnis nativitáte".
    (
      'worthy of our celebration because of blessed John',
      'worthy of our celebration by the birth of blessed John',
    ),
    // SS Peter and Paul, Communion: Matthew 16:18 only to "Ecclésiam meam".
    (
      'Thou art Peter; and upon this rock I will build My Church, and the gates of hell shall not prevail against it.',
      'Thou art Peter; and upon this rock I will build My Church.',
    ),
    // Assumption, Postcommunion (1950): "ad resurrectiónis glóriam perducámur".
    (
      'we may be delivered from all the evils that threaten us.',
      'we may be brought to the glory of the resurrection.',
    ),
    // Christ the King, Gospel: "ne tráderer Judǽis".
    (
      'that I might not be delivered to the Hebrews',
      'that I might not be delivered to the Jews',
    ),
    (
      'our Lord Jesus Christ, your Son, Whom we offer in this sacrifice',
      'our Lord Jesus Christ, Your Son, Whom we offer in this sacrifice',
    ),
    ('Blessed are the poor is spirit', 'Blessed are the poor in spirit'),
    ('And when the angel come to her', 'And when the angel had come to her'),
    // Christmas, Gradual: "in die virtútis tuæ".
    (
      'Yours is princely power in the day of Your birth',
      'Yours is princely power in the day of Your strength',
    ),
    (
      'call Him Lord, saying, The Lord said to my Lord',
      'call Him Lord, saying, ‘The Lord said to my Lord',
    ),
    (
      'crossed over and came to his own town',
      'crossed over and came to His own town',
    ),
    (
      'and we have not obeyed your commandments',
      'and we have not obeyed Your commandments',
    ),
    (
      'came up behind him and touched the tassel',
      'came up behind Him and touched the tassel',
    ),
    (
      'We offer You O Lord, the sacrifice of praise',
      'We offer You, O Lord, the sacrifice of praise',
    ),
    ('allelúja', 'alleluia'),
    ('Allelúja', 'Alleluia'),
  ],
  'Deutsch': [
    // John 2:10, found by LanguageTool (2026-11).
    ('durch aber hast den guten Wein', 'du aber hast den guten Wein'),
    ('schrieb Moses ei Lied', 'schrieb Moses ein Lied'),
    ('in Schutz erhälst', 'in Schutz erhältst'),
    ('dem Zelebranten eine Palmzweig', 'dem Zelebranten einen Palmzweig'),
    ('Ehre, Lob und Ruh sei', 'Ehre, Lob und Ruhm sei'),
    ('zu reinigen, daßß ich', 'zu reinigen, daß ich'),
  ],
  'Portugues': [
    // Citations other than the Latin's (app/tool/check_translations.dart).
    ('!Sl. 1:38; 1:18; 1:5-6', '!Sl 138:18; 138:5-6'),
    ('!Sl 48:15; 48:16', '!Sl 44:15; 44:16'),
    ('!Mt 18:18', '!Mt 16:18'),
    ('!Sl 11:5-6', '!Sl 111:5-6'),
    ('!Sl 110:1-2', '!Sl 116:1-2'),
    ('!Sl 61:1', '!Sl 16:1'),
    ('!Sl 65:1-2; 85:16', '!Sl 65:1-2; 65:16'),
    ('!Lev 21:41, 43.', '!Lev 23:41, 43.'),
    ('!Sl 71:8; 78:11', '!Sl 71:8; 71:11'),
    // Titles other than the Latin's (check_translations.dart: titles): St
    // Martin was no martyr; St Josaphat, "Martyr et Póntifex".
    ('Santo Bispo Martinho, vosso Mártir,', 'Santo Bispo Martinho,'),
    ('o B. Josafá, vosso Mártir,', 'o B. Josafá, vosso Mártir e Pontífice,'),
  ],
  'Espanol': [
    // Words run together (a space lost after a stop, two words
    // joined), found by scanning every text (2026-11).
    ('soy yo.Le', 'soy yo. Le'),
    // Citations other than the Latin's (app/tool/check_translations.dart).
    ('!Ps 61:1', '!Ps 16:1'),
    ('!Ps 33:12; 32:6', '!Ps 33:12; 33:6'),
    ('!Lev 21:41, 43', '!Lev 23:41, 43'),
    ('!Eccli 24:5; 14:7; 14:9-11; 24:30-31', '!Eccli 24:5, 7, 9-11, 30-31'),
    ('!Judith 13:22-25; 13:15; 13:10', '!Judith 13:22-25; 15:10'),
    ('!1 Cor 23-29.', '!1 Cor 11:23-29.'),
    ('!Salm. 173:1-2', '!Salm. 137:1-2'),
    // St Peter Celestine (app/tool/check_translations.dart: names).
    (
      'al bienaventurado Pedro a la eminente',
      'al bienaventurado Pedro Celestino a la eminente',
    ),
    // Pentecost III's Gradual (both files: the Sunday takes it by reference).
    (
      'Yo clamo a Dios; él es ­mi voz y me libra de los que marchan contra mí.',
      'Cuando clamé al Señor, oyó mi voz y me libró de los que se acercaban contra mí.',
    ),
    ('!Ps. 7:12. ~\n', '!Ps 7:12\n'),
    ('pueblo, decian:', 'pueblo, decían:'),
    // Found by LanguageTool's grammar check (2026-11).
    ('todo linaje de saludable efectos', 'todo linaje de saludables efectos'),
    ('abandonando la vanas sombras', 'abandonando las vanas sombras'),
    (
      'subiendo a los más alto de los cielos',
      'subiendo a lo más alto de los cielos',
    ),
    (
      'mi amparo y mi libertados: mi Dios es mi sostén, y en el espero',
      'mi amparo y mi libertador: mi Dios es mi sostén, y en él espero',
    ),
    ('nuestro Creados', 'nuestro Creador'),
    ('Sus raza permanece', 'Su raza permanece'),
    ('este misterios eucarístico', 'este misterio eucarístico'),
    ('las dote tribus', 'las doce tribus'),
    ('el autor de nuestro dones', 'el autor de nuestros dones'),
    ('todos nuestros pecado y', 'todos nuestros pecados y'),
    ('guardar tus mandamiento;', 'guardar tus mandamientos;'),
    ('que seamos contado entre', 'que seamos contados entre'),
    ('los mismo elementos', 'los mismos elementos'),
    ('con los más encumbrado', 'con lo más encumbrado'),
    ('A Tí, Señor', 'A Ti, Señor'),
    ('mis súplicas, por que me veo', 'mis súplicas, porque me veo'),
    (
      'misericordia, por que hemos quedado',
      'misericordia, porque hemos quedado',
    ),
    ('Sino dominaren sobre mí', 'Si no dominaren sobre mí'),
    // Genuflections: one in brackets, two missing where the Latin has them
    // (John 9:38, Philippians 2:10).
    ('[Genuflexión]', '(Genuflexión)'),
    (
      'Creo, Señor. Y postrándose',
      'Creo, Señor. (Aquí todos se arrodillan) Y postrándose',
    ),
    (
      'un nombre sobre todo nombre, para que',
      'un nombre sobre todo nombre, (aquí todos se arrodillan) para que',
    ),
    // A verse broken across lines, an English word after a Communion.
    ('avergonzarme;\npondré mis delicias', 'avergonzarme; pondré mis delicias'),
    ('eternamente inmutable.\nforever.', 'eternamente inmutable.'),
    // Paschal alleluias some Commons write in French.
    ('(Alléluia, alléluia.)', '(Aleluya, aleluya.)'),
    ('piedras viva s y escogidas', 'piedras vivas y escogidas'),
    // Christmas, Dawn and Day (2026-11).
    ('Regocíjate hija de Sión', 'Regocíjate, hija de Sión'),
    (
      'El señor reinó, vistióse de hermosura',
      'El Señor reinó, vistióse de hermosura',
    ),
    (
      'por la fe brilla en nuestra mente;',
      'por la fe brilla en nuestra mente.',
    ),
    (
      'Pero tú eres siempre el mismo tus años',
      'Pero tú eres siempre el mismo, y tus años',
    ),
    ('el Salvador del, mundo', 'el Salvador del mundo'),
    ('conoceréis qne', 'conoceréis que'),
    ('en todo tiempo ylugar', 'en todo tiempo y lugar'),
    ('asamb1ea', 'asamblea'),
    ('nuéstras almas', 'nuestras almas'),
    // Ps 30:2, "non confúndar": the subjunctive.
    ('no quedé yo para siempre', 'no quede yo para siempre'),
    // "veram nobis tríbuis ... sanitátem".
    ('Humildemente re rogamos', 'Humildemente te rogamos'),
    ('concedas verdades salud', 'concedas verdadera salud'),
    ('con él; 4convocó', 'con él; convocó'), // a verse number
    ('la carta del apostól', 'la carta del apóstol'),
    ('porque asi te agradó', 'porque así te agradó'),
    ('los regalos de la coite', 'los regalos de la corte'),
    ('concuspiscencia de la carne', 'concupiscencia de la carne'),
    ('nueva congragación', 'nueva congregación'),
    ('vicios y conscupicencias', 'vicios y concupiscencias'),
    ('terrenales conscupiscencias', 'terrenales concupiscencias'),
    ('mientras conto tus glorias', 'mientras canto tus glorias'),
    // Mk 10:17, "procúrrens quidam ... rogábat eum".
    (
      'cordé uno hacia él, y arrodillándose, le pregunté',
      'corrió uno hacia él, y arrodillándose, le preguntó',
    ),
    ('lo que os convier a vosotros', 'lo que os conviene a vosotros'),
    ('cuatroscientos', 'cuatrocientos'),
    ('Él te dirå', 'Él te dirá'),
    ('sus discpulos', 'sus discípulos'),
    ('sus díscipulos', 'sus discípulos'),
    ('ejen1plo', 'ejemplo'),
    ('tan1bién', 'también'),
    ('yo te he engredado hoy', 'yo te he engendrado hoy'),
    ('entiendop', 'entiendo'),
    ('esparcióndose todas sus entravas', 'esparciéndose todas sus entrañas'),
    ('No nos faite', 'No nos falte'),
    ('nueva famllia', 'nueva familia'),
    ('nos fatigan1os', 'nos fatigamos'),
    ('como el deshecho de todos', 'como el desecho de todos'),
    ('todos los alios nos alegras', 'todos los años nos alegras'),
    ('Lectura del líbro', 'Lectura del libro'),
    ('devotamente tus misterior', 'devotamente tus misterios'),
    ('hermanos n1ártires', 'hermanos mártires'),
    ('os persgan', 'os persigan'),
    ('porqu yo hago', 'porque yo hago'),
    ('a fin de que provechen', 'a fin de que aprovechen'),
    ('no he sentido quemandura', 'no he sentido quemadura'),
    ('a quinees haces', 'a quienes haces'),
    ('la remisiión', 'la remisión'),
    ('campana que retañe', 'campana que retiñe'), // tínniens
    ('sacr1flclo', 'sacrificio'),
    ('la salvaciión', 'la salvación'),
    ('curar en sádado', 'curar en sábado'),
    ('daros no sédo el Evangelio', 'daros no sólo el Evangelio'),
    ('de la Ley, sín que', 'de la Ley, sin que'),
    ('a abrogar, síno a completar', 'a abrogar, sino a completar'),
    ('ni tendrén hijos', 'ni tendrán hijos'),
    ('preciosas; tepidió vida', 'preciosas; te pidió vida'),
    ('terremotods', 'terremotos'),
    ('lo que no se tien.', 'lo que no se tiene.'),
    ('Una coca te falta', 'Una cosa te falta'),
    // "N." is a Saint's name to the app: "Nuestro Señor" written out.
    ('N. S. Jesucristo', 'Nuestro Señor Jesucristo'),
    ('Colosenses. !Col 3:1-4. Hermanos', 'Colosenses.\n!Col 3:1-4\nHermanos'),
    ('campo ha lido llamado', 'campo ha sido llamado'), // Acts 1:19
    ('Evangeliio', 'Evangelio'),
    ('San Lucase', 'San Lucas'),
    ('Ayudamos, oh Dios', 'Ayúdanos, oh Dios'), // Adjuva nos
    ('Ayudanos, oh Dios', 'Ayúdanos, oh Dios'),
    ('viene en la terrera', 'viene en la tercera'),
    ('Los cielos publicaran', 'Los cielos publican'),
    (
      'cerca de aquel lugar, у viéndole',
      'cerca de aquel lugar, y viéndole',
    ), // Cyrillic "у"
    ('que es e1 Salvador', 'que es el Salvador'),
    ('vende todo lo que tiens', 'vende todo lo que tienes'),
    ('con todo no tuvire caridad', 'con todo no tuviere caridad'),
    ('Salvador uestro', 'Salvador nuestro'),
    ('tres vecer en la puerta', 'tres veces en la puerta'),
    ('y encones tengas', 'y entonces tengas'),
    ('con vergüeza tuya', 'con vergüenza tuya'),
    ('de tu ·redención', 'de tu redención'),
    ('de los роbres', 'de los pobres'), // Cyrillic "ро"
    ('reciba él aumento de gloria', 'reciba el aumento de gloria'),
    ('camina, se feliz, reina', 'camina, sé feliz, reina'),
    ('Bien manifestas son', 'Bien manifiestas son'),
    ('Se presento, pues', 'Se presentó, pues'),
    (
      'se aplaco el Señor y dejo de ejecutar',
      'se aplacó el Señor y dejó de ejecutar',
    ),
    // Found reading the Sunday Masses beside their Latin (2026-11).
    ('te regamos, Señor', 'te rogamos, Señor'),
    ('ni se burlen de mi mis enemigos', 'ni se burlen de mí mis enemigos'),
    // Rom 13:9, "Non falsum testimónium dices": the Missal's Latin has it.
    (
      'no matarás, no robarás, no codiciarás',
      'no matarás, no robarás, no darás falso testimonio, no codiciarás',
    ),
    // Lk 21:25-33: Christ's words were closed but never opened.
    (
      'dijo Jesús a sus discípulos: Habrá signos',
      'dijo Jesús a sus discípulos: «Habrá signos',
    ),
    ('pero mis palabras no pasarán.', 'pero mis palabras no pasarán».'),
    // Mt 11:7-10, the same.
    (
      'a hablar a la gente sobre Juan: ¿Qué',
      'a hablar a la gente sobre Juan: «¿Qué',
    ),
    ('preparará tu camino ante ti”.', 'preparará tu camino ante ti”».'),
    (
      'os sea ofrecido el sacrificio de nuestra religión',
      'te sea ofrecido el sacrificio de nuestra religión',
    ),
    ('vistió se el Señor de fortaleza', 'se vistió el Señor de fortaleza'),
    (
      'Tu trono, ¡oh Dios!, está preparada',
      'Tu trono, ¡oh Dios!, está preparado',
    ),
    // Phil 2:10-11, "flectátur ... confiteátur".
    (
      'Al nombre de Jesús se doblan todas las criaturas del cielo, tierra e infierno; y toda lengua confiesa',
      'Al nombre de Jesús doble la rodilla toda criatura del cielo, de la tierra y del infierno; y toda lengua confiese',
    ),
    ('que sustenta a todas la criaturas', 'que sustenta a todas las criaturas'),
    // "sanctæ Famíliæ tuæ", said to Jesus.
    (
      'imiten continuamente los ejemplos de su santa Familia',
      'imiten continuamente los ejemplos de tu santa Familia',
    ),
    // Rom 12:16: the next Sunday's "Nolíte esse prudéntes" twice over.
    (
      'al nivel de la gente humilde. No os tengáis por sabios, sino acomodaos a lo que sea más humilde.',
      'al nivel de la gente humilde.',
    ),
    (
      'Todos se maravillan de las palabras que salían',
      'Todos se maravillaban de las palabras que salían',
    ),
    // Ps 117:16, "exaltávit me".
    (
      'la diestra del Señor me ha salvado» No moriré, sino viviré',
      'la diestra del Señor me ha ensalzado. No moriré, sino que viviré',
    ),
    (
      'dígnate hacernos capaces de asimilarnos sus efectos',
      'dígnate hacernos capaces de asimilar sus efectos',
    ),
    (
      'en mi tribulación invoqué al señor',
      'en mi tribulación invoqué al Señor',
    ),
    // "Munéribus nostris ... precibúsque suscéptis: et ... nos munda".
    (
      'Os suplicamos, Señor por nuestras ofrendas y preces, nos purifiquéis con los celestiales misterios',
      'Te suplicamos, Señor, que, recibidas nuestras ofrendas y preces, nos purifiques con los celestiales misterios',
    ),
    (
      'esta parábola: Pues el reino de los cielos',
      'esta parábola: El reino de los cielos',
    ),
    // "dignánter deservíre".
    (
      'te sirvan alegremente con sus buenas costumbres',
      'te sirvan dignamente con sus buenas costumbres',
    ),
    ('me guiarás y me sustentaré', 'me guiarás y me sustentarás'),
    // 1 Cor 13:11, "Quando autem factus sum vir, evacuávi quæ erant párvuli".
    (
      'discurría como niño. Ahora vemos',
      'discurría como niño. Mas cuando fui ya hombre hecho, dejé las cosas de niño. Ahora vemos',
    ),
    ('Alabad Señor, porque es bueno', 'Alabad al Señor, porque es bueno'),
    (
      'Te rogamos humildemente, Dios, que, nos alimentas con tus sacramentos, nos concedas',
      'Te rogamos humildemente, oh Dios omnipotente, que a quienes alimentas con tus sacramentos nos concedas',
    ),
    // Mt 17:2, "alba sicut nix".
    (
      'sus vestidos se volvieron blancos como la luz',
      'sus vestidos se volvieron blancos como la nieve',
    ),
    ('Tus ojos miran siempre al Señor', 'Mis ojos miran siempre al Señor'),
    ('Antes sí erais tinieblas', 'Antes erais tinieblas'),
    ('Concedednos, ¡oh Dios omnipotente!', 'Concédenos, ¡oh Dios omnipotente!'),
    (
      'Decía Jesús a las turbas de los judíos: ¿Quién',
      'Decía Jesús a las turbas de los judíos: «¿Quién',
    ),
    ('enséñame a hacer voluntad', 'enséñame a hacer tu voluntad'),
    (
      '¡Señor, tú me libras de enemigos enfurecidos',
      'Señor, tú me libras de enemigos enfurecidos',
    ),
    (
      'Te rogamos, oh Dios omnipotente!, mires propicio a tu familia, para que con ti gracia',
      'Te rogamos, ¡oh Dios omnipotente!, mires propicio a tu familia, para que con tu gracia',
    ),
    (
      'a tu santo monte a tu tabernáculo',
      'a tu santo monte y a tus tabernáculos',
    ),
    // Palm Sunday's Tract, "Annuntiábitur Dómino generátio ventúra".
    (
      'A la generación venidera se la contará al Señor',
      'Será anunciada al Señor la generación venidera',
    ),
    ('que estoy a vuestro lado.; pero', 'que estoy a vuestro lado; pero'),
    // Ps 103:30, "et creabúntur, et renovábis".
    (
      'Envía tu Espíritu, y créalos, y repuebla la faz de la tierra',
      'Envía tu Espíritu, y serán creados, y renovarás la faz de la tierra',
    ),
    // Ps 67:30, "tibi ófferent reges múnera".
    (
      'A tu templo, de Jerusalén traerán su tributo',
      'Por tu templo, que está en Jerusalén, los reyes te ofrecerán dones',
    ),
    // "ut cum frequentatióne mystérii, crescat nostræ salútis efféctus".
    (
      'Recibidos vuestros dones, os rogamos, Señor, que frecuentando estos haga más segura nuestra salvación',
      'Recibidos vuestros sagrados dones, os rogamos, Señor, que con la frecuencia de este misterio crezca el efecto de nuestra salvación',
    ),
    (
      'Hermanos: Sed humildes bajo la poderosa mano',
      'Carísimos: Sed humildes bajo la poderosa mano',
    ),
    (
      'mis enemigos lo que tropiezan y caen',
      'mis enemigos los que tropiezan y caen',
    ),
    ('no temerá corazón.', 'no temerá mi corazón.'),
    // Rom 8:18, "Fratres".
    (
      'Carísimos: Considero que los sufrimientos',
      'Hermanos: Considero que los sufrimientos',
    ),
    ('Muéstrare, Señor, propicio', 'Muéstrate, Señor, propicio'),
    ('cantaré y, entonaré un salmo', 'cantaré y entonaré un salmo'),
    ('Líbrame, Dios mío, de enemigos;', 'Líbrame, Dios mío, de mis enemigos;'),
    (
      'Señor, Señor nuestro, ¡Cuán admirable',
      'Señor, Señor nuestro, ¡cuán admirable',
    ),
    // Mk 7:34, "Ephphetha, quod est, Adaperíre".
    ('que quiere decir "abríos"', 'que quiere decir "ábrete"'),
    // Glosses the Latin does not have.
    (
      'se apareció a Cefas; Pedro, y después a los once; Apóstoles.',
      'se apareció a Cefas, y después a los once.',
    ),
    ('en una misma casa; en la Iglesia.', 'en una misma casa.'),
    ('se saciará la tierra; nuestra alma.', 'se saciará la tierra.'),
    ('por medio de un mediador; Moisés.', 'por medio de un mediador.'),
    // "ut dimíttas quæ consciéntia métuit, et adícias quod orátio non præsúmit".
    (
      'y perdona aquello por que nuestra conciencia teme, y nos des aún aquello',
      'para que perdones lo que teme nuestra conciencia, y nos concedas aun aquello',
    ),
    ('que al recibir de tu Sacramento', 'que al recibir tu Sacramento'),
    // Lk 10:24-28.
    (
      'quisieron ver lo que vosotros veis, y no lo oyeron.',
      'quisieron ver lo que vosotros veis, y no lo vieron; y oír lo que oís, y no lo oyeron.',
    ),
    (
      'a ti mismo». Bien has respondido',
      'a ti mismo». Díjole Jesús: Bien has respondido',
    ),
    ('de Jerusalén a Jericío', 'de Jerusalén a Jericó'),
    ('Id, y mostráos a los sacerdotes', 'Id, y mostraos a los sacerdotes'),
    (
      'Más el mediador no es para uno solo',
      'Mas el mediador no es para uno solo',
    ),
    (
      'Cuán amables son tus moradas, Señor de los poderíos!',
      '¡Cuán amables son tus moradas, Señor de los poderíos!',
    ),
    ('Asistirá el Angel del Señor', 'Asistirá el Ángel del Señor'),
    ('e iban con El sus discípulos', 'e iban con Él sus discípulos'),
    ('hijo unico de su madre', 'hijo único de su madre'),
    // Gal 5:26-6:4, "ínvicem provocántes"; "ne et tu tentéris"; "in semetípso
    // tantum glóriam habébit, et non in áltero".
    (
      'No seamos ávidos de vanagloria, mutuamente, envidiándonos',
      'No seamos ávidos de vanagloria, provocándonos mutuamente, envidiándonos',
    ),
    (
      'no siendo que caigáis en la tentación',
      'no sea que caigáis en la tentación',
    ),
    (
      'y así tendrá gloria no sólo en sí mismo, y no en otro',
      'y así tendrá gloria solo en sí mismo, y no en otro',
    ),
    // "diabólica vitáre contágia: et te solum Deum pura mente sectári".
    (
      'concedas a tu pueblo, que evitando las asechanzas del diablo, y que a ti único te siga, con corazón puro',
      'concedas a tu pueblo que evite los contagios del diablo, y que a ti solo te siga con corazón puro',
    ),
    // "Sanctificatiónibus tuis".
    (
      'haz que con tus santos se curen nuestros vicios',
      'haz que con tus santos misterios se curen nuestros vicios',
    ),
    ('Dícenle: «de David»', 'Dícenle: «De David»'),
    // Mt 9:1-2, "videns Jesus fidem illórum".
    ('fue a su ciudad. y le presentaron', 'fue a su ciudad. Y le presentaron'),
    (
      'Jesús, al ver la fe que tenía, dijo al paralítico',
      'Jesús, al ver la fe que tenían, dijo al paralítico',
    ),
    (
      'Pueblo mío, guarda mi ley; inclinad vuestra oído',
      'Pueblo mío, atended a mi ley; inclinad vuestro oído',
    ),
    // Jn 4:46: the Missal reads from "Erat quidam régulus".
    (
      'Fue Jesús otra vez a Caná de Galilea, donde había convertido el agua en vino. Había un funcionario',
      'Había un funcionario',
    ),
    (
      'Había en el País de Hus, en Idumea, un hombre',
      'Había en la tierra de Hus un hombre',
    ),
    // Ps 16:6, "Ego clamávi, quóniam exaudísti me, Deus".
    (
      'A ti invoco, Dios míos tú me escucharás.',
      'Yo clamé, porque tú me escuchaste, oh Dios.',
    ),
    (
      'confiad en él; es vuestro amparo, vuestra defensa.',
      'confiad en él; es vuestro amparo, vuestra defensa. Aleluya.',
    ),
    (
      '¿quién resistirá? Más en ti reside',
      '¿quién resistirá? Mas en ti reside',
    ),
    (
      'nos libre sin cesar; de nuestros propios pecados',
      'nos libre sin cesar de nuestros propios pecados',
    ),
    (
      'para que puedan con ellas agradar al rey',
      'para que mis palabras agraden al rey',
    ),
    (
      'se postró ante y le dijo; Mi hija',
      'se postró ante él y le dijo: Mi hija',
    ),
    (
      'el alboroto de la gente, dijo; ¡Fuera!',
      'el alboroto de la gente, dijo: ¡Fuera!',
    ),
    (
      'Perdona, Señor, los pecados de vuestro pueblo',
      'Perdona, Señor, los pecados de tu pueblo',
    ),
    // "quidquid in nostra mente vitiósum est, ipsórum medicatiónis dono curétur".
    (
      'que con lo que acabamos de tomar por estos Sacramentos, quede curado en su medicinal virtud todo mal',
      'que por estos Sacramentos que hemos recibido, cuanto hay de vicioso en nuestra alma quede curado por el don de su virtud medicinal',
    ),
    (
      'para que, libre de deseos terrenos, amemos lo celestial',
      'para que, libres de deseos terrenos, amemos lo celestial',
    ),
    // The major feasts, read beside their Latin (2026-11).
    ('Alleluia', 'Aleluya'),
    (
      'Le adorarán todos los reyes de tierra, todos los pueblos servirán.',
      'Le adorarán todos los reyes de la tierra, todos los pueblos le servirán.',
    ),
    ('porque El salvará a su pueblo', 'porque Él salvará a su pueblo'),
    (
      'Asístenos, por favor oh Dios misericordioso',
      'Asístenos, te rogamos, oh Dios misericordioso',
    ),
    ('en mi mora y yo en él', 'en mí mora y yo en él'),
    ('ha bajado del celo, No sucederá', 'ha bajado del cielo. No sucederá'),
    ('Examínese, pues, a si mismo', 'Examínese, pues, a sí mismo'),
    ('más con suerte desigual', 'mas con suerte desigual'),
    ('Os rogamos, Señor. Que miréis', 'Os rogamos, Señor, que miréis'),
    (
      'Jesucristo nuestro Señor, tu hijo.',
      'Jesucristo nuestro Señor, tu Hijo.',
    ),
    (
      'Tú sabes cuándo me siento y cuando me levanto',
      'Tú sabes cuándo me siento y cuándo me levanto',
    ),
    ('Los constituirás principes', 'Los constituirás príncipes'),
    (
      'Genealogía de Jesucristo, hijo de David, hijo de Abrahán, Abrahán engendró',
      'Genealogía de Jesucristo, hijo de David, hijo de Abrahán. Abrahán engendró',
    ),
    ('Salmón engendró de Raaab a Booz', 'Salmón engendró de Rahab a Booz'),
    ('Feliz y digan de toda alabanza', 'Feliz y digna de toda alabanza'),
    // "Beáta es, Virgo María … genuísti qui te fecit".
    (
      'Santa eres tú, Virgen María, que llevaste en tu seno al Creador: engendraste a la que te creó',
      'Bienaventurada eres tú, Virgen María, que llevaste en tu seno al Creador: engendraste al que te creó',
    ),
    ('de aumento de paz a aquellos', 'dé aumento de paz a aquellos'),
    (
      'Habiendo recibido, los sacramentos en la celebración',
      'Habiendo recibido los sacramentos en la celebración',
    ),
    ('Bienaventurados los manos, porque', 'Bienaventurados los mansos, porque'),
    (
      'porque grandes cosas ha hecho en ti el poderoso',
      'porque grandes cosas ha hecho en ti el Poderoso',
    ),
    (
      '«Alégrate, llena de gracia, el Señor está contigo». «¡Bendita tú entre las mujeres!».',
      '«Alégrate, llena de gracia, el Señor está contigo; bendita tú entre las mujeres».',
    ),
    ('alcanza el favor del Señor.»', 'alcanza el favor del Señor.'),
    (
      'has preparado digna morada a tu hijo',
      'has preparado digna morada a tu Hijo',
    ),
    (
      'por la muerte prevista de este tu hijo',
      'por la muerte prevista de este tu Hijo',
    ),
    (
      '¿Por qué se embravecen las pueblos',
      '¿Por qué se embravecen los pueblos',
    ),
    // The Gospel's title without its cross.
    ('Continuación del Santo Evangelio', 'Continuación + del Santo Evangelio'),
    ('Continuación del santo Evangelio', 'Continuación + del santo Evangelio'),
  ],
  'Francais': [
    // Words run together (a space lost after a stop, two words
    // joined), found by scanning every text (2026-11).
    ('maison.Que', 'maison. Que'),
    ('joyeux.Quant', 'joyeux. Quant'),
    ('xNous vous en supplions', 'Nous vous en supplions'),
    ('appris que .Jésus', 'appris que Jésus'),
    ('éprouvât.Et', 'éprouvât. Et'),
    ('tous.Alors', 'tous. Alors'),
    // Citations other than the Latin's (app/tool/check_translations.dart).
    ('!Ps 4:43.', '!Ps 104:43.'),
    ('!Ps 4:1', '!Ps 104:1'),
    ('!Ps 65:1-2; 85:16', '!Ps 65:1-2; 65:16'),
    ('!Ps 118:47; 18:48', '!Ps 118:47; 118:48'),
    ('!Ps 11:29; 119:28', '!Matt 11:29; 11:28'),
    ('!Ps 26:7; 62:9', '!Ps 26:7; 26:9'),
    ('!Ps 16:8; 68:2', '!Ps 16:8; 16:2'),
    ('!Ps 88:10; 88:9', '!Ps 83:10; 83:9'),
    ('!Luc 6:19-31', '!Luc 16:19-31'),
    ('!Ps 39:2\nJ’ai espéré', '!Ps 30:2\nJ’ai espéré'),
    ('!Ps 85:3\nDes choses glorieuses', '!Ps 86:3\nDes choses glorieuses'),
    // DO's Latin misprints, copied (see 'Latin').
    ('!Ps 7:26-27', '!Ps 117:26-27'),
    ('!Dan 3:31; 31:29; 31:35', '!Dan 3:31; 3:29; 3:35'),
    ('!Joann 15-16', '!Joann 15:16'),
    ('!Matt 25:20; 20:21', '!Matt 25:20-21'),
    ('!Ps 71:8; 78:11', '!Ps 71:8; 71:11'),
    ('!Ps 38:12, 6', '!Ps 33:12, 6'),
    ('!Matt 6: 24.', '!Matt 16:24.'),
    ('!Matt 18:18', '!Matt 16:18'),
    ('!Ps 110:1-2', '!Ps 116:1-2'),
    ('!Ps 128:7', '!Ps 123:7'),
    ('dont ele bienheureux', 'dont le bienheureux'),
    ('pour lequels il', 'pour lesquels il'),
    // Found by LanguageTool's grammar check (2026-11).
    ('de toutes me angoisses', 'de toutes mes angoisses'),
    ("Quand j'aura fait", "Quand j'aurai fait"),
    (
      'les dons que vous nous avions présentés',
      'les dons que nous vous avions présentés',
    ),
    ('Je vous l’a déjà dit', 'Je vous l’ai déjà dit'),
    (
      'à cause de ton salut : chanterai le Seigneur',
      'à cause de ton salut : je chanterai le Seigneur',
    ),
    ('ses péchés qu’il commis', 'ses péchés qu’il a commis'),
    ('En vérité, je vous le dit', 'En vérité, je vous le dis'),
    ('je vous ferez devenir', 'je vous ferai devenir'),
    ('ainsi encore il les reçoivent', 'ainsi encore il les reçoive'),
    ('Moi, le marcherai devant toi', 'Moi, je marcherai devant toi'),
    ('tu nous, as dit gué nous croyons', 'tu nous as dit que nous croyons'),
    (
      'rendront gloire votre nom ; les hommes droit habiteront',
      'rendront gloire à votre nom ; les hommes droits habiteront',
    ),
    ('l’âme purifiées', 'l’âme purifiée'),
    ('remède spirituels', 'remède spirituel'),
    ('de toute les attaques', 'de toutes les attaques'),
    ('pour tout ceux qui vous invoquent', 'pour tous ceux qui vous invoquent'),
    ('le Seigneur a jure de', 'le Seigneur a juré de'),
    ('Car il y a en a beaucoup', 'Car il y en a beaucoup'),
    (
      'et du matin ce fit le quatrième jour',
      'et du matin se fit le quatrième jour',
    ),
    (
      'de protégez en nous vos dons, en égard aux',
      'de protéger en nous vos dons, eu égard aux',
    ),
    ('La Seigneur apparaîtra', 'Le Seigneur apparaîtra'),
    ('est-ce pour ces service que', 'est-ce pour ce service que'),
    ('le Saint des saint reçoive', 'le Saint des saints reçoive'),
    ('les cendres du prêtres', 'les cendres du prêtre'),
    (
      'a aussi nourrit la bienheureux Vierge',
      'a aussi nourri la bienheureuse Vierge',
    ),
    // The Exsultet: "in qua terrénis cæléstia… jungúntur".
    ('le ciel est lié à la lierre', 'le ciel est lié à la terre'),
    ('et les enseignement du', 'et les enseignements du'),
    ('par les message de Gabriel', 'par le message de Gabriel'),
    ('par les mérite de celle', 'par les mérites de celle'),
    ('que les âme de vos serviteurs', 'que les âmes de vos serviteurs'),
    ("doit à leur mérites", "doit à leurs mérites"),
    ('aidés de leur prières', 'aidés de leurs prières'),
    ('sa louage est dans', 'sa louange est dans'),
    ('de vos saint Martyrs', 'de vos saints Martyrs'),
    ('inclinez votre oreilles', 'inclinez vos oreilles'),
    ('de votre saintes', 'de vos saintes'),
    ('Martyres perpétue et Félicité', 'Martyres Perpétue et Félicité'),
    ('celle du bienheureuse Josaphat', 'celle du bienheureux Josaphat'),
    ('dans les cieux et sur le terre', 'dans les cieux et sur la terre'),
    ('Il était méprise et abandonné', 'Il était méprisé et abandonné'),
    (
      'les offrandes qui vous sont offerts',
      'les offrandes qui vous sont offertes',
    ),
    (
      'que nous soyons uni dans votre charité',
      'que nous soyons unis dans votre charité',
    ),
    ('m’adressa là parole', 'm’adressa la parole'),
    ('l’eau de là régénération', 'l’eau de la régénération'),
    (
      'que le Seigneur vous a préparé à jamais',
      'que le Seigneur vous a préparée à jamais',
    ),
    ('ceux qu’elle a racheté', 'ceux qu’elle a rachetés'),
    ('ceux que vous avez rendu heureux', 'ceux que vous avez rendus heureux'),
    // The Lenten Tract's genuflection, missing on Ash Wednesday.
    (
      'car nous sommes réduits à la dernière misère.\nV. Aidez-nous',
      'car nous sommes réduits à la dernière misère. (Ici on fléchit le genou)\nV. Aidez-nous',
    ),
    // Christmas, Dawn and Day (2026-11).
    ('Dieu tout puissant', 'Dieu tout-puissant'),
    (
      'la lumière des hommes, Et la lumière',
      'la lumière des hommes. Et la lumière',
    ),
    ('qui l’ont reçu, Il leur a donné', 'qui l’ont reçu, il leur a donné'),
    ('Et encore « Je serai pour lui', 'Et encore : « Je serai pour lui'),
    // "Unigéniti tui".
    (
      'que votre Fils éternel, par sa nouvelle naissance',
      'que votre Fils unique, par sa nouvelle naissance',
    ),
    ('quant aufroment', 'quant au froment'),
    ('certainernent', 'certainement'),
    ('sur lapierre', 'sur la pierre'),
    ('j’ai espèré', 'j’ai espéré'),
    ('vous a tait sortir', 'vous a fait sortir'),
    ('pria devantle Seigneur', 'pria devant le Seigneur'),
    ('annoncez parmis les peuples', 'annoncez parmi les peuples'),
    // "poténti virtúte": "infinie", not "infime" (the lowest).
    ('par leur vertu infime', 'par leur vertu infinie'),
    ('fasse abander les actions', 'fasse abonder les actions'),
    ('Alléluia, allléluia.', 'Alléluia, alléluia.'),
    ('Alléluja, alléluja.', 'Alléluia, alléluia.'),
    ('et arpès l', 'et après l'),
    ('aujoud', 'aujourd'),
    ('avord le clergé', 'abord le clergé'),
    ('offre à benir', 'offre à bénir'),
    ('les bieheureux', 'les bienheureux'),
    ('Fils bient-aimé', 'Fils bien-aimé'),
    ('la bineheureuse', 'la bienheureuse'),
    ('au binheureux', 'au bienheureux'),
    ('nous celébrons', 'nous célébrons'),
    ('sans cese', 'sans cesse'),
    ('Les Apôtres chosirent', 'Les Apôtres choisirent'),
    ('les coprs', 'les corps'),
    ('conduite qui cvous soit', 'conduite qui vous soit'),
    ('dons céléestes', 'dons célestes'),
    ('Abraham lui dépondit', 'Abraham lui répondit'),
    ('soit embaûmée', 'soit embaumée'),
    ('sable qui estsur le rivage', 'sable qui est sur le rivage'),
    ('Les extrêmités', 'Les extrémités'),
    ('nuées fasssent', 'nuées fassent'),
    ('a fidélement', 'a fidèlement'),
    ('rendent gloireau Fils', 'rendent gloire au Fils'),
    ('Lui me glorfiera', 'Lui me glorifiera'),
    ('esprit de grace que', 'esprit de grâce que'),
    ('graĉe', 'grâce'),
    ('rendant gràces', 'rendant grâces'),
    ('et guideez par', 'et guidez par'),
    ('Puis iau disciple', 'Puis il dit au disciple'), // dicit discípulo
    ('créature puise la ie,', 'créature puise la vie,'),
    ('illmination', 'illumination'),
    ('est immmolé', 'est immolé'),
    ('bureau des impots', 'bureau des impôts'),
    ('suivant inclu,', 'suivant inclus,'),
    ('scribe inité', 'scribe initié'),
    ('les mains innoncentes', 'les mains innocentes'),
    ('mérites qui intercédent', 'mérites qui intercèdent'),
    ('est lui même l', 'est lui-même l'),
    ('Dieu lui- même', 'Dieu lui-même'),
    ('intégrité de sa mere', 'intégrité de sa mère'),
    ('au mileu de', 'au milieu de'),
    ('le momentoù', 'le moment où'),
    ('résumé la mutitude', 'résumé la multitude'),
    ('au myen de', 'au moyen de'),
    ('confessent votre nomm,', 'confessent votre nom,'),
    ('qui opére seul', 'qui opère seul'),
    ('je les aime passionément', 'je les aime passionnément'),
    ('notre popre guérison', 'notre propre guérison'),
    ('et pourquoui', 'et pourquoi'),
    ('ces presents,', 'ces présents,'),
    ('la protecion de', 'la protection de'),
    ('la protetion de', 'la protection de'),
    ('admirablement pénetré', 'admirablement pénétré'),
    ('faites qe,', 'faites que,'),
    ('celui qeue vous', 'celui que vous'),
    ('qui’ils', 'qu’ils'),
    ('q’ils', 'qu’ils'),
    ('avec un ro seau', 'avec un roseau'),
    ('de ce sacremeent', 'de ce sacrement'),
    ('Evangile seon Saint', 'Evangile selon Saint'),
    ('en sorte_ qu', 'en sorte qu'),
    ('leurs supllications', 'leurs supplications'),
    ('nous vous en supplons', 'nous vous en supplions'),
    ('soit toujour guidée', 'soit toujours guidée'),
    ('céleste vertue', 'céleste vertu'),
    ('noms vivronts', 'noms vivront'),
    ('bonne vonlonté', 'bonne volonté'),
    ('ma vopix', 'ma voix'),
    ('votre âmour', 'votre amour'),
    ('car son œur avait', 'car son cœur avait'),
    ('quod facile removed possit', 'quod facile removeri possit'),
    ('aqua sapientæ', 'aqua sapientiæ'),
    ('selon Sant Luc', 'selon saint Luc'),
    ('saint Evangle selon', 'saint Évangile selon'),
    ('Lectures des Actes', 'Lecture des Actes'),
    ('qui craindrais-je', 'qui craindrai-je'),
    ('Jésus-Crist', 'Jésus-Christ'),
    ('qu\'ele fasse germer', 'qu\'elle fasse germer'),
    (
      'elle enfentera un Fils, et on l’appelera',
      'elle enfantera un Fils, et on l’appellera',
    ),
    ('le sang de vos Saits', 'le sang de vos Saints'),
    ('à ceux que nous nourrissez', 'à ceux que vous nourrissez'),
    ('la descendance des juste sera', 'la descendance des justes sera'),
    ('Seigneur Dieu 1ui donnera', 'Seigneur Dieu lui donnera'),
    ('0 Dieu, qui avez associé', 'Ô Dieu, qui avez associé'),
    ('le grand prêtre 2 et lui demanda', 'le grand prêtre et lui demanda'),
    ('Cant 2:10 et l4.', 'Cant 2:10 et 14.'),
    ('Agneau divin.il est', 'Agneau divin, il est'),
    ('que je n’aie pas à rougir.i', 'que je n’aie pas à rougir.'),
    ('à son exemple les .biens', 'à son exemple les biens'),
    ('La mort et et la nature', 'La mort et la nature'),
    ('j’ai défailli )à cause', 'j’ai défailli à cause'),
    (
      'la doctrine de vie.\$Per Dominum.',
      'la doctrine de vie.\n\$Per Dominum.',
    ),
    ('commettent l’iniquité.&Gloria', 'commettent l’iniquité.\n&Gloria'),
    // The Latin rubrics of Holy Thursday and Good Friday, copied in DO's French.
    (
      'Dia;ono præbente linteum ad absergendum',
      'Diacono præbente linteum ad abstergendum',
    ),
    ('illorum pedem avat', 'illorum pedem lavat'),
    ('orationis dominicse', 'orationis dominicæ'),
    ('Praec6ptis', 'Praeceptis'),
    // Found reading the Sunday Masses beside their Latin (2026-11).
    ('En ce temps là', 'En ce temps-là'),
    ('En ce jours là', 'En ces jours-là'),
    // The Gospel's title without its cross.
    ('Lecture du Saint Évangile selon', 'Suite + du saint Évangile selon'),
    ('saint Mathieu', 'saint Matthieu'),
    ('Alleluia, alleluia', 'Alléluia, alléluia'),
    ('Allelúia, allelúia', 'Alléluia, alléluia'),
    (
      'Des profondeurs je crie vers vous, Seigneur ; Seigneur, exaucez ma prière. Des profondeurs je crie vers vous, Seigneur\n',
      'Des profondeurs je crie vers vous, Seigneur ; Seigneur, exaucez ma prière. Des profondeurs je crie vers vous, Seigneur.\n',
    ),
    ('Le royaume de cieux', 'Le royaume des cieux'),
    // Ps 84:7, "Deus, tu convérsus vivificábis nos".
    (
      'Ô Dieu, repentez-vous et donnez-nous la vie',
      'Ô Dieu, tournez-vous vers nous et donnez-nous la vie',
    ),
    ('Qu\'êtes-vous donc aller voir', 'Qu\'êtes-vous donc allés voir'),
    (
      'vous dont le nom est éternel.',
      'vous dont le nom est éternel. Alléluia, alléluia.',
    ),
    ('et tout le peuple, d’Israël', 'et tout le peuple d’Israël'),
    (
      'que vous avez crucifié, que Dieu a ressuscité',
      'que vous avez crucifié et que Dieu a ressuscité',
    ),
    (
      'une chose que j’ai demandé au Seigneur',
      'une chose que j’ai demandée au Seigneur',
    ),
    (
      'que ton père et ta mère se réjouisse,',
      'que ton père et ta mère se réjouissent,',
    ),
    // Jn 2:10, "Servásti bonum vinum".
    (
      'il dit à l’époux : tu as gardé le bon jusqu’à ce moment. Tel fut le premier miracle que fit Jésus devant ses disciples',
      'il dit à l’époux : Tu as gardé le bon vin jusqu’à ce moment. Tel fut le premier miracle que fit Jésus devant ses disciples.',
    ),
    (
      'portez-en au maître du festin ; et ils en portèrent.',
      'portez-en au maître du festin.» Et ils en portèrent.',
    ),
    (
      'mais toi, tu as gardé le bon jusqu’à ce moment',
      'mais toi, tu as gardé le bon vin jusqu’à ce moment',
    ),
    (
      'qui régissez tout à la foi le ciel',
      'qui régissez tout à la fois le ciel',
    ),
    (
      'Jésus dit à ces disciples cette parabole',
      'Jésus dit à ses disciples cette parabole',
    ),
    ('Etant convenu avec les ouvriers', 'Étant convenu avec les ouvriers'),
    ('Etant sorti vers la onzième', 'Étant sorti vers la onzième'),
    // Mt 20:16, "Multi enim sunt vocáti, pauci vero elécti".
    (
      'et les premiers derniers.»',
      'et les premiers derniers. Car il y a beaucoup d’appelés, mais peu d’élus.»',
    ),
    // Ps 17:3, "et refúgium meum".
    (
      'le Seigneur est mon ferme appui, et mon libérateur',
      'le Seigneur est mon ferme appui, mon refuge et mon libérateur',
    ),
    ('du Dieu qui réjouis ma jeunesse', 'du Dieu qui réjouit ma jeunesse'),
    ('sont creux qui ont entendu', 'sont ceux qui ont entendu'),
    (
      'Afin que vous élus fuient devant l’arc : qu’ils soient délivrés.',
      'Afin que vos élus fuient devant l’arc, et qu’ils soient délivrés.',
    ),
    ('biens plus par les coups', 'bien plus par les coups'),
    ('afin quà ceux que vous nourrissez', 'afin qu’à ceux que vous nourrissez'),
    (
      'qui nous a faits et nous pas nous-mêmes',
      'qui nous a faits et non pas nous-mêmes',
    ),
    (
      'tout cela ne me sert de rien La charité',
      'tout cela ne me sert de rien. La charité',
    ),
    (
      'de te garder dans toutes leurs voies',
      'de te garder dans toutes tes voies',
    ),
    (
      'ne soient pas même nommés parmi vous',
      'ne soient pas même nommées parmi vous',
    ),
    ('mais mol, je le connais', 'mais moi, je le connais'),
    (
      'et mous m’élèverez au-dessus de ceux qui se dresse contre moi',
      'et vous m’élèverez au-dessus de ceux qui se dressent contre moi',
    ),
    (
      'commises sous la premiers alliance',
      'commises sous la première alliance',
    ),
    (
      'et du Fils + et du Saint-Esprit. Amen.',
      'et du Fils + et du Saint-Esprit.',
    ),
    // Palm Sunday's Passion, as scanned.
    ('il commença à être centriste', 'il commença à être contristé'),
    ('il dit à Pierre ; «', 'il dit à Pierre : «'),
    ('« f Vous l’avez dit', '« Vous l’avez dit'),
    (
      'disant : a Christ, prophétise-nous',
      'disant : « Christ, prophétise-nous',
    ),
    (
      'lui avait dite : i Avant que le coq chante',
      'lui avait dite : « Avant que le coq chante',
    ),
    ('du prophète Jéré-mie', 'du prophète Jérémie'),
    (
      'Jésus lui répondit ; t « Vous le dites',
      'Jésus lui répondit : « Vous le dites',
    ),
    (
      'sa femme lui envoya dire : a Ne vous',
      'sa femme lui envoya dire : « Ne vous',
    ),
    ('Qu’il soit crucifié I', 'Qu’il soit crucifié !'),
    (
      'que je vous délivre. Barabbas ou Jésus',
      'que je vous délivre, Barabbas ou Jésus',
    ),
    ('Asseyez vous ici', 'Asseyez-vous ici'),
    ('et, y étant entrés, il s’assit', 'et, y étant entré, il s’assit'),
    ('ceux qui s’étaient saisi de Jésus', 'ceux qui s’étaient saisis de Jésus'),
    (
      'Vous êtes venu à moi comme à un voleur',
      'Vous êtes venus à moi comme à un voleur',
    ),
    // Phil 2:11, "quia Dóminus Jesus Christus in glória est Dei Patris".
    (
      'et que toute langue proclame, à la gloire de Dieu le Père, que Jésus-Christ est Dieu.',
      'et que toute langue proclame que le Seigneur Jésus-Christ est dans la gloire de Dieu le Père.',
    ),
    ('il n\'est pont ici', 'il n\'est point ici'),
    ('vous savez quand je m\'asseois', 'vous savez quand je m\'assieds'),
    ('se sont affronté en un duel', 'se sont affrontées en un duel'),
    (
      'dit le Seigneur, je vous précéderai en Galilée.',
      'dit le Seigneur, je vous précéderai en Galilée. Alléluia.',
    ),
    ('Tels des enfants nouveaux-nés', 'Tels des enfants nouveau-nés'),
    ('allelúja', 'alléluia'),
    ('Allelúja', 'Alléluia'),
    (
      'il y aura une seule bergerie et un seul pasteur.',
      'il y aura une seule bergerie et un seul pasteur.»',
    ),
    (
      'Le Seigneur a envoyé la Rédemption à son peuple.',
      'Le Seigneur a envoyé la Rédemption à son peuple. Alléluia.',
    ),
    ('soyez soumis à vas maîtres', 'soyez soumis à vos maîtres'),
    ('Partes, Mèdes, Élamites', 'Parthes, Mèdes, Élamites'),
    ('des contrées de la Lybie', 'des contrées de la Libye'),
    // "nihil est innóxium".
    ('Rien qui ne soit sans tache.', 'Rien qui soit sans tache.'),
    (
      'des lèvres iniques et de la langue trompeuse. Alléluia.',
      'des lèvres iniques et de la langue trompeuse. Alléluia, alléluia.',
    ),
    ('Celui. qui n\'aime pas', 'Celui qui n\'aime pas'),
    (
      'n\'aimons pas avec de parole et de langue',
      'n\'aimons pas de parole et de langue',
    ),
    // Ps 6:5, "éripe ánimam meam".
    ('et sauvez-mon âme', 'et délivrez mon âme'),
    (
      'comme un lion rugissant, rode autour',
      'comme un lion rugissant, rôde autour',
    ),
    ('voua affermira', 'vous affermira'),
    // Ps 26:2, "qui tríbulant me inimíci mei".
    (
      'Ceux qui troublent mon âme se sont affaiblis',
      'Mes ennemis qui me persécutent se sont affaiblis',
    ),
    ('et exauces mes paroles', 'et exaucez mes paroles'),
    ('selon qui est écrit : Le peuple', 'selon qu\'il est écrit : Le peuple'),
    ('et l\'on s\'acuittera de vœux', 'et l\'on s\'acquittera de vœux'),
    ('Et il lui dit : » Lève-toi', 'Et il lui dit : « Lève-toi'),
    ('acccordez-nous votre pardon', 'accordez-nous votre pardon'),
    (
      'Chercher d\'abord le Royaume de Dieu',
      'Cherchez d\'abord le Royaume de Dieu',
    ),
    (
      'FAites, Seigneur, que ce sacrifice',
      'Faites, Seigneur, que ce sacrifice',
    ),
    // Lk 14:5, "asínus aut bos".
    (
      'si son fils ou son bœuf tombe dans un puits',
      'si son âne ou son bœuf tombe dans un puits',
    ),
    (
      'je chanterai et psalmodierai pour vous qui êtes ma gloire.',
      'je chanterai et psalmodierai pour vous qui êtes ma gloire. Alléluia.',
    ),
    ('Heureux ceux qui sont sans tâche', 'Heureux ceux qui sont sans tache'),
    (
      'de vos dons sacrés, faite que nous obéissions',
      'de vos dons sacrés, faites que nous obéissions',
    ),
    ('et il perdit tout ses richesses', 'et il perdit toutes ses richesses'),
    (
      'Si vous observez les iniquité, Seigneur',
      'Si vous observez les iniquités, Seigneur',
    ),
    // "Da, miséricors Deus".
    (
      'Faites, Dieu tout-puissant, que cete offrande',
      'Faites, Dieu de miséricorde, que cette offrande',
    ),
    // The major feasts, read beside their Latin (2026-11).
    ('V.. ', 'V. '),
    ('Allelúia', 'Alléluia'),
    ('« tu es mon Fils', '« Tu es mon Fils'),
    // Circumcision, Introit: "magni consílii Angelus".
    (
      'et on l’appellera le Messager d’en haut',
      'et on l’appellera l’Ange du grand conseil',
    ),
    ('« A Bethléem de Judée', '« À Bethléem de Judée'),
    ('A la vue de l’étoile', 'À la vue de l’étoile'),
    ('Jetez une regard bienveillant', 'Jetez un regard bienveillant'),
    ('sur les dons de votre Eglise', 'sur les dons de votre Église'),
    ('II avait été révélé à Siméon', 'Il avait été révélé à Siméon'),
    (
      'Maintenant, Seigneur, vous vous laisserez votre serviteur',
      'Maintenant, Seigneur, vous laissez votre serviteur',
    ),
    ('comme aux années d’autrefois, .dit', 'comme aux années d’autrefois, dit'),
    (
      'ne craint point de prendre chez toi Marie',
      'ne crains point de prendre chez toi Marie',
    ),
    ('Faites Seigneur, que les mérites', 'Faites, Seigneur, que les mérites'),
    ('et votre droite voua conduira', 'et votre droite vous conduira'),
    (
      'Psalmodiez pour Seigneur qui monte',
      'Psalmodiez pour le Seigneur qui monte',
    ),
    // Corpus Christi, Gospel: the first verse, "Caro mea vere est cibus…".
    (
      'Jésus dit à la foule des Juifs : « Celui qui mange ma chair',
      'Jésus dit à la foule des Juifs : « Ma chair est vraiment une nourriture, et mon sang est vraiment un breuvage. Celui qui mange ma chair',
    ),
    // Sacred Heart, Secret: "ad ineffábilem Cordis dilécti Fílii tui caritátem".
    (
      'Considérez, Seigneur, l\'amour ineffable de votre Fils bien-aimé',
      'Considérez, Seigneur, l\'amour ineffable du Cœur de votre Fils bien-aimé',
    ),
    (
      'Ils lui dirent : II n’y a personne',
      'Ils lui dirent : Il n’y a personne',
    ),
    ('Des le sein de ma mère', 'Dès le sein de ma mère'),
    (
      'et de célébrer votre nom, ô très-haut.',
      'et de célébrer votre nom, ô Très-Haut.',
    ),
    (
      'Et vous, qui dites-vous que je suis.',
      'Et vous, qui dites-vous que je suis ?',
    ),
    // SS Peter and Paul, Postcommunion: "apostólicis intercessiónibus".
    (
      'Seigneur, eu égard à ces apôtres, défendez',
      'Seigneur, par l’intercession de vos apôtres, défendez',
    ),
    // Christ the King: the conclusion written into the prayers.
    (
      'se soumettent à son très doux pouvoir. Lui qui vit.',
      'se soumettent à son très doux pouvoir.',
    ),
    (
      'sous l’étendard du Christ, régner toujours avec Lui dans le céleste séjour : Lui qui vit.',
      'sous l’étendard du Christ Roi, régner toujours avec Lui dans le céleste séjour.',
    ),
    ('l’honneur. A Lui la gloire', 'l’honneur. À Lui la gloire'),
    (
      'Sa puissance, est une puissance éternelle',
      'Sa puissance est une puissance éternelle',
    ),
    (
      'Nous vous offrons Seigneur, ces dons de notre piété',
      'Nous vous offrons, Seigneur, ces dons de notre piété',
    ),
  ],
};

/// The blessing of palms before 1955, left in English in DO's Spanish.
const _spanishPalms = <(String, String)>[
  (
    'Here the celebrant puts incense into the thurible and sprinkles the palms thrice with holy water, reciting the anthem Asperges me without the psalm; then he incenses them thrice, and preceeds:',
    'Aquí el celebrante pone incienso en el incensario y asperja los ramos tres veces con agua bendita, recitando la antífona Asperges me sin el salmo; después los inciensa tres veces y prosigue:',
  ),
  (
    'Increase, O God, the faith of them that hope in Thee, and in Thy mercy hear the prayers of Thy suppliant people; let Thy multiplied mercy descend upon us, and may these branches of palm - olive - trees be blessed; and as in a figure of Thy Church Thou didst multiply Noah going forth from the ark, and Moses going out of Egypt with the children of Israel, so may we go forth to meet Christ with good works, bearing palms and olive branches; and enter through Him into everlasting joy;',
    'Aumenta, oh Dios, la fe de los que esperan en ti, y escucha en tu misericordia las súplicas de tu pueblo suplicante; descienda sobre nosotros tu misericordia multiplicada, y sean bendecidos estos ramos de palma y de olivo; y así como en figura de tu Iglesia multiplicaste a Noé al salir del arca, y a Moisés al salir de Egipto con los hijos de Israel, así también nosotros, llevando palmas y ramos de olivo, salgamos con buenas obras al encuentro de Cristo, y entremos por él en el gozo eterno;',
  ),
  (
    'We beseech Thee, O holy Lord, almighty Father, everlasting God, that Thou wouldst vouchsafe to bless + and hallow + this creature of the olive tree, which Thou didst cause to shoot out of the substance of the wood, and which the dove when returning to the ark brought in its mouth: that whosoever shall receive it may find protection of soul and body; and that it may be to us, O Lord, a saving remedy and the sacred sign of Thy grace.',
    'Te rogamos, Señor santo, Padre omnipotente, Dios eterno, que te dignes bendecir + y santificar + esta criatura del olivo, que hiciste brotar de la sustancia del árbol y que la paloma, al volver al arca, trajo en su pico, para que todos los que la reciban hallen protección de alma y de cuerpo, y sea para nosotros, Señor, remedio de salvación y signo sagrado de tu gracia.',
  ),
  (
    'O God, who dost gather what is dispersed abroad, and preserve what is gathered together; who didst bless the people who went forth to meet Jesus, bearing branches of palms; bless + likewise these branches of palm and olive, which Thy servants receive faithfully in honor of Thy Name; that into whatsoever place they shall be brought, those who dwell in that place may obtain Thy blessing, and all adversities being removed, Thy right hand may protect those who have been redeemed by our Lord Jesus Christ, Thy Son.',
    'Oh Dios, que reúnes lo disperso y conservas lo reunido; que bendijiste al pueblo que salió al encuentro de Jesús llevando ramos de palma: bendice + también estos ramos de palma y de olivo, que tus siervos reciben con fe en honor de tu nombre, para que, a cualquier lugar adonde sean llevados, los que allí habitan obtengan tu bendición, y, alejada toda adversidad, tu diestra proteja a los que han sido redimidos por nuestro Señor Jesucristo, tu Hijo.',
  ),
  (
    'O God, who, by the wonderful order of Thy disposition, hast been pleased to manifest the dispensation of our salvation even from things insensible: grant, we beseech Thee, that the devout hearts of Thy faithful may understand to their benefit what is mystically signified by the fact that on this day the multitude, taught by a eavenly illumination, went forth to meet their Redeemer, and strewed branches of palms and olive at His feet. The branches of palms, therefore, represent His triumphs over the prince of death; and the branches of olive proclaim, in a manner, the coming of a spiritual unction. For that pious multitude understood that these things were then prefigured; that our Redeemer, compassionating human miseries, was about to fight with the prince of death for the life of the whole world, and, by dying, to triumph. For which cause they dutifully ministered such things as signified in Him the triumphs of victory and the richness of mercy. And we also, with full faith, retaining this as done and signified, humbly beseech Thee, O holy Lord, Father almighty, everlasting God, through the same Jesus Christ our Lord, that in Him and through Him, whose members Thou hast been pleased to make us, we may become victorious over the empire of death, and may deserve to be partakers of His glorious Resurrection.',
    'Oh Dios, que por el admirable orden de tu providencia quisiste manifestar la economía de nuestra salvación aun por medio de cosas insensibles: concede, te rogamos, que los corazones devotos de tus fieles comprendan para su provecho lo que místicamente significa que en este día la multitud, enseñada por una iluminación celestial, salió al encuentro de su Redentor y esparció a sus pies ramos de palma y de olivo. Los ramos de palma representan, pues, sus triunfos sobre el príncipe de la muerte; y los ramos de olivo anuncian, en cierto modo, la venida de una unción espiritual. Pues aquella piadosa multitud comprendía que entonces se prefiguraba esto: que nuestro Redentor, compadecido de las miserias humanas, iba a combatir con el príncipe de la muerte por la vida del mundo entero, y a triunfar muriendo. Por eso le ofrecía con devoción aquellas cosas que significaban en él los triunfos de la victoria y la abundancia de la misericordia. Y también nosotros, teniendo esto con plena fe por hecho y significado, te suplicamos humildemente, Señor santo, Padre omnipotente, Dios eterno, por el mismo Jesucristo nuestro Señor, que en él y por él, de quien te dignaste hacernos miembros, alcancemos la victoria sobre el imperio de la muerte y merezcamos ser partícipes de su gloriosa resurrección.',
  ),
  (
    'O God, who by an olive branch didst command the dove to proclaim peace to the earth: hallow, we beseech Thee, by Thy heavenly blessing these branches of the olive and other trees; that they may profit all Thy people unto salvation. Through Christ our Lord.',
    'Oh Dios, que por un ramo de olivo mandaste a la paloma anunciar la paz a la tierra: santifica, te rogamos, con tu bendición celestial estos ramos de olivo y de otros árboles, para que aprovechen a la salvación de todo tu pueblo. Por Cristo nuestro Señor.',
  ),
  (
    'O God, who for our salvation didst send into this world Thy Son Jesus Christ our Lord, that He might humble Himself unto our state, and call us back to Thee; for whom also, as He entered into Jerusalem to fulfill the Scriptures, a multitude of faithful people, with zealous devotion, strewed their garments, with palm branches, in the way: grant, we beseech Thee, that we may prepare for Him the way of faith, from which the stone of offense and rock of scandal being removed, our works may flourish before Thee with branches of justice, that so we may be found worthy to follow His footsteps:',
    'Oh Dios, que para nuestra salvación enviaste a este mundo a tu Hijo Jesucristo, nuestro Señor, para que se abajara hasta nosotros y nos llamara de nuevo a ti; ante quien también, al entrar en Jerusalén para cumplir las Escrituras, una multitud de fieles, con celosa devoción, tendió en el camino sus vestidos y ramos de palma: concédenos, te rogamos, que le preparemos el camino de la fe, del cual, quitada la piedra de tropiezo y la roca de escándalo, florezcan nuestras obras ante ti con ramos de justicia, para que merezcamos seguir sus pasos:',
  ),
];

const _easterFriday = (
  'Jesus Christ. Who is on the right hand of God, swallowing down death, that we might be made heirs of life everlasting: being gone into heaven, the angels and powers and virtues being made subject to him.',
  'Jesus Christ, who is on the right hand of God.',
);
const _easterIII = (
  'For this is thankworthy, if for conscience towards God, a man endure sorrows, suffering wrongfully.',
  'For this is thankworthy, in Christ Jesus our Lord.',
);
const _basil = (
  'a todos sus bienes, no puede ser mi discípulo.',
  'a todos sus bienes, no puede ser mi discípulo. Buena es la sal. Mas si la sal perdiere su sabor, ¿con qué será sazonada? No es buena, ni para la tierra, ni para el muladar: mas la echarán fuera. Quien tiene orejas de oír, oiga.',
);
const _daniel = (
  'Y lo hizo sacar del lago de los leones.',
  'Y lo hizo sacar del lago de los leones. Y a los que habían sido causa de su perdición los hizo echar en el lago, y en un momento fueron devorados delante de él. Entonces dijo el rey: Teman al Dios de Daniel todos los moradores de la tierra: porque él es el Salvador, que obra señales y maravillas en la tierra: el cual ha librado a Daniel del lago de los leones.',
);
