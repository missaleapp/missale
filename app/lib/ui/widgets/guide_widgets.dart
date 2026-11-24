import 'package:flutter/material.dart';

import '../../core/guide.dart';
import '../theme.dart';
import 'reading_styles.dart';
import 'row_view.dart';

/// The people's actions at this point: labels, then an optional note.
class CueStrip extends StatelessWidget {
  const CueStrip({
    super.key,
    required this.cues,
    required this.guide,
    required this.lang,
    required this.styles,
  });

  final List<Cue> cues;
  final Guide guide;
  final String lang;
  final ReadingStyles styles;

  @override
  Widget build(BuildContext context) {
    final p = styles.palette;
    final actions = {for (final c in cues) ...c.actions};
    final notes = [for (final c in cues) guide.noteText(c, lang)]
        .where((n) => n.isNotEmpty);
    final small = styles.body.copyWith(
      fontSize: styles.body.fontSize! * 0.74,
      height: 1.35,
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 6, top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: p.monochrome ? null : p.ornament.withValues(alpha: 0.10),
        border: p.monochrome ? Border.all() : null,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Each action with its sign, as it is marked inside the prayers.
          if (actions.isNotEmpty)
            Text.rich(
              TextSpan(
                children: [
                  for (final (i, a) in actions.indexed) ...[
                    if (i > 0) const TextSpan(text: '  ·  '),
                    if (guide.actionSymbol(a) case final sign?)
                      TextSpan(
                        text: '$sign ',
                        style: actionSignStyle(
                          small,
                          p,
                        ).copyWith(letterSpacing: 0),
                      ),
                    TextSpan(text: guide.actionLabel(a, lang).toUpperCase()),
                  ],
                ],
              ),
              style: withWeight(
                small.copyWith(
                  color: p.monochrome ? p.ink : p.ornament,
                  letterSpacing: 1.1,
                ),
                FontWeight.w700,
              ),
            ),
          for (final n in notes)
            Text(
              n,
              style: small.copyWith(color: p.monochrome ? p.ink : p.muted),
            ),
        ],
      ),
    );
  }
}

/// An explanation of the section for newcomers.
class ExplanationCard extends StatelessWidget {
  const ExplanationCard(this.text, {super.key, required this.styles});

  final String text;
  final ReadingStyles styles;

  @override
  Widget build(BuildContext context) {
    final p = styles.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        border: Border.all(
          color: p.monochrome ? p.ink : p.ornament.withValues(alpha: 0.6),
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'ⓘ  ',
              style: TextStyle(color: p.monochrome ? p.ink : p.ornament),
            ),
            TextSpan(text: text),
          ],
        ),
        style: styles.body.copyWith(
          fontSize: styles.body.fontSize! * 0.8,
          height: 1.4,
        ),
      ),
    );
  }
}

/// Stands for prayers the priest says in silence (when they are hidden):
/// a rubric line, like the priest's other instructions.
class SilentMarker extends StatelessWidget {
  const SilentMarker(this.text, {super.key, required this.styles});

  final String text;
  final ReadingStyles styles;

  @override
  Widget build(BuildContext context) => RubricText(text, styles: styles);
}
