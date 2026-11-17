/// The Litany of the Saints as a score: DO's text of the 1962 litany
/// (`horas/Latin/Psalterium/Special/Preces.txt`, `[Litania]`) sung to the
/// tones of the Liber Usualis (1961, pp. 835–838; GregoBase 8756–8766, 8750),
/// as a singer reads the book: the Liber notates one invocation of each kind
/// and prints the rest as text, to be sung to the same tone.
///
/// Each invocation is recited on the reciting note; its last accent (DO
/// marks the accents) rises a step, the syllables after it fall; the
/// response (`ora pro nobis`, `libera nos, Domine`, `te rogamus, audi nos`)
/// is sung as the Liber notates it. The opening and closing Kyrie and the
/// Agnus Dei are the Liber's own notes.
library;

/// Latin syllables as the chant books divide them: a single consonant goes
/// with the next vowel; of a group, a first `l m n r` (not `mn`) or a
/// doubled consonant stays, the rest goes on (`san-cti`, `Ba-ptí-sta`,
/// `A-gnus`, `ter-ra`, `Mat-thǽ-e`); `x` stays (`ex-áu-di`). `ae`, `oe`,
/// `au` and `æ œ ǽ` are one vowel, `ë` begins a new one; `qu`, `ch`, `ph`,
/// `th` one consonant; `j` and `i` before a vowel at a word's start, a
/// consonant.
List<String> latinSyllables(String word) {
  const vowels = 'aeiouyáéíóúýæœǽëAEIOUYÁÉÍÓÚÝÆŒ';
  bool isVowel(int i) => vowels.contains(word[i]);
  // Units: vowels (with diphthongs) and consonants (with digraphs).
  final units = <(String, bool)>[];
  var i = 0;
  while (i < word.length) {
    final c = word[i], low = c.toLowerCase();
    final two = i + 1 < word.length ? low + word[i + 1].toLowerCase() : '';
    if (two == 'qu' || two == 'ch' || two == 'ph' || two == 'th') {
      units.add((word.substring(i, i + 2), false));
      i += 2;
    } else if (isVowel(i) &&
        !(low == 'i' && i == 0 && i + 1 < word.length && isVowel(i + 1))) {
      final next = i + 1 < word.length ? word[i + 1].toLowerCase() : '';
      final diphthong =
          (low == 'a' || low == 'á') && (next == 'e' || next == 'u') ||
          (low == 'o' || low == 'ó') && next == 'e';
      // `áu` but not `a-ú`; `ae` written apart in some names stays one.
      if (diphthong) {
        units.add((word.substring(i, i + 2), true));
        i += 2;
      } else {
        units.add((c, true));
        i++;
      }
    } else {
      units.add((c, false));
      i++;
    }
  }
  final vowelAt = [
    for (var k = 0; k < units.length; k++)
      if (units[k].$2) k,
  ];
  if (vowelAt.length < 2) return [word];
  final out = <String>[];
  var start = 0;
  for (var v = 0; v + 1 < vowelAt.length; v++) {
    final a = vowelAt[v], b = vowelAt[v + 1];
    final between = [for (var k = a + 1; k < b; k++) units[k].$1.toLowerCase()];
    // Where the next syllable starts.
    var cut = b - between.length;
    if (between.length == 1) {
      cut = between.single == 'x' ? b : a + 1;
    } else if (between.length > 1) {
      final first = between[0], second = between[1];
      final stays =
          ('lmnr'.contains(first) && first + second != 'mn') ||
          second.startsWith(first) ||
          first == 'x';
      cut = stays ? a + 2 : a + 1;
    }
    out.add([for (var k = start; k < cut; k++) units[k].$1].join());
    start = cut;
  }
  out.add([for (var k = start; k < units.length; k++) units[k].$1].join());
  return out;
}

/// The accented syllable of a word's [syllables]: the one DO marks; else
/// the first of two, or of a capitalised name DO leaves unmarked (`Agatha`),
/// else the one before last. Null for a word of one syllable.
int? accentOf(List<String> syllables) {
  final marked = syllables.indexWhere((s) => RegExp('[áéíóúýǽ]').hasMatch(s));
  if (marked >= 0) return marked;
  if (syllables.length < 2) return null;
  if (syllables.length == 2) return 0;
  return RegExp('^[AEIOU]').hasMatch(syllables.first)
      ? 0
      : syllables.length - 2;
}

/// GABC of [text]'s syllables, each given its pitch by [pitch] (the
/// syllable's index among all, and the count); the last word keeps its
/// punctuation.
String _sing(List<List<String>> words, String Function(int i, int n) pitch) {
  final n = words.fold(0, (s, w) => s + w.length);
  final out = StringBuffer();
  var i = 0;
  for (final w in words) {
    if (out.isNotEmpty) out.write(' ');
    for (final s in w) {
      out.write('$s(${pitch(i++, n)})');
    }
  }
  return out.toString();
}

List<List<String>> _words(String text) => [
  for (final w in text.trim().split(RegExp(r'\s+'))) latinSyllables(w),
];

/// The syllable index (among all of [words]) of the last word's accent, and
/// of its first syllable.
(int, int) _lastAccent(List<List<String>> words) {
  final before = words.take(words.length - 1).fold(0, (s, w) => s + w.length);
  final last = words.last;
  return (before + (accentOf(last.map(_plain).toList()) ?? 0), before);
}

String _plain(String s) => s.replaceAll(RegExp(r'[.,;:!?]'), '');

/// The invocation (before the response): recited on h, the last accent on
/// i, after it g ([kind] `ora`); or, before `parce`/`libera nos`, the two
/// syllables before the accent g and f, the accent h–i, after it i; or,
/// before `te rogamus`, the syllable before the accent g, the accent i–j,
/// after it j.
String _invocation(String text, String kind) {
  final words = _words(text);
  final (accent, _) = _lastAccent(words);
  return _sing(words, (i, n) {
    final last = i == n - 1;
    switch (kind) {
      case 'ora':
        if (i < accent) return 'h';
        if (i == accent) return last ? 'i.' : 'i';
        return last ? 'g.' : 'g';
      case 'libera':
        if (i == accent) return last ? 'hi.' : 'hi';
        if (i > accent) return last ? 'i.' : 'i';
        if (i == accent - 1) return 'f';
        if (i == accent - 2) return 'g';
        return 'h';
      default: // rogamus
        if (i == accent) return last ? 'ij.' : 'ij';
        if (i > accent) return last ? 'j.' : 'j';
        if (i == accent - 1) return 'g';
        return 'h';
    }
  });
}

/// The responses, as the Liber notates them: `ora pro nobis` (its last four
/// syllables f g h h, the ones before g), `parce nobis, Domine`,
/// `te rogamus, audi nos`.
String _response(String text, String kind) {
  final words = _words(text);
  return switch (kind) {
    'ora' => _sing(
      words,
      (i, n) => i < n - 4 ? 'g' : const ['f', 'g', 'h', 'h.'][i - (n - 4)],
    ),
    'libera' => _sing(
      words,
      (i, n) => const ['g', 'h', 'f', 'e', 'f', 'e', 'd.'][i.clamp(0, 6)],
    ),
    _ => _sing(
      words,
      (i, n) => const ['h', 'g', 'f', 'e', 'f', 'g', 'h.'][i.clamp(0, 6)],
    ),
  };
}

/// The responses the litany's invocations end with, and their tone.
const _responses = {
  'intercédite pro nobis.': 'ora',
  'oráte pro nobis.': 'ora',
  'ora pro nobis.': 'ora',
  'miserére nobis.': 'ora',
  'parce nobis, Dómine.': 'libera',
  'exáudi nos, Dómine.': 'libera',
  'líbera nos, Dómine.': 'libera',
  'te rogámus, audi nos.': 'rogamus',
};

/// The Liber's opening Kyrie (GregoBase 8756), Agnus Dei with the Christe
/// (8750) and closing Kyrie (8766).
const _opening = '''(c3) KY(h)ri(f)e,(f) e(f)lé(f)i(e)son.(f.) (::)
Chri(h)ste,(f) e(f)lé(f)i(e)son.(f.) (::)
Ký(h)ri(f)e,(f) e(f)lé(f)i(e)son.(f.) (::)
Chri(h)ste,(gh) au(f)di(g) nos.(h.) (::)
Chri(h)ste,(g) ex(h)áu(f)di(g) nos.(h.) (::)''';
const _agnus =
    '''A(h)gnus(h) De(hi)i,(i.) (,) qui(i) tol(i)lis(i) pec(h)cá(i)ta(gxg) mun(h)di,(i.) (,) par(h)ce(i) no(j)bis,(h) Dó(i)mi(h)ne.(h.) (::)
A(h)gnus(h) De(hi)i,(i.) (,) qui(i) tol(i)lis(i) pec(h)cá(i)ta(gxg) mun(h)di,(i.) (,) ex(h)áu(i)di(j) nos,(h) Dó(i)mi(h)ne.(h.) (::)
A(h)gnus(h) De(hi)i,(i.) (,) qui(i) tol(i)lis(i) pec(h)cá(i)ta(gxg) mun(h)di,(i.) (,) mi(h)se(i)ré(j)re(h) no(i)bis.(h.) (::)
Chri(i)ste,(hi) au(gxg)di(h) nos.(i.) (::)
Chri(i)ste,(h) ex(i)áu(gxg)di(h) nos.(i.) (::)
Ký(h)ri(f)e,(f) e(f)lé(f)i(e)son.(f.) (::)
Chri(h)ste,(f) e(f)lé(f)i(e)son.(f.) (::)
Ký(f)ri(e)e,(df) e(gxge)lé(f)i(e)son.(evDC.) (::)''';

/// The litany's GABC body from DO's `[Litania]` section: its invocations
/// between the opening Kyrie and the Agnus Dei, each sung to its tone.
/// Throws if a line ends with no known response.
String litanyGabc(String section) {
  final lines = [
    for (final l in section.split('\n'))
      l.replaceAll(RegExp(r'\s+'), ' ').trim(),
  ];
  final from = lines.indexWhere((l) => l.startsWith('Pater de cælis'));
  final to = lines.indexWhere((l) => l.startsWith('Agnus Dei'));
  final out = StringBuffer(_opening);
  for (final l in lines.sublist(from, to)) {
    if (l.isEmpty || l == '_') continue;
    final r = _responses.keys.where(l.endsWith).firstOrNull;
    if (r == null) throw FormatException('no response in "$l"');
    final kind = _responses[r]!;
    final invocation = l.substring(0, l.length - r.length).trim();
    out.write(
      '\n${_invocation(invocation, kind)} (,) ${_response(r, kind)} (::)',
    );
  }
  out.write('\n$_agnus');
  return out.toString();
}
