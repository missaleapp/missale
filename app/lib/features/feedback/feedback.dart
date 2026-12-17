import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/screen_metrics.dart';
import '../about/about_screen.dart';
import '../settings/settings.dart';

/// The form where problems and suggestions are sent (a site of its own,
/// `docs/feedback-site.md`). Empty, the app would give the address
/// [feedbackEmail] instead, as it does when no browser opens it.
const feedbackUrl = 'https://missale-feedback.olenscki.com/';

/// Where to write when the form cannot be opened.
const feedbackEmail = 'missale.app@gmail.com';

/// The version of the report's shape; the site reads it to parse the rest.
const reportFormat = 1;

/// What the screen shown knows of what is read (the Mass, its date, the
/// position), for a report sent from it.
typedef ReadingReport = Map<String, Object?> Function();

/// Reports a problem or suggests an improvement: the app's details (version,
/// device, settings, what is read) are copied for the person to paste, and
/// the form opened with them in its address too (after `#`, which the
/// browser never sends to a server: the page reads them itself). Without a
/// browser, or before the site exists, says where to write instead.
Future<void> sendFeedback(
  BuildContext context,
  Settings settings, {
  ReadingReport? reading,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final screen = _screenReport(context);
  final report = buildReport(
    settings: settings,
    device: await _deviceInfo(),
    screen: screen,
    reading: reading?.call(),
  );
  await Clipboard.setData(ClipboardData(text: reportText(report)));
  final url = reportUrl(report, settings.appLanguage);
  final opened = url != null && await _open(url);
  if (!context.mounted) return;
  if (opened) {
    messenger?.showSnackBar(SnackBar(content: Text(l.feedbackCopied)));
    return;
  }
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.feedback),
      content: SelectableText(
        url == null
            ? l.feedbackByEmail(feedbackEmail)
            : l.feedbackNoBrowser(feedbackUrl, feedbackEmail),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    ),
  );
}

/// The report: plain values only, nothing that names the person.
Map<String, Object?> buildReport({
  required Settings settings,
  Map<String, Object?> device = const {},
  Map<String, Object?> screen = const {},
  Map<String, Object?>? reading,
  DateTime? now,
}) {
  final t = now ?? DateTime.now();
  return {
    'format': reportFormat,
    'app': {
      'version': device['version'] ?? appVersion,
      'build': device['build'] ?? appBuild,
    },
    'created': t.toUtc().toIso8601String(),
    // The person's own date: "today's Mass" depends on it.
    'today': reportDate(t),
    'device': {
      'platform': defaultTargetPlatform.name,
      for (final k in ['manufacturer', 'model', 'android', 'sdk'])
        if (device[k] != null) k: device[k],
    },
    if (screen.isNotEmpty) 'screen': screen,
    'settings': settingsReport(settings),
    'reading': ?reading,
  };
}

/// Every setting, by the name it is stored under.
Map<String, Object?> settingsReport(Settings s) => {
  'appLanguage': s.appLanguage,
  'showTranslation': s.showTranslation,
  'rubricsOnly': s.rubricsOnly,
  'layout': s.layout.name,
  'theme': s.theme.name,
  'font': s.font,
  'textScale': s.textScale,
  'uiScale': s.uiScale,
  'justifyText': s.justifyText,
  'pageMode': s.pageMode,
  'massForm': s.massForm.name,
  'chantMode': s.chantMode.name,
  'hideChantText': s.hideChantText,
  'showRubrics': s.showRubrics,
  'showActions': s.showActions,
  'hideSilent': s.hideSilent,
  'showExplanations': s.showExplanations,
  'boldResponses': s.boldResponses,
  'compactText': s.compactText,
  'propersOnly': s.propersOnly,
};

/// The report as copied: a line saying what it is, then its JSON. The site
/// takes the JSON from the first "{" to the last "}".
String reportText(Map<String, Object?> report) =>
    'Missale Romanum — report details\n'
    '${const JsonEncoder.withIndent('  ').convert(report)}\n';

/// The form's address with the report after `#r=` (base64url of its JSON,
/// no padding) and the person's language in `lang`; null while there is no
/// form.
Uri? reportUrl(
  Map<String, Object?> report,
  String lang, {
  String form = feedbackUrl,
}) {
  if (form.isEmpty) return null;
  final base = Uri.parse(form);
  final data = base64Url
      .encode(utf8.encode(jsonEncode(report)))
      .replaceAll('=', '');
  return base.replace(
    queryParameters: {...base.queryParameters, 'lang': lang},
    fragment: 'r=$data',
  );
}

/// The report's JSON from what [reportUrl] put after `#r=`: the site's side,
/// here for the tests.
Map<String, Object?> decodeReportFragment(String fragment) {
  var data = fragment.substring(fragment.indexOf('r=') + 2);
  data = data.padRight((data.length + 3) ~/ 4 * 4, '=');
  return (jsonDecode(utf8.decode(base64Url.decode(data))) as Map)
      .cast<String, Object?>();
}

/// A date as the report writes it, "2026-12-11".
String reportDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

Map<String, Object?> _screenReport(BuildContext context) {
  final media = MediaQuery.maybeOf(context);
  if (media == null) return const {};
  final metrics = ScreenMetrics.maybeOf(context);
  double round(double v) => (v * 100).roundToDouble() / 100;
  return {
    'width': media.size.width.round(),
    'height': media.size.height.round(),
    'pixelRatio': round(media.devicePixelRatio),
    if (metrics != null) 'pxPerCm': round(metrics.pxPerCm),
    if (metrics != null) 'uiScale': round(metrics.uiScale),
  };
}

const _channel = MethodChannel('missale/device');

Future<Map<String, Object?>> _deviceInfo() async {
  try {
    final m = await _channel.invokeMapMethod<String, Object?>('info');
    return m ?? const {};
  } on MissingPluginException {
    return const {}; // not Android (iOS for now, tests)
  } on PlatformException {
    return const {};
  }
}

Future<bool> _open(Uri url) async {
  try {
    return await _channel.invokeMethod<bool>('open', url.toString()) ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}
