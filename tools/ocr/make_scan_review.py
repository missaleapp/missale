"""Writes tools/data/translations/es.scans-review.json: the reading of the texts `scan_match.py` found
(each against its Latin): texts that are another prayer (left out), and the corrections of the
others (the scan's misreadings, conclusions and rubrics left in, "N." where the Latin has it), the
book's wording kept wherever it is right. Each translator's form of address ("tú", "vos", both) kept as he wrote it.
Read 2026-11-20 by Claude (AI), to be confirmed by a reader. Run once; `scan_match.py` applies the file."""
import json

WRONG = {
    "Sancti/06-26 [Secreta]": "another prayer: the Missal of 1851's own Secret for Sts John and Paul",
    "Tempora/Quad3-6 [Postcommunio]": "another prayer: St Mary Magdalene's Postcommunion",
    "Tempora/Adv3-6 [OratioL4]": "another prayer: Septuagesima's Collect",
}

FIX = {}


def fix(keys, *lines):
    for k in keys.split(";"):
        FIX[k.strip()] = list(lines)


fix("Commune/C10b [Offertorium]; Commune/C10c [Offertorium]",
    "Dichosa eres verdaderamente, sagrada Virgen María, y dignísima de toda alabanza: porque de ti ha nacido el sol de justicia, Cristo, Dios nuestro.")
fix("Commune/C2 [Postcommunio]; Sancti/01-26 [Postcommunio]",
    "Renovados con la participación del don sagrado, te suplicamos, Señor Dios nuestro: que por la intercesión de tu bienaventurado mártir y pontífice N., experimentemos el efecto de aquel cuyo culto celebramos.")
fix("Commune/C3a [Oratio]; Sancti/10-05 [Oratio]",
    "Dios, que nos haces la gracia de que celebremos el nacimiento al Cielo de tus bienaventurados mártires N. y N.: concédenos también que gocemos de su compañía en la bienaventuranza eterna.")
fix("Commune/C3a [Postcommunio]; Sancti/09-26 [Postcommunio]; Sancti/10-05 [Postcommunio]",
    "Suplicámoste, Señor, por la intercesión de tus santos mártires N. y N., que recibamos con alma pura lo que tocamos con la boca.")
fix("Commune/C4 [Postcommunio]; Sancti/07-23cc [Postcommunio]; Sancti/09-05 [Postcommunio]",
    "Suplicámoste, Dios todopoderoso, que dándote gracias por los dones recibidos, percibamos mayores beneficios por la intercesión de tu bienaventurado confesor y pontífice N.")
fix("Commune/C5-1 [Postcommunio]; Sancti/10-06 [Postcommunio]",
    "Rogámoste, oh Dios omnipotente, que los que hemos recibido los alimentos celestiales seamos por ellos fortificados contra todas las adversidades, mediante la intercesión de tu bienaventurado confesor N.")
fix("Commune/C6-1 [Secreta]",
    "Recibe, Señor, con benignidad las hostias que te dedicamos por los méritos de tu bienaventurada virgen y mártir N., y concédenos que nos sirvan de perpetuo socorro.")
fix("Commune/C6a [Communio]; Sancti/01-21 [Communio]; Sancti/07-29 [Communio]",
    "Las cinco vírgenes prudentes tomaron aceite en sus vasos juntamente con sus lámparas; pero a la media noche se oyó un clamor: He aquí que el esposo viene; salid a recibir a Cristo, el Señor.")
fix("Sancti/01-06 [Oratio]",
    "Dios, que en este día manifestaste a los gentiles a tu Unigénito Hijo por medio de una estrella que les guió: concédenos propicio que los que ya te conocemos por la fe, seamos conducidos hasta la contemplación de la hermosura de tu grandeza.")
fix("Sancti/01-20 [Communio]",
    "Multitud de enfermos, y de atormentados de espíritus inmundos, venían a él: porque salía de él una virtud que los sanaba a todos.")
fix("Sancti/02-02 [Oratio]; Sancti/02-02-quadp [Oratio]",
    "Omnipotente y sempiterno Dios, rogámoste humildemente: que así como vuestro Unigénito Hijo se presentó hoy en el templo vestido con la naturaleza de nuestra carne, así hagas que seamos presentados a ti con almas purificadas.")
fix("Sancti/02-24 [Offertorium]; Sancti/06-11 [Offertorium]; Sancti/06-29 [Offertorium]",
    "Señor, constituiste a los apóstoles príncipes sobre toda la tierra, por los que será tu nombre memorable en toda progenie y generación.")
fix("Sancti/03-25 [Oratio]; Sancti/10-11 [Oratio]",
    "Dios, que quisiste que tu Verbo tomase carne en las entrañas de la bienaventurada Virgen María, como lo anunció el Ángel: concédenos que los que la creemos verdadera Madre de Dios seamos ayudados ante ti con su intercesión.")
fix("Sancti/05-20 [Oratio]",
    "Señor Jesús, que concediste a tu bienaventurado confesor Bernardino un amor singular a tu santo nombre: suplicámoste por sus merecimientos e intercesión, que infundas benigno en nosotros el espíritu de tu amor.")
fix("Sancti/06-05 [Postcommunio]",
    "Suplicámoste, Señor, que santificados con el misterio de nuestra salvación, no nos falte la piadosa oración de tu santo mártir y pontífice Bonifacio, con cuyo patrocinio nos concediste que fuésemos gobernados.")
fix("Sancti/06-11 [Oratio]",
    "Dios, que nos alegras con los merecimientos e intercesión de tu bienaventurado apóstol Bernabé: concédenos por tu bondad, que cuantos pedimos por él tus beneficios, los consigamos con el don de tu gracia.")
fix("Sancti/06-18t [Oratio]",
    "Suplicámoste, oh Dios todopoderoso, que los que celebramos el nacimiento al Cielo de tus santos mártires Marco y Marceliano, seamos libres por sus intercesiones de todos los males que nos amenazan.")
fix("Sancti/06-21 [Communio]",
    "Les dio pan del Cielo: y el hombre comió pan de ángeles.")
fix("Sancti/06-28r [Postcommunio]; Sancti/06-29 [Postcommunio]",
    "Libra, Señor, de toda adversidad, mediante las intercesiones apostólicas, a los que saciaste con el alimento celestial.")
fix("Sancti/06-29 [Oratio]",
    "Dios, que consagraste el día de hoy con el martirio de tus apóstoles Pedro y Pablo: concede a tu Iglesia que siga en todo los preceptos de aquellos por quienes recibió el principio de la religión.")
fix("Sancti/07-22 [Postcommunio]",
    "Suplicámoste, Señor, habiendo recibido el único y saludable remedio de tu precioso Cuerpo y Sangre, que seamos libres de todo mal por el patrocinio de Santa María Magdalena.")
fix("Sancti/07-31 [Postcommunio]",
    "Señor, la hostia de alabanza que te ofrecemos dándote gracias por San Ignacio, haz que nos conduzca por su intercesión a alabar eternamente a tu Majestad.")
fix("Sancti/09-14 [Communio]",
    "Por la señal de la Santa Cruz líbranos, Dios nuestro, de nuestros enemigos.")
fix("Sancti/09-15 [Secreta]; Tempora/Quad5-5Feria [Commemoratio Secreta]",
    "Os ofrecemos, oh Jesucristo, Señor nuestro, estas hostias y plegarias, suplicándoos rendidamente que los que por medio de estas preces reverenciamos la transfixión del dulcísimo Corazón de la bienaventurada María, vuestra Madre, merezcamos reinar con los bienaventurados, por los méritos de vuestra muerte, ayudados de la intercesión de vuestra misma Madre y de todos los santos que la acompañaron al pie de la cruz.")
fix("Sancti/09-17 [Postcommunio]",
    "Dios, que demostraste de muchos modos los admirables misterios de tu cruz en el bienaventurado Francisco: suplicámoste nos concedas que imitemos siempre los ejemplos de su devoción, y que seamos fortificados con la continua meditación de la misma cruz.")
fix("Sancti/11-24o [Postcommunio]; Tempora/Quad1-3 [Postcommunio]",
    "Haced, Señor, que con la participación de este Sacramento seamos purificados de nuestras culpas ocultas, y libres de las asechanzas de los enemigos.")
fix("Sancti/12-21 [Postcommunio]",
    "Atiéndenos, oh Dios misericordioso, e intercediendo por nosotros tu bienaventurado apóstol Tomás, conserva propicio tus dones en nosotros.")
fix("Sancti/12-25m1 [Oratio]",
    "Dios, que hiciste brillar esta sacratísima noche con la claridad de la luz verdadera: suplicámoste nos concedas que disfrutemos en el Cielo los gozos de aquella luz, cuyos misterios conocemos en la tierra.")
fix("Tempora/Adv1-0 [Offertorium]",
    "A ti, Señor, he levantado mi alma: en ti confío, Dios mío; no permitas que quede avergonzado, ni que se burlen de mí mis enemigos; puesto que todos los que en ti esperan no serán confundidos.")
fix("Tempora/Adv1-0 [Postcommunio]",
    "Recibamos, Señor, tu misericordia en medio de tu templo, para que anticipemos con los honores debidos las solemnidades futuras de nuestra reparación.")
fix("Tempora/Adv3-0 [Communio]",
    "Decid a los pusilánimes: Confortaos, y no temáis: he aquí que nuestro Dios vendrá, y nos salvará.")
fix("Tempora/Nat2-0 [Offertorium]",
    "Yo te confesaré, Dios y Señor mío, de todo mi corazón, y glorificaré eternamente tu nombre: porque tú, Señor, eres suave y manso, y de gran misericordia para todos los que te invocan, aleluya.")
fix("Tempora/Pent08-0 [Offertorium]; Tempora/Quad4-5 [Offertorium]",
    "Señor, salvarás a tu humilde pueblo, y humillarás los ojos de los soberbios: porque ¿quién es Dios fuera de ti, Señor?")
fix("Tempora/Pent09-0 [Secreta]",
    "Te rogamos, Señor, nos concedas frecuentar dignamente estos misterios, porque cuantas veces se celebra la conmemoración de esta hostia, se ejerce la obra de nuestra redención.")
fix("Tempora/Pent15-0 [Oratio]",
    "Señor, que tu continua misericordia purifique y defienda a tu Iglesia: y, puesto que sin ti no puede subsistir salva, sea gobernada siempre con tus auxilios.")
fix("Tempora/Pent20-0 [Secreta]",
    "Suplicámoste, Señor, que estos misterios nos presten una medicina celestial, y purifiquen los vicios de nuestro corazón.")
fix("Tempora/Quad1-1 [Communio]",
    "En verdad os digo: que lo que hicisteis con uno de mis más pequeños, conmigo lo hicisteis: venid, benditos de mi Padre, a poseer el reino que os está preparado desde el principio del mundo.")
fix("Tempora/Quad1-1 [Secreta]",
    "Santifica, Señor, los dones ofrecidos, y purifícanos de las manchas de nuestros pecados.")
fix("Tempora/Quad1-3 [GradualeL1]",
    "Las tribulaciones de mi corazón se han multiplicado: líbrame, Señor, de mis necesidades.",
    "Mira mi humillación y mi trabajo, y perdona todos mis pecados.")
fix("Tempora/Quad1-3 [OratioL1]; Tempora/Quad1-4 [Oratio]",
    "Suplicamos, Señor, que atiendas benigno la devoción de vuestro pueblo, para que los que se mortifican en el cuerpo por medio de la abstinencia, se rehagan en el alma con el fruto de las buenas obras.")
fix("Tempora/Quad1-6 [Postcommunio]",
    "Dios todopoderoso, haz que se curen nuestros vicios con tus santificaciones, y que de ellas nos resulten remedios eternos.")
fix("Tempora/Quad2-2 [Secreta]",
    "Obrad, Señor, en nosotros tu santificación por medio de estos misterios, la cual nos purifique de los vicios terrenos y nos conduzca a los dones celestiales.")
fix("Tempora/Quad2-3 [Communio]",
    "Justo es el Señor, y amante de la justicia: su rostro ve la equidad.")
fix("Tempora/Quad2-3 [Postcommunio]",
    "Con los Sacramentos recibidos, te suplicamos, Señor, que aprovechemos en aumento de la redención eterna.")
fix("Tempora/Quad2-6 [Graduale]",
    "Bueno es alabar al Señor, y cantar salmos a tu nombre, ¡oh Dios Altísimo!",
    "Para anunciar por la mañana tu misericordia, y por la noche la verdad de tus promesas.")
fix("Tempora/Quad3-0 [Postcommunio]",
    "Suplicámoste, Señor, que absuelvas propicio de todos los reatos y peligros a los que concedes ser participantes de tan gran misterio.")
fix("Tempora/Quad3-1 [Communio]",
    "¿Quién dará desde Sion la salvación a Israel? Cuando el Señor quite el cautiverio de su pueblo, se alegrará Jacob, y se regocijará Israel.")
fix("Tempora/Quad3-2 [Communio]",
    "Señor, ¿quién habitará en tu tabernáculo, o quién descansará en tu monte santo? El que entra sin mancha, y obra la justicia.")
fix("Tempora/Quad3-2 [Postcommunio]",
    "Purificados con los sagrados misterios, os suplicamos, Señor, que consigamos el perdón y la gracia.")
fix("Tempora/Quad3-2 [Secreta]",
    "Os suplicamos, Señor, que por estos Sacramentos nos venga el efecto de nuestra redención, el cual nos aparte siempre de los excesos humanos, y nos conduzca a los dones saludables.")
fix("Tempora/Quad3-4 [Graduale]",
    "Los ojos de todos esperan en ti, Señor; y tú les das el alimento en tiempo oportuno.",
    "Abres tu mano, y llenas a todo viviente de bendición.")
fix("Tempora/Quad3-4 [Postcommunio]",
    "Sea, Señor, para nosotros cierta la salvación de tu Sacramento, la que imploramos por los méritos de tus bienaventurados mártires Cosme y Damián.")
fix("Tempora/Quad3-4 [Secreta]",
    "Os ofrecemos, Señor, en la preciosa muerte de tus justos aquel sacrificio del que tuvo principio todo martirio.")
fix("Tempora/Quad3-5 [Communio]",
    "El que beba del agua que yo le daré, dice el Señor, tendrá en sí mismo una fuente de agua que salte hasta la vida eterna.")
fix("Tempora/Quad3-5 [Postcommunio]; Tempora/Quad4-2 [Postcommunio]",
    "Haz, Señor, que la participación de este Sacramento nos purifique de todo crimen, y nos conduzca al reino de los Cielos.")
fix("Tempora/Quad3-5 [Secreta]",
    "Rogámoste, Señor, que mires propicio los dones que te consagramos, para que te sean agradables, y siempre saludables a nosotros.")
fix("Tempora/Quad4-1 [Postcommunio]",
    "Habiendo recibido los saludables Sacramentos, te suplicamos, Señor, que aprovechemos en aumento de la redención eterna.")
fix("Tempora/Quad4-4 [Communio]",
    "Señor, me acordaré solo de tu justicia: ¡oh Dios!, que me enseñasteis desde mi juventud; y hasta la vejez y la ancianidad, oh Dios, no me desampares.")
fix("Tempora/Quad5-1 [Postcommunio]",
    "Os suplicamos, Señor, que la participación saludable de este Sacramento nos preste purificación y medicina.")
fix("Tempora/Quad5-5Feria [Oratio]",
    "Señor, derramad vuestra gracia en nuestros corazones, como os lo suplicamos: para que, refrenando nuestros pecados con el castigo voluntario, seamos afligidos con penas temporales antes que condenados a los suplicios eternos.")
fix("Tempora/Quad5-6 [Postcommunio]",
    "Saciados con la liberalidad del don divino, te suplicamos, Señor Dios nuestro, que vivamos siempre por su participación.")
fix("Tempora/Quadp3-1 [Graduale]; Tempora/Quadp3-2 [Graduale]",
    "Tú eres Dios, que solo obras maravillas: hiciste notorio tu poder entre las naciones.",
    "Libraste con tu brazo a tu pueblo, a los hijos de Israel y de José.")
fix("Tempora/Quadp3-3 [Postcommunio]",
    "Haz, Señor, que nos presten socorro los Sacramentos recibidos, para que te sean agradables nuestros ayunos, y a nosotros nos sirvan de saludable medicina.")
fix("Tempora/Quadp3-4 [Oratio]",
    "Dios, que te ofendes con la culpa, y te aplacas con la penitencia: oye propicio los ruegos de tu pueblo suplicante, y aparta los azotes de tu ira, que merecemos por nuestros pecados.")
fix("Tempora/Quadp3-5 [Postcommunio]",
    "Derrama, Señor, en nosotros el espíritu de tu caridad: para que hagas concordes por tu piedad a los que saciaste con un mismo pan celestial.")
# the Eucologio
fix("Commune/C10 [Graduale]; Commune/C11 [Graduale]; Sancti/09-12 [Graduale]",
    "Bendita y venerable sois, Virgen María, pues sin el más ligero menoscabo de vuestra integridad virginal os hallasteis Madre del Salvador.",
    "¡Virgen Madre de Dios!, el que no cabe en todo el mundo, hecho hombre, se encerró en vuestro seno. Aleluya, aleluya.",
    "Virgen, permanecisteis intacta después del parto: ¡oh Madre de Dios!, interceded por nosotros. Aleluya.")
fix("Sancti/08-14 [Graduale]",
    "Bendita y venerable sois, Virgen María, pues sin el más ligero menoscabo de vuestra integridad virginal os hallasteis Madre del Salvador.",
    "¡Virgen Madre de Dios!, el que no cabe en todo el mundo, hecho hombre, se encerró en vuestro seno.")
fix("Commune/C10Pasc [Offertorium]; Sancti/07-02 [Offertorium]; Sancti/08-14 [Offertorium]; Sancti/09-08 [Offertorium]",
    "Bienaventurada eres, Virgen María, que llevaste en tu seno al Criador de todas las cosas: engendraste al que te crió, y permaneces Virgen eternamente.")
fix("Commune/C9 [Oratio]; Sancti/11-02m1 [Oratio]; Sancti/11-03secm1 [Oratio]",
    "Oh Dios, Criador y Redentor de todos los fieles, conceded a las almas de vuestros siervos y siervas la remisión de todos sus pecados, a fin de que por las piadosas súplicas de vuestra Iglesia obtengan el perdón que siempre han deseado.")
fix("Sancti/12-08 [Communio]",
    "Cosas muy gloriosas se han dicho de ti, María: porque ha hecho en ti cosas grandes el que es poderoso.")
fix("Tempora/Adv1-0 [Communio]",
    "El Señor derramará su benignidad, y nuestra tierra producirá su fruto.")
fix("Tempora/Adv4-0 [Introitus]",
    "Derramad, cielos, vuestro rocío desde lo alto, y lluevan las nubes al Justo: ábrase la tierra, y brote al Salvador.",
    "Los cielos publican la gloria de Dios, y el firmamento anuncia las obras de sus manos.",
    "Derramad, cielos, vuestro rocío desde lo alto, y lluevan las nubes al Justo: ábrase la tierra, y brote al Salvador.")
fix("Tempora/Adv4-0 [Oratio]",
    "Despertad, Señor, vuestro poderío y venid, y socorrednos con vuestra gran fortaleza, para que vuestra misericordia, siempre propicia, apresure por vuestra gracia los auxilios que nuestros pecados retardan.")
fix("Tempora/Epi2-0 [Postcommunio]",
    "Os suplicamos, Señor, que crezca en nosotros la operación de vuestra gracia, para que, alimentados con tan divinos sacramentos, merezcamos con vuestro auxilio estar preparados a poseer lo que con ellos nos tenéis prometido.")
fix("Tempora/Pasc0-1 [Offertorium]; Tempora/Pasc1-0 [Offertorium]",
    "El Ángel del Señor bajó del cielo, y dijo a las mujeres: Al que buscáis, resucitó como lo dijo: aleluya.")
fix("Tempora/Pasc1-0 [Graduale]",
    "Aleluya, aleluya.",
    "En el día de mi resurrección, dice el Señor, iré delante de vosotros a Galilea. Aleluya.",
    "Al cabo de ocho días, estando las puertas cerradas, se presentó Jesús en medio de sus discípulos, y dijo: La paz sea con vosotros. Aleluya.")
fix("Tempora/Quad1-3 [Communio]",
    "Escuchad mis clamores; atended a la voz de mis súplicas, oh Rey y Dios mío, porque a vos enderezaré mi oración, Señor.")
fix("Tempora/Quad1-3 [Offertorium]",
    "Meditaré sin cesar vuestros mandamientos, porque son el objeto de mi amor: y alzaré mis manos hacia ellos, porque siempre los he amado.")
fix("Tempora/Quad3-1 [Offertorium]",
    "Oye benigno, oh Dios, mi oración, y no desprecies mi súplica: atiende a mi ruego, y escúchame.")
fix("Tempora/Quad4-2 [Introitus]",
    "Oye benigno, oh Dios, mi oración, y no desprecies mi súplica: atiende a mi ruego, y escúchame.",
    "Heme llenado de tristeza en mi afán, y la turbación se ha apoderado de mí a la gritería del enemigo, y por la tribulación del pecador.",
    "Oye benigno, oh Dios, mi oración, y no desprecies mi súplica: atiende a mi ruego, y escúchame.")
fix("Tempora/Quad5-0 [Communio]",
    "Este es el Cuerpo que será entregado por vosotros: este cáliz es el Nuevo Testamento en mi Sangre, dice el Señor: haced esto, cuantas veces lo recibáis, en memoria de mí.")
fix("Tempora/Quad6-4rm2 [Graduale]",
    "Cristo se hizo por nosotros obediente hasta la muerte, y muerte de cruz.",
    "Por lo cual también Dios lo exaltó, y le dio un nombre que está sobre todo nombre.")
fix("Tempora/Quadp1-0 [Communio]",
    "Haz brillar la luz de tu rostro sobre tu siervo, y sálvame por tu misericordia: oh Señor, no quede yo confundido, ya que te he invocado.")


# Second reading (2026-11-21): texts the matcher found once Hunspell vouched for their words.
fix('Commune/C8 [Oratio]',
    'Dios, que cada año nos renuevas el día de la consagración de este tu santo templo, y nos presentas sanos y salvos a tus sagrados misterios: oye benigno las oraciones de tu pueblo, y concede que cualquiera que entre en este templo a pedir beneficios, se alegre de haber conseguido todo cuanto solicita.')
fix('Tempora/Adv2-0 [Postcommunio]',
    'Saciados con el alimento del manjar espiritual, te suplicamos, Señor, que con la participación de este misterio nos enseñes a despreciar las cosas terrenas y amar las celestiales.')
fix('Tempora/Pasc7-5 [Communio]',
    'Yo no os dejaré huérfanos: vendré otra vez a vosotros, aleluya: y se alegrará vuestro corazón, aleluya.')
fix('Tempora/Pasc7-5 [Secreta]',
    'Abrase, Señor, los sacrificios ofrecidos ante tus ojos aquel fuego divino que encendió por el Espíritu Santo los corazones de los discípulos de Cristo tu Hijo.')
fix('Tempora/Pent02-5 [Postcommunio]',
    'Llénennos, Señor Jesús, de un divino fervor tus santos Sacramentos, para que, habiendo gustado la suavidad de tu dulcísimo Corazón, aprendamos a despreciar las cosas terrenas y amar las celestiales.')
fix('Tempora/Quad1-4 [Postcommunio]',
    'Señor, con la liberalidad de tus dones, favorécenos con los auxilios temporales, y renuévanos con los eternos.')
fix('Tempora/Quad1-4 [Secreta]',
    'Suplicámoste, Señor, que nos salven más propiciamente estos sacrificios, que han sido establecidos con los ayunos medicinales.')
fix('Tempora/Quad5-3 [Offertorium]',
    'Líbrame, ¡oh Dios mío!, de mis enemigos; y sálvame, Señor, de los que se sublevan contra mí.')
fix('Tempora/Quad3-2 [Graduale]',
    'Purifícame, Señor, de mis pecados ocultos, y perdona a tu siervo los ajenos.',
    'Si ellos no me dominaren, entonces seré inocente, y quedaré limpio de un gran delito.')
fix('Sancti/03-19 [Secreta]',
    'Pagámoste, Señor, el débito de nuestro servicio, suplicándote humildemente que, por los ruegos del bienaventurado José, esposo de la Madre de tu Hijo Jesucristo, Señor nuestro, conserves en nosotros tus dones, puesto que te ofrecemos hostias de alabanza en su venerable festividad.')
fix('Sancti/07-25 [Postcommunio]',
    'Rogámoste, Señor, que nos ayudes por la intercesión de tu bienaventurado apóstol Santiago, en cuya solemnidad recibimos alegres tus Sacramentos.')
fix('Sancti/01-19o [Oratio]',
    'Dios, que para ilustrar a tu Iglesia te dignaste honrar al bienaventurado Canuto, rey, con la palma del martirio y con gloriosos milagros: concédenos propicio que, así como él fue imitador de la pasión del Señor, así nosotros, siguiendo sus pasos, merezcamos llegar a los gozos eternos.')
fix('Sancti/08-30o [Postcommunio]',
    'Repletos de los dones sagrados, te suplicamos, Señor, nos concedas permanecer siempre en acción de gracias, ayudados de la intercesión de tus Santos.')
fix('Sancti/09-21 [Offertorium]',
    'Pusiste, Señor, sobre su cabeza una corona de piedras preciosas: te pidió vida, y se la concediste, aleluya.')
fix('Sancti/10-04 [Oratio]',
    'Dios, que por los méritos de San Francisco fecundas a tu Iglesia con la producción de una nueva familia: concédenos que a su imitación despreciemos las cosas de la tierra y nos alegremos siempre con la participación de los dones celestiales.')
fix('Sancti/05-04 [Oratio]',
    'Dios, consuelo de los afligidos y salud de los que esperan en ti, que atendiste misericordioso a las piadosas lágrimas de la bienaventurada Mónica en la conversión de su hijo Agustín: concédenos por la intercesión de ambos que lloremos nuestros pecados y alcancemos el perdón de tu gracia.')
fix('Sancti/06-15 [Secreta]',
    'Señor, así como los dones ofrecidos en honor de tus santos testifican la gloria de tu divino poder, del mismo modo alcancen para nosotros el efecto de tu salvación.')
fix('Sancti/03-24 [Secreta]',
    'Sea acepto, Señor, en tu presencia el don de nuestro servicio y la oración del bienaventurado arcángel Gabriel, para que el que es venerado por nosotros en la tierra, sea nuestro abogado ante ti en los cielos.')
fix('Sancti/06-04 [Oratio]',
    'Dios, que condecoraste con el estudio de la oración y con el amor a la penitencia al bienaventurado Francisco, fundador de una nueva orden: concede a tus siervos que aprovechen de tal suerte en su imitación que, orando siempre y reduciendo el cuerpo a servidumbre, merezcan llegar a la gloria celestial.')
fix('Tempora/Pent19-0 [Offertorium]',
    'Si anduviere en medio de la tribulación, tú me darás vida, Señor, y extenderás tu mano contra el furor de mis enemigos, y me salvará tu diestra.')
fix('Tempora/Quad3-4 [Offertorium]',
    'Si anduviere en medio de la tribulación, tú me darás vida, Señor, y extenderás tu mano contra el furor de mis enemigos, y me salvará tu diestra.')
fix('Tempora/Pent02-0 [Oratio]',
    'Haced, Señor, que tengamos siempre a vuestro santo Nombre temor y amor a la vez: porque jamás priváis de vuestra dirección a los que establecéis en la solidez de vuestro amor.')
fix('Tempora/Quad1-3 [Secreta]',
    'Os ofrecemos, Señor, hostias de aplacamiento, para que, compasivo, nos perdonéis los pecados, y dirijáis nuestros corazones vacilantes.')
fix('Tempora/Quad6-4rm2 [Oratio]',
    'Dios, de quien recibió Judas la pena de su pecado, y el ladrón el premio de su confesión, haz que sintamos los efectos de tu propiciación, para que, así como nuestro Señor Jesucristo en su pasión dio a cada uno de entrambos la diferente recompensa que merecía, así a nosotros, destruido el yerro del hombre antiguo, nos conceda la gracia de su resurrección.')
fix('Tempora/Nat1-0 [Communio]',
    'Toma al Niño y a su Madre, y vete a la tierra de Israel, porque ya han muerto los que atentaban contra la vida del Niño.')
fix('Tempora/PentEpi6-0 [Oratio]',
    'Os rogamos, oh Dios omnipotente, que, meditando siempre lo que es razonable, cumplamos de palabra y de obra lo que os es agradable.')
fix('Sancti/06-24 [Secreta]',
    'Llenamos de presentes vuestros altares, Señor, solemnizando debidamente la Natividad de aquel que nos predijo la venida, y nos señaló la presencia del Salvador, nuestro Señor Jesucristo, vuestro Hijo.')
fix('Sancti/07-26 [Secreta]',
    'Os rogamos, Señor, que atendáis propicio a estos sacrificios que os presentamos, para que, por la intercesión de la bienaventurada Ana, madre de la Madre de vuestro Hijo Jesucristo nuestro Señor, nos aprovechen para aumento de nuestra devoción y de nuestra salud.')
fix('Sancti/12-08 [Oratio]',
    'Dios, que preparasteis una digna morada a vuestro Hijo en la Inmaculada Concepción de la Virgen: os suplicamos que, así como, previendo la muerte de vuestro Hijo, la preservasteis de toda mancha, hagáis también que por su intercesión lleguemos puros a Vos.')
fix('Sancti/07-02 [Oratio]',
    'Rogamos, Señor, derraméis los dones de vuestra gracia sobre vuestros siervos, para que la solemnidad de la Visitación de la bienaventurada Virgen aumente la paz de aquellos a quienes su virginal parto fue el principio de la salvación.')

# Read and right as found.
OK = [
 "Commune/C2a [Offertorium]",
 "Commune/C4 [Secreta]",
 "Commune/C4-1 [Postcommunio]",
 "Commune/C6 [Secreta]",
 "Commune/C8 [Secreta]",
 "Sancti/01-06 [Offertorium]",
 "Sancti/01-13 [Offertorium]",
 "Sancti/01-25r [Offertorium]",
 "Sancti/02-01 [Offertorium]",
 "Sancti/02-02 [Secreta]",
 "Sancti/02-02-quadp [Secreta]",
 "Sancti/02-24 [Secreta]",
 "Sancti/03-19 [Communio]",
 "Sancti/03-24 [Oratio]",
 "Sancti/05-02 [Postcommunio]",
 "Sancti/06-14 [Postcommunio]",
 "Sancti/06-23 [Offertorium]",
 "Sancti/06-24 [Communio]",
 "Sancti/06-28r [Offertorium]",
 "Sancti/06-30 [Offertorium]",
 "Sancti/07-14 [Postcommunio]",
 "Sancti/07-16 [Offertorium]",
 "Sancti/07-23cc [Secreta]",
 "Sancti/08-16 [Offertorium]",
 "Sancti/08-24 [Offertorium]",
 "Sancti/09-05 [Secreta]",
 "Sancti/09-12 [Oratio]",
 "Sancti/09-15 [Offertorium]",
 "Sancti/09-22 [Postcommunio]",
 "Sancti/10-18 [Offertorium]",
 "Sancti/11-30 [Offertorium]",
 "Sancti/12-03 [Oratio]",
 "Sancti/12-21 [Communio]",
 "Sancti/12-25m1 [Communio]",
 "Tempora/093-3 [Secreta]",
 "Tempora/093-6 [Secreta]",
 "Tempora/Epi1-0a [Secreta]",
 "Tempora/Epi2-0 [Offertorium]",
 "Tempora/Epi3-0 [Communio]",
 "Tempora/Epi3-0 [Secreta]",
 "Tempora/Epi4-0 [Communio]",
 "Tempora/Epi5-0 [Communio]",
 "Tempora/Epi6-0 [Communio]",
 "Tempora/Pasc4-0 [Offertorium]",
 "Tempora/Pasc7-0 [Communio]",
 "Tempora/Pent02-0 [Communio]",
 "Tempora/Pent02-0r [Communio]",
 "Tempora/Pent04-0 [Postcommunio]",
 "Tempora/Pent22-0 [Postcommunio]",
 "Tempora/PentEpi3-0 [Secreta]",
 "Tempora/Quad3-0 [Secreta]",
 "Tempora/Quad3-2 [Oratio]",
 "Tempora/Quad4-1 [Secreta]",
 "Tempora/Quad4-2 [Secreta]",
 "Tempora/Quadp2-0 [Secreta]",
 "Tempora/Quadp3-0 [Postcommunio]",
 "Tempora/Quadp3-3 [Communio]"
]

OK += ['Tempora/Quad5-0 [Offertorium]', 'Tempora/Nat2-0 [Communio]', 'Tempora/Quad1-0 [Oratio]', 'Sancti/07-25 [Offertorium]']

json.dump({"_note": __doc__.strip(), "wrong": WRONG, "fixed": FIX, "ok": OK},
          open("tools/data/translations/es.scans-review.json", "w", encoding="utf-8"),
          ensure_ascii=False, indent=1)
print(len(WRONG), "wrong,", len(FIX), "corrected,", len(OK), "right as found")
