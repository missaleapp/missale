/// The title of a day's Mass in each translation, made from DO's Latin
/// `[Officium]` where the translation's file has none or copies the Latin:
/// by rule for the seasons (ferias, Sundays, Ember days, octaves), from
/// [_feasts] for the named feasts, and for the Saints from their names
/// ([_saints]) and the titles the Latin gives them (Bishop, Martyr...).
library;

const _langs = ['en', 'pt', 'es', 'fr', 'de'];

/// The title of the Mass whose Latin title is [latin], in [lang]; null when
/// no rule knows it.
String? dayTitle(String latin, String lang) {
  final i = _langs.indexOf(lang);
  if (i < 0) return null;
  final t = _normal(latin);
  if (_feasts[t] case final f?) return f.split('|')[i];
  return _season(t, i) ?? _saint(t, i);
}

/// DO's title without its weeks of the Office ("II. Augusti"), its
/// misprints and spacing.
String _normal(String s) => s
    .replaceAll(
      RegExp(r'\s+[IVX]+\.\s*(Augusti|Septembris|Octobris|Novembris)\s*$'),
      '',
    )
    .replaceAll('Epiiphaniam', 'Epiphaniam')
    .replaceAll('Quadrageismæ', 'Quadragesimæ')
    .replaceAll('Quatuor', 'Quattuor')
    .replaceAll('Quattuor temporum', 'Quattuor Temporum')
    .replaceAll('Paschae', 'Paschæ')
    .replaceAll('Post Pentecosten', 'post Pentecosten')
    .replaceAll('Post Pascha', 'post Pascha')
    .replaceAll('Post Epiphaniam', 'post Epiphaniam')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

// -- the seasons ------------------------------------------------------------

const _romans = {
  'I': 1,
  'II': 2,
  'III': 3,
  'IV': 4,
  'V': 5,
  'VI': 6,
  'VII': 7,
  'VIII': 8,
  'IX': 9,
  'X': 10,
  'XI': 11,
  'XII': 12,
  'XIII': 13,
  'XIV': 14,
  'XV': 15,
  'XVI': 16,
  'XVII': 17,
  'XVIII': 18,
  'XIX': 19,
  'XX': 20,
  'XXI': 21,
  'XXII': 22,
  'XXIII': 23,
  'XXIV': 24,
};

const _ordinalWords = {
  'prima': 1,
  'secunda': 2,
  'tertia': 3,
  'quarta': 4,
  'quinta': 5,
  'sexta': 6,
  'septima': 7,
  'octava': 8,
  'nona': 9,
  'decima': 10,
  'undecima': 11,
  'duodecima': 12,
};

int? _number(String s) =>
    _romans[s] ?? _ordinalWords[s.toLowerCase()] ?? int.tryParse(s);

/// Monday (2) to Saturday (7), as DO counts the ferias.
const _weekdays = [
  ['Monday', 'Segunda-feira', 'Lunes', 'Lundi', 'Montag'],
  ['Tuesday', 'Terça-feira', 'Martes', 'Mardi', 'Dienstag'],
  ['Wednesday', 'Quarta-feira', 'Miércoles', 'Mercredi', 'Mittwoch'],
  ['Thursday', 'Quinta-feira', 'Jueves', 'Jeudi', 'Donnerstag'],
  ['Friday', 'Sexta-feira', 'Viernes', 'Vendredi', 'Freitag'],
  ['Saturday', 'Sábado', 'Sábado', 'Samedi', 'Samstag'],
];

String _weekday(int n, int i) => _weekdays[n - 2][i];

const _enOrdinals = [
  '',
  'First',
  'Second',
  'Third',
  'Fourth',
  'Fifth',
  'Sixth',
  'Seventh',
  'Eighth',
  'Ninth',
  'Tenth',
  'Eleventh',
  'Twelfth',
  'Thirteenth',
  'Fourteenth',
  'Fifteenth',
  'Sixteenth',
  'Seventeenth',
  'Eighteenth',
  'Nineteenth',
  'Twentieth',
  'Twenty-first',
  'Twenty-second',
  'Twenty-third',
  'Twenty-fourth',
];

String _roman(int n) => _romans.entries.firstWhere((e) => e.value == n).key;

/// The seasons: how each language says "of Advent" after a Sunday and
/// after a week (German: a Sunday "im Advent", a week "im Advent").
const _seasons = {
  'Adventus': [
    'of Advent',
    'do Advento',
    'de Adviento',
    'de l’Avent',
    'im Advent',
  ],
  'in Adventu': [
    'of Advent',
    'do Advento',
    'de Adviento',
    'de l’Avent',
    'im Advent',
  ],
  'post Epiphaniam': [
    'after Epiphany',
    'depois da Epifania',
    'después de Epifanía',
    'après l’Épiphanie',
    'nach Epiphanie',
  ],
  'quæ superfuit post Epiphaniam': [
    'after Epiphany',
    'depois da Epifania',
    'después de Epifanía',
    'après l’Épiphanie',
    'nach Epiphanie',
  ],
  'in Quadragesima': [
    'of Lent',
    'da Quaresma',
    'de Cuaresma',
    'de Carême',
    'der Fastenzeit',
  ],
  'post Pascha': [
    'after Easter',
    'depois da Páscoa',
    'después de Pascua',
    'après Pâques',
    'nach Ostern',
  ],
  'post Octavam Paschæ': [
    'after Easter',
    'depois da Páscoa',
    'después de Pascua',
    'après Pâques',
    'nach Ostern',
  ],
  'post Pentecosten': [
    'after Pentecost',
    'depois de Pentecostes',
    'después de Pentecostés',
    'après la Pentecôte',
    'nach Pfingsten',
  ],
  'post Octavam Pentecostes': [
    'after Pentecost',
    'depois de Pentecostes',
    'después de Pentecostés',
    'après la Pentecôte',
    'nach Pfingsten',
  ],
};

/// The Sundays after Epiphany taken up again before Advent.
const _resumed = [
  ' (resumed)',
  ' (retomado)',
  ' (reanudado)',
  ' (reporté)',
  ' (nachgeholt)',
];

String _sunday(int n, String season, int i, {bool resumed = false}) {
  final s = _seasons[season]![i];
  final title = switch (i) {
    0 => '${_enOrdinals[n]} Sunday $s',
    1 => '$nº Domingo $s',
    2 => 'Domingo ${_roman(n)} $s',
    3 => '${n == 1 ? '1er' : '${n}e'} dimanche $s',
    _ => '$n. Sonntag $s',
  };
  return resumed ? '$title${_resumed[i]}' : title;
}

String _weekOf(int day, int n, String season, int i, {bool resumed = false}) {
  final s = _seasons[season]![i];
  final w = _weekday(day, i);
  final title = switch (i) {
    0 => '$w of the ${_enOrdinals[n]} Week $s',
    1 => '$w da $nª Semana $s',
    2 => '$w de la Semana ${_roman(n)} $s',
    3 => '$w de la ${n == 1 ? '1re' : '${n}e'} semaine $s',
    _ => '$w der $n. Woche $s',
  };
  return resumed ? '$title${_resumed[i]}' : title;
}

/// "Ember Wednesday of September" and the like.
const _emberSeasons = {
  'Septembris': [
    'of September',
    'de Setembro',
    'de Septiembre',
    'de septembre',
    'im September',
  ],
  'Pentecostes': [
    'of Pentecost',
    'de Pentecostes',
    'de Pentecostés',
    'de la Pentecôte',
    'der Pfingstoktav',
  ],
  'Quadragesimæ': [
    'of Lent',
    'da Quaresma',
    'de Cuaresma',
    'de Carême',
    'der Fastenzeit',
  ],
  'in Adventu': [
    'of Advent',
    'do Advento',
    'de Adviento',
    'de l’Avent',
    'im Advent',
  ],
  '': ['', '', '', '', ''],
};

String _ember(int day, String season, int i) {
  final s = _emberSeasons[season]![i];
  final w = _weekday(day, i);
  final title = switch (i) {
    0 => 'Ember $w $s',
    1 => '$w das Têmporas $s',
    2 => '$w de Témporas $s',
    3 => '$w des Quatre-Temps $s',
    _ => 'Quatember${w.toLowerCase()} $s',
  };
  return title.trim();
}

/// After a feast or a Sunday of the pre-Lenten season.
const _after = {
  'Septuagesimæ': [
    'after Septuagesima',
    'depois da Septuagésima',
    'después de Septuagésima',
    'après la Septuagésime',
    'nach Septuagesima',
  ],
  'Sexagesimæ': [
    'after Sexagesima',
    'depois da Sexagésima',
    'después de Sexagésima',
    'après la Sexagésime',
    'nach Sexagesima',
  ],
  'Quinquagesimæ': [
    'after Quinquagesima',
    'depois da Quinquagésima',
    'después de Quincuagésima',
    'après la Quinquagésime',
    'nach Quinquagesima',
  ],
  'Ascensionem': [
    'after the Ascension',
    'depois da Ascensão',
    'después de la Ascensión',
    'après l’Ascension',
    'nach Christi Himmelfahrt',
  ],
  'Cineres': [
    'after Ash Wednesday',
    'depois das Cinzas',
    'después de Ceniza',
    'après les Cendres',
    'nach Aschermittwoch',
  ],
};

const _octaves = {
  'Paschæ': [
    'in the Octave of Easter',
    'da Oitava da Páscoa',
    'de la Octava de Pascua',
    'dans l’octave de Pâques',
    'in der Osteroktav',
  ],
  'Pentecostes': [
    'in the Octave of Pentecost',
    'da Oitava de Pentecostes',
    'de la Octava de Pentecostés',
    'dans l’octave de la Pentecôte',
    'in der Pfingstoktav',
  ],
};

const _months = {
  'Januarii': ['January', 'janeiro', 'enero', 'janvier', 'Januar'],
};

String? _season(String t, int i) {
  RegExpMatch? m;
  String w(String day) => _weekday(_number(day)!, i);
  // Sundays.
  if ((m = RegExp(
        r'^Dominica ([IVX]+) et ultima post Pentecosten$',
      ).firstMatch(t)) !=
      null) {
    return [
      'Last Sunday after Pentecost',
      'Último Domingo depois de Pentecostes',
      'Último Domingo después de Pentecostés',
      'Dernier dimanche après la Pentecôte',
      'Letzter Sonntag nach Pfingsten',
    ][i];
  }
  if ((m = RegExp(
        r'^Dominica ([IVX]+) (Adventus|post Epiphaniam|quæ superfuit post Epiphaniam|in Quadragesima|post Pascha|post Pentecosten)$',
      ).firstMatch(t)) !=
      null) {
    return _sunday(
      _number(m![1]!)!,
      m[2]!,
      i,
      resumed: m[2]!.startsWith('quæ'),
    );
  }
  // Ferias of a numbered week.
  if ((m = RegExp(
        r'^Feria (\w+) infra Hebdomadam ([IVX]+) (Adventus|post Epiphaniam|quæ superfuit post Epiphaniam|in Quadragesima|post Octavam Paschæ|post Octavam Pentecostes)$',
      ).firstMatch(t)) !=
      null) {
    return _weekOf(
      _number(m![1]!)!,
      _number(m[2]!)!,
      m[3]!,
      i,
      resumed: m[3]!.startsWith('quæ'),
    );
  }
  if ((m = RegExp(
        r'^Sabbato infra Hebdomadam ([IVX]+) (Adventus|in Quadragesima|post Epiphaniam|post Octavam Pentecostes)$',
      ).firstMatch(t)) !=
      null) {
    return _weekOf(7, _number(m![1]!)!, m[2]!, i);
  }
  // Ember days.
  if ((m = RegExp(
        r'^Feria (\w+) Quattuor Temporum ?(Septembris|Pentecostes|Quadragesimæ|in Adventu|)$',
      ).firstMatch(t)) !=
      null) {
    return _ember(_number(m![1]!)!, m[2]!, i);
  }
  if ((m = RegExp(
        r'^Sabbato Quattuor Temporum ?(Septembris|Pentecostes|Quadragesimæ|in Adventu|)$',
      ).firstMatch(t)) !=
      null) {
    return _ember(7, m![1]!, i);
  }
  // After a Sunday or a feast.
  if ((m = RegExp(
        r'^Feria (\w+) (?:infra Hebdomadam |post )(Septuagesimæ|Sexagesimæ|Quinquagesimæ|Ascensionem|Cineres)$',
      ).firstMatch(t)) !=
      null) {
    return '${w(m![1]!)} ${_after[m[2]!]![i]}';
  }
  if ((m = RegExp(
        r'^Feria (\w+) infra Hebdomadam post Ascensionem$',
      ).firstMatch(t)) !=
      null) {
    return '${w(m![1]!)} ${_after['Ascensionem']![i]}';
  }
  if (t == 'Sabbato post Cineres') {
    return '${_weekday(7, i)} ${_after['Cineres']![i]}';
  }
  if ((m = RegExp(
        r'^(?:Feria (\w+)|Sabbato) infra Hebdomadam Passionis$',
      ).firstMatch(t)) !=
      null) {
    final day = m![1] == null ? _weekday(7, i) : w(m[1]!);
    return [
      '$day of Passion Week',
      '$day da Semana da Paixão',
      '$day de la Semana de Pasión',
      '$day de la semaine de la Passion',
      '$day der Passionswoche',
    ][i];
  }
  if ((m = RegExp(r'^Feria (\w+) Hebdomadæ Sanctæ$').firstMatch(t)) != null) {
    final day = w(m![1]!);
    return [
      '$day of Holy Week',
      '$day Santa',
      '$day Santo',
      '$day saint',
      '$day der Karwoche',
    ][i];
  }
  if ((m = RegExp(r'^Feria (\w+) in Rogationibus$').firstMatch(t)) != null) {
    final day = w(m![1]!);
    return [
      'Rogation $day',
      '$day das Rogações',
      '$day de Rogativas',
      '$day des Rogations',
      'Bitt${day.toLowerCase()}',
    ][i];
  }
  // The octaves.
  if ((m = RegExp(
        r'^Die (\w+) infra octavam (Paschæ|Pentecostes)$',
        caseSensitive: false,
      ).firstMatch(t)) !=
      null) {
    return '${w(m![1]!)} ${_octaves[m[2]![0].toUpperCase() + m[2]!.substring(1)]![i]}';
  }
  if ((m = RegExp(r'^Diei? (\w+) infra Octavam Nativitatis$').firstMatch(t)) !=
      null) {
    final n = _number(m![1]!)!;
    return [
      '${_enOrdinals[n]} Day in the Octave of Christmas',
      '$nº Dia da Oitava do Natal',
      'Día ${_roman(n)} de la Octava de Navidad',
      '${n}e jour dans l’octave de Noël',
      '$n. Tag der Weihnachtsoktav',
    ][i];
  }
  if ((m = RegExp(r'^Die (\w+) Januarii$').firstMatch(t)) != null) {
    final n = _number(m![1]!)!;
    final month = _months['Januarii']![i];
    return [
      '$month $n',
      '$n de $month',
      '$n de $month',
      '$n $month',
      '$n. $month',
    ][i];
  }
  return null;
}

// -- the Saints ---------------------------------------------------------------

/// The Saint's title, from the Latin's words: (pattern, singular,
/// plural) in each language; [_feminine] the singular for a woman.
const _titles = [
  (
    r'Summorum Pontificum|Papæ',
    ['Pope', 'Papa', 'Papa', 'pape', 'Papst'],
    ['Popes', 'Papas', 'Papas', 'papes', 'Päpste'],
  ),
  (
    r'Episcopi|Episc\.|Pont\.',
    ['Bishop', 'Bispo', 'Obispo', 'évêque', 'Bischof'],
    ['Bishops', 'Bispos', 'Obispos', 'évêques', 'Bischöfe'],
  ),
  (
    r'Abbatis',
    ['Abbot', 'Abade', 'Abad', 'abbé', 'Abt'],
    ['Abbots', 'Abades', 'Abades', 'abbés', 'Äbte'],
  ),
  (
    r'Apostoli|Apostolorum',
    ['Apostle', 'Apóstolo', 'Apóstol', 'apôtre', 'Apostel'],
    ['Apostles', 'Apóstolos', 'Apóstoles', 'apôtres', 'Apostel'],
  ),
  (
    r'Evangelistæ',
    ['Evangelist', 'Evangelista', 'Evangelista', 'évangéliste', 'Evangelist'],
    [
      'Evangelists',
      'Evangelistas',
      'Evangelistas',
      'évangélistes',
      'Evangelisten',
    ],
  ),
  (
    r'Confessoris|Conf\.',
    ['Confessor', 'Confessor', 'Confesor', 'confesseur', 'Bekenner'],
    ['Confessors', 'Confessores', 'Confesores', 'confesseurs', 'Bekenner'],
  ),
  (
    r'Virginis|Virginum|Virg\.',
    ['Virgin', 'Virgem', 'Virgen', 'vierge', 'Jungfrau'],
    ['Virgins', 'Virgens', 'Vírgenes', 'vierges', 'Jungfrauen'],
  ),
  (
    r'Martyris|Martyrum|Mart\.',
    ['Martyr', 'Mártir', 'Mártir', 'martyr', 'Märtyrer'],
    ['Martyrs', 'Mártires', 'Mártires', 'martyrs', 'Märtyrer'],
  ),
  (
    r'Viduæ',
    ['Widow', 'Viúva', 'Viuda', 'veuve', 'Witwe'],
    ['Widows', 'Viúvas', 'Viudas', 'veuves', 'Witwen'],
  ),
  (
    r'Ecclesiæ Doctoris|Eccles\. Doct\.',
    [
      'Doctor of the Church',
      'Doutor da Igreja',
      'Doctor de la Iglesia',
      'docteur de l’Église',
      'Kirchenlehrer',
    ],
    [
      'Doctors of the Church',
      'Doutores da Igreja',
      'Doctores de la Iglesia',
      'docteurs de l’Église',
      'Kirchenlehrer',
    ],
  ),
];

/// A woman's form where it differs (Martyr: "martyre", "Märtyrin").
const _feminine = {'martyr': 'martyre', 'Märtyrer': 'Märtyrin'};

const _and = [' and ', ' e ', ' y ', ' et ', ' und '];

String? _saint(String t, int i) {
  final m = RegExp(r'^(S\.|Ss\.|SS\.) ').firstMatch(t);
  if (m == null) return null;
  final name = _saints[t];
  if (name == null) return null;
  final names = name.split('|');
  if (names.length != 5) return null;
  final plural = m[1] != 'S.';
  final woman =
      RegExp(r'Virginis|Viduæ|Virginum|Virg\.').hasMatch(t) && !plural;
  // The titles in the Latin's order.
  final found = <(int, String)>[];
  for (final (pattern, one, many) in _titles) {
    final at = RegExp(pattern).firstMatch(t);
    if (at == null) continue;
    var word = (plural ? many : one)[i];
    if (woman) word = _feminine[word] ?? word;
    found.add((at.start, word));
  }
  found.sort((a, b) => a.$1.compareTo(b.$1));
  final words = [for (final (_, w) in found) w];
  final titles = switch (words.length) {
    0 => '',
    1 => words.single,
    _ => '${words.take(words.length - 1).join(', ')}${_and[i]}${words.last}',
  };
  final who = names[i];
  final prefix = switch (i) {
    0 => plural ? 'Sts.' : 'St.',
    1 => plural ? 'Ss.' : (woman || _female(who) ? 'Sta.' : 'S.'),
    2 =>
      plural
          ? 'Santos'
          : woman || _female(who)
          ? 'Santa'
          : RegExp(r'^(Tomás|Domingo|Toribio|Tomé)').hasMatch(who)
          ? 'Santo'
          : 'San',
    3 => plural ? 'Saints' : (woman || _female(who) ? 'Sainte' : 'Saint'),
    _ => plural ? 'Hll.' : 'Hl.',
  };
  return titles.isEmpty ? '$prefix $who' : '$prefix $who, $titles';
}

/// Women the Latin's titles do not mark (Martyrs, Penitents): their names.
bool _female(String name) => RegExp(
  r'^(Agat|Águeda|Agathe|Inês|Inés|Agnès|Agnes|Martina|Martine|Cecília|Cecilia|Cécile|Luzia|Lucía|Lucie|Lucia|Lucy|Bibiana|Bibiane|Catarina|Catalina|Catherine|Katharina|Perpetua|Perpétua)',
).hasMatch(name);

/// The Saints' names in each language ("en|pt|es|fr|de"), by DO's Latin
/// title.
const _saints = {
  'S. Agathæ Virginis et Martyris': 'Agatha|Águeda|Águeda|Agathe|Agatha',
  'S. Agnetis Virginis et Martyris': 'Agnes|Inês|Inés|Agnès|Agnes',
  'S. Alberti Magni Episcopi Confessoris et Ecclesiæ Doctoris':
      'Albert the Great|Alberto Magno|Alberto Magno|Albert le Grand|Albert der Große',
  'S. Alfonsi Mariæ de Ligorio Episc. Conf. et Eccles. Doct.':
      'Alphonsus Mary de Liguori|Afonso Maria de Ligório|Alfonso María de Ligorio|Alphonse-Marie de Liguori|Alfons Maria von Liguori',
  'S. Aloisii Gonzagæ Confessoris':
      'Aloysius Gonzaga|Luís Gonzaga|Luis Gonzaga|Louis de Gonzague|Aloisius von Gonzaga',
  'S. Ambrosii Episcopi Confessoris et Ecclesiæ Doctoris':
      'Ambrose|Ambrósio|Ambrosio|Ambroise|Ambrosius',
  'S. Andreæ Apostoli': 'Andrew|André|Andrés|André|Andreas',
  'S. Andreæ Avellini Confessoris':
      'Andrew Avellino|André Avelino|Andrés Avelino|André Avellin|Andreas Avellino',
  'S. Andreæ Corsini Episcopi et Confessoris':
      'Andrew Corsini|André Corsini|Andrés Corsino|André Corsini|Andreas Corsini',
  'S. Angelæ Mericiæ Virginis':
      'Angela Merici|Ângela Merici|Ángela Merici|Angèle Merici|Angela Merici',
  'S. Anselmi Episcopi Confessoris et Ecclesiæ Doctoris':
      'Anselm|Anselmo|Anselmo|Anselme|Anselm',
  'S. Antonii Abbatis': 'Anthony|Antão|Antonio|Antoine|Antonius',
  'S. Antonii de Padua Confessoris et Ecclesiæ Doctoris':
      'Anthony of Padua|Antônio de Pádua|Antonio de Padua|Antoine de Padoue|Antonius von Padua',
  'S. Antonii Mariæ Claret Episcopi et Confessoris':
      'Anthony Mary Claret|Antônio Maria Claret|Antonio María Claret|Antoine-Marie Claret|Antonius Maria Claret',
  'S. Antonii Mariæ Zaccaria Confessoris':
      'Anthony Mary Zaccaria|Antônio Maria Zaccaria|Antonio María Zaccaria|Antoine-Marie Zaccaria|Antonius Maria Zaccaria',
  'S. Antonini Episcopi et Confessoris':
      'Antoninus|Antonino|Antonino|Antonin|Antoninus',
  'S. Apollinaris Episcopi et Martyris':
      'Apollinaris|Apolinário|Apolinar|Apollinaire|Apollinaris',
  'S. Athanasii Episcopi Confessoris et Ecclesiæ Doctoris':
      'Athanasius|Atanásio|Atanasio|Athanase|Athanasius',
  'S. Augustini Episcopi et Confessoris':
      'Augustine|Agostinho|Agustín|Augustin|Augustinus',
  'S. Augustini Episcopi et Confessoris et Ecclesiæ Doctoris':
      'Augustine|Agostinho|Agustín|Augustin|Augustinus',
  'S. Barnabæ Apostoli': 'Barnabas|Barnabé|Bernabé|Barnabé|Barnabas',
  'S. Bartholomæi Apostoli':
      'Bartholomew|Bartolomeu|Bartolomé|Barthélemy|Bartholomäus',
  'S. Basilii Magni Confessoris et Ecclesiæ Doctoris':
      'Basil the Great|Basílio Magno|Basilio Magno|Basile le Grand|Basilius der Große',
  'S. Bedæ Venerabilis Confessoris et Ecclesiæ Doctoris':
      'Bede the Venerable|Beda, o Venerável|Beda el Venerable|Bède le Vénérable|Beda der Ehrwürdige',
  'S. Bernardi Abbatis et Ecclesiæ Doctoris':
      'Bernard|Bernardo|Bernardo|Bernard|Bernhard',
  'S. Bernardini Senensis Confessoris':
      'Bernardine of Siena|Bernardino de Sena|Bernardino de Siena|Bernardin de Sienne|Bernhardin von Siena',
  'S. Bibianæ Virginis et Martyris': 'Bibiana|Bibiana|Bibiana|Bibiane|Bibiana',
  'S. Birgittæ Viduæ': 'Bridget|Brígida|Brígida|Brigitte|Birgitta',
  'S. Bonaventuræ Episcopi Confessoris et Ecclesiæ Doctoris':
      'Bonaventure|Boaventura|Buenaventura|Bonaventure|Bonaventura',
  'S. Bonifatii Episcopi et Martyris':
      'Boniface|Bonifácio|Bonifacio|Boniface|Bonifatius',
  'S. Brunonis Confessoris': 'Bruno|Bruno|Bruno|Bruno|Bruno',
  'S. Cæciliæ Virginis et Martyris': 'Cecilia|Cecília|Cecilia|Cécile|Cäcilia',
  'S. Cajetani Confessoris': 'Cajetan|Caetano|Cayetano|Gaëtan|Kajetan',
  'S. Callisti Papæ et Martyris': 'Callistus|Calisto|Calixto|Calixte|Kallistus',
  'S. Camilli de Lellis Confessoris':
      'Camillus de Lellis|Camilo de Lellis|Camilo de Lelis|Camille de Lellis|Kamillus von Lellis',
  'S. Caroli Episcopi et Confessoris':
      'Charles Borromeo|Carlos Borromeu|Carlos Borromeo|Charles Borromée|Karl Borromäus',
  'S. Casimiri Confessoris': 'Casimir|Casimiro|Casimiro|Casimir|Kasimir',
  'S. Catharinæ Senensis Virginis':
      'Catherine of Siena|Catarina de Sena|Catalina de Siena|Catherine de Sienne|Katharina von Siena',
  'S. Catharinæ Virginis et Martyris':
      'Catherine|Catarina|Catalina|Catherine|Katharina',
  'S. Claræ Virginis': 'Clare|Clara|Clara|Claire|Klara',
  'S. Clementis Papæ et Martyris': 'Clement|Clemente|Clemente|Clément|Klemens',
  'S. Cyrilli Episc. Alexandrini Confessoris et Ecclesiæ Doctoris':
      'Cyril of Alexandria|Cirilo de Alexandria|Cirilo de Alejandría|Cyrille d’Alexandrie|Cyrill von Alexandrien',
  'S. Damasi Papæ et Confessoris': 'Damasus|Dâmaso|Dámaso|Damase|Damasus',
  'S. Didaci Confessoris': 'Didacus|Diogo|Diego|Didace|Didakus',
  'S. Dominici Confessoris': 'Dominic|Domingos|Domingo|Dominique|Dominikus',
  'S. Elisabeth Viduæ':
      'Elizabeth of Hungary|Isabel da Hungria|Isabel de Hungría|Élisabeth de Hongrie|Elisabeth von Thüringen',
  'S. Ephræm Syri Confessoris et Ecclesiæ Doctoris':
      'Ephrem the Syrian|Efrém, o Sírio|Efrén el Sirio|Éphrem le Syrien|Ephräm der Syrer',
  'S. Eusebii Episcopi et Martyris': 'Eusebius|Eusébio|Eusebio|Eusèbe|Eusebius',
  'S. Felicis de Valois Confessoris':
      'Felix of Valois|Félix de Valois|Félix de Valois|Félix de Valois|Felix von Valois',
  'S. Fidelis de Sigmaringa Martyris':
      'Fidelis of Sigmaringen|Fiel de Sigmaringa|Fidel de Sigmaringa|Fidèle de Sigmaringen|Fidelis von Sigmaringen',
  'S. Franciscæ Romanæ Viduæ':
      'Frances of Rome|Francisca Romana|Francisca Romana|Françoise Romaine|Franziska von Rom',
  'S. Francisci Borgiæ Confessoris':
      'Francis Borgia|Francisco de Borja|Francisco de Borja|François Borgia|Franz von Borja',
  'S. Francisci Caracciolo Confessoris':
      'Francis Caracciolo|Francisco Caracciolo|Francisco Caracciolo|François Caracciolo|Franz Caracciolo',
  'S. Francisci Confessoris':
      'Francis of Assisi|Francisco de Assis|Francisco de Asís|François d’Assise|Franz von Assisi',
  'S. Francisci de Paula Confessoris':
      'Francis of Paola|Francisco de Paula|Francisco de Paula|François de Paule|Franz von Paola',
  'S. Francisci Salesii Episcopi Confessoris et Ecclesiæ Doctoris':
      'Francis de Sales|Francisco de Sales|Francisco de Sales|François de Sales|Franz von Sales',
  'S. Francisci Xaverii Confessoris':
      'Francis Xavier|Francisco Xavier|Francisco Javier|François Xavier|Franz Xaver',
  'S. Gabrielis a Virgine Perdolente Confessoris':
      'Gabriel of Our Lady of Sorrows|Gabriel de Nossa Senhora das Dores|Gabriel de la Dolorosa|Gabriel de l’Addolorata|Gabriel von der schmerzhaften Mutter',
  'S. Gertrudis Virginis': 'Gertrude|Gertrudes|Gertrudis|Gertrude|Gertrud',
  'S. Gregorii Barbadici Episcopi et Confessoris':
      'Gregory Barbarigo|Gregório Barbarigo|Gregorio Barbarigo|Grégoire Barbarigo|Gregor Barbarigo',
  'S. Gregorii Nazianzeni Episcopi Confessoris et Ecclesiæ Doctoris':
      'Gregory Nazianzen|Gregório Nazianzeno|Gregorio Nacianceno|Grégoire de Nazianze|Gregor von Nazianz',
  'S. Gregorii Thaumaturgi Episcopi et Confessoris':
      'Gregory the Wonderworker|Gregório Taumaturgo|Gregorio Taumaturgo|Grégoire le Thaumaturge|Gregor der Wundertäter',
  'S. Gregorii VII Papæ et Confessoris':
      'Gregory VII|Gregório VII|Gregorio VII|Grégoire VII|Gregor VII.',
  'S. Gulielmi Abbatis': 'William|Guilherme|Guillermo|Guillaume|Wilhelm',
  'S. Hedwigis Viduæ': 'Hedwig|Edviges|Eduvigis|Edwige|Hedwig',
  'S. Hermenegildi Martyris':
      'Hermenegild|Hermenegildo|Hermenegildo|Herménégilde|Hermenegild',
  'S. Hieronymi Æmiliani Confessoris':
      'Jerome Emiliani|Jerônimo Emiliani|Jerónimo Emiliani|Jérôme Émilien|Hieronymus Ämiliani',
  'S. Hieronymi Presbyteris Confessoris et Ecclesiæ Doctoris':
      'Jerome, Priest|Jerônimo, Presbítero|Jerónimo, Presbítero|Jérôme, prêtre|Hieronymus, Priester',
  'S. Hilarii Episcopi Confessoris Ecclesiæ Doctoris':
      'Hilary|Hilário|Hilario|Hilaire|Hilarius',
  'S. Hyacinthi Confessoris': 'Hyacinth|Jacinto|Jacinto|Hyacinthe|Hyazinth',
  'S. Ignatii Confessoris':
      'Ignatius of Loyola|Inácio de Loyola|Ignacio de Loyola|Ignace de Loyola|Ignatius von Loyola',
  'S. Ignatii Episcopi et Martyris':
      'Ignatius of Antioch|Inácio de Antioquia|Ignacio de Antioquía|Ignace d’Antioche|Ignatius von Antiochien',
  'S. Irenæi Episcopi et Martyris': 'Irenaeus|Irineu|Ireneo|Irénée|Irenäus',
  'S. Isidori Episcopi Confessoris et Ecclesiæ Doctoris':
      'Isidore|Isidoro|Isidoro|Isidore|Isidor',
  'S. Jacobi Apostoli': 'James|Tiago|Santiago|Jacques|Jakobus',
  'S. Joannæ Franciscæ Frémiot de Chantal Viduæ':
      'Jane Frances de Chantal|Joana Francisca de Chantal|Juana Francisca de Chantal|Jeanne-Françoise de Chantal|Johanna Franziska von Chantal',
  'S. Joannis a Cruce Confessoris et Ecclesiæ Doctoris':
      'John of the Cross|João da Cruz|Juan de la Cruz|Jean de la Croix|Johannes vom Kreuz',
  'S. Joannis a S. Facundo Confessoris':
      'John of Sahagún|João de Sahagún|Juan de Sahagún|Jean de Saint-Facond|Johannes von Sahagún',
  'S. Joannis Apostoli et Evangelistæ': 'John|João|Juan|Jean|Johannes',
  'S. Joannis Baptistæ de la Salle Confessoris':
      'John Baptist de la Salle|João Batista de la Salle|Juan Bautista de la Salle|Jean-Baptiste de La Salle|Johannes Baptist de la Salle',
  'S. Joannis Bosco Confessoris':
      'John Bosco|João Bosco|Juan Bosco|Jean Bosco|Johannes Bosco',
  'S. Joannis Cantii Confessoris':
      'John Cantius|João Câncio|Juan Cancio|Jean de Kenty|Johannes von Krakau',
  'S. Joannis Chrysostomi Episcopi Confessoris et Ecclesiæ Doctoris':
      'John Chrysostom|João Crisóstomo|Juan Crisóstomo|Jean Chrysostome|Johannes Chrysostomus',
  'S. Joannis de Deo Confessoris':
      'John of God|João de Deus|Juan de Dios|Jean de Dieu|Johannes von Gott',
  'S. Joannis de Matha Confessoris':
      'John of Matha|João da Mata|Juan de Mata|Jean de Matha|Johannes von Matha',
  'S. Joannis Eudes Confessoris':
      'John Eudes|João Eudes|Juan Eudes|Jean Eudes|Johannes Eudes',
  'S. Joannis Gualberti Abbatis':
      'John Gualbert|João Gualberto|Juan Gualberto|Jean Gualbert|Johannes Gualbertus',
  'S. Joannis Leonardi Confessoris':
      'John Leonardi|João Leonardi|Juan Leonardi|Jean Léonardi|Johannes Leonardi',
  'S. Joannis Mariæ Vianney Confessoris':
      'John Mary Vianney|João Maria Vianney|Juan María Vianney|Jean-Marie Vianney|Johannes Maria Vianney',
  'S. Josaphat Episcopi et Martyris':
      'Josaphat|Josafá|Josafat|Josaphat|Josaphat',
  'S. Josephi Calasanctii Confessoris':
      'Joseph Calasanctius|José de Calasanz|José de Calasanz|Joseph Calasanz|Joseph von Calasanz',
  'S. Josephi de Cupertino Confessoris':
      'Joseph of Cupertino|José de Cupertino|José de Cupertino|Joseph de Cupertino|Joseph von Copertino',
  'S. Julianæ de Falconeriis Virginis':
      'Juliana Falconieri|Juliana Falconieri|Juliana Falconieri|Julienne Falconieri|Juliana Falconieri',
  'S. Justini Martyris': 'Justin|Justino|Justino|Justin|Justin',
  'S. Laurentii a Brundusio Confessoris et Ecclesiæ Doctoris':
      'Lawrence of Brindisi|Lourenço de Brindisi|Lorenzo de Brindis|Laurent de Brindes|Laurentius von Brindisi',
  'S. Laurentii Justiniani Episcopi et Confessoris':
      'Lawrence Justinian|Lourenço Justiniano|Lorenzo Justiniano|Laurent Justinien|Laurentius Justinianus',
  'S. Laurentii Martyris': 'Lawrence|Lourenço|Lorenzo|Laurent|Laurentius',
  'S. Leonis I Papæ Confessoris et Ecclesiæ Doctoris':
      'Leo I|Leão I|León I|Léon Ier|Leo I.',
  'S. Lini Papæ et Martyris': 'Linus|Lino|Lino|Lin|Linus',
  'S. Lucæ Evangelistæ': 'Luke|Lucas|Lucas|Luc|Lukas',
  'S. Luciæ Virginis et Martyris': 'Lucy|Luzia|Lucía|Lucie|Lucia',
  'S. Marcelli Papæ et Martyris': 'Marcellus|Marcelo|Marcelo|Marcel|Marcellus',
  'S. Marci Evangelistæ': 'Mark|Marcos|Marcos|Marc|Markus',
  'S. Margaritæ Mariæ Alaquoque Virginis':
      'Margaret Mary Alacoque|Margarida Maria Alacoque|Margarita María de Alacoque|Marguerite-Marie Alacoque|Margareta Maria Alacoque',
  'S. Mariæ Magdalenæ de Pazzis Virginis':
      'Mary Magdalen de Pazzi|Maria Madalena de Pazzi|María Magdalena de Pazzi|Marie-Madeleine de Pazzi|Maria Magdalena von Pazzi',
  'S. Marthæ Virginis': 'Martha|Marta|Marta|Marthe|Martha',
  'S. Martinæ Virginis et Martyris': 'Martina|Martina|Martina|Martine|Martina',
  'S. Martini Episcopi et Confessoris':
      'Martin of Tours|Martinho de Tours|Martín de Tours|Martin de Tours|Martin von Tours',
  'S. Martini Papæ et Martyris':
      'Martin I|Martinho I|Martín I|Martin Ier|Martin I.',
  'S. Matthæi Apostoli et Evangelistæ':
      'Matthew|Mateus|Mateo|Matthieu|Matthäus',
  'S. Matthiæ Apostoli': 'Matthias|Matias|Matías|Matthias|Matthias',
  'S. Monicæ Viduæ': 'Monica|Mônica|Mónica|Monique|Monika',
  'S. Nicolai de Tolentino Confessoris':
      'Nicholas of Tolentino|Nicolau de Tolentino|Nicolás de Tolentino|Nicolas de Tolentino|Nikolaus von Tolentino',
  'S. Nicolai Episcopi et Confessoris':
      'Nicholas|Nicolau|Nicolás|Nicolas|Nikolaus',
  'S. Norberti Episcopi et Confessoris':
      'Norbert|Norberto|Norberto|Norbert|Norbert',
  'S. Paschalis Baylon Confessoris':
      'Paschal Baylon|Pascoal Bailão|Pascual Bailón|Pascal Baylon|Paschalis Baylon',
  'S. Pauli a Cruce Confessoris':
      'Paul of the Cross|Paulo da Cruz|Pablo de la Cruz|Paul de la Croix|Paul vom Kreuz',
  'S. Pauli Primi Eremitæ et Confessoris':
      'Paul the First Hermit|Paulo, Primeiro Eremita|Pablo, Primer Ermitaño|Paul, premier ermite|Paulus der Einsiedler',
  'S. Paulini Episcopi et Confessoris':
      'Paulinus|Paulino|Paulino|Paulin|Paulinus',
  'S. Petri Canisii Confessoris et Ecclesiæ Doctoris':
      'Peter Canisius|Pedro Canísio|Pedro Canisio|Pierre Canisius|Petrus Canisius',
  'S. Petri Celestini Papæ et Confessoris':
      'Peter Celestine|Pedro Celestino|Pedro Celestino|Pierre Célestin|Petrus Cölestin',
  'S. Petri Chrysologi Episcopi Confessoris et Ecclesiæ Doctoris':
      'Peter Chrysologus|Pedro Crisólogo|Pedro Crisólogo|Pierre Chrysologue|Petrus Chrysologus',
  'S. Petri Damiani Episcopi Confessoris et Ecclesiæ Doctoris':
      'Peter Damian|Pedro Damião|Pedro Damián|Pierre Damien|Petrus Damiani',
  'S. Petri de Alcantara Confessoris':
      'Peter of Alcantara|Pedro de Alcântara|Pedro de Alcántara|Pierre d’Alcantara|Petrus von Alcantara',
  'S. Petri Martyris':
      'Peter of Verona|Pedro de Verona|Pedro de Verona|Pierre de Vérone|Petrus von Verona',
  'S. Petri Nolasci Confessoris':
      'Peter Nolasco|Pedro Nolasco|Pedro Nolasco|Pierre Nolasque|Petrus Nolascus',
  'S. Philippi Benitii Confessoris':
      'Philip Benizi|Filipe Benício|Felipe Benicio|Philippe Béniti|Philipp Benitius',
  'S. Philippi Neri Confessoris':
      'Philip Neri|Filipe Néri|Felipe Neri|Philippe Néri|Philipp Neri',
  'S. Pii V Papæ et Confessoris': 'Pius V|Pio V|Pío V|Pie V|Pius V.',
  'S. Pii X Papæ Confessoris': 'Pius X|Pio X|Pío X|Pie X|Pius X.',
  'S. Polycarpi Episcopi et Martyris':
      'Polycarp|Policarpo|Policarpo|Polycarpe|Polykarp',
  'S. Raymundi Nonnati Confessoris':
      'Raymond Nonnatus|Raimundo Nonato|Ramón Nonato|Raymond Nonnat|Raimund Nonnatus',
  'S. Raymundi de Peñafort Confessoris':
      'Raymond of Peñafort|Raimundo de Penaforte|Raimundo de Peñafort|Raymond de Peñafort|Raimund von Peñafort',
  'S. Roberti Bellarmino Episcopi Confessoris et Ecclesiæ Doctoris':
      'Robert Bellarmine|Roberto Belarmino|Roberto Belarmino|Robert Bellarmin|Robert Bellarmin',
  'S. Romualdi Abbatis': 'Romuald|Romualdo|Romualdo|Romuald|Romuald',
  'S. Rosæ a Sancta Maria Limange Virginis':
      'Rose of Lima|Rosa de Lima|Rosa de Lima|Rose de Lima|Rosa von Lima',
  'S. Scholasticæ Virginis':
      'Scholastica|Escolástica|Escolástica|Scholastique|Scholastika',
  'S. Silvestri Abbatis':
      'Sylvester Gozzolini|Silvestre Gozzolini|Silvestre Gozzolini|Sylvestre Gozzolini|Silvester Gozzolini',
  'S. Stanislai Episcopi et Martyris':
      'Stanislaus|Estanislau|Estanislao|Stanislas|Stanislaus',
  'S. Teresiæ Virginis':
      'Teresa of Ávila|Teresa de Ávila|Teresa de Jesús|Thérèse d’Avila|Teresa von Ávila',
  'S. Theresiæ a Jesu Infante Virginis':
      'Thérèse of the Child Jesus|Teresinha do Menino Jesus|Teresa del Niño Jesús|Thérèse de l’Enfant-Jésus|Theresia vom Kinde Jesus',
  'S. Thomæ Apostoli': 'Thomas|Tomé|Tomás|Thomas|Thomas',
  'S. Thomæ de Aquino Confessoris et Ecclesiæ Doctoris':
      'Thomas Aquinas|Tomás de Aquino|Tomás de Aquino|Thomas d’Aquin|Thomas von Aquin',
  'S. Thomæ Cantuariensis Episcopi et Martyris':
      'Thomas of Canterbury|Tomás de Cantuária|Tomás de Canterbury|Thomas de Cantorbéry|Thomas von Canterbury',
  'S. Thomæ de Villanova Episcopi et Confessoris':
      'Thomas of Villanova|Tomás de Villanova|Tomás de Villanueva|Thomas de Villeneuve|Thomas von Villanova',
  'S. Timothei Episcopi et Martyris':
      'Timothy|Timóteo|Timoteo|Timothée|Timotheus',
  'S. Titi Episcopi et Confessoris': 'Titus|Tito|Tito|Tite|Titus',
  'S. Ubaldi Episcopi et Confessoris': 'Ubald|Ubaldo|Ubaldo|Ubald|Ubald',
  'S. Venantii Martyris': 'Venantius|Venâncio|Venancio|Venance|Venantius',
  'S. Vincentii a Paulo Confessoris':
      'Vincent de Paul|Vicente de Paulo|Vicente de Paúl|Vincent de Paul|Vinzenz von Paul',
  'S. Vincentii Ferrerii Confessoris':
      'Vincent Ferrer|Vicente Ferrer|Vicente Ferrer|Vincent Ferrier|Vinzenz Ferrer',
  'SS. Cleti et Marcellini Summorum Pontificum et Martyrum':
      'Cletus and Marcellinus|Cleto e Marcelino|Cleto y Marcelino|Clet et Marcellin|Kletus und Marcellinus',
  'Ss. Cosmæ et Damiani Martyrum':
      'Cosmas and Damian|Cosme e Damião|Cosme y Damián|Côme et Damien|Kosmas und Damian',
  'Ss. Cyrilli et Methodii Pont. et Conf.':
      'Cyril and Methodius|Cirilo e Metódio|Cirilo y Metodio|Cyrille et Méthode|Cyrill und Methodius',
  'Ss. Fabiani et Sebastiani Martyrum':
      'Fabian and Sebastian|Fabião e Sebastião|Fabián y Sebastián|Fabien et Sébastien|Fabian und Sebastian',
  'Ss. Joannis et Pauli Martyrum':
      'John and Paul|João e Paulo|Juan y Pablo|Jean et Paul|Johannes und Paulus',
  'Ss. Philippi et Jacobi Apostolorum':
      'Philip and James|Filipe e Tiago|Felipe y Santiago|Philippe et Jacques|Philippus und Jakobus',
  'Ss. Simonis et Judæ Apostolorum':
      'Simon and Jude|Simão e Judas|Simón y Judas|Simon et Jude|Simon und Judas',
  'SS. Soteris et Caji Summorum Pontificum et Martyrum':
      'Soter and Caius|Sotero e Caio|Sotero y Cayo|Soter et Caius|Soter und Cajus',
  'Ss. Vincentii et Anastasii Martyrum':
      'Vincent and Anastasius|Vicente e Anastácio|Vicente y Anastasio|Vincent et Anastase|Vinzenz und Anastasius',
};

/// Feasts named otherwise than by a Saint's name and titles, by DO's Latin
/// title: "en|pt|es|fr|de".
const _feasts = {
  // The feasts of particular calendars (local_feasts.dart).
  'S. Ildefonsi Episcopi et Confessoris':
      'St. Ildephonsus, Bishop and Confessor|S. Ildefonso, Bispo e Confessor|San Ildefonso, Obispo y Confesor|Saint Ildefonse, évêque et confesseur|Hl. Ildefons, Bischof und Bekenner',
  'S. Ferdinandi Regis Confessoris':
      'St. Ferdinand, King and Confessor|S. Fernando, Rei e Confessor|San Fernando, Rey y Confesor|Saint Ferdinand, roi et confesseur|Hl. Ferdinand, König und Bekenner',
  'Beatæ Mariæ Virginis Matris Gratiæ':
      'Our Lady, Mother of Grace|Nossa Senhora, Mãe da Graça|Nuestra Señora, Madre de la Gracia|Notre-Dame, Mère de la grâce|Maria, Mutter der Gnade',
  'S. Veronicæ de Julianis Virginis':
      'St. Veronica Giuliani, Virgin|Sta. Verônica Giuliani, Virgem|Santa Verónica Giuliani, Virgen|Sainte Véronique Giuliani, vierge|Hl. Veronika Giuliani, Jungfrau',
  'In Inventione S. Stephani Protomartyris':
      'The Finding of St. Stephen, Protomartyr|Invenção de S. Estêvão, Protomártir|Invención de San Esteban, Protomártir|Invention de saint Étienne, protomartyr|Auffindung des hl. Erzmärtyrers Stephanus',
  'Beatæ Mariæ Virginis titulo Refugium peccatorum':
      'Our Lady, Refuge of Sinners|Nossa Senhora, Refúgio dos Pecadores|Nuestra Señora, Refugio de los Pecadores|Notre-Dame, Refuge des pécheurs|Maria, Zuflucht der Sünder',
  'Beatæ Mariæ Virginis Divini Pastoris Matris':
      'Our Lady, Mother of the Divine Shepherd|Nossa Senhora, Mãe do Divino Pastor|Nuestra Señora, Madre del Divino Pastor|Notre-Dame, Mère du divin Pasteur|Maria, Mutter des göttlichen Hirten',
  'S. Rosæ Viterbiensis Virginis':
      'St. Rose of Viterbo, Virgin|Sta. Rosa de Viterbo, Virgem|Santa Rosa de Viterbo, Virgen|Sainte Rose de Viterbe, vierge|Hl. Rosa von Viterbo, Jungfrau',
  'S. Gregorii Episcopi majoris Armeniæ et Martyris':
      'St. Gregory the Illuminator, Bishop of Greater Armenia and Martyr|S. Gregório Iluminador, Bispo da Armênia Maior e Mártir|San Gregorio el Iluminador, Obispo de la Armenia Mayor y Mártir|Saint Grégoire l’Illuminateur, évêque de la Grande Arménie et martyr|Hl. Gregor der Erleuchter, Bischof von Großarmenien und Märtyrer',
  'Beatæ Mariæ Virginis Immaculatæ de Apparecida, Brasiliæ Patronæ principalis':
      'Our Lady of the Immaculate Conception Aparecida, Principal Patroness of Brazil|Nossa Senhora da Conceição Aparecida, Padroeira principal do Brasil|Nuestra Señora de la Concepción Aparecida, Patrona principal del Brasil|Notre-Dame de la Conception Aparecida, patronne principale du Brésil|Unsere Liebe Frau von der Empfängnis von Aparecida, Hauptpatronin Brasiliens',
  'Beatæ Mariæ Virginis Omnium Gratiarum Mediatricis':
      'Our Lady, Mediatrix of All Graces|Nossa Senhora Medianeira de Todas as Graças|Nuestra Señora, Medianera de todas las gracias|Notre-Dame, Médiatrice de toutes grâces|Maria, Mittlerin aller Gnaden',
  'Beatæ Mariæ Virginis Reginæ Pacis':
      'Our Lady, Queen of Peace|Nossa Senhora, Rainha da Paz|Nuestra Señora, Reina de la Paz|Notre-Dame, Reine de la Paix|Maria, Königin des Friedens',
  'S. Joannis de Britto Martyris':
      'St. John de Brito, Martyr|S. João de Brito, Mártir|San Juan de Brito, Mártir|Saint Jean de Britto, martyr|Hl. Johannes de Britto, Märtyrer',
  'BB. Ignatii de Azevedo et Sociorum Martyrum':
      'Bl. Ignatius de Azevedo and Companions, Martyrs|Beatos Inácio de Azevedo e Companheiros, Mártires|Beatos Ignacio de Azevedo y Compañeros, Mártires|Bienheureux Ignace de Azevedo et ses compagnons, martyrs|Sel. Ignatius von Azevedo und Gefährten, Märtyrer',
  'BB. Rochi Gonzalez, Alphonsi Rodriguez et Joannis del Castillo Martyrum':
      'Bl. Roque González, Alonso Rodríguez and Juan del Castillo, Martyrs|Beatos Roque González, Afonso Rodrigues e João de Castilho, Mártires|Beatos Roque González, Alonso Rodríguez y Juan del Castillo, Mártires|Bienheureux Roch González, Alphonse Rodríguez et Jean del Castillo, martyrs|Sel. Rochus González, Alfons Rodríguez und Johannes del Castillo, Märtyrer',
  'Eucharistici Cordis Jesu':
      'The Eucharistic Heart of Jesus|Coração Eucarístico de Jesus|Corazón Eucarístico de Jesús|Le Cœur eucharistique de Jésus|Eucharistisches Herz Jesu',
  'In Inventione Sanctæ Crucis':
      'The Finding of the Holy Cross|Invenção da Santa Cruz|Invención de la Santa Cruz|Invention de la Sainte Croix|Kreuzauffindung',
  'S. Clementis Mariæ Hofbauer Confessoris':
      'St. Clement Mary Hofbauer, Confessor|S. Clemente Maria Hofbauer, Confessor|San Clemente María Hofbauer, Confesor|Saint Clément-Marie Hofbauer, confesseur|Hl. Klemens Maria Hofbauer, Bekenner',
  'S. Joannis Sarkander Martyris':
      'St. John Sarkander, Martyr|S. João Sarkander, Mártir|San Juan Sarkander, Mártir|Saint Jean Sarkander, martyr|Hl. Johannes Sarkander, Märtyrer',
  'S. Adalberti Episcopi et Martyris':
      'St. Adalbert, Bishop and Martyr|S. Adalberto, Bispo e Mártir|San Adalberto, Obispo y Mártir|Saint Adalbert, évêque et martyr|Hl. Adalbert, Bischof und Märtyrer',
  'S. Petri Chanel Presbyteri et Martyris':
      'St. Peter Chanel, Priest and Martyr|S. Pedro Chanel, Presbítero e Mártir|San Pedro Chanel, Presbítero y Mártir|Saint Pierre Chanel, prêtre et martyr|Hl. Petrus Chanel, Priester und Märtyrer',
  'S. Sigismundi Regis et Martyris':
      'St. Sigismund, King and Martyr|S. Sigismundo, Rei e Mártir|San Segismundo, Rey y Mártir|Saint Sigismond, roi et martyr|Hl. Sigismund, König und Märtyrer',
  'Beatæ Mariæ Virginis Reginæ Poloniæ':
      'Our Lady, Queen of Poland|Nossa Senhora, Rainha da Polônia|Nuestra Señora, Reina de Polonia|Notre-Dame, Reine de Pologne|Maria, Königin von Polen',
  'S. Floriani Martyris':
      'St. Florian, Martyr|S. Floriano, Mártir|San Florián, Mártir|Saint Florian, martyr|Hl. Florian, Märtyrer',
  'Beatæ Mariæ Virginis de Fatima':
      'Our Lady of Fatima|Nossa Senhora de Fátima|Nuestra Señora de Fátima|Notre-Dame de Fatima|Unsere Liebe Frau von Fatima',
  'S. Joannis Nepomuceni Martyris':
      'St. John Nepomucene, Martyr|S. João Nepomuceno, Mártir|San Juan Nepomuceno, Mártir|Saint Jean Népomucène, martyr|Hl. Johannes Nepomuk, Märtyrer',
  'S. Andreæ Bobola Martyris':
      'St. Andrew Bobola, Martyr|S. André Bobola, Mártir|San Andrés Bobola, Mártir|Saint André Bobola, martyr|Hl. Andreas Bobola, Märtyrer',
  'Ss. Christophori Magallanes Presbyteri et Sociorum Martyrum':
      'Sts. Christopher Magallanes, Priest, and Companions, Martyrs|Ss. Cristóvão Magallanes, Presbítero, e Companheiros, Mártires|Santos Cristóbal Magallanes, Presbítero, y Compañeros, Mártires|Saints Christophe Magallanes, prêtre, et ses compagnons, martyrs|Hll. Christophorus Magallanes, Priester, und Gefährten, Märtyrer',
  'S. Ritæ de Cascia Viduæ':
      'St. Rita of Cascia, Widow|Sta. Rita de Cássia, Viúva|Santa Rita de Casia, Viuda|Sainte Rita de Cascia, veuve|Hl. Rita von Cascia, Witwe',
  'S. Joannis Baptistæ de Rossi Confessoris':
      'St. John Baptist de Rossi, Confessor|S. João Batista de Rossi, Confessor|San Juan Bautista de Rossi, Confesor|Saint Jean-Baptiste de Rossi, confesseur|Hl. Johannes Baptist de Rossi, Bekenner',
  'Beatæ Mariæ Virginis Auxilii Christianorum':
      'Our Lady Help of Christians|Nossa Senhora Auxiliadora|María Auxiliadora|Notre-Dame Auxiliatrice|Maria, Hilfe der Christen',
  'Ss. Caroli Lwanga, Matthiæ Murumba et Sociorum Martyrum':
      'Sts. Charles Lwanga, Matthias Mulumba and Companions, Martyrs|Ss. Carlos Lwanga, Matias Mulumba e Companheiros, Mártires|Santos Carlos Lwanga, Matías Mulumba y Compañeros, Mártires|Saints Charles Lwanga, Matthias Mulumba et leurs compagnons, martyrs|Hll. Karl Lwanga, Matthias Mulumba und Gefährten, Märtyrer',
  'B. Bogumili Episcopi et Confessoris':
      'Bl. Bogumil, Bishop and Confessor|Beato Bogumilo, Bispo e Confessor|Beato Bogumilo, Obispo y Confesor|Bienheureux Bogumił, évêque et confesseur|Sel. Bogumil, Bischof und Bekenner',
  'B. Jolantæ Viduæ':
      'Bl. Jolenta, Widow|Beata Iolanda, Viúva|Beata Yolanda, Viuda|Bienheureuse Yolande, veuve|Sel. Jolenta, Witwe',
  'Ss. Joannis Fisher Episcopi et Thomæ More Martyrum':
      'Sts. John Fisher, Bishop, and Thomas More, Martyrs|Ss. João Fisher, Bispo, e Tomás More, Mártires|Santos Juan Fisher, Obispo, y Tomás Moro, Mártires|Saints Jean Fisher, évêque, et Thomas More, martyrs|Hll. John Fisher, Bischof, und Thomas Morus, Märtyrer',
  'Ss. Protomartyrum Sanctæ Romanæ Ecclesiæ':
      'The First Martyrs of the Holy Roman Church|Santos Protomártires da Santa Igreja Romana|Santos Protomártires de la Santa Iglesia Romana|Saints premiers martyrs de la sainte Église romaine|Hll. Erstmärtyrer der heiligen römischen Kirche',
  'S. Mariæ Goretti Virginis et Martyris':
      'St. Maria Goretti, Virgin and Martyr|Sta. Maria Goretti, Virgem e Mártir|Santa María Goretti, Virgen y Mártir|Sainte Maria Goretti, vierge et martyre|Hl. Maria Goretti, Jungfrau und Märtyrin',
  'Ss. Augustini Zhao Rong Presbyteri et Sociorum Martyrum':
      'Sts. Augustine Zhao Rong, Priest, and Companions, Martyrs|Ss. Agostinho Zhao Rong, Presbítero, e Companheiros, Mártires|Santos Agustín Zhao Rong, Presbítero, y Compañeros, Mártires|Saints Augustin Zhao Rong, prêtre, et ses compagnons, martyrs|Hll. Augustinus Zhao Rong, Priester, und Gefährten, Märtyrer',
  'Ss. Andreæ Zoerardi et Benedicti Eremitarum':
      'Sts. Andrew Zorard and Benedict, Hermits|Ss. André Zorardo e Bento, Eremitas|Santos Andrés Zoerardo y Benito, Eremitas|Saints André Zorard et Benoît, ermites|Hll. Andreas Zoerard und Benedikt, Einsiedler',
  'S. Brunonis Bonifatii Episcopi et Martyris':
      'St. Bruno Boniface of Querfurt, Bishop and Martyr|S. Bruno Bonifácio de Querfurt, Bispo e Mártir|San Bruno Bonifacio de Querfurt, Obispo y Mártir|Saint Brunon-Boniface de Querfurt, évêque et martyr|Hl. Brun Bonifatius von Querfurt, Bischof und Märtyrer',
  'B. Simonis de Lipnica Confessoris':
      'Bl. Simon of Lipnica, Confessor|Beato Simão de Lipnica, Confessor|Beato Simón de Lipnica, Confesor|Bienheureux Simon de Lipnica, confesseur|Sel. Simon von Lipnica, Bekenner',
  'B. Ceslai Confessoris':
      'Bl. Ceslaus, Confessor|Beato Ceslau, Confessor|Beato Ceslao, Confesor|Bienheureux Ceslas, confesseur|Sel. Ceslaus, Bekenner',
  'S. Sarbelii Makhluf Presbyteri et Confessoris':
      'St. Sharbel Makhluf, Priest and Confessor|S. Charbel Makhlouf, Presbítero e Confessor|San Charbel Makhluf, Presbítero y Confesor|Saint Charbel Makhlouf, prêtre et confesseur|Hl. Scharbel Machluf, Priester und Bekenner',
  'B. Cunegundis Virginis':
      'Bl. Kinga (Cunegunda), Virgin|Beata Cunegundes (Kinga), Virgem|Beata Cunegunda (Kinga), Virgen|Bienheureuse Cunégonde (Kinga), vierge|Sel. Kinga (Kunigunde), Jungfrau',
  'S. Xysti II Papæ et Sociorum Martyrum':
      'St. Sixtus II, Pope, and Companions, Martyrs|S. Sisto II, Papa, e Companheiros, Mártires|San Sixto II, Papa, y Compañeros, Mártires|Saint Sixte II, pape, et ses compagnons, martyrs|Hl. Sixtus II., Papst, und Gefährten, Märtyrer',
  'S. Terésiæ Benedictæ a Cruce (Edith Stein) Virginis et Martyris':
      'St. Teresa Benedicta of the Cross (Edith Stein), Virgin and Martyr|Sta. Teresa Benedita da Cruz (Edith Stein), Virgem e Mártir|Santa Teresa Benedicta de la Cruz (Edith Stein), Virgen y Mártir|Sainte Thérèse-Bénédicte de la Croix (Edith Stein), vierge et martyre|Hl. Teresia Benedicta vom Kreuz (Edith Stein), Jungfrau und Märtyrin',
  'Ss. Pontiani Papæ et Hippolyti Presbyteri Martyrum':
      'Sts. Pontian, Pope, and Hippolytus, Priest, Martyrs|Ss. Ponciano, Papa, e Hipólito, Presbítero, Mártires|Santos Ponciano, Papa, e Hipólito, Presbítero, Mártires|Saints Pontien, pape, et Hippolyte, prêtre, martyrs|Hll. Pontianus, Papst, und Hippolyt, Priester, Märtyrer',
  'Beatæ Mariæ Virginis Claromontanæ':
      'Our Lady of Częstochowa|Nossa Senhora de Częstochowa|Nuestra Señora de Częstochowa|Notre-Dame de Częstochowa|Unsere Liebe Frau von Tschenstochau',
  'B. Bronislavæ Virginis':
      'Bl. Bronislava, Virgin|Beata Bronislava, Virgem|Beata Bronislava, Virgen|Bienheureuse Bronisława, vierge|Sel. Bronislawa, Jungfrau',
  'B. Melchioris Grodziecki Martyris':
      'Bl. Melchior Grodziecki, Martyr|Beato Melquior Grodziecki, Mártir|Beato Melchor Grodziecki, Mártir|Bienheureux Melchior Grodziecki, martyr|Sel. Melchior Grodziecki, Märtyrer',
  'S. Petri Claver Confessoris':
      'St. Peter Claver, Confessor|S. Pedro Claver, Confessor|San Pedro Claver, Confesor|Saint Pierre Claver, confesseur|Hl. Petrus Claver, Bekenner',
  'Ss. Andreæ Kim Taegon Presbyteri, Pauli Chong Hasang et Sociorum Martyrum':
      'Sts. Andrew Kim Taegon, Priest, Paul Chong Hasang and Companions, Martyrs|Ss. André Kim Taegon, Presbítero, Paulo Chong Hasang e Companheiros, Mártires|Santos Andrés Kim Taegon, Presbítero, Pablo Chong Hasang y Compañeros, Mártires|Saints André Kim Taegon, prêtre, Paul Chong Hasang et leurs compagnons, martyrs|Hll. Andreas Kim Taegon, Priester, Paul Chong Hasang und Gefährten, Märtyrer',
  'S. Pii de Pietrelcina Confessoris':
      'St. Pius of Pietrelcina, Confessor|S. Pio de Pietrelcina, Confessor|San Pío de Pietrelcina, Confesor|Saint Pio de Pietrelcina, confesseur|Hl. Pio von Pietrelcina, Bekenner',
  'B. Ladislai de Gielniow Confessoris':
      'Bl. Ladislaus of Gielniów, Confessor|Beato Ladislau de Gielniów, Confessor|Beato Ladislao de Gielniów, Confesor|Bienheureux Ladislas de Gielniów, confesseur|Sel. Ladislaus von Gielniów, Bekenner',
  'Ss. Isaaci Jogues, Joannis de Brébeuf et Sociorum Martyrum':
      'Sts. Isaac Jogues, John de Brébeuf and Companions, Martyrs|Ss. Isaac Jogues, João de Brébeuf e Companheiros, Mártires|Santos Isaac Jogues, Juan de Brébeuf y Compañeros, Mártires|Saints Isaac Jogues, Jean de Brébeuf et leurs compagnons, martyrs|Hll. Isaak Jogues, Johannes de Brébeuf und Gefährten, Märtyrer',
  'B. Joannis de Dukla Confessoris':
      'Bl. John of Dukla, Confessor|Beato João de Dukla, Confessor|Beato Juan de Dukla, Confesor|Bienheureux Jean de Dukla, confesseur|Sel. Johannes von Dukla, Bekenner',
  'B. Vincentii Kadlubek Episcopi et Confessoris':
      'Bl. Vincent Kadłubek, Bishop and Confessor|Beato Vicente Kadłubek, Bispo e Confessor|Beato Vicente Kadłubek, Obispo y Confesor|Bienheureux Vincent Kadłubek, évêque et confesseur|Sel. Vinzenz Kadłubek, Bischof und Bekenner',
  'B. Jacobi Strepæ Episcopi et Confessoris':
      'Bl. James Strzemię, Bishop and Confessor|Beato Tiago Strzemię, Bispo e Confessor|Beato Jacobo Strzemię, Obispo y Confesor|Bienheureux Jacques Strzemię, évêque et confesseur|Sel. Jakob Strzemię, Bischof und Bekenner',
  'S. Isidori Agricolæ Confessoris':
      'St. Isidore the Farmer, Confessor|S. Isidoro Lavrador, Confessor|San Isidro Labrador, Confesor|Saint Isidore le Laboureur, confesseur|Hl. Isidor der Bauer, Bekenner',
  'S. Martini de Porres Confessoris':
      'St. Martin de Porres, Confessor|S. Martinho de Porres, Confessor|San Martín de Porres, Confesor|Saint Martin de Porrès, confesseur|Hl. Martin von Porres, Bekenner',
  'Ss. Protomartyrum Poloniæ':
      'The First Martyrs of Poland|Santos Protomártires da Polônia|Santos Protomártires de Polonia|Saints premiers martyrs de Pologne|Hll. Erstmärtyrer Polens',
  'S. Stanislai Kostkæ Confessoris':
      'St. Stanislaus Kostka, Confessor|S. Estanislau Kostka, Confessor|San Estanislao de Kostka, Confesor|Saint Stanislas Kostka, confesseur|Hl. Stanislaus Kostka, Bekenner',
  'B. Salomeæ Virginis':
      'Bl. Salomea, Virgin|Beata Salomé, Virgem|Beata Salomé, Virgen|Bienheureuse Salomé, vierge|Sel. Salome, Jungfrau',
  'Ss. Andreæ Dung-Lac Presbyteri et Sociorum Martyrum':
      'Sts. Andrew Dung-Lac, Priest, and Companions, Martyrs|Ss. André Dung-Lac, Presbítero, e Companheiros, Mártires|Santos Andrés Dung-Lac, Presbítero, y Compañeros, Mártires|Saints André Dung-Lac, prêtre, et ses compagnons, martyrs|Hll. Andreas Dung-Lac, Priester, und Gefährten, Märtyrer',
  'S. Barbaræ Virginis et Martyris':
      'St. Barbara, Virgin and Martyr|Sta. Bárbara, Virgem e Mártir|Santa Bárbara, Virgen y Mártir|Sainte Barbe, vierge et martyre|Hl. Barbara, Jungfrau und Märtyrin',
  'S. Joannis Didaci Cuauhtlatoatzin Confessoris':
      'St. Juan Diego Cuauhtlatoatzin, Confessor|S. João Diego Cuauhtlatoatzin, Confessor|San Juan Diego Cuauhtlatoatzin, Confesor|Saint Juan Diego Cuauhtlatoatzin, confesseur|Hl. Juan Diego Cuauhtlatoatzin, Bekenner',
  'Beatæ Mariæ Virginis de Guadalupe':
      'Our Lady of Guadalupe|Nossa Senhora de Guadalupe|Nuestra Señora de Guadalupe|Notre-Dame de Guadalupe|Unsere Liebe Frau von Guadalupe',
  'Sanctæ Mariæ Sabbato':
      'Saturday of Our Lady|Santa Maria no Sábado|Santa María en Sábado|Sainte Marie le samedi|Marienmesse am Samstag',
  'Feria Quarta Cinerum':
      'Ash Wednesday|Quarta-feira de Cinzas|Miércoles de Ceniza|Mercredi des Cendres|Aschermittwoch',
  'Feria IV Cinerum':
      'Ash Wednesday|Quarta-feira de Cinzas|Miércoles de Ceniza|Mercredi des Cendres|Aschermittwoch',
  'Feria Quinta in Cœna Domini':
      'Holy Thursday|Quinta-feira Santa|Jueves Santo|Jeudi saint|Gründonnerstag',
  'Feria Sexta in Passione et Morte Domini':
      'Good Friday|Sexta-feira da Paixão|Viernes Santo|Vendredi saint|Karfreitag',
  'Sabbato Sancto':
      'Holy Saturday|Sábado Santo|Sábado Santo|Samedi saint|Karsamstag',
  'Sabbato in Albis':
      'Low Saturday|Sábado in Albis|Sábado in Albis|Samedi in albis|Weißer Samstag',
  'Sabbato in Vigilia Pentecostes':
      'Vigil of Pentecost|Vigília de Pentecostes|Vigilia de Pentecostés|Vigile de la Pentecôte|Pfingstvigil',
  'Dominica Resurrectionis':
      'Easter Sunday|Domingo de Páscoa|Domingo de Resurrección|Dimanche de Pâques|Ostersonntag',
  'Dominica in Albis in Octava Paschæ':
      'Low Sunday|Domingo in Albis|Domingo in Albis|Dimanche in albis|Weißer Sonntag',
  'Dominica post Ascensionem':
      'Sunday after the Ascension|Domingo depois da Ascensão|Domingo después de la Ascensión|Dimanche après l’Ascension|Sonntag nach Christi Himmelfahrt',
  'Dominica Pentecostes':
      'Pentecost Sunday|Domingo de Pentecostes|Domingo de Pentecostés|Dimanche de la Pentecôte|Pfingstsonntag',
  'Dominica Sanctissimæ Trinitatis':
      'Trinity Sunday|Domingo da Santíssima Trindade|Domingo de la Santísima Trinidad|Dimanche de la Sainte Trinité|Dreifaltigkeitssonntag',
  'Dominica in Septuagesima':
      'Septuagesima Sunday|Domingo da Septuagésima|Domingo de Septuagésima|Dimanche de la Septuagésime|Sonntag Septuagesima',
  'Dominica in Sexagesima':
      'Sexagesima Sunday|Domingo da Sexagésima|Domingo de Sexagésima|Dimanche de la Sexagésime|Sonntag Sexagesima',
  'Dominica in Quinquagesima':
      'Quinquagesima Sunday|Domingo da Quinquagésima|Domingo de Quincuagésima|Dimanche de la Quinquagésime|Sonntag Quinquagesima',
  'Dominica de Passione':
      'Passion Sunday|Domingo da Paixão|Domingo de Pasión|Dimanche de la Passion|Passionssonntag',
  'Dominica II Passionis seu in Palmis':
      'Palm Sunday|Domingo de Ramos|Domingo de Ramos|Dimanche des Rameaux|Palmsonntag',
  'Dominica Infra Octavam Nativitatis':
      'Sunday in the Octave of Christmas|Domingo na Oitava do Natal|Domingo dentro de la Octava de Navidad|Dimanche dans l’octave de Noël|Sonntag in der Weihnachtsoktav',
  'Festum Sanctissimi Corporis Christi':
      'Corpus Christi|Corpus Christi|Corpus Christi|Fête-Dieu|Fronleichnam',
  'Sacratissimi Cordis Domini Nostri Jesu Christi':
      'Most Sacred Heart of Jesus|Sacratíssimo Coração de Jesus|Sacratísimo Corazón de Jesús|Très Sacré-Cœur de Jésus|Heiligstes Herz Jesu',
  'In Vigilia Ascensionis':
      'Vigil of the Ascension|Vigília da Ascensão|Vigilia de la Ascensión|Vigile de l’Ascension|Vigil von Christi Himmelfahrt',
  'In Ascensione Domini':
      'Ascension of Our Lord|Ascensão do Senhor|Ascensión del Señor|Ascension du Seigneur|Christi Himmelfahrt',
  'In Vigilia Nativitatis Domini':
      'Vigil of Christmas|Vigília do Natal|Vigilia de Navidad|Vigile de Noël|Vigil von Weihnachten',
  'In Nativitate Domini in nocte':
      'Christmas: Mass at Midnight|Natal: Missa da Noite|Navidad: Misa de medianoche|Noël: messe de la nuit|Weihnachten: Mitternachtsmesse',
  'In Nativitate Domini in aurora':
      'Christmas: Mass at Dawn|Natal: Missa da Aurora|Navidad: Misa de la aurora|Noël: messe de l’aurore|Weihnachten: Hirtenmesse',
  'In die Nativitatis Domini':
      'Christmas: Mass during the Day|Natal: Missa do Dia|Navidad: Misa del día|Noël: messe du jour|Weihnachten: Messe am Tag',
  'In Circumcisione Domini':
      'Circumcision of Our Lord|Circuncisão do Senhor|Circuncisión del Señor|Circoncision du Seigneur|Beschneidung des Herrn',
  'Sanctissimi Nominis Jesu':
      'Most Holy Name of Jesus|Santíssimo Nome de Jesus|Santísimo Nombre de Jesús|Très Saint Nom de Jésus|Heiligster Name Jesu',
  'In Epiphania Domini':
      'Epiphany of Our Lord|Epifania do Senhor|Epifanía del Señor|Épiphanie du Seigneur|Erscheinung des Herrn',
  'Sanctæ Familiæ Jesu Mariæ Joseph':
      'Holy Family|Sagrada Família|Sagrada Familia|Sainte Famille|Heilige Familie',
  'Commemoratio Baptismatis Domini Nostri Jesu Christi':
      'Baptism of Our Lord|Batismo do Senhor|Bautismo del Señor|Baptême du Seigneur|Taufe des Herrn',
  'In Purificatione Beatæ Mariæ Virginis':
      'Purification of the Blessed Virgin Mary|Purificação de Nossa Senhora|Purificación de la Santísima Virgen|Purification de la Sainte Vierge|Mariä Lichtmess',
  'In Apparitione Beatæ Mariæ Virginis':
      'Apparition of the Blessed Virgin Mary (Lourdes)|Aparição de Nossa Senhora (Lourdes)|Aparición de la Santísima Virgen (Lourdes)|Apparition de la Vierge Immaculée (Lourdes)|Erscheinung der Unbefleckten Jungfrau (Lourdes)',
  'In Annuntiatione Beatæ Mariæ Virginis':
      'Annunciation of the Blessed Virgin Mary|Anunciação de Nossa Senhora|Anunciación de la Santísima Virgen|Annonciation de la Sainte Vierge|Mariä Verkündigung',
  'Pretiosissimi Sanguinis Domini Nostri Jesu Christi':
      'Most Precious Blood of Our Lord|Preciosíssimo Sangue de Nosso Senhor|Preciosísima Sangre de Nuestro Señor|Très Précieux Sang de Notre-Seigneur|Kostbarstes Blut unseres Herrn',
  'In Visitatione B. Mariæ Virginis':
      'Visitation of the Blessed Virgin Mary|Visitação de Nossa Senhora|Visitación de la Santísima Virgen|Visitation de la Sainte Vierge|Mariä Heimsuchung',
  'Beatæ Mariæ Virginis de Monte Carmelo':
      'Our Lady of Mount Carmel|Nossa Senhora do Carmo|Nuestra Señora del Carmen|Notre-Dame du Mont-Carmel|Unsere Liebe Frau vom Berge Karmel',
  'S. Mariæ ad Nives':
      'Dedication of St. Mary of the Snows|Dedicação de Santa Maria das Neves|Dedicación de Santa María de las Nieves|Dédicace de Sainte-Marie-aux-Neiges|Weihe der Basilika Maria Schnee',
  'In Transfiguratione Domini Nostri Jesu Christi':
      'Transfiguration of Our Lord|Transfiguração do Senhor|Transfiguración del Señor|Transfiguration du Seigneur|Verklärung des Herrn',
  'In Vigilia S. Laurentii Mart.':
      'Vigil of St. Lawrence|Vigília de S. Lourenço|Vigilia de San Lorenzo|Vigile de saint Laurent|Vigil des hl. Laurentius',
  'In Vigilia Assumptionis B.M.V.':
      'Vigil of the Assumption|Vigília da Assunção|Vigilia de la Asunción|Vigile de l’Assomption|Vigil von Mariä Himmelfahrt',
  'In Assumptione Beatæ Mariæ Virginis':
      'Assumption of the Blessed Virgin Mary|Assunção de Nossa Senhora|Asunción de la Santísima Virgen|Assomption de la Sainte Vierge|Mariä Himmelfahrt',
  'Immaculati Cordis Beatæ Mariæ Virginis':
      'Immaculate Heart of Mary|Imaculado Coração de Maria|Inmaculado Corazón de María|Cœur Immaculé de Marie|Unbeflecktes Herz Mariä',
  'In Decollatione S. Joannis Baptistæ':
      'Beheading of St. John the Baptist|Degolação de S. João Batista|Degollación de San Juan Bautista|Décollation de saint Jean-Baptiste|Enthauptung Johannes’ des Täufers',
  'Nativitate Beatæ Mariæ Virginis':
      'Nativity of the Blessed Virgin Mary|Natividade de Nossa Senhora|Natividad de la Santísima Virgen|Nativité de la Sainte Vierge|Mariä Geburt',
  'S. Nominis Beatæ Mariæ Virginis':
      'Most Holy Name of Mary|Santíssimo Nome de Maria|Santísimo Nombre de María|Saint Nom de Marie|Mariä Namen',
  'In Exaltatione Sanctæ Crucis':
      'Exaltation of the Holy Cross|Exaltação da Santa Cruz|Exaltación de la Santa Cruz|Exaltation de la Sainte Croix|Kreuzerhöhung',
  'Septem Dolorum Beatæ Mariæ Virginis':
      'Seven Sorrows of the Blessed Virgin Mary|Sete Dores de Nossa Senhora|Siete Dolores de la Santísima Virgen|Sept Douleurs de la Sainte Vierge|Sieben Schmerzen Mariä',
  'Beatæ Mariæ Virginis de Mercede':
      'Our Lady of Ransom|Nossa Senhora das Mercês|Nuestra Señora de la Merced|Notre-Dame de la Merci|Unsere Liebe Frau von der Erlösung der Gefangenen',
  'In Dedicatione S. Michaëlis Archangelis':
      'Dedication of St. Michael the Archangel|Dedicação de S. Miguel Arcanjo|Dedicación de San Miguel Arcángel|Dédicace de saint Michel Archange|Weihe des hl. Erzengels Michael',
  'Ss. Angelorum Custodum':
      'Holy Guardian Angels|Santos Anjos da Guarda|Santos Ángeles Custodios|Saints Anges gardiens|Heilige Schutzengel',
  'Sanctissimi Rosarii Beatæ Mariæ Virginis':
      'Most Holy Rosary of the Blessed Virgin Mary|Santíssimo Rosário de Nossa Senhora|Santísimo Rosario de la Santísima Virgen|Très Saint Rosaire de la Sainte Vierge|Rosenkranzfest',
  'Maternitatis Beatæ Mariæ Virginis':
      'Motherhood of the Blessed Virgin Mary|Maternidade de Nossa Senhora|Maternidad de la Santísima Virgen|Maternité de la Sainte Vierge|Mutterschaft Mariä',
  'In festo Domini Nostri Jesu Christi Regis':
      'Our Lord Jesus Christ the King|Nosso Senhor Jesus Cristo Rei|Nuestro Señor Jesucristo Rey|Notre-Seigneur Jésus-Christ Roi|Christkönigsfest',
  'Omnium Sanctorum':
      'All Saints|Todos os Santos|Todos los Santos|Toussaint|Allerheiligen',
  'In Commemoratione Omnium Fidelium Defunctorum Ad primam Missam':
      'All Souls: First Mass|Fiéis Defuntos: Primeira Missa|Fieles Difuntos: Primera Misa|Commémoraison des fidèles défunts: première messe|Allerseelen: erste Messe',
  'In Commemoratione Omnium Fidelium Defunctorum Ad secundam Missam':
      'All Souls: Second Mass|Fiéis Defuntos: Segunda Missa|Fieles Difuntos: Segunda Misa|Commémoraison des fidèles défunts: deuxième messe|Allerseelen: zweite Messe',
  'In Commemoratione Omnium Fidelium Defunctorum Ad tertiam Missam':
      'All Souls: Third Mass|Fiéis Defuntos: Terceira Missa|Fieles Difuntos: Tercera Misa|Commémoraison des fidèles défunts: troisième messe|Allerseelen: dritte Messe',
  'In Dedicatione Basilicæ Ss. Salvatoris':
      'Dedication of the Basilica of the Most Holy Saviour|Dedicação da Basílica do Santíssimo Salvador|Dedicación de la Basílica del Santísimo Salvador|Dédicace de la basilique du Très-Saint-Sauveur|Weihe der Lateranbasilika',
  'In Dedicatione Basilicarum Ss. Apostolorum Petri et Pauli':
      'Dedication of the Basilicas of Sts. Peter and Paul|Dedicação das Basílicas de S. Pedro e S. Paulo|Dedicación de las Basílicas de San Pedro y San Pablo|Dédicace des basiliques de Saint-Pierre et de Saint-Paul|Weihe der Basiliken St. Peter und St. Paul',
  'In Presentatione Beatæ Mariæ Virginis':
      'Presentation of the Blessed Virgin Mary|Apresentação de Nossa Senhora|Presentación de la Santísima Virgen|Présentation de la Sainte Vierge|Mariä Opferung',
  'In Conceptione Immaculata Beatæ Mariæ Virginis':
      'Immaculate Conception of the Blessed Virgin Mary|Imaculada Conceição de Nossa Senhora|Inmaculada Concepción de la Santísima Virgen|Immaculée Conception de la Sainte Vierge|Mariä Unbefleckte Empfängnis',
  'Beatæ Mariæ Virginis Reginæ':
      'Queenship of the Blessed Virgin Mary|Nossa Senhora Rainha|Santa María Virgen Reina|Sainte Marie Reine|Maria Königin',
  'In Cathedra S. Petri Apostoli':
      'Chair of St. Peter|Cátedra de S. Pedro|Cátedra de San Pedro|Chaire de saint Pierre|Petri Stuhlfeier',
  'In Conversione S. Pauli Apostoli':
      'Conversion of St. Paul|Conversão de S. Paulo|Conversión de San Pablo|Conversion de saint Paul|Pauli Bekehrung',
  'In Commemoratione S. Pauli Apostoli':
      'Commemoration of St. Paul|Comemoração de S. Paulo|Conmemoración de San Pablo|Commémoraison de saint Paul|Gedächtnis des hl. Paulus',
  'In Vigilia S. Joannis Baptistæ':
      'Vigil of St. John the Baptist|Vigília de S. João Batista|Vigilia de San Juan Bautista|Vigile de saint Jean-Baptiste|Vigil des hl. Johannes des Täufers',
  'In Nativitate S. Joannis Baptistæ':
      'Nativity of St. John the Baptist|Natividade de S. João Batista|Natividad de San Juan Bautista|Nativité de saint Jean-Baptiste|Geburt Johannes’ des Täufers',
  'In Vigilia Ss. Petri et Pauli Apostolorum':
      'Vigil of Sts. Peter and Paul|Vigília de S. Pedro e S. Paulo|Vigilia de San Pedro y San Pablo|Vigile des saints Pierre et Paul|Vigil der hll. Petrus und Paulus',
  'SS. Apostolorum Petri et Pauli':
      'Sts. Peter and Paul, Apostles|S. Pedro e S. Paulo, Apóstolos|San Pedro y San Pablo, Apóstoles|Saints Pierre et Paul, apôtres|Hll. Petrus und Paulus, Apostel',
  'S. Joseph Opificis':
      'St. Joseph the Worker|S. José Operário|San José Obrero|Saint Joseph artisan|Hl. Josef der Arbeiter',
  'S. Joseph Sponsi B.M.V. Confessoris':
      'St. Joseph, Spouse of the Blessed Virgin Mary|S. José, Esposo de Nossa Senhora|San José, Esposo de la Santísima Virgen|Saint Joseph, époux de la Sainte Vierge|Hl. Josef, Bräutigam der Gottesmutter',
  'S. Joachim Confessoris, Patris B. M. V.':
      'St. Joachim, Father of the Blessed Virgin Mary|S. Joaquim, Pai de Nossa Senhora|San Joaquín, Padre de la Santísima Virgen|Saint Joachim, père de la Sainte Vierge|Hl. Joachim, Vater der Gottesmutter',
  'S. Annæ Matris B.M.V.':
      'St. Anne, Mother of the Blessed Virgin Mary|Sta. Ana, Mãe de Nossa Senhora|Santa Ana, Madre de la Santísima Virgen|Sainte Anne, mère de la Sainte Vierge|Hl. Anna, Mutter der Gottesmutter',
  'S. Raphaëlis Archangeli':
      'St. Raphael the Archangel|S. Rafael Arcanjo|San Rafael Arcángel|Saint Raphaël archange|Hl. Erzengel Raphael',
  'S. Mariæ Magdalenæ Pœnitentis':
      'St. Mary Magdalen, Penitent|Sta. Maria Madalena, Penitente|Santa María Magdalena, Penitente|Sainte Marie-Madeleine, pénitente|Hl. Maria Magdalena, Büßerin',
  'S. Elisabeth Reg. Portugaliæ Viduæ':
      'St. Elizabeth, Queen of Portugal, Widow|Sta. Isabel, Rainha de Portugal, Viúva|Santa Isabel, Reina de Portugal, Viuda|Sainte Élisabeth, reine de Portugal, veuve|Hl. Elisabeth, Königin von Portugal, Witwe',
  'S. Ludovici Regis Franciæ Confessoris':
      'St. Louis, King of France, Confessor|S. Luís, Rei de França, Confessor|San Luis, Rey de Francia, Confesor|Saint Louis, roi de France, confesseur|Hl. Ludwig, König von Frankreich, Bekenner',
  'S. Stephani Hungariæ Regis Confessoris':
      'St. Stephen, King of Hungary, Confessor|S. Estêvão, Rei da Hungria, Confessor|San Esteban, Rey de Hungría, Confesor|Saint Étienne, roi de Hongrie, confesseur|Hl. Stephan, König von Ungarn, Bekenner',
  'S. Margaritæ Reginæ Viduæ':
      'St. Margaret, Queen of Scotland, Widow|Sta. Margarida, Rainha da Escócia, Viúva|Santa Margarita, Reina de Escocia, Viuda|Sainte Marguerite, reine d’Écosse, veuve|Hl. Margareta, Königin von Schottland, Witwe',
  'S. Eduardi Regis Confessoris':
      'St. Edward, King, Confessor|S. Eduardo, Rei, Confessor|San Eduardo, Rey, Confesor|Saint Édouard, roi, confesseur|Hl. Eduard, König, Bekenner',
  'S. Henrici Imperatoris Confessoris':
      'St. Henry, Emperor, Confessor|S. Henrique, Imperador, Confessor|San Enrique, Emperador, Confesor|Saint Henri, empereur, confesseur|Hl. Heinrich, Kaiser, Bekenner',
  'S. Wenceslai Ducis et Martyris':
      'St. Wenceslaus, Duke and Martyr|S. Venceslau, Duque e Mártir|San Wenceslao, Duque y Mártir|Saint Venceslas, duc et martyr|Hl. Wenzel, Herzog und Märtyrer',
  'Ss. Septem Fundatorum Ordinis Servorum B. M. V.':
      'Seven Holy Founders of the Servites|Sete Santos Fundadores dos Servitas|Siete Santos Fundadores de los Servitas|Sept saints fondateurs des Servites|Sieben heilige Gründer des Servitenordens',
  'Ss. Septem Fratrum Martyrum, ac Rufinæ et Secundæ Virginum et Martyrum':
      'Seven Holy Brothers, Martyrs, and Sts. Rufina and Secunda, Virgins and Martyrs|Sete Santos Irmãos, Mártires, e Stas. Rufina e Segunda, Virgens e Mártires|Siete Santos Hermanos, Mártires, y Santas Rufina y Segunda, Vírgenes y Mártires|Sept saints Frères, martyrs, et saintes Rufine et Seconde, vierges et martyres|Sieben hll. Brüder, Märtyrer, und hll. Rufina und Secunda, Jungfrauen und Märtyrinnen',
  'Ss. Nazarii et Celsi Martyrum, Victoris I Papæ et Martyris ac Innocentii I Papæ et Confessoris':
      'Sts. Nazarius and Celsus, Martyrs, Victor I, Pope and Martyr, and Innocent I, Pope and Confessor|Ss. Nazário e Celso, Mártires, Vítor I, Papa e Mártir, e Inocêncio I, Papa e Confessor|Santos Nazario y Celso, Mártires, Víctor I, Papa y Mártir, e Inocencio I, Papa y Confesor|Saints Nazaire et Celse, martyrs, Victor Ier, pape et martyr, et Innocent Ier, pape et confesseur|Hll. Nazarius und Celsus, Märtyrer, Viktor I., Papst und Märtyrer, und Innozenz I., Papst und Bekenner',
  'Ss. Nerei, Achillei et Domitillæ Virg. atque Pancratii Martyrum':
      'Sts. Nereus, Achilleus, Domitilla, Virgin, and Pancras, Martyrs|Ss. Nereu, Aquileu, Domitila, Virgem, e Pancrácio, Mártires|Santos Nereo, Aquiles, Domitila, Virgen, y Pancracio, Mártires|Saints Nérée, Achillée, Domitille, vierge, et Pancrace, martyrs|Hll. Nereus, Achilleus, Domitilla, Jungfrau, und Pankratius, Märtyrer',
  'Ss. Cornelii Papæ et Cypriani Episcopi, Martyrum':
      'Sts. Cornelius, Pope, and Cyprian, Bishop, Martyrs|Ss. Cornélio, Papa, e Cipriano, Bispo, Mártires|Santos Cornelio, Papa, y Cipriano, Obispo, Mártires|Saints Corneille, pape, et Cyprien, évêque, martyrs|Hll. Cornelius, Papst, und Cyprian, Bischof, Märtyrer',
  'S. Januarii Episcopi et Sociorum Martyrum':
      'St. Januarius, Bishop, and Companions, Martyrs|S. Januário, Bispo, e Companheiros, Mártires|San Jenaro, Obispo, y Compañeros, Mártires|Saint Janvier, évêque, et ses compagnons, martyrs|Hl. Januarius, Bischof, und Gefährten, Märtyrer',
  'Ss. Perpetuæ et Felicitatis Martyrum':
      'Sts. Perpetua and Felicity, Martyrs|Stas. Perpétua e Felicidade, Mártires|Santas Perpetua y Felicidad, Mártires|Saintes Perpétue et Félicité, martyres|Hll. Perpetua und Felicitas, Märtyrinnen',
  'S. Stephani Protomartyris':
      'St. Stephen, Protomartyr|S. Estêvão, Protomártir|San Esteban, Protomártir|Saint Étienne, premier martyr|Hl. Stephanus, Erzmärtyrer',
  'De missa chrismatis':
      'Chrism Mass (blessing of the holy oils)|Missa Crismal (bênção dos santos óleos)|Misa crismal (bendición de los santos óleos)|Messe chrismale (bénédiction des saintes huiles)|Chrisammesse (Weihe der heiligen Öle)',
};
