/// Guide for newcomers (`assets/guide/guide.json`, hand-written): the
/// people's actions (cues), an explanation of each part of the Mass, and
/// which prayers the priest says in silence.
library;

import 'languages.dart';
import 'ordo.dart';
import 'rows.dart';

/// The text in [lang], or in [guideFallback] when the guide has no
/// translation for it.
String _pick(Map<String, dynamic>? texts, String lang) =>
    (texts?[lang] ?? texts?[guideFallback] ?? '') as String;

class Cue {
  const Cue({
    required this.section,
    required this.match,
    required this.forms,
    required this.actions,
    required this.note,
  });

  /// Latin section title the cue belongs to.
  final String section;

  /// Text contained in the Latin line the cue is anchored to.
  final String match;

  /// Forms of the Mass the cue applies to (empty = all).
  final Set<MassForm> forms;

  final List<String> actions;
  final Map<String, dynamic>? note;

  factory Cue.fromJson(Map<String, dynamic> j) => Cue(
    section: j['section'] as String,
    match: j['match'] as String,
    forms: {
      for (final f in (j['forms'] as List?) ?? const [])
        MassForm.values.byName(f as String),
    },
    actions: [for (final a in (j['actions'] as List?) ?? const []) a as String],
    note: j['note'] as Map<String, dynamic>?,
  );

  bool appliesTo(MassForm form) => forms.isEmpty || forms.contains(form);
}

/// A people's action at its place inside a prayer (bow at "Jesu Christe",
/// strike the breast at "mea culpa"): shown in the Latin text, before each
/// occurrence of [at] in the lines of [section] that contain [line].
class Mark {
  const Mark({
    required this.section,
    required this.at,
    required this.action,
    this.line,
    this.forms = const {},
  });

  final String section, at, action;

  /// Text the line must contain (default: [at]).
  final String? line;
  final Set<MassForm> forms;

  factory Mark.fromJson(Map<String, dynamic> j) => Mark(
    section: j['section'] as String,
    at: j['at'] as String,
    action: j['action'] as String,
    line: j['line'] as String?,
    forms: {
      for (final f in (j['forms'] as List?) ?? const [])
        MassForm.values.byName(f as String),
    },
  );

  bool appliesTo(MassForm form) => forms.isEmpty || forms.contains(form);
}

/// The place for the sermon, after the Gospel: the Epistle and Gospel read
/// in the vernacular, then the sermon, each a heading and a note; the
/// people's action at the first.
class Sermon {
  const Sermon(
    this.section,
    this._title,
    this._note,
    this.cue, [
    this._readingsTitle,
    this._readingsNote,
  ]);

  /// Latin title of the section it follows.
  final String section;
  final Map<String, dynamic> _title, _note;
  final Map<String, dynamic>? _readingsTitle, _readingsNote;

  /// The people's action (sit).
  final Cue cue;

  String title(String lang) => _pick(_title, lang);
  String note(String lang) => _pick(_note, lang);

  /// The readings in the vernacular before the sermon, if the guide has
  /// them: their heading and note.
  bool get hasReadings => _readingsTitle != null && _readingsNote != null;
  String readingsTitle(String lang) => _pick(_readingsTitle!, lang);
  String readingsNote(String lang) => _pick(_readingsNote!, lang);

  factory Sermon.fromJson(Map<String, dynamic> j) {
    final readings = j['readings'] as Map<String, dynamic>?;
    return Sermon(
      j['section'] as String,
      j['title'] as Map<String, dynamic>,
      j['note'] as Map<String, dynamic>,
      Cue(
        section: j['section'] as String,
        match: '',
        forms: const {},
        actions: [for (final a in j['actions'] as List) a as String],
        note: null,
      ),
      readings?['title'] as Map<String, dynamic>?,
      readings?['note'] as Map<String, dynamic>?,
    );
  }
}

/// A row as displayed: a reader row, or the marker standing for a run of
/// hidden silent prayers. [cues] are the people's actions shown above it.
typedef DisplayRow = ({ReaderRow? row, List<Cue> cues, bool blockStart});

class Guide {
  const Guide(
    this._actions,
    this.cues,
    this._explanations,
    this._silent,
    this._silentMarker, [
    this._inlineRubrics = const {},
    this._omitted = const [],
    this.marks = const [],
    this.sermon,
  ]);

  final Map<String, dynamic> _actions;
  final List<Cue> cues;
  final Map<String, dynamic> _explanations;

  /// Latin section title -> anchors of the prayers said in silence.
  final Map<String, List<String>> _silent;
  final Map<String, dynamic> _silentMarker;

  /// Latin inline rubric -> its translations.
  final Map<String, dynamic> _inlineRubrics;

  /// Notes shown in place of a block a form leaves out (see guide.json).
  final List<dynamic> _omitted;

  /// The people's actions inside the prayers (see [Mark]).
  final List<Mark> marks;

  /// Where the sermon may be preached, if the guide says.
  final Sermon? sermon;

  factory Guide.fromJson(Map<String, dynamic> j) {
    final silent = <String, List<String>>{};
    for (final s in (j['silent'] as List?) ?? const []) {
      (silent[s['section'] as String] ??= []).add(s['match'] as String);
    }
    return Guide(
      j['actions'] as Map<String, dynamic>,
      [
        for (final c in j['cues'] as List)
          Cue.fromJson(c as Map<String, dynamic>),
      ],
      j['explanations'] as Map<String, dynamic>,
      silent,
      (j['silentMarker'] as Map<String, dynamic>?) ?? const {},
      (j['inlineRubrics'] as Map<String, dynamic>?) ?? const {},
      (j['omitted'] as List?) ?? const [],
      [
        for (final m in (j['marks'] as List?) ?? const [])
          Mark.fromJson(m as Map<String, dynamic>),
      ],
      switch (j['sermon']) {
        final Map<String, dynamic> m => Sermon.fromJson(m),
        _ => null,
      },
    );
  }

  String actionLabel(String action, String lang) =>
      _pick(_actions[action] as Map<String, dynamic>?, lang);

  /// The sign that stands for [action] inside the prayers ("↓" bow the
  /// head), if it has one.
  String? actionSymbol(String action) =>
      (_actions[action] as Map<String, dynamic>?)?['symbol'] as String?;

  /// The actions that have a sign, in the guide's order.
  Iterable<String> get symbolActions =>
      _actions.keys.where((a) => actionSymbol(a) != null);

  String noteText(Cue cue, String lang) => _pick(cue.note, lang);

  String silentMarker(String lang) => _pick(_silentMarker, lang);

  /// The note explaining why [form] leaves out the block with condition
  /// [when] in this section (e.g. no Credo at a Requiem), or null.
  String? omittedNote(
    String latinTitle,
    String? when,
    MassForm form,
    String lang,
  ) {
    for (final o in _omitted) {
      final m = o as Map<String, dynamic>;
      if (m['section'] == latinTitle &&
          m['when'] == when &&
          (m['forms'] as List).contains(form.name)) {
        return _pick(m['note'] as Map<String, dynamic>, lang);
      }
    }
    return null;
  }

  /// A Latin inline rubric (the priest's action inside the text) in [lang],
  /// or null if it has no translation.
  String? inlineRubric(String latin, String lang) {
    final t = _inlineRubrics[latin] as Map<String, dynamic>?;
    return t == null ? null : _pick(t, lang);
  }

  /// The people's actions inside a Latin line of [latinTitle]'s section:
  /// each place in [text] (its index) with the actions done there, in order.
  List<(int, List<String>)> marksIn(
    String latinTitle,
    String text,
    MassForm form,
  ) {
    final at = <int, List<String>>{};
    for (final m in marks) {
      if (m.section != latinTitle || !m.appliesTo(form)) continue;
      if (!text.contains(m.line ?? m.at)) continue;
      for (var i = text.indexOf(m.at); i >= 0; i = text.indexOf(m.at, i + 1)) {
        (at[i] ??= []).add(m.action);
      }
    }
    return [for (final i in at.keys.toList()..sort()) (i, at[i]!)];
  }

  /// Explanation of the section with this Latin title, or null.
  String? explanation(String latinTitle, String lang) {
    final e = _explanations[latinTitle] as Map<String, dynamic>?;
    return e == null ? null : _pick(e, lang);
  }

  /// Whether [row] is a prayer the priest says in silence.
  bool isSilent(String latinTitle, ReaderRow row) {
    final anchors = _silent[latinTitle];
    if (anchors == null || row is! PairRow && row is! SingleRow) return false;
    if (row is SingleRow && row.line.kind == LineKind.rubric) return false;
    return row.latinLines.any((l) => anchors.any(l.text.contains));
  }

  /// Attaches the section's cues to the first visible row whose Latin text
  /// contains the cue's anchor. Returns row index -> cues.
  Map<int, List<Cue>> cuesFor(
    String latinTitle,
    List<ReaderRow> rows,
    MassForm form,
  ) {
    final out = <int, List<Cue>>{};
    for (final cue in cues) {
      if (cue.section != latinTitle || !cue.appliesTo(form)) continue;
      final i = rows.indexWhere(
        (r) => r.latinLines.any((l) => l.text.contains(cue.match)),
      );
      if (i >= 0) (out[i] ??= []).add(cue);
    }
    return out;
  }

  /// The rows of a section as displayed. With [hideSilent], each run of
  /// silent prayers (with the rubrics leading into it) collapses into one
  /// marker row that keeps the run's cues, e.g. the bell at Hanc igitur.
  List<DisplayRow> displayRows(
    String latinTitle,
    List<(ReaderRow, bool)> rows,
    MassForm form, {
    required bool showCues,
    required bool hideSilent,
  }) {
    final cueMap = showCues
        ? cuesFor(latinTitle, [for (final (r, _) in rows) r], form)
        : const <int, List<Cue>>{};
    final silent = [
      for (final (r, _) in rows) hideSilent && isSilent(latinTitle, r),
    ];
    // A rubric (or separator) belongs to a silent prayer when the next
    // prayer after it is silent.
    for (var i = rows.length - 1; i >= 0; i--) {
      final r = rows[i].$1;
      final lead =
          r is SingleRow &&
          (r.line.kind == LineKind.rubric || r.line.kind == LineKind.separator);
      if (hideSilent && lead && i + 1 < rows.length && silent[i + 1]) {
        silent[i] = true;
      }
    }
    final out = <DisplayRow>[];
    for (var i = 0; i < rows.length; i++) {
      final cues = cueMap[i] ?? const <Cue>[];
      if (!silent[i]) {
        out.add((row: rows[i].$1, cues: cues, blockStart: rows[i].$2));
      } else if (i == 0 || !silent[i - 1]) {
        out.add((row: null, cues: [...cues], blockStart: rows[i].$2));
      } else {
        out.last.cues.addAll(cues);
      }
    }
    return out;
  }
}
