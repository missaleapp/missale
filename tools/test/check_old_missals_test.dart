import 'package:test/test.dart';

import '../bin/check_old_missals.dart';

void main() {
  test('the stock words of prayers are no evidence', () {
    expect(stems('Wir bitten Dich, allmächtiger Gott'), isEmpty);
    expect(stems('Verleihe, o Herr, Barmherzigkeit'), {'barm'});
  });
}
