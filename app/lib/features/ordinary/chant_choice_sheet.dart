import 'package:flutter/material.dart';

import '../../core/calendar.dart';
import '../../core/chant.dart';
import '../../core/kyriale.dart';
import '../../l10n/app_localizations.dart';

/// A sheet to choose the Mass of the Kyriale and the Credo sung at [day]'s
/// Mass: the Kyriale's assignment ([kyrialeMassFor]) is a custom, so the
/// choir's may differ. Null is the Kyriale's own; [onChanged] is told of
/// every choice.
Future<void> showChantChoiceSheet(
  BuildContext context, {
  required MassDay day,
  required ChantBook book,
  required String? kyriale,
  required String? credo,
  required void Function(String? kyriale, String? credo) onChanged,
}) {
  final l = AppLocalizations.of(context);
  final assigned = kyrialeMassFor(day);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheet) {
        void pick(void Function() f) {
          setSheet(f);
          onChanged(kyriale, credo);
        }

        Widget option(
          String label,
          String? subtitle,
          String? value,
          String? current,
          void Function(String?) set,
        ) => ListTile(
          dense: true,
          leading: Icon(
            value == current
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
          ),
          title: Text(label),
          subtitle: subtitle == null || subtitle.isEmpty
              ? null
              : Text(subtitle),
          onTap: () => pick(() => set(value)),
        );

        final theme = Theme.of(context).textTheme;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.95,
          builder: (context, scroll) => ListView(
            controller: scroll,
            children: [
              ListTile(title: Text(l.chantChoice, style: theme.titleMedium)),
              ListTile(title: Text(l.chantChoiceNote, style: theme.bodySmall)),
              ListTile(title: Text('Kyriale', style: theme.titleSmall)),
              option(
                l.chantByRubrics('Missa $assigned'),
                null,
                null,
                kyriale,
                (v) => kyriale = v,
              ),
              for (final m in book.kyriale)
                option(
                  [
                    'Missa ${m.number}',
                    if (m.name.isNotEmpty) m.name,
                  ].join(' · '),
                  m.use,
                  m.number,
                  kyriale,
                  (v) => kyriale = v,
                ),
              if (day.credo) ...[
                ListTile(title: Text('Credo', style: theme.titleSmall)),
                option(
                  l.chantByRubrics('Credo $defaultCredo'),
                  null,
                  null,
                  credo,
                  (v) => credo = v,
                ),
                for (final c in book.credos.keys)
                  option('Credo $c', null, c, credo, (v) => credo = v),
              ],
            ],
          ),
        );
      },
    ),
  );
}
