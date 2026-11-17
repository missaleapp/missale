import 'package:flutter/material.dart';

import '../../core/chant.dart';
import '../../core/guide.dart';
import '../../core/kyriale.dart';
import '../../core/ordo.dart';
import '../../core/rows.dart';
import '../../ui/reader/paged_reader.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/score_view.dart';

/// Where each part's score goes in the Ordinary: the Latin section title,
/// and phrases of the Latin line it comes before (none: the section's first
/// row, as for the Propers).
const chantAnchors = <String, (String, List<String>)>{
  'asperges': ('', ['Vidiaquam']),
  'introitus': ('Introitus', []),
  'kyrie': ('Kyrie', ['Kýrie, eléison']),
  'gloria': ('Kyrie', ['Glória in excélsis Deo']),
  'graduale': ('Graduale', []),
  'tractus': ('Graduale', ['Absólve, Dómine']),
  'sequentia': (
    'Graduale',
    ['Víctimæ pascháli', 'Veni, Sancte Spíritus', 'Dies iræ'],
  ),
  'credo': ('Credo', ['Credo in unum Deum']),
  'offertorium': ('Offertorium', ['Dómine Jesu Christe, Rex']),
  'preface': ('Præfatio', ['Per ómnia sǽcula sæculórum', 'Dóminus vobíscum']),
  'sanctus': ('Præfatio', ['Sanctus, Sanctus, Sanctus']),
  'pater': ('Preparatio Communionis', ['Pater noster, qui es']),
  'agnus': ('Preparatio Communionis', ['Agnus Dei, qui tollis']),
  'communio': ('Communio', []),
  'ite': (
    'Conclusio',
    ['Ite, Missa est', 'Benedicámus Dómino', 'Requiéscant in pace'],
  ),
  // The absolution after a Requiem.
  'libera': ('Post Missam', ['Líbera me, Dómine, de morte']),
  'paradisum': ('Post Missam', ['In paradísum dedúcant']),
};

/// The Latin name of a part as the chant's heading.
const chantPartNames = {
  'asperges': 'Asperges',
  'introitus': 'Introitus',
  'kyrie': 'Kyrie',
  'gloria': 'Gloria',
  'graduale': 'Graduale',
  'tractus': 'Tractus',
  'sequentia': 'Sequentia',
  'credo': 'Credo',
  'offertorium': 'Offertorium',
  'preface': 'Præfatio',
  'sanctus': 'Sanctus',
  'pater': 'Pater noster',
  'agnus': 'Agnus Dei',
  'communio': 'Communio',
  'ite': 'Ite, missa est',
  'libera': 'Libera me',
  'paradisum': 'In paradisum',
};

/// Where a part's words end before the end of their block: the Pater
/// noster's last sung line (the priest's "Amen" after it is silent).
const _lastSung = {
  'pater': 'Sed líbera nos',
  // The responsory to its last verse; the antiphon its one row.
  'libera': 'Réquiem ætérnam dona eis, Dómine: et lux',
  'paradisum': 'In paradísum dedúcant',
};

/// The day's chants in one section of the Mass: [before] gives what goes
/// before a row (a ♪ link, or the score's systems), each part once;
/// [inScore] says if a row's words are the score's just shown.
class SectionChant {
  SectionChant({
    required this.section,
    required this.day,
    required this.book,
    required this.inline,
    this.hideWords = false,
    required this.drawing,
    required this.open,
    required this.width,
  });

  final String section;
  final DayChants day;
  final ChantBook book;

  /// Scores in place (else links).
  final bool inline;

  /// With scores in place, leave out the words they already carry.
  final bool hideWords;

  /// The score's drawing and its systems' SVGs for the column, if loaded (null: not yet).
  final (ChantFile, List<String>)? Function(ChantScore score) drawing;

  /// Opens the score (a link's tap): its heading and score.
  final void Function(String heading, int score) open;

  /// The text column's width (the score spans it, side by side too).
  final double width;

  final _placed = <String>{}, _waiting = <String>{};

  /// The part whose words the following rows are, if they are left out.
  String? _sung;

  /// The heading of [part]'s score: its name, and the Mass or the Credo.
  String heading(String part) {
    final name = chantPartNames[part] ?? part;
    final mass = day.mass;
    return switch (part) {
      'kyrie' ||
      'gloria' ||
      'sanctus' ||
      'agnus' ||
      'ite' when mass != null => '$name · ${mass.title}',
      'credo' when day.credo != null => 'Credo ${day.credo}',
      _ => name,
    };
  }

  List<Widget> before(DisplayRow shown, ReaderUnit unit, BuildContext context) {
    final row = shown.row;
    if (row == null) return const [];
    if (shown.blockStart) _sung = null;
    // A rubric naming the part ("dicit: Credo in unum Deum") is read first.
    final introduces =
        row is SingleRow &&
        (row.line.kind == LineKind.heading || row.line.kind == LineKind.rubric);
    final out = <Widget>[];
    for (final MapEntry(key: part, value: id) in day.scores.entries) {
      if (_placed.contains(part)) continue;
      final (sec, phrases) = chantAnchors[part] ?? ('?', const <String>[]);
      if (sec != section) continue;
      final here =
          phrases.isEmpty ||
          _waiting.contains(part) ||
          row.latinLines.any((l) => phrases.any(l.text.contains));
      if (!here) continue;
      if (introduces) {
        _waiting.add(part);
        continue;
      }
      _placed.add(part);
      _sung = null;
      final score = book.scores[id];
      if (score == null) continue;
      final widgets = _widgets(part, score, unit, context);
      if (inline && hideWords && widgets.isNotEmpty) _sung = part;
      out.addAll(widgets);
    }
    return out;
  }

  /// Whether [shown]'s words are those of the score before it, to be left
  /// out. Asked after [before], row by row; rubrics stay.
  bool inScore(DisplayRow shown) {
    final part = _sung, row = shown.row;
    if (part == null) return false;
    // The marks between its stanzas (the Dies iræ's "· ✠ ·") go with them.
    if (row is SingleRow && row.line.kind == LineKind.separator) return true;
    if (row is! PairRow) return false;
    final last = _lastSung[part];
    if (last != null && row.latinLines.any((l) => l.text.contains(last))) {
      _sung = null;
    }
    return true;
  }

  List<Widget> _widgets(
    String part,
    ChantScore score,
    ReaderUnit unit,
    BuildContext context,
  ) {
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    final title = heading(part);
    final link = Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => open(title, score.id),
        icon: Icon(Icons.music_note_outlined, color: p.rubric, size: 20),
        label: Text(title, style: t.bodyMedium?.copyWith(color: p.rubric)),
      ),
    );
    if (!inline) return [unit(link, keepWithNext: true)];
    // The score in the text needs no link to itself; it shows once loaded.
    final drawn = drawing(score);
    if (drawn == null) return const [];
    final (file, svg) = drawn;
    return [
      ...scoreSystems(svg, file, width, system: unit),
      unit(const SizedBox(height: 8)),
    ];
  }
}
