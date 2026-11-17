import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// How large things really are on this screen, and how much larger the
/// interface's text is drawn.
///
/// Flutter measures in logical pixels, nominally 160 to the inch; Android
/// gives the real density too (`MainActivity.kt`, channel `missale/screen`).
/// Some e-readers set the logical density low, so the same text is
/// physically smaller there: the interface's text is enlarged to make up for
/// it (or by the setting), and a chant score's engraving is chosen by the
/// column's real width in centimetres.
class ScreenMetrics extends InheritedWidget {
  const ScreenMetrics({
    super.key,
    required this.pxPerCm,
    required this.uiScale,
    required this.readingScaler,
    required super.child,
  });

  /// Nominal logical pixels to the centimetre (160 to the inch).
  static const nominalPxPerCm = 160 / 2.54;

  /// Logical pixels to the centimetre on this screen.
  final double pxPerCm;

  /// How much larger the interface's text is drawn than the system's.
  final double uiScale;

  /// The system's text scaler, without [uiScale]: the reader's text has its
  /// own size (Settings › Text size).
  final TextScaler readingScaler;

  static ScreenMetrics? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ScreenMetrics>();

  /// [pxPerCm] here, or the nominal one (tests, other platforms).
  static double pxPerCmOf(BuildContext context) =>
      maybeOf(context)?.pxPerCm ?? nominalPxPerCm;

  /// The interface's text size for [measuredPxPerCm] logical pixels to the
  /// centimetre: as much larger as the screen's logical pixels are smaller
  /// than nominal, between 1 and 1.6.
  static double autoScale(double measuredPxPerCm) =>
      (measuredPxPerCm / nominalPxPerCm).clamp(1.0, 1.6);

  /// The interface's text size for its own adjustment [chosen] (automatic
  /// or as set) and the user's text size, within what the menus can hold.
  static double interfaceScale(double chosen, double textScale) =>
      (chosen * textScale).clamp(0.8, 2.0);

  /// Logical pixels to the centimetre measured on this device, or null
  /// where unknown (not Android, tests, an implausible reading).
  static Future<double?> measure() async {
    try {
      final m = await const MethodChannel('missale/screen')
          .invokeMapMethod<String, double>('metrics');
      final xdpi = m?['xdpi'], density = m?['density'];
      if (xdpi == null || density == null || xdpi < 100 || density <= 0) {
        return null;
      }
      return xdpi / density / 2.54;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  bool updateShouldNotify(ScreenMetrics old) =>
      old.pxPerCm != pxPerCm ||
      old.uiScale != uiScale ||
      old.readingScaler != readingScaler;
}
