import 'package:flutter/material.dart';

import '../theme.dart';

/// Base reading size before the user's text scale.
const _baseSize = 19.0;

/// Cormorant has a small x-height; nudge it to match the others visually.
double fontSizeFor(String font, double scale) =>
    _baseSize * scale * (font == 'Cormorant Garamond' ? 1.12 : 1.0);

/// Titles inside the reader (from the theme's sizes) at the text size.
class ReadingScale extends StatelessWidget {
  const ReadingScale({super.key, required this.scale, required this.child});

  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        textScaler: TextScaler.linear(media.textScaler.scale(1) * scale),
      ),
      child: child,
    );
  }
}

/// Text styles for one reading configuration.
class ReadingStyles {
  ReadingStyles(
    BuildContext context, {
    required this.font,
    required this.scale,
    this.boldPeople = false,
    this.justify = false,
  }) : palette = MissalPalette.of(context) {
    final p = palette;
    final size = fontSizeFor(font, scale);
    body = TextStyle(
      fontFamily: font,
      fontFamilyFallback: glyphFallback,
      fontSize: size,
      height: 1.45,
      color: p.ink,
    );
    // A lighter shade keeps the eye on the Latin. E-ink panels show grays
    // well, just not colors.
    translation = body.copyWith(
      fontSize: size * 0.86,
      fontStyle: FontStyle.italic,
      color: p.monochrome
          ? const Color(0xFF555555)
          : Color.lerp(p.ink, p.page, 0.4),
    );
    rubric = body.copyWith(fontSize: size * 0.8, color: p.rubric);
    label = withWeight(body.copyWith(color: p.rubric), FontWeight.w600);
    // Side by side, both columns share this line pitch so their lines line
    // up: a page can then break after any line without cutting either one.
    lineGrid = StrutStyle(
      fontFamily: font,
      fontFamilyFallback: glyphFallback,
      fontSize: size,
      height: 1.45,
      forceStrutHeight: true,
    );
  }

  final String font;

  /// The user's text size.
  final double scale;

  /// The server's and the people's answers are printed in bold.
  final bool boldPeople;

  /// The text is justified (both edges straight).
  final bool justify;

  TextAlign get align => justify ? TextAlign.justify : TextAlign.start;
  final MissalPalette palette;
  late final TextStyle body, translation, rubric, label;
  late final StrutStyle lineGrid;
}
