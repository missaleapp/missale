import 'package:flutter/material.dart';

import '../../core/calendar.dart';
import '../../core/labels.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';

/// The top of the day's Mass: the date (with the previous and next days),
/// the Mass's title, its class and colour, and a choice between the Masses
/// of a day that has several.
class DayMasthead extends StatelessWidget {
  const DayMasthead({
    super.key,
    required this.date,
    required this.lang,
    required this.titles,
    required this.selected,
    required this.mass,
    required this.translatedTitle,
    required this.onDate,
    required this.onPickDate,
    required this.onMass,
  });

  final DateTime date;

  /// Language of the labels (the translation, or `la`).
  final String lang;

  /// Latin titles of the day's Masses, and which one is shown.
  final List<String> titles;
  final int selected;
  final MassDay mass;

  /// The title in the translation, if it differs from the Latin.
  final String? translatedTitle;

  /// The date's navigation; null for a Mass of no date (a Mass for an
  /// occasion), whose date row is left out.
  final ValueChanged<DateTime>? onDate;
  final VoidCallback? onPickDate;
  final ValueChanged<int> onMass;

  @override
  Widget build(BuildContext context) {
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    final color = mass.color.name;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Column(
        children: [
          if (onDate case final onDate?)
            Row(
              children: [
                IconButton(
                  tooltip: AppLocalizations.of(context).previousDay,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () =>
                      onDate(date.subtract(const Duration(days: 1))),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: onPickDate,
                    child: Text(
                      dateLabel(date, lang),
                      textAlign: TextAlign.center,
                      style: t.titleSmall?.copyWith(color: p.ink),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).nextDay,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => onDate(date.add(const Duration(days: 1))),
                ),
              ],
            ),
          Text(
            '✠',
            style: TextStyle(
              fontSize: 24,
              color: p.rubric,
              fontFamilyFallback: glyphFallback,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            mass.title,
            textAlign: TextAlign.center,
            style: t.headlineSmall?.copyWith(color: p.ink, letterSpacing: 1),
          ),
          if (translatedTitle != null)
            Text(
              translatedTitle!,
              textAlign: TextAlign.center,
              style: t.titleMedium?.copyWith(
                color: p.muted,
                fontStyle: FontStyle.italic,
              ),
            ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!p.monochrome) ...[
                VestmentIcon(mass.color),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  rankAndColor(mass.rank, color, lang),
                  style: t.titleSmall?.copyWith(
                    color: p.rubric,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
          // A feast of a particular calendar: where it is kept.
          if (mass.local case final region?)
            Text(
              massLabel('local-$region', lang),
              textAlign: TextAlign.center,
              style: t.bodySmall?.copyWith(
                color: p.muted,
                fontStyle: FontStyle.italic,
              ),
            ),
          if (titles.length > 1) ...[
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final (i, title) in titles.indexed)
                  ChoiceChip(
                    label: Text(title),
                    selected: i == selected,
                    onSelected: (_) => onMass(i),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// A small chasuble in the liturgical colour, outlined and crossed in gold
/// (a deeper gold on the light colours), so white and black show on any theme.
class VestmentIcon extends StatelessWidget {
  const VestmentIcon(this.color, {super.key});

  final LiturgicalColor color;

  static const _colors = {
    LiturgicalColor.white: Color(0xFFFFFFFF),
    LiturgicalColor.red: Color(0xFFB3261E),
    LiturgicalColor.green: Color(0xFF2E7D32),
    LiturgicalColor.violet: Color(0xFF6A1B9A),
    LiturgicalColor.rose: Color(0xFFE891B0),
    LiturgicalColor.black: Color(0xFF000000),
  };

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(14, 18),
    painter: _Chasuble(
      _colors[color]!,
      color == LiturgicalColor.white || color == LiturgicalColor.rose
          ? const Color(0xFF8A6A12)
          : const Color(0xFFE0B030),
    ),
  );
}

/// A fiddleback chasuble with its cross; `DayWidget.kt` draws the same.
class _Chasuble extends CustomPainter {
  const _Chasuble(this.fill, this.gold);

  final Color fill, gold;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..moveTo(4.5, .5)
      ..quadraticBezierTo(7, 3, 9.5, .5)
      ..lineTo(12, 1.5)
      ..cubicTo(12.5, 4, 10, 5, 10, 7.5)
      ..cubicTo(10, 9.5, 13, 10.5, 13, 14)
      ..quadraticBezierTo(13, 17.5, 7, 17.5)
      ..quadraticBezierTo(1, 17.5, 1, 14)
      ..cubicTo(1, 10.5, 4, 9.5, 4, 7.5)
      ..cubicTo(4, 5, 1.5, 4, 2, 1.5)
      ..close();
    final cross = Path()
      ..moveTo(7, 6)
      ..lineTo(7, 16)
      ..moveTo(4.5, 10)
      ..lineTo(9.5, 10);
    final stroke = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas
      ..drawPath(outline, Paint()..color = fill)
      ..drawPath(outline, stroke)
      ..drawPath(cross, stroke..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(_Chasuble old) => old.fill != fill || old.gold != gold;
}
