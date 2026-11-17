import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The licence texts the bundled fonts and texts require to travel with
/// them (`assets/licenses/`), shown in the licence page with Flutter's and
/// the packages' own: each asset under the names it covers.
const bundledLicenses = {
  // This app's own: the code (MIT) and the texts written for it (CC BY 4.0),
  // copies of the repository's LICENSE and LICENSE-TEXTS.
  'assets/licenses/Missale-MIT.txt': ['Missale Romanum'],
  'assets/licenses/Missale-CC-BY-4.0.txt': ['Missale Romanum'],
  'assets/licenses/DivinumOfficium-MIT.txt': ['Divinum Officium'],
  'assets/licenses/EBGaramond-OFL.txt': ['EB Garamond'],
  'assets/licenses/CormorantGaramond-OFL.txt': ['Cormorant Garamond'],
  'assets/licenses/Libertinus-OFL.txt': ['Libertinus Serif'],
  'assets/licenses/Junicode-OFL.txt': ['Junicode'],
  'assets/licenses/GrenzeGotisch-OFL.txt': ['Grenze Gotisch'],
  'assets/licenses/Greciliae-OFL.txt': ['Greciliae (Gregorio)'],
};

/// Adds [bundledLicenses] to the [LicenseRegistry]; read only when the
/// licence page asks.
void registerLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: asset, value: packages)
        in bundledLicenses.entries) {
      yield LicenseEntryWithLineBreaks(
        packages,
        await rootBundle.loadString(asset),
      );
    }
  });
}
