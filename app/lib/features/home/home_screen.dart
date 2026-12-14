import 'package:flutter/material.dart';

import '../../core/calendar.dart';
import '../../core/labels.dart';
import '../../data/missal_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../chant/chant_screens.dart';
import '../knowledge/knowledge_screen.dart';
import '../occasions/occasions_screen.dart';
import '../ordinary/ordinary_screen.dart';
import '../settings/settings.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.settings,
    required this.repository,
  });

  final Settings settings;
  final MissalRepository repository;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    void open(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              children: [
                Text(
                  '✠',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 40,
                    color: p.rubric,
                    fontFamilyFallback: glyphFallback,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'MISSALE ROMANUM',
                  textAlign: TextAlign.center,
                  style: t.headlineMedium?.copyWith(letterSpacing: 5),
                ),
                Text(
                  'ex decreto Sacrosancti Concilii Tridentini restitutum',
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: p.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'editio typica MCMLXII',
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(
                    color: p.rubric,
                    letterSpacing: 1.5,
                    fontFeatures: smallCaps,
                  ),
                ),
                const SizedBox(height: 28),
                // The day's Mass first: where most readers mean to go (the
                // Ordinary alone has none of the day's texts).
                _TodayCard(
                  repository: repository,
                  subtitle: settings.propersOnly
                      ? l.homeTodayPropers
                      : l.homeToday,
                  onTap: () => open(
                    OrdinaryScreen(
                      settings: settings,
                      repository: repository,
                      dayMass: true,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Divider(color: p.ornament),
                _Entry(
                  title: 'Ordo Missæ',
                  subtitle: l.homeOrdo,
                  onTap: () => open(
                    OrdinaryScreen(settings: settings, repository: repository),
                  ),
                ),
                _Entry(
                  title: massLabel('occasions', 'la'),
                  subtitle: l.homeOccasions,
                  onTap: () => open(
                    OccasionsScreen(settings: settings, repository: repository),
                  ),
                ),
                _Entry(
                  title: 'Cantus Gregorianus',
                  subtitle: l.homeChant,
                  onTap: () => open(
                    ChantLibraryScreen(
                      settings: settings,
                      repository: repository,
                    ),
                  ),
                ),
                _Entry(
                  title: 'De Missa',
                  subtitle: l.homeKnowledge,
                  onTap: () => open(
                    KnowledgeScreen(settings: settings, repository: repository),
                  ),
                ),
                _Entry(
                  title: 'Optiones',
                  subtitle: l.homeSettings,
                  onTap: () => open(SettingsScreen(settings: settings)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.title, required this.subtitle, this.onTap});

  final String title, subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    final enabled = onTap != null;
    return Column(
      children: [
        ListTile(
          enabled: enabled,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 6,
          ),
          title: Text(
            title,
            style: withWeight(
              t.titleLarge!.copyWith(
                color: enabled ? p.ink : p.muted,
                letterSpacing: 1,
                fontFeatures: smallCaps,
              ),
              FontWeight.w500,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: t.bodyMedium?.copyWith(
              color: p.muted,
              fontStyle: FontStyle.italic,
            ),
          ),
          trailing: enabled
              ? Icon(Icons.chevron_right, color: p.ornament)
              : null,
          onTap: onTap,
        ),
        Divider(color: p.ornament.withValues(alpha: 0.4)),
      ],
    );
  }
}

/// The day's Mass, set apart: today's date and the Mass the calendar gives,
/// set as the reader's section headings (the title between rules) with a
/// red ribbon hanging from the rule, as a missal's ribbon marks the day.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.repository,
    required this.subtitle,
    required this.onTap,
  });

  final MissalRepository repository;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final title = Text(
      'Missa hodierna',
      textAlign: TextAlign.center,
      style: withWeight(
        t.titleLarge!.copyWith(
          color: p.rubric,
          letterSpacing: 2,
          fontFeatures: smallCaps,
        ),
        FontWeight.w600,
      ),
    );
    final rule = Expanded(
      child: Divider(color: p.ornament.withValues(alpha: 0.8)),
    );
    final centred = t.bodyMedium?.copyWith(color: p.ink);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, box) {
            // The title at most three quarters of the width (long titles wrap,
            // the rules stay visible); measured as it will be laid out, so the
            // ribbon starts at the rules, which run through its middle (a
            // Divider is 16 high, its line in the middle).
            final titleWidth = box.maxWidth * 0.75;
            final titleHeight = (TextPainter(
              text: TextSpan(text: title.data, style: title.style),
              textAlign: TextAlign.center,
              textScaler: MediaQuery.textScalerOf(context),
              textDirection: TextDirection.ltr,
            )..layout(maxWidth: titleWidth - 24)).height;
            final ruleY = _padding + (titleHeight > 16 ? titleHeight : 16) / 2;
            return Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: _padding),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          rule,
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: titleWidth),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: title,
                            ),
                          ),
                          rule,
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          // Clear of the ribbon.
                          const SizedBox(width: 36),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  MaterialLocalizations.of(context)
                                      .formatFullDate(today),
                                  textAlign: TextAlign.center,
                                  style: centred?.copyWith(
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                FutureBuilder(
                                  future: repository.loadCalendar(),
                                  builder: (context, snap) {
                                    final day = snap.data?.day(today);
                                    final masses = day == null
                                        ? const <MassDay>[]
                                        : [day, ...day.otherMasses];
                                    return day == null
                                        ? const SizedBox.shrink()
                                        : Text(
                                            masses[defaultMass(masses)].title,
                                            textAlign: TextAlign.center,
                                            style: t.titleMedium?.copyWith(
                                              color: p.ink,
                                            ),
                                          );
                                  },
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  subtitle,
                                  textAlign: TextAlign.center,
                                  style: t.bodyMedium?.copyWith(
                                    color: p.muted,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: p.rubric),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '· ✠ ·',
                        style: TextStyle(
                          color: p.ornament,
                          fontFamilyFallback: glyphFallback,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 12,
                  top: ruleY,
                  bottom: 22,
                  width: 13,
                  child: CustomPaint(painter: _Ribbon(p.rubric)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static const _padding = 8.0;
}

/// A bookmark ribbon filling its box, its end cut in a notch.
class _Ribbon extends CustomPainter {
  const _Ribbon(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final (w, h) = (size.width, size.height);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w, 0)
        ..lineTo(w, h)
        ..lineTo(w / 2, h - 7)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Ribbon old) => old.color != color;
}
