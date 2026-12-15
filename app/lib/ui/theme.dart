import 'package:flutter/material.dart';

import '../features/settings/settings.dart';

/// Liturgical colors and reading styles, available via
/// `Theme.of(context).extension<MissalPalette>()!` (or [MissalPalette.of]).
@immutable
class MissalPalette extends ThemeExtension<MissalPalette> {
  const MissalPalette({
    required this.page,
    required this.ink,
    required this.rubric,
    required this.ornament,
    required this.muted,
    required this.monochrome,
    required this.animations,
  });

  final Color page, ink, rubric, ornament, muted;

  /// No color available (e-ink): rubrics are marked with a rule instead
  /// of red.
  final bool monochrome;

  /// False on e-ink: no transitions, ripples or animated scrolling.
  final bool animations;

  static MissalPalette of(BuildContext context) =>
      Theme.of(context).extension<MissalPalette>()!;

  static const classic = MissalPalette(
    page: Color(0xFFF8F3E8),
    ink: Color(0xFF2A211A),
    rubric: Color(0xFFA3201C),
    ornament: Color(0xFF9A7B3A),
    muted: Color(0xFF7A6D60),
    monochrome: false,
    animations: true,
  );

  static const dark = MissalPalette(
    page: Color(0xFF15120F),
    ink: Color(0xFFE8DFCF),
    rubric: Color(0xFFE07A6E),
    ornament: Color(0xFFC9A75F),
    muted: Color(0xFF9C9182),
    monochrome: false,
    animations: true,
  );

  /// Pure black background: OLED pixels switch off. Ink is softened to
  /// avoid glare in a dark church.
  static const oled = MissalPalette(
    page: Color(0xFF000000),
    ink: Color(0xFFD9D2C5),
    rubric: Color(0xFFC9584D),
    ornament: Color(0xFF8E7642),
    muted: Color(0xFF8A8276),
    monochrome: false,
    animations: true,
  );

  static const eink = MissalPalette(
    page: Color(0xFFFFFFFF),
    ink: Color(0xFF000000),
    rubric: Color(0xFF000000),
    ornament: Color(0xFF000000),
    muted: Color(0xFF000000),
    monochrome: true,
    animations: false,
  );

  @override
  MissalPalette copyWith() => this;

  @override
  MissalPalette lerp(MissalPalette? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

/// Sets the weight both as [FontWeight] (static fonts) and as a `wght`
/// variation (EB Garamond and Cormorant ship as variable fonts).
TextStyle withWeight(TextStyle s, FontWeight w) => s.copyWith(
  fontWeight: w,
  fontVariations: [FontVariation('wght', w.value.toDouble())],
);

const smallCaps = [FontFeature.enable('smcp')];

/// Fonts used for characters missing from the reading font (℣ ℟ ✠).
const glyphFallback = ['Junicode'];

MissalPalette paletteFor(AppTheme kind) => switch (kind) {
  AppTheme.classic => MissalPalette.classic,
  AppTheme.dark => MissalPalette.dark,
  AppTheme.oled => MissalPalette.oled,
  AppTheme.eink => MissalPalette.eink,
};

ThemeData buildTheme(AppTheme kind, String font) {
  final p = paletteFor(kind);
  final brightness = kind == AppTheme.dark || kind == AppTheme.oled
      ? Brightness.dark
      : Brightness.light;
  final eink = kind == AppTheme.eink;
  // E-ink: black and white only. A scheme from a seed fills the selected
  // chip, the switch's track and the sheets with greys a monochrome screen
  // shows as a faint, uneven shade.
  final scheme = eink
      ? _einkScheme
      : ColorScheme.fromSeed(
          seedColor: p.rubric,
          brightness: brightness,
          surface: p.page,
          onSurface: p.ink,
          primary: kind == AppTheme.eink ? Colors.black : p.rubric,
          onPrimary: kind == AppTheme.eink ? Colors.white : null,
          secondary: p.ornament,
          outline: kind == AppTheme.eink ? Colors.black : p.muted,
        );
  final einkSide = const BorderSide(color: Colors.black, width: 1.5);
  final einkShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(6),
    side: einkSide,
  );
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    brightness: brightness,
  );
  final text = base.textTheme.apply(
    fontFamily: font,
    fontFamilyFallback: glyphFallback,
    bodyColor: p.ink,
    displayColor: p.ink,
  );

  return base.copyWith(
    scaffoldBackgroundColor: p.page,
    textTheme: text,
    extensions: [p],
    appBarTheme: AppBarTheme(
      backgroundColor: p.page,
      foregroundColor: p.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: kind == AppTheme.eink ? 0 : 1,
      centerTitle: true,
      titleTextStyle: text.titleLarge?.copyWith(
        letterSpacing: 1.2,
        fontFeatures: smallCaps,
      ),
      shape: kind == AppTheme.eink
          ? const Border(bottom: BorderSide(color: Colors.black, width: 1.5))
          : null,
    ),
    dividerTheme: DividerThemeData(
      color: p.ornament.withValues(alpha: 0.5),
      thickness: 1,
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: p.page,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: p.page,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(
          color: p.ornament.withValues(alpha: kind == AppTheme.eink ? 1 : 0.45),
        ),
      ),
    ),
    // E-ink: every control framed, the selected one black with white text.
    chipTheme: eink
        ? ChipThemeData(
            side: einkSide,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            color: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? Colors.black
                  : Colors.white,
            ),
            checkmarkColor: Colors.white,
            // The chip resolves only its label's colour by state (a
            // WidgetStateTextStyle loses it: the unselected labels went
            // blank); ChoiceChip puts secondaryLabelStyle over it when
            // selected.
            labelStyle: TextStyle(
              color: WidgetStateColor.resolveWith(
                (s) => s.contains(WidgetState.selected)
                    ? Colors.white
                    : Colors.black,
              ),
            ),
            secondaryLabelStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          )
        : null,
    textButtonTheme: eink
        ? TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: Colors.black,
              shape: einkShape,
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
          )
        : null,
    outlinedButtonTheme: eink
        ? OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.black,
              side: einkSide,
              shape: einkShape,
            ),
          )
        : null,
    filledButtonTheme: eink
        ? FilledButtonThemeData(style: FilledButton.styleFrom(shape: einkShape))
        : null,
    iconButtonTheme: eink
        ? IconButtonThemeData(
            style: IconButton.styleFrom(
              foregroundColor: Colors.black,
              side: const BorderSide(color: Colors.black),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          )
        : null,
    switchTheme: eink
        ? SwitchThemeData(
            thumbColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? Colors.white
                  : Colors.black,
            ),
            trackColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? Colors.black
                  : Colors.white,
            ),
            trackOutlineColor: const WidgetStatePropertyAll(Colors.black),
            trackOutlineWidth: const WidgetStatePropertyAll(1.5),
          )
        : null,
    sliderTheme: eink
        ? const SliderThemeData(
            activeTrackColor: Colors.black,
            inactiveTrackColor: Colors.black,
            thumbColor: Colors.black,
            trackHeight: 2,
            overlayColor: Colors.transparent,
          )
        : null,
    listTileTheme: eink
        ? const ListTileThemeData(
            selectedColor: Colors.black,
            selectedTileColor: Colors.white,
          )
        : null,
    bottomSheetTheme: eink
        ? const BottomSheetThemeData(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            dragHandleColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              side: BorderSide(color: Colors.black, width: 1.5),
            ),
          )
        : null,
    dialogTheme: eink
        ? DialogThemeData(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: einkShape,
          )
        : null,
    expansionTileTheme: eink
        ? const ExpansionTileThemeData(
            iconColor: Colors.black,
            collapsedIconColor: Colors.black,
          )
        : null,
    splashFactory: p.animations ? base.splashFactory : NoSplash.splashFactory,
    highlightColor: p.animations ? null : Colors.transparent,
    pageTransitionsTheme: p.animations
        ? base.pageTransitionsTheme
        : const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: _NoTransition(),
              TargetPlatform.iOS: _NoTransition(),
            },
          ),
  );
}

/// Black and white only, for e-ink: containers white, what is selected or
/// on black with white on it.
const _einkScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Colors.black,
  onPrimary: Colors.white,
  primaryContainer: Colors.black,
  onPrimaryContainer: Colors.white,
  secondary: Colors.black,
  onSecondary: Colors.white,
  secondaryContainer: Colors.black,
  onSecondaryContainer: Colors.white,
  tertiary: Colors.black,
  onTertiary: Colors.white,
  tertiaryContainer: Colors.black,
  onTertiaryContainer: Colors.white,
  error: Colors.black,
  onError: Colors.white,
  surface: Colors.white,
  onSurface: Colors.black,
  onSurfaceVariant: Colors.black,
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: Colors.white,
  surfaceContainer: Colors.white,
  surfaceContainerHigh: Colors.white,
  surfaceContainerHighest: Colors.white,
  outline: Colors.black,
  outlineVariant: Colors.black,
  inverseSurface: Colors.black,
  onInverseSurface: Colors.white,
  inversePrimary: Colors.white,
  shadow: Colors.transparent,
  scrim: Colors.black54,
  surfaceTint: Colors.transparent,
);

/// Instant page changes: transitions ghost and flash on e-ink screens.
class _NoTransition extends PageTransitionsBuilder {
  const _NoTransition();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

/// Disables overscroll glow/stretch on e-ink.
class EinkScrollBehavior extends MaterialScrollBehavior {
  const EinkScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();
}
