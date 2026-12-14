import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/features/settings/settings.dart';
import 'package:missale/ui/reader/paged_reader.dart';
import 'package:missale/ui/theme.dart';

void main() {
  testWidgets('page mode reaches and keeps the last page when it starts '
      'inside the last unit', (tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final lines = [for (var i = 1; i <= 120; i++) 'Line $i of the last unit'];
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(AppTheme.eink, 'Roboto'),
        home: Scaffold(
          body: PagedReader(
            pageMode: true,
            maxWidth: 600,
            builder: (unit) => [
              for (var i = 0; i < 60; i++)
                unit(Text('Short unit $i'), anchor: 'u$i'),
              unit(Text(lines.join('\n')), anchor: 'last'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    String label() => tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((s) => RegExp(r'^\d+ / \d+$').hasMatch(s));
    final total = int.parse(label().split(' / ')[1]);
    expect(total, greaterThan(2));
    for (var page = 2; page <= total; page++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      expect(label(), '$page / $total');
    }
  });
}
