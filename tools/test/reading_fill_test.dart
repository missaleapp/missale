import 'package:missale_tools/bible.dart';
import 'package:missale_tools/model.dart';
import 'package:missale_tools/propers_import.dart';
import 'package:missale_tools/reading_fill.dart';
import 'package:test/test.dart';

Block _block(List<Line> lines) => Block(null)..lines.addAll(lines);

void main() {
  _withLatin();

  final bible = Bible('Test Bible', {
    'LUK': {
      1: {26: 'And in the sixth month, the angel Gabriel was sent.'},
      2: {1: 'And it came to pass.'},
    },
  });

  ProperFile file(String id, Map<String, Block> sections) =>
      ProperFile(id)..sections.addAll(sections);

  Block gospel(String title, String cite, String text) => _block([
    Line(Kind.text, title),
    Line(Kind.rubric, cite),
    Line(Kind.text, text),
  ]);

  test('a missing Gospel is filled: title, reference, formula, verses', () {
    final latin = {
      // A Gospel the translation has: teaches it the title.
      'Sancti/12-25m1': file('Sancti/12-25m1', {
        'Evangelium': gospel(
          'Sequéntia ✠ sancti Evangélii secúndum Lucam',
          'Luc 2:1',
          'In illo témpore: Exiit edíctum.',
        ),
      }),
      'Sancti/03-25': file('Sancti/03-25', {
        'Evangelium': gospel(
          'Sequéntia ✠ sancti Evangélii secúndum Lucam',
          'Luc 1:26',
          'In illo témpore: Missus est Angelus Gábriel.',
        ),
      }),
    };
    final translated = {
      'Sancti/12-25m1': file('Sancti/12-25m1', {
        'Evangelium': gospel(
          'Continuation ✠ of the Holy Gospel according to Luke',
          'Luke 2:1',
          'At that time: There went out a decree.',
        ),
      }),
    };
    final r = fillReadings('en', bible, latin, translated);
    expect(r.filled, ['Sancti/03-25 [Evangelium]']);
    final b = translated['Sancti/03-25']!.sections['Evangelium']!;
    expect(b.source, 'Test Bible');
    expect(b.lines.map((l) => l.text), [
      'Continuation ✠ of the Holy Gospel according to Luke',
      'Luc 1:26',
      'At that time: In the sixth month, the angel Gabriel was sent.',
    ]);
  });

  test('readings that cannot be filled are reported, not guessed', () {
    final latin = {
      'Tempora/X': file('Tempora/X', {
        'Lectio': gospel(
          'Léctio Isaíæ Prophétæ',
          'Is 7:10-15',
          'In diébus illis: ...',
        ),
      }),
    };
    final r = fillReadings('en', bible, latin, {});
    expect(r.filled, isEmpty);
    expect(r.skipped.single, contains('not in Test Bible'));
  });
}

void _withLatin() {
  Block block(List<Line> lines) => Block(null)..lines.addAll(lines);
  final bible = Bible(
    'Allioli',
    {
      'JOL': {
        2: {
          30: 'Und ich will Wunderzeichen geben.',
          31: 'Die Sonne wird sich in Finsternis verwandeln.',
          32: 'Und es wird geschehen: Jeder, der anruft, wird gerettet; denn auf dem Berge Sion und zu Jerusalem wird Rettung sein, wie der Herr gesprochen hat.',
        },
      },
      'JHN': {
        19: {
          35: 'Und der es gesehen, hat es bezeugt.',
          36: 'Denn dieses ist geschehen, damit die Schrift erfüllt würde.',
        },
      },
    },
    latin: Bible('Allioli (Latin)', {
      'JOL': {
        2: {
          30: 'Et dabo prodigia in cœlo, et in terra, sanguinem, et ignem, et vaporem fumi.',
          31: 'Sol convertetur in tenebras, et luna in sanguinem: antequam veniat dies Domini magnus.',
          32: 'Et erit: omnis qui invocaverit nomen Domini, salvus erit: quia in monte Sion, et in Jerusalem erit salvatio, sicut dixit Dominus, et in residuis.',
        },
      },
      'JHN': {
        19: {
          35: 'Et qui vidit, testimonium perhibuit: et verum est testimonium ejus.',
          36: 'Facta sunt enim hæc ut Scriptura impleretur: Os non comminuetis ex eo.',
        },
      },
    }),
  );
  ProperFile file(String id, Block b) => ProperFile(id)..sections['Lectio'] = b;

  test('with the Bible\'s Latin: a verse the Missal leaves out is dropped, '
      'one read in part kept, the response after the lesson kept', () {
    final latin = {
      'Tempora/A': file(
        'Tempora/A',
        block([
          Line(Kind.text, 'Léctio Joélis Prophétæ'),
          Line(Kind.rubric, 'Joel 2:30-32'),
          Line(
            Kind.text,
            'Hæc dicit Dóminus: Dabo prodígia in cœlo et in terra, sánguinem et ignem et vapórem fumi. Sol convertétur in ténebras et luna in sánguinem, ántequam véniat dies Dómini magnus. Et erit: omnis, qui invocáverit nomen Dómini, salvus erit.',
          ),
          Line(Kind.response, 'Deo grátias.'),
        ]),
      ),
      'Tempora/B': file(
        'Tempora/B',
        block([
          Line(Kind.text, 'Léctio Joélis Prophétæ'),
          Line(Kind.rubric, 'Joannes 19:35-36'),
          Line(
            Kind.text,
            'In illo témpore: Et qui vidit, testimónium perhíbuit: et verum est testimónium ejus.',
          ),
        ]),
      ),
    };
    final translated = <String, ProperFile>{};
    final r = fillReadings('de', bible, latin, translated);
    expect(r.filled, hasLength(2));
    expect(translated['Tempora/A']!.sections['Lectio']!.lines.map((l) => l.text), [
      'Lesung aus dem Propheten Joel.',
      'Joel 2:30-32',
      'So spricht der Herr: Ich will Wunderzeichen geben. Die Sonne wird sich '
          'in Finsternis verwandeln. Und es wird geschehen: Jeder, der anruft, '
          'wird gerettet.',
      'Dank sei Gott.',
    ]);
    expect(
      translated['Tempora/B']!.sections['Lectio']!.lines[2].text,
      'In jener Zeit: Der es gesehen, hat es bezeugt.',
    );
    expect(r.chosen.single, contains('without 19:36'));
  });

  test('a lesson that is not the Bible\'s verses is left for a translation', () {
    final latin = {
      'Commune/C4': file(
        'Commune/C4',
        block([
          Line(Kind.text, 'Léctio Joélis Prophétæ'),
          Line(Kind.rubric, 'Joel 2:30-32'),
          Line(
            Kind.text,
            'Ecce sacérdos magnus, qui in diébus suis plácuit Deo, et invéntus est justus.',
          ),
        ]),
      ),
    };
    final r = fillReadings('de', bible, latin, {});
    expect(r.filled, isEmpty);
    expect(r.skipped.single, contains('not the verses'));
  });
}
