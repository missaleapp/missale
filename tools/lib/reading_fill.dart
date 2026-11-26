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
    'de': 'In jener Zeit',
  },
  'in diebus illis': {
    'en': 'In those days',
    'pt': 'Naqueles dias',
    'es': 'En aquellos días',
    'de': 'In jenen Tagen',
  },
  'fratres': {
    'en': 'Brethren',
    'pt': 'Irmãos',
    'es': 'Hermanos',
    'de': 'Brüder',
  },
  'carissimi': {
    'en': 'Dearly beloved',
    'pt': 'Caríssimos',
    'es': 'Carísimos',
    'de': 'Geliebteste',
  },
  'carissime': {
    'en': 'Dearly beloved',
    'pt': 'Caríssimo',
    'es': 'Carísimo',
    'de': 'Geliebtester',
  },
  'haec dicit dominus deus': {
    'en': 'Thus saith the Lord God',
    'pt': 'Isto diz o Senhor Deus',
    'es': 'Esto dice el Señor Dios',
    'de': 'So spricht Gott der Herr',
  },
  'haec dicit dominus': {
    'en': 'Thus saith the Lord',
    'pt': 'Isto diz o Senhor',
    'es': 'Esto dice el Señor',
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
}) {
  final titleOf = readingTitles(latin, translated);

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
          Line(Kind.text, withFormula ? '$formula: $body' : body),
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
    // Prov 8:24, to "ego jam concépta eram" (bin/missal_vulgate.dart).
    (
      'and I was already conceived. neither had the fountains of waters as yet sprung out: Now therefore',
      'and I was already conceived. Now therefore',
    ),
  ],
};

const _intros = <String, Map<String, String>>{
  'discipulis suis': {
    'de': 'Jesus sprach zu seinen Jüngern',
    'en': 'Jesus said to His disciples',
    'es': 'Dijo Jesús a sus discípulos',
  },
  'discipulis suis+p': {
    'de': 'Jesus sagte zu seinen Jüngern dieses Gleichnis',
    'en': 'Jesus spoke this parable to His disciples',
    'es': 'Dijo Jesús a sus discípulos esta parábola',
  },
  'turbis': {
    'de': 'Jesus sprach zu dem Volke',
    'en': 'Jesus said to the multitudes',
    'es': 'Dijo Jesús a las turbas',
  },
  'turbis+p': {
    'de': 'Jesus sagte zu dem Volke dieses Gleichnis',
    'en': 'Jesus spoke this parable to the multitudes',
    'es': 'Dijo Jesús a las turbas esta parábola',
  },
  'pharisaeis': {
    'de': 'Jesus sprach zu den Pharisäern',
    'en': 'Jesus said to the Pharisees',
    'es': 'Dijo Jesús a los fariseos',
  },
  'pharisaeis+p': {
    'de': 'Jesus sagte zu den Pharisäern dieses Gleichnis',
    'en': 'Jesus spoke this parable to the Pharisees',
    'es': 'Dijo Jesús a los fariseos esta parábola',
  },
  'turbis judaeorum': {
    'de': 'Jesus sprach zu den Scharen der Juden',
    'en': 'Jesus said to the multitudes of the Jews',
    'es': 'Dijo Jesús a las turbas de los judíos',
  },
  'judaeis': {
    'de': 'Jesus sprach zu den Juden',
    'en': 'Jesus said to the Jews',
    'es': 'Dijo Jesús a los judíos',
  },
  'principibus sacerdotum et pharisaeis': {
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
};

/// Words joining a verse to the one before ("aber", "also"): dropped where
/// the Missal's first Latin sentence has no "autem", "ergo", "enim".
final _leadingJoins = <String, RegExp>{
  // Only words that do not invert the verb ("Darum ist …" would leave
  // "Ist …").
  'de': RegExp(r'^(Aber|Denn|Nun,)\s+'),
  'en': RegExp(r'^(But|Now|For|And|Then|Therefore|Wherefore)\b,?\s+'),
  'es': RegExp(r'^(Mas|Pero|Y|Pues|Porque|Entonces)\b,?\s+'),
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
