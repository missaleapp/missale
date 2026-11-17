// The texts this missal translated itself (not Divinum Officium's, not a
// Bible's or a hand missal's), each beside its Latin, as JSON for the review
// page: one file per language, `LANG.json`, each text once with every place
// that shows it. Chants `tools/bin/check_bible.dart` vouched for in each
// language (agrees with that language's Bible on the Vulgate's words, or
// read), German texts the old missals confirm (`check_old_missals.dart`) and
// Spanish texts the Spanish hand missals confirm (`check_spanish_missals.dart`)
// are left out.
//
//     dart run tool/review_data.dart OUT_DIR
import 'dart:convert';
import 'dart:io';

import 'package:missale/core/calendar.dart';
import 'package:missale/core/line_store.dart';
import 'package:missale/core/mass.dart';
import 'package:missale/core/ordo.dart';

const languages = {
  'de': 'Deutsch',
  'es': 'Español',
  'pt': 'Português',
  'fr': 'Français',
  'en': 'English',
};

/// The `source` this missal's own translations carry, by language.
const _own = {
  'Translation for this missal',
  'Tradução deste missal',
  'Traducción de este misal',
  'Traduction de ce missel',
  'Übersetzung dieses Messbuchs',
};

void main(List<String> args) {
  final out = Directory(args.single)..createSync(recursive: true);
  LineStore read(String f) =>
      LineStore(File('assets/data/$f').readAsBytesSync());
  final latin = PropersBook('la', read('propers.la.jsonl'));
  final files =
      read('propers.la.jsonl').header['files'] as Map<String, dynamic>;
  final calendar = File('assets/data/calendar.jsonl').readAsStringSync();
  final index = <Map<String, Object>>[];
  Map<String, dynamic> check(String name) {
    final f = File('../docs/checks/$name.json');
    return f.existsSync()
        ? jsonDecode(f.readAsStringSync()) as Map<String, dynamic>
        : const <String, dynamic>{};
  }

  // Each language's chants against its Bible (check_bible.dart).
  final bibles = {
    'de': check('german-bible'),
    'es': check('spanish-bible'),
    'pt': check('portuguese-bible'),
    'fr': check('french-bible'),
    'en': check('english-bible'),
  };
  final old = check('german-old-missals');
  final schott = check('german-schott1962');
  final spanish = check('spanish-missals');
  bool vouched(String lang, String ref) =>
      const {
        'agrees',
        'read',
      }.contains((bibles[lang]![ref] as Map?)?['status']) ||
      lang == 'de' && (old[ref] as Map?)?['status'] == 'confirmed' ||
      lang == 'de' && (schott[ref] as Map?)?['status'] == 'confirmed' ||
      lang == 'es' && (spanish[ref] as Map?)?['status'] == 'confirmed';
  for (final MapEntry(key: lang, value: name) in languages.entries) {
    final tr = PropersBook(lang, read('propers.$lang.jsonl'));
    final byText = <String, Map<String, Object>>{};
    for (final f in files.keys) {
      for (final s in ((files[f] as Map)['sections'] as Map).keys) {
        final ref = ProperRef(f, s as String);
        final tb = tr.block(ref), lb = latin.block(ref);
        if (tb == null || lb == null || !_own.contains(tb.source)) {
          continue;
        }
        final la = _lines(lb), t = _lines(tb);
        // A ceremony of Holy Week (the whole Easter Vigil is one block) is
        // reviewed part by part, from heading to heading: the German is laid
        // out as the Latin, so the parts pair.
        final parts = _ceremony.hasMatch(s) ? _parts(la, t) : null;
        for (final (n, (pla, pt)) in (parts ?? [(la, t)]).indexed) {
          final heading = parts == null ? '' : ' — ${pla.first[1]}';
          final key = jsonEncode([pla, pt]);
          final entry = byText[key] ??= {
            'id': parts == null ? _id(ref) : '${_id(ref)}~${n + 1}',
            'uses': 0,
            'refs': <String>[],
            'la': pla,
            'tr': pt,
            'used': false,
          };
          (entry['refs'] as List<String>).add('$f [$s]$heading');
          entry['uses'] = (entry['uses'] as int) + _weight(calendar, f, s);
          if (calendar.contains('"$f|')) entry['used'] = true;
        }
      }
    }
    byText.removeWhere(
      (_, e) => (e['refs'] as List<String>).every((r) => vouched(lang, r)),
    );
    // Line by line: a line whose translation is one this missal already
    // trusts for the same Latin (the Ordinary's, DO's, a Bible's or a hand
    // missal's elsewhere, the lines the importer took whole from the Bible or
    // the Ordinary, a line the Schott of 1962 confirms) is not shown; a text
    // left without a line to read is not reviewed. A ceremony keeps its
    // rubrics (this missal's own), a Proper's are its references.
    final known = _trusted(lang, read, latin, files);
    // A chant's lines that sing the Vulgate's words and agree with this
    // language's Bible (check_bible.dart), though another line of it may
    // sing the Roman Psalter's.
    for (final v in bibles[lang]!.values) {
      known.texts.addAll(
        (((v as Map)['agreedLines'] as List?) ?? const [])
            .cast<String>()
            .map(_norm),
      );
    }
    if (lang == 'de') {
      known.texts.addAll([
        ...((check('german-holy-week')['trusted'] as List?) ?? const [])
            .cast<String>()
            .map(_norm),
        for (final v in schott.values)
          ...(((v as Map)['confirmedTexts'] as List?) ?? const [])
              .cast<String>()
              .map(_norm),
      ]);
    }
    byText.removeWhere((_, e) {
      // Inline rubrics in neither column: the reader shows the Latin's,
      // translated by the guide (checked by guide_test), not the
      // translation's; what is reviewed here is the spoken text.
      final la = (e['la'] as List<List<String>>)
              .map((r) => [r[0], _withoutInline(r[1])])
              .toList(),
          tr = (e['tr'] as List<List<String>>)
              .map((r) => [r[0], _withoutInline(r[1])])
              .toList();
      e['la'] = la;
      e['tr'] = tr;
      if (la.length != tr.length) return false;
      final ceremony = (e['refs'] as List<String>).first.contains(' — ');
      final keepLa = <List<String>>[], keepTr = <List<String>>[];
      var hidden = 0, left = 0;
      for (var i = 0; i < la.length; i++) {
        final kind = tr[i][0];
        // The same words in both ("Allelúja" and "Alleluja", "Amen").
        final trusted =
            kind == 't' &&
            (_latinKey(tr[i][1]) == _latinKey(la[i][1]) ||
                known.texts.contains(_norm(tr[i][1])) ||
                (known.pairs[_latinKey(la[i][1])]?.contains(_norm(tr[i][1])) ??
                    false));
        // A rubric that is a label of a few words ("Chorus:", "Omnes:",
        // "Antiphona 3", "Lectio prima", "Pro S. Petro": all read once, in
        // every language) or a citation ("Ps 21:19", "Joann 13:34.").
        final label =
            kind == 'r' &&
            (la[i][1].trim().split(RegExp(r'\s+')).length <= 3 ||
                _citation.hasMatch(la[i][1].trim()));
        if (trusted || label) {
          hidden++;
          continue;
        }
        if (kind == 't' || kind == 'r' && ceremony) left++;
        keepLa.add(la[i]);
        keepTr.add(tr[i]);
      }
      if (left == 0) return true;
      e['la'] = keepLa;
      e['tr'] = keepTr;
      if (hidden > 0) e['hidden'] = hidden;
      return false;
    });
    final entries = byText.values.toList()
      ..sort((a, b) {
        // The most used first: an hour of reviewing covers the most.
        final byUse = (b['uses'] as int).compareTo(a['uses'] as int);
        return byUse != 0
            ? byUse
            : (a['id'] as String).compareTo(b['id'] as String);
      });
    if (entries.isEmpty) continue;
    File('${out.path}/$lang.json').writeAsStringSync(
      jsonEncode({'lang': lang, 'name': name, 'entries': entries}),
    );
    index.add({'lang': lang, 'name': name, 'count': entries.length});
    stdout.writeln('$lang: ${entries.length} texts');
  }
  File('${out.path}/index.json').writeAsStringSync(jsonEncode(index));
}

/// How much [file] [section] is used: the Holy Week ceremonies first, then
/// the Sundays, then by how many days of the calendar's years show it.
int _weight(String calendar, String file, String section) {
  if (RegExp('Prelude|Maundi|Post Missam|Munda').hasMatch(section) &&
      file.contains('Quad6-')) {
    return 1000000;
  }
  var n = 0, at = 0;
  final needle = '"$file|$section"';
  while ((at = calendar.indexOf(needle, at)) >= 0) {
    n++;
    at += needle.length;
  }
  return n == 0 ? 0 : (RegExp(r'^Tempora/.*-0').hasMatch(file) ? 10000 : 0) + n;
}

/// The translations [lang] already trusts: by the Latin line's [_latinKey],
/// the translations of it (normalized, [_norm]) in the Ordinary and in every
/// block of the Propers that is not this missal's own (DO's, a Bible's, a
/// hand missal's), paired spoken line by spoken line; and lines trusted
/// whatever their Latin ([texts], filled by the caller).
({Map<String, Set<String>> pairs, Set<String> texts}) _trusted(
  String lang,
  LineStore Function(String) read,
  PropersBook latin,
  Map<String, dynamic> files,
) {
  final pairs = <String, Set<String>>{};
  void pair(List<String> la, List<String> tr) {
    if (la.length != tr.length) return;
    for (var i = 0; i < la.length; i++) {
      final key = _latinKey(la[i]);
      if (key.isEmpty) continue;
      (pairs[key] ??= {}).add(_norm(tr[i]));
    }
  }

  const unspoken = {'rubric', 'heading', 'separator', 'include', 'proper'};
  List<String> spokenOf(List lines) => [
    for (final l in lines)
      if (!unspoken.contains(l['k'])) l['t'] as String,
  ];
  Map<String, dynamic> ordo(String l) =>
      jsonDecode(File('assets/data/ordo.$l.json').readAsStringSync())
          as Map<String, dynamic>;
  final ls = ordo('la')['sections'] as List,
      ts = ordo(lang)['sections'] as List;
  for (var i = 0; i < ls.length && i < ts.length; i++) {
    final lb = ls[i]['blocks'] as List, tb = ts[i]['blocks'] as List;
    for (var j = 0; j < lb.length && j < tb.length; j++) {
      pair(spokenOf(lb[j]['lines'] as List), spokenOf(tb[j]['lines'] as List));
    }
  }
  final tr = PropersBook(lang, read('propers.$lang.jsonl'));
  List<String> spoken(OrdoBlock b) => [
    for (final l in b.lines.take(b.lines.length - (b.conclusion ?? 0)))
      if (l.kind.isSpoken) l.text,
  ];
  for (final f in files.keys) {
    for (final s in ((files[f] as Map)['sections'] as Map).keys) {
      final ref = ProperRef(f, s as String);
      final tb = tr.block(ref), lb = latin.block(ref);
      if (tb == null || lb == null || _own.contains(tb.source)) continue;
      pair(spoken(lb), spoken(tb));
    }
  }
  return (pairs: pairs, texts: <String>{});
}

/// A citation: a book, then chapters and verses ("Ps 118:85; 118:46;",
/// "Joannes 18:1-40; 19:1-42", "Matt, 28. 1-7").
final _citation = RegExp(
  r'^(?:[1-4] )?[A-Z][a-z]+\.?,? \d+(?:[:,. ]+ ?\d+)?[0-9:;,.& et-]*$',
);

/// A translation line compared: its words only, in lower case.
String _norm(String t) => _withoutInline(t)
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}]+', unicode: true), ' ')
    .trim();

/// A line without its `⟦inline rubrics⟧`: a translation's are never shown
/// (the reader shows the Latin's, translated by the guide).
String _withoutInline(String t) => t
    .replaceAll(RegExp('⟦[^⟧]*⟧'), '')
    .replaceAll(RegExp(r' {2,}'), ' ')
    .replaceAllMapped(RegExp(r' ([,.:;])'), (m) => m[1]!)
    .trim();

/// A Latin line as a key: its words, without inline rubrics, alternatives in
/// parentheses and Paschaltide's alleluias, accents and spelling evened out
/// (as `latinKey` in tools/lib/holy_week.dart).
String _latinKey(String t) => t
    .replaceAll(RegExp(r'⟦[^⟧]*⟧|⦅[^⦆]*⦆|\([^)]*\)'), ' ')
    .toLowerCase()
    .replaceAll(RegExp('[áä]'), 'a')
    .replaceAll(RegExp('[éë]'), 'e')
    .replaceAll(RegExp('[íï]'), 'i')
    .replaceAll(RegExp('[óö]'), 'o')
    .replaceAll(RegExp('[úü]'), 'u')
    .replaceAll('ý', 'y')
    .replaceAll(RegExp('[ǽæœ]'), 'e')
    .replaceAll('ae', 'e')
    .replaceAll('oe', 'e')
    .replaceAll('j', 'i')
    .replaceAll(RegExp(r'[^\p{L}]+', unicode: true), ' ')
    .trim();

/// The block's lines as [kind, text] (rubric, or spoken), without its
/// conclusion.
List<List<String>> _lines(OrdoBlock b) {
  final n = b.lines.length - (b.conclusion ?? 0);
  return [
    for (final l in b.lines.take(n))
      if (l.kind != LineKind.separator && l.text.trim().isNotEmpty)
        [
          switch (l.kind) {
            LineKind.rubric => 'r',
            LineKind.heading => 'h',
            _ => 't',
          },
          l.text,
        ],
  ];
}

final _ceremony = RegExp(r'^(Prelude|Maundi|Post Missam)$');

/// [la] and [tr] cut at their headings, part by part; null when they do not
/// have the same number of headings (then the block stays whole).
List<(List<List<String>>, List<List<String>>)>? _parts(
  List<List<String>> la,
  List<List<String>> tr,
) {
  List<List<List<String>>> cut(List<List<String>> lines) {
    final out = <List<List<String>>>[];
    for (final l in lines) {
      if (l[0] == 'h' || out.isEmpty) out.add([]);
      out.last.add(l);
    }
    return out;
  }

  final a = cut(la), b = cut(tr);
  if (a.length < 2 || a.length != b.length) return null;
  return [for (var i = 0; i < a.length; i++) (a[i], b[i])];
}

/// A database id for [ref]: `Sancti/01-21 [Oratio]` → `Sancti~01-21:Oratio`.
String _id(ProperRef ref) =>
    '${ref.file}:${ref.section}'.replaceAll('/', '~').replaceAll(' ', '+');
