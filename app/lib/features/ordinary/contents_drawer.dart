import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

import '../../ui/theme.dart';

/// The menu: the sections to jump to, and a Home button.
class ContentsDrawer extends StatelessWidget {
  const ContentsDrawer({
    super.key,
    required this.title,
    required this.entries,
    required this.onTap,
    required this.onHome,
  });

  final String title;

  /// (section index, Latin title, translated title).
  final List<(int, String, String?)> entries;
  final void Function(int section) onTap;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: t.titleLarge?.copyWith(
                        color: p.rubric,
                        letterSpacing: 1.5,
                        fontFeatures: smallCaps,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: AppLocalizations.of(context).home,
                    icon: const Icon(Icons.home_outlined),
                    onPressed: onHome,
                  ),
                ],
              ),
            ),
            for (final (i, la, other) in entries)
              ListTile(
                title: Text(la, style: t.titleMedium),
                subtitle:
                    other != null && other.toLowerCase() != la.toLowerCase()
                    ? Text(
                        other,
                        style: t.bodySmall?.copyWith(
                          color: p.muted,
                          fontStyle: FontStyle.italic,
                        ),
                      )
                    : null,
                onTap: () => onTap(i),
              ),
          ],
        ),
      ),
    );
  }
}
