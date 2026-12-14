/// What the reader shows: the rows of each section of the Ordinary, for a
/// form of the Mass and the reader's options.
library;

import 'guide.dart';
import 'mass.dart';
import 'ordo.dart';
import 'rows.dart';

/// The choices that decide which rows are shown. The reader builds them
/// from the settings; for the day's Mass, [day] decides the parts the day
/// leaves out (Gloria, Credo...).
class ReadingOptions {
  const ReadingOptions({
    required this.form,
    required this.guideLang,
    this.showRubrics = true,
    this.showActions = true,
    this.hideSilent = false,
    this.compact = false,
    this.propersOnly = false,
    this.translateSpoken = true,
    this.day,
  });

  final MassForm form;
  final DayRubrics? day;

  /// Language of the guide texts (cues, notes): the chosen translation.
  final String guideLang;
  final bool showRubrics, showActions, hideSilent;

  /// A prayer repeated word for word is shown once, with its count.
  final bool compact;

  /// The day's Mass without the Ordinary: only what the day's Propers fill.
  final bool propersOnly;

  /// Off: of the translation only the rubrics and headings are shown, the
  /// prayers in Latin alone.
  final bool translateSpoken;
}

/// Whether the section's heading is shown for [form].
bool sectionHasHeading(OrdoSection latin, MassForm form) =>
    latin.title.isNotEmpty && conditionHolds(latin.when, form);

/// Whether the section's title is shown above [display]. With only the
/// Propers, a section left empty has none, nor one whose text brings its own
/// heading (the Secret at the end of the solemn incensation).
bool sectionShowsTitle(
  OrdoSection latin,
  ReadingOptions o,
  List<DisplayRow> display,
) {
  if (!sectionHasHeading(latin, o.form)) return false;
  if (!o.propersOnly) return true;
  if (display.isEmpty) return false;
  final first = display.first.row;
  return !(first is SingleRow && first.line.kind == LineKind.heading);
}

/// [rows] with each run of a line repeated word for word, in one block, as
/// one row with its count ("Dómine, non sum dignus" thrice). A line that
/// differs stays apart: the third Agnus Dei ends "dona nobis pacem".
List<(ReaderRow, bool)> compactRows(List<(ReaderRow, bool)> rows) {
  final out = <(ReaderRow, bool)>[];
  for (final (row, start) in rows) {
    final (last, lastStart) = out.lastOrNull ?? (null, false);
    if (!start && row is PairRow && last is PairRow && _sameLatin(last, row)) {
      final kind = row.latin.first.kind;
      out.last = (
        PairRow(
          last.latin,
          last.other,
          anchor: last.anchor,
          times: last.times + 1,
          source: row.source ?? last.source,
          alternate:
              last.alternate ?? (kind == last.latin.first.kind ? null : kind),
        ),
        lastStart,
      );
    } else {
      out.add((row, start));
    }
  }
  return out;
}

bool _sameLatin(PairRow a, PairRow b) =>
    a.latin.length == b.latin.length &&
    Iterable.generate(a.latin.length)
        .every((i) => a.latin[i].text == b.latin[i].text);

/// The display rows of every section. A run of hidden silent prayers that
/// continues into a section whose heading is hidden (e.g. the Lavabo after
/// the Offertory at Low Mass) stays a single marker.
List<List<DisplayRow>> sectionDisplay(
  Ordo latin,
  Ordo? other,
  ReadingOptions o,
  Guide guide, {
  MassPropers? mass,
}) {
  final announcement = mass?.gospelAnnouncement;
  final propersOnly = o.propersOnly && mass != null;
  final out = <List<DisplayRow>>[];
  List<DisplayRow>? previous;
  for (var i = 0; i < latin.sections.length; i++) {
    final la = latin.sections[i], tr = other?.sections[i];
    final rows = <(ReaderRow, bool)>[];
    for (var j = 0; j < la.blocks.length; j++) {
      if (!conditionHolds(la.blocks[j].when, o.form, o.day)) {
        // Say why a part is missing (e.g. no Gloria or Credo at a Requiem).
        final note = guide.omittedNote(
          la.title,
          la.blocks[j].when,
          o.form,
          o.guideLang,
        );
        if (note != null && !propersOnly) {
          rows.add((
            SingleRow(OrdoLine(LineKind.rubric, note), other?.lang ?? 'la'),
            true,
          ));
        }
        continue;
      }
      final t = tr == null || j >= tr.blocks.length ? null : tr.blocks[j];
      final built = buildRows(
        la.blocks[j],
        t,
        other?.lang,
        showRubrics: o.showRubrics,
        translateSpoken: o.translateSpoken,
      );
      for (var k = 0; k < built.length; k++) {
        final row = built[k];
        // A text the day says before this line of the Ordinary.
        if (mass != null) {
          final latin = _latinText(row);
          for (final MapEntry(key: anchor, value: refs)
              in mass.day.insertions.entries) {
            if (latin == null || !latin.startsWith(anchor)) continue;
            for (final ref in refs) {
              for (final (n, (r, start)) in mass.part(ref).indexed) {
                rows.add((r, n == 0 || start));
              }
            }
          }
        }
        final filled = mass == null ? null : _fill(row, mass, announcement);
        if (propersOnly && (filled == null || _unchanging(row, mass))) {
          // A heading stays with the day's text it names ("Secreta").
          final names =
              row is SingleRow &&
              row.line.kind == LineKind.heading &&
              k + 1 < built.length &&
              _slot(built[k + 1]) != null;
          if (names) rows.add((row, k == 0));
        } else if (filled == null) {
          rows.add((row, k == 0));
        } else {
          for (final (n, (r, start)) in filled.indexed) {
            rows.add((r, (k == 0 && n == 0) || start));
          }
        }
      }
    }
    final display = guide.displayRows(
      la.title,
      o.compact ? compactRows(rows) : rows,
      o.form,
      showCues: o.showActions,
      hideSilent: o.hideSilent,
    );
    if (previous != null &&
        previous.isNotEmpty &&
        previous.last.row == null &&
        display.isNotEmpty &&
        display.first.row == null &&
        !sectionHasHeading(la, o.form)) {
      previous.last.cues.addAll(display.removeAt(0).cues);
    }
    // The sermon, if there is one, comes after the Gospel.
    if (guide.sermon case final sermon?
        when la.title == sermon.section && display.isNotEmpty && !propersOnly) {
      final lang = other?.lang ?? 'la';
      // The people's action (sit) at the first of them.
      var cue = o.showActions;
      void part(String title, String note) {
        display
          ..add((
            row: SingleRow(OrdoLine(LineKind.heading, title), lang),
            cues: <Cue>[],
            blockStart: true,
          ))
          ..add((
            row: SingleRow(OrdoLine(LineKind.rubric, note), lang),
            cues: [if (cue) sermon.cue],
            blockStart: false,
          ));
        cue = false;
      }

      // The Epistle and Gospel read in the vernacular, then the sermon.
      if (sermon.hasReadings) {
        part(
          sermon.readingsTitle(o.guideLang),
          sermon.readingsNote(o.guideLang),
        );
      }
      part(sermon.title(o.guideLang), sermon.note(o.guideLang));
    }
    out.add(display);
    if (display.isNotEmpty || sectionHasHeading(la, o.form)) previous = display;
  }
  return out;
}

/// The Ordinary's slot for the day's Propers that [row] is, if it is one.
OrdoLine? _slot(ReaderRow row) => switch (row) {
  SingleRow(:final line, :final latin) =>
    line.kind == LineKind.proper
        ? (latin ?? line)
        : latin?.kind == LineKind.proper
        ? latin
        : null,
  _ => null,
};

/// The Latin of [row]'s first line.
String? _latinText(ReaderRow row) => switch (row) {
  SingleRow(:final line, :final latin) => (latin ?? line).text,
  PairRow(:final latin) => latin.isEmpty ? null : latin.first.text,
};

/// Whether [row] is the slot of the Communicantes all ordinary days share.
bool _unchanging(ReaderRow row, MassPropers mass) =>
    _slot(row)?.text == 'communicantes' && mass.day.communicantes == 'common';

/// What a row of the Ordinary becomes in the day's Mass: a proper slot
/// is filled with the day's text, and the Gospel's "secúndum N." becomes
/// the day's announcement. Null keeps the row as it is.
List<(ReaderRow, bool)>? _fill(
  ReaderRow row,
  MassPropers mass,
  PairRow? announcement,
) {
  switch (row) {
    case SingleRow():
      final slot = _slot(row);
      return slot == null ? null : mass.fill(slot);
    case PairRow(:final latin) when announcement != null:
      final announces = latin.any(
        (l) => l.text.startsWith('Sequéntia') && l.text.endsWith('N.'),
      );
      return announces ? [(announcement, false)] : null;
    default:
      return null;
  }
}
