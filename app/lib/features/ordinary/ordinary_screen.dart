import 'package:flutter/material.dart';

import '../../core/added_prayers.dart';
import '../../core/calendar.dart';
import '../../core/chant.dart';
import '../../core/kyriale.dart';
import '../../core/display.dart';
import '../../core/guide.dart';
import '../../core/labels.dart';
import '../../core/mass.dart';
import '../../core/ordo.dart';
import '../../data/missal_repository.dart';
import '../../ui/reader/paged_reader.dart';
import '../../ui/screen_metrics.dart';
import '../../ui/widgets/reading_styles.dart';
import '../mass/day_masthead.dart';
import '../feedback/feedback.dart';
import '../settings/settings.dart';
import '../../l10n/app_localizations.dart';
import '../chant/chant_in_mass.dart';
import '../chant/chant_screens.dart';
import '../settings/settings_screen.dart';
import 'added_prayers_sheet.dart';
import 'chant_choice_sheet.dart';
import 'contents_drawer.dart';
import 'section_view.dart';

/// Width from which Latin and translation are shown side by side.
const sideBySideMinWidth = 700.0;

/// The Ordinary of the Mass, Latin with the chosen translation; or, with
/// [dayMass], the Mass of a day (Missa hodierna) with its Propers in place.
class OrdinaryScreen extends StatefulWidget {
  const OrdinaryScreen({
    super.key,
    required this.settings,
    required this.repository,
    this.dayMass = false,
    this.initialDate,
    this.occasion,
  });

  final Settings settings;
  final MissalRepository repository;
  final bool dayMass;

  /// The day shown first in [dayMass] mode (today by default).
  final DateTime? initialDate;

  /// A Mass for an occasion (`occasions.dart`) shown instead of a day's:
  /// with its Propers, without the date and its navigation.
  final MassDay? occasion;

  @override
  State<OrdinaryScreen> createState() => _OrdinaryScreenState();
}

/// What a screen needs: the Ordinary, the guide and, for the day's Mass,
/// the calendar and the Propers.
typedef _Texts = ({
  Ordo latin,
  Ordo? other,
  Guide guide,
  MissalCalendar? calendar,
  PropersBook? propersLa,
  PropersBook? propersOther,
  PropersBook? propersEn,
  ChantBook? chant,
});

class _OrdinaryScreenState extends State<OrdinaryScreen> {
  final _reader = GlobalKey<PagedReaderState>();
  final _topKey = GlobalKey();
  final _sectionKeys = <int, GlobalKey>{};
  late DateTime _date = _dateOnly(widget.initialDate ?? DateTime.now());

  /// Which of the day's Masses is shown (null: the default one).
  int? _mass;

  /// Prayers added to the Mass shown, chosen for it alone: cleared when
  /// another date or Mass is shown (`added_prayers.dart`).
  AddedPrayer? _joined, _votivePrayer;

  /// The Kyriale's Mass and the Credo the choir sings at the Mass shown, if
  /// not the Kyriale's own: cleared like the added prayers.
  String? _kyriale, _credo;

  /// The Mass shown and its form, as last built, for a problem report.
  MassDay? _shownDay;
  MassForm? _shownForm;
  var _shownMasses = 0;

  Map<String, Object?> _readingReport() {
    final day = _shownDay;
    final reader = _reader.currentState;
    return {
      'screen': widget.occasion != null
          ? 'occasion'
          : widget.dayMass
          ? 'dayMass'
          : 'ordinary',
      if (widget.occasion == null && widget.dayMass) 'date': reportDate(_date),
      if (day != null)
        'mass': {
          'file': day.winner,
          'title': day.title,
          'rank': day.rank,
          'color': day.color.name,
          if (day.votive != null) 'votive': day.votive,
          if (_shownMasses > 1) 'of': _shownMasses,
          if (_mass != null) 'chosen': _mass,
        },
      if (_shownForm != null) 'form': _shownForm!.name,
      if (_joined != null) 'joined': '${_joined!.file}:${_joined!.variant}',
      if (_votivePrayer != null)
        'votivePrayer': '${_votivePrayer!.file}:${_votivePrayer!.variant}',
      if (_kyriale != null) 'kyriale': _kyriale,
      if (_credo != null) 'credo': _credo,
      if (reader?.position != null) 'position': reader!.position,
      if (reader?.pageNumber != null) 'page': reader!.pageNumber,
    };
  }

  /// The scores' drawings loaded for inline chant (file → SVG).
  final _drawings = <String, List<String>>{};
  final _drawingsLoading = <String>{};

  /// [score]'s drawing for a column [width] wide, if loaded; else loads it
  /// and rebuilds when it is.
  (ChantFile, List<String>)? _drawing(ChantScore score, double width) {
    final file = score.fileFor(
      width,
      pxPerCm: ScreenMetrics.pxPerCmOf(context),
    );
    if (file == null) return null;
    final svg = _drawings[file.file];
    if (svg != null) return (file, svg);
    if (_drawingsLoading.add(file.file)) {
      widget.repository.loadScore(file).then((svg) {
        if (mounted) setState(() => _drawings[file.file] = svg);
      });
    }
    return null;
  }

  void _openScore(String heading, int score) =>
      _reader.currentState?.withoutPageKeys(
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ChantScoresScreen(
              title: heading,
              items: [(heading, score)],
              settings: widget.settings,
              repository: widget.repository,
            ),
          ),
        ),
      );

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<_Texts> _load() async {
    final s = widget.settings;
    final repo = widget.repository;
    final translated = s.showTranslation;
    final latin = await repo.load('la');
    final other = translated ? await repo.load(s.translation) : null;
    final guide = await repo.loadGuide();
    if (!widget.dayMass && widget.occasion == null) {
      return (
        latin: latin,
        other: other,
        guide: guide,
        calendar: null,
        propersLa: null,
        propersOther: null,
        propersEn: null,
        chant: null,
      );
    }
    return (
      latin: latin,
      other: other,
      guide: guide,
      calendar: await repo.loadCalendar(),
      propersLa: await repo.loadPropers('la'),
      propersOther: translated ? await repo.loadPropers(s.translation) : null,
      propersEn: translated && s.translation != 'en'
          ? await repo.loadPropers('en')
          : null,
      chant: s.chantMode == ChantMode.off ? null : await repo.loadChant(),
    );
  }

  GlobalKey _sectionKey(int i) => _sectionKeys.putIfAbsent(i, GlobalKey.new);

  void _jumpTo(int section) {
    Navigator.of(context).pop(); // close the menu
    _reader.currentState?.showKey(_sectionKey(section));
  }

  Future<void> _openSettings() async {
    await _reader.currentState?.withoutPageKeys(
      () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SettingsScreen(
            settings: widget.settings,
            reading: _readingReport,
          ),
        ),
      ),
    );
  }

  void _setDate(DateTime d) {
    if (d.year < 1583 || d.year > 4099) return;
    setState(() {
      _date = _dateOnly(d);
      _mass = null;
      _joined = _votivePrayer = null;
      _kyriale = _credo = null;
    });
    _toTop();
  }

  void _setMass(int i) {
    setState(() {
      _mass = i;
      _joined = _votivePrayer = null;
      _kyriale = _credo = null;
    });
    _toTop();
  }

  /// The prayers added to [day]'s Mass, chosen in a sheet.
  Future<void> _chooseAddedPrayers(
    MassDay day,
    String lang,
    PropersBook latin,
  ) async {
    await _reader.currentState?.withoutPageKeys(
      () => showAddedPrayersSheet(
        context,
        day: day,
        lang: lang,
        latin: latin,
        joined: _joined,
        votive: _votivePrayer,
        onChanged: (joined, votive) => setState(() {
          _joined = joined;
          _votivePrayer = votive;
        }),
      ),
    );
  }

  /// The Kyriale's Mass and the Credo sung at [day]'s Mass, chosen in a
  /// sheet.
  Future<void> _chooseChants(MassDay day, ChantBook book) async {
    await _reader.currentState?.withoutPageKeys(
      () => showChantChoiceSheet(
        context,
        day: day,
        book: book,
        kyriale: _kyriale,
        credo: _credo,
        onChanged: (kyriale, credo) => setState(() {
          _kyriale = kyriale;
          _credo = credo;
        }),
      ),
    );
  }

  void _toTop() => WidgetsBinding.instance.addPostFrameCallback(
    (_) => _reader.currentState?.showKey(_topKey),
  );

  Future<void> _pickDate() async {
    final d = await _reader.currentState?.withoutPageKeys(
      () => showDatePicker(
        context: context,
        initialDate: _date,
        firstDate: DateTime(1583),
        lastDate: DateTime(4099, 12, 31),
      ),
    );
    if (d != null) _setDate(d);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => FutureBuilder(
        // Re-run on every settings change; the repository caches, and
        // FutureBuilder keeps showing the previous data meanwhile.
        future: _load(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Scaffold(
              body: Center(
                child: Text(
                  AppLocalizations.of(context).loadError('${snap.error}'),
                ),
              ),
            );
          }
          if (!snap.hasData) return const Scaffold(body: SizedBox.shrink());
          final texts = snap.data!;
          final (latin, other, guide) = (texts.latin, texts.other, texts.guide);

          // The day's Mass, if any.
          final masses = widget.occasion != null
              ? [widget.occasion!]
              : texts.calendar == null
              ? const <MassDay>[]
              : () {
                  final d = texts.calendar!.day(_date);
                  return [d, ...d.otherMasses];
                }();
          final selected = masses.isEmpty
              ? null
              : (_mass ?? defaultMass(masses)).clamp(0, masses.length - 1);
          final day = selected == null ? null : masses[selected];
          final form = day == null
              ? s.massForm
              : day.requiem
              ? MassForm.requiem
              : s.massForm == MassForm.requiem
              ? MassForm.dialogue
              : s.massForm;
          _shownDay = day;
          _shownForm = form;
          _shownMasses = masses.length;
          final base = s.readingOptions;
          final options = ReadingOptions(
            form: form,
            guideLang: base.guideLang,
            showRubrics: base.showRubrics,
            showActions: base.showActions,
            hideSilent: base.hideSilent,
            compact: base.compact,
            propersOnly: day != null && base.propersOnly,
            translateSpoken: base.translateSpoken,
            day: day,
          );
          final propers = day == null
              ? null
              : MassPropers(
                  day: day,
                  latin: texts.propersLa!,
                  other: texts.propersOther,
                  fallback: texts.propersEn,
                  showRubrics: s.showRubrics,
                  translateSpoken: base.translateSpoken,
                  sung: form.isSung,
                  joined:
                      day.fullText ||
                          !allowsJoinedPrayer(day) ||
                          _joined == null ||
                          !addedPrayerAllowed(_joined!, day, texts.propersLa!)
                      ? null
                      : _joined,
                  votivePrayer:
                      allowsVotivePrayer(day) &&
                          _votivePrayer != null &&
                          addedPrayerAllowed(
                            _votivePrayer!,
                            day,
                            texts.propersLa!,
                            joined: _joined,
                          )
                      ? _votivePrayer
                      : null,
                );
          final displays = sectionDisplay(
            latin,
            other,
            options,
            guide,
            mass: propers,
          );
          final headed = [
            for (var i = 0; i < latin.sections.length; i++)
              if ((day == null || !day.fullText) &&
                  sectionShowsTitle(latin.sections[i], options, displays[i]))
                i,
          ];
          final title = widget.occasion != null
              ? massLabel('occasions', 'la')
              : widget.dayMass
              ? 'Missa hodierna'
              : 'Ordo Missæ';
          // The masthead and menus in the app's language.
          final labelLang = s.appLanguage;
          final today = _dateOnly(DateTime.now());

          return Scaffold(
            appBar: AppBar(
              // The contents menu, and the way home beside it.
              leadingWidth: 104,
              leading: Builder(
                builder: (context) => Row(
                  children: [
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .openAppDrawerTooltip,
                      icon: const Icon(Icons.menu),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                    IconButton(
                      tooltip: AppLocalizations.of(context).home,
                      icon: const Icon(Icons.home_outlined),
                      onPressed: () =>
                          Navigator.of(context).popUntil((r) => r.isFirst),
                    ),
                  ],
                ),
              ),
              title: Text(title),
              actions: [
                if (widget.dayMass && _date != today)
                  IconButton(
                    tooltip: massLabel('today', labelLang),
                    icon: const Icon(Icons.today_outlined),
                    onPressed: () => _setDate(today),
                  ),
                if (day != null && !day.fullText && allowsJoinedPrayer(day))
                  IconButton(
                    tooltip: AppLocalizations.of(context).addedPrayers,
                    icon: Icon(
                      _joined != null || _votivePrayer != null
                          ? Icons.playlist_add_check
                          : Icons.playlist_add,
                    ),
                    onPressed: () =>
                        _chooseAddedPrayers(day, labelLang, texts.propersLa!),
                  ),
                if (day == null || !day.requiem)
                  PopupMenuButton<Object>(
                    tooltip: AppLocalizations.of(context).massForm,
                    icon: const Icon(Icons.tune),
                    initialValue: form,
                    onSelected: (f) => switch (f) {
                      final MassForm f => s.massForm = f,
                      _ when day != null && texts.chant != null =>
                        _chooseChants(day, texts.chant!),
                      _ => null,
                    },
                    itemBuilder: (_) => [
                      for (final f in MassForm.values)
                        // A day's Mass is a Requiem only by the calendar.
                        if (day == null || f != MassForm.requiem)
                          CheckedPopupMenuItem(
                            value: f,
                            checked: f == form,
                            child: Text(formLabels[f]!),
                          ),
                      // The Kyriale's Mass and the Credo, where scores are
                      // shown.
                      if (day != null && texts.chant != null) ...[
                        const PopupMenuDivider(),
                        PopupMenuItem(
                          value: 'chants',
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.music_note_outlined),
                            title: Text(
                              AppLocalizations.of(context).chantChoice,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                IconButton(
                  tooltip: AppLocalizations.of(context).settings,
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: _openSettings,
                ),
              ],
            ),
            drawer: ContentsDrawer(
              title: title,
              entries: [
                for (final i in headed)
                  (i, latin.sections[i].title, other?.sections[i].title),
              ],
              onTap: _jumpTo,
              onHome: () => Navigator.of(context).popUntil((r) => r.isFirst),
            ),
            // SafeArea keeps the text and page number clear of the Android
            // navigation (gesture) bar.
            body: SafeArea(
              top: false,
              child: LayoutBuilder(
                builder: (context, box) {
                  final side =
                      other != null &&
                      !s.rubricsOnly &&
                      (s.layout == BilingualLayout.sideBySide ||
                          (s.layout == BilingualLayout.auto &&
                              box.maxWidth >= sideBySideMinWidth));
                  final styles = ReadingStyles(
                    context,
                    font: s.font,
                    scale: s.textScale,
                    boldPeople: s.boldResponses,
                    justify: s.justifyText,
                  );
                  final translatedTitle = propers?.title(other?.lang);
                  // The day's chants, and the column they span.
                  final chants = day == null || texts.chant == null
                      ? null
                      : dayChants(
                          day,
                          texts.chant!,
                          kyriale: _kyriale,
                          credo: _credo,
                        );
                  final margin = box.maxWidth < 500 ? 18.0 : 32.0;
                  final column = (box.maxWidth - 2 * margin).clamp(
                    0.0,
                    side ? 1100.0 : 680.0,
                  );
                  SectionChant? chantIn(String section) => chants == null
                      ? null
                      : SectionChant(
                          section: section,
                          day: chants,
                          book: texts.chant!,
                          inline: s.chantMode == ChantMode.inline,
                          hideWords: s.hideChantText,
                          drawing: (score) => _drawing(score, column),
                          open: _openScore,
                          width: column,
                        );
                  return PagedReader(
                    key: _reader,
                    pageMode: s.pageMode,
                    maxWidth: side ? 1100 : 680,
                    // Every section with a heading starts a page, except the
                    // first, which shares the opening page with the masthead.
                    pageBreaks: [
                      for (final i in headed.skip(1)) _sectionKey(i),
                    ],
                    builder: (unit) => [
                      unit(
                        KeyedSubtree(
                          key: _topKey,
                          child: ReadingScale(
                            scale: s.textScale,
                            child: day == null
                                ? Masthead(
                                    title: 'ORDO MISSÆ',
                                    subtitle: formLabels[options.form]!,
                                  )
                                : DayMasthead(
                                    date: _date,
                                    lang: labelLang,
                                    titles: [for (final m in masses) m.title],
                                    selected: selected!,
                                    mass: day,
                                    translatedTitle:
                                        translatedTitle == null ||
                                            translatedTitle == day.title
                                        ? null
                                        : translatedTitle,
                                    onDate: widget.occasion == null
                                        ? _setDate
                                        : null,
                                    onPickDate: widget.occasion == null
                                        ? _pickDate
                                        : null,
                                    onMass: _setMass,
                                  ),
                          ),
                        ),
                      ),
                      // A day's own liturgy outside the Ordinary: before it
                      // (or alone, on Good Friday and the Easter Vigil)...
                      if (day?.prelude case final ref?)
                        _part(
                          ref,
                          propers!,
                          options,
                          side,
                          guide,
                          styles,
                          unit,
                        ),
                      if (day == null || !day.fullText)
                        for (var i = 0; i < latin.sections.length; i++)
                          SectionView(
                            key: _sectionKey(i),
                            latin: latin.sections[i],
                            other: other?.sections[i],
                            otherLang: other?.lang,
                            options: options,
                            showExplanation: s.showExplanations,
                            sideBySide: side,
                            guide: guide,
                            styles: styles,
                            unit: unit,
                            display: displays[i],
                            chant: chantIn(latin.sections[i].title),
                          ),
                      // ...and after it.
                      if (day?.postMissam case final ref? when !day!.fullText)
                        _part(
                          ref,
                          propers!,
                          options,
                          side,
                          guide,
                          styles,
                          unit,
                          chant: chantIn('Post Missam'),
                        ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A part of the day's liturgy outside the Ordinary ([MassDay.prelude],
/// [MassDay.postMissam]), shown like a section of the Mass.
Widget _part(
  ProperRef ref,
  MassPropers propers,
  ReadingOptions options,
  bool sideBySide,
  Guide guide,
  ReadingStyles styles,
  ReaderUnit unit, {
  SectionChant? chant,
}) => SectionView(
  latin: const OrdoSection('', null, []),
  chant: chant,
  other: null,
  otherLang: propers.other?.lang,
  options: options,
  showExplanation: false,
  sideBySide: sideBySide,
  guide: guide,
  styles: styles,
  unit: unit,
  display: [
    for (final (row, start)
        in options.compact ? compactRows(propers.part(ref)) : propers.part(ref))
      (row: row, cues: <Cue>[], blockStart: start),
  ],
);
