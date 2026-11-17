import 'dart:io';

import 'package:missale_tools/bible.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test('Missal references', () {
    String? parse(String s) => parseReference(s)?.toString();
    expect(parse('Luc 1:26-38'), 'LUK [((1, 26), (1, 38))]');
    expect(parse('3 Reg 17:8-16'), '1KI [((17, 8), (17, 16))]');
    expect(parse('1 John 3:13-18'), '1JN [((3, 13), (3, 18))]');
    expect(parse('1. Tim 4:8-16.'), '1TI [((4, 8), (4, 16))]');
    expect(
      parse('Joannes 15:26-27; 16:1-4'),
      'JHN [((15, 26), (15, 27)), ((16, 1), (16, 4))]',
    );
    expect(
      parse('Eccli 44:16-27; 45, 3-20'),
      'SIR [((44, 16), (44, 27)), ((45, 3), (45, 20))]',
    );
    expect(
      parse('Apoc 11:19; 12:1, 10'),
      'REV [((11, 19), (11, 19)), ((12, 1), (12, 1)), ((12, 10), (12, 10))]',
    );
    expect(parse('Hic genuflectitur, et pausatur aliquantulum.'), isNull);
    expect(parse('c. 12'), isNull);
  });

  final dra = p.join('..', '.cache', 'bibles', 'engDRA');
  test(
    'Douay-Rheims, in the Vulgate numbering',
    skip: Directory(dra).existsSync() ? null : 'no Bible in .cache/bibles',
    () {
      final bible = Bible.fromUsfm(dra, 'Douay-Rheims');
      expect(
        bible.text(parseReference('Luc 1:28')!),
        'And the angel being come in, said unto her: Hail, full of grace, '
        'the Lord is with thee: blessed art thou among women.',
      );
      expect(
        bible.text(parseReference('Ps 22:1')!),
        contains('The Lord ruleth me'),
      );
      expect(
        bible.text(parseReference('Dan 3:90')!),
        startsWith('O all ye religious'),
      );
      expect(bible.text(parseReference('Luc 99:1')!), isNull);
    },
  );
}
