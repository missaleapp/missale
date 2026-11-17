/// Rubrics and labels DO's French Propers leave in Latin (most of them in the
/// Holy Week ceremonies), translated for this missal (2026-11; to be
/// reviewed). By the Latin line, exactly as DO writes it.
library;

const frenchRubrics = <String, String>{
  // Holy Thursday's headings.
  'De lotione pedum': 'Lavement des pieds',
  'Denudatione altaris': 'Dépouillement des autels',
  'Antiphona Luc 2:32.': 'Antienne Luc 2:32.',
  // Holy Thursday and Good Friday (the 1955 rite's numbered rubrics).
  '4. Omnibus sic paratis, incipit processio per ecclesiam ad altare, sub silentio.':
      '4. Tout étant ainsi préparé, la procession commence à travers l’église jusqu’à l’autel, en silence.',
  '7. Oratione completa, celebrans et ministri, seu ministrantes, ad sedilia pergunt. Interim ponitur legile nudum in medio presbyterii, et lector incipit primam lectionem, omnibus sedentibus et auscultantibus. Incipitur vero sine titulo, ac clauditur absque Deo gratias.':
      '7. L’oraison achevée, le célébrant et les ministres, ou les servants, vont aux sièges. Pendant ce temps on place un pupitre nu au milieu du sanctuaire, et le lecteur commence la première leçon, tous étant assis et écoutant. On la commence sans titre et on la termine sans Deo gratias.',
  '9. Oratione expleta, sequitur altera lectio, a subdiacono dicenda ad legile, item sine titulo, et sine Deo gratias in fine. Celebrans ceterique omnes, sedentes, auscultant.':
      '9. L’oraison terminée, suit la seconde leçon, que le sous-diacre dit au pupitre, également sans titre et sans Deo gratias à la fin. Le célébrant et tous les autres l’écoutent assis.',
  '13 a. Celebrans dicit Oremus, Flectamus genua, et, brevi interposita precatione, flexis genibus et in silentio, dicit Levate, deinde surgit, et, extensis manibus ac in tono feriali, dicit orationem.':
      '13 a. Le célébrant dit Oremus, Flectamus genua, et, après une brève prière à genoux et en silence, dit Levate ; puis il se lève et, les mains étendues, sur le ton férial, dit l’oraison.',
  '22 a. Antequam processio inchoetur, sacerdos defert et explicat corporale super altare, more solito.':
      '22 a. Avant que la procession ne commence, le prêtre porte le corporal sur l’autel et l’y déplie, comme d’habitude.',
  'Et procedit ad distributionem Communionis, ut supra feria V in Cena Domini, 159, n. 29, dictum est. Sacerdotes vero stolam violaceam deferunt.':
      'Et l’on procède à la distribution de la communion, comme il a été dit plus haut au jeudi de la Cène du Seigneur, 159, n. 29. Les prêtres portent l’étole violette.',
  '36. Celebrans et ministri sacri de altari descendunt et, facta genuflexione, una cum acolythis, seu ministrantibus, in sacristiam revertuntur.':
      '36. Le célébrant et les ministres sacrés descendent de l’autel et, ayant fait la génuflexion, retournent à la sacristie avec les acolytes ou les servants.',
  '37. In choro dicitur Completorium, candelis exstinctis, et absque cantu.':
      '37. Au chœur on dit Complies, les cierges éteints, et sans chant.',
  '38. Tempore opportuno, sanctissima Eucharistia reportatur, forma simplici, ad locum reservationis, et ibidem asservatur, lampade de more accensa. Et denudatur altare.':
      '38. Au moment opportun, la très sainte Eucharistie est reportée, de façon simple, au lieu de la réserve, et y est conservée, la lampe étant allumée selon l’usage. Et l’on dépouille l’autel.',
  'Hymnus': 'Hymne',
  'Pro Dominica infra Octavam Epiphaniæ.':
      'Pour le dimanche dans l’octave de l’Épiphanie.',
  'Sequentia dicitur usque ad Sabbatum in Albis inclusive.':
      'La séquence se dit jusqu’au samedi in Albis inclusivement.',
  'Ab hac die usque ad Sabbatum Quatuor Temporum Pentecostes inclusive, in omnibus':
      'De ce jour jusqu’au samedi des Quatre-Temps de la Pentecôte inclusivement, dans toutes',
  'Dicto Evangelio exstinguitur Cereus paschalis.':
      'Après l’Évangile, on éteint le cierge pascal.',
  'Pro Octava Ascensionis': 'Pour l’octave de l’Ascension',
  'Pro Octava Ascensionis.': 'Pour l’octave de l’Ascension.',
  'Thomæ de Aquino. (infra octavam ad libitum Celebrantis omitti potest, juxta Rubricas.)':
      'de saint Thomas d’Aquin. (Dans l’octave, le célébrant peut l’omettre à son gré, selon les rubriques.)',
  'Pro Octava SSmi. Corporis Christi':
      'Pour l’octave du Très Saint Corps du Christ',
  'Pro Octava Ssmi Corporis Christi':
      'Pour l’octave du Très Saint Corps du Christ',
  'Tractus': 'Trait',
  'Pro Feria': 'Pour la férie',
  'Commemoratio Septem Dolorum B. M. V.':
      'Mémoire des Sept Douleurs de la bienheureuse Vierge Marie',
  'Antiphona': 'Antienne',
  'Postea Subdiaconus in loco solito cantat sequentem Lectionem in tono Epistolæ, et in fine osculatur manum Sacerdotis.':
      'Ensuite le sous-diacre chante à la place habituelle la leçon suivante sur le ton de l’Épître, et à la fin il baise la main du prêtre.',
  'Deinde cantatur pro Graduali.': 'Ensuite on chante en guise de graduel.',
  'Vel aliud': 'Ou bien',
  'Sequitur.': 'Suite.',
  'In reversione Processionis, duo vel quatuor Cantores intrant in ecclesiam, et clauso ostio, stantes versa facie ad Processionem, incipiunt Glória, laus, et decantant duos primos versus. Sacerdos vero, cum aliis extra ecclesiam, repetit eosdem.':
      'Au retour de la procession, deux ou quatre chantres entrent dans l’église et, la porte fermée, debout et tournés vers la procession, commencent Gloria, laus et chantent les deux premiers versets. Le prêtre, avec les autres hors de l’église, les répète.',
  'Deinde celebratur Missa, et rami tenentur in manibus, dum cantatur Passio et Evangelium tantum.':
      'Ensuite on célèbre la messe, et l’on tient les rameaux en main seulement pendant le chant de la Passion et de l’Évangile.',
  'Rami, nisi ab ipsis fidelibus iam in manibus teneantur, parentur super abacum, tobalea alba coopertum, et positum in opportuniore loco presbyterii, ita tamen, ut maneat in conspectu populi. Omnibus rite dispositis, celebrans, cum ministris sacris, seu ministrantibus, facta altari debita reverentia, sistit retro abacum, versus populum. Interim vero cantatur sequens':
      'Les rameaux, à moins que les fidèles ne les tiennent déjà en main, sont préparés sur une crédence couverte d’une nappe blanche et placée à l’endroit le plus convenable du sanctuaire, de sorte toutefois qu’elle reste à la vue du peuple. Tout étant disposé, le célébrant, avec les ministres sacrés ou les servants, ayant fait à l’autel la révérence due, se tient derrière la crédence, tourné vers le peuple. Pendant ce temps on chante',
  'In sequenti oratione celebrans dicat, prout qualitati ramorum congruit, hos palmarum ramos, vel hos olivarum ramos, vel hos arborum ramos, vel hos palmarum et olivarum ramos, aut hos palmarum (olivarum) et aliarum arborum ramos.':
      'Dans l’oraison suivante, le célébrant dit, selon la nature des rameaux : ces rameaux de palmier, ou ces rameaux d’olivier, ou ces rameaux d’arbres, ou ces rameaux de palmier et d’olivier, ou ces rameaux de palmier (d’olivier) et d’autres arbres.',
  'Tunc celebrans primum ter aspergit ramos, super abacum positos, postea, ad cancellos, ramos fidelium, ubi ipsi, ut dictum est, ramos iam in manibus portant, nisi placuerit horum aspersionem facere transeundo per aulam ecclesiæ. Deinde celebrans ponit incensum in thuribulo, more solito, et primum ter adolet ramos benedictos super abacum positos, postea, ad cancellos, vel transeundo per aulam ecclesiæ, incensat ramos fidelium. Ministri sacri, vel ministrantes, celebrantem comitantur, tam in aspersione, quam in incensatione ramorum, fimbriam pluvialis tenentes.':
      'Alors le célébrant asperge trois fois d’abord les rameaux posés sur la crédence, puis, à la table de communion, les rameaux des fidèles, si ceux-ci, comme il a été dit, les tiennent déjà en main, à moins qu’il ne préfère faire l’aspersion en passant par la nef. Ensuite le célébrant met l’encens dans l’encensoir de la manière habituelle et encense trois fois d’abord les rameaux bénits posés sur la crédence, puis, à la table de communion ou en passant par la nef, les rameaux des fidèles. Les ministres sacrés ou les servants accompagnent le célébrant pendant l’aspersion et l’encensement des rameaux, en tenant les bords de la chape.',
  'Completa benedictione, fit ramorum distributio, secundum locorum consuetudinem.':
      'La bénédiction achevée, on fait la distribution des rameaux selon la coutume des lieux.',
  'Itaque, celebrans, stans in suppedaneo altaris, versus populum, adiuvantibus ministris sacris, vel ministrantibus, dat ramos benedictos primum omnibus clericis per ordinem, deinde ministrantibus, denique, ad cancellos, fidelibus.':
      'Le célébrant, debout sur le marchepied de l’autel, tourné vers le peuple, aidé des ministres sacrés ou des servants, donne les rameaux bénits d’abord à tous les clercs selon leur rang, puis aux servants, enfin, à la table de communion, aux fidèles.',
  'Evangelio finito, subdiaconus defert librum osculandum celebranti, qui non incensatur a diacono.':
      'L’Évangile achevé, le sous-diacre porte le livre à baiser au célébrant, qui n’est pas encensé par le diacre.',
  'Postea in Choro dicuntur Vesperæ sine cantu. Quibus expletis, Sacerdos, Alba et Stola violacea indutus, cum Ministris denudet Altaria, legendo Antiphonam':
      'Ensuite on dit au chœur les vêpres sans chant. Celles-ci achevées, le prêtre, revêtu de l’aube et de l’étole violette, dépouille les autels avec les ministres, en lisant l’antienne',
  'Quo finito, Subdiaconus portat librum apertum osculandum Superiori, et Diaconus eum de more incensat. Postea Superior exuitur Pluviali, et per Diaconum et Subdiaconum præcingitur linteo, et sic præcinctus, assistentibus sibi iisdem Diacono et Subdiacono, accedit ad lotionem pedum, et per ordinem dispositis iis qui lavandi sunt, Clericis pelvim et aquam ministrantibus, Subdiacono singulorum pedem dextrum tenente, genuflectens singulis, illorum pedem lavat, extergit, et osculatur, Diacono præbente linteum ad abstergendum. Et interim hæc subscripta cantantur.':
      'Cela fini, le sous-diacre porte le livre ouvert à baiser au supérieur, et le diacre l’encense selon l’usage. Ensuite le supérieur quitte la chape et il est ceint d’un linge par le diacre et le sous-diacre ; ainsi ceint, assisté des mêmes diacre et sous-diacre, il procède au lavement des pieds : ceux qui doivent être lavés étant disposés par ordre, des clercs présentant le bassin et l’eau, le sous-diacre tenant le pied droit de chacun, il s’agenouille devant chacun, lui lave le pied, l’essuie et le baise, le diacre présentant le linge pour essuyer. Pendant ce temps on chante ce qui suit.',
  'Antiphona.': 'Antienne.',
  'Antiphone': 'Antienne',
  'Tractus.': 'Trait.',
  'Hic genuflectitur, et pausatur aliquantulum':
      'Ici on se met à genoux, et l’on s’arrête un moment',
  'Hic genuflectitur, et pausatur aliquantulum.':
      'Ici on se met à genoux, et l’on s’arrête un moment.',
  'Pro Ecclesia': 'Pour l’Église',
  'Pro papa': 'Pour le pape',
  'Pro clerici et populo': 'Pour le clergé et le peuple',
  'Pro Imperatore': 'Pour l’empereur',
  'Si non est coronatus, dicatur, elécto Imperatóre':
      'S’il n’est pas couronné, on dit : l’empereur élu',
  'Pro catechumenis': 'Pour les catéchumènes',
  'Contra errores': 'Contre les erreurs',
  'Pro Judæis': 'Pour les Juifs',
  'Pro paganis': 'Pour les païens',
  'Vexilla Regis': 'Vexilla Regis',
  'Et ipse non incensatur.': 'Et lui-même n’est pas encensé.',
  'Sacerdos, sub silentio dicto': 'Le prêtre, ayant dit à voix basse',
  'Et sumit Corpus reverenter.': 'Et il prend le Corps avec respect.',
  'Lectio prima': 'Première leçon',
  'Sequitur responsorium, a schola cantandum, vel a clero assistente recitandum.':
      'Suit le répons, que chante la schola ou que récite le clergé présent.',
  'Responsorium': 'Répons',
  'Oratio': 'Oraison',
  'Lectio': 'Leçon',
  'Tunc, iterum facta altari reverentia, procedunt ad latus Evangelii, ibique, super nu dum legile, incipiunt cantare vel legere historiam Passionis Domini, omnibus auscultantibus.':
      'Alors, ayant de nouveau fait la révérence à l’autel, ils vont du côté de l’Évangile et là, sur un pupitre nu, ils commencent à chanter ou à lire le récit de la Passion du Seigneur, tous écoutant.',
  'IMPROPERIA': 'IMPROPÈRES',
  'CRUX FIDELIS': 'CRUX FIDELIS',
  'Et sumit Corpus reverenter, ac paululum in meditatione Sacramenti quiescit.':
      'Et il prend le Corps avec respect, et il reste un moment en méditation sur le Sacrement.',
  'quod iterum ac tertio repetit.':
      'ce qu’il répète une deuxième et une troisième fois.',
  'Et non respondetur Deo grátias, quod servatur etiam post Lectionem sequentem.':
      'Et l’on ne répond pas Deo gratias, ce qui s’observe aussi après la leçon suivante.',
  'Pro hereticis et schismaticis': 'Pour les hérétiques et les schismatiques',
  'Hic Diaconus accendit Cereum cum una ex tribus candelis in arundine positis.':
      'Ici le diacre allume le cierge avec l’une des trois chandelles placées sur le roseau.',
  'Hic accenduntur lámpades.': 'Ici on allume les lampes.',
  'Et non respondetur Deo grátias, ne ad ceteras quidem Prophetias.':
      'Et l’on ne répond pas Deo gratias, pas même aux autres prophéties.',
  'Aquam manu tangit.': 'Il touche l’eau de la main.',
  'Mutat vocem, et prosequitur in tono Lectionis.':
      'Il change de voix et continue sur le ton de la leçon.',
  'Tunc miscet ipsum Oleum cum aqua, et spargit manu sua per omnem Fontem. Si aderunt baptizandi, eos baptizet more consueto. Deinde revertentibus Sacerdote et Ministris ad Altare, cantantur Litaniæ a duobus Cantoribus, et Chorus idem simul repetit, ut dicitur infra.':
      'Alors il mêle cette huile avec l’eau et la répand de sa main sur toute la fontaine. S’il y a des personnes à baptiser, il les baptise de la manière habituelle. Ensuite, pendant que le prêtre et les ministres reviennent à l’autel, deux chantres chantent les litanies, et le chœur les répète, comme il est dit ci-dessous.',
  'Deinde junctis manibus profunde inclinatus facit Confessionem.':
      'Ensuite, les mains jointes, profondément incliné, il fait la confession.',
  'Et, accepto thuribulo a Diacono, incensat Altare, nihil dicens.':
      'Et, ayant reçu l’encensoir du diacre, il encense l’autel sans rien dire.',
  'Postea Diaconus, recepto thuribulo a Celebrante, incensat illum tantum. Deinde Celebrans signans se signo crucis incipit':
      'Ensuite le diacre, ayant repris l’encensoir des mains du célébrant, encense celui-ci seulement. Puis le célébrant, se signant du signe de la croix, commence',
  'Deinde dicitur': 'Ensuite on dit',
  'Non dicitur Offertorium': 'On ne dit pas l’offertoire',
  'Postea incensatur Sacerdos a Diacono, deinde alii per ordinem.':
      'Ensuite le prêtre est encensé par le diacre, puis les autres selon leur rang.',
  'Commemoratio pro vivis': 'Mémoire des vivants',
  'Infra Actionem.': 'Dans le Canon.',
  'Tenens ambabus manibus Hostiam inter indices et pollices, profert verba consecrationis secrete, distincte et attente super Hostiam, et simul super omnes, si plures sint consecrandæ.':
      'Tenant l’hostie des deux mains entre les index et les pouces, il prononce les paroles de la consécration à voix basse, distinctement et attentivement sur l’hostie, et en même temps sur toutes, s’il y en a plusieurs à consacrer.',
  'Profert verba consecrationis super Calicem, attente, continuate, et secrete, tenens illum parum elevatum.':
      'Il prononce les paroles de la consécration sur le calice, attentivement, sans interruption et à voix basse, en le tenant un peu élevé.',
  'Commemoratio pro defunctis': 'Mémoire des défunts',
  'Cooperit Calicem, genuflectit, surgit, et inclinatus Sacramento':
      'Il couvre le calice, fait la génuflexion, se relève et, incliné vers le Sacrement',
  'Et sinistra supponens Patenam Calici, reverenter sumit totum Sanguinem cum particula. Quo sumpto, si qui sunt communicandi, eos communicet, antequam se purificet':
      'Et, tenant de la gauche la patène sous le calice, il prend avec respect tout le Sang avec la parcelle. Après quoi, s’il y a des fidèles à communier, il leur donne la communion avant de se purifier',
  'Capitulum, Hymnus et Versus non dicuntur, sed statim Celebrans in cantu incipit Antiphonam ad Magníficat.':
      'On ne dit ni le capitule, ni l’hymne, ni le verset, mais aussitôt le célébrant entonne l’antienne du Magnificat.',
  'Deinde cantatur Magníficat cum Glória Patri in fine, ut infra et fit incensatio, ut alias in Vesperis.':
      'Ensuite on chante le Magnificat avec le Gloria Patri à la fin, comme ci-dessous, et l’on fait l’encensement comme d’ordinaire aux vêpres.',
  'Canticum beatæ Mariæ Virginis.': 'Cantique de la bienheureuse Vierge Marie.',
  'Et Sacerdos dicto Pláceat tibi, sancta Trinitas, dat benedictionem more solito':
      'Et le prêtre, ayant dit Placeat tibi, sancta Trinitas, donne la bénédiction de la manière habituelle',
  'Finito Evangelio sancti Joannis, discedens ab Altari, pro gratiarum actione dicit Ant. Trium puerórum, cum reliquis, ut habetur in principio Missalis.':
      'L’Évangile de saint Jean achevé, en quittant l’autel, il dit pour l’action de grâces l’antienne Trium puerorum avec le reste, comme il se trouve au début du missel.',
  'Deinde ignem ter aspergit, nihil dicens.':
      'Ensuite il asperge trois fois le feu sans rien dire.',
  'Interim luminaria ecclesiæ exstinguuntur.':
      'Pendant ce temps on éteint les lumières de l’église.',
  'Et de cereo benedicto accenduntur candelæ cleri.':
      'Et au cierge bénit on allume les cierges du clergé.',
  'Lectio secunda': 'Deuxième leçon',
  'Canticum': 'Cantique',
  'Lectio tertia': 'Troisième leçon',
  'Lectio quarta': 'Quatrième leçon',
  'Et incensat fontem.': 'Et il encense la fontaine.',
  'Non dicitur antiphona ad Offertorium. Ad Lavabo dicitur Glória Patri.':
      'On ne dit pas d’antienne d’offertoire. Au Lavabo on dit le Gloria Patri.',
  'Secreta': 'Secrète',
  'Præfatio paschalis': 'Préface pascale',
  'Communicantes': 'Communicantes',
  'Hanc igitur': 'Hanc igitur',
  'Pacis osculum non datur.': 'On ne donne pas le baiser de paix.',
  'Deinde cantatur Benedíctus, cum Glória Patri in fine, et fit incensatio, ut alias in Laudibus.':
      'Ensuite on chante le Benedictus, avec le Gloria Patri à la fin, et l’on fait l’encensement comme d’ordinaire aux laudes.',
  'Benedictus': 'Benedictus',
  'Postcommunio seu oratio': 'Postcommunion ou oraison',
  'Omisso ultimo Evangelio, omnes revertuntur in sacristiam.':
      'Le dernier Évangile omis, tous retournent à la sacristie.',
  'Alia Antiph.': 'Autre antienne.',
  'Commemoratio S. Pauli': 'Mémoire de saint Paul',
  'Pro S. Paulo': 'Pour saint Paul',
  'Pro S. Petro': 'Pour saint Pierre',
  'Tempore paschali omittitur graduale.': 'Au temps pascal on omet le graduel.',
  'Pro rogationibus': 'Pour les Rogations',
  'Sedulius': 'Sédulius',
  'Commemoratio Octavæ Ss. Petri et Pauli':
      'Mémoire de l’octave des saints Pierre et Paul',
  'Oratio.': 'Oraison.',
  'Commemoratio Vigiliæ Immaculatæ Conceptionis':
      'Mémoire de la vigile de l’Immaculée Conception',
  'Pro Octava Nativitatis.': 'Pour l’octave de Noël.',
  'de Spiritu Sancto': 'du Saint-Esprit',
};
