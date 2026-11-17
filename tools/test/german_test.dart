import 'package:missale_tools/german.dart';
import 'package:test/test.dart';

import '../bin/allioli_to_usfm.dart' show allioliVerse;

void main() {
  test('the readings\' Latin titles in German', () {
    expect(
      germanLine('Sequéntia ✠ sancti Evangélii secúndum Lucam.'),
      '✠ Aus dem heiligen Evangelium nach Lukas.',
    );
    expect(
      germanLine('Inítium ✠ sancti Evangélii secúndum Joánnem'),
      '✠ Anfang des heiligen Evangeliums nach Johannes.',
    );
    expect(
      germanLine('Léctio Epístolæ beáti Pauli Apóstoli ad Romános.'),
      'Lesung aus dem Briefe des heiligen Apostels Paulus an die Römer.',
    );
    expect(
      germanLine('Lectio prima Sancti Pauli apóstoli ad Thessalonicénses.'),
      'Lesung aus dem ersten Briefe des heiligen Apostels Paulus an die '
      'Thessalonicher.',
    );
    expect(
      germanLine('Léctio Isaíæ Prophétæ'),
      'Lesung aus dem Propheten Isaias.',
    );
    expect(
      germanLine('Léctio libri Sapiéntiæ'),
      'Lesung aus dem Buche der Weisheit.',
    );
    expect(
      germanLine('Léctio Actuum Apostolórum'),
      'Lesung aus der Apostelgeschichte.',
    );
    expect(germanLine('Antiphona'), 'Antiphon');
    expect(germanLine('Herr, erbarme dich.'), isNull);
    expect(germanLine('Léctio libri Ignoti'), isNull);
  });

  test('Allioli\'s verses without footnote marks and cross-references', () {
    expect(
      allioliVerse(
        'Im Anfange¹ schuf² Gott³ Himmel und Erde.⁴ [Ps 32,6, Sir 18,1]',
      ),
      'Im Anfange schuf Gott Himmel und Erde.',
    );
    expect(
      allioliVerse('Es war ihm von dem heil. Geiste geoffenbaret worden ,'),
      'Es war ihm von dem heiligen Geiste geoffenbaret worden,',
    );
  });
}
