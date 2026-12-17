import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/theme.dart';

/// The app's version and build number, as `version:` in pubspec.yaml
/// (`0.9.0+2`); `test/widgets/about_test.dart` fails when they differ.
/// MAJOR.MINOR.PATCH: 0.9.x the closed test, 1.0.0 the first public
/// release; MINOR for new features or texts, PATCH for fixes. The build
/// number is Play's version code: one more for every build uploaded, never
/// reused (`docs/releasing.md`).
const appVersion = '0.9.0';
const appBuild = 2;

/// A source of the app's texts, scores or fonts: its name, what it gives,
/// and its licence.
/// How the French Propers' translators asked to be credited.
const barrouxCredit =
    'Traduction française du Propre © Abbaye Sainte-Madeleine du Barroux, '
    'avec son aimable autorisation. Tous droits réservés.';

typedef _Source = ({String name, String what, String licence});

/// What the app is, where each of its texts comes from (as
/// `data/SOURCES.md` records it), and the licences that travel with them.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = MissalPalette.of(context);
    final t = Theme.of(context).textTheme;
    final pd = l.publicDomain;
    const ofl = 'SIL Open Font License 1.1';

    final groups = <String, List<_Source>>{
      l.aboutTexts: [
        (name: 'Divinum Officium', what: l.aboutDo, licence: 'MIT'),
        (
          name: 'F. X. Lasance, F. A. Walsh, The New Roman Missal (1945)',
          what: l.aboutLasance,
          licence: pd,
        ),
        (name: 'Douay-Rheims Bible (1899)', what: l.aboutDouay, licence: pd),
        (
          name: 'Felipe Scío de San Miguel, Nuevo Testamento (1797)',
          what: l.aboutScio,
          licence: pd,
        ),
        (
          name: 'F. Torres Amat, La Sagrada Biblia (1836)',
          what: l.aboutTorresAmat,
          licence: pd,
        ),
        (
          name:
              'J. Pulido y Espinosa, Misal romano (1851); '
              'A. Romero Molinero, Nuevo Eucologio romano (1846)',
          what: l.aboutSpanishMissals,
          licence: pd,
        ),
        (
          name: 'Abbaye Sainte-Madeleine du Barroux',
          // The wording the abbey asked for (2026-12-11), in French in
          // every language: `docs/permissions/barroux.md`.
          what: barrouxCredit,
          licence: '',
        ),
        (
          name:
              'P. Guéranger, L. Fromage, L’Année liturgique (1841–1901)',
          what: l.aboutGueranger,
          licence: pd,
        ),
        (
          name: 'J.-B. Glaire, La Sainte Bible',
          what: l.aboutGlaire,
          licence: pd,
        ),
        (
          name: 'J. F. von Allioli, Die Heilige Schrift (1914)',
          what: l.aboutAllioli,
          licence: pd,
        ),
        (
          name:
              'A. Schott, Das Meßbuch der hl. Kirche (1894); '
              'G. M. Pachtler, Meßbuch für das katholische Pfarrkind (1863); '
              'M. A. Wickel, Das Meßbuch der römisch-katholischen Kirche (1845)',
          what: l.aboutGermanMissals,
          licence: pd,
        ),
        (name: '', what: l.aboutOwn, licence: 'CC BY 4.0'),
      ],
      l.aboutChant: [
        (name: 'GregoBase', what: l.aboutGregobase, licence: 'CC0'),
        (name: 'Gregorio', what: l.aboutGregorio, licence: ofl),
      ],
      l.aboutFonts: [
        (
          name:
              'EB Garamond, Cormorant Garamond, Libertinus Serif, Junicode, '
              'Grenze Gotisch',
          what: l.aboutFontList,
          licence: ofl,
        ),
      ],
    };

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
      child: Text(
        text,
        style: t.titleMedium?.copyWith(
          color: p.rubric,
          letterSpacing: 1.2,
          fontFeatures: smallCaps,
        ),
      ),
    );

    Widget source(_Source s) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (s.name.isNotEmpty)
            Text(
              s.name,
              style: t.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
            ),
          Text(
            s.licence.isEmpty ? s.what : '${s.what} · ${s.licence}',
            style: t.bodySmall,
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.about)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: EdgeInsets.only(
              bottom: 32 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Text(
                  'Missale Romanum',
                  style: t.headlineSmall?.copyWith(color: p.rubric),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Text(l.aboutVersion('$appVersion ($appBuild)'), style: t.bodySmall),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Text(l.aboutIntro, style: t.bodyMedium),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Text(l.aboutOwnLicence, style: t.bodySmall),
              ),
              for (final MapEntry(key: title, value: sources)
                  in groups.entries) ...[
                header(title),
                for (final s in sources) source(s),
              ],
              const SizedBox(height: 16),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Text(l.aboutLicences),
                trailing: Icon(Icons.chevron_right, color: p.ornament),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Missale Romanum',
                  applicationVersion: appVersion,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
