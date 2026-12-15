/// Feasts of particular calendars: Masses Divinum Officium has for feasts
/// outside the general calendar of 1962, offered on their date beside the
/// day's Mass where the 1960 rubrics would let a particular calendar say
/// them (DO's own precedence decides, `tools/do/golden.pl`).
///
/// Each file with the region it is kept for (its key in the app's
/// `labels.dart`, `local-REGION`): `usa`, DO's calendar "Rubrics 1960 - 2020
/// USA" (Saints added to the 1962 Missal by the decree *Cum sanctissima* of
/// 2020, and a few older ones); `america`, Our Lady of Guadalupe, patroness
/// of the Americas; `poland`, the Polish proper; `brazil`, the Brazilian
/// proper DO's Office has (`horas/Latin/Sancti/Brasilia/`, its Masses this
/// missal's files from D. Beda Keckeisen's *Missal Quotidiano*, 1947: only
/// their Latin, the Church's text; DO's Finding of the Holy Cross, which
/// Brazil kept); `bohemia`; `local` for a
/// Mass DO keeps for no calendar of its own (the Missal's "pro aliquibus
/// locis").
///
/// Their Latin titles and classes are this missal's (`tools/data/do/missa/
/// Latin/Sancti/FILE.txt`: DO gives some in English, the Polish files none):
/// III class, but the Polish proper's patrons, of the I class. Left out: the
/// files of older rubrics (octaves, vigils and feasts the reform of 1955 and
/// 1960 removed), Masses the general calendar has on another date (DO's USA
/// calendar moves St Turibius, St John I, St Eusebius, the Holy Name, the
/// North American Martyrs), and files without texts (08-14n, 10-10pl,
/// 11-20pl, 12-02pl, 09-28AV, 05-01cist).
library;

const localFeasts = <String, String>{
  'Sancti/02-04br': 'brazil',
  'Sancti/05-03t': 'brazil',
  'Sancti/07-09br': 'brazil',
  'Sancti/07-15br': 'brazil',
  'Sancti/10-01br': 'brazil',
  'Sancti/10-12br': 'brazil',
  'Sancti/11-17br': 'brazil',
  // The Thursday after the Sacred Heart's Friday.
  'Tempora/Pent03-4br': 'brazil',
  // The 1962 Missal's own "Missae pro aliquibus locis" (pp. [138] ff.),
  // this missal's files from its page images: a Common with prayers of
  // their own.
  'Sancti/01-23loc': 'local',
  'Sancti/05-30loc': 'local',
  'Sancti/06-09loc': 'local',
  'Sancti/07-09loc': 'local',
  'Sancti/08-03loc': 'local',
  'Sancti/08-13loc': 'local',
  'Sancti/09-04loc': 'local',
  'Sancti/09-04locb': 'local',
  'Sancti/10-01loc': 'local',
  'Sancti/03-15pl': 'poland',
  'Sancti/03-17pl': 'poland',
  'Sancti/04-23pl': 'poland',
  'Sancti/04-28n': 'usa',
  'Sancti/05-02AV': 'bohemia',
  'Sancti/05-03pl': 'poland',
  'Sancti/05-04pl': 'poland',
  'Sancti/05-08pl': 'poland',
  'Sancti/05-13n': 'usa',
  'Sancti/05-16n': 'local',
  'Sancti/05-16pl': 'poland',
  'Sancti/05-21n': 'usa',
  'Sancti/05-22n': 'usa',
  'Sancti/05-23': 'local',
  'Sancti/05-24pl': 'poland',
  'Sancti/06-03n': 'usa',
  'Sancti/06-10pl': 'poland',
  'Sancti/06-15pl': 'poland',
  'Sancti/06-22n': 'usa',
  'Sancti/06-30n': 'local',
  'Sancti/07-06n': 'usa',
  'Sancti/07-09n': 'usa',
  'Sancti/07-13pl': 'poland',
  'Sancti/07-15pl': 'poland',
  'Sancti/07-18pl': 'poland',
  'Sancti/07-20pl': 'poland',
  'Sancti/07-24n': 'usa',
  'Sancti/07-24pl': 'poland',
  'Sancti/08-07n': 'local',
  'Sancti/08-09n': 'usa',
  'Sancti/08-13n': 'local',
  'Sancti/08-26pl': 'poland',
  'Sancti/09-01pl': 'poland',
  'Sancti/09-07pl': 'poland',
  'Sancti/09-09n': 'usa',
  'Sancti/09-20n': 'usa',
  'Sancti/09-23n': 'usa',
  'Sancti/09-25pl': 'poland',
  'Sancti/09-26n': 'usa',
  'Sancti/10-01pl': 'poland',
  'Sancti/10-09pl': 'poland',
  'Sancti/10-21pl': 'poland',
  'Sancti/10-25n': 'usa',
  'Sancti/11-03n': 'usa',
  'Sancti/11-12pl': 'poland',
  'Sancti/11-13pl': 'poland',
  'Sancti/11-17pl': 'poland',
  'Sancti/11-24n': 'local',
  'Sancti/12-04pl': 'poland',
  'Sancti/12-09n': 'usa',
  'Sancti/12-12n': 'america',
};

/// [localFeasts] by date (`MM-DD`) or day of the Temporal
/// (`Tempora/Pent03-4`), as `golden.pl` reads them.
Map<String, List<String>> localFeastsByDate() {
  final byDate = <String, List<String>>{};
  for (final file in localFeasts.keys) {
    final key = file.startsWith('Tempora/')
        ? file.replaceFirst(RegExp(r'[a-z]+$'), '')
        : file.substring(7, 12);
    (byDate[key] ??= []).add(file);
  }
  return byDate;
}
