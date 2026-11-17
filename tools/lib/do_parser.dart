/// Parser for Divinum Officium (DO) missal text files.
///
/// DO markup, as used in `missa/<Lang>/Ordo/*.txt`:
///   `# Title`      section heading
///   `!! Title`     sub-heading;  `!!! TEXT` words of consecration
///   `!*COND`       the following block (up to a blank line) is conditional
///   `!text`        rubric
///   `&name`        lowercase: slot for a proper (introitus, collect, ...);
///                  capitalized: include of a common prayer / DO function
///   `X. text`      spoken text with a speaker prefix (language dependent)
///   `_`            separator;  `waitN`  pause marker (ignored)
///   `[Name]`       starts a named entry (Prayers.txt and similar files)
library;

import 'languages.dart';
import 'model.dart';

export 'languages.dart' show speakerMaps;
export 'model.dart';

/// `X. text`; DO occasionally omits the space after `v.` (`v.Per Ipsum`)
/// or `V.` (`V.Déxtera`).
final _speaker = RegExp(
  r'^([A-Za-z])\.\s+(.*)$|^(v)\.(\S.*)$|^(V)\.(\p{Lu}.*)$',
  unicode: true,
);
final _wait = RegExp(r'^wait\d+$');

/// DO uses `+` for a sign of the cross and `++` for the triple small cross,
/// sometimes attached to a word (`Ele +,`). `waitN` pause markers can also
/// appear inside a line. Also fixes stray punctuation (`diz::`, `dicit :`).
String normalizeText(String s) => s
    .replaceAll(RegExp(r'wait\d+\b'), '')
    .replaceAll('++', '✠')
    .replaceAll('+', '✠')
    .replaceAll('†', '✠') // the English source once uses a dagger
    // Typographic ligatures (the French, from a PDF): letters to the app.
    .replaceAll('ﬁ', 'fi')
    .replaceAll('ﬂ', 'fl')
    .replaceAll('ﬀ', 'ff')
    .replaceAll('ﬃ', 'ffi')
    .replaceAll('ﬄ', 'ffl')
    // Quotation marks read in the wrong encoding (Windows-1252 as Latin-1).
    .replaceAll('\u0091', '‘')
    .replaceAll('\u0092', '’')
    .replaceAll('\u0093', '“')
    .replaceAll('\u0094', '”')
    .replaceAll('\u0096', '–')
    .replaceAll('\u0097', '—')
    // Soft hyphens (French and Spanish, from a PDF): invisible, but they
    // split words for any search.
    .replaceAll('\u00ad', '')
    // Greek letters DO names as HTML (the Easter Vigil's Alpha, Omega, Psi).
    .replaceAll('&Alpha;', 'Α')
    .replaceAll('&Omega;', 'Ω')
    .replaceAll('&Psi;', 'Ψ')
    // DO's "continues on the next line" left inside a line.
    .replaceAll('~', ' ')
    // Braces DO puts round a prayer (the Anima Christi).
    .replaceAll(RegExp(r'^\{\s*|\s*\}$'), '')
    // HTML emphasis some translations carry (the French Gloria).
    .replaceAll(RegExp(r'</?(em|i|b|sup)>'), '')
    // DO's italics marks left inside a line ("le psaume !Iúdica me", the
    // French "!x!"): a "!" touching the next word (an exclamation mark has a
    // space after it).
    .replaceAll('!x!', '')
    .replaceAll(RegExp(r'(?<=^|\s)!+(?=\p{L})', unicode: true), '')
    // HTML entities (the German consecration of the chalice).
    .replaceAll('&period;', '.')
    .replaceAll('&nbsp;', ' ')
    // Numeric ones (a Latin "qu&#509;sumus").
    .replaceAllMapped(
      RegExp(r'&#(\d+);'),
      (m) => String.fromCharCode(int.parse(m[1]!)),
    )
    .replaceAll(RegExp(r':{2,}'), ':')
    .replaceAll(RegExp(r'(?<!\.)\.\.(?!\.)'), '.') // a doubled stop, not "..."
    .replaceAllMapped(RegExp(r'\s+([,.:;])'), (m) => m[1]!)
    // A comma or semicolon run into the next word ("Isabel,entre").
    .replaceAllMapped(
      RegExp(r'(?<=\p{L})([,;])(?=\p{L})', unicode: true),
      (m) => '${m[1]} ',
    )
    .replaceAll(RegExp(r'\(\s+'), '(')
    .replaceAll(RegExp(r'\s+\)'), ')')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Inline rubrics inside spoken text are written `⟦…⟧` in the output so the
/// app can style them, or hide the Latin ones when a translation is shown.
const inlineRubricOpen = '⟦', inlineRubricClose = '⟧';

/// Parentheses that are part of the text (alternatives, glosses), not
/// instructions to the priest; and one naming the person prayed for, the
/// other form of the text ("(fámulæ tuæ N.)" in a Requiem's prayer, "(fámula
/// tua infírma, pro qua)", "(-a)", "(eam)", "(quæ)" in the Mass for the sick).
final _textParenthesis = RegExp(
  r'^(vel|or|ou|o)\s|^(bispos|O Verbo)$|\bN\.|^(fámul|infírm)|^(-a|eam|eum|eis|quæ|nosque|nostri|nostræ|paréntum nostrórum|Requiéscant|resuscitáta)$|^(ánim|Ánim|Anim|ancílla|resuscitáti)',
);

String markInlineRubrics(String s) =>
    s.replaceAllMapped(RegExp(r'\(([^()]*)\)'), (m) {
      final inner = m[1]!.trim();
      return _textParenthesis.hasMatch(inner)
          ? m[0]!
          : '$inlineRubricOpen$inner$inlineRubricClose';
    });

Line? parseLine(String raw, Map<String, Kind> speakers) {
  final s = raw.trimRight();
  // `!&Hook` lines call DO code for special days (e.g. AgnusHook on Holy
  // Thursday); they produce no text of their own.
  if (s.isEmpty || _wait.hasMatch(s) || s.startsWith('!&')) return null;
  // `_` separates; DO also writes it with a stray backtick (`_ \``).
  if (s == '_' || s == '!_' || RegExp(r'^_\s*`$').hasMatch(s)) {
    return const Line(Kind.separator, '');
  }
  // `!x!` marks a line DO shows even with rubrics hidden (the French's
  // server's Confiteor): the line after it is read as any other.
  if (s.startsWith('!x!')) return parseLine(s.substring(3), speakers);
  if (s.startsWith('!!!')) {
    return Line(Kind.consecration, normalizeText(s.substring(3)));
  }
  if (s.startsWith('!!')) {
    return Line(Kind.heading, normalizeText(s.substring(2)));
  }
  if (s.startsWith('!')) {
    final r = normalizeText(s.substring(1));
    final wrapped =
        r.startsWith('(') && r.endsWith(')') && !r.substring(1).contains('(');
    return Line(Kind.rubric, wrapped ? r.substring(1, r.length - 1) : r);
  }
  if (s.startsWith('&')) {
    final name = s.substring(1).trim();
    final isSlot = name[0] == name[0].toLowerCase();
    return Line(isSlot ? Kind.proper : Kind.include, name);
  }
  if (s.startsWith('(') && s.endsWith(')')) {
    return Line(Kind.rubric, normalizeText(s.substring(1, s.length - 1)));
  }
  if (s.startsWith('Ant. ')) {
    return Line(Kind.antiphon, _spoken(s.substring(5)));
  }
  if (s.startsWith('Ps. ')) return Line(Kind.psalm, _spoken(s.substring(4)));
  final m = _speaker.firstMatch(s);
  if (m != null) {
    final p = m[1] ?? m[3] ?? m[5]!;
    var body = m[2] ?? m[4] ?? m[6]!;
    final Kind kind;
    if (p == 'V') {
      kind = Kind.versicle;
    } else if (p == 'R') {
      kind = Kind.response;
    } else if (p == 'v') {
      kind = Kind.text;
    } else if (speakers.containsKey(p)) {
      kind = speakers[p]!;
      // Spanish "r. T. ..." = response said by all.
      if (p == 'r') body = body.replaceFirst(RegExp(r'^T\.\s*'), '');
    } else {
      return Line(Kind.text, _spoken(s));
    }
    return Line(kind, _spoken(body));
  }
  return Line(Kind.text, _spoken(s));
}

String _spoken(String s) => markInlineRubrics(normalizeText(s));

/// Splits [source] into trimmed lines, joining a line that ends in `~`
/// (DO's "continues on the next line") with the line after it.
List<String> joinContinuations(String source) {
  final out = <String>[];
  var pending = '';
  for (final raw in source.split(RegExp(r'\r?\n'))) {
    final s = raw.trim();
    if (s.endsWith('~')) {
      pending += '${s.substring(0, s.length - 1).trimRight()} ';
    } else {
      out.add((pending + s).trim());
      pending = '';
    }
  }
  if (pending.isNotEmpty) out.add(pending.trim());
  return out;
}

/// Parses an Ordo file into sections of blank-line-separated blocks.
/// Text before the first `#` heading goes into a section titled ''.
List<Section> parseOrdo(String source, String lang) {
  final speakers = speakerMaps[lang]!;
  final sections = [Section('')];
  Block? block;

  void close() {
    if (block != null && block!.lines.isNotEmpty) {
      sections.last.blocks.add(block!);
    }
    block = null;
  }

  for (final s in joinContinuations(source)) {
    if (s.isEmpty) {
      close();
    } else if (s.startsWith('#')) {
      final pending = block != null && block!.lines.isEmpty
          ? block!.when
          : null;
      close();
      sections.add(Section(s.substring(1).trim(), pending));
    } else if (s.startsWith('!*')) {
      close();
      final rest = s.substring(2).trim();
      final sp = rest.indexOf(' ');
      block = Block(sp < 0 ? rest : rest.substring(0, sp));
      if (sp >= 0) {
        block!.lines.add(
          Line(Kind.rubric, normalizeText(rest.substring(sp + 1))),
        );
      }
    } else {
      final line = parseLine(s, speakers);
      if (line == null) continue;
      (block ??= Block(null)).lines.add(line);
    }
  }
  close();

  // DO skips only up to the next blank line, so a section condition covers
  // the heading and its first block; later blocks (e.g. the Lavabo after the
  // solemn incensation) belong to every form. Section.when therefore hides
  // only the heading, and the first block carries the condition itself.
  for (final s in sections) {
    if (s.when != null && s.blocks.isNotEmpty) {
      final first = s.blocks.first;
      s.blocks[0] = Block(first.when ?? s.when)..lines.addAll(first.lines);
    }
  }
  return sections;
}

/// Parses a `[Name]`-keyed file (Prayers.txt etc.) into named line lists.
Map<String, List<Line>> parseNamed(String source, String lang) {
  final speakers = speakerMaps[lang]!;
  final out = <String, List<Line>>{};
  List<Line>? cur;
  for (final s in joinContinuations(source)) {
    final h = RegExp(r'^\[(.+)\]$').firstMatch(s);
    if (h != null) {
      out[h[1]!] = cur = [];
    } else if (cur != null && s.isNotEmpty && !s.startsWith('#')) {
      final line = parseLine(s, speakers);
      if (line != null) cur.add(line);
    }
  }
  return out;
}
