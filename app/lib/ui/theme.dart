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
  final scheme = ColorScheme.fromSeed(
    seedColor: p.rubric,
    brightness: brightness,
    surface: p.page,
    onSurface: p.ink,
    primary: kind == AppTheme.eink ? Colors.black : p.rubric,
    onPrimary: kind == AppTheme.eink ? Colors.white : null,
    secondary: p.ornament,
    outline: kind == AppTheme.eink ? Colors.black : p.muted,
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
