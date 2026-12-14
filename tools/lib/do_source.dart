/// The Divinum Officium (DO) source tree: `web/www/missa/<Language>/`, with
/// this missal's own texts laid over it.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

import 'languages.dart';

/// This missal's own texts in DO's format, laid out as DO's `web/www`
/// (`missa/Deutsch/Ordo/Prayers.txt`): where DO lacks a file it is used
/// whole; where DO has it, each of its `[Section]`s replaces DO's section of
/// that name (DO's German Prayers have some prayers in English). The
/// importers set it from their own location; relative to `tools/` by
/// default.
var ownDoDir = p.join('data', 'do');

/// The text of [relative] (a path under DO's `web/www`, e.g.
/// `missa/Deutsch/Ordo/Prayers.txt`) in [wwwDir], with this missal's own
/// file laid over it ([ownDoDir]); null when neither exists.
String? readDo(String wwwDir, String relative) {
  final doFile = File(p.join(wwwDir, relative));
  final own = File(p.join(ownDoDir, relative));
  final base = doFile.existsSync()
      ? _fixSource(
          relative,
          // "¶" marks where the Office may cut a Gospel (DO's own engine
          // removes it): no mark of the Mass.
          composeAccents(
            doFile.readAsStringSync(),
          ).replaceAll(RegExp(r' ?¶ ?'), ' '),
        )
      : null;
  if (!own.existsSync()) return base;
  final mine = own.readAsStringSync();
  // A file without sections (the Ordinary's `Ordo.txt`) replaces DO's whole:
  // the French Ordinary, translated for this missal.
  final sectioned = mine
      .split(RegExp(r'\r?\n'))
      .any((l) => _header.hasMatch(l));
  return base == null || !sectioned ? mine : overlaySections(base, mine);
}

/// Holy Tuesday's and Wednesday's Passions: before their last verses DO
/// repeats the Munda cor (said there before 1955) and then
/// `(sed rubrica 1955 aut rubrica 1960 hæc versus omittuntur)`, meant to
/// drop it; but `omittuntur` removes back to the last condition, the whole
/// Passion with it (in DO's own engine too), leaving only the last verses.
/// The 1955 Ordo reads the Passion through: the repeated Munda cor and its
/// condition are taken out, in every language.
final _passionMundaCor = RegExp(
  r'\r?\n_\r?\n(?:(?!\().*\r?\n)*?_\r?\n'
  r'\(sed rubrica 1955 aut rubrica 1960 h(?:æ|ae)c versus omittuntur\)\r?\n',
);

/// A condition DO writes at the end of a line ("… Jerosólymam. (deinde
/// dicuntur)"; Wednesday's Luke 22:1-38 closed by its own `(sed … hæc versus
/// omittuntur)`): DO's engine reads conditions only at a line's start, so
/// it would be shown as text; on a line of its own it acts.
final _trailingCondition = RegExp(
  r'[ \t]+(\((?:sed|deinde)\b[^()\r\n]*\))[ \t]*(?=\r?\n)',
);

/// Other fixes to these two files, by language: the citation of the 1955
/// Passion (DO's Portuguese gives the older one), and DO's French, which
/// has the Passion from Mark 14:1 on one line, without the 1955 cut.
const _passionFixes = {
  'Portugues/Tempora/Quad6-2.txt': [
    ('!Mc 14:1-72; 15:1-46\n', '!Mc 14:32-72; 15:1-46\n'),
  ],
};
final _frenchMark = RegExp(
  r'En ce temps-là : c’était la Pâque[^\n]*?'
  r'(Ils arrivent en un domaine appelé Gethsémani)',
);

String _fixSource(String relative, String text) {
  if (!RegExp(r'[/\\]Tempora[/\\]Quad6-[23]\.txt$').hasMatch(relative)) {
    return text;
  }
  var fixed = text.replaceFirst(_passionMundaCor, '\n');
  if (fixed == text) {
    stderr.writeln(
      'warning: the Passion fix no longer finds its text: $relative',
    );
  }
  fixed = fixed.replaceAllMapped(_trailingCondition, (m) => '\n${m[1]}');
  final path = relative.replaceAll(r'\', '/');
  for (final MapEntry(:key, :value) in _passionFixes.entries) {
    if (!path.endsWith(key)) continue;
    for (final (from, to) in value) {
      final crlf = fixed.contains('\r\n');
      final f = crlf ? from.replaceAll('\n', '\r\n') : from;
      if (!fixed.contains(f)) {
        stderr.writeln(
          'warning: a Passion fix no longer finds "$from" in $relative',
        );
      }
      fixed = fixed.replaceFirst(f, crlf ? to.replaceAll('\n', '\r\n') : to);
    }
  }
  if (path.endsWith('Francais/Tempora/Quad6-2.txt')) {
    if (!_frenchMark.hasMatch(fixed)) {
      stderr.writeln(
        'warning: the French Passion fix no longer finds its text',
      );
    }
    fixed = fixed.replaceFirstMapped(_frenchMark, (m) => m[1]!);
  }
  return fixed;
}

/// [s] with an acute accent written as its own character after a vowel
/// (a few in DO's Latin: "Do", U+0301, "mini") joined to it, as DO writes
/// the rest; œ with an accent has no single character and stays as it is.
String composeAccents(String s) =>
    s.replaceAllMapped(RegExp('([aeiouyAEIOUæ])\u0301'), (m) => _acute[m[1]!]!);

const _acute = {
  'a': 'á',
  'e': 'é',
  'i': 'í',
  'o': 'ó',
  'u': 'ú',
  'y': 'ý',
  'A': 'Á',
  'E': 'É',
  'I': 'Í',
  'O': 'Ó',
  'U': 'Ú',
  'æ': 'ǽ',
};

/// Whether [relative] exists in DO or among this missal's own files.
bool existsDo(String wwwDir, String relative) =>
    File(p.join(wwwDir, relative)).existsSync() ||
    File(p.join(ownDoDir, relative)).existsSync();

final _header = RegExp(r'^\[([^\]]+)\]');

/// [base] (a DO file of `[Section]`s) with each section of [own] in place
/// of [base]'s section of the same name; [own]'s other sections are added
/// at the end.
String overlaySections(String base, String own) {
  Map<String, List<String>> sections(String text) {
    final out = <String, List<String>>{};
    List<String>? current;
    for (final line in text.split(RegExp(r'\r?\n'))) {
      final h = _header.firstMatch(line);
      if (h != null) {
        current = out[h[1]!] = [line];
      } else {
        current?.add(line);
      }
    }
    return out;
  }

  final mine = sections(own);
  final used = <String>{};
  final out = <String>[];
  var skipping = false;
  for (final line in base.split(RegExp(r'\r?\n'))) {
    final h = _header.firstMatch(line);
    if (h != null) {
      final replacement = mine[h[1]!];
      skipping = replacement != null;
      if (replacement != null) {
        used.add(h[1]!);
        out
          ..addAll(replacement)
          ..add('');
        continue;
      }
    }
    if (!skipping) out.add(line);
  }
  for (final MapEntry(:key, :value) in mine.entries) {
    if (used.contains(key)) continue;
    out
      ..add('')
      ..addAll(value);
  }
  return out.join('\n');
}

/// Reads DO files from a checkout's `web/www/missa` directory.
class DoSource {
  DoSource(this.missaDir);

  final String missaDir;

  String _relative(String code, String path) =>
      p.join('missa', languageByCode(code).folder, path);

  /// The text of [path] (e.g. `Ordo/Ordo.txt`, `Tempora/Adv1-0.txt`) in
  /// the DO folder for the language [code] (with this missal's own texts,
  /// [readDo]).
  String read(String code, String path) =>
      readDo(p.dirname(missaDir), _relative(code, path)) ??
      (throw FileSystemException('not in DO', p.join(missaDir, path)));

  /// Whether [path] exists in the language [code], in DO or this missal's
  /// own texts.
  bool exists(String code, String path) =>
      existsDo(p.dirname(missaDir), _relative(code, path));
}
