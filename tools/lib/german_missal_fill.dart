/// This missal's own German translations replaced by those of missals of
/// the time (Schott 1894, Pachtler 1863) wherever the book has the text and
/// its OCR can be trusted: same Latin (or, where the book prints no Latin,
/// plainly the same German), every word known once mended, and saying about
/// what ours says.
library;

import 'dart:io';

import 'missal_fill.dart' show missalLetters;
import 'model.dart';
import 'propers_import.dart' show ProperFile;
import 'german_missal.dart';
import 'holy_week.dart' show holyWeekSections;

part 'german_missal_lists.dart';

/// The book's German mended and put in today's spelling, word by word.
///
/// [known]: the words of trusted German texts (Allioli's Bible, this
/// missal's), each with its count. A word they have stands, unless a word
/// one misreading away is far more common ("fein" for "sein"). Otherwise
/// it is put in today's spelling ("Theil", "daß") and its Fraktur
/// misreadings undone ("fie", "Bierter"); with no clear winner, it is unknown.
class GermanRepair {
  GermanRepair(this.known, {this.book = const {}});

  final Map<String, int> known;

  /// The book's own words, with their counts: one it uses again is no
  /// misreading, though the trusted texts lack it.
  final Map<String, int> book;
  final _cache = <String, String?>{};

  /// Letters Fraktur's OCR takes for one another.
  static const _misread = {
    'f': 'sktl',
    's': 'f',
    'k': 'f',
    'n': 'ur',
    'u': 'n',
    'b': 'vzdh',
    'c': 'ed',
    'd': 'bc',
    'e': 'c',
    'l': 'it',
    'i': 'l',
    't': 'fl',
    'h': 'b',
    'r': 'n',
    'v': 'b',
  };

  /// Today's spellings of [w] (lower case), itself among them.
  static Set<String> modern(String w) {
    var forms = {w};
    void rule(String Function(String) f) => forms = {...forms, ...forms.map(f)};
    rule((s) => s.replaceAll('th', 't'));
    rule((s) => s.replaceAll('ß', 'ss'));
    rule((s) => s.replaceAll('ey', 'ei'));
    rule((s) => s.replaceFirst(RegExp(r'^ae'), 'ä'));
    rule((s) => s.replaceFirst(RegExp(r'^oe'), 'ö'));
    rule((s) => s.replaceFirst(RegExp(r'^ue'), 'ü'));
    rule((s) => s.replaceAll('ieb', 'ib'));
    rule((s) => s.replaceAll('ii', 'ü'));
    rule(
      (s) => s.replaceFirstMapped(
        RegExp(r'ir(e|en|t|te|ten)$'),
        (m) => 'ier${m[1]}',
      ),
    );
    rule((s) => s.replaceAll('hülf', 'hilf'));
    rule((s) => s.replaceAll('todt', 'tot').replaceAll('tödt', 'töt'));
    // "jezt", "gesezt", "unschäzbar".
    rule((s) => s.replaceAll(RegExp(r'(?<=[aeiouäöü])z(?=[te]|b)'), 'tz'));
    rule((s) => s.replaceFirst(RegExp(r'niß$'), 'nis'));
    rule((s) => s.replaceAll('ß', 'tz'));
    return forms;
  }

  int _count(String w) => known[w] ?? 0;

  /// The best of [forms] that is known, if it is clearly the best.
  String? _winner(Iterable<String> forms) {
    final found = forms.where(known.containsKey).toSet().toList()
      ..sort((a, b) => _count(b).compareTo(_count(a)));
    if (found.isEmpty) return null;
    if (found.length > 1 && _count(found[1]) * 3 > _count(found[0])) {
      return null;
    }
    return found.first;
  }

  Iterable<String> _oneMisread(String w) sync* {
    for (var i = 0; i < w.length; i++) {
      for (final c in (_misread[w[i]] ?? '').split('')) {
        if (c.isNotEmpty) yield w.replaceRange(i, i + 1, c);
      }
    }
  }

  String? _lookup(String lower) {
    if (known.containsKey(lower)) {
      // "daß", in a few lines of the trusted texts, is "dass" in most.
      final newer = modern(
        lower,
      ).where((m) => m != lower).where((m) => _count(m) >= 10 * _count(lower));
      if (newer.isNotEmpty) return newer.first;
      // A real word that is usually a misreading of a commoner one.
      final likely = lower.startsWith(RegExp('[fn]'))
          ? _winner(_oneMisread(lower).where((c) => c != lower))
          // The long s read as f inside a word ("haft" for "hast").
          : _winner([
              for (var i = 0; i < lower.length; i++)
                if (lower[i] == 'f') lower.replaceRange(i, i + 1, 's'),
            ]);
      return likely != null && _count(likely) >= 30 * (_count(lower) + 1)
          ? likely
          : lower;
    }
    final today = _winner(modern(lower));
    if (today != null) return today;
    final once = {for (final m in _oneMisread(lower)) ...modern(m)};
    final one = _winner(once);
    if (one != null) return one;
    final two = _winner({
      for (final m in once) ..._oneMisread(m).expand(modern),
    });
    if (two != null) return two;
    return _itsOwn(lower);
  }

  /// [w], not in the trusted texts, if it is a word all the same: an older
  /// verb ending ("belebest"), a compound of known words ("Himmelsspeise"),
  /// or one the book uses again; in today's spelling.
  String? _itsOwn(String w) {
    if (w.length < 5) return null;
    final today = w
        .replaceAllMapped(RegExp(r'(?<!^)th|^th(?!eo|om|ron|add)'), (_) => 't')
        .replaceAll('niß', 'nis');
    final ending = RegExp(r'(est|et|en|es|er|em|e|t)$').firstMatch(today);
    if (ending != null) {
      final stem = today.substring(0, ending.start);
      for (final e in const ['en', 'e', 't', 'st', 'te', 'ten']) {
        if (stem.length >= 4 && known.containsKey('$stem$e')) return today;
      }
    }
    bool isWord(String p) =>
        p.length >= 3 && (known.containsKey(p) || known.containsKey('${p}e'));
    for (var i = 3; i <= today.length - 3; i++) {
      final a = today.substring(0, i), b = today.substring(i);
      if (isWord(b) &&
          (isWord(a) ||
              a.endsWith('s') && isWord(a.substring(0, a.length - 1)) ||
              a.endsWith('n') && isWord(a.substring(0, a.length - 1)))) {
        return today;
      }
    }
    return (book[w] ?? 0) >= 2 ? today : null;
  }

  /// [word] mended, in its own case; null if it cannot be known.
  String? word(String word) {
    final lower = germanWord(word);
    final r = _cache.putIfAbsent(lower, () => _lookup(lower));
    if (r == null) return null;
    final capital = word[0] != word[0].toLowerCase();
    return capital ? '${r[0].toUpperCase()}${r.substring(1)}' : r;
  }
}

/// A text mended ([text]), what changed, and the words that could not be.
class Mended {
  Mended(this.text, this.changes, this.unknown);
  final String text;
  final List<String> changes, unknown;
}

/// Mends [text]: a word the line's end or a stray mark broke is joined, a
/// stray word of the Latin column left out, every other word repaired.
Mended mendGerman(String text, GermanRepair repair, Set<String> latin) {
  final changes = <String>[], unknown = <String>[];
  var s = text
      .replaceAll('ſ', 's')
      .replaceAll('_', ' ')
      .replaceFirst(RegExp(r'^[,;:.\s]+'), '')
      .replaceAll(RegExp(r',,|„|“|”|"'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      // What is left of "per Dominum" ("Vom...", "minum.") and a stray "et".
      .replaceAll(RegExp(r'\b(Vom|Dom|minum)\b\.*:?'), '')
      .replaceAll(RegExp(r'(?<=\s)et(?=\s)'), '')
      .replaceAll(RegExp(r'^et\s+'), 'O ')
      .replaceAll(RegExp(r'^D (?=Herr|Gott)'), 'O ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  // A word broken at a line the other column ran into, made whole; or a
  // broken word of the other column, cut off from its line.
  s = s
      .replaceAllMapped(RegExp(r'(\p{L}+)[-=,:] (\p{Ll}+)', unicode: true), (
        m,
      ) {
        final whole = germanWord('${m[1]}${m[2]}');
        if (repair.known.containsKey(germanWord(m[1]!)) &&
            repair.known.containsKey(germanWord(m[2]!))) {
          return m[0]!;
        }
        final broken = !m[0]!.contains(RegExp('[,:]'));
        return (broken
                ? repair.word(whole) != null
                : repair.known.containsKey(whole))
            ? '${m[1]}${m[2]}'
            : m[0]!;
      })
      .replaceAll(RegExp(r'(?<=\s)\p{L}{1,8}[-=](?=\s)', unicode: true), '');
  // "ents ferne", "Hör, nern": joined when the whole is a word and the
  // first piece is not.
  s = s.replaceAllMapped(RegExp(r'(\p{L}+)([,:]?) (\p{Ll}+)', unicode: true), (
    m,
  ) {
    final a = germanWord(m[1]!), b = germanWord(m[3]!);
    if (repair.known.containsKey(a)) return m[0]!;
    if (repair.word(a) != null && repair.word(b) != null) return m[0]!;
    if (m[2]!.isNotEmpty && !repair.known.containsKey(a + b)) return m[0]!;
    final whole = repair.word(a + b);
    if (whole == null) return m[0]!;
    changes.add('${m[0]} → ${m[1]}$b');
    return '${m[1]}$b';
  });
  s = s.replaceAllMapped(RegExp(r'\p{L}+', unicode: true), (m) {
    final fixed = _misreadWords[m[0]!];
    if (fixed == null) return m[0]!;
    changes.add('${m[0]} → $fixed');
    return fixed;
  });
  s = s.replaceAllMapped(
    RegExp(r'(\p{Ll}{3,})(\p{Lu}\p{Ll}{2,})', unicode: true),
    (m) => '${m[1]} ${m[2]}',
  );
  s = s.replaceAllMapped(RegExp(r'\p{L}+', unicode: true), (m) {
    final w = m[0]!;
    final inGerman = repair.known.containsKey(germanWord(w));
    if (!inGerman && latin.contains(latinWord(w))) {
      changes.add('$w → (Latin, left out)');
      return '';
    }
    final r = repair.word(w);
    if (r == null) {
      // Schott's elisions ("neig'", "lehr'") are words as they stand.
      if (RegExp("^['’]").hasMatch(m.input.substring(m.end))) return w;
      unknown.add(w);
      return w;
    }
    if (r != w) changes.add('$w → $r');
    return r;
  });
  s = s
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAllMapped(RegExp(r'\s+([.,;:!?])'), (m) => m[1]!)
      .trim();
  return Mended(s, changes, unknown);
}

final _germanEnd = RegExp(
  r'[:;,.]?\s*\b([Dd]urch\s+(uns(er|ern|eren)?\s+(Herrn|Jes|J\.|Chr)|unf\w*\s+(Herrn|Jes)|dens|den\s*selb|J\.|H\.|Hl\.|Jes|Chr|den\s+nämlichen)|'
  r'[Dd]er\s+[Dd]u\s+(leb|mit)|[Ww]elcher\s+[Dd]u\s+(leb|mit)|'
  r'([Dd]er|[Ww]elcher)\s+(mit\s+[Dd]ir|lebt))',
);
final _latinEnd = RegExp(
  r'[:;,.]?\s*\b(per\s+(eund|Dom|J|Chr)|qui\s+(vivis|tecum|cum\s+Deo|vivit))',
  caseSensitive: false,
);

/// A prayer's text up to its conclusions: one piece for each prayer that
/// ends in one, without the rubric ("Erwähnung...") that may head it.
List<String> _prayers(String text, RegExp end) {
  final out = <String>[];
  var from = 0;
  for (final m in end.allMatches(text)) {
    if (m.start - from < 25) continue; // an earlier prayer's conclusion
    out.add(text.substring(from, m.start).trim());
    final tail = RegExp(
      r'[.…]{2,}|etc\.?|Amen\.?',
    ).firstMatch(text.substring(m.end));
    from = tail == null ? m.end : m.end + tail.end;
  }
  return [
    for (final p in out)
      p.replaceFirst(
        RegExp(r'^(Erwähnung|Commemoratio|Gedächtni)[^.:]*[.:]\s*'),
        '',
      ),
  ];
}

Pair? _communionAfter(Pair secret) {
  final end = _germanEnd.allMatches(secret.german).lastOrNull;
  if (end == null) return null;
  final after = secret.german.substring(end.end);
  // Past the rest of the conclusion ("Durch Jes. Christum.").
  final stop = RegExp(
    r'\.\s+(?!Chr|Jes|J\.)(?=\p{Lu})',
    unicode: true,
  ).firstMatch(after);
  final tail = stop == null ? '' : after.substring(stop.end).trim();
  return tail.length < 20 ? null : Pair(Part.communion, secret.page, '', tail);
}

/// Where the Latin column turns to another prayer (a commemoration).
final _latinNext = RegExp(
  r'\s(De\s+(s|ss|Nat)\w*\b|Commemoratio\b|Pro\s+\w+\.)|\b(Secreta|Oratio|Postcommunio)\.',
);

/// [pairs] with the prayers of one heading (the day's, its commemorations)
/// as a pair each. The German's conclusions divide it (the Latin's are often
/// lost in the OCR); where the columns do not agree, the first prayer only.
List<Pair> splitPrayers(List<Pair> pairs) => [
  // Side by side, the Communion's German has no heading: it follows the
  // Secret's conclusion.
  for (final p in pairs)
    if (p.part == Part.secret) ?_communionAfter(p),
  for (final p in pairs)
    if (const {
      Part.collect,
      Part.secret,
      Part.postcommunion,
      Part.overPeople,
    }.contains(p.part))
      ...() {
        final de = _prayers(p.german, _germanEnd);
        if (p.mass != null) {
          // A prayer whose conclusion is part of its sentence ("..., unsern
          // Herrn, Jesum Christum 2c."): up to the book's "etc."
          final etc = RegExp(r'\s+(2c|ic|sc|c)\.').firstMatch(p.german);
          final text =
              de.firstOrNull ??
              (etc == null ? null : p.german.substring(0, etc.start));
          return text == null
              ? <Pair>[]
              : [Pair(p.part, p.page, '', text, mass: p.mass)];
        }
        if (de.isEmpty) return <Pair>[];
        if (p.latin.isEmpty) {
          return [for (final d in de) Pair(p.part, p.page, '', d)];
        }
        if (de.length == 1) return [Pair(p.part, p.page, p.latin, de.first)];
        final la = _prayers(p.latin, _latinEnd);
        if (la.length == de.length) {
          return [
            for (var i = 0; i < la.length; i++)
              Pair(p.part, p.page, la[i], de[i]),
          ];
        }
        final next = _latinNext.firstMatch(p.latin);
        return [
          Pair(
            p.part,
            p.page,
            next == null ? p.latin : p.latin.substring(0, next.start),
            de.first,
          ),
        ];
      }()
    else
      p,
];

/// Whether [a] and [b] (today's spelling) say about the same thing: the
/// share of the shorter's longer words the other has, by their first letters.
double sameWords(String a, String b) {
  Set<String> stems(String t) => {
    for (final w in wordsOf(t))
      if (w.length >= 5) germanWord(w).substring(0, 5),
  };
  final x = stems(a), y = stems(b);
  if (x.isEmpty || y.isEmpty) return 0;
  return x.intersection(y).length / (x.length < y.length ? x.length : y.length);
}

int _distance(String a, String b) {
  var row = List.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final next = [i];
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      next.add(
        [
          row[j] + 1,
          next[j - 1] + 1,
          row[j - 1] + cost,
        ].reduce((x, y) => x < y ? x : y),
      );
    }
    row = next;
  }
  return row.last;
}

/// The one word of [text] that [damaged] is plainly a misreading of: as long,
/// within a letter, and one or two letters off; none if two are as close.
String? closestWord(String damaged, String text, GermanRepair repair) {
  final w = germanWord(damaged);
  if (w.length < 5) return null;
  // Two letters only where Fraktur's OCR confuses them.
  final twice = {
    for (final a in repair._oneMisread(w)) ...repair._oneMisread(a),
  };
  String? best;
  var bestD = 3, tied = false;
  for (final candidate in wordsOf(text).toSet()) {
    final c = repair.word(candidate);
    if (c == null || (c.length - w.length).abs() > 1) continue;
    final lower = germanWord(c);
    if (lower == w) continue;
    // "Himmeln" for "Himmel" is another form of the word, not damage.
    if (lower.startsWith(w) || w.startsWith(lower)) continue;
    final d = _distance(w, lower);
    if (d > 2 || d == 2 && !twice.contains(lower)) continue;
    if (d < bestD) {
      bestD = d;
      best = lower;
      tied = false;
    } else if (d == bestD && lower != best) {
      tied = true;
    }
  }
  return tied ? null : best;
}

/// [m] with its unknown words replaced by what the other book ([other]) or
/// this missal's translation ([own]) has in their place. They are different
/// translations: only a word plainly the same is taken, never a phrasing.
Mended _vouchedFor(
  Mended m,
  GermanRepair repair,
  String? other,
  String own,
  String key,
  List<String> log,
) {
  if (m.unknown.isEmpty) return m;
  var text = m.text;
  final still = <String>[], changes = [...m.changes];
  for (final w in m.unknown.toSet()) {
    final fromBook = other == null ? null : closestWord(w, other, repair);
    final found = fromBook ?? closestWord(w, own, repair);
    if (found == null) {
      still.addAll(m.unknown.where((u) => u == w));
      continue;
    }
    final capital = w[0] != w[0].toLowerCase();
    final to = capital
        ? '${found[0].toUpperCase()}${found.substring(1)}'
        : found;
    text = text.replaceAllMapped(
      RegExp('(?<!\\p{L})${RegExp.escape(w)}(?!\\p{L})', unicode: true),
      (_) => to,
    );
    changes.add('$w → $to');
    log.add('$key: $w → $to (${fromBook != null ? 'the other book' : 'ours'})');
  }
  return Mended(text, changes, still);
}

/// A file's Mass as "epistle|gospel" (see [Pair.mass]), if it has readings.
String? _massOf(ProperFile? f) {
  String key(String section) {
    final rubric = f?.sections[section]?.lines
        .where((l) => l.kind == Kind.rubric)
        .firstOrNull;
    final m = RegExp(r'(\d+):(\d+)').firstMatch(rubric?.text ?? '');
    return m == null ? '' : '${m[1]}:${m[2]}';
  }

  final (e, g) = (key('Lectio'), key('Evangelium'));
  return e.isEmpty && g.isEmpty ? null : '$e|$g';
}

/// The same Mass: its Gospel and Epistle agree, where both give them, and
/// at least the Gospel, or an Epistle where the book refers its Gospel away.
bool _sameMass(String a, String b) {
  final [ae, ag] = a.split('|');
  final [be, bg] = b.split('|');
  if (ag.isNotEmpty && bg.isNotEmpty) {
    return ag == bg && (ae.isEmpty || be.isEmpty || ae == be);
  }
  return ae.isNotEmpty && ae == be;
}

final _referenceAfter = RegExp(
  r'(?:\s*[-—–]\s*)?\b(?:[1-4]\.\s*)?\p{Lu}\p{L}{1,10}\.?\s+\d+\s*,\s*[\d\s,.\-–—u]*\.?',
  unicode: true,
);

/// A chant in a book that prints each reference after its verse ("...
/// Psalm 97, 2-4."), in the verses of its [count] Latin lines, or null.
List<String>? versesByReference(String text, int count, bool introit) {
  final glory = text.indexOf(RegExp(r'Ehre sei'));
  final s = _alleluias(glory > 0 ? text.substring(0, glory) : text)
      // The book's own rubric, between the verses.
      .replaceAll(
        RegExp(r'(Während der|In der) österlichen Zeit wird[^.]*\.\s*'),
        '',
      );
  final pieces = s
      .split(_referenceAfter)
      .map((p) => p.replaceAll(RegExp(r'^[\s.,;:—–-]+|[\s—–-]+$'), '').trim())
      .where((p) => p.length > 2)
      .toList();
  if (introit) {
    return count == 3 && pieces.length >= 2
        ? [pieces[0], pieces[1], pieces[0]]
        : null;
  }
  if (count == 1) return pieces.isEmpty ? null : [pieces.join(' ')];
  return pieces.length == count ? pieces : null;
}

/// A chant's words without its reference ("Pf. 79, 2.", "Isai. 35, 4.").
String _withoutReference(String s) => s
    .replaceFirst(RegExp(r'^\([^)]*\d[^)]*\)\.?\s*'), '')
    .replaceFirst(
      RegExp(
        r'^(?:[VB]\.\s*)?(?:(?:[1-4]\.?\s*)?\p{L}{2,9}\.?\s*)?\d+[\d,;\s.\-–fF]*[.:]\s*',
        unicode: true,
      ),
      '',
    );

/// The alleluias as the book abbreviates them, written out.
String _alleluias(String s) => s
    .replaceAllMapped(
      RegExp(
        r'\b(Aller|All?el(?:uja)?)\.?,?\s+(All?el(?:uja)?)\.',
        caseSensitive: false,
      ),
      (_) => 'Alleluja, alleluja.',
    )
    .replaceAll(RegExp(r'\bAll?el\.'), 'Alleluja.');

/// A chant in the verses of its [count] Latin lines, or null.
List<String>? chantVerses(String text, int count, bool introit) {
  final s = _alleluias(_withoutReference(text.trim()));
  if (introit) {
    final psalm = RegExp(
      r'\s(?:[VB]\.\s*)?(?:(?:Ps|Pf)\.?\s*(?:\d+[\d,;\s.\-–fF]*|ib\.?)[.:]?\s*|P[sf]alm\.\s*|P[sf]\.\s*(?=\p{Lu}))',
      unicode: true,
    ).firstMatch(s);
    if (psalm == null || count != 3) return null;
    final antiphon = s.substring(0, psalm.start).trim();
    var verse = s.substring(psalm.end);
    final glory = verse.indexOf(RegExp(r'Ehre sei|Gloria Patri'));
    if (glory > 0) verse = verse.substring(0, glory).trim();
    return [antiphon, verse, antiphon];
  }
  final verses = s
      .split(
        RegExp(
          r'\s[VB]\.\s*(?:\d+[\d,;\s.\-–fF]*[.:]\s*)?(?=\p{Lu})',
          unicode: true,
        ),
      )
      .map((v) => _withoutReference(v.trim()).trim())
      .where((v) => v.isNotEmpty)
      .toList();
  return verses.length == count ? verses : null;
}

const _thou = {
  'du',
  'dich',
  'dir',
  'dein',
  'deine',
  'deinem',
  'deinen',
  'deiner',
  'deines',
};
const _him = {
  'er',
  'ihn',
  'ihm',
  'seine',
  'seinem',
  'seinen',
  'seiner',
  'seines',
};

const _pronouns = {
  ..._thou,
  ..._him,
  'ich',
  'mich',
  'mir',
  'mein',
  'meine',
  'meinem',
  'meinen',
  'meiner',
  'meines',
};

/// God's pronouns capitalized as [own] (this missal's translation of the
/// same text) capitalizes them.
String capitalsAs(String own, String text) {
  final words = wordsOf(own).toList();
  final thouUp = words.any(
    (w) => w != w.toLowerCase() && _thou.contains(w.toLowerCase()),
  );
  final thouLow = words.any(_thou.contains);
  final himUp = {
    for (final w in words.skip(1))
      if (w != w.toLowerCase() && _him.contains(w.toLowerCase()))
        w.toLowerCase(),
  };
  final himLow = words.where(_him.contains).toSet();
  // A book that capitalizes every word of God's ("Mich", "Mein"), where ours
  // does not: inside a sentence, as ours.
  final caps = words.where((w) => w != w.toLowerCase()).toSet();
  text = text.replaceAllMapped(
    RegExp(r'(?<=[\p{L},;:] )\p{Lu}\p{Ll}+', unicode: true),
    (m) {
      final w = m[0]!, low = w.toLowerCase();
      return _pronouns.contains(low) && !caps.contains(w) ? low : w;
    },
  );
  return text.replaceAllMapped(RegExp(r'(?<!\p{L})\p{Ll}+', unicode: true), (
    m,
  ) {
    final w = m[0]!;
    final up =
        thouUp && !thouLow && _thou.contains(w) ||
        himUp.contains(w) && !himLow.contains(w);
    return up ? '${w[0].toUpperCase()}${w.substring(1)}' : w;
  });
}

double _cover(String a, String b) {
  var n = 0, found = 0;
  for (var i = 0; i + 10 <= a.length; i += 5, n++) {
    if (b.contains(a.substring(i, i + 10))) found++;
  }
  return n == 0 ? 0 : found / n;
}

Part? _partOf(String s) => switch (s) {
  'Super populum' => Part.overPeople,
  'Introitus' => Part.introit,
  'Offertorium' => Part.offertory,
  'Communio' => Part.communion,
  'Tractus' => Part.tract,
  'Sequentia' => Part.sequence,
  _ when s.contains('Secreta') => Part.secret,
  _ when s.contains('Postcommunio') => Part.postcommunion,
  _ when s.contains('Oratio') => Part.collect,
  _ when s.startsWith('Graduale') => Part.gradual,
  _ => null,
};

/// What marks a text as holding more than the text; null if nothing does.
String? _debris(String t, bool prayer) {
  if (RegExp(r'\d').hasMatch(t)) return 'a number';
  if (RegExp(r'\.\.').hasMatch(t)) return 'dots';
  if (RegExp(r'^\p{Ll}', unicode: true).hasMatch(t)) {
    return 'opens in lower case';
  }
  final note = RegExp(
    r'\b(Sonntag|Tag des|Tag der|Messe am|Secret|Postcommunion|Collecte|Epistel|'
    r'Credo|Patri|Präfation|Kirchweihe|Erwähnung|Für (einen|mehrere)|für (einen|mehrere))\b',
  ).firstMatch(t);
  if (note != null) return note[0];
  if (prayer) {
    final sentence = RegExp(
      r'(?<!\b(hl|Hl|N|J|St|Chr|bl|sel))[.!?] +\p{Lu}',
      unicode: true,
    ).firstMatch(t);
    if (sentence != null) return 'a second sentence';
  }
  return null;
}

/// The proper names of a text (a capital past its first word, no noun of
/// the prayers): saints that differ mean another Mass's prayer.
Set<String> _names(String t) => {
  for (final m in RegExp(
    r'\b(Thomas|Stephanus|Johannes|Petrus|Paulus|Martin|Laurentius|Nikolaus|'
    r'Andreas|Jakobus|Philippus|Bartholomäus|Matthäus|Lucas|Lukas|Markus|Joseph|'
    r'Anna|Agnes|Barbara|Agatha|Lucia|Cäcilia|Michael|Gabriel|Raphael|Benedikt|'
    r'Franziskus|Dominikus|Ignatius|Antonius|Ambrosius|Augustinus|Hieronymus)\b',
  ).allMatches(t))
    m[0]!,
};

final _prayerParts = {
  Part.collect,
  Part.secret,
  Part.postcommunion,
  Part.overPeople,
};

/// What the book did for the own translations.
class GermanMissalResult {
  final filled = <String>[];

  /// A text the book has, left to this missal's translation: why.
  final held = <String>[];

  /// The words each replaced text had mended.
  final mended = <String>[];

  /// The damaged words another book, or ours, vouched for.
  final witnessed = <String>[];

  /// The corrections read by eye that found their text.
  final usedFixes = <String>{};

  /// Each replaced text beside this missal's translation, for checking.
  final compared = <String>[];
}

/// Replaces in [german] the blocks that carry the note [ownNote] with the
/// book's wording ([pairs], as [splitPrayers] left them), noted [source].
GermanMissalResult fillFromGermanMissal(
  List<Pair> pairs,
  Map<String, ProperFile> latin,
  Map<String, ProperFile> german,
  GermanRepair repair,
  Set<String> latinWords,
  String ownNote,
  String source, {
  List<Pair> witnesses = const [],
}) {
  final result = GermanMissalResult();
  final witnessLetters = {
    for (final p in witnesses)
      if (p.latin.isNotEmpty) p: missalLetters(p.latin),
  };
  final witnessOf = <String, String?>{};
  final letters = {for (final p in pairs) p: missalLetters(p.latin)};
  final massParts = <Part, List<Pair>>{};
  for (final p in pairs.where((p) => p.mass != null)) {
    (massParts[p.part] ??= []).add(p);
  }
  final germanOnly = <Part, List<Pair>>{};
  for (final p in pairs.where((p) => p.latin.isEmpty)) {
    (germanOnly[p.part] ??= []).add(p);
  }
  // The same Latin is settled once, whatever file has it.
  final byLatin = <String, ({Pair pair, double score})?>{};
  for (final MapEntry(key: id, value: file) in german.entries) {
    for (final MapEntry(key: name, value: block) in file.sections.entries) {
      if (block.source != ownNote) continue;
      final part = _partOf(name);
      final la = latin[id]?.sections[name];
      if (part == null || la == null) continue;
      final key = '$id [$name]';
      final n = la.conclusion ?? 0;
      final laLines = la.lines.sublist(0, la.lines.length - n);
      final spoken = [
        for (final l in laLines)
          if (l.kind.isSpoken) l.text,
      ];
      if (spoken.isEmpty) continue;
      final all = missalLetters(spoken.join(' '));
      final own = block.lines.sublist(0, block.lines.length - n);
      final ownSpoken = [
        for (final (i, l) in own.indexed)
          if (l.kind.isSpoken) i,
      ];
      if (ownSpoken.length != spoken.length) continue;
      final ownText = ownSpoken
          .map((i) => own[i].text.replaceAll(RegExp('⦅[^⦆]*⦆'), ''))
          .join(' ');
      final found = byLatin.putIfAbsent('$part|$all', () {
        ({Pair pair, double score})? best;
        for (final p in pairs) {
          if (p.part != part || p.latin.isEmpty) continue;
          // A part that ran on for pages holds any text.
          if (letters[p]!.length > 3 * all.length + 200) continue;
          final s = _cover(all, letters[p]!);
          if (s > (best?.score ?? 0)) best = (pair: p, score: s);
        }
        if (best != null && best.score >= 0.6) return best;
        // No Latin in the book, but the same readings: this Mass's part of
        // this kind, if it says about the same.
        final ofMass = _massOf(latin[id]);
        ({Pair pair, double score})? inMass;
        if (ofMass != null) {
          for (final p in massParts[part] ?? const <Pair>[]) {
            if (!_sameMass(ofMass, p.mass!)) continue;
            final s = sameWords(p.german, ownText);
            if (s >= 0.3 && s > (inMass?.score ?? 0)) {
              inMass = (pair: p, score: s);
            }
          }
        }
        if (inMass != null) return inMass;
        // No Latin in the book: its German, if one part is plainly this
        // text and none other comes close.
        var first = 0.0, second = 0.0;
        Pair? like;
        for (final p in germanOnly[part] ?? const <Pair>[]) {
          final s = sameWords(p.german, ownText);
          if (s > first) {
            second = first;
            first = s;
            like = p;
          } else if (s > second) {
            second = s;
          }
        }
        return like != null && first >= 0.6 && first - second >= 0.15
            ? (pair: like, score: first)
            : null;
      });
      if (found == null) continue;

      final String raw = found.pair.german;
      final List<String>? verses = _prayerParts.contains(part)
          ? (spoken.length == 1
                ? [raw]
                // Before the Prayer over the people: "Orémus. Humiliáte..."
                : part == Part.overPeople
                ? [
                    for (final i in ownSpoken.take(ownSpoken.length - 1))
                      own[i].text,
                    raw,
                  ]
                : null)
          : found.pair.mass != null
          ? versesByReference(raw, spoken.length, part == Part.introit)
          : chantVerses(raw, spoken.length, part == Part.introit);
      if (verses == null) {
        result.held.add(
          '$key: verses not one to one (p. ${found.pair.page}) [${spoken.length}]: $raw',
        );
        continue;
      }
      var mended = [for (final v in verses) mendGerman(v, repair, latinWords)];
      // What the OCR damaged, the other book may vouch for.
      if (witnesses.isNotEmpty && mended.any((m) => m.unknown.isNotEmpty)) {
        final other = witnessOf.putIfAbsent('$part|$all', () {
          Pair? best;
          var score = 0.6;
          for (final MapEntry(key: p, value: l) in witnessLetters.entries) {
            if (p.part != part || l.length > 3 * all.length + 200) continue;
            final c = _cover(all, l);
            if (c >= score) {
              score = c;
              best = p;
            }
          }
          return best?.german;
        });
        mended = [
          for (final m in mended)
            _vouchedFor(m, repair, other, ownText, key, result.witnessed),
        ];
      }
      final unknown = [for (final m in mended) ...m.unknown];
      final text = mended.map((m) => m.text).join(' ');
      if (unknown.isNotEmpty) {
        result.held.add(
          '$key: p. ${found.pair.page}: ${unknown.take(6).join(', ')}',
        );
        continue;
      }
      if (_garbled.any(text.contains)) {
        result.held.add('$key: p. ${found.pair.page}: garbled');
        continue;
      }
      // A note or a running head the OCR ran into the text.
      final debris = mended
          .map((m) => _debris(m.text, _prayerParts.contains(part)))
          .nonNulls
          .firstOrNull;
      if (debris != null) {
        result.held.add('$key: p. ${found.pair.page}: debris: $debris');
        continue;
      }
      // A Common's "N." is no Saint's name, nor the reverse.
      final hasN = RegExp(r'\bN\.');
      if (hasN.hasMatch(text) != hasN.hasMatch(ownText)) {
        result.held.add('$key: p. ${found.pair.page}: "N." or a name');
        continue;
      }
      // Easter's prayer opens as another ("Spiritum nobis, Domine, tuae
      // caritatis infunde"): an "österlich" the Latin has no Pasch for.
      if (text.contains('österlich') &&
          !RegExp('pasch', caseSensitive: false).hasMatch(spoken.join(' '))) {
        result.held.add('$key: p. ${found.pair.page}: "österlich"');
        continue;
      }
      // A Common of several Saints ("N. et N."): the prayer of one, which
      // opens alike, is another text.
      if (spoken.join(' ').contains('N. et N.') &&
          !text.contains('N. und N.')) {
        result.held.add('$key: p. ${found.pair.page}: one Saint for several');
        continue;
      }
      // A Common's prayer for a Virgin and Martyr opens as a Martyr's (St
      // Sabina takes the first without "Virginis"): a "Jungfrau" the
      // Missal's Latin has no Virgin for is another prayer.
      if (RegExp('Jungfrau', caseSensitive: false).hasMatch(text) &&
          !RegExp('v[ií]rg', caseSensitive: false).hasMatch(spoken.join(' '))) {
        result.held.add('$key: p. ${found.pair.page}: "Jungfrau"');
        continue;
      }
      // Another Saint's prayer opens alike: the names must agree.
      final names = _names(text).difference(_names(ownText));
      if (names.isNotEmpty) {
        result.held.add('$key: p. ${found.pair.page}: names $names');
        continue;
      }
      // A piece of something else (a note, the next part) shows in the
      // length, a wrong pairing in the words.
      final ratio = text.length / ownText.length;
      final same = sameWords(text, ownText);
      // A book without Latin may paraphrase its prayers (Wickel): they must
      // keep close to ours, which keeps close to the Latin.
      final least = found.pair.mass != null && _prayerParts.contains(part)
          ? 0.6
          : 0.35;
      if (ratio < 0.6 || ratio > 1.6 || same < least) {
        result.held.add(
          '$key: p. ${found.pair.page}: unlike ours '
          '(length ${ratio.toStringAsFixed(2)}, words ${same.toStringAsFixed(2)})',
        );
        continue;
      }
      if (mended.any((m) => !RegExp(r'[.!?]$').hasMatch(m.text)) &&
          !_prayerParts.contains(part)) {
        result.held.add('$key: p. ${found.pair.page}: a verse not closed');
        continue;
      }
      var v = 0;
      for (final i in ownSpoken) {
        var t = capitalsAs(own[i].text, mended[v++].text);
        for (final (from, to) in _readByEye) {
          if (t.contains(from)) {
            t = t.replaceAll(from, to);
            result.usedFixes.add(from);
          }
        }
        // The book's own explanation in brackets, which the Missal's Latin
        // has not: "öffnete er (Gott) ihm den Mund", "zu besitzen (durch
        // Teilnahme an seinem Leiden)".
        if (!spoken.any((s) => s.contains('('))) {
          t = t.replaceAll(RegExp(r'\s*\([^)]*\)'), '');
        }
        t = t
            .replaceFirstMapped(
              RegExp(r'^(\p{Lu})(\p{Lu})(?=\p{Ll})', unicode: true),
              (m) => '${m[1]}${m[2]!.toLowerCase()}',
            )
            .replaceFirst(RegExp(r'[,;:]+\.$'), '.');
        // The Paschaltide alleluias, as this missal marks them: the book
        // prints a Common for the year.
        final paschal = RegExp(r'\s*⦅[^⦆]*⦆$').firstMatch(own[i].text);
        if (paschal != null && !t.contains('⦅')) t = '$t${paschal[0]}';
        if (_prayerParts.contains(part)) {
          t = t.replaceFirst(RegExp(r'[,;:]?$'), '');
          if (!t.endsWith('.')) t = '$t.';
        }
        block.lines[i] = Line(own[i].kind, t);
      }
      block.source = source;
      result.filled.add(key);
      final changes = [for (final m in mended) ...m.changes];
      if (changes.isNotEmpty) result.mended.add('$key: ${changes.join('; ')}');
      result.compared.add(
        '$key (p. ${found.pair.page}, words ${same.toStringAsFixed(2)})\n'
        '  book: ${ownSpoken.map((i) => block.lines[i].text).join(' | ')}\n'
        '  ours:     $ownText',
      );
    }
  }
  return result;
}

/// The books read and paired, with the words used to mend them.
class GermanMissals {
  GermanMissals(this.read, this.unsplit, this.known, this.latinWords);

  final List<(MissalBook, List<Pair>)> read;

  /// Each book's parts before its prayers are divided, for a prayer whose
  /// conclusion the OCR lost.
  final List<List<Pair>> unsplit;
  final Map<String, int> known;
  final Set<String> latinWords;

  static Map<String, int> wordsIn(List<Pair> pairs) {
    final out = <String, int>{};
    for (final w in pairs.expand((p) => wordsOf(p.german))) {
      final g = germanWord(w);
      out[g] = (out[g] ?? 0) + 1;
    }
    return out;
  }
}

/// Reads the [books] (folder, book); [bible]: a folder of USFM German, whose
/// words (with those already in [german]) are the trusted ones.
GermanMissals readGermanMissals(
  List<(String, MissalBook)> books,
  String bible,
  Map<String, ProperFile> latin,
  Map<String, ProperFile> german, {
  String? ownNote,
}) {
  final latinWords = <String>{};
  final known = <String, int>{for (final w in germanWords) w: 1};
  void count(String t) {
    // A blessing's cross inside a word ("seg ✠ nen", "heili ✠ ge") counts
    // the whole word: its pieces as words would pass the scans' "ge: währe".
    t = t.replaceAllMapped(
      RegExp(r'(\p{Ll}) ✠ (\p{Ll})', unicode: true),
      (m) => '${m[1]}${m[2]}',
    );
    for (final w in wordsOf(t)) {
      // A reference's "Ps ibid., 4" is the Latin's: taken as German, it
      // cuts the scans' columns wrongly ("HeiligPs thum").
      if (w == 'ibid') continue;
      final g = germanWord(w);
      known[g] = (known[g] ?? 0) + 1;
    }
  }

  for (final b in latin.values.expand((f) => f.sections.values)) {
    for (final l in b.lines) {
      latinWords.addAll(wordsOf(l.text).map(latinWord));
    }
  }
  for (final MapEntry(key: id, value: f) in german.entries) {
    for (final MapEntry(key: name, value: b) in f.sections.entries) {
      // Our ceremonies' rubrics quote Latin ("Pange, lingua"): no German
      // words. DO's German ceremonies count.
      if (holyWeekSections.contains('$id [$name]') ||
          (name == 'Prelude' && b.source != null && b.source == ownNote)) {
        continue;
      }
      b.lines.map((l) => l.text).forEach(count);
    }
  }
  for (final f in Directory(bible).listSync().whereType<File>()) {
    if (f.path.endsWith('.usfm')) {
      count(f.readAsStringSync().replaceAll(RegExp(r'\\w+'), ' '));
    }
  }
  final unsplit = [
    for (final (folder, missal) in books)
      pairParts(
        readBook(folder, missal, latinWords, known.keys.toSet()),
        missal,
      ),
  ];
  return GermanMissals(
    [
      for (final (i, (_, missal)) in books.indexed)
        (missal, splitPrayers(unsplit[i])),
    ],
    unsplit,
    known,
    latinWords,
  );
}

/// [fillFromGermanMissal] for the [books], in their order. First each book
/// as it reads; then, for what is left, each with the others as witnesses of
/// its damaged words and of what is a word at all.
List<(MissalBook, GermanMissalResult)> readAndFillGermanMissals(
  List<(String, MissalBook)> books,
  String bible,
  Map<String, ProperFile> latin,
  Map<String, ProperFile> german,
  String ownNote,
) {
  final books0 = readGermanMissals(
    books,
    bible,
    latin,
    german,
    ownNote: ownNote,
  );
  final read = books0.read;
  final known = books0.known;
  final latinWords = books0.latinWords;
  Map<String, int> wordsIn(List<Pair> pairs) => GermanMissals.wordsIn(pairs);
  final results = [
    for (final (missal, pairs) in read)
      (
        missal,
        fillFromGermanMissal(
          pairs,
          latin,
          german,
          GermanRepair(known, book: wordsIn(pairs)),
          latinWords,
          ownNote,
          missal.source,
        ),
      ),
  ];
  final allWords = wordsIn([for (final (_, p) in read) ...p]);
  for (final (i, (missal, pairs)) in read.indexed) {
    final second = fillFromGermanMissal(
      pairs,
      latin,
      german,
      GermanRepair(known, book: allWords),
      latinWords,
      ownNote,
      missal.source,
      witnesses: [
        for (final (j, (_, other)) in read.indexed)
          if (j != i) ...other,
      ],
    );
    results[i].$2
      ..filled.addAll(second.filled)
      ..mended.addAll(second.mended)
      ..compared.addAll(second.compared)
      ..witnessed.addAll(second.witnessed)
      ..usedFixes.addAll(second.usedFixes)
      ..held.clear()
      ..held.addAll(second.held);
  }
  return results;
}

/// The corrections read by eye that [r] did not use (a text that changed).
List<String> unusedGermanMissalFixes(Iterable<GermanMissalResult> results) => [
  for (final (from, _) in _readByEye)
    if (!results.any((r) => r.usedFixes.contains(from))) from,
];

/// What the old missals print for a section: the German of its Latin in each
/// book, mended as far as it can be, even if too damaged to show. To vouch
/// for a translation, not to replace it.
class MissalWitnesses {
  MissalWitnesses(this.books, this.latin) {
    for (final (_, pairs) in books.read) {
      for (final p in pairs) {
        if (p.latin.isNotEmpty) _letters[p] = missalLetters(p.latin);
      }
    }
    for (final p in books.unsplit.expand((u) => u)) {
      if (p.latin.isNotEmpty) _letters[p] = missalLetters(p.latin);
    }
    _repair = GermanRepair(
      books.known,
      book: GermanMissals.wordsIn([for (final (_, p) in books.read) ...p]),
    );
  }

  final GermanMissals books;
  final Map<String, ProperFile> latin;
  final _letters = <Pair, String>{};
  late final GermanRepair _repair;
  final _mended = <String, String>{};

  String mended(String raw) => _mended.putIfAbsent(
    raw,
    () => mendGerman(raw, _repair, books.latinWords).text,
  );

  /// The part a section is, or null.
  Part? partOf(String section) => _partOf(section);

  /// Each book's text of [id] [section], whose Latin is [letters] (see
  /// [missalLetters]): (book, page, German). A book with Latin answers by it;
  /// one without, by the Mass its readings name.
  List<(String, int, String)> find(
    String id,
    String section,
    String letters,
    int oursLength,
  ) {
    final part = _partOf(section);
    if (part == null) return const [];
    bool sameKind(Pair p) =>
        p.part == part || part == Part.gradual && p.part == Part.tract;
    final out = <(String, int, String)>[];
    for (final (i, (missal, pairs)) in books.read.indexed) {
      if (missal.germanOnly) {
        final mass = _massOf(latin[id]);
        if (mass == null) continue;
        final here = [
          for (final p in pairs)
            if (p.mass != null && p.part == part && _sameMass(mass, p.mass!)) p,
        ];
        if (here.length == 1) {
          out.add((missal.source, here.first.page, here.first.german));
        }
        continue;
      }
      Pair? best;
      var score = 0.0;
      void look(Iterable<Pair> among) {
        for (final p in among) {
          final l = _letters[p];
          if (l == null || !sameKind(p)) continue;
          if (l.length > 3 * letters.length + 200) continue;
          if (p.german.length > 3 * oursLength + 200) continue;
          final c = _cover(letters, l);
          if (c > score) {
            score = c;
            best = p;
          }
        }
      }

      look(pairs);
      if (score < 0.6) look(books.unsplit[i]);
      if (best case final p? when score >= 0.6) {
        out.add((missal.source, p.page, p.german));
      }
    }
    return out;
  }
}
