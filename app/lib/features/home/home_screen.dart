import 'package:flutter/material.dart';

import '../../core/calendar.dart';
import '../../core/labels.dart';
import '../../data/missal_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../chant/chant_screens.dart';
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

/// The day's Mass, set apart: today's date and the Mass the calendar gives.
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
    return Material(
      color: p.rubric.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: p.rubric, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 10, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Missa hodierna',
                      style: withWeight(
                        t.titleLarge!.copyWith(
                          color: p.rubric,
                          letterSpacing: 1,
                          fontFeatures: smallCaps,
                        ),
                        FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      MaterialLocalizations.of(context).formatFullDate(today),
                      style: t.bodyMedium?.copyWith(color: p.ink),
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
                                style: t.titleMedium?.copyWith(color: p.ink),
                              );
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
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
        ),
      ),
    );
  }
}
