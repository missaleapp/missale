import 'package:flutter/material.dart';

import '../../core/citations.dart';
import '../../core/labels.dart';
import '../../core/ordo.dart';
import '../../core/rows.dart';
import '../theme.dart';
import 'reading_styles.dart';

/// One row of the reader: a rubric/marker, or Latin sentence(s) with their
/// translation.
class RowView extends StatelessWidget {
  const RowView({
    super.key,
    required this.row,
    required this.styles,
    required this.sideBySide,
    this.otherLang,
    this.translateRubric,
    this.marks,
  });

  final ReaderRow row;
  final ReadingStyles styles;
  final bool sideBySide;
  final String? otherLang;

  /// Translates a Latin inline rubric into [otherLang] (null if unknown).
  final String? Function(String latin)? translateRubric;

  /// The people's actions inside a Latin line: each place in its text with
  /// the labels of what is done there (`Guide.marksIn`).
  final List<(int, List<String>)> Function(OrdoLine latin)? marks;

  @override
  Widget build(BuildContext context) => switch (row) {
    SingleRow(:final line, :final lang) => _single(line, lang),
    final PairRow r => _pair(r),
  };

  Widget _single(OrdoLine line, String lang) => switch (line.kind) {
    LineKind.rubric => RubricText(citations(line.text, lang), styles: styles),
    LineKind.separator => Center(
      child: Text(
        '· ✠ ·',
        style: styles.rubric.copyWith(color: styles.palette.ornament),
      ),
    ),
    LineKind.heading => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        citations(line.text, lang),
        textAlign: TextAlign.center,
        style: styles.rubric.copyWith(
          fontSize: styles.body.fontSize! * 0.95,
          letterSpacing: 1,
          fontFeatures: smallCaps,
        ),
      ),
    ),
    LineKind.proper || LineKind.include => _ProperPlaceholder(
      title: properName(line.text, lang),
      hint: properHint(lang),
      styles: styles,
    ),
    _ => SpokenText(line, lang: lang, style: styles.body, styles: styles),
  };

  Widget _pair(PairRow row) {
    final PairRow(:latin, :other, :times, :alternate) = row;
    final bilingual = otherLang != null && other.isNotEmpty;
    // Who answers is known from the Latin (the translations' speakers vary).
    bool bold(OrdoLine l) =>
        styles.boldPeople &&
        (latin.every((a) => a.kind.isPeople) ||
            (latin.any((a) => a.kind.isPeople) && l.kind.isPeople) ||
            (alternate?.isPeople ?? false));
    // With a translation, the priest's actions inside the Latin are shown
    // translated, at their place in the Latin; the translation's own copies
    // are left out so nothing appears twice.
    final la = _lines([
      for (final (i, l) in latin.indexed)
        SpokenText(
          l,
          lang: 'la',
          style: styles.body,
          styles: styles,
          bold: bold(l),
          times: i == 0 ? times : 1,
          alternate: alternate,
          strut: bilingual && sideBySide ? styles.lineGrid : null,
          // In the translation's language whenever there is one, also
          // when only its rubrics are shown.
          rubricText: (r) =>
              citations(translateRubric?.call(r) ?? r, otherLang ?? 'la'),
          marks: marks?.call(l) ?? const [],
        ),
    ], gap: bilingual && sideBySide ? 0 : 4);
    if (!bilingual) return la;
    // A one-to-one pair takes the Latin's label (℣/℟, S./M.), translated,
    // so both columns use the same convention.
    final labelKind = latin.length == 1 && other.length == 1
        ? latin.single.kind
        : null;
    final tr = _lines([
      for (final (i, l) in other.indexed)
        SpokenText(
          l,
          lang: otherLang!,
          style: styles.translation,
          styles: styles,
          bold: bold(l),
          times: i == 0 ? times : 1,
          alternate: alternate,
          prefix: sideBySide,
          labelKind: labelKind,
          hideInlineRubrics: true,
          strut: sideBySide ? styles.lineGrid : null,
          source: i == other.length - 1 ? row.source : null,
        ),
    ], gap: sideBySide ? 0 : 4);
    if (sideBySide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: la),
          const SizedBox(width: 28),
          Expanded(child: tr),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [la, const SizedBox(height: 2), tr],
    );
  }

  /// [gap] is 0 side by side, to keep both columns on the same line grid.
  static Widget _lines(List<Widget> lines, {required double gap}) =>
      lines.length == 1
      ? lines.single
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < lines.length; i++)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
                child: lines[i],
              ),
          ],
        );
}

/// A rubric. Red in color themes; on e-ink (no red) it is marked with a
/// rule on the left, since italics already mean "translation".
class RubricText extends StatelessWidget {
  const RubricText(this.text, {super.key, required this.styles});

  final String text;
  final ReadingStyles styles;

  @override
  Widget build(BuildContext context) {
    final t = Text(text, style: styles.rubric, textAlign: styles.align);
    if (!styles.palette.monochrome) return t;
    return Container(
      padding: const EdgeInsets.only(left: 8),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(width: 2)),
      ),
      child: t,
    );
  }
}

/// A spoken line: optional speaker label (S., M., ℣., ℟.), then the text
/// with inline rubrics (`⟦…⟧`, shown in parentheses) and ✠ in rubric style.
class SpokenText extends StatelessWidget {
  const SpokenText(
    this.line, {
    super.key,
    required this.lang,
    required this.style,
    required this.styles,
    this.prefix = true,
    this.hideInlineRubrics = false,
    this.rubricText,
    this.labelKind,
    this.strut,
    this.bold = false,
    this.times = 1,
    this.alternate,
    this.marks = const [],
    this.source,
  });

  final OrdoLine line;
  final String lang;
  final TextStyle style;
  final ReadingStyles styles;
  final bool prefix;

  /// Leaves out inline rubrics (the translation, when the Latin shows them).
  final bool hideInlineRubrics;

  /// How to show an inline rubric (e.g. translated); default as written.
  final String Function(String rubric)? rubricText;

  /// Label this line as if it had this kind (to match the Latin).
  final LineKind? labelKind;

  /// Forces the line pitch (side by side, see [ReadingStyles.lineGrid]).
  final StrutStyle? strut;

  /// One of the answers, printed in bold ([ReadingStyles.boldPeople]).
  final bool bold;

  /// How many times it is said, shown with the label ("(3×)").
  final int times;

  /// The second speaker of a line said in turns ("S./M.").
  final LineKind? alternate;

  /// The people's actions at places in the text: index, labels.
  final List<(int, List<String>)> marks;

  /// Where the text comes from ([PairRow.source]): a mark after it.
  final String? source;

  @override
  Widget build(BuildContext context) {
    if (line.kind == LineKind.consecration) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          line.text,
          textAlign: TextAlign.center,
          style: withWeight(
            style.copyWith(letterSpacing: 0.6),
            FontWeight.w700,
          ),
        ),
      );
    }
    final kind = labelKind ?? line.kind;
    final speakers = [
      ?speakerLabel(kind, lang),
      if (alternate != null) ?speakerLabel(alternate!, lang),
    ].join('/');
    final label = prefix
        ? [
            if (speakers.isNotEmpty) speakers,
            if (times > 1) '($times×)',
          ].join(' ')
        : '';
    final inlineRubric = withWeight(
      styles.rubric.copyWith(
        fontSize: style.fontSize! * 0.9,
        fontStyle: FontStyle.italic,
      ),
      FontWeight.w400,
    );
    final p = styles.palette;
    final mark = actionSignStyle(style, p);
    return Text.rich(
      strutStyle: strut,
      textAlign: styles.align,
      TextSpan(
        style: bold ? withWeight(style, FontWeight.w700) : style,
        children: [
          if (label.isNotEmpty)
            TextSpan(
              text: '$label ',
              style: withWeight(
                style.copyWith(
                  color: styles.palette.rubric,
                  fontStyle: FontStyle.normal,
                ),
                FontWeight.w600,
              ),
            ),
          ...inlineSpans(
            _withMarks(line.text, marks),
            mark: mark,
            rubric: inlineRubric,
            cross: styles.label.copyWith(fontSize: style.fontSize),
            rubricText: hideInlineRubrics
                ? null
                : (rubricText ?? (r) => citations(r, lang)),
          ),
          if (source != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.top,
              child: SourceMark(source!, style: style, palette: p),
            ),
        ],
      ),
    );
  }
}

/// A small asterisk after a text not from Divinum Officium, which names
/// its source when touched (a note before each such text drew the eye in
/// the middle of the Mass).
class SourceMark extends StatelessWidget {
  const SourceMark(
    this.source, {
    super.key,
    required this.style,
    required this.palette,
  });

  final String source;
  final TextStyle style;
  final MissalPalette palette;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: source,
    triggerMode: TooltipTriggerMode.tap,
    showDuration: const Duration(seconds: 4),
    child: Padding(
      // A larger target than the mark itself.
      padding: const EdgeInsets.fromLTRB(3, 0, 8, 6),
      child: Text(
        '*',
        semanticsLabel: source,
        style: style.copyWith(
          fontSize: style.fontSize! * 0.8,
          fontStyle: FontStyle.normal,
          fontWeight: FontWeight.w400,
          color: palette.monochrome ? palette.ink : palette.muted,
          height: 1,
        ),
      ),
    ),
  );
}

final _inline = RegExp('⟦([^⟧]*)⟧|✠|$_markOpen([^$_markClose]*)$_markClose');

/// Private-use characters around a people's action put into the text.
const _markOpen = '', _markClose = '';

/// [text] with each mark's signs before its place ("↓ Jesu Christe").
String _withMarks(String text, List<(int, List<String>)> marks) {
  for (final (i, signs) in marks.reversed) {
    if (signs.isEmpty) continue;
    text =
        '${text.substring(0, i)}$_markOpen${signs.join(' ')}$_markClose ${text.substring(i)}';
  }
  return text;
}

/// The signs of the people's actions, in one font whatever the reader's
/// (all of them are Libertinus's), in the accent colour; ink on e-ink.
TextStyle actionSignStyle(TextStyle style, MissalPalette p) => withWeight(
  style.copyWith(
    fontFamily: 'Libertinus Serif',
    fontStyle: FontStyle.normal,
    fontSize: style.fontSize! * 0.85,
    color: p.monochrome ? p.ink : p.ornament,
  ),
  FontWeight.w400,
);

/// Splits spoken text so that inline rubrics and ✠ get rubric styling.
/// [rubricText] gives the text shown for each inline rubric; when null,
/// inline rubrics are left out.
List<InlineSpan> inlineSpans(
  String text, {
  required TextStyle rubric,
  required TextStyle cross,
  required String Function(String)? rubricText,
  TextStyle? mark,
}) {
  if (rubricText == null) text = stripInlineRubrics(text);
  final spans = <InlineSpan>[];
  var i = 0;
  for (final m in _inline.allMatches(text)) {
    if (m.start > i) spans.add(TextSpan(text: text.substring(i, m.start)));
    spans.add(
      m[0] == '✠'
          ? TextSpan(text: '✠', style: cross)
          : m[2] != null
          ? TextSpan(text: m[2], style: mark)
          : TextSpan(text: '(${rubricText!(m[1]!)})', style: rubric),
    );
    i = m.end;
  }
  if (i < text.length) spans.add(TextSpan(text: text.substring(i)));
  return spans;
}

/// Removes `⟦inline rubrics⟧` and the spacing they leave behind.
String stripInlineRubrics(String text) => text
    .replaceAll(inlineRubric, '')
    .replaceAll(RegExp(r' {2,}'), ' ')
    .replaceAllMapped(RegExp(r' ([,.:;])'), (m) => m[1]!)
    .trim();

class _ProperPlaceholder extends StatelessWidget {
  const _ProperPlaceholder({
    required this.title,
    required this.hint,
    required this.styles,
  });

  final String title, hint;
  final ReadingStyles styles;

  @override
  Widget build(BuildContext context) {
    final p = styles.palette;
    final style = styles.rubric;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: p.ornament, width: 2)),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: title,
              style: withWeight(
                style.copyWith(fontFeatures: smallCaps),
                FontWeight.w600,
              ),
            ),
            TextSpan(
              text: ' — $hint',
              style: style.copyWith(
                color: p.muted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
