import 'dart:io';

import 'package:missale_tools/do_files.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

const ctx = DoContext();

List<String> process(String text) => processConditionals(text.split('\n'), ctx);

void main() {
  group('vero', () {
    test('rubric conditions for 1962', () {
      expect(vero('rubrica 196', ctx), isTrue);
      expect(vero('rubrica 1960', ctx), isTrue);
      expect(vero('rubrica 1955', ctx), isFalse);
      expect(vero('rubrica 1955 aut rubrica 196', ctx), isTrue);
      expect(vero('rubrica tridentina', ctx), isFalse);
      expect(vero('rubrica cisterciensis', ctx), isFalse);
      expect(vero('communi Summorum Pontificum', ctx), isTrue);
      expect(vero('rubrica 196 nisi rubrica 1960', ctx), isFalse);
      expect(vero('', ctx), isTrue);
    });

    test('the Mass, not the Office', () {
      expect(vero('ad missam', ctx), isTrue);
      expect(vero('tempore paschali', ctx), isFalse); // unknown at import
    });
  });

  group('processConditionals', () {
    test('sed replaces the previous line', () {
      expect(process(';;Duplex;;3\n(sed rubrica 196)\n;;III. classis;;3'), [
        ';;III. classis;;3',
      ]);
      expect(process(';;Duplex;;3\n(sed rubrica 1570)\n;;Simplex;;1'), [
        ';;Duplex;;3',
      ]);
    });

    test('omittitur drops the previous chunk', () {
      expect(
        process('Allelúja.\nV. Verse.\n(sed rubrica 196 omittitur)\nkept'),
        ['kept'],
      );
    });

    test('a condition with a sequel on the same line', () {
      expect(process('(rubrica 196) only for 1962'), ['only for 1962']);
      expect(process('(rubrica 1570) not for 1962\nalways'), ['always']);
    });
  });

  test('substitutions select lines and edit text', () {
    expect(applySubstitutions('a\nb\nc\n', '2'), 'b\n');
    expect(applySubstitutions('a\nb\nc\n', '1-2'), 'a\nb\n');
    expect(applySubstitutions('a\nb\nc\n', '!1'), 'b\nc\n');
    expect(applySubstitutions('Ant. x', r's/^Ant\. //'), 'x');
  });

  // Against the real DO files, when a checkout is present.
  final www = p.join('..', '.cache', 'divinum-officium', 'web', 'www');
  group(
    'DO files',
    skip: !Directory(www).existsSync() ? 'no DO checkout in .cache' : null,
    () {
      final files = DoFiles(www);

      test('a saint taking parts from a Common', () {
        final s = files.resolved('la', 'Sancti/12-04')!;
        expect(s['Introitus'], contains('In médio Ecclésiæ'));
        expect(s['Oratio'], startsWith('Deus, qui beátum Petrum Chrysólogum'));
        expect(s.values.any((t) => t.contains('@')), isFalse);
      });

      test('only the rank for 1962 is kept', () {
        // DO: ";;Duplex;;3" then "(sed rubrica 1963)" and "(sed rubrica
        // cisterciensis)" alternatives, which do not apply to 1960.
        final rank = files.resolved('la', 'Sancti/12-04')!['Rank']!;
        expect(rank.trim(), ';;Duplex;;3;;vide C4a');
      });

      test('a translation resolves only within its own language', () {
        final pt = files.resolved('pt', 'Tempora/Adv1-0');
        expect(pt?['Oratio'], isNotNull);
        expect(pt!['Oratio'], isNot(contains('Excita, quǽsumus')));
      });
    },
  );
}
