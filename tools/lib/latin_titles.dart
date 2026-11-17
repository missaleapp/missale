/// The Latin titles of the readings ("Léctio Isaíæ Prophétæ", "Sequéntia ✠
/// sancti Evangélii secúndum Lucam") and a few labels, read into their
/// parts, for translations that leave them in Latin (`french.dart`,
/// `german.dart`). Matched without accents or case, as DO writes them
/// variously.
library;

/// A Latin reading title's parts. The names are the Latin words as
/// [plainLatin] writes them (`lucam`, `isaiae`, `romanos`).
sealed class LatinTitle {}

/// "Sequéntia / Inítium / Léctio sancti Evangélii secúndum …".
class GospelTitle extends LatinTitle {
  GospelTitle(this.evangelist, {required this.initium});
  final String evangelist;
  final bool initium;
}

/// "Léctio [prima|secunda] Epístolæ beáti … Apóstoli [ad …]".
class EpistleTitle extends LatinTitle {
  EpistleTitle(this.apostle, this.to, this.number);
  final String apostle;
  final String? to;

  /// 1 or 2 when the Latin says "prima"/"secunda", else null.
  final int? number;
}

/// "Léctio libri …" (the rest of the title: `sapientiae`, `regum`...).
class BookTitle extends LatinTitle {
  BookTitle(this.book);
  final String book;
}

/// "Léctio … Prophétæ".
class ProphetTitle extends LatinTitle {
  ProphetTitle(this.prophet);
  final String prophet;
}

/// "Léctio Actuum Apostolórum".
class ActsTitle extends LatinTitle {}

/// Another line, by its plain Latin (`oratio super populum`).
class LabelTitle extends LatinTitle {
  LabelTitle(this.label);
  final String label;
}

/// The parts of [line] if it is a Latin reading title; any other line is a
/// [LabelTitle] of its plain Latin, without a final stop.
LatinTitle parseLatinTitle(String line) {
  final key = plainLatin(line).replaceAll(RegExp(r'[.:]$'), '').trim();
  var m = RegExp(
    r'^(sequentia|initium|lectio) (✠ )*sancti evangel\w* secundum (\w+)$',
  ).firstMatch(key);
  if (m != null) return GospelTitle(m[3]!, initium: m[1] == 'initium');
  m = RegExp(
    r'^lectio( prima| secunda)? epistolae (beati|sancti) (\w+) apostoli'
    r'( ad (\w+))?$',
  ).firstMatch(key);
  m ??= RegExp(
    // "Lectio prima Sancti Pauli apostoli ad Thessalonicenses".
    r'^lectio( prima| secunda) (sancti) (pauli) apostoli( ad (\w+))$',
  ).firstMatch(key);
  if (m != null) {
    final number = switch (m[1]) {
      ' prima' => 1,
      ' secunda' => 2,
      _ => null,
    };
    return EpistleTitle(m[3]!, m[5], number);
  }
  m = RegExp(r'^lectio libri (.+)$').firstMatch(key);
  if (m != null) return BookTitle(m[1]!);
  m = RegExp(r'^lectio (\w+) prophetae$').firstMatch(key);
  if (m != null) return ProphetTitle(m[1]!);
  if (key == 'lectio actuum apostolorum') return ActsTitle();
  return LabelTitle(key);
}

/// Lower case, without accents or ligatures (æ → ae).
String plainLatin(String s) {
  const from = 'áéíóúýàèìòùâêîôûäëïöüÁÉÍÓÚÝ';
  const to = 'aeiouyaeiouaeiouaeiouAEIOUY';
  final b = StringBuffer();
  for (final c in s.split('')) {
    final i = from.indexOf(c);
    b.write(switch (c) {
      'æ' || 'ǽ' || 'Æ' => 'ae',
      'œ' || 'Œ' => 'oe',
      _ => i < 0 ? c : to[i],
    });
  }
  // A combining accent (œ has no accented character) dropped.
  return b
      .toString()
      .toLowerCase()
      .replaceAll(RegExp('[̀-ͯ]'), '')
      .replaceAll(RegExp(r'\s+'), ' ');
}
