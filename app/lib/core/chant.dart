/// The chants (`assets/data/chant.json`, made by `tools/bin/import_chant.dart`):
/// the scores, engraved with Gregorio, one per width and notation (stored
/// compact, [ChantBook.systems] makes each line an SVG),
/// with the vertical band of each system (line of music); the Kyriale's
/// Masses, the Credos, the Missal's prefaces, and the other chants of the
/// library. A score's glyphs are kept once for all (`glyphs`): the app puts
/// the ones a score uses back into its `<defs>` ([ChantBook.svg]).
library;

/// One drawing of a score: its file, size (viewBox units) and systems.
class ChantFile {
  const ChantFile(this.file, this.width, this.height, this.bands);

  factory ChantFile.fromJson(Map<String, dynamic> j) => ChantFile(
    j['file'] as String,
    (j['width'] as num).toDouble(),
    (j['height'] as num).toDouble(),
    [
      for (final s in j['systems'] as List)
        (((s as List)[0] as num).toDouble(), (s[1] as num).toDouble()),
    ],
  );

  final String file;
  final double width, height;

  /// Each system's band: top and height, in the viewBox's units.
  final List<(double, double)> bands;
}

class ChantScore {
  const ChantScore({
    required this.id,
    required this.incipit,
    required this.mode,
    required this.source,
    required this.transcriber,
    required this.vatican,
    required this.files,
    this.widthsCm = const {'n': 9, 'm': 12, 'w': 15},
  });

  /// GregoBase's id.
  final int id;
  final String incipit;
  final String? mode, source, transcriber;

  /// From a Vatican edition; else from a Solesmes book, drawn in the Vatican
  /// notation (its rhythmic signs, Solesmes' own work, left out).
  final bool vatican;

  /// Width key (`n` narrow, `m` middle, `w` wide) → the drawing.
  final Map<String, ChantFile> files;

  /// Width key → the line width it was engraved at, in cm (chant.json's
  /// `widths`).
  final Map<String, double> widthsCm;

  /// The drawing for a column [columnWidth] logical pixels wide, [pxPerCm]
  /// to the cm: the widest engraving the column shows at no less than
  /// [minScale] of its engraved size, else the narrowest (a phone shows it
  /// smaller). So the notes keep about their printed size on a 7" reader as
  /// on a tablet.
  ChantFile? fileFor(
    double columnWidth, {
    double pxPerCm = 160 / 2.54,
    double minScale = 0.85,
  }) {
    final byWidth = files;
    if (byWidth.isEmpty) return null;
    final columnCm = columnWidth / pxPerCm;
    final keys = byWidth.keys.toList()
      ..sort((a, b) => (widthsCm[a] ?? 0).compareTo(widthsCm[b] ?? 0));
    final fits = keys.where((k) => columnCm / (widthsCm[k] ?? 1) >= minScale);
    return byWidth[fits.isEmpty ? keys.first : fits.last];
  }
}

/// A Mass of the Kyriale: its parts' scores by GregoBase id.
class KyrialeMass {
  const KyrialeMass(this.number, this.name, this.use, this.parts);

  factory KyrialeMass.fromJson(Map<String, dynamic> j) => KyrialeMass(
    j['mass'] as String,
    j['name'] as String? ?? '',
    j['use'] as String? ?? '',
    {
      for (final p in const [
        'kyrie',
        'gloria',
        'sanctus',
        'agnus',
        'ite',
        'iteAlleluia',
        'benedicamus',
      ])
        if (j[p] is int) p: j[p] as int,
    },
  );

  /// `I` … `XVIII`.
  final String number;

  /// Its name from the Kyrie's trope (`Cum jubilo`), or empty.
  final String name;

  /// When the Kyriale assigns it (Latin).
  final String use;
  final Map<String, int> parts;

  String get title => name.isEmpty ? 'Missa $number' : 'Missa $number · $name';
}

/// A chant of the library outside the Kyriale (`chants` in chant.json).
class LibraryChant {
  const LibraryChant(
    this.key,
    this.title,
    this.category,
    this.score, {
    this.part,
    this.use,
  });

  factory LibraryChant.fromJson(Map<String, dynamic> j) => LibraryChant(
    j['id'] as String,
    j['title'] as String,
    j['category'] as String,
    j['gregobase'] as int,
    part: j['part'] as String?,
    use: j['use'] as String?,
  );

  final String key, title, category;
  final int score;

  /// The Mass part it sings (`asperges`, `introitus`...), if any.
  final String? part;
  final String? use;
}

class ChantBook {
  ChantBook._(
    this.scores,
    this.kyriale,
    this.credos,
    this.chants,
    this.prefaces,
    this._glyphs,
  );

  factory ChantBook.fromJson(Map<String, dynamic> j) {
    final widths = {
      for (final MapEntry(:key, :value)
          in (j['widths'] as Map<String, dynamic>? ?? const {}).entries)
        key: (value as num).toDouble(),
    };
    final scores = <int, ChantScore>{};
    for (final MapEntry(:key, :value)
        in (j['scores'] as Map<String, dynamic>).entries) {
      final s = value as Map<String, dynamic>;
      scores[int.parse(key)] = ChantScore(
        id: int.parse(key),
        incipit: s['incipit'] as String,
        mode: s['mode'] as String?,
        source: s['source'] as String?,
        transcriber: s['transcriber'] as String?,
        vatican: s['vatican'] as bool? ?? true,
        widthsCm: widths.isEmpty ? const {'n': 9, 'w': 15} : widths,
        files: {
          for (final MapEntry(key: w, value: f)
              in (s['files'] as Map<String, dynamic>).entries)
            w: ChantFile.fromJson(f as Map<String, dynamic>),
        },
      );
    }
    return ChantBook._(
      scores,
      [
        for (final m in j['kyriale'] as List)
          KyrialeMass.fromJson(m as Map<String, dynamic>),
      ],
      {
        for (final c in j['credo'] as List)
          (c as Map)['credo'] as String: c['id'] as int,
      },
      [
        for (final c in j['chants'] as List)
          LibraryChant.fromJson(c as Map<String, dynamic>),
      ],
      {
        for (final MapEntry(:key, :value)
            in (j['prefaces'] as Map<String, dynamic>).entries)
          key: {
            for (final MapEntry(key: tone, value: id)
                in (value as Map<String, dynamic>).entries)
              tone: id as int,
          },
      },
      {
        for (final MapEntry(:key, :value)
            in (j['glyphs'] as Map<String, dynamic>).entries)
          key: value as String,
      },
    );
  }

  final Map<int, ChantScore> scores;
  final List<KyrialeMass> kyriale;

  /// `I` … `VI` → score.
  final Map<String, int> credos;
  final List<LibraryChant> chants;

  /// The calendar's preface (`Communis`, `Nat`...) → tone → score.
  final Map<String, Map<String, int>> prefaces;
  final Map<String, String> _glyphs;

  KyrialeMass? mass(String number) =>
      kyriale.where((m) => m.number == number).firstOrNull;

  /// [stored] (a score as stored, without its glyphs) cut into one SVG per
  /// system of [file], each with the glyph outlines it uses: small to draw,
  /// and below the SVG library's limit of 1000 references per drawing (a
  /// Credo places some 1600 glyphs). An element belongs to the band its
  /// `y` is in (the bands were made from each glyph's system).
  ///
  /// [stored] is the compact text the tools write (`compactScore`): the
  /// viewBox; a line per staff-line rect, `dx dy width height`; an empty
  /// line; a line per glyph, `id dx dy` (hundredths, x and y as steps from
  /// the previous rect or glyph).
  List<String> systems(String stored, ChantFile file) {
    final lines = stored.split('\n');
    final view = lines.first.split(' ').map(double.tryParse).toList();
    if (view.length != 4 || view.contains(null)) return const [];
    final [x0!, y0!, w!, _] = view;
    final bands = [for (final _ in file.bands) StringBuffer()];
    void add(double y, String element) {
      var i = 0;
      while (i + 1 < file.bands.length && y - y0 >= file.bands[i + 1].$1) {
        i++;
      }
      bands[i].write(element);
    }

    String n(int hundredths) => (hundredths / 100).toString();
    var glyphs = false;
    var x = 0, y = 0;
    for (final line in lines.skip(1)) {
      if (line.isEmpty) {
        if (glyphs) break;
        (glyphs, x, y) = (true, 0, 0);
        continue;
      }
      final f = line.split(' ');
      if (glyphs) {
        x += int.parse(f[1]);
        y += int.parse(f[2]);
        add(y / 100, "<use x='${n(x)}' y='${n(y)}' xlink:href='#${f[0]}'/>");
      } else {
        x += int.parse(f[0]);
        y += int.parse(f[1]);
        add(
          y / 100,
          "<rect x='${n(x)}' y='${n(y)}' width='${n(int.parse(f[2]))}' "
          "height='${n(int.parse(f[3]))}'/>",
        );
      }
    }
    return [
      for (var i = 0; i < bands.length; i++)
        svg(
          "<svg xmlns='http://www.w3.org/2000/svg' "
          "xmlns:xlink='http://www.w3.org/1999/xlink' "
          "viewBox='$x0 ${y0 + file.bands[i].$1} $w ${file.bands[i].$2}' "
          "fill='currentColor'>${bands[i]}</svg>",
        ),
    ];
  }

  /// [file]'s SVG (as stored, without its glyphs) ready to draw: the
  /// outlines it uses put back into its `<defs>`.
  String svg(String file) {
    final needed = <String>{};
    final ref = RegExp(r"xlink:href='#([^']+)'");
    // An outline before the glyphs that refer to it (a letter scaled from
    // another): flutter_svg resolves a reference to a later element wrongly.
    final seen = <String>{};
    void need(String id) {
      if (!seen.add(id)) return;
      final e = _glyphs[id];
      if (e != null) {
        for (final m in ref.allMatches(e)) {
          need(m[1]!);
        }
      }
      needed.add(id);
    }

    for (final m in ref.allMatches(file)) {
      need(m[1]!);
    }
    final defs = StringBuffer('<defs>');
    for (final id in needed) {
      defs.write(_glyphs[id] ?? '');
    }
    defs.write('</defs>');
    final open = file.indexOf('>');
    return file.substring(0, open + 1) +
        defs.toString() +
        file.substring(open + 1);
  }
}
