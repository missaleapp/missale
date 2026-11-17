/// Divinum Officium's data files: `[Section]` blocks, conditional
/// directives such as `(sed rubrica 196)`, and `@File:Section:subs`
/// references. A port of DO's `DivinumOfficium/SetupString.pl`, restricted
/// to what the 1962 Missal needs.
///
/// Unlike DO, a translation is resolved on its own: a section (or a section
/// it references) missing in that language stays missing, so the app can
/// fall back openly instead of mixing languages silently.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

import 'do_source.dart';
import 'languages.dart';

/// The fixed context the conditions are evaluated in.
class DoContext {
  const DoContext();

  /// DO's name for the 1962 Missal (`rubrica 196`, `rubrica 1960` match it).
  String get version => 'Rubrics 1960 - 1960';

  /// Subjects of conditions (DO's `%subjects`). Day-dependent ones are
  /// unknown at import time and evaluate as empty; in the Mass files they
  /// only occur together with rubrics other than 1960, or in Office parts.
  String subject(String name) => switch (name) {
    'rubricis' || 'rubrica' || 'communi' => version,
    'ad' => 'missam',
    'missa' => '1',
    _ => '',
  };
}

// ---------------------------------------------------------------------------
// Conditions
// ---------------------------------------------------------------------------

const _stopwordWeights = {
  'sed': 1,
  'vero': 1,
  'atque': 2,
  'attamen': 3,
  'si': 0,
  'deinde': 1,
};
const _backscoped = {'sed', 'vero', 'atque', 'attamen'};

const _scope =
    r'(?:\bloco\s+(?:hu[ij]us\s+versus|horum\s+versuum)\b)?\s*'
    r'(?:\b(?:(?:dicitur|dicuntur)(?:\s+semper)?|(?:hic\s+versus\s+)?omittitur'
    r'|(?:hoc\s+versus\s+)?omittitur|(?:hæc\s+versus\s+)?omittuntur'
    r'|(?:hi\s+versus\s+)?omittuntur|(?:haec\s+versus\s+)?omittuntur)\b)?';

/// `(stopwords condition scope)`: groups 1 stopword, 2 condition, 3 scope.
const conditionalPattern =
    r'\(\s*((?:sed|vero|atque|attamen|si|deinde)\b)*(.*?)(' +
    _scope +
    r')?\s*\)';

final _conditionalLine = RegExp(
  r'^\s*' + conditionalPattern + r'\s*(.*)$',
  caseSensitive: false,
);

/// DO's predicates; an unknown predicate is a regex tested on the subject.
final _predicates = <String, bool Function(String)>{
  'tridentina': (s) => s.contains('Trident'),
  'monastica': (s) => s.contains('Monastic'),
  'innovata': (s) =>
      RegExp('2020 USA|NewCal', caseSensitive: false).hasMatch(s),
  'innovatis': (s) =>
      RegExp('2020 USA|NewCal', caseSensitive: false).hasMatch(s),
  'paschali': (s) => RegExp(
    'Paschæ|Ascensionis|Octava Pentecostes',
    caseSensitive: false,
  ).hasMatch(s),
  'post septuagesimam': (s) =>
      RegExp('Septua|Quadra|Passio', caseSensitive: false).hasMatch(s),
  'prima': (s) => s == '1',
  'secunda': (s) => s == '2',
  'tertia': (s) => s == '3',
  'longior': (s) => s == '1',
  'brevior': (s) => s == '2',
  'summorum pontificum': (s) => RegExp(r'194[2-9]|195[45]|196').hasMatch(s),
  'feriali': (s) => RegExp('feria|vigilia', caseSensitive: false).hasMatch(s),
};

const _subjects = {
  'rubricis',
  'rubrica',
  'tempore',
  'missa',
  'communi',
  'die',
  'feria',
  'commune',
  'votiva', //
  'officio', 'ad', 'mense', 'dioecesis', 'tonus', 'toni',
};

/// Evaluates a condition such as `rubrica 1955 aut rubrica 196` (DO's
/// `vero`): `aut` binds tighter than `et`; terms after `nisi` must be false.
bool vero(String condition, DoContext ctx) {
  final c = condition.trim();
  if (c.isEmpty) return true;
  alternatives:
  for (final alt in c.split(RegExp(r'\baut\b'))) {
    var negation = false;
    for (final part in _splitKeeping(alt, RegExp(r'\b(et|nisi)\b'))) {
      // As in DO, any part containing "et" or "nisi" is skipped, not only
      // the separators themselves.
      if (part.contains('nisi')) negation = true;
      if (RegExp('et|nisi').hasMatch(part)) continue;
      final term = part.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (term.isEmpty) continue;
      final words = term.split(' ');
      var subject = words.first;
      var predicate = words.skip(1).join(' ');
      if (predicate.isEmpty) (predicate, subject) = (subject, '');
      if (subject.isNotEmpty && !_subjects.contains(subject.toLowerCase())) {
        predicate = '$subject $predicate';
        subject = '';
      }
      if (subject.isEmpty) subject = 'tempore';
      final test =
          _predicates[predicate.toLowerCase()] ??
          (String s) => RegExp(predicate, caseSensitive: false).hasMatch(s);
      if (test(ctx.subject(subject.toLowerCase())) == negation) {
        continue alternatives;
      }
    }
    return true;
  }
  return false;
}

/// Splits [s] at [separator], keeping the separators' first group as items
/// (Perl's `split` with a capturing pattern).
List<String> _splitKeeping(String s, RegExp separator) {
  final out = <String>[];
  var i = 0;
  for (final m in separator.allMatches(s)) {
    out
      ..add(s.substring(i, m.start))
      ..add(m[1]!);
    i = m.end;
  }
  return out..add(s.substring(i));
}

enum _Scope { none, line, chunk, nest }

enum _State { notYet, affirmative, dummy }

final _blank = RegExp(r'^\s*_?\s*$');

/// Applies the conditional directives in [lines] (DO's
/// `process_conditional_lines`): a true condition can also remove what
/// precedes it (`sed` removes the previous line or chunk), and its scope
/// decides how far it reaches.
List<String> processConditionals(List<String> lines, DoContext ctx) {
  final output = <String>[];
  var stack = <(_State, _Scope)>[(_State.affirmative, _Scope.nest)];
  final offsets = <int>[-1];

  for (var line in lines) {
    final m = _conditionalLine.firstMatch(line);
    if (m != null) {
      final stopwords = (m[1] ?? '').toLowerCase();
      final scope = m[3] ?? '';
      final strength = stopwords
          .split(RegExp(r'\s+'))
          .fold(0, (s, w) => s + (_stopwordWeights[w] ?? 0));
      var result = vero(m[2] ?? '', ctx);
      final implicitBack = stopwords
          .split(RegExp(r'\s+'))
          .any(_backscoped.contains);
      final backscope =
          RegExp('versuum|omittuntur', caseSensitive: false).hasMatch(scope)
          ? _Scope.nest
          : RegExp('versus|omittitur', caseSensitive: false).hasMatch(scope)
          ? _Scope.chunk
          : !RegExp('semper', caseSensitive: false).hasMatch(scope) &&
                implicitBack
          ? _Scope.line
          : _Scope.none;
      var forwardscope =
          RegExp('omittitur|omittuntur', caseSensitive: false).hasMatch(scope)
          ? _Scope.none
          : RegExp('dicuntur', caseSensitive: false).hasMatch(scope)
          ? (backscope == _Scope.chunk ? _Scope.chunk : _Scope.nest)
          : (backscope == _Scope.chunk || backscope == _Scope.nest
                ? _Scope.chunk
                : _Scope.line);

      line = m[4] ?? '';
      final lastOffset = offsets.length - 1;
      if (stack.last.$1 == _State.affirmative || strength >= lastOffset) {
        if (strength >= lastOffset) {
          stack = [];
        } else if (strength >= lastOffset - (stack.length - 1)) {
          stack = stack.sublist(0, lastOffset - strength);
        }
        if (result) {
          final fence = lastOffset >= strength ? offsets[strength] : -1;
          switch (backscope) {
            case _Scope.line:
              if (output.length - 1 > fence) output.removeLast();
            case _Scope.chunk:
              while (output.length - 1 > fence &&
                  !_blank.hasMatch(output.last)) {
                output.removeLast();
              }
              while (output.length - 1 > fence &&
                  _blank.hasMatch(output.last)) {
                output.removeLast();
              }
            case _Scope.nest:
              output.length = fence + 1;
            case _Scope.none:
              break;
          }
        }
        if (forwardscope == _Scope.none) {
          forwardscope = _Scope.nest;
          result = true;
        }
        if (result) {
          for (var i = 0; i <= strength; i++) {
            if (i < offsets.length) {
              offsets[i] = output.length - 1;
            } else {
              offsets.add(output.length - 1);
            }
          }
        }
        while (strength < (offsets.length - 1) - (stack.length - 1) - 1) {
          stack.add((_State.dummy, forwardscope));
        }
        stack.add((result ? _State.affirmative : _State.notYet, forwardscope));
      }
      if (line.isEmpty) continue;
    }

    line = line.replaceFirst(RegExp('^~'), '');
    if (stack.last.$1 == _State.affirmative) output.add(line);

    while (stack.last.$2 == _Scope.line ||
        (stack.last.$2 == _Scope.chunk && _blank.hasMatch(line))) {
      do {
        stack.removeLast();
      } while (stack.isNotEmpty && stack.last.$1 == _State.dummy);
      if (stack.isEmpty) stack.add((_State.affirmative, _Scope.nest));
    }
  }
  return output;
}

// ---------------------------------------------------------------------------
// Files and references
// ---------------------------------------------------------------------------

/// `@File:Keyword:substitutions` (file and keyword optional).
final inclusionLine = RegExp(
  r'^\s*@([^\n:]+)?(?::([^\n:]+?))?[^\S\n\r]*(?::(.*))?$',
);

final _sectionHeader = RegExp(
  r'^\s*\[([\p{L}\p{N}_ #,:-]+)\](?:\s*' + conditionalPattern + r')?',
  unicode: true,
  caseSensitive: false,
);

/// A file's sections, in file order.
typedef Sections = Map<String, String>;

/// Reads and resolves DO files under a checkout's `web/www` directory.
class DoFiles {
  DoFiles(this.wwwDir, {this.context = const DoContext()});

  final String wwwDir;
  final DoContext context;
  final _parsed = <String, Sections?>{};
  final _resolved = <String, Sections?>{};

  /// The file `name` (e.g. `Tempora/Adv1-0`, `Commune/C4a`) in [lang],
  /// with conditions applied but references left as they are.
  Sections? raw(String lang, String name) =>
      _parsed.putIfAbsent('$lang|$name', () => _parse(lang, name));

  /// The file with whole-file inclusions merged and every `@` reference
  /// resolved, within [lang] only. Sections whose references cannot be
  /// resolved in [lang] are left out.
  Sections? resolved(String lang, String name) =>
      _resolved.putIfAbsent('$lang|$name', () => _resolve(lang, name));

  /// Resolves the references in [text] (lines of a section of [file]) in
  /// [lang]; null if one of them is missing in [lang].
  String? resolveText(
    String lang,
    String text, {
    required String file,
    required String section,
  }) {
    var current = text;
    for (var depth = 0; current.contains('@'); depth++) {
      if (depth > 6) return null; // DO's limit on nested references
      final out = <String>[];
      for (final line in current.split('\n')) {
        final m = inclusionLine.firstMatch(line);
        if (m == null || !line.trimLeft().startsWith('@')) {
          out.add(line);
          continue;
        }
        final included = _inclusion(lang, m[1] ?? file, m[2] ?? section, m[3]);
        if (included == null) return null;
        out.add(included.replaceFirst(RegExp(r'\n+$'), ''));
      }
      current = out.join('\n');
    }
    return current;
  }

  File? _locate(String lang, String name) {
    final folder = languageByCode(lang).folder;
    final missa = File(p.join(wwwDir, 'missa', folder, '$name.txt'));
    final horas = File(p.join(wwwDir, 'horas', folder, '$name.txt'));
    // In DO or among this missal's own files (a file DO lacks: readDo).
    bool exists(File f) => existsDo(wwwDir, p.relative(f.path, from: wwwDir));
    // The Mass uses the Commons of the Office (DO's setupstring_layers).
    if (RegExp(r'^Commune/C\d').hasMatch(name)) {
      return exists(horas) ? horas : null;
    }
    if (exists(missa)) return missa;
    return exists(horas) ? horas : null;
  }

  Sections? _parse(String lang, String name) {
    final file = _locate(lang, name);
    if (file == null) return null;
    final text = readDo(wwwDir, p.relative(file.path, from: wwwDir))!;
    final sections = <String, List<String>>{};
    var key = '__preamble';
    var use = true;
    for (final line in text.split(RegExp(r'\r?\n'))) {
      final h = line.startsWith('[') ? _sectionHeader.firstMatch(line) : null;
      if (h != null) {
        use = h[3] == null || vero(h[3]!, context);
        if (use) {
          key = h[1]!;
          sections[key] = [];
        }
      } else if (use) {
        var l = line;
        if (l.startsWith('@') && key != '__preamble') {
          // Fill in the defaults: this file, this section.
          final m = inclusionLine.firstMatch(l);
          if (m != null) {
            l = '@${m[1] ?? name}:${m[2] ?? key}${m[3] != null ? ':${m[3]}' : ''}';
          }
        }
        (sections[key] ??= []).add(l);
      }
    }
    return {
      for (final MapEntry(:key, :value) in sections.entries)
        key: processConditionals(value, context).join('\n'),
    };
  }

  /// The file with its whole-file inclusions merged, references inside
  /// sections left as they are (DO's RESOLVE_WHOLEFILE).
  Sections? _wholeFile(
    String lang,
    String name, [
    Set<String> seen = const {},
  ]) {
    final own = raw(lang, name);
    if (own == null || seen.contains(name)) return null;
    final sections = Map.of(own);
    // Whole-file inclusions: "@Commune/C4a" in the preamble supplies every
    // section the file does not have itself.
    for (final line in (sections.remove('__preamble') ?? '').split('\n')) {
      final m = inclusionLine.firstMatch(line);
      if (m == null || m[1] == null || !line.trimLeft().startsWith('@')) {
        continue;
      }
      final included = _wholeFile(lang, m[1]!.trim(), {...seen, name});
      if (included == null) continue;
      for (final MapEntry(:key, :value) in included.entries) {
        sections.putIfAbsent(key, () => value);
      }
    }
    return sections;
  }

  Sections? _resolve(String lang, String name) {
    final sections = _wholeFile(lang, name);
    if (sections == null) return null;
    return {
      for (final MapEntry(:key, :value) in sections.entries)
        key: ?resolveText(lang, value, file: name, section: key),
    };
  }

  String? _inclusion(
    String lang,
    String file,
    String section,
    String? substitutions,
  ) {
    // As in DO, the referenced file has only its whole-file inclusions
    // merged; references in the inserted text are resolved by the caller's
    // loop, which bounds the depth and so ends cycles.
    final source = _wholeFile(lang, file.trim());
    final text = source?[section.trim()];
    if (text == null) return null;
    return substitutions == null
        ? text
        : applySubstitutions(text, substitutions);
  }
}

/// DO's inclusion substitutions: `3`, `2-4`, `!1` select (or drop) lines;
/// `s/pattern/replacement/flags` edits the text.
String applySubstitutions(String text, String subs) {
  var t = text;
  final directive = RegExp(r's/([^/]*)/([^/]*)/([gism]*)|(!?)(\d+)(?:-(\d+))?');
  for (final m in directive.allMatches(subs)) {
    if (m[5] != null) {
      // Like Perl's split, without the trailing empty field.
      final lines = t.split('\n');
      while (lines.isNotEmpty && lines.last.isEmpty) {
        lines.removeLast();
      }
      final start = int.parse(m[5]!) - 1;
      final count = m[6] != null ? int.parse(m[6]!) - start : 1;
      final end = (start + count).clamp(0, lines.length);
      final selected = start < lines.length
          ? lines.sublist(start, end)
          : <String>[];
      final rest = [
        ...lines.take(start.clamp(0, lines.length)),
        ...lines.skip(end),
      ];
      t = '${(m[4] == '!' ? rest : selected).join('\n')}\n';
    } else {
      final flags = m[3]!;
      final re = RegExp(
        m[1]!,
        caseSensitive: !flags.contains('i'),
        multiLine: flags.contains('m'),
        dotAll: flags.contains('s'),
      );
      String replace(Match x) => m[2]!.replaceAllMapped(
        RegExp(r'\$(\d)'),
        (g) => x.group(int.parse(g[1]!)) ?? '',
      );
      t = flags.contains('g')
          ? t.replaceAllMapped(re, replace)
          : t.replaceFirstMapped(re, replace);
    }
  }
  return t;
}
