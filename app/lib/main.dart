import 'package:flutter/material.dart';

import 'data/day_widget.dart';
import 'data/licenses.dart';
import 'data/missal_repository.dart';
import 'features/home/home_screen.dart';
import 'features/settings/settings.dart';
import 'l10n/app_localizations.dart';
import 'ui/screen_metrics.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicenses();
  final settings = await Settings.load();
  final pxPerCm = await ScreenMetrics.measure();
  final repository = MissalRepository();
  runApp(
    MissaleApp(settings: settings, repository: repository, pxPerCm: pxPerCm),
  );
  DayWidget.follow(settings, repository);
}

class MissaleApp extends StatelessWidget {
  const MissaleApp({
    super.key,
    required this.settings,
    required this.repository,
    this.pxPerCm,
  });

  final Settings settings;
  final MissalRepository repository;

  /// Logical pixels to the centimetre measured on the device, if known.
  final double? pxPerCm;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) => MaterialApp(
      title: 'Missale Romanum',
      // The menus in the app's language (Settings), Flutter's own widgets
      // (the date picker) too.
      locale: Locale(settings.appLanguage),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(settings.theme, settings.font),
      themeAnimationDuration: settings.theme == AppTheme.eink
          ? Duration.zero
          : kThemeAnimationDuration,
      scrollBehavior: settings.theme == AppTheme.eink
          ? const EinkScrollBehavior()
          : null,
      // The interface's text follows the text size and is larger on a
      // screen whose logical pixels are small (or as set); the reader takes
      // the system's scaler back.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final measured = pxPerCm ?? ScreenMetrics.nominalPxPerCm;
        final scale = ScreenMetrics.interfaceScale(
          settings.uiScale > 0
              ? settings.uiScale
              : ScreenMetrics.autoScale(measured),
          settings.textScale,
        );
        return ScreenMetrics(
          pxPerCm: measured,
          uiScale: scale,
          readingScaler: media.textScaler,
          child: MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(media.textScaler.scale(1) * scale),
            ),
            child: child!,
          ),
        );
      },
      home: HomeScreen(settings: settings, repository: repository),
    ),
  );
}
