import 'package:flutter_test/flutter_test.dart';
import 'package:missale/core/display.dart';
import 'package:missale/core/guide.dart';
import 'package:missale/core/mass.dart';
import 'package:missale/core/ordo.dart';
import 'package:missale/core/rows.dart';

import '../helpers.dart';

void main() {
  test('hidden silent prayers never leave two markers in a row', () {
    final la = readOrdo('la'), pt = readOrdo('pt'), guide = readGuide();
    for (final form in MassForm.values) {
      final options = ReadingOptions(
        form: form,
        guideLang: 'pt',
        hideSilent: true,
      );
      // The whole Mass as read: headings and rows, in order.
      final sequence = <String>[];
      final displays = sectionDisplay(la, pt, options, guide);
      for (var i = 0; i < la.sections.length; i++) {
        if (sectionHasHeading(la.sections[i], form)) sequence.add('heading');
        for (final DisplayRow d in displays[i]) {
          sequence.add(d.row == null ? 'silent' : 'row');
        }
      }
      for (var i = 1; i < sequence.length; i++) {
        expect(
          sequence[i] == 'silent' && sequence[i - 1] == 'silent',
          isFalse,
          reason: '${form.name}: two silent markers at $i',
        );
      }
    }
  });

  group('compact text', () {
    List<PairRow> rowsOf(
      String lang,
      String section,
      String phrase, {
      MassForm form = MassForm.low,
    }) {
      final la = readOrdo('la');
      final i = la.sections.indexWhere((s) => s.title == section);
      return [
        for (final d in sectionDisplay(
          la,
          lang == 'la' ? null : readOrdo(lang),
          ReadingOptions(form: form, guideLang: 'en', compact: true),
          readGuide(),
        )[i])
          if (d.row case final PairRow r
              when r.latin.first.text.contains(phrase))
            r,
      ];
    }

    for (final lang in ['la', ...translationLangs]) {
      test('$lang: repeats are shown once, with their count', () {
        final kyrie = rowsOf(lang, 'Kyrie', 'eléison');
        expect(kyrie.map((r) => r.times), [3, 3, 3]);
        expect(kyrie.map((r) => r.latin.single.kind), [
          LineKind.priest,
          LineKind.server,
          LineKind.priest,
        ]);
        expect(kyrie.map((r) => r.alternate), [
          LineKind.server,
          LineKind.priest,
          LineKind.server,
        ]);
        // The third Agnus Dei has its own ending.
        final agnus = rowsOf(
          lang,
          'Preparatio Communionis',
          'Agnus Dei, qui tollis',
        );
        expect(agnus.map((r) => r.times), [2, 1]);
        expect(agnus.last.latin.single.text, contains('dona nobis pacem'));
        expect(
          rowsOf(
            lang,
            'Preparatio Communionis',
            'non sum dignus',
          ).map((r) => r.times),
          [3, 3],
        );
      });
    }

    test('the cues on a repeated prayer are kept', () {
      final la = readOrdo('la'), guide = readGuide();
      int cues(bool compact) => sectionDisplay(
        la,
        null,
        ReadingOptions(form: MassForm.low, guideLang: 'en', compact: compact),
        guide,
      ).expand((s) => s).fold(0, (n, d) => n + d.cues.length);
      expect(cues(true), cues(false));
    });
  });

  group('only the day\'s own texts', () {
    final la = readOrdo('la'), guide = readGuide();
    final latinPropers = readPropers('la');

    List<List<DisplayRow>> shown(DateTime date, MassForm form) {
      final day = readCalendar().day(date);
      return sectionDisplay(
        la,
        null,
        ReadingOptions(
          form: form,
          guideLang: 'en',
          propersOnly: true,
          day: day,
        ),
        guide,
        mass: MassPropers(day: day, latin: latinPropers),
      );
    }

    int at(String title) => la.sections.indexWhere((s) => s.title == title);
    Iterable<String> texts(List<DisplayRow> rows) => rows
        .map((d) => d.row)
        .whereType<PairRow>()
        .expand((r) => r.latin)
        .map((l) => l.text);
    ReadingOptions options(MassForm form) =>
        ReadingOptions(form: form, guideLang: 'en', propersOnly: true);

    test('the Ordinary is left out, the Propers stay', () {
      final s = shown(DateTime(2024, 12, 4), MassForm.low);
      expect(s[at('Incipit')], isEmpty);
      expect(s[at('Kyrie')], isEmpty);
      expect(s[at('Credo')], isEmpty);
      expect(s[at('Conclusio')], isEmpty);
      expect(
        sectionShowsTitle(
          la.sections[at('Kyrie')],
          options(MassForm.low),
          s[at('Kyrie')],
        ),
        isFalse,
      );
      expect(s[at('Introitus')], isNotEmpty);
      expect(s[at('Oratio')], isNotEmpty);
      expect(s[at('Lectio')], isNotEmpty);
      expect(texts(s[at('Lectio')]), isNot(contains('Deo grátias.')));
      expect(s[at('Præfatio')], isNotEmpty);
      expect(texts(s[at('Præfatio')]), isNot(contains('Sursum corda.')));
    });

    test('the Gospel keeps its announcement', () {
      final s = shown(DateTime(2024, 12, 4), MassForm.low);
      final gospel = [
        for (final (i, sec) in la.sections.indexed)
          if (sec.title == 'Evangelium') s[i],
      ].expand((r) => r);
      expect(texts(gospel.toList()).first, startsWith('Sequéntia'));
    });

    test('the Secret keeps its heading, under no other section\'s title', () {
      for (final form in [MassForm.low, MassForm.solemn]) {
        final s = shown(DateTime(2024, 12, 4), form);
        final i = la.sections.lastIndexWhere((x) => x.title == 'Incensatio');
        final first = s[i].first.row! as SingleRow;
        expect(first.line.text, 'Secreta');
        expect(sectionShowsTitle(la.sections[i], options(form), s[i]), isFalse);
      }
    });

    test('the Communicantes only when the day has its own', () {
      final canon = at('Canon');
      expect(shown(DateTime(2024, 12, 4), MassForm.low)[canon], isEmpty);
      final christmas = shown(DateTime(2024, 12, 25), MassForm.low)[canon];
      expect(texts(christmas).first, startsWith('Communicántes'));
    });
  });

  test('a Requiem says why there is no Gloria and no Credo', () {
    final la = readOrdo('la'), pt = readOrdo('pt'), guide = readGuide();
    List<String> notes(MassForm form) => [
      for (final section in sectionDisplay(
        la,
        pt,
        ReadingOptions(form: form, guideLang: 'pt'),
        guide,
      ))
        for (final d in section)
          if (d.row case final SingleRow r
              when r.line.text.startsWith('Nas Missas de defuntos'))
            r.line.text,
    ];
    expect(notes(MassForm.low), isEmpty);
    expect(notes(MassForm.requiem), [
      'Nas Missas de defuntos não se diz o Glória.',
      'Nas Missas de defuntos não se diz o Credo.',
    ]);
  });

  test('with rubrics only, the translation gives rubrics and headings, not the prayers', () {
    final la = readOrdo('la'), pt = readOrdo('pt'), guide = readGuide();
    final rows = sectionDisplay(
      la,
      pt,
      const ReadingOptions(
        form: MassForm.low,
        guideLang: 'pt',
        translateSpoken: false,
      ),
      guide,
    ).expand((s) => s).map((d) => d.row).nonNulls.toList();
    expect(rows.whereType<PairRow>().every((r) => r.other.isEmpty), isTrue);
    expect(
      rows.whereType<SingleRow>().where(
        (r) => r.line.kind == LineKind.rubric && r.lang == 'pt',
      ),
      isNotEmpty,
    );
  });

  test('the sermon follows the Gospel, with its action', () {
    final la = readOrdo('la'), guide = readGuide();
    for (final form in MassForm.values) {
      final displays = sectionDisplay(
        la,
        null,
        ReadingOptions(form: form, guideLang: 'en'),
        guide,
      );
      final shown = [
        for (var i = 0; i < la.sections.length; i++)
          if (la.sections[i].title == 'Evangelium' && displays[i].isNotEmpty)
            displays[i],
      ];
      expect(shown, hasLength(1), reason: form.name);
      // The readings in the vernacular, then the sermon; the people sit
      // at the first.
      final rows = shown.single.sublist(shown.single.length - 4);
      String text(int i) => (rows[i].row! as SingleRow).line.text;
      expect(text(0), 'The readings in the vernacular');
      expect(text(1), contains('Epistle and Gospel'));
      expect(rows[1].cues.single.actions, ['sit']);
      expect(text(2), 'Sermon');
      expect(text(3), contains('sermon'));
      expect(rows[3].cues, isEmpty);
    }
  });
}
