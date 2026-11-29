import 'package:flutter/material.dart';

import '../../core/display.dart';
import '../chant/chant_in_mass.dart';
import '../../core/guide.dart';
import '../../core/ordo.dart';
import '../../core/rows.dart';
import '../../ui/reader/paged_reader.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/guide_widgets.dart';
import '../../ui/widgets/reading_styles.dart';
import '../../ui/widgets/row_view.dart';

/// One section of the Mass (Incipit, Kyrie...): its heading, explanation
/// and rows, each wrapped as a unit for page mode.
class SectionView extends StatelessWidget {
  const SectionView({
    super.key,
    required this.latin,
    required this.other,
    required this.otherLang,
    required this.options,
    required this.showExplanation,
    required this.sideBySide,
    required this.guide,
    required this.styles,
    required this.unit,
    required this.display,
    this.chant,
  });

  final OrdoSection latin;
  final OrdoSection? other;

  /// The translation's language (null when Latin only).
  final String? otherLang;
  final ReadingOptions options;
  final bool showExplanation, sideBySide;
  final Guide guide;
  final ReadingStyles styles;
  final ReaderUnit unit;

  /// The rows as displayed, from [sectionDisplay].
  final List<DisplayRow> display;

  /// The day's chants in this section (a link or a score before the rows
  /// they belong to), if shown.
  final SectionChant? chant;

  @override
  Widget build(BuildContext context) {
    final form = options.form;
    final showHeading = sectionShowsTitle(latin, options, display);
    if (display.isEmpty && !showHeading) return const SizedBox.shrink();
    final explanation =
        showExplanation &&
            conditionHolds(latin.when, form) &&
            (showHeading || !options.propersOnly)
        ? guide.explanation(latin.title, options.guideLang)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHeading)
          unit(
            ReadingScale(
              scale: styles.scale,
              child: SectionTitle(latin.title, other?.title),
            ),
            keepWithNext: true,
            anchor: '${latin.title}|',
          ),
        if (explanation != null)
          unit(
            ExplanationCard(explanation, styles: styles),
            keepWithNext: true,
            anchor: '${latin.title}|explanation',
          ),
        for (var i = 0; i < display.length; i++)
          ..._row(display[i], i, context),
      ],
    );
  }

  /// A row, after what goes before it: the people's action comes first of
  /// all, so that it is read before the chant, not after it.
  List<Widget> _row(DisplayRow shown, int i, BuildContext context) {
    final score = chant?.before(shown, unit, context) ?? const <Widget>[];
    final hidden = chant?.inScore(shown) ?? false;
    final cues = shown.cues.isEmpty
        ? null
        : CueStrip(
            cues: shown.cues,
            guide: guide,
            lang: options.guideLang,
            styles: styles,
          );
    final cuesFirst = cues != null && (score.isNotEmpty || hidden);
    return [
      if (cuesFirst) unit(cues, keepWithNext: score.isNotEmpty),
      ...score,
      if (!hidden)
        unit(
          Padding(
            padding: EdgeInsets.only(
              top: shown.blockStart && i > 0 ? 10 : 0,
              bottom: 8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (cues != null && !cuesFirst) cues,
                switch (shown.row) {
                  final row? => RowView(
                    row: row,
                    styles: styles,
                    sideBySide: sideBySide,
                    otherLang: otherLang,
                    translateRubric: otherLang == null
                        ? null
                        : (r) => guide.inlineRubric(r, otherLang!),
                    marks: options.showActions ? _marks : null,
                  ),
                  null => SilentMarker(
                    guide.silentMarker(options.guideLang),
                    styles: styles,
                  ),
                },
              ],
            ),
          ),
          keepWithNext: _introduces(shown.row),
          anchor: switch (_anchorText(shown.row)) {
            final text? => '${latin.title}|$text',
            null => null,
          },
        ),
    ];
  }

  /// The people's actions inside a Latin line of this section, as their
  /// signs (explained in the action boxes and in Settings).
  List<(int, List<String>)> _marks(OrdoLine line) => [
    for (final (i, actions) in guide.marksIn(
      latin.title,
      line.text,
      options.form,
    ))
      (i, [for (final a in actions) ?guide.actionSymbol(a)]),
  ];

  /// A row's name for the reading position: its first Latin line, which
  /// stays the same whatever the translation, form or options shown.
  static String? _anchorText(ReaderRow? row) => switch (row) {
    PairRow(:final latin) when latin.isNotEmpty => latin.first.text,
    PairRow(:final other) when other.isNotEmpty => other.first.text,
    SingleRow(latin: final latin?) => latin.text,
    SingleRow(:final line) => line.text,
    _ => null,
  };

  /// Headings and rubrics introduce what follows; they never end a page.
  static bool _introduces(ReaderRow? row) =>
      row is SingleRow &&
      (row.line.kind == LineKind.heading || row.line.kind == LineKind.rubric);
}

/// A section heading between two rules, with the translation's title below.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.latin, this.other, {super.key});

  final String latin;
  final String? other;

  @override
  Widget build(BuildContext context) {
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    final showOther =
        other != null && other!.toLowerCase() != latin.toLowerCase();
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Expanded(
                  child: Divider(color: p.ornament.withValues(alpha: 0.6)),
                ),
                // Rules on both sides stay visible; long titles wrap.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * 0.75),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      latin,
                      textAlign: TextAlign.center,
                      style: withWeight(
                        t.titleLarge!.copyWith(
                          color: p.rubric,
                          letterSpacing: 1.5,
                          fontFeatures: smallCaps,
                        ),
                        FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(color: p.ornament.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
          if (showOther)
            Text(
              other!,
              textAlign: TextAlign.center,
              style: t.bodyMedium?.copyWith(
                color: p.muted,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }
}

/// The title at the top of a text: ✠, a name, and a subtitle in red.
class Masthead extends StatelessWidget {
  const Masthead({super.key, required this.title, required this.subtitle});

  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Column(
        children: [
          Text(
            '✠',
            style: TextStyle(
              fontSize: 28,
              color: p.rubric,
              fontFamilyFallback: glyphFallback,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: t.headlineSmall?.copyWith(letterSpacing: 4, color: p.ink),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: t.titleMedium?.copyWith(
              color: p.rubric,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
