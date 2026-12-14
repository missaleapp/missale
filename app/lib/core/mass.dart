/// The day's Mass: the Propers chosen by the calendar, put into the slots
/// of the Ordinary (`introitus`, `collect`, `lectio`...), Latin with the
/// chosen translation, in the order of Divinum Officium (`missa/propers.pl`).
library;

import 'added_prayers.dart';
import 'calendar.dart';
import 'labels.dart';
import 'line_store.dart';
import 'ordo.dart';
import 'rows.dart';

/// The Propers of one language (`propers.LANG.json`): DO's files with
/// their Mass sections, plus the varying parts of the Ordinary
/// (`Ordo/Prefationes`, `Ordo/Prayers`).
class PropersBook {
  /// The Propers of [lang] in a line store (`propers.LANG.jsonl`): the
  /// header indexes each file's sections by record, and a block is decoded
  /// when it is first shown.
  PropersBook(this.lang, LineStore store)
    : _store = store,
      _files = store.header['files'] as Map<String, dynamic>;

  final String lang;
  final LineStore _store;
  final Map<String, dynamic> _files;
  final _blocks = <ProperRef, OrdoBlock?>{};

  Map<String, dynamic>? _file(String id) => _files[id] as Map<String, dynamic>?;

  /// The ids of the files this language has.
  Iterable<String> get files => _files.keys;

  /// Whether this language has [file] (with [section], if given).
  bool has(String file, [String? section]) {
    final f = _file(file);
    return f != null &&
        (section == null || (f['sections'] as Map).containsKey(section));
  }

  /// The file's title (DO's `[Officium]`), e.g. `Dominica I Adventus`.
  String? title(String file) => _file(file)?['title'] as String?;

  /// The file's class as DO's `[Rank]` names it (`Duplex I classis`);
  /// Latin only.
  String? rank(String file) {
    final r = _file(file)?['rank'] as List?;
    return r == null || r.length < 2 ? null : r[1] as String;
  }

  /// The file's rules (DO's `[Rule]`: `Gloria`, `no Credo`,
  /// `Prefatio=Apostolis`...); Latin only.
  List<String> rules(String file) =>
      ((_file(file)?['rule'] as List?) ?? const []).cast<String>();

  /// The Saint's name for `N.` in [section] (DO's `[Name]`, whose lines
  /// may name a section: `Oratio=...`).
  String? name(String file, String section) {
    final n = _file(file)?['name'] as String?;
    if (n == null || n.trim().isEmpty) return null;
    final lines = n.split('\n').map((l) => l.trim()).toList();
    for (final l in lines) {
      if (l.startsWith('$section=')) return l.substring(section.length + 1);
    }
    return lines.first.replaceFirst(RegExp(r'^.*?='), '');
  }

  OrdoBlock? block(ProperRef r) => _blocks.putIfAbsent(r, () {
    final i = (_file(r.file)?['sections'] as Map?)?[r.section] as int?;
    return i == null
        ? null
        : OrdoBlock.fromRecord(_store.record(i) as Map<String, dynamic>);
  });
}

/// One proper text, Latin with its translation, being prepared for display.
class _Text {
  _Text(this.la, this.tr, this.beads);

  List<OrdoLine> la;
  List<OrdoLine>? tr;

  /// Sentence alignment of [tr] with [la] (see `rows.dart`).
  List<(int, int)>? beads;

  /// Changes each line's text; spoken lines left empty are removed.
  void map(String Function(String text, bool latin) f) {
    final dropLa = <int>{}, dropTr = <int>{};
    List<OrdoLine> apply(List<OrdoLine> lines, bool latin, Set<int> drop) {
      final out = <OrdoLine>[];
      var spoken = 0;
      for (final l in lines) {
        final t = f(l.text, latin);
        if (l.kind.isSpoken) {
          if (t.trim().isEmpty) {
            drop.add(spoken++);
            continue;
          }
          spoken++;
        }
        out.add(OrdoLine(l.kind, t));
      }
      return out;
    }

    la = apply(la, true, dropLa);
    if (tr != null) tr = apply(tr!, false, dropTr);
    beads = _dropFromBeads(beads, dropLa, dropTr);
  }

  /// Removes the last [nLa] Latin and [nTr] translated lines (a conclusion).
  void dropLast(int nLa, int nTr) {
    int spokenIn(Iterable<OrdoLine> ls) =>
        ls.where((l) => l.kind.isSpoken).length;
    final la0 = spokenIn(la), tr0 = spokenIn(tr ?? const []);
    la = la.sublist(0, (la.length - nLa).clamp(0, la.length));
    if (tr != null) {
      tr = tr!.sublist(0, (tr!.length - nTr).clamp(0, tr!.length));
    }
    final la1 = spokenIn(la), tr1 = spokenIn(tr ?? const []);
    beads = _dropFromBeads(
      beads,
      {for (var i = la1; i < la0; i++) i},
      {for (var i = tr1; i < tr0; i++) i},
    );
  }

  /// Removes the first spoken line of each language (the Gospel's
  /// announcement, which the Ordinary shows) and returns them.
  (OrdoLine?, OrdoLine?) takeFirstSpoken() {
    OrdoLine? take(List<OrdoLine> ls) {
      final i = ls.indexWhere((l) => l.kind.isSpoken);
      return i < 0 ? null : ls.removeAt(i);
    }

    la = [...la];
    if (tr != null) tr = [...tr!];
    final a = take(la), b = tr == null ? null : take(tr!);
    beads = _dropFromBeads(beads, {if (a != null) 0}, {if (b != null) 0});
    return (a, b);
  }

  /// Splits at the first line matching [cut] in both languages, without it.
  (_Text, _Text)? splitAt(bool Function(OrdoLine) cut) {
    final i = la.indexWhere(cut);
    final j = tr?.indexWhere(cut) ?? -1;
    if (i < 0 || (tr != null && j < 0)) return null;
    int spoken(List<OrdoLine> ls) => ls.where((l) => l.kind.isSpoken).length;
    final a = spoken(la.sublist(0, i));
    final t = tr == null ? 0 : spoken(tr!.sublist(0, j));
    // The alignment splits cleanly only if a group ends exactly there.
    List<(int, int)>? head, tail;
    if (beads != null) {
      var x = 0, y = 0, k = 0;
      while (k < beads!.length && (x < a || y < t)) {
        x += beads![k].$1;
        y += beads![k].$2;
        k++;
      }
      if (x == a && y == t) {
        head = beads!.sublist(0, k);
        tail = beads!.sublist(k);
      }
    }
    return (
      _Text(la.sublist(0, i), tr?.sublist(0, j), head),
      _Text(la.sublist(i + 1), tr?.sublist(j + 1), tail),
    );
  }
}

/// Alignment groups after removing the spoken lines [la] and [tr] (indices
/// among spoken lines); groups left empty disappear.
List<(int, int)>? _dropFromBeads(
  List<(int, int)>? beads,
  Set<int> la,
  Set<int> tr,
) {
  if (beads == null || la.isEmpty && tr.isEmpty) return beads;
  var a = 0, t = 0;
  final out = <(int, int)>[];
  for (final (x, y) in beads) {
    final nx = x - la.where((i) => i >= a && i < a + x).length;
    final ny = y - tr.where((i) => i >= t && i < t + y).length;
    a += x;
    t += y;
    if (nx > 0 || ny > 0) out.add((nx, ny));
  }
  return out;
}

final _paschal = RegExp(r'\s*⦅([^⦆]*)⦆');

/// The day's Propers, ready to fill the Ordinary's slots.
class MassPropers {
  MassPropers({
    required this.day,
    required this.latin,
    this.other,
    this.fallback,
    this.showRubrics = true,
    this.translateSpoken = true,
    this.onText,
    this.sung = false,
    this.joined,
    this.votivePrayer,
  });

  final MassDay day;

  /// A prayer said under one conclusion with the Mass's own Collect, Secret
  /// and Postcommunion (`added_prayers.dart`).
  final AddedPrayer? joined;

  /// A votive prayer, said last among the commemorations.
  final AddedPrayer? votivePrayer;

  /// A sung Mass (not conventual): one privileged commemoration only.
  final bool sung;

  /// Called with every text the Mass shows (to list missing translations).
  final void Function(ProperRef ref)? onText;
  final PropersBook latin;

  /// The chosen translation, or null when reading Latin only.
  final PropersBook? other;

  /// English, for texts the chosen translation lacks.
  final PropersBook? fallback;
  final bool showRubrics;

  /// Off: the translation gives only the rubrics and headings; the texts
  /// are shown in Latin alone (Settings › rubrics only).
  final bool translateSpoken;

  String get _rubricLang => other?.lang ?? 'la';

  static const _ordo = 'Ordo/Prefationes', _prayers = 'Ordo/Prayers';

  /// The day's title in [lang] (its file's `[Officium]`), Latin if none.
  String title([String? lang]) {
    // A votive Mass is named as such, not by the Common it takes.
    if (day.votive case final v?) {
      return massLabel('votive-$v', lang ?? 'la');
    }
    final book = lang == other?.lang ? other : null;
    return book?.title(day.winner) ?? day.title;
  }

  /// The Gospel's announcement ("Sequéntia ✠ sancti Evangélii secúndum
  /// Matthǽum"), which replaces the Ordinary's "... secúndum N.".
  PairRow? get gospelAnnouncement {
    final ref = day.propers['Evangelium'];
    if (ref == null) return null;
    final t = _text(ref);
    if (t == null) return null;
    final (a, b) = t.takeFirstSpoken();
    // Said by the priest (or the deacon) as a versicle, as in the Ordinary
    // it replaces: the people answer Glória tibi, Dómine. The Propers keep
    // it as plain text, which has no speaker's sign.
    OrdoLine? versicle(OrdoLine? l) =>
        l == null ? null : OrdoLine(LineKind.versicle, l.text);
    return a == null
        ? null
        : PairRow([versicle(a)!], [if (translateSpoken) ?versicle(b)]);
  }

  /// The Ordinary's slots the day's Propers fill.
  static const slots = [
    'introitus',
    'collect',
    'lectio',
    'graduale',
    'evangelium',
    'offertorium',
    'secreta',
    'prefatio',
    'communicantes',
    'hancigitur',
    'communio',
    'postcommunio',
  ];

  /// The rows filling the Ordinary's [slot] line (`introitus`, `collect`...),
  /// or null to leave the slot as it is.
  List<(ReaderRow, bool)>? fill(OrdoLine slot) {
    final out = <(ReaderRow, bool)>[];
    void add(List<ReaderRow> rows) {
      for (final (i, r) in rows.indexed) {
        out.add((r, i == 0 && out.isNotEmpty));
      }
    }

    ProperRef? p(String section) => day.propers[section];
    switch (slot.text) {
      case 'introitus':
        add(_introit(slot));
      case 'collect':
        if (p('Oratio') == null) return null;
        add(_prayer(_prayers, 'Oremus', slot));
        if (day.ember > 0 && !day.paschaltide) {
          add(_prayer(_prayers, 'Flectamus', slot));
        }
        add(_withJoined(p('Oratio')!, 'Oratio', slot));
        add(_emberLessons(slot));
        add(_commemorations('Oratio', slot, oremus: true));
      case 'lectio':
        add(_pieceOf('Lectio', slot));
      case 'graduale':
        add(_pieceOf('Graduale', slot));
        if (p('Sequentia') != null) {
          add([_heading(massLabel('Sequentia', _rubricLang), slot)]);
          add(_pieceOf('Sequentia', slot));
        }
      case 'evangelium':
        final ref = p('Evangelium');
        final t = ref == null ? null : _text(ref);
        if (t == null) return null;
        t.takeFirstSpoken(); // shown by the Ordinary, see gospelAnnouncement
        add(_rows(t, slot, ref!));
      case 'offertorium':
        add(_pieceOf('Offertorium', slot));
      case 'secreta':
        if (p('Secreta') case final ref?) {
          add(_withJoined(ref, 'Secreta', slot));
        }
        add(_commemorations('Secreta', slot, oremus: false));
      case 'prefatio':
        final t = _text(ProperRef(_ordo, day.preface));
        if (t == null) return null;
        // "Et te in *Festivitáte*": the feast's word, or the default.
        t.map(
          (s, latin) => s.replaceAllMapped(
            RegExp(r'\*([^*]*)\*'),
            (m) => latin ? day.prefaceInsert ?? m[1]! : m[1]!,
          ),
        );
        add(_rows(t, slot, ProperRef(_ordo, day.preface)));
      case 'communicantes':
        add(_prayer(_ordo, 'C-${day.communicantes}1962', slot));
      case 'hancigitur':
        // Only in the Easter and Pentecost octaves; otherwise nothing.
        if (day.hancIgitur) add(_prayer(_ordo, 'H-Pent', slot));
      case 'communio':
        add(_pieceOf('Communio', slot));
      case 'postcommunio':
        if (p('Postcommunio') case final ref?) {
          add(_withJoined(ref, 'Postcommunio', slot));
        }
        add(_commemorations('Postcommunio', slot, oremus: true));
        if (p('Super populum') != null) add(_pieceOf('Super populum', slot));
      default:
        return null;
    }
    return out.isEmpty && slot.text != 'hancigitur' ? null : out;
  }

  /// The rows of a whole part of the day's liturgy outside the Ordinary
  /// (its [MassDay.prelude] or [MassDay.postMissam]).
  List<(ReaderRow, bool)> part(ProperRef ref) {
    final slot = OrdoLine(LineKind.proper, ref.section.toLowerCase());
    return [for (final (i, r) in _piece(ref, slot).indexed) (r, i == 0)];
  }

  // -- pieces ---------------------------------------------------------------

  /// The Introit, with the Gloria Patri (Requiem æternam at a Requiem;
  /// nothing in Passiontide) where it says `&Gloria`.
  List<ReaderRow> _introit(OrdoLine slot) {
    final ref = day.propers['Introitus'];
    final t = ref == null ? null : _text(ref);
    if (t == null) return const [];
    final split = t.splitAt(
      (l) => l.kind == LineKind.include && l.text == 'Gloria',
    );
    if (split == null) return _rows(t, slot, ref!);
    final (head, tail) = split;
    return [
      ..._rows(head, slot, ref!),
      if (!day.passiontide || day.requiem)
        ..._prayer(_prayers, day.requiem ? 'Requiem' : 'Gloria', slot),
      ..._rows(tail, slot, null),
    ];
  }

  /// Ember days: lessons with their Graduals and Collects (DO's
  /// LectionesTemporum), after the first Collect.
  List<ReaderRow> _emberLessons(OrdoLine slot) {
    final file = day.propers['Oratio']?.file;
    if (day.ember == 0 || file == null) return const [];
    final out = <ReaderRow>[];
    for (var i = 1; i <= day.ember; i++) {
      final lesson = ProperRef(file, 'LectioL$i');
      if (latin.block(lesson) == null) continue;
      out
        ..add(_heading(massLabel('Lectio', _rubricLang), slot))
        ..addAll(_piece(lesson, slot));
      final gradual = ProperRef(file, 'GradualeL$i');
      if (latin.block(gradual) != null) {
        out
          ..add(_heading(massLabel('Graduale', _rubricLang), slot))
          ..addAll(_piece(gradual, slot));
      }
      out.add(_heading(massLabel('Oratio', _rubricLang), slot));
      if (i == day.ember) {
        out.addAll(_prayer(_prayers, 'Dominus vobiscum', slot));
      }
      out.addAll(_prayer(_prayers, 'Oremus', slot));
      if (i < day.ember && !day.paschaltide) {
        out.addAll(_prayer(_prayers, 'Flectamus', slot));
      }
      out.addAll(_piece(ProperRef(file, 'OratioL$i'), slot));
    }
    return out;
  }

  /// The Mass's own prayer [ref] and, when a prayer is said with it under
  /// one conclusion, that prayer's [section] after it: the Mass's prayer
  /// without its conclusion, a heading naming the added prayer, the added
  /// prayer with its own (nn. 444-446).
  List<ReaderRow> _withJoined(ProperRef ref, String section, OrdoLine slot) {
    final t = _text(ref);
    if (t == null) return const [];
    final j = joined;
    final added = j == null ? null : _text(j.ref(section), nameOf: j.file);
    if (j == null || added == null) return _rows(t, slot, ref);
    t.dropLast(
      latin.block(ref)?.conclusion ?? 0,
      _translationBlock(ref)?.conclusion ?? 0,
    );
    return [
      ..._rows(t, slot, ref),
      _heading(_addedTitle(j), slot),
      ..._rows(added, slot, j.ref(section)),
    ];
  }

  /// An added prayer's title, in the language rubrics are shown in: the
  /// votive prayer's says so ("Oratio votiva: …", "Oratio pro defunctis: …").
  String _addedTitle(AddedPrayer a, {bool votive = false}) {
    final title = massLabel(a.label, _rubricLang);
    if (!votive) return title;
    final kind = deadPrayers.contains(a) ? 'added-dead' : 'added-votive';
    return '${massLabel(kind, _rubricLang)}: $title';
  }

  /// The commemorations after a prayer: "Orémus" once before the first
  /// (not at the Secret), a heading for each, and only the last keeps its
  /// conclusion.
  List<ReaderRow> _commemorations(
    String section,
    OrdoLine slot, {
    required bool oremus,
  }) {
    // At a sung Mass not conventual, one privileged commemoration only
    // (1960 rubrics n. 111 a).
    final all = day.commemorationsOf(section);
    // With a ritual prayer, only the privileged commemorations (n. 448).
    final ritual = joined?.ritual ?? false;
    final list = [
      ...sung
          ? all.where(_privileged).take(1)
          : ritual
          ? all.where(_privileged)
          : all,
      // The votive prayer, last (n. 463); not at a sung Mass (n. 461).
      if (votivePrayer case final v? when !sung && !ritual)
        Commemoration(v.file, v.ref(section)),
    ];
    final out = <ReaderRow>[];
    for (final (i, c) in list.indexed) {
      final t = _text(c.text, nameOf: c.office);
      if (t == null) continue;
      if (out.isEmpty && oremus) out.addAll(_prayer(_prayers, 'Oremus', slot));
      // Sections written for a commemoration carry their own heading.
      final hasHeading =
          latin.block(c.text)?.lines.firstOrNull?.kind == LineKind.rubric;
      if (votivePrayer case final v? when c.office == v.file) {
        out.add(_heading(_addedTitle(v, votive: true), slot));
      } else if (!hasHeading) {
        final name =
            other?.title(c.office) ?? latin.title(c.office) ?? c.office;
        out.add(
          _heading('${massLabel('Commemoratio', _rubricLang)} $name', slot),
        );
      }
      if (i < list.length - 1) {
        t.dropLast(
          latin.block(c.text)?.conclusion ?? 0,
          _translationBlock(c.text)?.conclusion ?? 0,
        );
      }
      out.addAll(_rows(t, slot, c.text));
    }
    return out;
  }

  /// Whether [c] is a privileged commemoration (1960 rubrics n. 109): of a
  /// Sunday, a day of the I class, a day in the octave of Christmas, the
  /// Ember days of September, a feria of Advent, Lent or Passiontide, or
  /// the Greater Litanies.
  bool _privileged(Commemoration c) {
    final o = c.office;
    if (RegExp(r'^Tempora/.*-0$').hasMatch(o)) return true;
    if (RegExp(r'^Tempora/Nat\d\d$').hasMatch(o)) return true;
    if (RegExp(r'^Tempora/093-[356]$').hasMatch(o)) return true;
    if (RegExp(r'^Tempora/(Adv|Quad)\d-[1-6]').hasMatch(o)) return true;
    // The Greater Litanies: St Mark's "Commemoratio" prayers.
    if (o == 'Sancti/04-25' && c.text.section.startsWith('Commemoratio')) {
      return true;
    }
    final rank = latin.rank(o);
    return rank != null && RegExp(r'(^|\s)I\.? classis').hasMatch(rank);
  }

  List<ReaderRow> _pieceOf(String section, OrdoLine slot) {
    final ref = day.propers[section];
    return ref == null ? const [] : _piece(ref, slot);
  }

  List<ReaderRow> _piece(ProperRef ref, OrdoLine slot) {
    final t = _text(ref);
    return t == null ? const [] : _rows(t, slot, ref);
  }

  /// A prayer of the Ordinary in the Propers' files (Orémus, Gloria Patri,
  /// a Preface...).
  List<ReaderRow> _prayer(String file, String section, OrdoLine slot) =>
      _piece(ProperRef(file, section), slot);

  // -- texts ----------------------------------------------------------------

  /// The translation of [ref]: the chosen language, else English.
  OrdoBlock? _translationBlock(ProperRef ref) =>
      other?.block(ref) ?? fallback?.block(ref);

  /// A note when the translation of [ref] is missing or in English (where
  /// a translation comes from otherwise: [_source]).
  String? _note(ProperRef ref) {
    if (other == null || !translateSpoken) return null;
    String source(OrdoBlock b) => b.source == null
        ? ''
        : ' ${massLabel('source', other!.lang)} ${b.source}.';
    if (other!.block(ref) != null) return null;
    final english = fallback?.block(ref);
    if (english != null) {
      return '${massLabel('fallback', other!.lang)}${source(english)}';
    }
    return massLabel('untranslated', other!.lang);
  }

  /// Where the translation of [ref] comes from, when not from Divinum
  /// Officium ("Source: Douay-Rheims Bible (1899)."), shown as a mark.
  String? _source(ProperRef ref) {
    if (other == null || !translateSpoken) return null;
    final source = other!.block(ref)?.source;
    return source == null
        ? null
        : '${massLabel('source', other!.lang)} $source.';
  }

  /// The language the translation of [ref] is shown in.
  String? _translationLang(ProperRef ref) {
    if (other == null) return null;
    if (other!.block(ref) != null) return other!.lang;
    return fallback?.block(ref) != null ? fallback!.lang : null;
  }

  /// [ref] in Latin and translation, with `N.` filled in from the office
  /// [nameOf] (the day's own by default) and the alleluias of Paschaltide.
  _Text? _text(ProperRef ref, {String? nameOf}) {
    final la = latin.block(ref);
    if (la == null) return null;
    onText?.call(ref);
    final tr = _translationBlock(ref);
    final t = _Text(la.lines, tr?.lines, tr?.align);
    final office = nameOf ?? day.winner;
    final nameLa = latin.name(office, ref.section);
    final trBook = _translationLang(ref) == other?.lang ? other : fallback;
    final nameTr = trBook?.name(office, ref.section) ?? nameLa;
    t.map((s, isLatin) {
      var out = s.replaceAllMapped(
        _paschal,
        (m) => day.paschaltide ? ' ${m[1]}' : '',
      );
      final name = isLatin ? nameLa : nameTr;
      if (name != null) {
        out = out
            .replaceFirst(RegExp(r'N\. .*? N\.'), name)
            .replaceFirst('N.', name);
      }
      return out.trim();
    });
    t.la = _speakers(ref.section, t.la);
    return t;
  }

  /// The verses of the Gradual, Alleluia and Tract are ℣. in the Missal;
  /// Divinum Officium leaves out its `V.` where a verse follows its own
  /// reference. A line is a verse when it comes after its reference (a
  /// rubric with a number) or after the alleluias, not when it continues
  /// a verse or opens the chant. On Good Friday "Ecce lignum Crucis" is
  /// the celebrant's ℣. to the people's ℟. "Veníte, adorémus".
  static List<OrdoLine> _speakers(String section, List<OrdoLine> la) {
    final chant = const {'Graduale', 'GradualeP', 'Tractus'}.contains(section);
    final out = [...la];
    var spoken = 0;
    for (var i = 0; i < out.length; i++) {
      final l = out[i];
      if (!l.kind.isSpoken) continue;
      final first = spoken++ == 0;
      if (l.kind != LineKind.text) continue;
      final before = i > 0 ? out[i - 1] : null;
      final after = i + 1 < out.length ? out[i + 1] : null;
      final verse =
          chant &&
          !first &&
          !l.text.startsWith('Allel') &&
          ((before?.kind == LineKind.rubric &&
                  before!.text.contains(RegExp(r'\d'))) ||
              (before?.kind.isSpoken == true &&
                  before!.text.startsWith('Allel')));
      final ecce =
          l.text.startsWith('Ecce lignum Crucis') &&
          after?.kind == LineKind.response;
      if (verse || ecce) out[i] = OrdoLine(LineKind.versicle, l.text);
    }
    return out;
  }

  /// [t]'s rows, with the note on its translation ([ref]'s).
  List<ReaderRow> _rows(_Text t, OrdoLine slot, ProperRef? ref) {
    final note = ref == null ? null : _note(ref);
    final source = ref == null ? null : _source(ref);
    final otherLang = t.tr == null ? null : other?.lang;
    final rows = buildRows(
      OrdoBlock(null, t.la),
      t.tr == null ? null : OrdoBlock(null, t.tr!, t.beads),
      otherLang,
      showRubrics: showRubrics,
      translateSpoken: translateSpoken,
    );
    // The source's mark after the last translated row.
    final marked = source == null
        ? -1
        : rows.lastIndexWhere((r) => r is PairRow && r.other.isNotEmpty);
    return [
      if (note != null) _heading(note, slot),
      if (source != null && marked < 0) _heading(source, slot),
      for (final (i, r) in rows.indexed)
        switch (r) {
          PairRow(:final latin, :final other) => PairRow(
            latin,
            other,
            anchor: slot,
            source: i == marked ? source : null,
          ),
          SingleRow(:final line, :final lang) => SingleRow(
            line,
            lang,
            latin: slot,
          ),
        },
    ];
  }

  SingleRow _heading(String text, OrdoLine slot) =>
      SingleRow(OrdoLine(LineKind.rubric, text), _rubricLang, latin: slot);
}
