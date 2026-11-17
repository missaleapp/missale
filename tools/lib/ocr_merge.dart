/// Two OCRs of the same book, merged: where our scan misread a word, the
/// other OCR's reading of that place is taken if it is a known word. Both
/// read the same printed text, and rarely fail on the same word, so what
/// comes out is the book's text, not another translation's.
library;

import 'missal_check.dart';

/// What [mergeReadings] did: the text, and each word taken ("Gop → God").
class Merge {
  Merge(this.text, this.changes);
  final String text;
  final List<String> changes;
}

final _word = RegExp(r"[A-Za-z]+(?:['’][A-Za-z]+)?");

/// [text] with its unknown words (by [known]) replaced by [other]'s
/// reading of the same place, if [trusted] (known from trusted texts, not
/// only from [other] itself); null if [other] does not have the text, or
/// has no known reading for one of them. A place where our words are all
/// known is left as it is: there the other OCR may be the one in error.
Merge? mergeReadings(
  String text,
  ReferenceBook other,
  bool Function(String word) known,
  bool Function(String word) trusted,
) {
  final c = compareText(text, other, minAgreement: 0.7, leading: true);
  if (c == null) return null;
  final spans = _word.allMatches(text).toList();
  String key(String w) => w.toLowerCase().replaceAll('’', "'");
  bool isKnown(String w) => known(key(w));
  bool isTrusted(String w) => trusted(key(w));
  final out = StringBuffer();
  final changes = <String>[];
  var pos = 0;
  for (final d in c.differences) {
    if (d.ours.isEmpty || d.ours.every(isKnown)) {
      // A lost initial: our text opens in lower case ("ost merciful").
      if (!(d.at == 0 &&
          d.ours.isNotEmpty &&
          RegExp('^[a-z]').hasMatch(d.ours.first))) {
        continue;
      }
    }
    final theirs = d.theirs;
    // Their reading must be words, about as many as ours, all known.
    if (theirs.isEmpty ||
        theirs.length > d.ours.length + 1 ||
        !theirs.every(isTrusted)) {
      return null;
    }
    final from = spans[d.at].start, to = spans[d.at + d.ours.length - 1].end;
    out.write(text.substring(pos, from));
    // In our text's case at its start ("Most"), else as they read it.
    // Their small capitals in ordinary case ("MOST" → "Most").
    var reading = [
      for (final w in theirs)
        RegExp(r'^[A-Z]{2,}$').hasMatch(w)
            ? w[0] + w.substring(1).toLowerCase()
            : w,
    ].join(' ');
    if (d.at == 0) reading = reading[0].toUpperCase() + reading.substring(1);
    out.write(reading);
    pos = to;
    changes.add('${text.substring(from, to)} → $reading');
  }
  if (changes.isEmpty) return null;
  out.write(text.substring(pos));
  return Merge(out.toString(), changes);
}
