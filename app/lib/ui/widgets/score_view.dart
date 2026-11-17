import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/chant.dart';
import '../theme.dart';

/// One system (line of music) of a score, scaled to [width], in the
/// theme's ink (the SVG is drawn in `currentColor`).
class ScoreSystem extends StatelessWidget {
  const ScoreSystem({
    super.key,
    required this.svg,
    required this.file,
    required this.system,
    required this.width,
  });

  /// The system's own SVG, its glyphs in place ([ChantBook.systems]).
  final String svg;
  final ChantFile file;
  final int system;
  final double width;

  @override
  Widget build(BuildContext context) {
    final (_, height) = file.bands[system];
    return SvgPicture.string(
      svg,
      width: width,
      height: height * width / file.width,
      fit: BoxFit.fill,
      theme: SvgTheme(currentColor: MissalPalette.of(context).ink),
      excludeFromSemantics: true,
    );
  }
}

/// A score's systems one below the other, at [width]; [system] wraps each
/// one (a unit of page mode, so pages break between systems).
List<Widget> scoreSystems(
  List<String> svgs,
  ChantFile file,
  double width, {
  Widget Function(Widget child)? system,
}) => [
  for (var i = 0; i < svgs.length && i < file.bands.length; i++)
    (system ?? (w) => w)(
      ScoreSystem(svg: svgs[i], file: file, system: i, width: width),
    ),
];
