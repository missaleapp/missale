/// Checks this missal's own chants, in one language, against a Bible of
/// that language.
///
/// A chant cites its verses. Each line of the chant is looked for by its
/// Latin among the Vulgate's verses of the chapters it cites (Allioli's
/// numbering differs from the Missal's in some Psalms); where the Missal
/// sings the Vulgate's words, the Bible's translation of those verses is an
/// independent translation of the same Latin, and ours is compared with it
/// line by line.
///
///     dart run bin/check_bible.dart ../app/assets/data OUT.md OUT.json \
///       --bible ../.cache/bibles/allioli
///     dart run bin/check_bible.dart ../app/assets/data OUT.md OUT.json \
///       --lang es --bible ../.cache/bibles/spaStraubinger \
///       --vulgate ../.cache/bibles/latClementine [--hebrew-psalms]
///
/// German (the default) takes the Vulgate that comes with Allioli's Bible;
/// another language, `--vulgate`. `--hebrew-psalms`: the Bible numbers the
/// Psalms as the Hebrew (Capuchinhos): the Vulgate's Psalm is taken in its
/// chapter(s) there. Where the verses of the Vulgate's numbers do not have
/// the line, the run of up to four verses of those chapters that best has it
/// is taken; a control (each line against the chapters three Psalms or
/// chapters on, by the same search) shows what chance agrees.
///
/// agrees: every line is the Vulgate's and says what the Bible says (at
/// least 0.6 of our content words).
/// differs: the Vulgate's words, but ours reads otherwise: to read. Those
/// read and found right (other words for the same thing) are listed in
/// `data/checks/LANG_bible_read.txt` (German: `german_bible_read.txt`) and
/// count as read.
/// not the Vulgate: the Missal sings another text (the Roman Psalter, a
/// cento), so this Bible cannot vouch for it.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:missale_tools/bible.dart';
import 'package:missale_tools/line_store.dart';

/// The `source` of this missal's own translations, by language.
const _ownNotes = {
  'de': 'Übersetzung dieses Messbuchs',
  'es': 'Traducción de este misal',
  'pt': 'Tradução deste missal',
  'fr': 'Traduction de ce missel',
  'en': 'Translation for this missal',
};

/// Latin's words, as compared, without the small ones every verse has.
Set<String> latinWords(String t) {
  const small = {
    'qui',
    'que',
    'quod',
    'quia',
    'non',
    'sed',
    'cum',
    'per',
    'pro',
    'est',
    'sunt',
    'tua',
    'tuo',
    'tui',
    'tuam',
    'tuum',
    'tuis',
    'mea',
    'meo',
    'mei',
    'meam',
    'meum',
    'meis',
    'eius',
    'eis',
    'eum',
    'ipse',
    'sua',
    'suo',
    'sui',
    'suam',
    'suum',
    'suis',
    'nos',
    'vos',
    'nobis',
    'vobis',
    'alleluia',
  };
  final s = t
      .toLowerCase()
      .replaceAll(RegExp('⦅[^⦆]*⦆'), '')
      .replaceAll(RegExp('[áä]'), 'a')
      .replaceAll(RegExp('[éë]'), 'e')
      .replaceAll(RegExp('[íï]'), 'i')
      .replaceAll(RegExp('[óö]'), 'o')
      .replaceAll(RegExp('[úü]'), 'u')
      .replaceAll('ý', 'y')
      .replaceAll(RegExp('[ǽæœ]'), 'e')
      .replaceAll('ae', 'e')
      .replaceAll('oe', 'e')
      .replaceAll('j', 'i');
  return {
    for (final m in RegExp(r'\p{L}+', unicode: true).allMatches(s))
      if (m[0]!.length >= 3 && !small.contains(m[0])) m[0]!,
  };
}

/// German's content words, by their first letters.
Set<String> germanStems(String t) {
  const small = {
    'alleluja',
    'aber',
    'auch',
    'dass',
    'denn',
    'wird',
    'werden',
    'wirst',
    'haben',
    'habe',
    'hast',
    'sich',
    'sind',
    'will',
    'wenn',
    'nicht',
    'über',
    'unter',
    'durch',
    'alle',
    'allen',
    'aller',
    'alles',
    'mein',
    'meine',
    'meinen',
    'meiner',
    'meinem',
    'meines',
    'dein',
    'deine',
    'deinen',
    'deiner',
    'deinem',
    'deines',
    'sein',
    'seine',
    'seinen',
    'seiner',
    'seinem',
    'seines',
    'ihre',
    'ihren',
    'ihrer',
    'ihrem',
    'ihres',
    'eine',
    'einen',
    'einer',
    'einem',
    'eines',
    'dich',
    'mich',
    'ihnen',
    'euch',
    'unser',
    'unsere',
    'unseren',
    'unserer',
    'unserem',
    'unsers',
    'unsern',
  };
  final s = t.toLowerCase().replaceAll(RegExp('⦅[^⦆]*⦆'), '');
  return {
    for (final m in RegExp(r'\p{L}+', unicode: true).allMatches(s))
      if (m[0]!.length >= 4 && !small.contains(m[0])) _stem(m[0]!),
  };
}

String _stem(String w) {
  var s = w
      .replaceAll('ä', 'a')
      .replaceAll('ö', 'o')
      .replaceAll('ü', 'u')
      .replaceAll('ß', 'ss');
  if (s.startsWith('ge') && s.length > 6) s = s.substring(2);
  return s.length > 4 ? s.substring(0, 4) : s;
}

/// A Romance language's or English's content words, by their first five
/// letters, without accents, and without the words in more than 1% of the
/// Bible's verses ([common]): the language's small words, learned from the
/// Bible rather than listed.
Set<String> Function(String) romanceStems(Bible bible) {
  Set<String> raw(String t) {
    final s = _fold(t.toLowerCase().replaceAll(RegExp('⦅[^⦆]*⦆'), ''));
    return {
      for (final m in RegExp(r'\p{L}{4,}', unicode: true).allMatches(s))
        m[0]!.length > 5 ? m[0]!.substring(0, 5) : m[0]!,
    };
  }

  final df = <String, int>{};
  var n = 0;
  for (final v in bible.allVerses) {
    n++;
    for (final s in raw(v)) {
      df[s] = (df[s] ?? 0) + 1;
    }
  }
  final common = {
    for (final MapEntry(:key, :value) in df.entries)
      if (value > n * 0.01) key,
    'aleluya', 'aleluia', 'allel', 'alelu', // alleluia in every language
  };
  return (t) => raw(t).difference(common);
}

String _fold(String s) {
  const fold = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'é': 'e', 'è': 'e', //
    'ê': 'e', 'ë': 'e', 'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ó': 'o',
    'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ú': 'u', 'ù': 'u', 'û': 'u',
    'ü': 'u', 'ç': 'c', 'ñ': 'n', 'œ': 'oe', 'æ': 'ae',
  };
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    b.write(fold[c] ?? c);
  }
  return b.toString();
}

double _share(Set<String> a, Set<String> b) =>
    a.isEmpty ? 1 : a.intersection(b).length / a.length;

/// The Hebrew Psalm(s) of the Vulgate's Psalm [c] (9 = 9-10, 113 = 114-115,
/// 114-115 = 116, 146-147 = 147).
List<int> hebrewPsalms(int c) => switch (c) {
  <= 8 => [c],
  9 => [9, 10],
  <= 112 => [c + 1],
  113 => [114, 115],
  114 || 115 => [116],
  <= 145 => [c + 1],
  146 || 147 => [147],
  _ => [c],
};

const _spoken = {'text', 'versicle', 'response'};

/// The least share of a line's words the Bible has: Latin, then ours.
class Check {
  Check(this.status, this.refs, this.latin, this.ours, this.lines);
  String status;
  final List<String> refs;
  final double latin, ours;

  /// Each compared line: (ours, Missal's Latin, verses, the Bible's).
  final List<(String, String, String, String)> lines;

  /// Our lines that agree on their own: the Missal sings the Vulgate's words
  /// there (at least 3/4) and ours has the Bible's (0.6), though another
  /// line of the text may not (the Roman Psalter's word, a cento's verse).
  final agreed = <String>[];
}

void main(List<String> argv) {
  final args = [...argv];
  String? option(String name) {
    final at = args.indexOf(name);
    if (at < 0) return null;
    final v = args[at + 1];
    args.removeRange(at, at + 2);
    return v;
  }

  final lang = option('--lang') ?? 'de';
  final bibleDir = option('--bible')!;
  final vulgateDir = option('--vulgate');
  final hebrew = args.remove('--hebrew-psalms');
  // A Bible under copyright (Straubinger, Capuchinhos): its verses are compared,
  // never quoted in the report.
  final quote = !args.remove('--no-quote');
  final bible = Bible.fromUsfm(bibleDir, bibleDir);
  final vulgate = vulgateDir == null
      ? bible.latin!
      : Bible.fromUsfm(vulgateDir, 'Vulgate');
  final stems = lang == 'de' ? germanStems : romanceStems(bible);
  final ownNote = _ownNotes[lang]!;
  final [data, md, json] = args;
  final la = readPropers('$data/propers.la.jsonl');
  final tr = readPropers('$data/propers.$lang.jsonl');
  final byText = <String, Check>{};
  final readFile = File(
    lang == 'de'
        ? 'data/checks/german_bible_read.txt'
        : 'data/checks/${lang}_bible_read.txt',
  );
  final readByEye = readFile.existsSync()
      ? readFile.readAsLinesSync().toSet()
      : const <String>{};

  /// The chapters of [bible] where the Vulgate's chapter [c] of [book] is.
  List<int> chaptersOf(String book, int c) =>
      hebrew && book == 'PSA' ? hebrewPsalms(c) : [c];

  /// The Bible's text of the verses [keys] (the Vulgate's numbers): those
  /// verses where they have our [words], else the run of up to four verses
  /// of their chapters (and the next, where the Bible numbers otherwise) that
  /// has most of them.
  String bibleText(String book, List<(int, int)> keys, Set<String> words) {
    final direct = [
      for (final (c, v) in keys)
        for (final h in chaptersOf(book, c).take(1))
          ?bible.chapter(book, h)?[v],
    ].join(' ');
    if (_share(words, stems(direct)) >= 0.6 || lang == 'de') return direct;
    final verses = <String>[];
    for (final c in {for (final (c, _) in keys) c}) {
      for (final h in {...chaptersOf(book, c), ...chaptersOf(book, c + 1)}) {
        final ch = bible.chapter(book, h);
        if (ch == null) continue;
        verses.addAll([for (final v in ch.keys.toList()..sort()) ch[v]!]);
      }
    }
    var best = direct, score = _share(words, stems(direct));
    for (var i = 0; i < verses.length; i++) {
      for (var n = 1; n <= 4 && i + n <= verses.length; n++) {
        final t = verses.sublist(i, i + n).join(' ');
        final s = _share(words, stems(t));
        if (s > score) {
          score = s;
          best = t;
        }
      }
    }
    return best;
  }

  var prayers = 0;
  final seenOwn = <String>{};
  // The control: (our line, its book, the chapter three on).
  final control = <(String, String, int)>[];
  for (final MapEntry(key: id, value: f) in tr.entries) {
    for (final MapEntry(key: name, value: raw)
        in ((f as Map)['sections'] as Map).entries) {
      final b = raw as Map;
      if (b['source'] != ownNote) continue;
      final lb = ((la[id] as Map?)?['sections'] as Map?)?[name] as Map?;
      if (lb == null) continue;
      final ll = (lb['lines'] as List).cast<Map>();
      final dl = (b['lines'] as List).cast<Map>();
      final key = jsonEncode([ll, dl]);
      seenOwn.add(key);
      if (byText[key] case final c?) {
        c.refs.add('$id [$name]');
        continue;
      }
      final laSpoken = [
        for (final l in ll)
          if (_spoken.contains(l['k'])) l['t'] as String,
      ];
      final trSpoken = [
        for (final l in dl)
          if (_spoken.contains(l['k'])) l['t'] as String,
      ];
      // Each spoken line with the citation before it.
      final cited = <(Passage, int)>[];
      Passage? current;
      var k = -1;
      for (final l in ll) {
        if (l['k'] == 'rubric') {
          current = parseReference(l['t'] as String) ?? current;
        } else if (_spoken.contains(l['k'])) {
          k++;
          if (current != null) cited.add((current, k));
        }
      }
      if (cited.isEmpty) {
        prayers++;
        continue;
      }
      final conclusion = (lb['conclusion'] as int?) ?? 0;
      if (conclusion > 0 || laSpoken.length != trSpoken.length) {
        prayers++;
        continue;
      }
      var status = 'agrees';
      var leastLa = 1.0, leastTr = 1.0;
      final compared = <(String, String, String, String)>[];
      final agreed = <String>[];
      for (final (p, i) in cited) {
        final words = latinWords(laSpoken[i]);
        if (words.length < 2) continue; // an alleluia
        // The verses of the cited chapters this line sings.
        final chapters = {
          for (final r in p.ranges) ...[r.$1.$1, r.$2.$1],
        };
        final latinOf = <String>[];
        final keys = <(int, int)>[];
        var found = false;
        for (final c in chapters.toList()..sort()) {
          final la0 = vulgate.chapter(p.book, c);
          final in0 = bible.chapter(p.book, chaptersOf(p.book, c).first);
          if (la0 == null || in0 == null) continue;
          found = true;
          for (final MapEntry(key: v, value: t) in la0.entries) {
            final common = latinWords(t).intersection(words).length;
            if (common >= 3 || common >= 0.6 * words.length) {
              latinOf.add(t);
              keys.add((c, v));
            }
          }
        }
        if (!found) {
          status = 'no such book';
          break;
        }
        final ours = stems(trSpoken[i]);
        final theirs = keys.isEmpty ? '' : bibleText(p.book, keys, ours);
        final l = _share(words, latinWords(latinOf.join(' ')));
        final g = _share(ours, stems(theirs));
        if (l >= 0.75 && g >= 0.6) agreed.add(trSpoken[i]);
        if (l < leastLa) leastLa = l;
        if (g < leastTr) leastTr = g;
        if (keys.isNotEmpty) control.add((trSpoken[i], p.book, keys.first.$1));
        compared.add((trSpoken[i], laSpoken[i], latinOf.join(' '), theirs));
      }
      if (status != 'no such book') {
        status = leastLa < 0.75
            ? 'not the Vulgate'
            : leastTr >= 0.6
            ? 'agrees'
            : 'differs';
      }
      byText[key] = Check(status, ['$id [$name]'], leastLa, leastTr, compared)
        ..agreed.addAll(agreed);
    }
  }

  for (final c in byText.values) {
    if (c.status == 'differs' && c.refs.every(readByEye.contains)) {
      c.status = 'read';
    }
  }
  // What chance agrees: each line against verses three chapters on, found by
  // the same search.
  var chance = 0, tried = 0;
  for (final (line, book, c) in control.take(400)) {
    final other = c + 3;
    final ch = vulgate.chapter(book, other);
    if (ch == null ||
        bible.chapter(book, chaptersOf(book, other).first) == null) {
      continue;
    }
    final keys = [for (final v in ch.keys.toList()..sort()) (other, v)];
    final ours = stems(line);
    if (ours.isEmpty) continue;
    tried++;
    // The best run of verses there, as for a real line.
    var best = 0.0;
    for (var i = 0; i < keys.length; i++) {
      final t = bibleText(book, keys.sublist(i, min(i + 4, keys.length)), ours);
      best = max(best, _share(ours, stems(t)));
      if (best >= 0.6) break;
    }
    if (best >= 0.6) chance++;
  }
  final count = <String, int>{};
  for (final c in byText.values) {
    count[c.status] = (count[c.status] ?? 0) + 1;
  }
  final sections = <String, int>{};
  for (final c in byText.values) {
    sections[c.status] = (sections[c.status] ?? 0) + c.refs.length;
  }
  final controlLine =
      'Control: $chance of $tried lines agree at 0.6 with unrelated verses '
      '(three chapters on, by the same search).';
  final out = StringBuffer()
    ..writeln('# This missal\'s own chants ($lang) against $bibleDir')
    ..writeln()
    ..writeln(
      'Generated by `tools/bin/check_bible.dart`. ${seenOwn.length} own '
      'texts; $prayers cite no verse. $controlLine',
    )
    ..writeln();
  for (final s in [
    'agrees',
    'read',
    'differs',
    'not the Vulgate',
    'no such book',
  ]) {
    out.writeln('- $s: ${count[s] ?? 0} texts (${sections[s] ?? 0} sections)');
  }
  for (final s in ['differs', 'read', 'agrees', 'not the Vulgate']) {
    out
      ..writeln()
      ..writeln('## $s');
    final list = byText.values.where((c) => c.status == s).toList()
      ..sort((a, b) => a.ours.compareTo(b.ours));
    for (final c in list) {
      out.writeln(
        '\n### ${c.refs.first} (Latin ${c.latin.toStringAsFixed(2)}, '
        'ours ${c.ours.toStringAsFixed(2)})',
      );
      for (final (ours, missal, _, theirs) in c.lines) {
        out
          ..writeln('- Latin: $missal')
          ..writeln('- ours: $ours');
        if (quote) out.writeln('- Bible: $theirs');
      }
    }
  }
  File(md).writeAsStringSync(out.toString());
  File(json).writeAsStringSync(
    const JsonEncoder.withIndent(' ').convert({
      for (final c in byText.values)
        for (final r in c.refs)
          r: {
            'status': c.status,
            if (c.agreed.isNotEmpty) 'agreedLines': c.agreed,
            // German's file names the Bible (Allioli) as the tools read it.
            lang == 'de' ? 'allioli' : 'bible': c.lines
                .map((l) => l.$4)
                .toList(),
          },
    }),
  );
  stdout.writeln(
    'own ${seenOwn.length}, no verse $prayers, '
    '${count.entries.map((e) => '${e.key} ${e.value}').join(', ')}. '
    '$controlLine',
  );
}
