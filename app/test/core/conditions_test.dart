import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/ordo.dart';

import '../helpers.dart';

void main() {
  group('conditionHolds', () {
    test('letter codes show only when they apply', () {
      expect(conditionHolds(null, MassForm.low), isTrue);
      expect(conditionHolds('D', MassForm.low), isFalse);
      expect(conditionHolds('D', MassForm.requiem), isTrue);
      expect(conditionHolds('nD', MassForm.requiem), isFalse);
      expect(conditionHolds('S', MassForm.solemn), isTrue);
      expect(conditionHolds('R', MassForm.solemn), isFalse);
      expect(conditionHolds('SnD', MassForm.solemn), isTrue);
      expect(conditionHolds('RnD', MassForm.low), isTrue);
      expect(conditionHolds('RnD', MassForm.requiem), isFalse);
      // A dialogue Mass is read; a Missa cantata is sung, without ministers.
      expect(conditionHolds('R', MassForm.dialogue), isTrue);
      expect(conditionHolds('S', MassForm.sung), isTrue);
      expect(conditionHolds('R', MassForm.sung), isFalse);
      expect(conditionHolds('MnD', MassForm.sung), isFalse);
      expect(conditionHolds('nMnD', MassForm.sung), isTrue);
      expect(conditionHolds('MnD', MassForm.solemn), isTrue);
    });

    test('&functions skip the block when true', () {
      expect(conditionHolds('&Introibo', MassForm.low), isTrue);
      expect(conditionHolds('&Introibo', MassForm.requiem), isFalse);
      expect(conditionHolds('&CheckPax', MassForm.low), isFalse);
      expect(conditionHolds('&CheckPax', MassForm.solemn), isTrue);
      // The kiss of peace is given only with deacon and subdeacon.
      expect(conditionHolds('&CheckPax', MassForm.sung), isFalse);
      expect(conditionHolds('&placeattibi', MassForm.requiem), isTrue);
    });

    test('exactly one Gospel section per form', () {
      final la = readOrdo('la');
      for (final form in MassForm.values) {
        final gospels = la.sections.where(
          (s) => s.title == 'Evangelium' && conditionHolds(s.when, form),
        );
        expect(gospels, hasLength(1), reason: form.name);
      }
      // The priest reads the Gospel himself at a Missa cantata.
      final cantata = la.sections.firstWhere(
        (s) => s.title == 'Evangelium' && conditionHolds(s.when, MassForm.sung),
      );
      expect(cantata.when, 'nMnD');
    });
  });
}
