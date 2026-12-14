import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/calendar.dart';
import '../core/chant.dart';
import '../core/guide.dart';
import '../core/knowledge.dart';
import '../core/line_store.dart';
import '../core/mass.dart';
import '../core/ordo.dart';

/// The missal's bundled texts: the Ordinary of the Mass
/// (`assets/data/ordo.LANG.json`), the calendar (`assets/data/calendar.jsonl`),
/// the Propers (`assets/data/propers.LANG.jsonl`) and the newcomers' guide
/// (`assets/guide/guide.json`).
class MissalRepository {
  MissalRepository([AssetBundle? bundle]) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final _cache = <String, Future<Ordo>>{};
  Future<Guide>? _guide;
  Future<MissalCalendar>? _calendar;
  final _propers = <String, Future<PropersBook>>{};

  Future<Ordo> load(String lang) => _cache.putIfAbsent(lang, () async {
    final raw = await _bundle.loadString('assets/data/ordo.$lang.json');
    return Ordo.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  });

  Future<PropersBook> loadPropers(String lang) => _propers.putIfAbsent(
    lang,
    () async =>
        PropersBook(lang, await _store('assets/data/propers.$lang.jsonl')),
  );

  Future<MissalCalendar> loadCalendar() =>
      _calendar ??= _store('assets/data/calendar.jsonl')
          .then(MissalCalendar.new);

  /// A line store: its bytes kept as they are, its header (the large part
  /// decoded at once) decoded off the UI thread for slow e-ink readers.
  Future<LineStore> _store(String asset) async {
    final data = await _bundle.load(asset);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    // Only the header line goes to the other isolate (it is copied there).
    final end = bytes.indexOf(0x0A);
    final head = Uint8List.fromList(
      Uint8List.sublistView(bytes, 0, end < 0 ? bytes.length : end),
    );
    return LineStore(
      bytes,
      header: await compute(LineStore.decodeHeader, head),
    );
  }

  Future<ChantBook>? _chant;
  final _scores = <String, Future<List<String>>>{};

  /// The chants (`assets/data/chant.json`).
  Future<ChantBook> loadChant() => _chant ??= _bundle
      .loadString('assets/data/chant.json')
      .then((raw) => compute(_chantBook, raw));

  static ChantBook _chantBook(String raw) =>
      ChantBook.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  /// A score's drawing (`assets/chant/`) as one SVG per system, each with
  /// its glyphs ([ChantBook.systems]).
  Future<List<String>> loadScore(ChantFile file) => _scores.putIfAbsent(
    file.file,
    () async => (await loadChant()).systems(
      await _bundle.loadString('assets/chant/${file.file}'),
      file,
    ),
  );

  /// The articles about the Mass (`knowledge.json`).
  Future<Knowledge> loadKnowledge() => _knowledge ??= _bundle
      .loadString('assets/guide/knowledge.json')
      .then(
        (raw) => Knowledge.fromJson(jsonDecode(raw) as Map<String, dynamic>),
      );
  Future<Knowledge>? _knowledge;

  Future<Guide> loadGuide() => _guide ??= _bundle
      .loadString('assets/guide/guide.json')
      .then((raw) => Guide.fromJson(jsonDecode(raw) as Map<String, dynamic>));
}
