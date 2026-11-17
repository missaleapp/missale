/// Checks the texts taken from a scanned missal against other books: a
/// second OCR of the same book, or another translation. Each text is found
/// in the other book by its word triples, aligned word by word (longest
/// common subsequence), and every place where they part is listed. Words
/// in the wrong order and debris pass the vocabulary check of
/// `missal_fill.dart`, since every word is real English; this finds them.
library;

/// The words of [text] as compared: letters, with an inner apostrophe.
final _word = RegExp(r"[A-Za-z]+(?:['’][A-Za-z]+)?");

List<String> checkWords(String text) => [
  for (final m in _word.allMatches(text)) m[0]!,
];

String _key(String w) => w.toLowerCase().replaceAll('’', "'");

/// A book to check against, as one run of words.
class ReferenceBook {
  /// [pages] in order. Lines without a lower-case letter (running heads,
  /// page numbers) are dropped; a word broken at a line end is joined.
  /// [keep], if given, keeps only the words it accepts (a two-column OCR
  /// mixes the other language in).
  ReferenceBook(
    this.name,
    Iterable<String> pages, {
    bool Function(String key)? keep,
    this.spread = 1.0,
  }) {
    for (final page in pages) {
      final text = page
          .split('\n')
          .where((l) => RegExp('[a-z]').hasMatch(l))
          .join('\n')
          .replaceAllMapped(
            RegExp(r'([a-z])-\s*\n\s*([a-z])'),
            (m) => '${m[1]}${m[2]}',
          );
      for (final w in checkWords(text)) {
        if (keep == null || keep(_key(w))) words.add(w);
      }
    }
    for (var i = 0; i + 3 <= words.length; i++) {
      (_index[_triple(words, i)] ??= []).add(i);
    }
  }

  final String name;

  /// How much longer a passage is here than in the checked text (a
  /// two-column OCR keeps stray words of the other column).
  final double spread;

  final words = <String>[];
  final _index = <String, List<int>>{};

  static String _triple(List<String> w, int i) =>
      '${_key(w[i])} ${_key(w[i + 1])} ${_key(w[i + 2])}';

  /// Where [text]'s words are in this book, or null if they are not.
  (int, int)? locate(List<String> text) {
    if (text.length < 6) return null;
    const band = 8;
    final votes = <int, int>{};
    var triples = 0;
    for (var i = 0; i + 3 <= text.length; i++) {
      triples++;
      for (final p in _index[_triple(text, i)] ?? const <int>[]) {
        final b = (p - i) ~/ band;
        votes[b] = (votes[b] ?? 0) + 1;
      }
    }
    int score(int b) => (votes[b - 1] ?? 0) + votes[b]! + (votes[b + 1] ?? 0);
    final best = votes.keys.fold<int?>(
      null,
      (a, b) => a == null || score(b) > score(a) ? b : a,
    );
    if (best == null || score(best) < 3 || score(best) < triples * 0.15) {
      return null;
    }
    final start = best * band - 2 * band;
    final end = best * band + band + (text.length * spread).ceil() + 2 * band;
    return (start.clamp(0, words.length), end.clamp(0, words.length));
  }
}

/// A place where the checked text and the other book part: the checked
/// text's words there and the other book's (either may be empty), with the
/// word before them for context.
class Difference {
  Difference(this.before, this.ours, this.theirs, this.at);
  final String before;
  final List<String> ours, theirs;

  /// Index of the first of [ours] (or where they would be) in the text.
  final int at;

  @override
  String toString() =>
      '${before.isEmpty ? '' : '$before '}«${_few(ours)}» → «${_few(theirs)}»';
}

/// A few words only: the other books are quoted to show a difference,
/// not reproduced.
String _few(List<String> w) =>
    w.length <= 6 ? w.join(' ') : '${w.take(6).join(' ')} …';

/// How a text compares with one book.
class Comparison {
  Comparison(this.book, this.matched, this.length, this.differences);
  final ReferenceBook book;
  final int matched, length;
  final List<Difference> differences;

  /// The share of the text's words the book has in the same order.
  double get agreement => length == 0 ? 0 : matched / length;
}

/// Compares [text] with [book]; null if the book does not have it (not
/// found, or too different: another translation of it, or another text).
Comparison? compareText(
  String text,
  ReferenceBook book, {
  double minAgreement = 0.6,
  bool leading = false,
}) {
  final ours = checkWords(text);
  final at = book.locate(ours);
  if (at == null) return null;
  final theirs = book.words.sublist(at.$1, at.$2);
  final pairs = _lcs(
    [for (final w in ours) _key(w)],
    [for (final w in theirs) _key(w)],
  );
  if (pairs.length < ours.length * minAgreement) return null;
  final differences = <Difference>[];
  var i = 0, j = -1;
  void add(int i1, int j0, int j1) {
    final o = ours.sublist(i, i1);
    final t = j0 < 0 ? <String>[] : theirs.sublist(j0, j1);
    if (o.isEmpty && t.isEmpty) return;
    differences.add(Difference(i > 0 ? ours[i - 1] : '', o, t, i));
  }

  for (final (pi, pj) in pairs) {
    // Before the first match the other book's words are not part of it,
    // unless [leading]: as many as ours there (a misread first word).
    add(pi, j < 0 ? (leading ? (pj - pi).clamp(0, pj) : -1) : j + 1, pj);
    i = pi + 1;
    j = pj;
  }
  add(ours.length, -1, 0);
  return Comparison(book, pairs.length, ours.length, differences);
}

/// The matched index pairs of a longest common subsequence of [a] and [b].
List<(int, int)> _lcs(List<String> a, List<String> b) {
  final n = a.length, m = b.length;
  final t = List.generate(n + 1, (_) => List.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      t[i][j] = a[i] == b[j]
          ? t[i + 1][j + 1] + 1
          : (t[i + 1][j] >= t[i][j + 1] ? t[i + 1][j] : t[i][j + 1]);
    }
  }
  final pairs = <(int, int)>[];
  var i = 0, j = 0;
  while (i < n && j < m) {
    if (a[i] == b[j]) {
      pairs.add((i++, j++));
    } else if (t[i + 1][j] >= t[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return pairs;
}

/// Words of ours in another place than in the other book: a word dropped
/// in one short difference and added in the next ("I not was" for "I was
/// not"). Small common words do not count, as they often differ anyway.
List<Difference> movedWords(Comparison c) {
  const minor = {'the', 'a', 'an', 'and', 'o', 'of', 'to', 'in', 'v', 'r'};
  bool short(Difference d) => d.ours.length <= 2 && d.theirs.length <= 2;
  Set<String> keys(List<String> w) => {
    for (final x in w)
      if (!minor.contains(_key(x))) _key(x),
  };
  final d = c.differences, moved = <Difference>[];
  for (var k = 0; k + 1 < d.length; k++) {
    final a = d[k], b = d[k + 1];
    if (!short(a) || !short(b) || b.at - a.at > 3) continue;
    if (keys(a.ours).intersection(keys(b.theirs)).isNotEmpty ||
        keys(a.theirs).intersection(keys(b.ours)).isNotEmpty) {
      moved.addAll([a, b]);
    }
  }
  return moved;
}
