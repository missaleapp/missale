import 'package:flutter/material.dart';

import '../../core/added_prayers.dart';
import '../../core/calendar.dart';
import '../../core/labels.dart';
import '../../core/mass.dart';
import '../../l10n/app_localizations.dart';

/// A sheet to choose the prayers added to [day]'s Mass: one under one
/// conclusion with its own, one votive prayer (where the rubrics allow),
/// each list holding only what the Missal allows that day
/// ([addedPrayerAllowed]). [onChanged] is told of every choice; a votive
/// prayer the new joined one rules out is dropped.
Future<void> showAddedPrayersSheet(
  BuildContext context, {
  required MassDay day,
  required String lang,
  required PropersBook latin,
  required AddedPrayer? joined,
  required AddedPrayer? votive,
  required void Function(AddedPrayer? joined, AddedPrayer? votive) onChanged,
}) {
  final l = AppLocalizations.of(context);
  final votiveAllowed = allowsVotivePrayer(day);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheet) {
        void pick(void Function() f) {
          setSheet(() {
            f();
            if (votive case final v?
                when !addedPrayerAllowed(v, day, latin, joined: joined)) {
              votive = null;
            }
          });
          onChanged(joined, votive);
        }

        Widget option(
          String label,
          AddedPrayer? value,
          AddedPrayer? current,
          void Function(AddedPrayer?) set,
        ) => ListTile(
          dense: true,
          leading: Icon(
            value == current
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
          ),
          title: Text(label),
          onTap: () => pick(() => set(value)),
        );

        final theme = Theme.of(context).textTheme;
        final votives = [
          for (final a in votivePrayers)
            if (addedPrayerAllowed(a, day, latin, joined: joined)) a,
        ];
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.95,
          builder: (context, scroll) => ListView(
            controller: scroll,
            children: [
              ListTile(title: Text(l.addedPrayers, style: theme.titleMedium)),
              ListTile(title: Text(l.addedJoined, style: theme.titleSmall)),
              option(l.addedNone, null, joined, (v) => joined = v),
              for (final a in joinedPrayers)
                if (addedPrayerAllowed(a, day, latin))
                  option(
                    massLabel(a.label, lang),
                    a,
                    joined,
                    (v) => joined = v,
                  ),
              ListTile(
                title: Text(l.addedVotive, style: theme.titleSmall),
                subtitle: votiveAllowed ? null : Text(l.addedVotiveNotAllowed),
              ),
              if (votiveAllowed) ...[
                option(l.addedNone, null, votive, (v) => votive = v),
                // Grouped: the votive Masses', the Orationes diversae, the
                // Masses for the dead's.
                for (final (i, a) in votives.indexed) ...[
                  if (i == 0 || _group(a) != _group(votives[i - 1]))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        massLabel(_group(a), lang),
                        style: theme.labelLarge,
                      ),
                    ),
                  option(
                    massLabel(a.label, lang),
                    a,
                    votive,
                    (v) => votive = v,
                  ),
                ],
              ],
            ],
          ),
        );
      },
    ),
  );
}

/// The `labels.dart` key of the group a votive prayer is listed under.
String _group(AddedPrayer a) => deadPrayers.contains(a)
    ? 'occasions-dead'
    : diversaePrayers.contains(a)
    ? 'added-group-diversae'
    : 'added-group-votive';
