import 'package:missale_tools/day_titles.dart';
import 'package:test/test.dart';

void main() {
  test('ferias, Sundays and Ember days by rule', () {
    expect(
      dayTitle('Feria II infra Hebdomadam I Adventus', 'en'),
      'Monday of the First Week of Advent',
    );
    expect(
      dayTitle(
        'Feria Sexta infra Hebdomadam XIV post Octavam Pentecostes',
        'pt',
      ),
      'Sexta-feira da 14ª Semana depois de Pentecostes',
    );
    expect(
      dayTitle('Dominica XII Post Pentecosten II. Augusti', 'es'),
      'Domingo XII después de Pentecostés',
    );
    expect(
      dayTitle('Dominica IV quæ superfuit Post Epiphaniam', 'fr'),
      '4e dimanche après l’Épiphanie (reporté)',
    );
    expect(
      dayTitle('Sabbato Quattuor Temporum in Adventu', 'de'),
      'Quatembersamstag im Advent',
    );
    expect(dayTitle('Die Octava Januarii', 'pt'), '8 de janeiro');
  });

  test('Saints: their names and the Latin\'s titles', () {
    expect(
      dayTitle('S. Hilarii Episcopi Confessoris Ecclesiæ Doctoris', 'en'),
      'St. Hilary, Bishop, Confessor and Doctor of the Church',
    );
    expect(
      dayTitle('S. Agnetis Virginis et Martyris', 'fr'),
      'Sainte Agnès, vierge et martyre',
    );
    expect(
      dayTitle('S. Thomæ de Aquino Confessoris et Ecclesiæ Doctoris', 'es'),
      'Santo Tomás de Aquino, Confesor y Doctor de la Iglesia',
    );
    expect(
      dayTitle('Ss. Fabiani et Sebastiani Martyrum', 'de'),
      'Hll. Fabian und Sebastian, Märtyrer',
    );
  });

  test('a title no rule knows is left alone', () {
    expect(dayTitle('Festum Ignotum', 'en'), isNull);
  });
}
