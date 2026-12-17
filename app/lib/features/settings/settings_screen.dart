import 'package:flutter/material.dart';

import '../../core/guide.dart';
import '../../core/ordo.dart';
import '../../data/missal_repository.dart';
import '../../core/rows.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/screen_metrics.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/reading_styles.dart';
import '../../ui/widgets/row_view.dart';
import '../about/about_screen.dart';
import '../feedback/feedback.dart';
import '../ordinary/section_view.dart';
import 'settings.dart';

Map<AppTheme, String> _themeLabels(AppLocalizations l) => {
  AppTheme.classic: l.themeClassic,
  AppTheme.dark: l.themeNight,
  AppTheme.oled: l.themeOled,
  AppTheme.eink: l.themeEink,
};

Map<BilingualLayout, String> _layoutLabels(AppLocalizations l) => {
  BilingualLayout.auto: l.layoutAuto,
  BilingualLayout.sideBySide: l.layoutSideBySide,
  BilingualLayout.stacked: l.layoutStacked,
};

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings, this.reading});

  final Settings settings;

  /// What the reader that opened Settings shows, for a problem report.
  final ReadingReport? reading;

  @override
  Widget build(BuildContext context) {
    final s = settings;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final p = MissalPalette.of(context);
        final t = Theme.of(context).textTheme;
        Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Text(
            text,
            style: t.titleMedium?.copyWith(
              color: p.rubric,
              letterSpacing: 1.2,
              fontFeatures: smallCaps,
            ),
          ),
        );
        Widget note(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Text(text, style: t.bodySmall),
        );
        Widget choices<T>(
          Map<T, String> options,
          T selected,
          void Function(T) onSelect,
        ) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(key: v, value: label) in options.entries)
                ChoiceChip(
                  label: Text(label),
                  selected: v == selected,
                  onSelected: (_) => onSelect(v),
                ),
            ],
          ),
        );

        return Scaffold(
          appBar: AppBar(title: Text(l.settings)),
          // A column of readable width on a wide screen (the switches near
          // their labels), clear of Android's navigation bar.
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: EdgeInsets.only(
                  bottom: 32 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  header(l.appLanguage),
                  choices(
                    appLanguages,
                    s.appLanguage,
                    (v) => s.appLanguage = v,
                  ),
                  note(l.appLanguageNote),
                  SwitchListTile(
                    value: s.showTranslation,
                    onChanged: (v) => s.showTranslation = v,
                    title: Text(l.showTranslation),
                    subtitle: Text(l.showTranslationNote),
                  ),
                  if (s.showTranslation)
                    SwitchListTile(
                      value: s.rubricsOnly,
                      onChanged: (v) => s.rubricsOnly = v,
                      title: Text(l.rubricsOnly),
                      subtitle: Text(l.rubricsOnlyNote),
                    ),
                  // Layout only matters when there is a translation to place.
                  if (s.showTranslation && !s.rubricsOnly) ...[
                    header(l.layout),
                    choices(_layoutLabels(l), s.layout, (v) => s.layout = v),
                  ],
                  header(l.appearance),
                  choices(_themeLabels(l), s.theme, (v) => s.theme = v),
                  if (s.theme == AppTheme.eink) note(l.einkNote),
                  header(l.font),
                  _FontAndSize(settings: s, sizeHeader: header(l.textSize)),
                  header(l.uiScale),
                  choices(
                    {
                      0.0: l.uiScaleAuto,
                      1.0: '100%',
                      1.15: '115%',
                      1.3: '130%',
                      1.5: '150%',
                    },
                    s.uiScale,
                    (v) => s.uiScale = v,
                  ),
                  note(l.uiScaleNote),
                  header(l.reading),
                  SwitchListTile(
                    value: s.boldResponses,
                    onChanged: (v) => s.boldResponses = v,
                    title: Text(l.boldResponses),
                    subtitle: Text(l.boldResponsesNote),
                  ),
                  SwitchListTile(
                    value: s.justifyText,
                    onChanged: (v) => s.justifyText = v,
                    title: Text(l.justifyText),
                    subtitle: Text(l.justifyTextNote),
                  ),
                  SwitchListTile(
                    value: s.compactText,
                    onChanged: (v) => s.compactText = v,
                    title: Text(l.compactText),
                    subtitle: Text(l.compactTextNote),
                  ),
                  SwitchListTile(
                    value: s.propersOnly,
                    onChanged: (v) => s.propersOnly = v,
                    title: Text(l.propersOnly),
                    subtitle: Text(l.propersOnlyNote),
                  ),
                  SwitchListTile(
                    value: s.showRubrics,
                    onChanged: (v) => s.showRubrics = v,
                    title: Text(l.showRubrics),
                    subtitle: Text(l.showRubricsNote),
                  ),
                  SwitchListTile(
                    value: s.hideSilent,
                    onChanged: (v) => s.hideSilent = v,
                    title: Text(l.hideSilent),
                    subtitle: Text(l.hideSilentNote),
                  ),
                  SwitchListTile(
                    value: s.pageMode,
                    onChanged: (v) => s.pageMode = v,
                    title: Text(l.pageMode),
                    subtitle: Text(l.pageModeNote),
                  ),
                  header(l.chant),
                  choices(
                    {
                      ChantMode.off: l.chantOff,
                      ChantMode.links: l.chantLinks,
                      ChantMode.inline: l.chantInline,
                    },
                    s.chantMode,
                    (v) => s.chantMode = v,
                  ),
                  note(l.chantModeNote),
                  if (s.chantMode == ChantMode.inline)
                    SwitchListTile(
                      value: s.hideChantText,
                      onChanged: (v) => s.hideChantText = v,
                      title: Text(l.hideChantText),
                      subtitle: Text(l.hideChantTextNote),
                    ),
                  header(l.guide),
                  SwitchListTile(
                    value: s.showActions,
                    onChanged: (v) => s.showActions = v,
                    title: Text(l.showActions),
                    subtitle: Text(l.showActionsNote),
                  ),
                  if (s.showActions) ...[
                    note(l.actionSignsNote),
                    _ActionSigns(lang: s.translation, style: t.bodySmall),
                  ],
                  SwitchListTile(
                    value: s.showExplanations,
                    onChanged: (v) => s.showExplanations = v,
                    title: Text(l.explanations),
                    subtitle: Text(l.explanationsNote),
                  ),
                  header(l.about),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: const Text('Missale Romanum'),
                    subtitle: Text(l.aboutNote),
                    trailing: Icon(Icons.chevron_right, color: p.ornament),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AboutScreen(),
                      ),
                    ),
                  ),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: Text(l.feedback),
                    subtitle: Text(l.feedbackNote),
                    trailing: Icon(Icons.feedback_outlined, color: p.ornament),
                    onTap: () => sendFeedback(context, s, reading: reading),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The font, the text size, and a sample of how the reader will look with
/// them. The sample follows the slider as it moves; the rest of the app (the
/// menus follow the text size) changes when it is let go, so the screen does
/// not shift under the finger.
class _FontAndSize extends StatefulWidget {
  const _FontAndSize({required this.settings, required this.sizeHeader});

  final Settings settings;
  final Widget sizeHeader;

  @override
  State<_FontAndSize> createState() => _FontAndSizeState();
}

class _FontAndSizeState extends State<_FontAndSize> {
  /// The slider's value while it is being dragged.
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final scale = _dragged ?? s.textScale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in readingFonts)
                ChoiceChip(
                  label: Text(
                    f,
                    style: TextStyle(
                      fontFamily: f,
                      fontFamilyFallback: glyphFallback,
                    ),
                  ),
                  selected: f == s.font,
                  onSelected: (_) => s.font = f,
                ),
            ],
          ),
        ),
        widget.sizeHeader,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Text('A', style: TextStyle(fontFamily: s.font, fontSize: 14)),
              Expanded(
                child: Slider(
                  value: scale,
                  min: 0.6,
                  max: 2.0,
                  divisions: 14,
                  label: '${(scale * 100).round()}%',
                  onChanged: (v) => setState(() => _dragged = v),
                  onChangeEnd: (v) {
                    s.textScale = v;
                    setState(() => _dragged = null);
                  },
                ),
              ),
              Text('A', style: TextStyle(fontFamily: s.font, fontSize: 26)),
              const SizedBox(width: 12),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: _Sample(settings: s, scale: scale),
        ),
      ],
    );
  }
}

/// What each sign inside the prayers means (the guide's actions).
class _ActionSigns extends StatelessWidget {
  const _ActionSigns({required this.lang, this.style});

  final String lang;
  final TextStyle? style;

  static final Future<Guide> _guide = MissalRepository().loadGuide();

  @override
  Widget build(BuildContext context) {
    final p = MissalPalette.of(context);
    final base = style ?? const TextStyle(fontSize: 14);
    return FutureBuilder(
      future: _guide,
      builder: (context, snapshot) {
        final guide = snapshot.data;
        if (guide == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
          child: Wrap(
            spacing: 18,
            runSpacing: 4,
            children: [
              for (final a in guide.symbolActions)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${guide.actionSymbol(a)}  ',
                        style: actionSignStyle(
                          base.copyWith(fontSize: (base.fontSize ?? 14) * 1.3),
                          p,
                        ),
                      ),
                      TextSpan(text: guide.actionLabel(a, lang)),
                    ],
                  ),
                  style: base,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// A title and text as the reader draws them, at the reader's own size.
class _Sample extends StatelessWidget {
  const _Sample({required this.settings, required this.scale});

  final Settings settings;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final p = MissalPalette.of(context);
    final styles = ReadingStyles(
      context,
      font: settings.font,
      scale: scale,
      boldPeople: settings.boldResponses,
      justify: settings.justifyText,
    );
    final media = MediaQuery.of(context);
    final metrics = ScreenMetrics.maybeOf(context);
    final translated = settings.showTranslation && !settings.rubricsOnly;
    Widget row(LineKind kind, String latin, String other) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RowView(
        row: PairRow(
          [OrdoLine(kind, latin)],
          [if (translated) OrdoLine(kind, other)],
        ),
        styles: styles,
        sideBySide: false,
        otherLang: translated ? 'la' : null,
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
      decoration: BoxDecoration(
        border: Border.all(color: p.ornament.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: MediaQuery(
        data: metrics == null
            ? media
            : media.copyWith(textScaler: metrics.readingScaler),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReadingScale(
                scale: scale,
                child: const SectionTitle('Lorem ipsum', 'Dolor sit amet'),
              ),
              row(
                LineKind.versicle,
                'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
                'Sed do eiusmod tempor incididunt ut labore.',
              ),
              row(
                LineKind.response,
                'Ut enim ad minim veniam.',
                'Quis nostrud exercitation ullamco.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
