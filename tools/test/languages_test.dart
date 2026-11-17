import 'dart:io';

import 'package:missale_tools/languages.dart';
import 'package:missale_tools/model.dart';
import 'package:test/test.dart';

/// Adding a translation: add a `DoLanguage`, then these tests list what is
/// still missing for it.
void main() {
  test('Latin comes first; codes and folders are unique', () {
    expect(doLanguages.first.code, 'la');
    expect({
      for (final l in doLanguages) l.code,
    }, hasLength(doLanguages.length));
    expect({
      for (final l in doLanguages) l.folder,
    }, hasLength(doLanguages.length));
  });

  for (final l in doLanguages) {
    group(l.code, () {
      test('knows who speaks: priest and server prefixes', () {
        expect(l.speakers.values, containsAll([Kind.priest, Kind.server]));
      });

      test('has the Gospel announcement', () {
        expect(l.gospelAnnouncement, contains('✠'));
        expect(l.gospelAnnouncement, endsWith('N.'));
      });

      test('has been imported into the app', () {
        expect(
          File('../app/assets/data/ordo.${l.code}.json').existsSync(),
          isTrue,
          reason: 'run bin/import_ordo.dart',
        );
      });
    });
  }
}
