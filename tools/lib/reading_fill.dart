/// Readings (Epistles, Lessons, Gospels) that Divinum Officium has not
/// translated, filled from a public-domain Bible by their references.
///
/// A Missal reading has a title ("Léctio Isaíæ Prophétæ", or the Gospel's
/// announcement), its reference (`Is 7:10-15`) and the text, which opens
/// with a formula ("In illo témpore:", "Fratres:"...). The filled reading
/// keeps that shape: the title as DO's own translations write it, the
/// reference, and the formula followed by the Bible's verses. Each filled
/// block names its source (`Block.source`) so the app can say so.
library;

import 'bible.dart';
import 'languages.dart';
import 'latin_titles.dart';
import 'model.dart';
import 'propers_import.dart';
import 'vernacular_rubrics.dart';

/// Sections that are readings.
final readingSection = RegExp(r'^(Lectio(L\d)?|Evangelium)$');

/// The opening formulas of the readings, in each translation.
const _formulas = <String, Map<String, String>>{
  'in illo tempore': {
    'en': 'At that time',
    'pt': 'Naquele tempo',
    'es': 'En aquel tiempo',
    'fr': 'En ce temps-là',
    'de': 'In jener Zeit',
  },
  'in diebus illis': {
    'en': 'In those days',
    'pt': 'Naqueles dias',
    'es': 'En aquellos días',
    'fr': 'En ces jours-là',
    'de': 'In jenen Tagen',
  },
  'fratres': {
    'en': 'Brethren',
    'pt': 'Irmãos',
    'es': 'Hermanos',
    'fr': 'Mes Frères',
    'de': 'Brüder',
  },
  'carissimi': {
    'en': 'Dearly beloved',
    'pt': 'Caríssimos',
    'es': 'Carísimos',
    'fr': 'Mes bien-aimés',
    'de': 'Geliebteste',
  },
  'carissime': {
    'en': 'Dearly beloved',
    'pt': 'Caríssimo',
    'es': 'Carísimo',
    'fr': 'Mon bien-aimé',
    'de': 'Geliebtester',
  },
  'haec dicit dominus deus': {
    'en': 'Thus saith the Lord God',
    'pt': 'Isto diz o Senhor Deus',
    'es': 'Esto dice el Señor Dios',
    'fr': 'Voici ce que dit le Seigneur Dieu',
    'de': 'So spricht Gott der Herr',
  },
  'haec dicit dominus': {
    'en': 'Thus saith the Lord',
    'pt': 'Isto diz o Senhor',
    'es': 'Esto dice el Señor',
    'fr': 'Voici ce que dit le Seigneur',
    'de': 'So spricht der Herr',
  },
};

/// [plainLatin] without a final stop: how the tables here key a line.
String _plain(String s) =>
    plainLatin(s).replaceAll(RegExp(r'[.\s]+$'), '').trim();

/// Lines a reading may end with after its text: the response to a lesson
/// of the Ember Saturdays and vigils, the Ascension's rubric.
const _endings = <String, Map<String, String>>{
  'deo gratias': {
    'en': 'Thanks be to God.',
    'pt': 'Graças a Deus.',
    'es': 'Demos gracias a Dios.',
    'fr': 'Rendons grâces à Dieu.',
    'de': 'Dank sei Gott.',
  },
  'dicto evangelio exstinguitur cereus paschalis': {
    'en': 'After the Gospel the Paschal candle is extinguished.',
    'pt': 'Dito o Evangelho, apaga-se o Círio pascal.',
    'es': 'Dicho el Evangelio, se apaga el Cirio pascual.',
    'fr': 'Après l’Évangile, on éteint le cierge pascal.',
    'de': 'Nach dem Evangelium wird die Osterkerze ausgelöscht.',
  },
};

/// A Latin reading split into its parts, or null if it has another shape.
/// [ending] is what follows the text ([_endings]); [extra] whether anything
/// else does (a second passage, as the hymn after Daniel's lesson).
({
  String title,
  String reference,
  Passage passage,
  String? formula,
  String body,
  List<Line> ending,
  bool extra,
})?
_parts(Block b) {
  final spoken = b.lines.where((l) => l.kind.isSpoken).toList();
  final cite = b.lines.where((l) => l.kind == Kind.rubric).firstOrNull;
  if (spoken.length < 2 || cite == null) return null;
  final passage = parseReference(cite.text);
  if (passage == null) return null;
  final body = _plain(spoken[1].text);
  final formula = _formulas.keys
      .where((f) => body.startsWith('$f:') || body.startsWith('$f,'))
      .firstOrNull;
  final after = b.lines.skip(b.lines.indexOf(spoken[1]) + 1).toList();
  final ending = [
    for (final l in after)
      if (_endings.containsKey(_plain(l.text))) l,
  ];
  return (
    title: spoken.first.text,
    reference: cite.text,
    passage: passage,
    formula: formula,
    body: spoken[1].text,
    ending: ending,
    extra: ending.length < after.length,
  );
}

/// A Latin text's words as the Vulgate's editions spell them alike (no
/// accents, j → i, v → u).
List<String> _words(String latin) => plainLatin(
  latin,
).replaceAll('j', 'i').replaceAll('v', 'u').split(RegExp('[^a-z]+'));

/// A Latin text's words of four letters or more, by their first four.
Set<String> _stems(String latin) => {
  for (final w in _words(latin))
    if (w.length >= 4) w.substring(0, 4),
};

/// Pairs of consecutive words (of two letters or more, by their first four):
/// what a verse the Missal does not read shares with it only by chance.
Set<String> _pairs(String latin) {
  final w = [
    for (final w in _words(latin))
      if (w.length >= 2) w.length > 4 ? w.substring(0, 4) : w,
  ];
  return {for (var i = 0; i + 1 < w.length; i++) '${w[i]} ${w[i + 1]}'};
}

/// The verses of [verses] the Missal's Latin [missal] reads, chosen by the
/// Bible's own Latin ([latin]): a verse of the reference's range the Missal
/// leaves out (John 19:36-37 of the Sacred Heart's Gospel) is dropped; a
/// verse read in part (Joel 2:32a) is kept whole. Null when the Missal's
/// text is not the Bible's verses: a selection of phrases (the Lessons of
/// Confessors from Ecclesiasticus 44-45) or another wording.
Map<(int, int), String>? _missalVerses(
  Map<(int, int), String> verses,
  Map<(int, int), String> latin,
  String missal,
) {
  final readPairs = _pairs(missal);
  double pairShare(String s) {
    final p = _pairs(s);
    return p.isEmpty ? 1 : p.intersection(readPairs).length / p.length;
  }

  // Kept as well: the first verse, which the Missal adapts to open the
  // reading ("Oravit Azarias Dominum, dicens" for "Stans autem Azarias
  // oravit sic"), and verses too short to tell (Allioli's Latin has lost
  // its œ: "Non mchaberis").
  final kept = {
    for (final MapEntry(:key, :value) in verses.entries)
      if (key == verses.keys.first ||
          latin[key] == null ||
          _pairs(latin[key]!).length < 3 ||
          pairShare(latin[key]!) >= 0.1)
        key: value,
  };
  final read = _stems(missal);
  final bible = _stems([for (final k in kept.keys) ?latin[k]].join(' '));
  // Most of the Bible's words in the Missal's, most of the Missal's in the
  // Bible's.
  if (bible.isNotEmpty &&
          bible.intersection(read).length / bible.length < 0.7 ||
      read.isNotEmpty && read.intersection(bible).length / read.length < 0.6) {
    return null;
  }
  return kept;
}

/// What filling one language did.
class FillResult {
  final filled = <String>[]; // "file [section]"
  final skipped = <String>[]; // with the reason

  /// OCR'd texts used after automatic repair, with the changes made.
  final repaired = <String>[]; // "file [section]: RANT → Grant; ..."

  /// Texts found by the looser, whole-text match (see missal_fill.dart).
  final loose = <String>[];

  /// The text of each held-back OCR text, by "file [section]", for checking.
  final heldText = <String, String>{};

  /// Texts whose misread words a second OCR of the book read rightly.
  final merged = <String>[];

  /// Texts filled from translations assembled by hand (missal_texts.dart).
  final assembled = <String>[];

  /// Readings of some of their reference's verses (see [_missalVerses]).
  final chosen = <String>[]; // "file [section]: ... without 44:18, ..."

  /// DO's readings kept where the Bible could not give them
  /// (`--public-domain-first`): "file [section]".
  final keptDo = <String>[];

  /// Openings changed by [_ruleOpening]: "file [section]: before → after".
  final opened = <String>[];

  /// Readings whose last verse the Missal ends early ([_endAsMissal]):
  /// "file [section]: … what was cut".
  final ended = <String>[];
}

/// Fills the readings of [translated] (language [lang]) that [latin] has
/// and it lacks, from [bible].
FillResult fillReadings(
  String lang,
  Bible bible,
  Map<String, ProperFile> latin,
  Map<String, ProperFile> translated, {
  Bible? vulgate,

  /// How the translation titles its readings, if learned before its own
  /// readings were taken out (`--public-domain-first`).
  String? Function(Block latinReading, String section)? titles,
}) {
  final titleOf = titles ?? readingTitles(latin, translated);

  final result = FillResult();
  for (final MapEntry(key: id, value: f) in latin.entries) {
    for (final MapEntry(key: name, value: la) in f.sections.entries) {
      if (!readingSection.hasMatch(name)) continue;
      if (translated[id]?.sections[name] != null) continue;
      final label = '$id [$name]';
      final parts = _parts(la);
      if (parts == null) {
        result.skipped.add('$label: no reference');
        continue;
      }
      if (parts.extra) {
        result.skipped.add('$label: more than one passage');
        continue;
      }
      // DO writes "Jud" for Judith and for Jude, "Eccles." for
      // Ecclesiasticus: the other book if the first lacks the verses.
      final passage = [
        parts.passage,
        if (_otherBook[parts.passage.book] case final other?)
          Passage(other, parts.passage.ranges),
      ].where((p) => bible.verses(p) != null).firstOrNull;
      if (passage == null) {
        result.skipped.add('$label: ${parts.reference} not in ${bible.name}');
        continue;
      }
      var verses = bible.verses(passage)!;
      if (bible.latin?.verses(passage) case final latin?) {
        final all = verses;
        final chosen = _missalVerses(all, latin, parts.body);
        if (chosen == null) {
          result.skipped.add(
            '$label: the Missal\'s text is not the verses of '
            '${parts.reference}',
          );
          continue;
        }
        verses = chosen;
        if (verses.length < all.length) {
          final left = [
            for (final (c, v) in all.keys)
              if (!verses.containsKey((c, v))) '$c:$v',
          ];
          result.chosen.add(
            '$label: ${parts.reference} without ${left.join(', ')}',
          );
        }
      }
      // Where the Missal ends inside the last verse (Acts 10:48 without
      // "Then they asked him to stay some days"), the Bible's verse ends
      // there too.
      if ((bible.latin ?? vulgate)?.verses(passage) case final latinVerses?
          when verses.isNotEmpty) {
        final last = verses.keys.last;
        if (latinVerses[last] case final latinLast?) {
          if (_endAsMissal(verses[last]!, latinLast, parts.body) case (
            final kept,
            final cut,
          )) {
            verses = {...verses, last: kept};
            result.ended.add('$label: …$cut');
          }
        }
      }
      var text = verses.values.join(' ');
      if (lang == 'de') {
        // Allioli's verse joins: a stop before a comma's word, "?." and ";.".
        text = text
            .replaceAllMapped(
              RegExp(r'(?<=[a-zäöüß]{2})\.(\s+)(?=[a-zäöüß])'),
              (m) => ',${m[1]}',
            )
            .replaceAllMapped(RegExp(r'([,;?!])\.(?=\s|$)'), (m) => m[1]!);
      }
      if (lang == 'fr') text = _frenchJoins(text, bible);
      final formula = parts.formula == null
          ? null
          : _formulas[parts.formula]![lang];
      final withFormula =
          formula != null &&
          !text.toLowerCase().startsWith(formula.toLowerCase());
      // The Missal's opening, where it reads part of the first verse or
      // names who speaks: the Bible's own first words, or as they stand
      // after the formula ("In jener Zeit:"), which drops a leading "Und".
      var body = withFormula ? _afterFormula(text, lang) : text;
      var handWritten = false;
      for (final (from, to) in _openings[lang] ?? const <(String, String)>[]) {
        handWritten = text.startsWith(from) || body.startsWith(from);
        if (text.startsWith(from)) {
          text = to + text.substring(from.length);
          body = withFormula ? _afterFormula(text, lang) : text;
          openingsUsed.add(from);
          break;
        }
        if (body.startsWith(from)) {
          body = to + body.substring(from.length);
          openingsUsed.add(from);
          break;
        }
      }
      if (!handWritten) {
        final ruled = _ruleOpening(lang, parts.body, parts.formula, body);
        if (ruled != body) {
          String head(String s) => s.length > 70 ? '${s.substring(0, 70)}…' : s;
          result.opened.add('$label: ${head(body)} → ${head(ruled)}');
          body = ruled;
        }
      }
      for (final (from, to) in _passages[lang] ?? const <(String, String)>[]) {
        if (body.contains(from)) {
          body = body.replaceAll(from, to);
          openingsUsed.add(from);
        }
      }
      // In a language that translates the Latin's titles, so; else as
      // DO's translation writes them.
      final title =
          languageByCode(lang).fromLatin?.call(parts.title) ??
          titleOf(la, name) ??
          (lang == 'es' ? spanishEpistleTitle(parts.title) : null);
      if (title == null) {
        result.skipped.add('$label: no translated title for "${parts.title}"');
        continue;
      }
      final block = Block(null)
        ..source = bible.name
        ..lines.addAll([
          Line(Kind.text, title),
          Line(Kind.rubric, parts.reference),
          Line(
            Kind.text,
            withFormula ? _withFormula(lang, formula, body, bible) : body,
          ),
          for (final l in parts.ending)
            Line(l.kind, _endings[_plain(l.text)]![lang]!),
        ]);
      (translated[id] ??= ProperFile(id)).sections[name] = block;
      result.filled.add(label);
    }
  }
  return result;
}

/// How the Missal opens a reading a Bible gives from the start of its first
/// verse: the part of the verse it reads (1 Peter 2:21 from "Christus passus
/// est"), the words it adds to say who speaks ("Dixit Jesus discipulis
/// suis"). By language: the Bible's opening → the Missal's, each checked
/// against the Latin.
const _openings = <String, List<(String, String)>>{
  'es': [
    // The Old Testament readings filled from Torres Amat's Bible, and the
    // Epistles of St James, St John and St Jude from Scío's, where the
    // Missal opens inside a verse or after the Bible's own address (read
    // against the Missal's Latin, 2026-11-26).
    // Ezek 34:11, "Hæc dicit Dóminus Deus: Ecce, ego ipse".
    ('Porque esto dice el Señor Dios: He aquí', 'He aquí'),
    // Ecclus 51:1 without the chapter's title, "Confitébor tibi".
    ('Oración de Jesús hijo de Sirach. Te glorificaré', 'Te glorificaré'),
    // Dan 3:49, "Angelus Dómini descéndit" (the Missal leaves out 47-48).
    (
      'Alzábase la llama sobre el horno cuarenta y nueve codos: Y se extendió, y abrazó a los Caldeos que halló cerca del horno. Y el Ángel del Señor habiendo',
      'El Ángel del Señor habiendo',
    ),
    // 1 John 2:14b, "Scribo vobis, júvenes".
    (
      'Os escribo a vosotros, o niños, porque habéis conocido al Padre. Os escribo, o jóvenes,',
      'Os escribo, oh jóvenes,',
    ),
    // 1 John 3:10b, "Omnis qui non est justus".
    (
      'En esto son conocidos los hijos de Dios, y los hijos del diablo. Todo aquel',
      'Todo aquel',
    ),
    // After the Missal's "Caríssimi": Jude 1:17, 1 John 3:13, James 1:2.
    ('Mas vosotros, carísimos, acordaos', 'Acordaos'),
    ('No extrañéis, hermanos, si', 'No extrañéis si'),
    ('Hermanos mios, tened por sumo gozo', 'Tened por sumo gozo'),
    // Mk 16:1, "María Magdaléne et María Jacóbi..."
    ('Y como pasó el sábado, María Magdalena', 'María Magdalena'),
    (
      'Yo soy el buen Pastor. El buen Pastor',
      'Dijo Jesús a los fariseos: Yo soy el buen Pastor. El buen Pastor',
    ),
    // 1 Pet 2:21, "Christus passus est pro nobis".
    (
      'Pues para esto fuisteis llamados, puesto que Cristo padeció también por nosotros',
      'Cristo padeció por nosotros',
    ),
    (
      'Un poco, y ya no me veréis: y otro poco, y me veréis: porque Voy al Padre.',
      'Dijo Jesús a sus discípulos: Un poco, y ya no me veréis: y otro poco, y me veréis: porque voy al Padre.',
    ),
    // 1 Pet 2:11, after the Missal's "Carissimi".
    ('Ruégoos, muy amados míos, como', 'Ruégoos, como'),
    // Jn 16:5, "Vado ad eum, qui misit me".
    (
      'No os dije éstas cosas al principio, porque estaba con vosotros, Mas ahora voy',
      'Dijo Jesús a sus discípulos: Voy',
    ),
    // Jn 16:23, "Amen, amen, dico vobis".
    (
      'Y en aquel día no me preguntaréis nada. En verdad',
      'Dijo Jesús a sus discípulos: En verdad',
    ),
    (
      'Pero cuando viniere el Consolador',
      'Dijo Jesús a sus discípulos: Cuando viniere el Consolador',
    ),
    // 1 Pet 4:7, "Estóte prudéntes".
    (
      'Mas el fin de todas las cosas se ha acercado. Por tanto sed prudentes',
      'Sed prudentes',
    ),
    // Mk 16:14, "Recumbéntibus úndecim discípulis, appáruit illis Jesus".
    (
      'Finalmente estando sentados a la mesa los once, se les apareció:',
      'Estando sentados a la mesa los once discípulos, se les apareció Jesús:',
    ),
    // Rev 7:2, "Ecce, ego Joánnes vidi álterum Angelum".
    (
      'Vi a otro Angel que subía',
      'He aquí que yo, Juan, vi a otro Ángel que subía',
    ),
  ],
  // As they stand after "In jener Zeit:" (Allioli; the Sundays, 2026-11).
  'de': [
    // The major feasts (2026-11).
    // Luke 1:26, "Missus est Angelus Gábriel".
    (
      'Im sechsten Monate aber ward der Engel Gabriel von Gott gesandt',
      'Der Engel Gabriel ward von Gott gesandt',
    ),
    // Isaiah 7:10, "Locútus est Dóminus ad Achaz".
    ('Der Herr redete weiter zu Achaz', 'Der Herr redete zu Achaz'),
    // Mark 16:14, "Recumbéntibus úndecim discípulis, appáruit illis Jesus".
    (
      'Zuletzt erschien er den Elf, als sie zu Tische saßen;',
      'Als die elf Jünger zu Tische saßen, erschien ihnen Jesus;',
    ),
    ('Damit nun die Leiber', 'Damit die Leiber'),
    (
      'Zu derselben Zeit legte König Herodes Hand an',
      'König Herodes legte Hand an',
    ),
    // Luke 1:41, "Repléta est Spíritu Sancto Elísabeth".
    (
      'Es begab sich, sobald Elisabeth den Gruß Marias hörte, hüpfte das Kind freudig in ihrem Leibe auf, und Elisabeth ward erfüllet von dem heiligen Geiste.',
      'Elisabeth ward erfüllet von dem heiligen Geiste.',
    ),
    (
      'Da beteten alle den Herrn an und sprachen zu ihr: Der Herr hat dich',
      'Der Herr hat dich',
    ),
    // John 18:33, "Dixit Pilátus ad Jesum".
    (
      'Da ging Pilatus wieder in das Gerichtshaus hinein, rief Jesus, und sprach zu ihm:',
      'Pilatus sprach zu Jesus:',
    ),
    // Colossians 1:12, "Grátias ágimus Deo Patri".
    (
      'indem wir Gott, dem Vater, Dank sagen,',
      'Wir sagen Gott, dem Vater, Dank,',
    ),
    // Revelation 7:2, "Ecce, ego Joánnes vidi".
    (
      'Ich sah einen anderen Engel',
      'Siehe, ich, Johannes, sah einen anderen Engel',
    ),
    // Luke 2:1, "Exiit edíctum a Cæsare Augústo".
    (
      'Es geschah aber in denselben Tagen, dass vom Kaiser Augustus ein Befehl ausging,',
      'Es ging vom Kaiser Augustus ein Befehl aus,',
    ),
    // Luke 2:15, "Pastóres loquebántur ad ínvicem".
    (
      'Und es geschah, als die Engel von ihnen hinweggegangen waren in den Himmel, sprachen die Hirten zueinander:',
      'Die Hirten sprachen zueinander:',
    ),
    // Ecclus 45:1, "Diléctus Deo et homínibus" (the Missal leaves out Moses).
    (
      'Moses war von Gott und Menschen geliebt',
      'Er war von Gott und Menschen geliebt',
    ),
    // Gospels.
    ('Als er in das Schifflein stieg', 'Als Jesus in das Schifflein stieg'),
    (
      'Ein anderes Gleichnis legte er ihnen vor, und sprach: Das Himmelreich ist gleich geworden',
      'Jesus sagte zu dem Volke dieses Gleichnis: Das Himmelreich ist gleich geworden',
    ),
    (
      'Ein anderes Gleichnis legte er ihnen vor, und sprach: Das Himmelreich ist gleich einem Senfkörnlein',
      'Jesus sagte zu dem Volke dieses Gleichnis: Das Himmelreich ist gleich einem Senfkörnlein',
    ),
    (
      'Es werden Zeichen an Sonne',
      'Jesus sprach zu seinen Jüngern: Es werden Zeichen an Sonne',
    ),
    ('Als aber Johannes im Gefängnisse', 'Als Johannes im Gefängnisse'),
    (
      'Dieses ist das Zeugnis des Johannes, als die Juden von Jerusalem Priester und Leviten an ihn sandten, um ihn zu fragen:',
      'Die Juden sandten von Jerusalem Priester und Leviten zu Johannes, um ihn zu fragen:',
    ),
    (
      'Sein Vater und seine Mutter waren voll Verwunderung',
      'Joseph und Maria, die Mutter Jesu, waren voll Verwunderung',
    ),
    ('Als er nun zwölf Jahre alt war', 'Als Jesus zwölf Jahre alt war'),
    (
      'Als er aber vom Berge herabgestiegen war',
      'Als Jesus vom Berge herabgestiegen war',
    ),
    (
      'Das Himmelreich ist gleich einem Hausvater',
      'Jesus sagte zu seinen Jüngern dieses Gleichnis: Das Himmelreich ist gleich einem Hausvater',
    ),
    (
      'Als aber sehr viel Volk zusammenkam und aus den Städten zu ihm herbeieilte',
      'Als sehr viel Volk zusammenkam und aus den Städten zu Jesus herbeieilte',
    ),
    ('Jesus aber nahm die Zwölf', 'Jesus nahm die Zwölf'),
    (
      'Da ward Jesus vom Geiste in die Wüste geführt',
      'Jesus ward vom Geiste in die Wüste geführt',
    ),
    ('Nach sechs Tagen nahm Jesus', 'Jesus nahm'),
    ('Er trieb einen bösen Geist aus', 'Jesus trieb einen bösen Geist aus'),
    ('Hiernach fuhr Jesus', 'Jesus fuhr'),
    (
      'Wer aus euch kann mich einer Sünde beschuldigen?',
      'Jesus sprach zu den Scharen der Juden: Wer aus euch kann mich einer Sünde beschuldigen?',
    ),
    (
      'Als nun der Sabbat vorüber war, kauften Maria Magdalena, Maria, des Jakobus Mutter, und Salome',
      'Maria Magdalena, Maria, des Jakobus Mutter, und Salome kauften',
    ),
    (
      'Ich bin der gute Hirt. Der gute Hirt setzt',
      'Jesus sprach zu den Pharisäern: Ich bin der gute Hirt. Der gute Hirt setzt',
    ),
    (
      'Noch eine kleine Weile, und ihr werdet mich nicht mehr sehen; und wieder',
      'Jesus sprach zu seinen Jüngern: Noch eine kleine Weile, und ihr werdet mich nicht mehr sehen; und wieder',
    ),
    (
      'Dies habe ich euch vom Anfang an nicht gesagt, weil ich bei euch war. Nun aber gehe ich hin',
      'Jesus sprach zu seinen Jüngern: Ich gehe hin',
    ),
    (
      'An jenem Tage werdet ihr mich um nichts fragen. Wahrlich',
      'Jesus sprach zu seinen Jüngern: Wahrlich',
    ),
    (
      'Wenn aber der Tröster kommen wird',
      'Jesus sprach zu seinen Jüngern: Wenn der Tröster kommen wird',
    ),
    (
      'Jesus antwortete, und sprach zu ihm: Wenn jemand mich liebt',
      'Jesus sprach zu seinen Jüngern: Wenn jemand mich liebt',
    ),
    (
      'Jesus trat herzu, redete zu ihnen, und sprach: Mir ist',
      'Jesus sprach zu seinen Jüngern: Mir ist',
    ),
    (
      'Er aber sprach zu ihm: Ein Mensch bereitete',
      'Jesus sagte zu den Pharisäern dieses Gleichnis: Ein Mensch bereitete',
    ),
    ('Es nahten sich ihm aber die Zöllner', 'Es nahten sich Jesus die Zöllner'),
    (
      'Es geschah aber, als sich das Volk an ihn herandrängte',
      'Als sich das Volk an Jesus herandrängte',
    ),
    (
      'Denn ich sage euch: Wenn eure Gerechtigkeit',
      'Jesus sprach zu seinen Jüngern: Wenn eure Gerechtigkeit',
    ),
    (
      'In jenen Tagen, als wiederum viel Volk beisammen war',
      'Als viel Volk bei Jesus war',
    ),
    (
      'Hütet euch vor den falschen Propheten',
      'Jesus sprach zu seinen Jüngern: Hütet euch vor den falschen Propheten',
    ),
    (
      'Er sprach aber auch zu seinen Jüngern: Es war ein reicher Mann',
      'Jesus sagte zu seinen Jüngern dieses Gleichnis: Es war ein reicher Mann',
    ),
    (
      'Als er nahe gekommen war, und die Stadt sah',
      'Als Jesus nahe an Jerusalem gekommen war, und die Stadt sah',
    ),
    ('Er sagte auch zu einigen', 'Jesus sagte zu einigen'),
    (
      'Er ging wieder weg von den Grenzen von Tyrus',
      'Jesus ging weg von den Grenzen von Tyrus',
    ),
    (
      'Er wandte sich zu seinen Jüngern, und sprach: Selig die Augen',
      'Jesus sprach zu seinen Jüngern: Selig die Augen',
    ),
    (
      'Es geschah, als er auf dem Wege nach Jerusalem war',
      'Als Jesus auf dem Wege nach Jerusalem war',
    ),
    (
      'Niemand kann zwei Herren dienen',
      'Jesus sprach zu seinen Jüngern: Niemand kann zwei Herren dienen',
    ),
    (
      'Es geschah hierauf, dass er in eine Stadt ging',
      'Jesus ging in eine Stadt',
    ),
    ('Es geschah, als Jesus in das Haus', 'Als Jesus in das Haus'),
    (
      'Darum ist das Himmelreich einem Könige gleich',
      'Jesus sagte zu seinen Jüngern dieses Gleichnis: Das Himmelreich ist einem Könige gleich',
    ),
    (
      'Als aber die Pharisäer vernahmen, dass er die Sadducäer zum Schweigen gebracht habe, kamen sie zusammen;',
      'Die Pharisäer kamen zu Jesus;',
    ),
    // Epistles, after "Brüder:" / "Geliebteste:".
    ('Gnade und Friede sei euch! Wir sagen', 'Wir sagen'),
    ('Ich sage aber: So lange', 'So lange'),
    (
      'Da ward Petrus vom heiligen Geiste erfüllt, und sprach zu ihnen:',
      'Petrus, vom Heiligen Geiste erfüllt, sprach:',
    ),
    ('Als Mitarbeiter aber ermahnen wir euch', 'Wir ermahnen euch'),
    (
      'Im übrigen nun, Brüder! bitten und ermahnen wir euch',
      'Wir bitten und ermahnen euch',
    ),
    (
      'Denn dazu seid ihr berufen, da ja auch Christus für uns gelitten und euch ein Beispiel hinterlassen hat,',
      'Christus hat für uns gelitten und euch ein Beispiel hinterlassen,',
    ),
    ('Geliebte! ich ermahne euch', 'Ich ermahne euch'),
    ('Seid aber Vollbringer', 'Seid Vollbringer'),
    (
      'Das Ende aller Dinge aber hat sich genähert. Seid also klug',
      'Seid klug',
    ),
    ('Wundert euch nicht, Brüder! wenn', 'Wundert euch nicht, wenn'),
    ('Demütiget euch also unter', 'Demütiget euch unter'),
    ('Endlich aber seid alle gleichgesinnt', 'Seid alle gleichgesinnt'),
    (
      'Dies ist uns zum Vorbilde geschehen, dass wir nicht nach dem Bösen begierlich seien, sowie jene begierlich waren.',
      'Lasset uns nicht nach dem Bösen begierlich sein, sowie jene begierlich waren.',
    ),
    (
      'Ich tue euch aber, Brüder! das Evangelium kund',
      'Ich tue euch das Evangelium kund',
    ),
    (
      'Nun sind die Verheißungen dem Abraham zugesagt worden',
      'Die Verheißungen sind dem Abraham zugesagt worden',
    ),
    ('Ich sage aber: Wandelt', 'Wandelt'),
    (
      'Darum bitte ich, werdet nicht mutlos',
      'Ich bitte euch, werdet nicht mutlos',
    ),
    (
      'Ich ermahne euch also, ich, der Gefesselte',
      'Ich ermahne euch, ich, der Gefesselte',
    ),
    ('Ziehet also an', 'Ziehet an'),
    ('Seid denn Nachahmer', 'Seid Nachahmer'),
    ('Es steht nämlich geschrieben', 'Es steht geschrieben'),
    ('Denn so sollt ihr gesinnt sein', 'So sollt ihr gesinnt sein'),
    ('Ein solches Vertrauen aber haben wir', 'Ein solches Vertrauen haben wir'),
    // Found against the Vulgate by bin/missal_vulgate.dart (2026-11).
    // Acts 11:21, "Multus númerus credéntium Antiochíæ convérsus est".
    (
      'Und die Hand des Herrn war mit ihnen; und eine große Anzahl ward gläubig, und bekehrte sich zu dem Herrn.',
      'Eine große Anzahl der Gläubigen zu Antiochia bekehrte sich zu dem Herrn.',
    ),
    // Matt 22:1, "Loquebátur Jesus princípibus sacerdótum et pharisǽis".
    (
      'Und Jesus fing abermals an, in Gleichnissen zu ihnen zu reden, und sprach:',
      'Jesus redete zu den Hohenpriestern und Pharisäern in Gleichnissen, und sprach:',
    ),
    // John 21:15, "Dixit Jesus Simóni Petro", without "Cum ergo
    // prandíssent".
    (
      'Als sie nun gegessen hatten, sprach Jesus zu Simon Petrus:',
      'Jesus sprach zu Simon Petrus:',
    ),
    // Matt 9:18, "Loquénte Jesu ad turbas".
    (
      'Während er dieses zu ihnen redete,',
      'Während Jesus zu den Scharen redete,',
    ),
    // Matt 21:33, "Dixit Jesus turbis Judæórum et princípibus sacerdótum
    // parábolam hanc".
    (
      'Höret ein anderes Gleichnis:',
      'Jesus sprach zu den Scharen der Juden und den Hohenpriestern dieses Gleichnis:',
    ),
    // Jer 7:1, "Factum est verbum Dómini ad me, dicens".
    (
      'Wort, welches an Jeremias von dem Herrn erging, also lautend:',
      'Das Wort des Herrn erging an mich, also lautend:',
    ),
    // Num 20:1, 3, "Convenérunt fílii Israël advérsum Móysen et Aaron: et
    // versi in seditiónem, dixérunt: Date nobis aquam, ut bibámus".
    (
      'Hierauf kamen die Söhne Israels, die ganze Gemeinde, in die Wüste Sin im ersten Monate; und das Volk blieb in Kades. Und Maria starb dort und ward an demselben Orte begraben, und erregten Aufruhr, und sprachen: O wären wir doch unter unsern Brüdern vor dem Herrn umgekommen!',
      'Die Söhne Israels versammelten sich wider Moses und Aaron, und erregten Aufruhr, und sprachen: Gebt uns Wasser, dass wir trinken!',
    ),
    // Dan 14:27-28, "Congregáti sunt Babylónii ad regem, et dixérunt ei:
    // Trade nobis Daniélem, qui Bel destrúxit et dracónem interfécit".
    (
      'Als die Babylonier dies hörten, ergrimmten sie sehr, rotteten sich wider den König zusammen und sprachen: Der König ist ein Jude geworden; den Bel hat er zerstört, den Drachen getötet, die Priester umgebracht! Und sie kamen zu dem Könige und sprachen: Liefere uns Daniel aus, wo nicht',
      'Die Babylonier versammelten sich bei dem Könige und sprachen zu ihm: Liefere uns Daniel aus, der den Bel zerstört und den Drachen getötet hat, wo nicht',
    ),
    // Deut 26:12-13, "Cum compléveris décimam cunctárum frugum tuárum,
    // loquéris in conspéctu Dómini Dei tui".
    (
      'Wenn du den Zehnten von allen deinen Früchten entrichtet hast, sollst du im dritten Zehntenjahre dem Leviten, dem Fremdling, der Waise und der Witwe geben, dass sie innerhalb deiner Tore essen und sich sättigen; und sollst vor dem Herrn, deinem Gott, sprechen:',
      'Wenn du den Zehnten von allen deinen Früchten entrichtet hast, sollst du vor dem Herrn, deinem Gott, sprechen:',
    ),
  ],
  'fr': [
    // Glaire's Bible, where the Missal opens inside a verse, after the
    // Bible's own link to what goes before, or names who acts (read against
    // the Missal's Latin, 2026-12-06). Glaire's verses joined as
    // `_frenchJoins` joins them.
    // Neh 8:1, "Congregátus est omnis pópulus".
    (
      'Et le septième mois était venu, et les enfants d’Israël étaient dans leurs villes. Or tout le peuple',
      'Tout le peuple',
    ),
    // Luke 7:36, "Rogábat Jesum quidam de pharisǽis".
    (
      'Or un des pharisiens le pria de manger avec lui.',
      'Un des pharisiens pria Jésus de manger avec lui.',
    ),
    // Lev 23:39, "Locútus est Dóminus ad Móysen, dicens: A quintodécimo".
    (
      'Depuis donc le quinzième jour',
      'Le Seigneur parla à Moïse, disant: Depuis le quinzième jour',
    ),
    // Mic 7:14, "Dómine, Deus noster, pasce", without "in médio Carméli:
    // pascéntur Basan et Gálaad".
    (
      'Seigneur, paissez avec votre verge votre peuple, le troupeau de votre héritage, qui demeure seul dans la forêt, au milieu du Carmel; ils paîtront en Basan et en Galaad, comme aux jours anciens.',
      'Seigneur notre Dieu, paissez avec votre verge votre peuple, le troupeau de votre héritage, qui demeure seul dans la forêt, comme aux jours anciens.',
    ),
    // Zech 8:14, "Factum est verbum Dómini ad me, dicens: Hæc dicit".
    (
      'Parce que voici ce que dit le Seigneur des armées:',
      'La parole du Seigneur me fut adressée, disant: Voici ce que dit le Seigneur des armées:',
    ),
    // Luke 13:6, "Dicébat Jesus turbis hanc similitúdinem".
    (
      'Il leur disait encore cette parabole:',
      'Jésus disait aux foules cette parabole:',
    ),
    // Rom 13:11, "Sciéntes, quia hora est jam".
    (
      'De plus, nous savons par le temps qu’il est déjà l’heure',
      'Vous savez qu’il est déjà l’heure',
    ),
    // John 1:19, "Misérunt Judǽi ... Et conféssus est".
    (
      'Or voici le témoignage de Jean, lorsque les Juifs lui envoyèrent de Jérusalem des prêtres et des lévites pour lui demander: Qui es-tu? Car il confessa',
      'Les Juifs envoyèrent de Jérusalem des prêtres et des lévites à Jean, pour lui demander: Qui es-tu? Et il confessa',
    ),
    // Isa 2:2, "Dixit Isaías Prophéta: Erit".
    (
      'Et il arrivera dans les derniers jours',
      'Isaïe le prophète dit: Il arrivera dans les derniers jours',
    ),
    // Isa 7:10, "Locútus est Dóminus ad Achaz".
    (
      'Le Seigneur parla encore à Achaz, disant:',
      'Le Seigneur parla à Achaz, disant:',
    ),
    // Luke 1:26, "Missus est Angelus Gábriel".
    ('Au sixième mois, l’ange Gabriel fut envoyé', 'L’ange Gabriel fut envoyé'),
    // Luke 1:39, "Exsúrgens María".
    ('Or en ces jours-là, Marie, se levant,', 'Marie, se levant,'),
    // Isa 19:20, "Clamábunt ad Dóminum".
    (
      'Ce sera en signe et en témoignage au Seigneur des armées dans la terre d’Égypte. Car ils crieront',
      'Ils crieront',
    ),
    // 2 Thess 2:1, Rom 12:1, the "fratres" in the formula.
    ('Or nous vous conjurons, mes frères, par', 'Nous vous conjurons par'),
    ('Je vous conjure donc, mes frères, par', 'Je vous conjure par'),
    // John 2:1, "Núptiæ factæ sunt".
    ('Trois jours après, il se fit des noces', 'Il se fit des noces'),
    // Rom 12:16, from "Nolíte esse prudéntes".
    (
      'Vous unissant tous dans les mêmes sentiments; n’aspirant point à ce qui est élevé, mais vous inclinant vers ce qu’il y a de plus humble. Ne soyez point sages à vos propres yeux;',
      'Ne soyez point sages à vos propres yeux;',
    ),
    // Matt 8:1, "Cum descendísset Jesus".
    (
      'Or, lorsqu’il fut descendu de la montagne',
      'Lorsque Jésus fut descendu de la montagne',
    ),
    // Matt 8:23, "Ascendénte Jesu in navículam".
    (
      'Étant ensuite monté dans la barque, ses disciples le suivirent',
      'Jésus étant monté dans la barque, ses disciples le suivirent.',
    ),
    // 1 Thess 1:2, "Grátias ágimus Deo".
    ('Grâce à vous et paix. Nous rendons', 'Nous rendons'),
    // Gal 4:1, "Quanto témpore heres".
    ('Je dis de plus: Tant que', 'Tant que'),
    // Luke 2:33, "Erat Joseph et María Mater Jesu".
    (
      'Et son père et sa mère étaient',
      'Joseph et Marie, mère de Jésus, étaient',
    ),
    // Acts 4:8, "Petrus, replétus Spíritu Sancto, dixit".
    (
      'Alors, rempli de l’Esprit-Saint, Pierre leur dit:',
      'Pierre, rempli de l’Esprit-Saint, dit:',
    ),
    // Titus 3:4, "Appáruit benígnitas".
    (
      'Mais lorsqu’est apparue la bonté et l’humanité de notre Sauveur Dieu, ce n’est point',
      'La bonté et l’humanité de notre Sauveur Dieu ont paru: ce n’est point',
    ),
    // Luke 2:15, "Pastóres loquebántur".
    (
      'Et il arriva que lorsque les anges, remontant au ciel, les eurent quittés, les bergers',
      'Les bergers',
    ),
    // Mark 16:1, "María Magdaléne ... emérunt".
    ('Lorsque le sabbat fut passé, Marie-Madeleine', 'Marie-Madeleine'),
    // Acts 10:37, "Stans Petrus in médio plebis, dixit: Viri fratres".
    (
      'Vous savez, vous, ce qui est arrivé',
      'Pierre, debout au milieu du peuple, dit: Mes frères, vous savez ce qui est arrivé',
    ),
    // Luke 24:13, "Duo ex discípulis Jesu".
    (
      'Or voici que deux d’entre eux allaient',
      'Deux des disciples de Jésus allaient',
    ),
    // Luke 24:36, "Stetit Jesus in médio discipulórum suórum".
    (
      'Or, pendant qu’ils s’entretenaient ainsi, Jésus parut au milieu d’eux,',
      'Jésus parut au milieu de ses disciples,',
    ),
    // Acts 3:13, "Apériens Petrus os suum, dixit".
    (
      'Le Dieu d’Abraham',
      'Pierre, ouvrant la bouche, dit: Israélites, et vous qui craignez Dieu, écoutez. Le Dieu d’Abraham',
    ),
    // John 21:1, "Manifestávit se íterum Jesus".
    ('Après cela, Jésus se manifesta', 'Jésus se manifesta'),
    // 1 Pet 3:18 and 2:21, "Christus semel", "Christus passus est".
    ('Puisque le Christ lui-même est mort', 'Le Christ est mort'),
    (
      'Car c’est à quoi vous avez été appelés, parce que le Christ même a souffert',
      'Le Christ a souffert',
    ),
    // John 17:1, "Sublevátis Jesus óculis".
    (
      'Jésus parla ainsi; puis, levant les yeux au ciel, il dit:',
      'Jésus, levant les yeux au ciel, dit:',
    ),
    // Mark 16:14, "Recumbéntibus úndecim discípulis, appáruit illis Jesus".
    (
      'Enfin il apparut aux onze lorsqu’ils étaient à table,',
      'Comme les onze disciples étaient à table, Jésus leur apparut,',
    ),
    // 1 Pet 4:7, "Estóte prudéntes".
    (
      'Or la fin de toutes choses est proche. Soyez donc prudents',
      'Soyez prudents',
    ),
    // John 3:16, "Dixit Jesus Nicodémo: Sic Deus".
    (
      'Car Dieu a tellement aimé le monde',
      'Jésus dit à Nicodème: Dieu a tellement aimé le monde',
    ),
    // Joel 2:23 and 2:28, after "Hæc dicit Dóminus Deus".
    ('Et vous, fils de Sion, exultez', 'Fils de Sion, exultez'),
    ('Et il arrivera après cela que je répandrai', 'Je répandrai'),
    // Deut 26:1, "Dixit Moyses fíliis Israël: Audi, Israël".
    (
      'Lorsque tu seras entré dans la terre',
      'Moïse dit aux enfants d’Israël: Écoute, Israël, ce que je te prescris aujourd’hui. Lorsque tu seras entré dans la terre',
    ),
    // Lev 26:3, "Dixit Dóminus ad Móysen: Lóquere fíliis Israël".
    (
      'Si vous marchez dans mes préceptes',
      'Le Seigneur dit à Moïse: Parle aux enfants d’Israël, et dis-leur: Si vous marchez dans mes préceptes',
    ),
    // Dan 3:47-51 as the Missal orders it: 49, 50a, 47-48, 50b, 51.
    (
      'Et la flamme se répandait au-dessus de la fournaise à quarante-neuf coudées; et elle s’élança, et elle brûla d’entre les Chaldéens ceux qu’elle trouva près de la fournaise. Mais l’ange du Seigneur descendit avec Azarias et ses compagnons dans la fournaise, et il écarta la flamme de feu de la fournaise. Et il rendit le milieu de la fournaise comme un vent qui répand la rosée; et le feu',
      'L’ange du Seigneur descendit avec Azarias et ses compagnons dans la fournaise, et il écarta la flamme de feu de la fournaise, et il rendit le milieu de la fournaise comme un vent qui répand la rosée. Or la flamme se répandait au-dessus de la fournaise à quarante-neuf coudées; et elle s’élança, et elle brûla ceux des Chaldéens, serviteurs du roi, qu’elle trouva près de la fournaise et qui l’allumaient. Et le feu',
    ),
    // 1 John 3:13, Rom 8:12, the "fratres" in the formula.
    (
      'Ne vous étonnez point, mes frères, si le monde vous hait.',
      'Ne vous étonnez point si le monde vous hait.',
    ),
    (
      'Ainsi, mes frères, nous ne sommes point redevables',
      'Nous ne sommes point redevables',
    ),
    // Luke 5:1, "Cum turbæ irrúerent in Jesum".
    (
      'Or il arriva que lorsque la foule se précipitait sur lui pour entendre la parole de Dieu,',
      'Comme la foule se précipitait sur Jésus pour entendre la parole de Dieu,',
    ),
    // 1 Pet 3:8, "Omnes unánimes in oratióne estóte".
    (
      'Enfin soyez tous unis d’un même cœur,',
      'Soyez tous unis d’un même cœur dans la prière,',
    ),
    // Rom 6:3, "Quicúmque baptizáti sumus".
    (
      'Ignorez-vous que nous tous qui avons été baptisés dans le Christ Jésus, nous avons été baptisés en sa mort?',
      'Nous tous qui avons été baptisés dans le Christ Jésus, nous avons été baptisés en sa mort.',
    ),
    // Mark 8:1, "Cum turba multa esset cum Jesu".
    (
      'En ces jours-là, comme la multitude était grande encore et n’avait pas de quoi manger, il appela',
      'Comme une grande multitude était avec Jésus et n’avait pas de quoi manger, il appela',
    ),
    // 1 Cor 10:6, "Non simus concupiscéntes malórum".
    (
      'Or toutes ces choses ont été des figures de ce qui nous regarde, afin que nous ne convoitions pas les choses mauvaises, comme eux les convoitèrent; et que vous ne deveniez point idolâtres',
      'Ne convoitons pas les choses mauvaises, comme eux les convoitèrent; et ne devenez point idolâtres',
    ),
    // Luke 19:41, "Cum appropinquáret Jesus Jerúsalem".
    (
      'Et comme il approchait, voyant la ville,',
      'Comme Jésus approchait de Jérusalem, voyant la ville,',
    ),
    // Luke 18:9, "Dixit Jesus ad quosdam".
    (
      'Il dit encore cette parabole pour quelques-uns',
      'Jésus dit cette parabole pour quelques-uns',
    ),
    // Mark 7:31, "Exiens Jesus de fínibus Tyri".
    (
      'Quittant de nouveau les confins de Tyr, il vint',
      'Jésus, quittant les confins de Tyr, vint',
    ),
    // Luke 17:11, "Dum iret Jesus in Jerúsalem".
    (
      'Il arriva qu’en allant à Jérusalem, il traversait',
      'Comme Jésus allait à Jérusalem, il traversait',
    ),
    // Gal 5:16, "Spíritu ambuláte".
    ('Or je dis: Marchez selon l’esprit', 'Marchez selon l’esprit'),
    // Luke 7:11, "Ibat Jesus in civitátem".
    (
      'Il arriva qu’il s’en alla ensuite dans une ville appelée Naïm;',
      'Jésus s’en allait dans une ville appelée Naïm;',
    ),
    // Eph 3:13, "Obsecro vos, ne deficiátis".
    (
      'Aussi je vous demande de ne vous point laisser abattre',
      'Je vous demande de ne vous point laisser abattre',
    ),
    // Luke 14:1, "Cum intráret Jesus".
    ('Il arriva que comme Jésus était entré', 'Comme Jésus était entré'),
    // Matt 22:34, "Accessérunt ad Jesum pharisǽi".
    (
      'Mais les pharisiens apprenant qu’il avait réduit les sadducéens au silence, s’assemblèrent; et l’un d’eux',
      'Les pharisiens s’approchèrent de Jésus, et l’un d’eux',
    ),
    // Matt 22:1, "Loquebátur Jesus princípibus sacerdótum et pharisǽis".
    (
      'Jésus reprenant, leur parla de nouveau en paraboles, disant:',
      'Jésus parla aux princes des prêtres et aux pharisiens en paraboles, disant:',
    ),
    // Eph 5:15, Eph 6:10, the "fratres" in the formula.
    ('Ayez donc soin, mes frères, de marcher', 'Ayez soin de marcher'),
    ('Du reste, mes frères, fortifiez-vous', 'Fortifiez-vous'),
    // John 4:46, "Erat quidam régulus".
    (
      'Il vint donc de nouveau à Cana de Galilée, où il avait changé l’eau en vin. Or il y avait un officier du roi',
      'Il y avait un officier du roi',
    ),
    // Phil 1:6, "Confídimus in Dómino Jesu".
    (
      'Ayant cette confiance, que celui qui a commencé',
      'Nous avons cette confiance dans le Seigneur Jésus, que celui qui a commencé',
    ),
    // Matt 9:18, "Loquénte Jesu ad turbas".
    (
      'Comme il leur disait ces choses, un chef de synagogue',
      'Comme Jésus parlait à la foule, un chef de synagogue',
    ),
    // Col 1:9, "Non cessámus".
    (
      'C’est pourquoi, du jour où nous l’avons appris, nous ne cessons',
      'Nous ne cessons',
    ),
    // 2 Cor 6:1, "Exhortámur vos".
    ('Or, comme coopérateurs, nous vous exhortons', 'Nous vous exhortons'),
    // Ezek 34:11 and Isa 66:12, "Hæc dicit Dóminus".
    (
      'Parce que voici ce que dit le Seigneur Dieu: Voilà que',
      'Voici ce que dit le Seigneur Dieu: Voilà que',
    ),
    (
      'Parce que voici ce que dit le Seigneur: Voilà que moi',
      'Voici ce que dit le Seigneur: Voilà que moi',
    ),
    // Isa 55:6, "Locútus est Isaías Prophéta, dicens".
    (
      'Cherchez le Seigneur, tandis qu’on peut le trouver',
      'Isaïe le prophète parla, disant: Cherchez le Seigneur, tandis qu’on peut le trouver',
    ),
    // Matt 21:10, "Cum intrásset Jesus Jerosólymam".
    (
      'Lorsqu’il fut entré dans Jérusalem',
      'Lorsque Jésus fut entré dans Jérusalem',
    ),
    // 3 Kings 19:3, "Venit Elías in Bersabée".
    (
      'Élie craignit donc, et, se levant, il s’en alla partout où le portait son désir; or il vint à Bersabée',
      'Élie vint à Bersabée',
    ),
    // Matt 12:38, "Respondérunt Jesu quidam de scribis".
    (
      'Alors quelques-uns des scribes et des pharisiens prirent la parole après lui, disant:',
      'Quelques-uns des scribes et des pharisiens répondirent à Jésus, disant:',
    ),
    // Matt 15:21, "Egréssus Jesus secéssit".
    ('Jésus étant parti de là, se retira', 'Jésus étant parti, se retira'),
    // John 5:1, "Erat dies festus Judæórum".
    ('Après cela se trouvait la fête des Juifs', 'C’était la fête des Juifs'),
    // Deut 26:12, "Locútus est Móyses ad pópulum ... loquéris".
    (
      'Quand tu auras accompli la dîme de tous tes fruits, à la troisième année des décimes, tu les donneras au Lévite, à l’étranger, à l’orphelin et à la veuve, afin qu’ils les mangent au dedans de tes portes, et qu’ils soient rassasiés; et tu diras',
      'Moïse parla au peuple, disant: Quand tu auras accompli la dîme de tous tes fruits, tu diras',
    ),
    // Deut 11:22, "Dixit Móyses fíliis Israël: Si custodiéritis".
    ('Car si vous gardez', 'Moïse dit aux enfants d’Israël: Si vous gardez'),
    // 1 Thess 5:14, 4:1, the "fratres" in the formula.
    (
      'Nous vous en prions aussi, mes frères, reprenez',
      'Nous vous en prions, reprenez',
    ),
    ('Au reste, mes frères, nous vous prions', 'Nous vous prions'),
    // Matt 17:1, "Assúmpsit Jesus".
    ('Six jours après, Jésus prit', 'Jésus prit'),
    // Dan 9:15, "Orávit Dániel Dóminum, dicens".
    (
      'Et maintenant, Seigneur notre Dieu,',
      'Daniel pria le Seigneur, disant: Seigneur notre Dieu,',
    ),
    // Esther 13:8, "Orávit Mardochǽus ad Dóminum, dicens".
    (
      'Or Mardochée pria le Seigneur, se souvenant de toutes ses œuvres, et il dit:',
      'Mardochée pria le Seigneur, disant:',
    ),
    // Jer 17:5, after "Hæc dicit Dóminus Deus".
    ('Voici ce que dit le Seigneur: Maudit l’homme', 'Maudit l’homme'),
    // Gen 37:6, "Dixit Joseph frátribus suis".
    (
      'Il leur dit donc: Écoutez mon songe',
      'Joseph dit à ses frères: Écoutez mon songe',
    ),
    // Matt 21:33, "Dixit Jesus turbis Judæórum et princípibus sacerdótum".
    (
      'Écoutez une autre parabole: Il y avait un homme',
      'Jésus dit aux foules des Juifs et aux princes des prêtres cette parabole: Il y avait un homme',
    ),
    // Gen 27:6, "Dixit Rebécca".
    ('Elle dit à son fils Jacob:', 'Rébecca dit à son fils Jacob:'),
    // Luke 15:11, "Dixit Jesus pharisǽis et scribis parábolam istam".
    (
      'Et il ajouta: Un homme avait deux fils.',
      'Jésus dit aux pharisiens et aux scribes cette parabole: Un homme avait deux fils.',
    ),
    // Luke 11:14, "Erat Jesus ejíciens dæmónium".
    ('Or il chassait un démon', 'Jésus chassait un démon'),
    // 4 Kings 4:1, "Múlier quædam clamábat ad Eliséum Prophétam".
    (
      'Or une certaine femme d’entre les femmes des prophètes criait à Élisée, disant:',
      'Une certaine femme criait à Élisée le prophète, disant:',
    ),
    // Matt 15:1, "Accessérunt ad Jesum ab Jerosólymis".
    (
      'Alors s’approchèrent de lui les scribes et les pharisiens de Jérusalem, disant:',
      'Les scribes et les pharisiens de Jérusalem s’approchèrent de Jésus, disant:',
    ),
    // Jer 7:1 and 1:17, "Factum est verbum Dómini ad me, dicens".
    (
      'Parole qui a été adressée à Jérémie par le Seigneur, disant:',
      'La parole du Seigneur me fut adressée, disant:',
    ),
    (
      'Toi donc, ceins tes reins',
      'La parole du Seigneur me fut adressée, disant: Ceins tes reins',
    ),
    // Num 20:1, 3, 6, "Convenérunt fílii Israël adversum Móysen ... Date
    // nobis aquam".
    (
      'Or, les enfants d’Israël et toute la multitude vinrent dans le désert de Sin, au premier mois; et le peuple demeura à Cadès. Et Marie mourut là, et elle fut ensevelie au même lieu. Et tournant à la sédition, ils dirent: Plût à Dieu que nous eussions péri au milieu de nos frères devant le Seigneur! Alors Moïse et Aaron, la multitude congédiée, entrèrent dans le tabernacle,',
      'Les enfants d’Israël s’assemblèrent contre Moïse et Aaron, et tournant à la sédition, ils dirent: Donnez-nous de l’eau, afin que nous buvions. Alors Moïse et Aaron, la multitude congédiée, entrèrent dans le tabernacle de l’alliance,',
    ),
    // John 4:5, "Venit Jesus in civitátem Samaríæ".
    (
      'Il vint donc dans une ville de Samarie',
      'Jésus vint dans une ville de Samarie',
    ),
    // John 6:1, "Abiit Jesus".
    ('Après cela Jésus s’en alla', 'Jésus s’en alla'),
    // 4 Kings 4:25, "Venit múlier Sunamítis ad Eliséum".
    (
      'Elle partit donc, et vint vers l’homme de Dieu',
      'La Sunamite vint vers Élisée',
    ),
    // 3 Kings 17:17, "Ægrotávit fílius mulíeris".
    (
      'Or il arriva ensuite que le fils de cette femme, mère de famille, fut malade;',
      'Le fils d’une femme, mère de famille, fut malade;',
    ),
    // John 8:12, "Locútus est Jesus turbis Judæórum".
    (
      'Jésus leur parla de nouveau, disant:',
      'Jésus parla aux foules des Juifs, disant:',
    ),
    // John 7:32, "Misérunt príncipes et pharisǽi minístros".
    (
      'Les pharisiens entendirent le peuple murmurant ainsi à son sujet; et les princes des prêtres et les pharisiens envoyèrent des archers pour le prendre. Jésus leur dit:',
      'Les princes des prêtres et les pharisiens envoyèrent des archers pour prendre Jésus. Jésus leur dit donc:',
    ),
    // Dan 14:27, "Congregáti sunt Babylónii ad regem".
    (
      'Lorsque les Babyloniens eurent appris cela, ils furent extrêmement indignés, et, s’étant assemblés contre le roi, ils dirent: Le roi est devenu Juif; il a détruit Bel, il a tué le dragon, et il a fait mourir les prêtres. Et ils dirent, lorsqu’ils furent venus vers le roi:',
      'Les Babyloniens s’assemblèrent auprès du roi, et lui dirent:',
    ),
    // John 7:1, "Ambulábat Jesus".
    ('Après cela Jésus parcourait', 'Jésus parcourait'),
    // Dan 3:25, 34, "Orávit Azarías Dóminum, dicens: Dómine, Deus noster".
    (
      'Or, se tenant debout, Azarias pria ainsi, et, ouvrant sa bouche au milieu du feu, dit: Ne nous livrez pas',
      'Azarias pria le Seigneur, disant: Seigneur notre Dieu, ne nous livrez pas',
    ),
    // Judith 13:22-23, "Benedíxit te Dóminus ... Benedícta es tu, fília".
    (
      'Alors tous, adorant le Seigneur, lui dirent: Le Seigneur vous a bénie en sa puissance, puisque par vous il a réduit à néant nos ennemis. Or Ozias, prince du peuple d’Israël, lui dit: Vous êtes bénie, vous, ma fille,',
      'Le Seigneur vous a bénie en sa puissance, puisque par vous il a réduit à néant nos ennemis. Vous êtes bénie, ma fille,',
    ),
    // Jer 17:13, "Dixit Jeremías: Dómine, omnes".
    (
      'Seigneur, l’attente d’Israël, tous ceux',
      'Jérémie dit: Seigneur, tous ceux',
    ),
    // Jer 18:18, "Dixérunt ímpii Judǽi ad ínvicem".
    (
      'Et ils ont dit: Venez, et formons contre Jérémie des desseins',
      'Les Juifs impies se dirent les uns aux autres: Venez, et formons contre le juste des desseins',
    ),
    // Isa 50:5, 53:1, Jer 11:18, "Dixit Isaías", "Dixit Jeremías".
    ('Le Seigneur Dieu m’a ouvert', 'Isaïe dit: Le Seigneur Dieu m’a ouvert'),
    (
      'Qui a cru à ce qu’il a entendu de nous?',
      'Isaïe dit: Seigneur, qui a cru à ce qu’il a entendu de nous?',
    ),
    (
      'Mais vous, Seigneur, vous m’avez fait voir leurs pensées',
      'Jérémie dit: Seigneur, vous m’avez fait voir leurs pensées',
    ),
    // John 12:1, "Ante sex dies Paschæ venit Jesus".
    (
      'Jésus donc, six jours avant la pâque, vint',
      'Six jours avant la pâque, Jésus vint',
    ),
    // Isa 63:1 after Isa 62:11, "Dícite fíliæ Sion".
    (
      'Quel est celui qui vient d’Édom',
      'Dites à la fille de Sion: Voici que ton Sauveur vient; voici que sa récompense est avec lui. Quel est celui qui vient d’Édom',
    ),
    // Joel 2:12, after "Hæc dicit Dóminus".
    (
      'Maintenant donc, dit le Seigneur, convertissez-vous',
      'Convertissez-vous',
    ),
    // Matt 8:5, "Cum introísset Jesus Caphárnaum".
    (
      'Et comme il était entré dans Capharnaüm,',
      'Comme Jésus était entré dans Capharnaüm,',
    ),
    // Isa 58:9, from "Si abstúleris".
    (
      'Alors tu invoqueras le Seigneur, et le Seigneur t’exaucera; tu crieras, et il dira: Me voici; si tu ôtes',
      'Si tu ôtes',
    ),
    // John 1:29, "Vidit Joánnes Jesum".
    ('Le jour suivant Jean vit Jésus', 'Jean vit Jésus'),
    // Matt 24:3, "Sedénte Jesu super montem Olivéti".
    (
      'Et comme il était assis sur le mont des Oliviers,',
      'Comme Jésus était assis sur le mont des Oliviers,',
    ),
    // Heb 11:33, "Sancti per fidem".
    ('Qui par la foi ont vaincu', 'Les saints, par la foi, ont vaincu'),
    // Luke 6:17, "Descéndens Jesus de monte".
    (
      'Et, descendant avec eux, il s’arrêta',
      'Jésus, descendant de la montagne, s’arrêta',
    ),
    // Ecclus 51:1 without the chapter's title, "Confitébor tibi".
    (
      'Prière de Jésus, fils de Sirach: Je vous glorifierai',
      'Je vous glorifierai',
    ),
    // 1 Tim 6:11, "Sectáre justítiam".
    (
      'Pour toi, homme de Dieu, fuis ces choses, et recherche la justice',
      'Recherche la justice',
    ),
    // Matt 19:27, "Dixit Petrus ad Jesum".
    ('Alors reprenant, Pierre lui dit:', 'Pierre dit à Jésus:'),
    // 1 John 3:10, "Omnis qui non est justus".
    (
      'C’est à cela qu’on connaît les enfants de Dieu et les enfants du diable. Quiconque',
      'Quiconque',
    ),
    // Matt 18:1, "Accessérunt discípuli ad Jesum".
    ('En ce moment-là les disciples', 'Les disciples'),
    // Matt 19:3, "Accessérunt ad Jesum pharisǽi".
    (
      'Et les pharisiens s’approchèrent de lui pour le tenter',
      'Les pharisiens s’approchèrent de Jésus pour le tenter',
    ),
    // Luke 10:1, "Designávit Dóminus".
    ('Après cela, le Seigneur désigna encore', 'Le Seigneur désigna encore'),
    // 1 John 2:14b, "Scribo vobis, júvenes".
    (
      'Je vous écris, enfants, parce que vous avez connu le Père. Je vous écris, jeunes hommes,',
      'Je vous écris, jeunes hommes,',
    ),
    // Mark 10:13, "Offerébant Jesu párvulos".
    (
      'Cependant on lui présentait de petits enfants',
      'On présentait à Jésus de petits enfants',
    ),
    // Wis 7:7, "Optávi".
    ('À cause de cela j’ai désiré', 'J’ai désiré'),
    // Ecclus 39:6, "Justus cor suum tradet".
    ('Il appliquera son cœur', 'Le juste appliquera son cœur'),
    // Matt 1:18, "Cum esset desponsáta Mater Jesu María Joseph".
    (
      'Or telle fut la naissance du Christ: Marie, sa mère, étant fiancée à Joseph,',
      'Marie, mère de Jésus, étant fiancée à Joseph,',
    ),
    // Dan 9:21, "Ecce, vir Gábriel".
    ('Moi parlant encore dans ma prière, voilà que', 'Voilà que'),
    // Ezek 1:10, "Similitúdo vultus quátuor animálium".
    (
      'Quant à la ressemblance de leur visage, c’était',
      'Quant à la ressemblance du visage des quatre animaux, c’était',
    ),
    // Col 3:14, "Caritátem habéte".
    ('Mais au-dessus de tout cela ayez la charité', 'Ayez la charité'),
    // Matt 13:54, "Véniens Jesus in pátriam suam".
    (
      'Or étant venu dans son pays, il les instruisait',
      'Jésus, étant venu dans son pays, les instruisait',
    ),
    // Matt 20:20, "Accessit ad Jesum mater filiórum Zebedǽi".
    (
      'Alors la mère des fils de Zébédée s’approcha de lui',
      'La mère des fils de Zébédée s’approcha de Jésus',
    ),
    // Apoc 1:1, "Significávit Deus, quæ opórtet fíeri cito".
    (
      'Révélation de Jésus-Christ que Dieu lui a donnée pour découvrir à ses serviteurs ce qui doit arriver bientôt, et il l’a fait connaître, en l’envoyant',
      'Dieu a fait connaître ce qui doit arriver bientôt, en l’envoyant',
    ),
    // Apoc 19:1, "Post hæc ego Joánnes audívi".
    ('Après cela j’entendis', 'Après cela, moi, Jean, j’entendis'),
    // Ecclus 31:8, "Beátus vir".
    (
      'Bienheureux le riche qui a été trouvé sans tache',
      'Bienheureux l’homme qui a été trouvé sans tache',
    ),
    // Luke 11:27, "Loquénte Jesu ad turbas".
    (
      'Or il arriva que, comme il disait ces choses, une femme',
      'Comme Jésus parlait à la foule, une femme',
    ),
    // 1 Thess 2:2, "Fidúciam habúimus".
    (
      'Puisque d’abord ayant souffert (comme vous le savez) et subi des outrages dans Philippes, nous avons eu',
      'Nous avons eu',
    ),
    // Acts 11:21, "Multus númerus credéntium Antiochíæ".
    (
      'Et la main du Seigneur était avec eux; et un grand nombre crurent et se convertirent au Seigneur.',
      'Un grand nombre de croyants se convertirent au Seigneur à Antioche.',
    ),
    // Luke 11:47, Matt 23:34, "Dicébat Jesus scribis et pharisǽis".
    (
      'Malheur à vous, qui bâtissez des tombeaux aux prophètes',
      'Jésus disait aux scribes et aux pharisiens: Malheur à vous, qui bâtissez des tombeaux aux prophètes',
    ),
    (
      'C’est pourquoi voici que moi-même je vous envoie',
      'Jésus disait aux scribes et aux pharisiens: Voici que moi-même je vous envoie',
    ),
    // 1 Pet 4:13, "Communicántes Christi passiónibus".
    ('Mais participant ainsi', 'Participant'),
    // Ecclus 44:10, "Hi viri misericórdiæ sunt".
    (
      'Mais ces autres sont des hommes de miséricorde',
      'Ceux-ci sont des hommes de miséricorde',
    ),
    // 2 Tim 3:14, 2:1, "Pérmane", "Confortáre".
    ('Pour toi, demeure ferme', 'Demeure ferme'),
    ('Toi donc, ô mon fils, fortifie-toi', 'Fortifie-toi'),
    // Acts 12:1, after "In diébus illis".
    ('En ce temps-là, le roi Hérode porta', 'Le roi Hérode porta'),
    // Cant 2:8, "Ecce, iste venit".
    (
      'L’Épouse, voix de mon bien-aimé! le voici qui vient',
      'Le voici qui vient',
    ),
    // 1 Tim 4:8, "Píetas ad ómnia utilis est".
    (
      'Car les exercices corporels servent peu; mais la piété est utile',
      'La piété est utile',
    ),
    // Matt 14:22, "Cómpulit Jesus discípulos".
    ('Aussitôt Jésus ordonna', 'Jésus ordonna'),
    // Matt 12:46, "Loquénte Jesu ad turbas".
    ('Lorsqu’il parlait encore au peuple,', 'Lorsque Jésus parlait au peuple,'),
    // 1 Cor 4:9, "Spectáculum facti sumus".
    (
      'Car il me semble que Dieu nous a présentés, nous les derniers des apôtres, comme destinés à la mort, puisque nous sommes donnés en spectacle',
      'Nous sommes donnés en spectacle',
    ),
    // Matt 19:13, "Obláti sunt Jesu párvuli".
    (
      'Alors on lui présenta des petits enfants',
      'On présenta à Jésus des petits enfants',
    ),
    // Wis 10:17, "Réddidit Deus justis": the Missal names God where the
    // Bible speaks of Wisdom.
    (
      'Elle a rendu à des justes la récompense de leurs travaux, et les a conduits par une voie admirable: et elle a été pour eux',
      'Dieu a rendu aux justes la récompense de leurs travaux, et les a conduits par une voie admirable: et il a été pour eux',
    ),
    // Luke 10:38, "Intrávit Jesus in quoddam castéllum".
    (
      'Or il arriva que pendant qu’ils étaient en chemin, il entra dans un village,',
      'Jésus entra dans un village,',
    ),
    // 2 Cor 6:4, "Exhibeámus nosmetípsos".
    (
      'Montrons-nous, au contraire, en toutes choses,',
      'Montrons-nous en toutes choses',
    ),
    // 1 Thess 2:13, "Grátias ágimus Deo".
    ('C’est pourquoi nous aussi nous rendons grâces', 'Nous rendons grâces'),
    // 2 Cor 9:6, "Qui parce séminat".
    ('Or je vous le dis: Qui sème peu', 'Qui sème peu'),
    // Luke 1:41, "Repléta est Spíritu Sancto Elísabeth".
    (
      'Et il arriva que lorsque Élisabeth entendit la salutation de Marie, l’enfant tressaillit dans son sein, et Élisabeth fut remplie de l’Esprit-Saint; alors elle s’écria',
      'Élisabeth fut remplie de l’Esprit-Saint, et elle s’écria',
    ),
    // Luke 6:12, "Exiit Jesus in montem oráre".
    (
      'Il arriva qu’en ces jours-là il se retira sur la montagne pour prier',
      'Jésus se retira sur la montagne pour prier',
    ),
    // Mark 6:17, "Misit Heródes".
    (
      'Car Hérode lui-même avait envoyé prendre Jean',
      'Hérode avait envoyé prendre Jean',
    ),
    // Luke 5:27, Matt 9:9, "Vidit Jesus".
    ('Après cela il sortit, et vit un publicain', 'Jésus vit un publicain'),
    ('Lorsqu’il fut sorti de là, Jésus vit', 'Jésus vit'),
    // 2 Cor 12:11, "Ego a vobis débui commendári".
    (
      'J’ai été peu sage, c’est vous qui m’y avez contraint; car vous deviez me recommander',
      'Vous deviez me recommander',
    ),
    // 2 Cor 4:1, "Habéntes administratiónem".
    ('C’est pourquoi, chargés de ce ministère', 'Chargés de ce ministère'),
    // Luke 2:43, "Cum redírent, remánsit puer Jesus".
    (
      'Et, quand les jours de la fête furent passés, ils s’en retournèrent; mais l’enfant Jésus demeura',
      'Comme ils s’en retournaient, l’enfant Jésus demeura',
    ),
    // 2 Cor 8:16, "Grátias ago Deo".
    ('Grâces à Dieu qui a mis', 'Je rends grâces à Dieu qui a mis'),
    // Heb 7:23-24, "Plures facti sunt sacerdótes ... Jesus autem".
    (
      'Il y a eu aussi successivement beaucoup de prêtres, parce que la mort les empêchait de l’être toujours; mais comme celui-ci demeure',
      'Il y a eu successivement beaucoup de prêtres, parce que la mort les empêchait de l’être toujours; mais Jésus, parce qu’il demeure',
    ),
    // Tob 12:7, "Dixit Angelus Ráphaël ad Tobíam".
    (
      'Car il est bon de cacher',
      'L’ange Raphaël dit à Tobie: Il est bon de cacher',
    ),
    // Apoc 5:6, 7:2, 14:1, "Ecce, ego Joánnes vidi", "Vidi".
    (
      'Et je regardai, et voilà au milieu',
      'Moi, Jean, je regardai, et voilà au milieu',
    ),
    ('Et je vis un autre ange', 'Moi, Jean, je vis un autre ange'),
    (
      'Je regardai encore, et voilà que l’Agneau',
      'Je regardai, et voilà que l’Agneau',
    ),
    // Col 1:12, "Grátias ágimus Deo Patri".
    ('Rendant grâces à Dieu le Père', 'Rendons grâces à Dieu le Père'),
    // John 18:33, "Dixit Pilátus ad Jesum".
    (
      'Pilate rentra donc dans le prétoire, appela Jésus, et lui dit:',
      'Pilate dit à Jésus:',
    ),
    // 2 Mach 12:43, "Vir fortíssimus Judas".
    (
      'Et, une collecte ayant été faite, il envoya',
      'Le très vaillant Judas, une collecte ayant été faite, envoya',
    ),
    // Mark 11:22, "Respóndens Jesus discípulis suis".
    (
      'Et Jésus répondant, leur dit: Ayez foi en Dieu.',
      'Jésus, répondant à ses disciples, leur dit: Ayez foi en Dieu.',
    ),
    // Ecclus 51:13, "Dómine, Deus meus, exaltásti".
    (
      'Vous avez élevé sur la terre mon habitation',
      'Seigneur mon Dieu, vous avez élevé sur la terre mon habitation',
    ),
    // John 1:35, "Stabat Joánnes".
    (
      'Le jour suivant, Jean se trouvait de nouveau avec deux de ses disciples.',
      'Jean se trouvait avec deux de ses disciples.',
    ),
    // Luke 2:1, "Exiit edíctum".
    ('Or il arriva en ces jours-là qu’il parut un édit', 'Il parut un édit'),
    // John 21:19, "Dixit Jesus Petro: Séquere me".
    (
      'Or il dit cela, indiquant par quelle mort il devait glorifier Dieu. Et lorsqu’il eut ainsi parlé, il lui dit: Suis-moi.',
      'Jésus dit à Pierre: Suis-moi.',
    ),
    // Matt 2:13, "Angelus Dómini appáruit".
    ('Après qu’ils furent partis, voilà qu’un ange', 'Un ange'),
    // Luke 10:29, "Legisperítus quidam".
    (
      'Mais lui, voulant se justifier lui-même, dit à Jésus:',
      'Un docteur de la loi, voulant se justifier lui-même, dit à Jésus:',
    ),
  ],
};

/// Who the Missal says Jesus speaks to, when it opens a Gospel with
/// "Dixit Jesus …:" (plain Latin) → that opening in each language; "+p" the
/// same with "parabolam hanc".
/// Where the Missal reads a Bible passage otherwise past its opening: a
/// verse it ends early ("in Christo Jesu, Dómino nostro" for the rest of
/// Titus 2:15), the narrative it leaves out between sayings (Judith 13-15),
/// words it adds. By language, anywhere in the reading, each checked
/// against the Latin.
const _passages = <String, List<(String, String)>>{
  // The major feasts (2026-11).
  'de': [
    // Apoc 12:14, where the Missal stops ("in locum suum": Our Lady
    // Aparecida, Brazil).
    (
      'an ihren Ort, wo sie genährt wird durch eine Zeit und zwei Zeiten und eine halbe Zeit, geborgen vor der Schlange.',
      'an ihren Ort.',
    ),
    // Apoc 12:1 as the Missal opens it, "Signum magnum appáruit".
    (
      'Und es erschien ein großes Zeichen im Himmel:',
      'Es erschien ein großes Zeichen im Himmel:',
    ),
    // Is 55:3, where the Missal stops ("et vivet ánima vestra").
    (
      'höret und eure Seele wird leben und ich will mit euch einen ewigen Bund schließen, die treuen Gnadenerweise Davids.',
      'höret und eure Seele wird leben.',
    ),
    // 1 Peter 3:22 and 2:19, where the Missal ends them, and John 21:19,
    // where St John's Gospel begins ("Dixit Jesus Petro: Séquere me"),
    // checked in the 1962 Missal (bin/check_readings.dart).
    (
      'welcher zur Rechten Gottes ist, nachdem er den Tod verschlungen, damit wir Erben des ewigen Lebens würden, und in den Himmel gegangen ist, wo ihm Engel, Gewalten und Kräfte untertan wurden.',
      'welcher zur Rechten Gottes ist.',
    ),
    (
      'Denn das ist wohlgefällig, wenn jemand aus Gewissenhaftigkeit gegen Gott Widerwärtigkeiten erträgt, indem er unverschuldet leidet.',
      'Denn das ist wohlgefällig in Christus Jesus, unserem Herrn.',
    ),
    (
      'Dieses sagte er, um anzuzeigen, durch welchen Tod er Gott verherrlichen würde. Und als er dies gesagt hatte, sprach er zu ihm: Folge mir nach!',
      'Jesus sprach zu Petrus: Folge mir nach!',
    ),
    // Leviticus 19:2, without "Sancti estóte, quia ego sanctus sum" (2026-11).
    (
      'sage ihnen: Ihr sollt heilig sein: denn ich bin heilig, der Herr, euer Gott.',
      'sage ihnen: Ich bin der Herr, euer Gott.',
    ),
    // Titus 2:15, "Hæc lóquere et exhortáre: in Christo Jesu, Dómino nostro".
    (
      ' So rede und ermahne, und weise zurecht mit allem Nachdruck. Niemand dürfe dich gering achten!',
      ' So rede und ermahne in Christus Jesus, unserem Herrn.',
    ),
    // Malachi 3:4, "dicit Dóminus omnípotens".
    (
      'wie in den längstvergangenen Jahren.',
      'wie in den längstvergangenen Jahren, spricht der allmächtige Herr.',
    ),
    // Ecclus 45:6, to "legem vitæ et disciplínæ".
    (
      ' und der Erkenntnis, um Jakob Seinen Bund und Israel Seine Rechte zu lehren.',
      ' und der Erkenntnis.',
    ),
    // Isaiah 49:5-7, as the Missal shortens them.
    (
      'zu seinem Knechte bildet, auf dass ich Jakob zu ihm zurückführe, und Israel wird nicht gesammelt werden: und ich bin verherrlicht in den Augen des Herrn und mein Gott ist meine Stärke geworden; und er sprach: Zu gering ist es, dass du nur mein Knecht seiest, um die Stämme Jakobs aufzurichten und die Überbleibsel Israels zurückzuführen; siehe, ich habe dich',
      'zu seinem Knechte bildet: Siehe, ich habe dich',
    ),
    (
      ' So spricht der Herr, der Erlöser Israels, sein Heiliger, zu der verachteten Seele, zu dem verabscheuten Sprössling, zu dem Knechte der Herrscher: Könige werden sehen und Fürsten sich erheben und anbeten um des Herrn willen, denn er ist treu und um des Heiligen Israels willen',
      ' Könige werden sehen und Fürsten sich erheben und anbeten um des Herrn willen und um des Heiligen Israels willen',
    ),
    // Judith 13:22-25, 15:10: the sayings only.
    (
      ' Ozias aber, der Fürst des Volkes Israel, sprach zu ihr: Gesegnet',
      ' Gesegnet',
    ),
    (
      ' Als diese zu ihm hinauskam, priesen alle sie einstimmig und sprachen: Du bist',
      ' Du bist',
    ),
    ('du der Preis unseres Volkes;', 'du der Preis unseres Volkes.'),
    // Colossians 1:20, "in Christo Jesu Dómino nostro".
    (
      'sowohl was auf der Erde, als was im Himmel ist.',
      'sowohl was auf der Erde, als was im Himmel ist, in Christus Jesus, unserem Herrn.',
    ),
    // Matthew 5:12, to "in cœlis".
    (' Denn ebenso haben sie die Propheten verfolgt, die vor euch waren.', ''),
    (
      'zwölftausend Besiegelte; Nach diesem',
      'zwölftausend Besiegelte. Nach diesem',
    ),
    (
      'welche schwanger war, Es begab sich',
      'welche schwanger war. Es begab sich',
    ),
    // Titus 3:7, "in Christo Jesu, Dómino nostro".
    (
      'der Hoffnung gemäß Erben würden des ewigen Lebens.',
      'der Hoffnung gemäß Erben würden des ewigen Lebens, in Christus Jesus, unserem Herrn.',
    ),
    // Found against the Vulgate by bin/missal_vulgate.dart (2026-11): the
    // Missal names who the Bible's pronoun means, and leaves out words.
    // Ecclus 51:12, without "Dómine".
    ('die auf dich harren, o Herr! und sie', 'die auf dich harren, und sie'),
    // Luke 2:22, "dies purgatiónis Maríæ ... tulérunt Jesum".
    (
      'die Tage ihrer Reinigung nach dem Gesetze Moses erfüllt waren, brachten sie ihn nach',
      'die Tage der Reinigung Marias nach dem Gesetze Moses erfüllt waren, brachten sie Jesus nach',
    ),
    // Ecclus 24:11, to "corda virtúte calcávi".
    (
      'und bezwang die Herzen aller Großen und Niedrigen; und bei diesen allen sah ich mich um, wo ich eine Ruhestätte fände; in dem Erbe des Herrn will ich weilen.',
      'und bezwang die Herzen aller Großen und Niedrigen.',
    ),
    // Matt 22:29, "ait sadducǽis".
    (
      'Jesus antwortete und sprach zu ihnen: Ihr irret',
      'Jesus antwortete und sprach zu den Sadducäern: Ihr irret',
    ),
    // Mark 10:16, "compléxans párvulos".
    (
      'Und er schloss sie in seine Arme,',
      'Und er schloss die Kinder in seine Arme,',
    ),
    // Luke 22:24-25, "inter discípulos", "Dixit autem eis Jesus".
    (
      'ein Streit unter ihnen, wer von ihnen',
      'ein Streit unter den Jüngern, wer von ihnen',
    ),
    (
      'Er sprach aber zu ihnen: Die Könige der Heiden',
      'Jesus aber sprach zu ihnen: Die Könige der Heiden',
    ),
    // Acts 7:55, "cum autem esset Stéphanus".
    (
      'Er aber voll des Heiligen Geistes,',
      'Stephanus aber, voll des Heiligen Geistes,',
    ),
    // Prov 8:24, to "ego jam concépta eram".
    (
      'doch ich war schon empfangen, noch waren die Wasserquellen nicht hervorgebrochen, Nun denn',
      'doch ich war schon empfangen. Nun denn',
    ),
    // Jer 1:17, "lóquere ad Judam".
    (
      'rede zu ihnen alles, was ich dir auftrage!',
      'rede zu Juda alles, was ich dir auftrage!',
    ),
    // Mark 9:16, "dixit ad Jesum".
    (
      'Da antwortete einer aus dem Volke, und sprach: Meister!',
      'Da antwortete einer aus dem Volke, und sprach zu Jesus: Meister!',
    ),
    // Amos 9:13, without "dicit Dóminus".
    (
      'es kommen die Tage, spricht der Herr, da wird',
      'es kommen die Tage, da wird',
    ),
    // Neh 8:4-9, without the names and "flebat enim omnis pópulus".
    (
      'um von dort herab zu reden, und neben ihm standen Mathathias, Semeja, Ania, Uria, Helkia und Maasia zu seiner Rechten, und zur Linken Phadaja, Misael, Melchia, Hasum, Hasbadana, Zacharias und Mosollam.',
      'um von dort herab zu reden.',
    ),
    (
      'Und Josue, Bani, Serebia, Jamin, Akkub, Septhai, Odia, Maasia, Kelita, Azarias, Jozabed, Hanan und Phalaja, die Leviten, sorgten',
      'Die Leviten aber sorgten',
    ),
    (
      'Nehemias aber (das ist der Athersatha) und Esdras',
      'Nehemias aber und Esdras',
    ),
    (
      'seid nicht traurig und weinet nicht. Denn das ganze Volk weinte, als es die Worte des Gesetzes hörte.',
      'seid nicht traurig und weinet nicht.',
    ),
    // Micah 7:14, 16, without "in médio Carméli" and "ponent manum super
    // os".
    (
      'im Waldgebirge auf des Karmels Mitte; lass sie weiden in Basan und Galaad, wie in den Tagen der Vorzeit!',
      'im Waldgebirge, wie in den Tagen der Vorzeit!',
    ),
    (
      'mit all ihrer Macht; sie werden die Hand auf den Mund legen, ihre Ohren werden taub.',
      'mit all ihrer Macht.',
    ),
    // Luke 24:36, "in médio discipulórum suórum".
    ('stand Jesus in ihrer Mitte,', 'stand Jesus in der Mitte seiner Jünger,'),
    // Acts 13:16, 26-27, "ait: Viri fratres", "ignorántes Jesum".
    (
      'und sprach: Ihr Männer Israels, und ihr, die ihr Gott fürchtet, höret! Brüder,',
      'und sprach: Männer, Brüder,',
    ),
    ('haben diesen nicht erkannt,', 'haben Jesus nicht erkannt,'),
    // 1 Peter 3:21, "Jesu Christi, Dómini nostri".
    (
      'durch die Auferstehung Jesu Christi, welcher zur Rechten',
      'durch die Auferstehung Jesu Christi, unseres Herrn, welcher zur Rechten',
    ),
    // Acts 2:1, "erant omnes discípuli".
    (
      'waren alle einmütig an demselben Orte.',
      'waren alle Jünger einmütig an demselben Orte.',
    ),
    // Acts 10:34, 42, "dixit: Viri fratres, nobis præcépit Dóminus".
    (
      'und sprach: In Wahrheit erfahre ich, dass Gott nicht die Person ansieht: Und er hat uns geboten,',
      'und sprach: Männer, Brüder, der Herr hat uns geboten,',
    ),
    // Luke 5:17, "et Jesus sedébat docens".
    ('dass er saß und lehrte.', 'dass Jesus saß und lehrte.'),
    // Joel 2:23, "Fílii Sion, lætámini".
    ('Söhne Sions! frohlocket und freuet euch', 'Söhne Sions! freuet euch'),
    // Deut 26:3, 7, "Profíteor hódie coram Dómino Deo tuo, qui exaudívit
    // nos".
    (
      'dass ich in das Land gekommen bin, welches er unsern Vätern geschworen hat, uns zu geben, und wir schrieen zum Herrn, dem Gott unserer Väter; und er erhörte uns,',
      'der uns erhörte,',
    ),
    // Matt 22:15, Col 1:9, Exod 24:12: "Jesum", "Dei", "fílios Israël".
    (
      'wie sie ihn in einer Rede fangen könnten.',
      'wie sie Jesus in einer Rede fangen könnten.',
    ),
    (
      'mit der Erkenntnis seines Willens',
      'mit der Erkenntnis des Willens Gottes',
    ),
    ('damit du sie lehrest.', 'damit du die Söhne Israels lehrest.'),
    // Deut 26:14, without "Non comédi ex eis in luctu meo...".
    (
      'Ich habe nichts davon gegessen, als ich in Trauer war, und habe es nicht fortgeschafft, als ich mich im Stande der Unreinheit befand, und nichts davon zu Leichenschmausen verwendet. Ich bin',
      'Ich bin',
    ),
    // 2 Macc 1:27, without "Cóngrega dispersiónem nostram...".
    (
      'heilige ihn. Sammle unsere Zerstreuten, befreie die, welche in der Dienstbarkeit der Heiden stehen, und sieh gnädig auf die Verachteten und Verabscheuten, damit',
      'heilige ihn, damit',
    ),
    // Dan 13:50-51, 61-62.
    (
      'Da kehrte das Volk eilends um, die Ältesten aber sprachen zu ihm: Komm und setze dich in unsere Mitte und gib uns Aufschluss, denn Gott hat dir den Vorzug des Alters verliehen. Daniel sprach zu ihnen:',
      'Da kehrte das Volk eilends um. Und Daniel sprach zu ihnen:',
    ),
    (
      'das sie an ihrem Nächsten verübt hatten, um nach dem Gesetze Moses zu verfahren, und töteten sie.',
      'das sie an ihrem Nächsten verübt hatten, und töteten sie.',
    ),
    // Exod 32:7, "Descénde de monte".
    ('Geh, steige hinab; dein Volk', 'Steige hinab vom Berge; dein Volk'),
    // Ezek 36:23, without "ait Dóminus exercítuum".
    (
      'dass ich der Herr bin, spricht der Herr der Heerscharen, wenn ich',
      'dass ich der Herr bin, wenn ich',
    ),
    // John 8:12, "Locútus est Jesus turbis Judæórum".
    (
      'Wiederum redete Jesus zu ihnen, und sprach: Ich bin das Licht',
      'Jesus redete zu den Scharen der Juden, und sprach: Ich bin das Licht',
    ),
    // John 7:32, "ut apprehénderent Jesum".
    (
      'dass sie ihn ergreifen sollten. Da sprach Jesus',
      'dass sie Jesus ergreifen sollten. Da sprach Jesus',
    ),
    // Jonah 3:1, 10, "ad Jonam prophétam", "misértus est pópulo suo Dóminus,
    // Deus noster".
    (
      'das Wort des Herrn an Jonas, also lautend:',
      'das Wort des Herrn an Jonas, den Propheten, also lautend:',
    ),
    (
      'und Gott erbarmte sich und wandte das Übel ab',
      'und der Herr, unser Gott, erbarmte sich seines Volkes und wandte das Übel ab',
    ),
    // Leviticus 19:19, 25, "Leges meas custodíte: ego enim sum Dóminus".
    (
      'Haltet meine Satzungen. Dein Vieh sollst du nicht sich begatten lassen mit Tieren anderer Art. Deinen Acker sollst du nicht mit verschiedenartigem Samen besäen. Ein Kleid, das aus zweierlei Fäden gewebt ist, sollst du nicht anziehen. Im fünften Jahre dürft ihr die Früchte essen und den Ertrag einsammeln, den die Bäume tragen. Ich bin',
      'Haltet meine Satzungen; denn ich bin',
    ),
    // John 11:47, "concílium advérsus Jesum".
    (
      'den hohen Rat, und sprachen: Was tun wir',
      'den hohen Rat wider Jesus, und sprachen: Was tun wir',
    ),
    // Jer 18:18, "contra justum".
    (
      'Anschläge wider Jeremias ersinnen',
      'Anschläge wider den Gerechten ersinnen',
    ),
    // Mark 6:47-48, "et Jesus solus", "videns discípulos suos".
    (
      'und er selbst allein auf dem Lande. Und als er sah, wie sie',
      'und Jesus allein auf dem Lande. Und als er seine Jünger sah, wie sie',
    ),
    // Ecclus 15:2, without "et quasi múlier a virginitáte suscípiet illum".
    (
      'wie eine ehrwürdige Mutter und wie eine jugendliche Gattin ihn aufnehmen.',
      'wie eine ehrwürdige Mutter.',
    ),
    // Judith 13:24, without "qui te diréxit in vúlnera cápitis".
    (
      'der Himmel und Erde erschaffen, der dich geleitet hat, dass du das Haupt des Obersten unserer Feinde abschlugst; denn',
      'der Himmel und Erde erschaffen; denn',
    ),
  ],
  'es': [
    // Apoc 12:14, where the Missal stops ("in locum suum": Our Lady
    // Aparecida, Brazil).
    (
      'a su lugar, en donde es guardada por un tiempo, y dos tiempos, y la mitad de un tiempo, de la presencia de la serpiente.',
      'a su lugar.',
    ),
    // Where the Missal ends inside the last verse, too early in it for
    // _endAsMissal: Exod 23:23, "præcedétque te Angelus meus"; 4 Kings 4:38,
    // "et Eliséus revérsus est in Gálgala".
    (
      'Y mi Ángel irá delante de ti, y te introducirá en el país del Amorreo, y del Heteo, y del Ferezeo, y del Cananeo, y del Heveo, y del Jebuseo, a los cuales yo exterminaré,',
      'Y mi Ángel irá delante de ti.',
    ),
    (
      'Y Eliseo se volvió a Gálgala. Había por aquel tiempo hambre en el país.',
      'Y Eliseo se volvió a Gálgala.',
    ),
    // 1 Peter 3:22 and 2:19, where the Missal ends them (Easter Friday:
    // "qui est in déxtera Dei"; Easter III: "Hæc est enim grátia: in
    // Christo Jesu, Dómino nostro"), checked in the 1962 Missal
    // (bin/check_readings.dart).
    (
      'El cual está a la diestra de Dios, después de haber devorado la muerte, para que fuésemos herederos de la vida eterna: habiendo subido al Cielo, y estándole sumisos los Ángeles, y las Potestades, y Virtudes.',
      'El cual está a la diestra de Dios.',
    ),
    (
      'Porque ésta es gracia, si alguno por respeto a Dios sufre molestias, padeciendo injustamente.',
      'Porque ésta es gracia en Jesucristo nuestro Señor.',
    ),
    // Found against the Vulgate by bin/missal_vulgate.dart (2026-11).
    // Luke 6:6, "ut intráret Jesus".
    (
      'otro Sábado entró también en la Sinagoga,',
      'otro Sábado entró Jesús en la Sinagoga,',
    ),
    // Acts 7:55, "cum autem esset Stéphanus".
    (
      'Mas como él estaba lleno de Espíritu Santo,',
      'Mas como Esteban estaba lleno de Espíritu Santo,',
    ),
    // Luke 24:36, "in médio discipulórum suórum".
    (
      'se puso Jesús en medio de ellos,',
      'se puso Jesús en medio de sus discípulos,',
    ),
    // Acts 13:16, 26-27, "ait: Viri fratres", "ignorántes Jesum".
    (
      'dijo: Varones Israelitas, y los que teméis a Dios, oid: Varones hermanos,',
      'dijo: Varones hermanos,',
    ),
    ('no conociendo a éste,', 'no conociendo a Jesús,'),
    // 1 Peter 3:21, "Jesu Christi, Dómini nostri".
    (
      'de Jesucristo, El cual está a la diestra',
      'de Jesucristo, nuestro Señor, el cual está a la diestra',
    ),
    // Acts 10:34, 42, "dixit: Viri fratres, nobis præcépit Dóminus".
    (
      'y dijo: Verdaderamente reconozco, que Dios no es aceptador de personas: y nos mandó',
      'y dijo: Varones hermanos, el Señor nos mandó',
    ),
    // Luke 5:17, "et Jesus sedébat docens".
    (
      'un día él estaba sentado enseñando.',
      'un día Jesús estaba sentado enseñando.',
    ),
  ],
  'en': [
    // Apoc 12:14, where the Missal stops ("in locum suum": Our Lady
    // Aparecida, Brazil).
    (
      'unto her place, where she is nourished for a time and times, and half a time, from the face of the serpent.',
      'unto her place.',
    ),
    (
      'a crown of twelve stars: And she brought forth',
      'a crown of twelve stars. And she brought forth',
    ),
    // Is 55:3, where the Missal stops ("et vivet ánima vestra": Our Lady
    // Mediatrix of All Graces, Brazil); the Douay-Rheims text's misprints
    // in the same verses.
    (
      'hear and your soul shall lire, and I will make an everlasting covenant with you, the faithful mercies of David.',
      'hear and your soul shall live.',
    ),
    ('for that which is not breed,', 'for that which is not bread,'),
    // Prov 8:24, to "ego jam concépta eram" (bin/missal_vulgate.dart).
    (
      'and I was already conceived. neither had the fountains of waters as yet sprung out: Now therefore',
      'and I was already conceived. Now therefore',
    ),
  ],
  'fr': [
    // Apoc 12:14, where the Missal stops ("in locum suum": Our Lady
    // Aparecida, Brazil).
    (
      'en son lieu, où elle est nourrie un temps et des temps, et la moitié d’un temps, hors de la présence du serpent.',
      'en son lieu.',
    ),
    // Is 55:3, where the Missal stops ("et vivet ánima vestra").
    (
      'écoutez, et votre âme vivra, et je ferai avec vous un pacte éternel qui montrera véritables les miséricordes promises à David.',
      'écoutez, et votre âme vivra.',
    ),
    // Glaire's misprints in the readings used.
    ('étions à Lier des gerbes', 'étions à lier des gerbes'),
    ('Laissez-ces petits enfants', 'Laissez ces petits enfants'),
    ('ayant tout quitte,', 'ayant tout quitté,'),
    // Wis 10:18, God where the Bible speaks of Wisdom (see the opening).
    // (after `_frenchJoins` has lowered the verse's capital)
    (
      'elle les a conduits par la mer Rouge',
      'il les a conduits par la mer Rouge',
    ),
    (
      'Mais elle a enseveli leurs ennemis dans la mer, et elle les a retirés',
      'Mais il a enseveli leurs ennemis dans la mer, et il les a retirés',
    ),
  ],
};

const _intros = <String, Map<String, String>>{
  'discipulis suis': {
    'fr': 'Jésus dit à ses disciples',
    'de': 'Jesus sprach zu seinen Jüngern',
    'en': 'Jesus said to His disciples',
    'es': 'Dijo Jesús a sus discípulos',
  },
  'discipulis suis+p': {
    'fr': 'Jésus dit à ses disciples cette parabole',
    'de': 'Jesus sagte zu seinen Jüngern dieses Gleichnis',
    'en': 'Jesus spoke this parable to His disciples',
    'es': 'Dijo Jesús a sus discípulos esta parábola',
  },
  'turbis': {
    'fr': 'Jésus dit aux foules',
    'de': 'Jesus sprach zu dem Volke',
    'en': 'Jesus said to the multitudes',
    'es': 'Dijo Jesús a las turbas',
  },
  'turbis+p': {
    'fr': 'Jésus dit aux foules cette parabole',
    'de': 'Jesus sagte zu dem Volke dieses Gleichnis',
    'en': 'Jesus spoke this parable to the multitudes',
    'es': 'Dijo Jesús a las turbas esta parábola',
  },
  'pharisaeis': {
    'fr': 'Jésus dit aux pharisiens',
    'de': 'Jesus sprach zu den Pharisäern',
    'en': 'Jesus said to the Pharisees',
    'es': 'Dijo Jesús a los fariseos',
  },
  'pharisaeis+p': {
    'fr': 'Jésus dit aux pharisiens cette parabole',
    'de': 'Jesus sagte zu den Pharisäern dieses Gleichnis',
    'en': 'Jesus spoke this parable to the Pharisees',
    'es': 'Dijo Jesús a los fariseos esta parábola',
  },
  'turbis judaeorum': {
    'fr': 'Jésus dit aux foules des Juifs',
    'de': 'Jesus sprach zu den Scharen der Juden',
    'en': 'Jesus said to the multitudes of the Jews',
    'es': 'Dijo Jesús a las turbas de los judíos',
  },
  'judaeis': {
    'fr': 'Jésus dit aux Juifs',
    'de': 'Jesus sprach zu den Juden',
    'en': 'Jesus said to the Jews',
    'es': 'Dijo Jesús a los judíos',
  },
  'principibus sacerdotum et pharisaeis': {
    'fr': 'Jésus dit aux princes des prêtres et aux pharisiens',
    'de': 'Jesus sprach zu den Hohenpriestern und Pharisäern',
    'en': 'Jesus said to the chief priests and the Pharisees',
    'es': 'Dijo Jesús a los príncipes de los sacerdotes y a los fariseos',
  },
};

final _latinIntro = RegExp(
  r'^(?:dixit|dicebat|ait)\s+(?:dominus\s+)?jesus\s+([a-z ]+?)(\s+parabolam\s+(?:hanc|istam))?\s*:\s*',
);

/// A Bible's own words opening the speech ("Und er sprach zu ihnen:").
final _bibleIntros = <String, RegExp>{
  'de': RegExp(
    r'^[^:.?!]{0,140}\b(sprach|sagte|sagen|redete|antwortete)\b[^:.?!]{0,40}:\s*',
  ),
  'en': RegExp(
    r'^[^:.?!]{0,140}\b(said|saith|spoke|spake|answered)\b[^:.?!]{0,40}:\s*',
  ),
  'es': RegExp(
    r'^[^:.?!]{0,140}\b(dijo|dice|decía|respondió)\b[^:.?!]{0,40}:\s*',
  ),
  'fr': RegExp(
    r'^[^:.?!]{0,140}\b(dit|disait|dirent|répondit|parla|disant)\b[^:.?!]{0,40}:\s*',
  ),
};

/// Words joining a verse to the one before ("aber", "also"): dropped where
/// the Missal's first Latin sentence has no "autem", "ergo", "enim".
final _leadingJoins = <String, RegExp>{
  // Only words that do not invert the verb ("Darum ist …" would leave
  // "Ist …").
  'de': RegExp(r'^(Aber|Denn|Nun,)\s+'),
  'en': RegExp(r'^(But|Now|For|And|Then|Therefore|Wherefore)\b,?\s+'),
  'es': RegExp(r'^(Mas|Pero|Y|Pues|Porque|Entonces)\b,?\s+'),
  'fr': RegExp(r'^(Mais|Or|Car|Et|Alors|Puis|Donc)\b,?\s+'),
};
final _innerJoins = <String, RegExp>{
  'de': RegExp(r'^((?:\S+\s+){1,4}?)(?:aber|also|nun|denn)\b(,?)\s+'),
  'es': RegExp(r'^((?:\S+\s+){1,4}?),?\s*pues(,?)\s+'),
};

/// The Missal's opening of a Bible reading by rule, when no [_openings]
/// entry gives it: the words that join the first verse to the one before
/// dropped when the Latin has none, and the speaker the Missal names
/// ("Dixit Jesus discipulis suis") put before the words of Jesus.
String _ruleOpening(String lang, String latin, String? formula, String body) {
  var lat = _plain(latin);
  if (formula != null && lat.startsWith(formula)) {
    lat = lat.substring(formula.length).replaceFirst(RegExp(r'^[:,]\s*'), '');
  }
  final m = _latinIntro.firstMatch(lat);
  final intro = m == null
      ? null
      : _intros['${m[1]!.trim()}${m[2] == null ? '' : '+p'}']?[lang];
  final first = (m == null ? lat : lat.substring(m.end))
      .split(RegExp(r'[.;:?!]'))
      .first;
  String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  var out = body;
  if (!RegExp(
    r'\b(autem|ergo|enim|igitur|vero|itaque|nam|namque|etenim|deinde|tunc)\b',
  ).hasMatch(first)) {
    if (_leadingJoins[lang]?.firstMatch(out) case final j?) {
      out = cap(out.substring(j.end));
    } else if (_innerJoins[lang]?.firstMatch(out) case final j?) {
      // "Es geschah aber, als" → "Es geschah, als".
      final before = j[1]!.trimRight().replaceFirst(RegExp(r',$'), '');
      // Spanish sets it between commas, both its own: "Llegaron, pues, los
      // hijos" → "Llegaron los hijos"; a vocative keeps its comma ("Ahora,
      // oh Señor").
      final between =
          lang == 'es' &&
          j[1]!.trimRight().endsWith(',') &&
          !out.substring(j.end).startsWith(RegExp(r'[¡¿]?[Oo]h\b'));
      out = j[2]!.isEmpty || between
          ? '$before ${out.substring(j.end)}'
          : '$before, ${out.substring(j.end)}';
    }
  }
  final namesJesus = RegExp(
    r'\bJes[uú]s?\b',
  ).hasMatch(out.split(RegExp(r'\s+')).take(12).join(' '));
  if (intro != null && !namesJesus) {
    if (_bibleIntros[lang]?.firstMatch(out) case final b?) {
      out = out.substring(b.end);
    }
    out = '$intro: ${cap(out)}';
  }
  return out;
}

/// [verse] (the translation's last verse of a reading) cut where the
/// Missal's Latin [missal] ends inside the same verse's Latin [latin]: the
/// sentence break of [verse] nearest, by words, to where the Missal's last
/// words fall in [latin]. Null when the Missal reads the verse to its end,
/// or no break lies near enough. Returns (what is kept, what is cut).
(String, String)? _endAsMissal(String verse, String latin, String missal) {
  final la = _words(latin).where((w) => w.isNotEmpty).toList();
  final end = _words(missal).where((w) => w.isNotEmpty).toList();
  if (la.length < 8 || end.length < 3) return null;
  int? at;
  for (final n in [3, 2]) {
    final tail = end.sublist(end.length - n);
    for (var i = la.length - n; i >= 0; i--) {
      if (List.generate(n, (k) => la[i + k] == tail[k]).every((x) => x)) {
        at = i + n;
        break;
      }
    }
    if (at != null) break;
  }
  if (at == null) return null;
  final read = at / la.length;
  if (read >= 0.85) return null;
  final words = verse.split(' ');
  (int, double)? best;
  var count = 0;
  for (final (i, w) in words.indexed) {
    count++;
    if (i == words.length - 1 || !RegExp(r'[.;:!?]$').hasMatch(w)) continue;
    final f = count / words.length;
    if (f < 0.15) continue;
    if (best == null || (f - read).abs() < (best.$2 - read).abs()) {
      best = (i, f);
    }
  }
  if (best == null || (best.$2 - read).abs() > 0.2) return null;
  var kept = words.sublist(0, best.$1 + 1).join(' ');
  kept = kept.replaceFirst(RegExp(r'[;:]$'), '.');
  return (kept, words.sublist(best.$1 + 1).join(' '));
}

/// The [_openings] and [_passages] used (the importer reports the others).
final openingsUsed = <String>{};

/// The [_openings] and [_passages] no reading used.
List<String> unusedOpenings() => [
  for (final list in [..._openings.values, ..._passages.values])
    for (final (from, _) in list)
      if (!openingsUsed.contains(from)) from,
];

/// The book DO may mean by the same abbreviation.
const _otherBook = {'JDT': 'JUD', 'ECC': 'SIR'};

/// The Bible's verse after the Missal's formula: a leading "And"/"E"/"Y"
/// joining it to the previous verse is dropped.
String _afterFormula(String text, String lang) {
  final lead = switch (lang) {
    'en' => RegExp(r'^(And|But|Now|Then) '),
    'pt' => RegExp(r'^(E|Mas|Então) '),
    'es' => RegExp(r'^(Y|Pero|Entonces) '),
    'fr' => RegExp(r'^(Et|Mais|Or|Alors) '),
    // "Da" and "Dann" put the verb first: dropped, they leave "Ward …".
    'de' => RegExp(r'^(Und) '),
    _ => null,
  };
  if (lead == null || !lead.hasMatch(text)) return text;
  final rest = text.replaceFirst(lead, '');
  return rest.isEmpty ? text : rest[0].toUpperCase() + rest.substring(1);
}

/// How a translation writes the title of a reading ("Lesson from the
/// Prophet Isaias"), learned from the readings it has: by the Latin title,
/// else by book. Returns, for a Latin reading block and its section name,
/// the translated title (null if unknown).
String? Function(Block latinReading, String section) readingTitles(
  Map<String, ProperFile> latin,
  Map<String, ProperFile> translated,
) {
  final byTitle = <String, Map<String, int>>{};
  final byBook = <String, Map<String, int>>{};
  void count(Map<String, Map<String, int>> m, String key, String title) =>
      (m[key] ??= {}).update(title, (n) => n + 1, ifAbsent: () => 1);
  String kind(String section) => section.startsWith('Evangelium') ? 'E' : 'L';
  for (final MapEntry(key: id, value: f) in latin.entries) {
    for (final MapEntry(key: name, value: la) in f.sections.entries) {
      if (!readingSection.hasMatch(name)) continue;
      final tr = translated[id]?.sections[name];
      if (tr?.source != null) continue; // only what the translators wrote
      final parts = _parts(la);
      final trTitle = tr?.lines.where((l) => l.kind.isSpoken).firstOrNull?.text;
      if (parts == null || trTitle == null) continue;
      count(byTitle, _plain(parts.title), trTitle);
      count(byBook, '${kind(name)} ${parts.passage.book}', trTitle);
    }
  }
  String? best(Map<String, int>? counts) => counts == null || counts.isEmpty
      ? null
      : (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
            .first
            .key;
  return (block, section) {
    final parts = _parts(block);
    if (parts == null) return null;
    return best(byTitle[_plain(parts.title)]) ??
        best(byBook['${kind(section)} ${parts.passage.book}']);
  };
}

/// The formula before the reading's text: "At that time: Jesus said"; in
/// French "En ce temps-là, Jésus dit" (the time with a comma, as the French
/// missals write it), but "Mes Frères : Tout ce qui".
String _withFormula(String lang, String formula, String body, Bible bible) {
  if (lang == 'fr' && formula.startsWith('En ce')) {
    return '$formula, ${_frenchLower(body, bible)}';
  }
  return '$formula: $body';
}

/// [s] with its first word in lower case, if [bible] writes it so inside a
/// sentence (a name keeps its capital: "Jésus dit"). Glaire's verses each
/// open with a capital.
String _frenchLower(String s, Bible bible) {
  final word = RegExp(r'^\p{L}+', unicode: true).firstMatch(s)?[0];
  return word != null && word != word.toLowerCase() && bible.isCommonWord(word)
      ? s[0].toLowerCase() + s.substring(1)
      : s;
}

/// Glaire's verses joined as one text: a verse that goes on with the
/// sentence of the one before (after a comma or a semicolon) loses the
/// capital its verse gives it ("les étoiles ; et alors").
String _frenchJoins(String text, Bible bible) => text.replaceAllMapped(
  RegExp(r'([,;]\s*)([^\s,;]+)'),
  (m) => '${m[1]}${_frenchLower(m[2]!, bible)}',
);
