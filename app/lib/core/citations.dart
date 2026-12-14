/// Biblical references as each language writes them. Divinum Officium writes
/// "Joann 6:3" in every language; the missals of the Latin countries, and the
/// Latin Missal itself, write chapter and verse with a comma, "Jo 6, 3",
/// verses of one chapter joined by a full stop ("Sl 32, 12.6"). English
/// keeps the colon.
library;

/// A chapter and verse ("6:3"), or a verse range after one.
final _chapterVerse = RegExp(r'(\d+):(\d+)');

/// A further verse of the same chapter after a reference ("6:3, 5" or
/// "6:3-4, 7-9"): joined by a full stop in the comma style.
final _moreVerses = RegExp(
  r'(\d+:\d+(?:[-–]\d+)?(?:\.\d+(?:[-–]\d+)?)*), ?(\d+(?:[-–]\d+)?)(?![\d:])',
);

/// [text] with its references written as [lang] writes them.
String citations(String text, String lang) {
  if (lang == 'en' || !text.contains(':')) return text;
  for (var before = ''; before != text;) {
    before = text;
    text = text.replaceAllMapped(_moreVerses, (m) => '${m[1]}.${m[2]}');
  }
  return text.replaceAllMapped(_chapterVerse, (m) => '${m[1]}, ${m[2]}');
}
