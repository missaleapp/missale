/// Checks this missal's own German translations against the Schott of 1962,
/// as the Abbey of Mariawald gives it online (mariawalder-messbuch.de/as62:
/// Latin and German of every Mass, `<div class="LT">` and `class="DT"` on a
/// page per part). Under copyright, for private use: read to compare only,
/// never shipped, and its words are not copied into the report (each text
/// links to the page instead).
///
/// Each of our texts is found by its Latin among Schott's pages (a probe of
/// its letters, as `missalLetters` writes them), and confirmed where at
/// least [confirmedAt] of our content words are in Schott's German of that
/// Latin. A control (each text against the German of an unrelated one of
/// the same kind) shows what chance scores. A low score is no evidence of an
/// error: Schott translates freely, and another word for the same thing
/// does not count.
///
///     dart run bin/check_schott1962.dart ../app/assets/data \
///       ../data/sources/mariawald/pages OUT.md OUT.json
library;

import 'dart:convert';
import 'dart:io';

import 'package:missale_tools/line_store.dart';
import 'package:missale_tools/missal_fill.dart' show missalLetters;
import 'package:path/path.dart' as p;

import 'check_old_missals.dart' show stems;

const _ownNote = 'Übersetzung dieses Messbuchs';
const confirmedAt = 0.6;
const _site = 'https://mariawalder-messbuch.de/as62/';

/// A part page: its Latin's letters, its German, its address.
class _Page {
  _Page(this.url, this.latin, this.german);
  final String url, latin, german;
}

/// Letters to compare, as `missalLetters` writes them, "sollemn" and
/// "solemn" alike (ours keeps the double l, Schott's site mostly not).
String _letters(String s) => missalLetters(s).replaceAll('sollemn', 'solemn');

String _plain(String html) => html
    // The initial set apart ("<span class="FC">R</span>edime") joined to
    // its word, before the verse marks (a bare "V", "R") are left out.
    .replaceAllMapped(
      RegExp(r'<span class="FC">\s*(\w)\s*</span>', caseSensitive: false),
      (m) => m[1]!,
    )
    .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' ')
    .replaceAll(RegExp(r'<[^>]+>'), ' ')
    .replaceAll('&aelig;', 'æ')
    .replaceAll('&oelig;', 'œ')
    .replaceAll('&auml;', 'ä')
    .replaceAll('&ouml;', 'ö')
    .replaceAll('&uuml;', 'ü')
    .replaceAll('&Auml;', 'Ä')
    .replaceAll('&Ouml;', 'Ö')
    .replaceAll('&Uuml;', 'Ü')
    .replaceAll('&szlig;', 'ß')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll(RegExp(r'&#?\w+;'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

List<_Page> _readPages(String dir) {
  final div = RegExp(
    r'<div class="(LT|DT)">(.*?)</div>',
    dotAll: true,
    caseSensitive: false,
  );
  final out = <_Page>[];
  for (final f in Directory(dir).listSync().whereType<File>()) {
    final name = p.basename(f.path);
    if (!name.endsWith('.html') || name.endsWith('node1.html')) continue;
    final html = f.readAsStringSync();
    final la = StringBuffer(), de = StringBuffer();
    for (final m in div.allMatches(html)) {
      // Without its verse marks, a bare "V" or "R" before a versicle.
      final text = _plain(m[2]!).replaceAll(RegExp(r'(^|\s)[VR](?=\s)'), ' ');
      // Its Latin without what it puts in parentheses: citations, and
      // Paschaltide's alleluias, "(Alleluja, alleluja.)", as ours leaves them out.
      if (m[1]!.toUpperCase() == 'LT') {
        la.write(' ${text.replaceAll(RegExp(r'\([^)]*\)'), ' ')}');
      } else {
        de.write(' $text');
      }
    }
    if (la.isEmpty || de.isEmpty) continue;
    // pages/advzeit_advqfr_node3.html → advzeit/advqfr/node3.html
    final at = name.lastIndexOf('node');
    final url =
        _site + name.substring(0, at).replaceAll('_', '/') + name.substring(at);
    out.add(_Page(url, _letters(la.toString()), de.toString()));
  }
  return out;
}

double _share(Set<String> a, Set<String> b) =>
    a.isEmpty ? 0 : a.intersection(b).length / a.length;

class _Text {
  _Text(this.section, this.letters, this.ours, {this.line});
  final String section, letters, ours;

  /// For a line of a ceremony, its number in the block.
  final int? line;
  final refs = <String>[];
  var pages = <_Page>[];
  var score = 0.0;
}

/// Holy Week's ceremonies are a block of ours and many pages of Schott's:
/// compared line by line, each Latin line with its German.
bool _ceremony(String section) => RegExp(
  r'^(Prelude|Munda Cor Passionis|Maundi|Post Missam)$',
).hasMatch(section);

/// The pages that have most of [letters]: probes of 20 letters every 15
/// (a few letters may differ, as on the site's transcription: "nos
/// derelinquat" for "non", a Saint's name for our "N."), the pages with the
/// most of them, if they have at least half.
List<_Page> _find(String letters, List<_Page> pages) {
  final l = letters;
  if (l.length < 25) return const [];
  final probes = [
    for (var i = 5; i + 20 <= l.length - 5 || i == 5; i += 15)
      l.substring(i, i + 20 > l.length ? l.length : i + 20),
  ];
  // Which probes each page has.
  final has = <_Page, Set<int>>{};
  for (final pg in pages) {
    final s = {
      for (var i = 0; i < probes.length; i++)
        if (pg.latin.contains(probes[i])) i,
    };
    if (s.isNotEmpty) has[pg] = s;
  }
  // A block of ours may be two of Schott's pages (a Gradual and its Tract,
  // the Requiem's Gradual with its Sequence): the pages with most of the
  // probes, then those that add most of the rest, three rounds at most,
  // each adding at least two (pages of one text in several Masses alike).
  final chosen = <_Page>[];
  final covered = <int>{};
  for (var round = 0; round < 3; round++) {
    var best = 0;
    for (final s in has.values) {
      final n = s.difference(covered).length;
      if (n > best) best = n;
    }
    if (best < (round == 0 ? 1 : 2)) break;
    final add = [
      for (final MapEntry(key: pg, value: s) in has.entries)
        if (!chosen.contains(pg) && s.difference(covered).length == best) pg,
    ];
    chosen.addAll(add);
    for (final pg in add) {
      covered.addAll(has[pg]!);
    }
  }
  return covered.length * 2 < probes.length ? const [] : chosen;
}

void main(List<String> argv) {
  final [data, pagesDir, mdPath, jsonPath] = argv;
  final pages = _readPages(pagesDir);
  stdout.writeln('${pages.length} Schott pages with Latin and German');
  final la = readPropers('$data/propers.la.jsonl');
  final de = readPropers('$data/propers.de.jsonl');
  Map<String, dynamic> sections(Object? f) =>
      ((f as Map?)?['sections'] as Map?)?.cast<String, dynamic>() ?? {};
  String spoken(Map b) {
    final lines = (b['lines'] as List).cast<Map>();
    final n = lines.length - ((b['conclusion'] as int?) ?? 0);
    return [
      for (final l in lines.take(n))
        if (!const {'rubric', 'separator'}.contains(l['k'])) l['t'] as String,
    ].join(' ');
  }

  final byText = <String, _Text>{};
  for (final MapEntry(key: id, value: f) in de.entries) {
    for (final MapEntry(key: name, value: b) in sections(f).entries) {
      if ((b as Map)['source'] != _ownNote) continue;
      final lb = sections(la[id])[name] as Map?;
      if (lb == null) continue;
      // Without Paschaltide's alleluias (Schott prints them only in its
      // Paschaltide Masses) and inline rubrics, which Schott has not.
      String clean(String t) => t
          .replaceAll(RegExp('⦅[^⦆]*⦆'), ' ')
          .replaceAll(RegExp('⟦[^⟧]*⟧'), ' ');
      // Holy Week's Masses line by line too (each verse of a chant, each
      // prayer), besides the text as a whole: a line Schott confirms is
      // read, though the text's others are not.
      final holyWeek = id.startsWith('Tempora/Quad6') && !_ceremony(name);
      if (_ceremony(name) || holyWeek) {
        // Line by line: the German is laid out as the Latin.
        final ll = (lb['lines'] as List).cast<Map>();
        final gl = (b['lines'] as List).cast<Map>();
        if (ll.length != gl.length) continue;
        for (var i = 0; i < ll.length; i++) {
          if (const {'rubric', 'separator'}.contains(ll[i]['k'])) continue;
          final latin = clean(ll[i]['t'] as String);
          final ours = gl[i]['t'] as String;
          // A line of a few words ("Et cum spiritu tuo", "Flectamus genua")
          // agrees with any page by chance: judged from 8 content words.
          if (_letters(latin).length < 25 || stems(ours).length < 8) continue;
          (byText['$id|$name|$i'] ??= _Text(
            name,
            _letters(latin),
            ours,
            line: i,
          )).refs.add('$id [$name]');
        }
        if (!holyWeek) continue;
      }
      final latin = clean(spoken(lb));
      final ours = spoken(b);
      if (latin.isEmpty || ours.isEmpty) continue;
      (byText['$latin|$ours'] ??= _Text(
        name,
        _letters(latin),
        ours,
      )).refs.add('$id [$name]');
    }
  }
  final texts = byText.values.toList()
    ..sort((a, b) => a.refs.first.compareTo(b.refs.first));
  for (final t in texts) {
    t.pages = _find(t.letters, pages);
    if (t.pages.isEmpty) continue;
    t.score = _share(
      stems(t.ours),
      stems(t.pages.map((pg) => pg.german).join(' ')),
    );
  }
  final found = texts.where((t) => t.pages.isNotEmpty).toList();

  // The control: each text against the German of an unrelated one of its
  // kind (prayers, chants and readings, a ceremony's lines).
  final prayer = RegExp('Oratio|Secreta|Postcommunio|Super');
  String kindOf(_Text t) => t.line != null
      ? 'ceremony lines'
      : prayer.hasMatch(t.section)
      ? 'prayers'
      : 'chants and readings';
  for (final kind in const [
    'prayers',
    'chants and readings',
    'ceremony lines',
  ]) {
    final group = found.where((t) => kindOf(t) == kind).toList();
    if (group.isEmpty) continue;
    var above = 0, n = 0;
    for (var i = 0; i < group.length; i++) {
      for (final step in const [7, 31, 97]) {
        final other = group[(i + step) % group.length];
        if (identical(other, group[i])) continue;
        n++;
        if (_share(
              stems(group[i].ours),
              stems(other.pages.map((pg) => pg.german).join(' ')),
            ) >=
            confirmedAt) {
          above++;
        }
      }
    }
    stdout.writeln(
      '$kind: ${group.length} found; '
      'control reaching $confirmedAt: '
      '${(100 * above / n).toStringAsFixed(1)}%',
    );
  }
  final confirmed = found.where((t) => t.score >= confirmedAt).toList();
  final doubtful = found.where((t) => t.score < confirmedAt).toList()
    ..sort((a, b) => a.score.compareTo(b.score));
  final out = StringBuffer()
    ..writeln('# This missal\'s German against the Schott of 1962')
    ..writeln()
    ..writeln(
      'Generated by `tools/bin/check_schott1962.dart`: each text of this '
      'missal\'s own German, found by its Latin in the Schott of 1962 as the '
      'Abbey of Mariawald gives it (mariawalder-messbuch.de, under copyright: '
      'compared only, its words not copied here; each text links to the '
      'page). Confirmed: at least $confirmedAt of our content words in '
      'Schott\'s German. ${texts.length} own texts; ${found.length} found in '
      'Schott; ${confirmed.length} confirmed.',
    );
  void list(String title, List<_Text> l) {
    out
      ..writeln()
      ..writeln('## $title (${l.length})');
    for (final t in l) {
      out
        ..writeln()
        ..writeln(
          '- ${t.refs.join('; ')}${t.line == null ? '' : ', line ${t.line! + 1}'} '
          '(${t.score.toStringAsFixed(2)}): '
          '${t.pages.map((pg) => pg.url).toSet().join(' ')}',
        )
        ..writeln('  - ours: ${t.ours}');
    }
  }

  list('Not confirmed: to read beside Schott', doubtful);
  list('Confirmed', confirmed);
  // A ceremony is confirmed when every line of it Schott has is, and its
  // lines Schott has not are listed (a reviewer reads those).
  final json = <String, Object>{};
  final ceremonies = <String, List<_Text>>{};
  for (final t in texts) {
    for (final r in t.refs) {
      if (t.line != null) {
        (ceremonies[r] ??= []).add(t);
      } else if (t.pages.isNotEmpty) {
        json[r] = {
          'status': t.score >= confirmedAt ? 'confirmed' : 'unconfirmed',
          'score': double.parse(t.score.toStringAsFixed(2)),
          'schott': t.pages.map((pg) => pg.url).toSet().toList(),
        };
      }
    }
  }
  out
    ..writeln()
    ..writeln('## Ceremonies, line by line');
  for (final MapEntry(key: r, value: lines) in ceremonies.entries) {
    final ok = lines.where((t) => t.pages.isNotEmpty && t.score >= confirmedAt);
    final low = lines.where((t) => t.pages.isNotEmpty && t.score < confirmedAt);
    final none = lines.where((t) => t.pages.isEmpty);
    out
      ..writeln()
      ..writeln(
        '- $r: ${lines.length} lines; ${ok.length} confirmed, ${low.length} '
        'not confirmed, ${none.length} not in Schott',
      );
    for (final t in [...low, ...none]) {
      out.writeln(
        '  - line ${t.line! + 1}${t.pages.isEmpty ? ' (not in Schott)' : ' (${t.score.toStringAsFixed(2)})'}: ${t.ours}',
      );
    }
    // A Mass's section has its verdict as a whole: its lines add to it.
    if (json[r] case final Map whole) {
      whole['confirmedTexts'] = [for (final t in ok) t.ours];
      continue;
    }
    json[r] = {
      'status': low.isEmpty && none.isEmpty ? 'confirmed' : 'unconfirmed',
      'lines': {
        'confirmed': ok.length,
        'unconfirmed': low.length,
        'notInSchott': none.length,
      },
      // The German lines Schott confirms (review_data.dart leaves them out).
      'confirmedTexts': [for (final t in ok) t.ours],
    };
  }
  File(mdPath).writeAsStringSync(out.toString());
  File(
    jsonPath,
  ).writeAsStringSync(const JsonEncoder.withIndent(' ').convert(json));
  stdout.writeln(
    'own ${texts.length}, found ${found.length}, confirmed '
    '${confirmed.length}, not confirmed ${doubtful.length}, not found '
    '${texts.length - found.length}',
  );
}
