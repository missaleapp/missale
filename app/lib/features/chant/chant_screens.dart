import 'package:flutter/material.dart';

import '../../core/chant.dart';
import '../../data/missal_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/reader/paged_reader.dart';
import '../../ui/screen_metrics.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/score_view.dart';
import '../ordinary/section_view.dart';
import '../settings/settings.dart';

/// The Latin names of the Kyriale's parts, in their order.
const kyrialeParts = {
  'kyrie': 'Kyrie',
  'gloria': 'Gloria',
  'sanctus': 'Sanctus',
  'agnus': 'Agnus Dei',
  'ite': 'Ite, missa est',
  'iteAlleluia': 'Ite, missa est (Tempore paschali)',
  'benedicamus': 'Benedicamus Domino',
};

/// The library of chants: the Kyriale's Masses, the Credos, the Requiem,
/// the tones of the Mass and the prefaces, the Marian antiphons, hymns and
/// sequences.
class ChantLibraryScreen extends StatelessWidget {
  const ChantLibraryScreen({
    super.key,
    required this.settings,
    required this.repository,
  });

  final Settings settings;
  final MissalRepository repository;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.chantLibrary)),
      body: FutureBuilder<ChantBook>(
        future: repository.loadChant(),
        builder: (context, snap) {
          final book = snap.data;
          if (book == null) return const SizedBox.shrink();
          void open(String title, List<(String, int)> items) =>
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ChantScoresScreen(
                    title: title,
                    items: items,
                    settings: settings,
                    repository: repository,
                  ),
                ),
              );
          List<(String, int)> mass(KyrialeMass m) => [
            for (final MapEntry(:key, :value) in kyrialeParts.entries)
              if (m.parts[key] case final id?) (value, id),
          ];
          List<(String, int)> of(String category) => [
            for (final c in book.chants)
              if (c.category == category) (c.title, c.score),
          ];
          Widget section(String title, List<Widget> tiles) =>
              ExpansionTile(title: Text(title), children: tiles);
          ListTile tile(
            String title,
            String? subtitle,
            List<(String, int)> items,
          ) => ListTile(
            title: Text(title),
            subtitle: subtitle == null || subtitle.isEmpty
                ? null
                : Text(subtitle),
            onTap: () => open(title, items),
          );
          // A readable width on a wide screen, clear of Android's
          // navigation bar.
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: EdgeInsets.only(
                  bottom: 16 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  section(l.chantKyriale, [
                    for (final m in book.kyriale) tile(m.title, m.use, mass(m)),
                  ]),
                  section(l.chantCredo, [
                    for (final MapEntry(:key, :value) in book.credos.entries)
                      tile('Credo $key', null, [('Credo $key', value)]),
                  ]),
                  section(l.chantRequiem, [
                    tile(l.chantRequiem, null, of('requiem')),
                    for (final (t, id) in of('requiem'))
                      tile(t, null, [(t, id)]),
                  ]),
                  section(l.chantTones, [
                    for (final (t, id) in of('tones')) tile(t, null, [(t, id)]),
                  ]),
                  section(l.chantPrefaces, [
                    for (final MapEntry(key: name, value: tones)
                        in book.prefaces.entries)
                      tile(prefaceTitle(name), null, [
                        for (final MapEntry(key: tone, value: id)
                            in tones.entries)
                          ('${prefaceTitle(name)} · tonus $tone', id),
                      ]),
                  ]),
                  section(l.chantAntiphons, [
                    for (final (t, id) in of('antiphons'))
                      tile(t, null, [(t, id)]),
                  ]),
                  section(l.chantHymns, [
                    for (final (t, id) in of('hymns')) tile(t, null, [(t, id)]),
                  ]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The Missal's title of a preface, from the calendar's name for it.
String prefaceTitle(String name) =>
    const {
      'Communis': 'Præfatio communis',
      'Apostolis': 'De Apostolis',
      'Asc': 'De Ascensione Domini',
      'Maria': 'De B. Maria Virgine',
      'Regis': 'De D. N. Jesu Christo Rege',
      'Epi': 'De Epiphania Domini',
      'Nat': 'De Nativitate Domini',
      'Quad': 'De Quadragesima',
      'Cord': 'De sacratissimo Corde Jesu',
      'Quad5': 'De sancta Cruce',
      'Trinitate': 'De sanctissima Trinitate',
      'Joseph': 'De S. Joseph',
      'Spiritu': 'De Spiritu Sancto',
      'Pasch': 'Paschalis',
      'Defunctorum': 'Pro defunctis',
    }[name] ??
    name;

/// Scores one after the other ([items]: a heading and a score each), read
/// like a text: by scrolling, or page by page, breaking between systems.
class ChantScoresScreen extends StatefulWidget {
  const ChantScoresScreen({
    super.key,
    required this.title,
    required this.items,
    required this.settings,
    required this.repository,
  });

  final String title;
  final List<(String, int)> items;
  final Settings settings;
  final MissalRepository repository;

  @override
  State<ChantScoresScreen> createState() => _ChantScoresScreenState();
}

class _ChantScoresScreenState extends State<ChantScoresScreen> {
  Future<(ChantBook, Map<int, (ChantFile, List<String>)>)>? _loading;
  double? _width;

  /// The scores' drawings for a column [width] wide, loaded.
  Future<(ChantBook, Map<int, (ChantFile, List<String>)>)> _load(
    double width,
    double pxPerCm,
  ) async {
    final book = await widget.repository.loadChant();
    final out = <int, (ChantFile, List<String>)>{};
    for (final (_, id) in widget.items) {
      final file = book.scores[id]?.fileFor(width, pxPerCm: pxPerCm);
      if (file != null) {
        out[id] = (file, await widget.repository.loadScore(file));
      }
    }
    return (book, out);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      // Clear of the Android navigation bar, as the Mass is: in page mode
      // a page's last line and the page number would be under its buttons.
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            // The text column, as the reader lays it out (its margins, its
            // widest column).
            final margin = box.maxWidth < 500 ? 18.0 : 32.0;
            final width = (box.maxWidth - 2 * margin).clamp(0.0, 680.0);
            if (_width != width) {
              _width = width;
              _loading = _load(width, ScreenMetrics.pxPerCmOf(context));
            }
            return FutureBuilder(
              future: _loading,
              builder: (context, snap) {
                final data = snap.data;
                if (data == null) return const SizedBox.shrink();
                final (book, drawn) = data;
                return PagedReader(
                  pageMode: widget.settings.pageMode,
                  maxWidth: 680,
                  builder: (unit) => [
                    for (final (heading, id) in widget.items)
                      if (drawn[id] case (final file, final svg)) ...[
                        unit(SectionTitle(heading, null), keepWithNext: true),
                        if (book.scores[id] case final s?)
                          unit(
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                [
                                  if (s.mode != null) l.chantMode1(s.mode!),
                                  if (s.source != null)
                                    l.chantSource(s.source!),
                                ].join(' · '),
                                textAlign: TextAlign.center,
                                style: t.bodySmall?.copyWith(color: p.muted),
                              ),
                            ),
                            keepWithNext: true,
                          ),
                        ...scoreSystems(svg, file, width, system: unit),
                      ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
