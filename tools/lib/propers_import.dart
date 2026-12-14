/// Imports the Propers of the Mass: every Tempora, Sancti and Commune file
/// of Divinum Officium (DO), with its Mass sections resolved for 1962.
///
/// Each file is kept on its own. Which files make a day's Mass, and what a
/// Saint takes from its Common (DO's `vide C4a` in the rank), depends on
/// the date and is decided by the app's calendar. A translation must be
/// taken from the same file as the Latin it accompanies: a translation file
/// that lacks a proper section must not fall back to its Common, whose text
/// differs from the proper Latin.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'bible.dart';
import 'do_files.dart';
import 'do_parser.dart';
import 'do_source.dart';
import 'headings.dart';
import 'languages.dart';
import 'line_hash.dart';

export 'line_hash.dart' show lineHash, lineWords;
import 'missal_check.dart';
import 'missal_fill.dart';
import 'missal_texts.dart';
import 'german_missal.dart' show MissalBook;
import 'holy_week.dart';
import 'german_missal_fill.dart';
import 'reading_fill.dart';
import 'translation_align.dart';
import 'translation_files.dart';

part 'propers_fixes.dart';

/// Sections said at Mass. The Commons also hold the Office (`Lectio1`,
/// `Oratio Prima`...), which is left out.
final massSection = RegExp(
  r'^(Introitus|Oratio|Lectio|Graduale|Tractus|Sequentia|Evangelium|'
  r'Offertorium|Secreta|Communio|Postcommunio|Super populum|Commemoratio|'
  r'Communicantes|Prelude|Ultima Evangelium|Post Missam|Præfatio|Pinsert|'
  r'Maundi|Benedictio Fontis|BenedictioNuptialis|Munda Cor|Proph_)',
);
final officeSection = RegExp(
  r'^Lectio(\d| Prima| M\d)|^Oratio (Prima|Tertia|Sexta|Nona|Completorium)'
  r'|^Oratio \d+$|^Oratio_(a_porta|Fid)$',
);

bool isMassSection(String name) =>
    massSection.hasMatch(name) && !officeSection.hasMatch(name);

/// Files of the Ordinary imported with the Propers, and which of their
/// sections (null: all).
const ordinaryParts = <String, Set<String>?>{
  'Ordo/Prefationes': null,
  'Ordo/Prayers': {
    'Gloria',
    'Requiem',
    'Oremus',
    'Flectamus',
    'Dominus vobiscum',
  },
};

/// Spelling variants of the `$` conclusions found in DO's files.
const _macroAliases = {
  'Per Dominium': 'Per Dominum',
  'Per Dominums': 'Per Dominum',
  'Per dominum': 'Per Dominum',
  'per Dominum': 'Per Dominum',
  'Per Dominum ejusdem': 'Per Dominum eiusdem',
  'Per eundum': 'Per eundem',
  'Deo Gratias': 'Deo gratias',
};

/// Paschaltide alleluias, written in parentheses (`(Allelúja.)`; in
/// Portuguese `(T. P. Aleluia.)`, English once `(P.T. Alleluia.)`): said only in Paschaltide, which the app
/// knows from the date. Marked `⦅…⦆`, apart from the inline rubrics.
final _paschalAlleluia = RegExp(
  r'\((?:(?:T\.\s*P|P\.\s*T)\.\s*)?(Al+[eé]l[uú][ij]?[aá]h?[^()]*|Aleluya[^()]*)\)',
  caseSensitive: false,
);
const paschalOpen = '⦅', paschalClose = '⦆';

/// One DO file: its Mass sections and, in Latin, what the calendar needs.
class ProperFile {
  ProperFile(this.id);

  /// `Tempora/Adv1-0`, `Sancti/12-04`, `Commune/C4a`.
  final String id;

  /// DO's `[Officium]`: the title of the Mass.
  String? title;

  /// DO's `[Name]`: the Saint's name, put in for `N.` in a Common's text.
  /// Lines such as `Oratio=...` give the name for one section.
  String? name;

  /// Latin only: DO's `[Rank]` fields (`title;;class;;value;;vide C4a`).
  List<String>? rank;

  /// Latin only: DO's `[Rule]` lines (`Gloria`, `Credo`, `Prefatio=Pasch`).
  List<String>? rule;

  final sections = <String, Block>{};

  Map<String, Object?> toJson() => {
    if (title != null) 'title': title,
    if (name != null) 'name': name,
    if (rank != null) 'rank': rank,
    if (rule != null) 'rule': rule,
    'sections': {
      for (final MapEntry(:key, :value) in sections.entries)
        key: value.toJson(),
    },
  };
}

class PropersImport {
  PropersImport(
    this.files,
    this.warnings,
    this.alignmentReport, [
    this.fills = const {},
    this.missalFills = const {},
  ]);

  /// Language code → the readings filled from a Bible (see reading_fill.dart).
  final Map<String, FillResult> fills;

  /// Language code → the texts filled from a hand missal (missal_fill.dart).
  final Map<String, FillResult> missalFills;

  /// Readings filled by the second Bible ([importPropers]'s `secondBibles`).
  final secondFills = <String, FillResult>{};

  /// Language code → sections filled with the translation's own text of the
  /// same Latin in another file ("file [section] ← file [section]").
  final sameLatin = <String, List<String>>{};

  /// Language code → the Paschaltide alleluias a translation lacked or did
  /// not mark ("file [section]: added|marked …"), and the blocks left as
  /// they are because their lines do not pair with the Latin's.
  final paschal = <String, List<String>>{};

  /// The German Holy Week lines taken whole from the Bible or the German
  /// Ordinary (`holy_week.dart`): trusted, the review leaves them out.
  final holyWeekTrusted = <String>{};

  /// What Pachtler's missal replaced of the German own translations.
  final germanMissals = <(MissalBook, GermanMissalResult)>[];

  /// Language code → the sections filled from the project's own translations.
  final ownTranslations = <String, FillResult>{};

  /// Language code → the sections composed line by line of the translation's
  /// own renderings of the same Latin lines elsewhere.
  final sameLines = <String, FillResult>{};

  /// Language code → file id → file.
  final Map<String, Map<String, ProperFile>> files;
  final List<String> warnings;
  final String alignmentReport;

  Map<String, Object?> toJson(String lang) => {
    for (final MapEntry(:key, :value) in files[lang]!.entries)
      key: value.toJson(),
  };
}

/// The ids of every Tempora, Sancti and Commune file in Latin under the
/// checkout's `web/www`.
List<String> properFileIds(String wwwDir) {
  // DO's files, and this missal's own that DO has not (`ownDoDir`: the
  // Nuptial Mass, the Requiems of burial and anniversary).
  List<String> list(String dir, String prefix, [RegExp? only]) => {
    for (final root in [wwwDir, ownDoDir])
      if (Directory(p.join(root, dir)) case final d when d.existsSync())
        for (final f in d.listSync().whereType<File>())
          if (f.path.endsWith('.txt') &&
              (only == null || only.hasMatch(p.basename(f.path))))
            '$prefix/${p.basenameWithoutExtension(f.path)}',
  }.toList()..sort();

  return [
    ...list('missa/Latin/Tempora', 'Tempora'),
    ...list('missa/Latin/Sancti', 'Sancti'),
    ...{
      ...list('missa/Latin/Commune', 'Commune'),
      ...list('horas/Latin/Commune', 'Commune', RegExp(r'^C\d')),
    },
  ];
}

/// Imports every language of [doLanguages], then fills what each
/// translation lacks, in this order (each step fills only what the ones
/// before it left):
///
/// 1. the translation's own text of the same Latin in another file;
/// 2. a block composed line by line of its renderings of the same Latin
///    lines elsewhere;
/// 3. a public-domain hand missal ([missals]), then the texts assembled by
///    hand from its two OCRs (`missal_texts.dart`);
/// 4. blocks composed of DO's own prayers from other Masses, and the
///    project's own translations from the Latin ([own]);
/// 5. a public-domain Bible for the readings ([bibles]).
///
/// Then each translated block is aligned sentence by sentence with its
/// Latin.
PropersImport importPropers(
  String wwwDir, {
  List<String>? ids,
  Map<String, Bible> bibles = const {},

  /// A second Bible by language, for the readings [bibles] cannot give.
  Map<String, Bible> secondBibles = const {},
  Map<String, (String, List<MissalEntry>)> missals = const {},

  /// Words a second OCR of an OCR'd missal also read, by language: real
  /// words, not misreadings (see [fillFromMissal]'s vocabulary).
  Map<String, Set<String>> witnessWords = const {},

  /// That second OCR's pages, by language: where our scan misread a word,
  /// it may have read it rightly (see ocr_merge.dart).
  Map<String, List<String>> witnessPages = const {},

  /// The project's translation files, by language (`translation_files.dart`).
  Map<String, OwnTranslations> own = const {},

  /// Pachtler's Latin-German missal (`german_missal.dart`): its folder of pages
  /// and the German Bible whose words are trusted.
  List<(String, MissalBook)> germanMissals = const [],

  /// The German of the Holy Week ceremonies, line by line (`holy_week.dart`).
  Map<String, String> holyWeekGerman = const {},

  /// The German Ordinary's lines by their Latin (`ordinaryGerman`), for the
  /// prayers of the Mass inside the ceremonies.
  Map<String, String> holyWeekOrdinary = const {},

  /// Hymns, sequences and the Litany in a missal of the time's German, by
  /// their Latin line (`de_schott1894.json`), and that book's name.
  Map<String, String> schottGerman = const {},
  String schottSource = '',

  /// The German Bible whose words are trusted, for [germanMissals].
  String? germanBible,

  /// DO's sections that are not to be used, by language: "file [section]"
  /// (`tools/data/excluded/LANG.txt`, read by [readExcluded]).
  Map<String, Set<String>> excluded = const {},

  /// New wording for some of those lines, by language: the old line's hash →
  /// the new text (`tools/data/excluded/LANG-replace.json`, [readReplaced]).
  Map<String, Map<String, String>> replaced = const {},

  /// Languages whose DO Propers are not to be used where a public-domain
  /// source gives them (`--public-domain-first`): the Bible's readings
  /// (`--bible`) and the books' prayers and chants
  /// (`data/translations/LANG.NAME.json`) in place of DO's, DO's kept only
  /// where they cannot fill. French: DO's are the Abbaye du Barroux's, given
  /// for this app only; this builds the French without them.
  Set<String> publicDomainFirst = const {},
}) {
  final warnings = <String>[];
  final holyWeekTrusted = <String>{};
  final conclusionsOf = <String, Map<String, List<Line>>>{};
  final out = _readDo(wwwDir, ids, conclusionsOf, warnings);
  _dropExcluded(out, excluded, replaced, warnings);
  _dropCopies(out, warnings);
  _matchConclusions(out, conclusionsOf);
  final latin = out['la']!;
  final translations = {
    for (final MapEntry(:key, :value) in out.entries)
      if (key != 'la') key: value,
  };

  // 1, 2: DO's own wording, from other Masses.
  final sameLatin = {
    for (final MapEntry(key: code, value: byId) in translations.entries)
      code: fillFromSameLatin(latin, byId),
  };
  final sameLines = {
    for (final MapEntry(key: code, value: byId) in translations.entries)
      code: fillFromSameLines(
        latin,
        byId,
        conclusionsOf['la']!,
        conclusionsOf[code]!,
      ),
  };

  // 3: a hand missal (the Missal's own wording).
  final missalFills = {
    for (final MapEntry(key: lang, value: (name, entries)) in missals.entries)
      if (translations.containsKey(lang))
        lang: _fillFromMissals(
          lang,
          name,
          entries,
          out,
          conclusionsOf,
          bible: bibles[lang],
          witnessWords: witnessWords[lang],
          witnessPages: witnessPages[lang],
          warnings: warnings,
        ),
  };

  // 4: DO's prayers composed, then the project's own translations.
  final ownFills = <String, FillResult>{};
  for (final MapEntry(key: lang, value: files) in own.entries) {
    if (!translations.containsKey(lang)) continue;
    final fill = ownFills[lang] = FillResult();
    void assemble(
      String? source,
      Map<String, List<String>> texts,
      Map<String, String> rubrics,
      String what,
    ) {
      final unused = <String>[];
      fillAssembled(
        source,
        texts,
        latin,
        out[lang]!,
        conclusionsOf['la']!,
        conclusionsOf[lang]!,
        rubrics,
        fill,
        unused,
        ownRubrics: true,
      );
      for (final u in unused) {
        warnings.add('$lang: $what $u does not fit its Latin');
      }
    }

    // DO's wording, so shown with no note.
    assemble(
      null,
      {
        for (final MapEntry(:key, :value) in files.compositions.entries)
          key: switch (value) {
            final List<String> lines => lines,
            final String from => _linesOf(latin, out[lang]!, key, from) ?? [],
            _ => const [],
          },
      },
      const {},
      'composed text',
    );
    if (lang == 'de' && holyWeekGerman.isNotEmpty) {
      final week = holyWeekTexts(
        holyWeekGerman,
        latin,
        conclusionsOf['la']!,
        bibles['de'],
        ordinary: holyWeekOrdinary,
      );
      holyWeekTrusted.addAll(week.trusted);
      files.texts.addAll(week.texts);
      // A heading is not a rubric: the table gives it through the rubrics.
      files.rubrics.addAll(holyWeekGerman);
      for (final m in week.missing) {
        warnings.add('de: Holy Week line without German: "$m"');
      }
    }
    final booksFirst = languageByCode(lang).booksBeforeOwn;
    if (!booksFirst) {
      assemble(files.name, files.texts, files.rubrics, 'own translation');
    }
    // Then (or first: [DoLanguage.booksBeforeOwn]) a book's texts (a public-domain missal read by OCR), where the own
    // translation leaves a section empty; in a language whose DO texts are
    // not to be used where a book gives them ([publicDomainFirst]), DO's
    // texts of the same Latin are set aside first, kept where the book's does
    // not fit.
    for (final (source, texts) in files.books) {
      final aside = <(String, String), Block>{};
      if (publicDomainFirst.contains(lang)) {
        String spoken(Block b) => [
          for (final l in b.lines)
            if (l.kind.isSpoken) l.text,
        ].join('\n');
        final wanted = <String>{
          for (final key in texts.keys)
            if (RegExp(r'^(\S+) \[(.+)\]$').firstMatch(key) case final m?)
              if (latin[m[1]]?.sections[m[2]] case final la?) spoken(la),
        };
        for (final MapEntry(key: id, value: f) in out[lang]!.entries) {
          for (final name in f.sections.keys.toList()) {
            final la = latin[id]?.sections[name];
            if (f.sections[name]!.source == null &&
                la != null &&
                wanted.contains(spoken(la))) {
              aside[(id, name)] = f.sections.remove(name)!;
            }
          }
        }
      }
      assemble(source, texts, files.rubrics, source);
      for (final MapEntry(key: (id, name), value: block) in aside.entries) {
        out[lang]![id]!.sections[name] ??= block;
      }
    }
    if (booksFirst) {
      assemble(files.name, files.texts, files.rubrics, 'own translation');
    }
    // A heading the own translation takes from the Latin ("De lotione
    // pedum"), in the language where [DoLanguage.fromLatin] knows it.
    for (final file in out[lang]!.values) {
      for (final block in file.sections.values) {
        if (block.source == files.name ||
            files.books.any((b) => b.$1 == block.source)) {
          _applyFromLatin(block, languageByCode(lang));
        }
      }
    }
  }

  // The German of a book of the time, where it has what we translated.
  final germanFills = germanMissals.isEmpty
      ? const <(MissalBook, GermanMissalResult)>[]
      : readAndFillGermanMissals(
          germanMissals,
          germanBible!,
          latin,
          out['de']!,
          languageByCode('de').ownTranslation,
        );
  if (germanFills.isNotEmpty) {
    for (final u in unusedGermanMissalFixes(germanFills.map((f) => f.$2))) {
      warnings.add('de: German missal correction found nothing: "$u"');
    }
  }
  // Hymns, sequences and the Litany as a missal of the time gives them in
  // German (`de_schott1894.json`, transcribed by hand): a line of this
  // missal's own German whose Latin is there takes it; a block all of whose
  // spoken lines are there is that book's.
  if (schottGerman.isNotEmpty && out['de'] != null) {
    final used = <String>{};
    final own = languageByCode('de').ownTranslation;
    for (final MapEntry(key: id, value: f) in out['de']!.entries) {
      for (final MapEntry(key: name, value: block) in f.sections.entries) {
        final la = latin[id]?.sections[name];
        if (block.source != own ||
            la == null ||
            la.lines.length != block.lines.length) {
          continue;
        }
        var spoken = 0, taken = 0;
        for (var i = 0; i < la.lines.length - (la.conclusion ?? 0); i++) {
          // A line said alike in both ("Amen.") is anyone's.
          if (!la.lines[i].kind.isSpoken ||
              la.lines[i].text == block.lines[i].text) {
            continue;
          }
          spoken++;
          final german = schottGerman[la.lines[i].text];
          if (german == null) continue;
          block.lines[i] = Line(block.lines[i].kind, german);
          holyWeekTrusted.add(german);
          used.add(la.lines[i].text);
          taken++;
        }
        if (taken > 0 && taken == spoken) block.source = schottSource;
      }
    }
    for (final l in schottGerman.keys.where((k) => !used.contains(k))) {
      warnings.add('de: Schott 1894 line found nowhere: "$l"');
    }
  }

  // 5: a Bible for the readings still missing. In a language whose DO
  // readings are not to be used where a Bible can give them
  // ([publicDomainFirst]), they are set aside first and kept only where it cannot.
  final setAside = <String, Map<(String, String), Block>>{};
  final learnedTitles = <String, String? Function(Block, String)>{};
  for (final lang in bibles.keys) {
    if (!translations.containsKey(lang) || !publicDomainFirst.contains(lang)) {
      continue;
    }
    learnedTitles[lang] = readingTitles(latin, out[lang]!);
    final aside = setAside[lang] = {};
    for (final MapEntry(key: id, value: f) in out[lang]!.entries) {
      for (final name in f.sections.keys.toList()) {
        if (readingSection.hasMatch(name) && f.sections[name]!.source == null) {
          aside[(id, name)] = f.sections.remove(name)!;
        }
      }
    }
  }
  final fills = {
    for (final MapEntry(key: lang, value: bible) in bibles.entries)
      if (translations.containsKey(lang))
        lang: fillReadings(
          lang,
          bible,
          latin,
          out[lang]!,
          // The Vulgate a Bible comes with (Allioli's) also serves the
          // others, whose verses follow it, to find where a reading ends.
          vulgate: bibles.values.map((b) => b.latin).nonNulls.firstOrNull,
          titles: learnedTitles[lang],
        ),
  };
  // Then the second Bible, for the readings the first could not give.
  final secondFills = {
    for (final MapEntry(key: lang, value: bible) in secondBibles.entries)
      if (translations.containsKey(lang))
        lang: fillReadings(
          lang,
          bible,
          latin,
          out[lang]!,
          vulgate: bibles.values.map((b) => b.latin).nonNulls.firstOrNull,
        ),
  };
  // DO's readings back where no Bible could give them.
  for (final MapEntry(key: lang, value: aside) in setAside.entries) {
    for (final MapEntry(key: (id, name), value: block) in aside.entries) {
      final f = out[lang]![id]!;
      if (f.sections[name] != null) continue;
      f.sections[name] = block;
      fills[lang]!.keptDo.add('$id [$name]');
    }
  }

  _keepParentheses(out);
  // The Propers' genuflection ("Hic genuflectitur" at the Word made flesh,
  // the Veni Sancte Spiritus) is written as most of DO's Propers write it,
  // in lower case: the guide translates the Credo's "Hic genuflectitur",
  // which says when to stand again, and this one apart.
  for (final file in out['la']!.values) {
    for (final block in file.sections.values) {
      for (final (i, l) in block.lines.indexed) {
        if (l.text.contains('⟦Hic genuflectitur⟧')) {
          block.lines[i] = Line(
            l.kind,
            l.text.replaceAll('⟦Hic genuflectitur⟧', '⟦hic genuflectitur⟧'),
          );
        }
      }
    }
  }
  _headings(out, warnings);
  final paschal = _paschalAlleluias(out);
  return PropersImport(out, warnings, _alignAll(out), fills, missalFills)
    ..secondFills.addAll(secondFills)
    ..paschal.addAll(paschal)
    ..sameLatin.addAll(sameLatin)
    ..ownTranslations.addAll(ownFills)
    ..germanMissals.addAll(germanFills)
    ..holyWeekTrusted.addAll(holyWeekTrusted)
    ..sameLines.addAll(sameLines);
}

/// A heading the Latin opens a block with, saying whose prayer follows
/// ("Pro Dominica", "Pro S. Anastasia", "Pro Octava Nativitatis."), that a
/// translation lacks (its text came from the same prayer elsewhere, which
/// has none) or left in Latin: in the translation's words
/// ([DoLanguage.fromLatin]). A filled block may be shared with a file whose
/// Latin has no heading: the file gets a copy.
void _headings(
  Map<String, Map<String, ProperFile>> out,
  List<String> warnings,
) {
  final latin = out['la']!;
  for (final MapEntry(key: code, value: files) in out.entries) {
    if (code == 'la') continue;
    final fromLatin = languageByCode(code).fromLatin;
    for (final MapEntry(key: id, value: f) in files.entries) {
      for (final MapEntry(key: s, value: b) in f.sections.entries.toList()) {
        final lb = latin[id]?.sections[s];
        if (lb == null || lb.lines.isEmpty) continue;
        final head = lb.lines.first;
        if (head.kind != Kind.rubric || !head.text.startsWith('Pro ')) continue;
        final words =
            fromLatin?.call(head.text) ??
            commemorationHeadings[code]?[head.text.trim()];
        final first = b.lines.isEmpty ? null : b.lines.first;
        if (first?.kind == Kind.rubric) {
          // Still the Latin (DO's French adds a full stop: "Pro Dominica.").
          String bare(String s) => s.trim().replaceFirst(RegExp(r'\.$'), '');
          if (bare(first!.text) != bare(head.text)) continue;
          if (words == null) {
            warnings.add('$code: heading left in Latin: "${head.text}"');
            continue;
          }
        } else if (words == null) {
          warnings.add('$code: heading without a translation: "${head.text}"');
          continue;
        }
        final copy = Block(b.when)
          ..lines.addAll([
            Line(Kind.rubric, words),
            ...b.lines.skip(first?.kind == Kind.rubric ? 1 : 0),
          ])
          ..conclusion = b.conclusion
          ..source = b.source;
        f.sections[s] = copy;
      }
    }
  }
}

/// The alleluia in each translation, as its texts write it.
const _alleluia = {
  'en': 'Alleluia',
  'pt': 'Aleluia',
  'es': 'Aleluya',
  'fr': 'Alléluia',
  'de': 'Alleluja',
};

final _alleluiaWord = RegExp(
  r'(?:al+[eé]l[uú][ij]?[aá]h?|aleluya)',
  caseSensitive: false,
);

/// A translation line whose Latin ends in Paschaltide alleluias (`⦅…⦆`)
/// gets them too: its own closing alleluias marked, or the alleluias added
/// in its language. DO's translations leave them out or write them
/// unmarked, so the translation would say them all year, or never.
/// Lines are paired one to one; a block whose spoken lines do not pair is
/// listed and left as it is.
Map<String, List<String>> _paschalAlleluias(
  Map<String, Map<String, ProperFile>> out,
) {
  final report = <String, List<String>>{};
  final latin = out['la']!;
  for (final MapEntry(key: lang, value: files) in out.entries) {
    final word = _alleluia[lang];
    if (word == null) continue;
    final notes = report[lang] = [];
    for (final MapEntry(key: id, value: file) in files.entries) {
      for (final MapEntry(key: section, value: block)
          in file.sections.entries) {
        final la = latin[id]?.sections[section];
        if (la == null) continue;
        final laSpoken = [
          for (final l in la.lines)
            if (l.kind.isSpoken) l.text,
        ];
        if (!laSpoken.any((t) => t.contains(paschalOpen))) continue;
        final spoken = [
          for (final (i, l) in block.lines.indexed)
            if (l.kind.isSpoken) i,
        ];
        if (spoken.any((i) => block.lines[i].text.contains(paschalOpen))) {
          continue;
        }
        if (spoken.length != laSpoken.length) {
          notes.add('$id [$section]: left as it is (its lines do not pair)');
          continue;
        }
        for (final (k, i) in spoken.indexed) {
          final l = laSpoken[k];
          final m = RegExp(
            '$paschalOpen([^$paschalClose]*)$paschalClose'
            r'\s*$',
          ).firstMatch(l);
          if (m == null) continue;
          final n = _alleluiaWord.allMatches(m[1]!).length;
          if (n == 0) continue;
          final line = block.lines[i];
          final closing = RegExp(
            '(?:${_alleluiaWord.pattern}'
            r'[\s,;:.!]*'
            '){$n}'
            r'$',
            caseSensitive: false,
          ).firstMatch(line.text);
          final String text;
          if (closing != null) {
            final head = line.text.substring(0, closing.start).trimRight();
            final tail = line.text.substring(closing.start).trim();
            text = head.isEmpty
                ? '$paschalOpen$tail$paschalClose'
                : '$head $paschalOpen$tail$paschalClose';
            notes.add('$id [$section]: marked "$tail"');
          } else {
            final words = [
              for (var j = 0; j < n; j++) j == 0 ? word : word.toLowerCase(),
            ].join(', ');
            text = '${line.text.trimRight()} $paschalOpen$words.$paschalClose';
            notes.add('$id [$section]: added "$words."');
          }
          block.lines[i] = Line(line.kind, text);
        }
      }
    }
  }
  return report;
}

/// Every language's files as DO has them (conditions evaluated for 1960,
/// references resolved within the language, `$` conclusions expanded),
/// with the parts of the Ordinary that vary with the day. Each language's
/// conclusions are put in [conclusionsOf].
Map<String, Map<String, ProperFile>> _readDo(
  String wwwDir,
  List<String>? ids,
  Map<String, Map<String, List<Line>>> conclusionsOf,
  List<String> warnings,
) {
  final files = DoFiles(wwwDir);
  final out = <String, Map<String, ProperFile>>{};
  for (final lang in doLanguages) {
    final misreadingsFound = <String>{};
    final prayers = conclusionsOf[lang.code] = conclusions(
      readDo(wwwDir, p.join('missa', lang.folder, 'Ordo', 'Prayers.txt'))!,
      lang.folder,
    );
    Block parse(String id, String key, String text) =>
        parseProper(text, lang.folder, prayers, (m) {
          warnings.add('${lang.code} $id [$key]: unknown \$$m');
        });

    // The prayers DO's ceremonies include: "&DominusVobiscum" (the first
    // two lines of [Dominus], as DO's macro prints them) and "&Gloria" (the
    // Gloria Patri after a psalm). The Introit's &Gloria stays an include,
    // which the app leaves out in Passiontide.
    final prayerFile = readDo(
      wwwDir,
      p.join('missa', lang.folder, 'Ordo', 'Prayers.txt'),
    )!;
    String? prayer(String name) {
      final m = RegExp(
        r'^\[' +
            RegExp.escape(name) +
            // To the blank line or next section ("$" would end at the line).
            r'\]\r?\n(.*?)(?=\r?\n[ \t]*\r?\n|\r?\n\[|(?![\s\S]))',
        multiLine: true,
        dotAll: true,
      ).firstMatch(prayerFile);
      return m?[1]?.replaceAll('\r', '');
    }

    final dominus = prayer('Dominus')?.split('\n').take(2).join('\n');
    final gloriaPatri = prayer('Gloria');
    String expandIncludes(String key, String text) {
      // One Introit writes the include with an accent (the Holy Maccabees').
      text = text.replaceAll(
        RegExp(r'^&Glória\s*$', multiLine: true),
        '&Gloria',
      );
      if (key.startsWith('Introitus')) return text;
      if (dominus != null) {
        text = text.replaceAll(
          RegExp(r'^&DominusVobiscum\s*$', multiLine: true),
          dominus,
        );
      }
      if (gloriaPatri != null) {
        text = text.replaceAll(
          RegExp(r'^&Gloria\s*$', multiLine: true),
          gloriaPatri,
        );
      }
      return text;
    }

    /// [text] with this missal's fixes to DO's text ([_misreadings],
    /// [_properFixes]).
    String fixed(String id, String key, String text) {
      // DO marks the Pope's and the bishop's names "N.p" and "N.b" (the
      // Exsultet, the Pope's anniversary): the plain "N." the reader shows.
      text = text.replaceAll(RegExp(r'\bN\.[pb](?=[\s,.;:]|$)'), 'N.');
      // A verse written on its reference line ("!Ps 66:2. Que Dieu…",
      // "!Heb 11:33-39 Hermanos: …") would be taken for a rubric.
      if (lang.code != 'la') {
        text = text
            .replaceAllMapped(
              RegExp(
                r'^(!(?:[1-4] ?)?[A-Z][a-zéá]+\.? \d+[:,]\d+(?:[-–,.;] ?\d+)*\.?) +(\p{Lu}\p{Ll}+\b.{25,})$',
                multiLine: true,
                unicode: true,
              ),
              (m) => '${m[1]}\n${m[2]}',
            )
            // A verse that keeps its psalm's reference ("V. Ps 92:1 O Senhor…"):
            // the Latin has none there.
            .replaceAll(
              RegExp(
                r'^V\. (?:Ps|Sl)\.? \d+:\d+(?:[-–,] ?\d+)*\.? ',
                multiLine: true,
              ),
              'V. ',
            );
      }
      for (final (from, to)
          in _misreadings[lang.folder] ?? const <(String, String)>[]) {
        if (text.contains(from)) {
          misreadingsFound.add(from);
          text = text.replaceAll(from, to);
        }
      }
      for (final (from, to)
          in _properFixes['${lang.folder}/$id [$key]'] ??
              const <(String, String)>[]) {
        if (!text.contains(from)) {
          warnings.add(
            '${lang.code} $id [$key]: source fix found nothing: "$from"',
          );
        }
        text = text.replaceAll(from, to);
      }
      return text;
    }

    final byId = out[lang.code] = {};
    for (final id in ids ?? properFileIds(wwwDir)) {
      final s = files.resolved(lang.code, id);
      if (s == null) continue;
      final f = ProperFile(id)
        ..title = _oneLine(s['Officium'])
        // DO writes "Secrata=" twice (St Blaise, St Benedict).
        ..name = s['Name']?.trim().replaceAll('Secrata=', 'Secreta=');
      if (lang.code == 'la') {
        f
          ..rank = _oneLine(s['Rank'])?.split(';;')
          ..rule = [
            for (final l in (s['Rule'] ?? '').split('\n'))
              if (l.trim().isNotEmpty) l.trim(),
          ];
      }
      // "Sub unica conclusione": a commemoration said under the prayer's
      // conclusion (St Peter's on St Paul's days, St Paul's on St Peter's),
      // the first prayer's own conclusion left out, as DO's engine does for
      // 1960 (propers.pl: the first "$Per"/"$Qui" line removed). The rule
      // is the Latin file's.
      final subUnica = RegExp(
        r'Sub unica concl(usione)?\s*$',
        multiLine: true,
        caseSensitive: false,
      ).hasMatch(files.resolved('la', id)?['Rule'] ?? '');
      for (final MapEntry(:key, :value) in s.entries) {
        if (!isMassSection(key)) continue;
        var text = value;
        if (subUnica &&
            const {'Oratio', 'Secreta', 'Postcommunio'}.contains(key)) {
          text = text.replaceFirst(
            RegExp(r'^\$(Per|Qui) .*\n', multiLine: true),
            '',
          );
        }
        final block = parse(id, key, fixed(id, key, expandIncludes(key, text)));
        _applyFromLatin(block, lang);
        if (block.lines.isNotEmpty) f.sections[key] = block;
      }
      if (f.sections.isNotEmpty || f.rank != null) byId[id] = f;
    }
    // The parts of the Ordinary that vary with the day: the Prefaces,
    // Communicantes and Hanc igitur, and the prayers the Propers include.
    for (final MapEntry(key: id, value: wanted) in ordinaryParts.entries) {
      final s = files.resolved(lang.code, id) ?? const {};
      final f = ProperFile(id);
      for (final MapEntry(:key, :value) in s.entries) {
        if (key == '__preamble' || wanted != null && !wanted.contains(key)) {
          continue;
        }
        final block = parse(id, key, fixed(id, key, value));
        _applyFromLatin(block, lang);
        if (block.lines.isNotEmpty) f.sections[key] = block;
      }
      byId[id] = f;
    }
    for (final (from, _)
        in _misreadings[lang.folder] ?? const <(String, String)>[]) {
      // Checked on a whole import only (tests read a few files).
      if (ids == null && !misreadingsFound.contains(from)) {
        warnings.add('${lang.code}: misreading fix found nothing: "$from"');
      }
    }
  }
  return out;
}

/// A translation's parentheses are its own words ("he that readeth, let him
/// understand") unless its Latin has an inline rubric there: the parser marks
/// every parenthesis `⟦…⟧`, which the app drops from a translation, so a
/// section whose Latin has none gets its parentheses back; where the Latin has
/// one (a genuflection), only the translation's own rubric stays one.
/// A translation's closing `$` conclusion that is not the Latin's (DO's
/// Spanish Advent II Collect ends "Qui vivis" where the Latin has "Qui
/// tecum"): the translation's own wording of the Latin's conclusion instead.
int _matchConclusions(
  Map<String, Map<String, ProperFile>> out,
  Map<String, Map<String, List<Line>>> conclusionsOf,
) {
  String? nameOf(Block b, Map<String, List<Line>> prayers) {
    final n = b.conclusion;
    if (n == null || n == 0) return null;
    final tail = b.lines.sublist(b.lines.length - n);
    for (final MapEntry(:key, :value) in prayers.entries) {
      if (value.length == n &&
          [
            for (var i = 0; i < n; i++) value[i].text == tail[i].text,
          ].every((x) => x)) {
        return key;
      }
    }
    return null;
  }

  var changed = 0;
  for (final MapEntry(key: code, value: byId) in out.entries) {
    if (code == 'la') continue;
    final prayers = conclusionsOf[code]!;
    for (final MapEntry(key: id, value: f) in byId.entries) {
      for (final MapEntry(key: name, value: block) in f.sections.entries) {
        final la = out['la']?[id]?.sections[name];
        if (la == null) continue;
        final want = nameOf(la, conclusionsOf['la']!);
        final have = nameOf(block, prayers);
        if (want == null || have == null || want == have) continue;
        final lines = prayers[want];
        if (lines == null) continue;
        block.lines
          ..removeRange(
            block.lines.length - block.conclusion!,
            block.lines.length,
          )
          ..addAll(lines);
        block.conclusion = lines.length;
        changed++;
      }
    }
  }
  return changed;
}

void _keepParentheses(Map<String, Map<String, ProperFile>> out) {
  bool hasRubric(Block? b) =>
      b != null && b.lines.any((l) => l.kind.isSpoken && l.text.contains('⟦'));
  final marked = RegExp('⟦([^⟧]*)⟧');
  // A parenthesis that says what the priest does (a genuflection, "il baise
  // l'autel", "He signs", "besa el altar", "er ritzt"), a psalm verse's
  // number "(150:1)", or the Latin rubric left untranslated ("Tunc, detecto
  // Calice, dicit"): a rubric, where the Latin has its own there.
  final rubric = RegExp(
    r'genu|genou|ajoelh|joelho|kneel|knie|arrodill|rodilla|fléchi|inclin'
    r"|^(il|he|the priest|the celebrant|el celebrante|el sacerdote|o celebrante|o sacerdote|er|der priester|der zelebrant)\b"
    r'|^\d+:\d+$'
    r'|\b(baise|bénit|signe|joint|prend|élève|frappe|étend|poursuit'
    r'|kisses|signs|joins|takes|raises|extending|bows|strikes|proceeds'
    r'|besa|junta|hace la señal|toma|eleva|beija|faz o sinal|persigna'
    r'|küsst|faltet|segnet|nimmt|erhebt|ritzt'
    r'|dicit|prosequitur|accipit|signat|jungit|osculatur|secrete)\b',
    caseSensitive: false,
  );
  for (final MapEntry(key: code, value: byId) in out.entries) {
    if (code == 'la') continue;
    for (final MapEntry(key: id, value: f) in byId.entries) {
      for (final MapEntry(key: name, value: block) in f.sections.entries) {
        final la = out['la']?[id]?.sections[name];
        final latinRubric = hasRubric(la);
        for (var i = 0; i < block.lines.length; i++) {
          final l = block.lines[i];
          if (!l.kind.isSpoken || !l.text.contains('⟦')) continue;
          // The line laid out as the Latin's, with as many inline rubrics
          // (the Easter Vigil's "⟦incidit hastam erectam⟧"): the Latin's,
          // translated, which the reader shows from the guide.
          final paired = la != null && la.lines.length == block.lines.length
              ? la.lines[i].text
              : null;
          if (paired != null &&
              marked.allMatches(paired).length ==
                  marked.allMatches(l.text).length) {
            continue;
          }
          block.lines[i] = Line(
            l.kind,
            l.text.replaceAllMapped(
              marked,
              (m) =>
                  latinRubric && rubric.hasMatch(m[1]!) ? m[0]! : '(${m[1]})',
            ),
          );
        }
      }
    }
  }
}

/// The new wording of excluded lines kept in the ceremonies, by language, from
/// `DIR/LANG-replace.json`: the old line's hash → its replacement.
Map<String, Map<String, String>> readReplaced(String dir) {
  final d = Directory(dir);
  if (!d.existsSync()) return const {};
  return {
    for (final f in d.listSync().whereType<File>())
      if (f.path.endsWith('-replace.json'))
        p.basename(f.path).split('-').first: {
          for (final MapEntry(:key, :value)
              in (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)
                  .entries)
            if (key != '_') key: value as String,
        },
  };
}

/// The excluded sections of each language, from `DIR/LANG.txt`: a line
/// "file [section]" each; `#` starts a comment.
Map<String, Set<String>> readExcluded(String dir) {
  final d = Directory(dir);
  if (!d.existsSync()) return const {};
  return {
    for (final f in d.listSync().whereType<File>())
      if (f.path.endsWith('.txt'))
        p.basenameWithoutExtension(f.path): {
          for (final l in f.readAsLinesSync())
            if (l.trim().isNotEmpty && !l.startsWith('#')) l.trim(),
        },
  };
}

/// DO's sections a language must not use ([excluded]): left out as soon as
/// they are read, so nothing takes their words (a Mass that uses the same
/// prayer is excluded too) and what fills a missing section fills them.
/// An entry is a section ("file [section]") or a line, by the hash of its
/// words ("hash:…", [lineHash]): a section holding such a line is left out
/// too, so the line cannot be composed into another section either.
/// The Spanish taken from Lefebvre's missals (data/SOURCES.md).
void _dropExcluded(
  Map<String, Map<String, ProperFile>> out,
  Map<String, Set<String>> excluded,
  Map<String, Map<String, String>> replaced,
  List<String> warnings,
) {
  for (final MapEntry(key: code, value: keys) in excluded.entries) {
    final byId = out[code];
    if (byId == null) continue;
    final hashes = {
      for (final k in keys)
        if (k.startsWith('hash:')) k.substring(5),
    };
    // First the lines given new wording ([replaced]): their sections stay.
    final newWording = replaced[code] ?? const {};
    var reworded = 0;
    if (newWording.isNotEmpty) {
      for (final f in byId.values) {
        for (final block in f.sections.values) {
          for (var i = 0; i < block.lines.length; i++) {
            final l = block.lines[i];
            final to = newWording[lineHash(l.text)];
            if (to != null) {
              block.lines[i] = Line(l.kind, to);
              reworded++;
            }
          }
        }
      }
    }
    var dropped = 0;
    for (final MapEntry(key: id, value: f) in byId.entries) {
      f.sections.removeWhere((name, block) {
        final hit =
            keys.contains('$id [$name]') ||
            (hashes.isNotEmpty &&
                block.lines.any((l) => hashes.contains(lineHash(l.text))));
        if (hit) dropped++;
        return hit;
      });
    }
    warnings.add(
      '$code: $reworded lines given new wording, $dropped excluded sections left out',
    );
  }
}

/// Some translation files are copies of the English (or Latin) file: such a
/// section is not a translation, and is left out so the app says what
/// language it shows.
void _dropCopies(
  Map<String, Map<String, ProperFile>> out,
  List<String> warnings,
) {
  String? text(Block? b) => b?.lines.map((l) => l.text).join('\n');
  for (final MapEntry(key: code, value: byId) in out.entries) {
    if (code == 'la') continue;
    for (final MapEntry(key: id, value: f) in byId.entries) {
      f.sections.removeWhere((name, block) {
        final own = text(block)!;
        // A section left in Latin (DO's English Chrism Mass, its French
        // weekdays after Trinity Sunday): its words, not its accents.
        final latin = looksLatin(block, out['la']?[id]?.sections[name]);
        if (code == 'en') {
          if (latin) {
            warnings.add('en $id [$name]: in Latin, left out');
          }
          return latin;
        }
        final why = _otherPassage(own, text(out['la']?[id]?.sections[name]))
            ? 'another passage than the Latin'
            : own == text(out['en']?[id]?.sections[name])
            ? 'a copy of the English'
            : own == text(out['la']?[id]?.sections[name])
            ? 'a copy of the Latin'
            : latin
            ? 'in Latin'
            : looksEnglish(own)
            ? 'in English'
            : null;
        if (why != null) warnings.add('$code $id [$name]: $why, left out');
        return why != null;
      });
    }
  }
}

/// What a hand missal fills in [lang]: its texts matched by their Latin,
/// then those assembled by hand from its two OCRs (`missal_texts.dart`).
FillResult _fillFromMissals(
  String lang,
  String name,
  List<MissalEntry> entries,
  Map<String, Map<String, ProperFile>> out,
  Map<String, Map<String, List<Line>>> conclusionsOf, {
  Bible? bible,
  Set<String>? witnessWords,
  List<String>? witnessPages,
  required List<String> warnings,
}) {
  // Words known to be right, with how often they occur: the translation's
  // own texts, a Bible, the missals' clean texts.
  final own = [
    for (final f in out[lang]!.values)
      for (final b in f.sections.values)
        if (b.source == null) ...b.lines.map((l) => l.text),
  ];
  final trusted = wordFrequencies([
    ...own,
    ...?bible?.allVerses,
    for (final e in entries)
      if (!e.ocr) e.translation,
  ]);
  // And what an independent OCR of the book also read (not its short
  // words: both OCRs misread "all" as "ali").
  final known = {
    ...trusted.keys,
    ...?witnessWords?.where((w) => w.length >= 4),
  };
  final fill = fillFromMissal(
    lang,
    name,
    entries,
    out['la']!,
    out[lang]!,
    conclusionsOf['la']!,
    conclusionsOf[lang]!,
    vocabulary: known,
    frequencies: trusted,
    lowerCase: lowerCaseWords(own),
    witness: witnessPages == null
        ? null
        // Its Latin column is left out: only words of this language.
        : ReferenceBook(
            'second OCR',
            witnessPages,
            keep: known.contains,
            spread: 1.6,
          ),
  );

  // By the source each assembled text is shown with (the missal's, or a
  // verse of it from the Bible it follows).
  final bySource = <String, Map<String, List<String>>>{};
  for (final MapEntry(:key, :value) in (missalTexts[lang] ?? {}).entries) {
    (bySource[missalTextSources[lang]?[key] ?? name] ??= {})[key] = value;
  }
  final unused = <String>[];
  for (final MapEntry(key: source, value: group) in bySource.entries) {
    fillAssembled(
      source,
      group,
      out['la']!,
      out[lang]!,
      conclusionsOf['la']!,
      conclusionsOf[lang]!,
      missalTextRubrics[lang] ?? const {},
      fill,
      unused,
    );
  }
  for (final u in unused) {
    warnings.add('$lang: assembled text $u does not fit its Latin');
  }
  return fill;
}

/// The lines of DO's text of [from] for the section [target] (the same
/// reading elsewhere): as many as [target]'s Latin has (the other may end
/// with a rubric), or null.
List<String>? _linesOf(
  Map<String, ProperFile> latin,
  Map<String, ProperFile> translated,
  String target,
  String from,
) {
  Block? at(Map<String, ProperFile> m, String key) {
    final k = RegExp(r'^(\S+) \[(.+)\]$').firstMatch(key);
    return k == null ? null : m[k[1]]?.sections[k[2]];
  }

  bool used(Line l) => l.kind == Kind.rubric || l.kind.isSpoken;
  final la = at(latin, target), src = at(translated, from);
  if (la == null || src == null) return null;
  final want = la.lines
      .take(la.lines.length - (la.conclusion ?? 0))
      .where(used)
      .length;
  final have = [
    for (final l in src.lines.take(src.lines.length - (src.conclusion ?? 0)))
      if (used(l)) l.text,
  ];
  return have.length < want ? null : have.sublist(0, want);
}

/// Aligns each translated block sentence by sentence with its Latin; the
/// report of every alignment that is not one to one.
String _alignAll(Map<String, Map<String, ProperFile>> out) {
  final report = StringBuffer();
  final latin = out['la']!;
  for (final MapEntry(key: code, value: byId) in out.entries) {
    if (code == 'la') continue;
    final pairs = <(Block, Block)>[];
    final labels = <String>[];
    for (final MapEntry(key: id, value: f) in byId.entries) {
      for (final MapEntry(key: name, value: block) in f.sections.entries) {
        final la = latin[id]?.sections[name];
        if (la == null) continue;
        pairs.add((la, block));
        labels.add('$id [$name]');
      }
    }
    final ratio = lengthRatio(pairs);
    report.writeln('==== $code (length ratio ${ratio.toStringAsFixed(2)})');
    alignBlocks(pairs, ratio, report: report, label: (k) => labels[k]);
  }
  return report.toString();
}

String? _oneLine(String? s) {
  final t = s?.trim();
  return t == null || t.isEmpty ? null : t.split('\n').first.trim();
}

/// Parses a section's text into one block: `$` conclusions are expanded
/// from the language's Prayers.txt; `&Gloria` (Gloria Patri, which the
/// date may omit) stays an include for the app.
Block parseProper(
  String text,
  String folder,
  Map<String, List<Line>> prayers,
  void Function(String macro) unknown,
) {
  final speakers = speakerMaps[folder]!;
  final block = Block(null);
  int? conclusion;
  for (var raw in joinContinuations(text)) {
    if (raw.isEmpty) continue;
    if (raw.startsWith(r'$')) {
      var name = raw.substring(1).trim().replaceFirst(RegExp(r'\.$'), '');
      name = _macroAliases[name] ?? name;
      final lines = prayers[name];
      if (lines == null) {
        unknown(name);
      } else {
        block.lines.addAll(lines);
        // A closing "Per Dominum..." or "Qui vivis...": commemorations drop it.
        conclusion = name.startsWith(RegExp('Per |Qui ')) ? lines.length : null;
      }
      continue;
    }
    conclusion = null;
    // `#Title` heads a part of a long liturgy (Benedictio Palmorum...).
    if (raw.startsWith('#')) {
      block.lines.add(Line(Kind.heading, normalizeText(raw.substring(1))));
      continue;
    }
    // `((text))` is a literal parenthesis in DO, kept from the rubric marking.
    raw = raw
        .replaceAllMapped(
          _paschalAlleluia,
          (m) => '$paschalOpen${m[1]!.trim()}$paschalClose',
        )
        .replaceAll('((', '\u0001')
        .replaceAll('))', '\u0002');
    final line = parseLine(raw, speakers);
    if (line == null) continue;
    block.lines.add(
      Line(
        line.kind,
        line.text.replaceAll('\u0001', '(').replaceAll('\u0002', ')'),
      ),
    );
  }
  return block..conclusion = conclusion;
}

/// Conclusions a DO translation has wrong, by DO folder. English `[Qui tecum]`
/// ("Qui tecum vivit et regnat…", said of the Son, to the Father) is a copy
/// of `[Qui vivis]` ("Who livest and reignest with God the Father").
const _conclusionFixes = {
  'English': {
    'Qui tecum':
        'Who liveth and reigneth with Thee in the unity of the Holy Ghost, God, world without end.',
  },
};

/// The `$` conclusions (`Per Dominum`, `Qui vivis`...) from a language's
/// Prayers.txt. There `r.` only marks a red initial, and a conclusion may
/// run over several lines (Portuguese); each becomes one line of text.
Map<String, List<Line>> conclusions(String prayersTxt, String folder) {
  final named = parseNamed(
    prayersTxt.replaceAll(RegExp(r'^r\.\s+', multiLine: true), ''),
    folder,
  );
  // Source fixes: a conclusion DO's translation has wrong.
  for (final MapEntry(:key, :value)
      in (_conclusionFixes[folder] ?? {}).entries) {
    final lines = named[key];
    if (lines == null) continue;
    final i = lines.indexWhere((l) => l.kind == Kind.text);
    lines.replaceRange(i, i + 1, [Line(Kind.text, value)]);
    lines.removeRange(
      i + 1,
      i + 1 + lines.skip(i + 1).takeWhile((l) => l.kind == Kind.text).length,
    );
    // English [Qui tecum] answers "Amen" without its stop.
    for (var j = 0; j < lines.length; j++) {
      if (lines[j].text == 'Amen') lines[j] = Line(lines[j].kind, 'Amen.');
    }
  }
  return {
    for (final MapEntry(:key, :value) in named.entries)
      key: [
        for (final (i, l) in value.indexed)
          if (l.kind != Kind.text || i == 0 || value[i - 1].kind != Kind.text)
            l.kind == Kind.text
                ? Line(
                    Kind.text,
                    [
                      for (final x
                          in value
                              .skip(i)
                              .takeWhile((x) => x.kind == Kind.text))
                        x.text,
                    ].join(' '),
                  )
                : l,
      ],
  };
}

/// Words common in English and absent from Portuguese and Spanish.
const _englishWords = {
  'the',
  'and',
  'of',
  'to',
  'thy',
  'thou',
  'thee',
  'which',
  'with',
  'that',
  'is',
  'be',
  'unto',
  'his',
  'who',
  'we',
  'our',
  'us',
  'he',
  'they',
  'him',
};

/// Whether a text (of a Portuguese or Spanish file) is in English.
/// Readings DO's translations take from the wrong place: the Latin's
/// opening, and the translation's opening of the other passage. The second
/// lesson of Doctors is Sirach 39:6-14 ("Justus cor suum"); DO's English
/// and French give 39:1-5, the first lesson's.
const _otherPassages = [
  ('Justus cor suum tradet', '1 The wise men will seek out'),
  ('Justus cor suum tradet', '1 Le sage cherchera à connaître'),
];

bool _otherPassage(String own, String? latin) =>
    latin != null &&
    _otherPassages.any((p) => latin.contains(p.$1) && own.contains(p.$2));

/// Words only Latin has, among the languages of this missal.
const _latinWords = {
  'ad',
  'cum',
  'ut',
  'sed',
  'nobis',
  'vobis',
  'tibi',
  'tuam',
  'tuæ',
  'tuis',
  'ejus',
  'eius',
  'enim',
  'autem',
  'sunt',
  'quia',
  'quóniam',
  'quoniam',
  'sicut',
  'omnes',
  'eum',
  'hoc',
  'hæc',
  'ab',
  'ex',
  'atque',
  'vel',

  'dicit',
  'dicens',
  'dómine',
  'dóminus',
  'quǽsumus',
  'quaesumus',
  'omnípotens',
  'nostrum',
  'nostri',
  'nostræ',
  'super',
  'per',
  'eos',
  'illis',
  'illi',
  'ait',
  'quod',
  'quæ',
  'quam',
  'tuum',

  'suum',
  'illo',
  'témpore',
  'tempore',
  'fratres',
};

final _wordOrMark = RegExp(r'[\p{L}\p{M}]+', unicode: true);

/// A word as the Latin compares: no accents, ae for æ, i for j.
String _plainLatin(String w) => w
    .toLowerCase()
    .replaceAll(RegExp('[áàâ]'), 'a')
    .replaceAll(RegExp('[éèê]'), 'e')
    .replaceAll(RegExp('[íìî]'), 'i')
    .replaceAll(RegExp('[óòô]'), 'o')
    .replaceAll(RegExp('[úùû]'), 'u')
    .replaceAll(RegExp('[æǽ]'), 'ae')
    .replaceAll('œ', 'oe')
    .replaceAll('́', '')
    .replaceAll('j', 'i');

/// Whether a translation's [block] is in Latin: most of its spoken words
/// use Latin's own words, or repeat the words of its [latin] block. A Latin
/// verse among translated ones does not make the block Latin (a Tract DO
/// left in Latin after its translated Gradual is kept).
bool looksLatin(Block block, Block? latin) {
  final latinWords = {
    for (final l in latin?.lines ?? const <Line>[])
      for (final m in _wordOrMark.allMatches(l.text))
        if (m[0]!.length >= 3) _plainLatin(m[0]!),
  };
  var lines = 0, inLatin = 0;
  // Not the conclusion, which is the translation's ("Through our Lord").
  final body = block.lines.take(block.lines.length - (block.conclusion ?? 0));
  for (final l in body) {
    if (l.kind == Kind.rubric || l.kind == Kind.heading) continue;
    final words = [
      for (final m in _wordOrMark.allMatches(l.text)) m[0]!.toLowerCase(),
    ];
    if (words.length < 4) continue;
    lines += words.length;
    final own = words.where(_latinWords.contains).length / words.length;
    final long = [
      for (final w in words)
        if (w.length >= 3) _plainLatin(w),
    ];
    final shared = long.isEmpty
        ? 0
        : long.where(latinWords.contains).length / long.length;
    if (own >= 0.08 || shared >= 0.9 || (shared >= 0.6 && own >= 0.04)) {
      inLatin += words.length;
    }
  }
  return inLatin > 0 && inLatin >= 0.8 * lines;
}

bool looksEnglish(String text) {
  final words = RegExp(
    r"[A-Za-z']+",
  ).allMatches(text).map((m) => m[0]!.toLowerCase()).toList();
  if (words.length < 8) return false;
  return words.where(_englishWords.contains).length / words.length > 0.12;
}

/// Fills the sections [translated] lacks with its own translation of the
/// same Latin in another file: the same lines, of the same kinds, so the
/// translation's block fits as it is. Only DO's own texts are copied (not
/// what another source filled). Returns "file [section] ← file [section]".
List<String> fillFromSameLatin(
  Map<String, ProperFile> latin,
  Map<String, ProperFile> translated,
) {
  String signature(Block b) =>
      [for (final l in b.lines) '${l.kind.name}:${l.text}'].join('\n');
  final own = <String, (String, Block)>{};
  for (final MapEntry(key: id, value: f) in latin.entries) {
    for (final MapEntry(key: name, value: b) in f.sections.entries) {
      final t = translated[id]?.sections[name];
      if (t == null || t.source != null || t.when != b.when) continue;
      own.putIfAbsent(signature(b), () => ('$id [$name]', t));
    }
  }
  final filled = <String>[];
  for (final MapEntry(key: id, value: f) in latin.entries) {
    for (final MapEntry(key: name, value: b) in f.sections.entries) {
      if (translated[id]?.sections[name] != null) continue;
      final from = own[signature(b)];
      if (from == null) continue;
      final (where, t) = from;
      (translated[id] ??= ProperFile(id)).sections[name] = Block(t.when)
        ..lines.addAll(t.lines)
        ..align = t.align
        ..conclusion = t.conclusion;
      filled.add('$id [$name] ← $where');
    }
  }
  return filled;
}

/// Fills the sections [translated] lacks line by line: each Latin line
/// (a prayer, a verse, a reference) as the translation renders the same
/// Latin line in another Mass, compared without accents, stops or capitals
/// (references with their numbers). A section is filled only if every line
/// is found; its conclusions are the translation's own. A reading takes all
/// its lines from one other section with the same text, so that its title
/// names the right book (DO's Latin titles both Wisdom and Ecclesiasticus
/// "Lectio libri Sapientiae"). Only DO's texts are drawn on, and only where
/// a section's lines pair one to one with its Latin.
FillResult fillFromSameLines(
  Map<String, ProperFile> latin,
  Map<String, ProperFile> translated,
  Map<String, List<Line>> conclusionsLatin,
  Map<String, List<Line>> conclusions,
) {
  String key(Line l) => l.kind == Kind.rubric
      ? 'r:${l.text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}'
      : 's:${missalLetters(l.text)}';
  bool used(Line l) => l.kind == Kind.rubric || l.kind.isSpoken;
  // Each Latin line's renderings, with how often and in which sections.
  final seen = <String, Map<String, int>>{};
  // For readings: a text line → the sections whose Latin has it, with
  // their lines (Latin, translation) as they pair.
  final readings = <String, List<(Block, Block)>>{};
  for (final MapEntry(key: id, value: f) in latin.entries) {
    for (final MapEntry(key: name, value: la) in f.sections.entries) {
      final t = translated[id]?.sections[name];
      if (t == null || t.source != null) continue;
      if (t.lines.length != la.lines.length) continue;
      var pairs = true;
      for (var i = 0; i < la.lines.length; i++) {
        final (a, b) = (la.lines[i], t.lines[i]);
        if (a.kind != b.kind) pairs = false;
        if (a.kind != b.kind || b.text.trim().isEmpty || !used(a)) continue;
        final k = key(a);
        if (k.length < 4) continue;
        (seen[k] ??= {}).update(b.text, (n) => n + 1, ifAbsent: () => 1);
      }
      if (pairs && readingSection.hasMatch(name)) {
        for (final l in la.lines.where((l) => l.kind.isSpoken)) {
          if (l.text.length > 80) (readings[key(l)] ??= []).add((la, t));
        }
      }
    }
  }
  String? render(Line l) {
    final options = seen[key(l)];
    if (options == null) return null;
    return (options.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .first
        .key;
  }

  /// A reading's lines from one section with the same Latin lines.
  List<String>? reading(Block la) {
    final main = la.lines.where((l) => l.kind.isSpoken && l.text.length > 80);
    if (main.isEmpty) return null;
    for (final (src, tr)
        in readings[key(main.first)] ?? const <(Block, Block)>[]) {
      final want = [
        for (final l in la.lines)
          if (used(l)) key(l),
      ];
      final have = [
        for (final l in src.lines)
          if (used(l)) key(l),
      ];
      if (want.length > have.length) continue;
      if (![
        for (var i = 0; i < want.length; i++) want[i] == have[i],
      ].every((x) => x)) {
        continue;
      }
      return [
        for (final l in tr.lines)
          if (used(l)) l.text,
      ].sublist(0, want.length);
    }
    return null;
  }

  final texts = <String, List<String>>{};
  for (final MapEntry(key: id, value: f) in latin.entries) {
    for (final MapEntry(key: name, value: la) in f.sections.entries) {
      if (translated[id]?.sections[name] != null) continue;
      if (!_massSection(name)) continue;
      if (readingSection.hasMatch(name)) {
        final r = reading(la);
        if (r != null) texts['$id [$name]'] = r;
        continue;
      }
      final n = la.conclusion ?? 0;
      final bodies = <String>[];
      var ok = true;
      for (final l in la.lines.take(la.lines.length - n)) {
        if (!used(l)) continue;
        // A conclusion between two prayers is laid out from DO's own.
        if (_isConclusionLine(l, conclusionsLatin)) continue;
        final r = render(l);
        if (r == null) {
          ok = false;
          break;
        }
        bodies.add(r);
      }
      if (ok && bodies.isNotEmpty) texts['$id [$name]'] = bodies;
    }
  }
  final result = FillResult();
  fillAssembled(
    null,
    texts,
    latin,
    translated,
    conclusionsLatin,
    conclusions,
    const {},
    result,
    [],
    ownRubrics: true,
  );
  return result;
}

bool _massSection(String name) => isMassSection(name);

bool _isConclusionLine(Line l, Map<String, List<Line>> conclusionsLatin) =>
    conclusionsLatin.values.any(
      (c) => c.any((x) => x.text == l.text && x.kind == l.kind),
    );

/// The lines [lang]'s translation leaves in Latin (a reading's title, a
/// rubric), in that language ([DoLanguage.fromLatin]).
void _applyFromLatin(Block block, DoLanguage lang) {
  final fromLatin = lang.fromLatin;
  if (fromLatin == null) return;
  for (final (k, l) in block.lines.indexed) {
    if (l.kind == Kind.include || l.kind == Kind.proper) continue;
    final t = fromLatin(l.text);
    if (t != null) block.lines[k] = Line(l.kind, t);
  }
}
