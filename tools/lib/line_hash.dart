/// A line named without its text: the hash of its words, the same whether DO
/// writes it or the app stores it. For the excluded texts (`data/excluded/`)
/// and the fixes keyed by a line no longer to be quoted (`ordo_import.dart`).
library;

import 'dart:convert';

/// A line's words, for [lineHash]: lower case, without accents, markup
/// (parentheses, ⟦inline rubrics⟧, ⦅…⦆), the alleluias and one-letter
/// words, so a line hashes alike as DO writes it and as the app stores it.
String lineWords(String text) {
  const plain = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ñ': 'n',
    'ç': 'c',
    'æ': 'ae',
    'ǽ': 'ae',
    'œ': 'oe',
    'ý': 'y',
  };
  final s = text
      .toLowerCase()
      .replaceAll(RegExp(r'\([^)]*\)|⟦[^⟧]*⟧|⦅[^⦆]*⦆'), ' ')
      .split('')
      .map((c) => plain[c] ?? c)
      .join()
      .replaceAll(RegExp(r'[^a-z]+'), ' ');
  return [
    for (final w in s.split(' '))
      if (w.length > 1 && w != 'aleluya' && w != 'alleluia') w,
  ].join(' ');
}

/// [lineWords] hashed (64-bit FNV-1a over its UTF-8, 16 hex digits): how an
/// excluded line is named without its text.
String lineHash(String text) {
  var h = 0xcbf29ce484222325;
  for (final b in utf8.encode(lineWords(text))) {
    h ^= b;
    h *= 0x100000001b3;
  }
  return BigInt.from(h).toUnsigned(64).toRadixString(16).padLeft(16, '0');
}
