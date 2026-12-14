import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/citations.dart';

void main() {
  test('chapter and verse with a comma, except in English', () {
    expect(citations('Jo 6:3', 'pt'), 'Jo 6, 3');
    expect(citations('John 6:3', 'en'), 'John 6:3');
    expect(citations('Ps 80:2; 80:3', 'la'), 'Ps 80, 2; 80, 3');
    expect(citations('Matt 26:36-27:60', 'es'), 'Matt 26, 36-27, 60');
  });

  test('verses of one chapter joined by a full stop', () {
    expect(citations('Sl 32:12, 6.', 'pt'), 'Sl 32, 12.6.');
    expect(citations('Act 10:34, 42-48', 'fr'), 'Act 10, 34.42-48');
    expect(citations('2 Cor 4:1-6, 15-18', 'de'), '2 Cor 4, 1-6.15-18');
    expect(citations('1 Cor 11:24, 25', 'la'), '1 Cor 11, 24.25');
  });

  test('text without references is left alone', () {
    expect(citations('Oratio: Deus, qui', 'la'), 'Oratio: Deus, qui');
    expect(citations('Ps. 42, 1-5', 'la'), 'Ps. 42, 1-5');
  });
}
