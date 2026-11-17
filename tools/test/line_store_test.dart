import 'dart:convert';

import 'package:missale_tools/line_store.dart';
import 'package:test/test.dart';

void main() {
  test('the Propers round-trip, each identical block stored once', () {
    final prayer = {
      'lines': [
        {'k': 'text', 't': 'Da, quǽsumus, Dómine.\nper Christum'},
        {'k': 'response', 't': 'Amen.'},
      ],
      'conclusion': 1,
      'source': 'A book',
    };
    final files = <String, Object?>{
      'Commune/C4': {
        'title': 'Commune Confessoris Pontificis',
        'sections': {'Oratio': prayer},
      },
      'Sancti/12-06': {
        'title': 'S. Nicolai',
        'rank': ['S. Nicolai', 'Duplex', '3', 'vide C4'],
        'sections': {
          'Oratio': prayer,
          'Graduale': {
            'when': 'nD',
            'lines': [
              {'k': 'rubric', 't': 'Ps 88:21'},
            ],
            'align': [
              [1, 1],
            ],
          },
        },
      },
    };
    final text = encodePropers(files);
    final lines = const LineSplitter().convert(text);
    expect(lines, hasLength(3)); // the header and two distinct blocks
    expect(jsonDecode(lines.first)['format'], lineStoreFormat);
    expect(jsonEncode(decodePropers(text)), jsonEncode(files));
  });

  test('a store of another format is refused', () {
    expect(() => decodeLineStore('{"format":1}\n[]\n'), throwsFormatException);
  });
}
