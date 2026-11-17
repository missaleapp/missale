/// Automatic repair of an OCR'd translation, word by word, against a
/// vocabulary of words known to be right (from trusted texts). A repaired
/// text is used only if every word is then known; each change is recorded
/// so a person can look over them.
library;

/// What [repairOcr] did: the text, and the changes ("RANT → Grant").
class Repair {
  Repair(this.text, this.changes);
  final String text;
  final List<String> changes;
}

final _token = RegExp(r"[A-Za-zÀ-ÿ’']+|[0-9@#$%&*|]+");

/// Words the language has as single letters.
const _letterWords = {'a', 'i', 'o'};

/// Repairs the unknown words of [text]; null if some cannot be repaired.
/// [known] tells a word that may stand (any trusted source); [frequency]
/// counts a word in trusted texts. Only words seen at least twice there are
/// used as repairs, so another OCR's misreadings never become one.
Repair? repairOcr(
  String text,
  bool Function(String word) known,
  int Function(String word) frequency,
) {
  bool target(String w) =>
      frequency(w) >= 2 && !RegExp(r'^[ivxlcdm]+$').hasMatch(w); // not "lii"
  // Digits read for letters inside a word ("It 1s", "1o, I have", "5t.
  // John"): 1 for i or l, 0 for o, 5 for S, if that makes a known word.
  final digitChanges = <String>[];
  text = text.replaceAllMapped(
    RegExp(r'\b[A-Za-z]*[015][A-Za-z015]*[A-Za-z][A-Za-z015]*\b'),
    (m) {
      final w = m[0]!;
      for (final (one, five) in const [('i', 'S'), ('l', 'S')]) {
        final c = w
            .replaceAll('1', one)
            .replaceAll('0', 'o')
            .replaceAll('5', five);
        if (target(c.toLowerCase())) {
          digitChanges.add('$w → $c');
          return c;
        }
      }
      return w;
    },
  );
  final tokens = [for (final m in _token.allMatches(text)) m];
  final out = StringBuffer();
  final changes = [...digitChanges];
  var pos = 0;
  for (var i = 0; i < tokens.length; i++) {
    final m = tokens[i];
    final word = m[0]!;
    String? fix;
    var start = m.start;
    // 0. A text does not begin in lower case: its large initial was lost
    //    ("ost merciful", "ay the offering"), even if what is left is a word;
    //    nor with a word no trusted text has, though both OCRs read it so
    //    ("Oved" for "Moved").
    if (i == 0 &&
        m.start == 0 &&
        (RegExp('^[a-z]').hasMatch(word) ||
            word.length >= 3 && frequency(_plain(word)) == 0)) {
      final w = _plain(word);
      final options = [
        for (final c in 'abcdefghijklmnopqrstuvwxyz'.split(''))
          if (target('$c$w')) '$c$w',
      ]..sort((a, b) => frequency(b).compareTo(frequency(a)));
      // Several words would fit ("ay": May, Day, Way...), or none ("a high
      // throne": a whole word, "Upon", was lost): the scan cannot say. A
      // word in capitals that no letter makes a word may be another misread
      // ("Ihe"): the rules below try it.
      final lower = RegExp('^[a-z]').hasMatch(word);
      if (word.length < 2 ||
          options.length > 1 &&
              frequency(options[0]) < 3 * frequency(options[1]) ||
          options.isEmpty && lower) {
        return null;
      }
      if (options.isNotEmpty) fix = _capitalized(options.first);
    }
    if (fix == null && _ok(word, m.start, known)) continue;
    // 1. Symbols and numbers left in a text.
    if (fix == null && RegExp(r'^[0-9@#$%&*|]+$').hasMatch(word)) fix = '';
    // 1b. An accent the English does not have ("à redemption").
    if (fix == null && RegExp('[À-ÿ]').hasMatch(word)) {
      final plain = _deaccent(word);
      if (plain != word && (target(plain.toLowerCase()) || plain == 'a')) {
        fix = plain;
      }
    }
    // 2. A word in capitals: its lost initial ("RANT" → "Grant"), or a
    //    stray from the other column ("II", "JV", "XD").
    if (fix == null && RegExp(r'^[A-Z]{2,}$').hasMatch(word)) {
      final w = word.toLowerCase();
      final options = [
        for (final c in 'abcdefghijklmnopqrstuvwxyz'.split(''))
          if (target('$c$w')) '$c$w',
      ]..sort((a, b) => frequency(b).compareTo(frequency(a)));
      fix = options.isNotEmpty
          ? _capitalized(options.first)
          : w.length >= 3 && target(w)
          ? _capitalized(w)
          : '';
    }
    // 3. A word split by debris ("o norable"): join it with the fragment
    //    before it, allowing one letter's difference ("honorable").
    if (fix == null && i > 0) {
      final prev = tokens[i - 1];
      final fragment = prev[0]!;
      if (prev.start >= pos &&
          fragment.length <= 2 &&
          RegExp(r'^[a-z]+$').hasMatch(fragment) &&
          RegExp(r'^\s+$').hasMatch(text.substring(prev.end, m.start))) {
        final joined = _best('$fragment$word', target, frequency);
        if (joined != null) {
          fix = joined;
          start = prev.start;
        }
      }
    }
    // 3b. A capital T read as I ("Ihe", "'Ihee"), before splitting "I he".
    if (fix == null) {
      final t = RegExp(r"^(['’]*)I([a-z]+)$").firstMatch(word);
      if (t != null && target('t${t[2]}')) fix = '${t[1]}T${t[2]}';
    }
    // 4. Two words run together ("ourPrayer", "Ilove", "wasa"): split where
    //    both sides are common English words ("I" and "a" count, Latin
    //    fragments such as "ex" do not).
    if (fix == null) {
      final w = _plain(word);
      bool common(String s) =>
          s == 'i' || s == 'a' || (s.length >= 2 && frequency(s) >= 20);
      for (var k = 1; k < w.length && fix == null; k++) {
        final a = w.substring(0, k), b = w.substring(k);
        // "I" only from a capital I ("Ilove"), "a" only at the end ("wasa").
        if (a == 'i' && !word.startsWith('I')) continue;
        if (a == 'a' || b == 'i') continue;
        if (common(a) && common(b) && !const {'ex', 'et', 'in'}.contains(a)) {
          final left = a == 'i' ? 'I' : _caseLike(word, a);
          final right = RegExp(r'[A-Z]').hasMatch(word.substring(k))
              ? _capitalized(b)
              : b;
          fix = '$left $right';
        }
      }
    }
    // 5. One letter misread, missing or extra ("Cbrist", "golng"; "anc",
    //    "Gop"); in a two-letter word only a missing one ("nd", "Hy"), as
    //    too many repairs would fit it otherwise.
    //    Not the first word of a text: its initial may have lost two letters
    //    ("Lled" for "Filled").
    if (fix == null && word.length >= 2 && m.start > 0) {
      fix = _best(word, target, frequency, insertOnly: word.length == 2);
    }
    // 6. A single stray letter.
    if (fix == null &&
        word.length == 1 &&
        !_letterWords.contains(word.toLowerCase())) {
      fix = '';
    }
    if (fix == null) return null;
    out.write(text.substring(pos, start));
    out.write(fix);
    pos = m.end;
    changes.add(
      '${text.substring(start, m.end)} → ${fix.isEmpty ? '(removed)' : fix}',
    );
  }
  out.write(text.substring(pos));
  return Repair(_tidySpaces(out.toString()), changes);
}

String _tidySpaces(String s) => s
    .replaceAllMapped(RegExp(r'\s+([,.;:!?])'), (m) => m[1]!)
    .replaceAll(RegExp(r'\s{2,}'), ' ')
    .trim();

bool _ok(String word, int start, bool Function(String) known) {
  if (RegExp(r'^[0-9@#$%&*|]+$').hasMatch(word)) return false;
  // A word in capitals inside a text is debris (see unknownWords).
  if (start > 0 && RegExp(r'^[A-Z]{2,}$').hasMatch(word)) return false;
  return known(_plain(word));
}

String _plain(String w) =>
    w.toLowerCase().replaceAll('’', "'").replaceAll(RegExp(r"^'+|'+$"), '');

String _capitalized(String w) => w[0].toUpperCase() + w.substring(1);

/// The most frequent known word within one edit of [word] (or one of the
/// OCR's usual two-letter confusions), in [word]'s case; null if none.
String? _best(
  String word,
  bool Function(String) known,
  int Function(String) frequency, {
  bool insertOnly = false,
}) {
  final w = _plain(word);
  if (w.length < 2) return null;
  if (known(w)) return _caseLike(word, w);
  const letters = 'abcdefghijklmnopqrstuvwxyz';
  final candidates = <String>{
    for (var i = 0; i <= w.length; i++) ...[
      // Deleting a letter only in long words: in short ones it turns real or
      // cut-off words into common ones ("lone" → "one", "forc" → "for").
      if (i < w.length && w.length >= 6)
        w.substring(0, i) + w.substring(i + 1), // deletion
      for (final c in letters.split('')) ...[
        w.substring(0, i) + c + w.substring(i), // insertion
        if (i < w.length && !insertOnly)
          w.substring(0, i) + c + w.substring(i + 1), // change
      ],
      if (i + 1 < w.length && !insertOnly) // two letters swapped
        w.substring(0, i) + w[i + 1] + w[i] + w.substring(i + 2),
    ],
    // The OCR's usual confusions of two letters for one, and back.
    for (final (a, b) in const [
      ('rn', 'm'),
      ('cl', 'd'),
      ('li', 'h'),
      ('vv', 'w'),
      ('ii', 'u'),
      ('ni', 'm'),
    ])
      if (!insertOnly) ...[w.replaceAll(a, b), w.replaceAll(b, a)],
  }..remove(w);
  final found = [
    for (final c in candidates)
      if (c.length > 1 && known(c)) c,
  ];
  if (found.isEmpty) return null;
  found.sort((a, b) => frequency(b).compareTo(frequency(a)));
  // Only a clear winner: several plausible words ("tast": hast, last,
  // taste...) mean the scan cannot tell which it was.
  if (found.length > 1 && frequency(found.first) < 3 * frequency(found[1])) {
    return null;
  }
  return _caseLike(word, found.first);
}

/// [w] in the case of [model]: capitalized if it was, else lower case.
String _caseLike(String model, String w) =>
    RegExp(r"^['’]*[A-Z]").hasMatch(model) ? _capitalized(w) : w;

String _deaccent(String w) {
  const plain = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ä': 'a',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
  };
  return w.split('').map((c) => plain[c] ?? c).join();
}
