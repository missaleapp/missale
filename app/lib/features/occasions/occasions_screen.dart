import 'package:flutter/material.dart';

import '../../core/labels.dart';
import '../../core/mass.dart';
import '../../core/occasions.dart';
import '../../data/missal_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';
import '../mass/day_masthead.dart' show VestmentIcon;
import '../ordinary/ordinary_screen.dart';
import '../settings/settings.dart';

/// The Masses for occasions (`occasions.dart`), grouped as the Missal groups
/// them, each opening as the day's Mass does, as it would be said today.
class OccasionsScreen extends StatelessWidget {
  const OccasionsScreen({
    super.key,
    required this.settings,
    required this.repository,
  });

  final Settings settings;
  final MissalRepository repository;

  /// The Masses, and the app language's Propers for the titles of those
  /// the calendar names (All Souls', the Chrism Mass).
  Future<(List<OccasionGroup>, PropersBook?)> _load() async {
    final calendar = await repository.loadCalendar();
    final latin = await repository.loadPropers('la');
    final lang = settings.appLanguage;
    final own = lang == 'la' ? null : await repository.loadPropers(lang);
    return (occasionMasses(calendar, latin, DateTime.now()), own);
  }

  @override
  Widget build(BuildContext context) {
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    final lang = settings.appLanguage;
    return Scaffold(
      appBar: AppBar(title: Text(massLabel('occasions', 'la'))),
      body: FutureBuilder(
        future: _load(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Text(
                AppLocalizations.of(context).loadError('${snap.error}'),
              ),
            );
          }
          if (!snap.hasData) return const SizedBox.shrink();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  32 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  Text(
                    massLabel('occasions-today', lang),
                    style: t.bodyMedium?.copyWith(
                      color: p.muted,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  for (final group in snap.data!.$1) ...[
                    const SizedBox(height: 20),
                    Text(
                      massLabel('occasions-${group.key}', 'la'),
                      style: t.titleMedium?.copyWith(
                        color: p.rubric,
                        letterSpacing: 1,
                        fontFeatures: smallCaps,
                      ),
                    ),
                    if (lang != 'la')
                      Text(
                        massLabel('occasions-${group.key}', lang),
                        style: t.bodySmall?.copyWith(
                          color: p.muted,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    Divider(color: p.ornament),
                    for (final m in group.masses)
                      _MassTile(
                        occasion: m,
                        lang: lang,
                        titles: snap.data!.$2,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => OrdinaryScreen(
                              settings: settings,
                              repository: repository,
                              occasion: m.mass,
                            ),
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    massLabel('occasions-missing', lang),
                    style: t.bodySmall?.copyWith(color: p.muted),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MassTile extends StatelessWidget {
  const _MassTile({
    required this.occasion,
    required this.lang,
    required this.titles,
    required this.onTap,
  });

  final OccasionMass occasion;
  final String lang;

  /// The app language's Propers, for a title the calendar gives.
  final PropersBook? titles;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    final m = occasion.mass;
    // A votive Mass is named by its label; All Souls' and the Chrism Mass by
    // the calendar's Latin title.
    final latin = m.votive == null
        ? m.title
        : massLabel('votive-${m.votive}', 'la');
    final translated = m.votive == null
        ? titles?.title(m.winner)
        : massLabel('votive-${m.votive}', lang);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: p.monochrome ? null : VestmentIcon(m.color),
      minLeadingWidth: 14,
      title: Text(latin, style: t.titleSmall?.copyWith(color: p.ink)),
      subtitle: Text(
        [
          if (occasion.incipit case final i?) '«$i»',
          if (translated != null && translated != latin) translated,
          if (occasion.note case final note?) massLabel(note, lang),
          if (occasion.date case final date?) dateLabel(date, lang),
        ].join(' · '),
        style: t.bodySmall?.copyWith(
          color: p.muted,
          fontStyle: FontStyle.italic,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: p.ornament),
      onTap: onTap,
    );
  }
}
