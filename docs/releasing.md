# Releasing

## Version numbers

`version:` in `app/pubspec.yaml` is `MAJOR.MINOR.PATCH+BUILD`, e.g. `0.9.0+2`, and `appVersion` and
`appBuild` in `app/lib/features/about/about_screen.dart` repeat it (`test/widgets/about_test.dart`
fails when they differ).

- **MAJOR.MINOR.PATCH**, the version people see (About, Play's listing, the problem reports):
  - `0.9.x`: the closed test before the first public release;
  - `1.0.0`: the first public release;
  - MINOR for new features or texts (a translation, the regional feasts, a new kind of Mass);
  - PATCH for fixes only (a wrong text, a crash).
- **BUILD** is Play's version code: one more for **every** build uploaded to Play, in any track,
  never reused or lowered, even when the version stays (a second upload of `0.9.0` is `0.9.0+3`).
  Play refuses a build whose code it has already seen, and Android will not install a lower code
  over a higher one.

The problem report sends both (`app.version`, `app.build`), so a report says which build it came
from; the feedback site's digest shows them on each report and counts reports by version.

To release: raise the version and the build in both places, run `flutter test`, build, upload, then
tag the commit: `git tag v0.9.0+2`.

## The upload key

Google Play signs the app people download with its own key (Play App Signing); the build you upload
is signed with **your upload key**. Lose it and you must ask Google to reset it (possible, but days
of delay); let someone else have it and they can upload builds as you. So:

1. Create it once, outside the repository (here in your user folder), in PowerShell:

   ```powershell
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v `
     -keystore "$env:USERPROFILE\keys\missale-upload.jks" -storetype JKS `
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

   (Create the folder first: `mkdir $env:USERPROFILE\keys`.) It asks for a password (choose a long
   one; use the same for the key when asked) and for a name and organization: these go into the
   certificate, which Google sees but users do not.

2. Write `app/android/key.properties` (git-ignored, as is every `*.keystore`/`*.jks` there):

   ```properties
   storeFile=C:/Users/YOU/keys/missale-upload.jks
   storePassword=THE PASSWORD
   keyAlias=upload
   keyPassword=THE PASSWORD
   ```

   Forward slashes in the path. `android/app/build.gradle.kts` uses it whenever the file exists.

3. **Back it up now**: the `.jks` file and the password, together, in two places that are not this
   computer (a password manager that stores files, an encrypted USB stick). Never in git, e-mail or
   a cloud folder shared with anyone.

4. Check: `cd app && flutter build appbundle`, then

   ```powershell
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -printcert -jarfile build\app\outputs\bundle\release\app-release.aab
   ```

   should print your certificate, not "Android Debug".

5. On the first upload, Play Console offers Play App Signing: accept it (Google keeps the app's
   signing key; yours stays the upload key).
