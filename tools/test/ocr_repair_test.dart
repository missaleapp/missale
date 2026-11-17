import 'package:missale_tools/ocr_repair.dart';
import 'package:test/test.dart';

/// Word counts as trusted texts would give them.
const _counts = {
  'to': 900,
  'me': 400,
  'thy': 800,
  'friends': 30,
  'o': 900,
  'god': 900,
  'are': 500,
  'made': 200,
  'exceedingly': 60,
  'honorable': 25,
  'grant': 300,
  'us': 700,
  'thou': 600,
  'christ': 400,
  'going': 80,
  'will': 500,
  'was': 600,
  'a': 900,
  'i': 800,
  'love': 200,
  'the': 2000,
  'have': 400,
  'hast': 300,
  'last': 120,
  'taste': 20,
  'fast': 40,
  'lord': 900,
  'filled': 60,
  'with': 900,
  'lii': 3,
  'our': 800,
  'prayer': 90,
  'one': 900,
  'thee': 600,
  // Real words near "lone", as a real vocabulary has them.
  'line': 150,
  'lose': 60,
  'gone': 80,
  'is': 900,
  'and': 2000,
  'end': 90,
  'any': 150,
};

String? fix(String text) => repairOcr(
  text,
  (w) => _counts.containsKey(w),
  (w) => _counts[w] ?? 0,
)?.text;

void main() {
  initialTests();
  accentTests();
  shortWordTests();
  digitTests();
  test('debris, lost initials, misread letters', () {
    expect(
      fix('To me Thy friends, O God, are made exceedingly o norable'),
      'To me Thy friends, O God, are made exceedingly honorable',
    );
    expect(fix('O God, & Thy friends'), 'O God, Thy friends');
    expect(fix('O God, RANT us'), 'O God, Grant us');
    expect(fix('for HOU art'), null); // "art" is not known here
    expect(fix('O Cbrist, golng'), 'O Christ, going');
    expect(fix('Thy friends II are made'), 'Thy friends are made'); // not "Lii"
  });

  test('words run together', () {
    expect(fix('O God, Ilove Thee'), 'O God, I love Thee');
    expect(fix('Ihe Lord'), 'The Lord'); // T read as I, not "I he"
    expect(fix('it wasa love'), null); // "it" is not known here
    expect(fix('To me wasa friends'), 'To me was a friends');
    expect(fix('a high throne'), null); // a lost first word
  });

  test('doubtful repairs are not made', () {
    // Several words fit "tast"; deleting a letter from a short word ("lone");
    // the first word of a text, whose initial may have lost two letters.
    expect(fix('O God, tast Thy'), null);
    expect(fix('O God, lone Thy'), null);
    expect(fix('Lled with Thy'), null);
  });
}

void initialTests() {
  test('a lost large initial is restored when one word is clear', () {
    expect(fix('ost merciful Thee'), null); // "merciful" is not known here
    expect(fix('ord God'), 'Lord God');
    expect(fix('ast the'), null); // last, hast, fast...
  });
}

void accentTests() {
  test('an accent English does not have is taken off', () {
    expect(fix('O God, à love'), 'O God, a love');
  });
}

void shortWordTests() {
  test(
    'short words: one letter, and in two-letter words only a missing one',
    () {
      expect(fix('O God, anc Thee'), 'O God, and Thee');
      expect(fix('O God, nd Thee'), 'O God, and Thee');
    },
  );
}

void digitTests() {
  test('digits read for letters', () {
    expect(fix('O God, Thee 1s love'), 'O God, Thee is love');
  });
}
