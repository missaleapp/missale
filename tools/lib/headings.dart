/// The headings the Latin puts before a commemoration's prayer, saying
/// whose it is ("Pro Dominica", "Pro S. Anastasia"), in each translation,
/// for the blocks whose translation has none or leaves it in Latin (2026-11;
/// to be reviewed). By the Latin line, exactly as DO writes it; the
/// language's own table (`DoLanguage.fromLatin`) is tried first.
library;

const commemorationHeadings = <String, Map<String, String>>{
  'en': {
    'Pro Dominica infra Octavam Epiphaniæ':
        'For the Sunday within the Octave of the Epiphany',
    'Pro Dominica infra Octavam Epiphaniæ.':
        'For the Sunday within the Octave of the Epiphany.',
    'Pro Dominica': 'For the Sunday',
    'Pro Dominicam I post Pentecosten': 'For the First Sunday after Pentecost',
    'Pro Feria': 'For the Feria',
    'Pro fidei propagatione': 'For the Propagation of the Faith',
    'Pro Octava Ascensionis': 'For the Octave of the Ascension',
    'Pro Octava Ascensionis.': 'For the Octave of the Ascension.',
    'Pro Octava Nativitatis.': 'For the Octave of Christmas.',
    'Pro Octava sacratissimi Cordis Jesu':
        'For the Octave of the Most Sacred Heart of Jesus',
    'Pro Octava Ssmi Corporis Christi': 'For the Octave of Corpus Christi',
    'Pro Octava SSmi. Corporis Christi': 'For the Octave of Corpus Christi',
    'Pro Octavæ Patrocinii S. Joseph':
        'For the Octave of the Patronage of St. Joseph',
    'Pro Octavam Epiphaniæ': 'For the Octave of the Epiphany',
    'Pro rogationibus': 'For the Rogations',
    'Pro S. Anastasia': 'For St. Anastasia',
    'Pro S. Anastasiæ': 'For St. Anastasia',
    'Pro S. Paulo': 'For St. Paul',
    'Pro S. Petro': 'For St. Peter',
  },
  'pt': {
    'Pro Dominica infra Octavam Epiphaniæ':
        'Pelo Domingo dentro da Oitava da Epifania',
    'Pro Dominica infra Octavam Epiphaniæ.':
        'Pelo Domingo dentro da Oitava da Epifania.',
    'Pro Dominica': 'Pelo Domingo',
    'Pro Dominicam I post Pentecosten':
        'Pelo Primeiro Domingo depois de Pentecostes',
    'Pro Feria': 'Pela Féria',
    'Pro fidei propagatione': 'Pela propagação da fé',
    'Pro Octava Ascensionis': 'Pela Oitava da Ascensão',
    'Pro Octava Ascensionis.': 'Pela Oitava da Ascensão.',
    'Pro Octava Nativitatis.': 'Pela Oitava do Natal.',
    'Pro Octava sacratissimi Cordis Jesu':
        'Pela Oitava do Sagrado Coração de Jesus',
    'Pro Octava Ssmi Corporis Christi': 'Pela Oitava do Corpo de Deus',
    'Pro Octava SSmi. Corporis Christi': 'Pela Oitava do Corpo de Deus',
    'Pro Octavæ Patrocinii S. Joseph': 'Pela Oitava do Patrocínio de S. José',
    'Pro Octavam Epiphaniæ': 'Pela Oitava da Epifania',
    'Pro rogationibus': 'Pelas Rogações',
    'Pro S. Anastasia': 'Por S. Anastácia',
    'Pro S. Anastasiæ': 'Por S. Anastácia',
    'Pro S. Paulo': 'Por S. Paulo',
    'Pro S. Petro': 'Por S. Pedro',
  },
  'es': {
    'Pro Dominica infra Octavam Epiphaniæ':
        'Por el Domingo infraoctava de la Epifanía',
    'Pro Dominica infra Octavam Epiphaniæ.':
        'Por el Domingo infraoctava de la Epifanía.',
    'Pro Dominica': 'Por el Domingo',
    'Pro Dominicam I post Pentecosten':
        'Por el Domingo I después de Pentecostés',
    'Pro Feria': 'Por la Feria',
    'Pro fidei propagatione': 'Por la propagación de la fe',
    'Pro Octava Ascensionis': 'Por la Octava de la Ascensión',
    'Pro Octava Ascensionis.': 'Por la Octava de la Ascensión.',
    'Pro Octava Nativitatis.': 'Por la Octava de Navidad.',
    'Pro Octava sacratissimi Cordis Jesu':
        'Por la Octava del Sagrado Corazón de Jesús',
    'Pro Octava Ssmi Corporis Christi': 'Por la Octava del Corpus Christi',
    'Pro Octava SSmi. Corporis Christi': 'Por la Octava del Corpus Christi',
    'Pro Octavæ Patrocinii S. Joseph':
        'Por la Octava del Patrocinio de San José',
    'Pro Octavam Epiphaniæ': 'Por la Octava de la Epifanía',
    'Pro rogationibus': 'Por las Rogativas',
    'Pro S. Anastasia': 'Por Santa Anastasia',
    'Pro S. Anastasiæ': 'Por Santa Anastasia',
    'Pro S. Paulo': 'Por San Pablo',
    'Pro S. Petro': 'Por San Pedro',
  },
  'fr': {
    'Pro Dominica infra Octavam Epiphaniæ':
        'Pour le dimanche dans l’octave de l’Épiphanie',
    'Pro Dominica infra Octavam Epiphaniæ.':
        'Pour le dimanche dans l’octave de l’Épiphanie.',
    'Pro Dominica': 'Pour le dimanche',
    'Pro Dominicam I post Pentecosten':
        'Pour le premier dimanche après la Pentecôte',
    'Pro Feria': 'Pour la férie',
    'Pro fidei propagatione': 'Pour la propagation de la foi',
    'Pro Octava Ascensionis': 'Pour l’octave de l’Ascension',
    'Pro Octava Ascensionis.': 'Pour l’octave de l’Ascension.',
    'Pro Octava Nativitatis.': 'Pour l’octave de Noël.',
    'Pro Octava sacratissimi Cordis Jesu':
        'Pour l’octave du Sacré-Cœur de Jésus',
    'Pro Octava Ssmi Corporis Christi': 'Pour l’octave de la Fête-Dieu',
    'Pro Octava SSmi. Corporis Christi': 'Pour l’octave de la Fête-Dieu',
    'Pro Octavæ Patrocinii S. Joseph':
        'Pour l’octave du Patronage de saint Joseph',
    'Pro Octavam Epiphaniæ': 'Pour l’octave de l’Épiphanie',
    'Pro rogationibus': 'Pour les Rogations',
    'Pro S. Anastasia': 'Pour sainte Anastasie',
    'Pro S. Anastasiæ': 'Pour sainte Anastasie',
    'Pro S. Paulo': 'Pour saint Paul',
    'Pro S. Petro': 'Pour saint Pierre',
  },
  'de': {
    'Pro Dominica infra Octavam Epiphaniæ':
        'Für den Sonntag in der Oktav der Erscheinung des Herrn',
    'Pro Dominica infra Octavam Epiphaniæ.':
        'Für den Sonntag in der Oktav der Erscheinung des Herrn.',
    'Pro Dominica': 'Für den Sonntag',
    'Pro Dominicam I post Pentecosten': 'Für den ersten Sonntag nach Pfingsten',
    'Pro Feria': 'Für den Wochentag',
    'Pro fidei propagatione': 'Für die Ausbreitung des Glaubens',
    'Pro Octava Ascensionis': 'Für die Oktav von Christi Himmelfahrt',
    'Pro Octava Ascensionis.': 'Für die Oktav von Christi Himmelfahrt.',
    'Pro Octava Nativitatis.': 'Für die Oktav von Weihnachten.',
    'Pro Octava sacratissimi Cordis Jesu':
        'Für die Oktav des heiligsten Herzens Jesu',
    'Pro Octava Ssmi Corporis Christi': 'Für die Oktav von Fronleichnam',
    'Pro Octava SSmi. Corporis Christi': 'Für die Oktav von Fronleichnam',
    'Pro Octavæ Patrocinii S. Joseph':
        'Für die Oktav des Schutzfestes des heiligen Joseph',
    'Pro Octavam Epiphaniæ': 'Für die Oktav der Erscheinung des Herrn',
    'Pro rogationibus': 'Für die Bittage',
    'Pro S. Anastasia': 'Für die heilige Anastasia',
    'Pro S. Anastasiæ': 'Für die heilige Anastasia',
    'Pro S. Paulo': 'Für den heiligen Paulus',
    'Pro S. Petro': 'Für den heiligen Petrus',
  },
};
