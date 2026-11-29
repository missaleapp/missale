import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missale/data/missal_repository.dart';
import 'package:missale/main.dart';

import '../helpers.dart';

void main() {
  for (final (name, scale, width) in [
    ('one line', 1.0, 400.0),
    ('wrapped', 2.0, 320.0),
  ]) {
    testWidgets("the ribbon hangs from the day's rules ($name)", (
      tester,
    ) async {
      // The app's font, so that the title wraps where it would.
      await tester.runAsync(() async {
        final font = FontLoader('EB Garamond')
          ..addFont(
            Future.value(
              ByteData.sublistView(
                File('assets/fonts/EBGaramond.ttf').readAsBytesSync(),
              ),
            ),
          );
        await font.load();
      });
      tester.view.physicalSize = Size(width, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = MissalRepository();
      await tester.runAsync(() => repo.loadCalendar());
      final s = await testSettings({'textScale': scale});
      await tester.pumpWidget(MissaleApp(settings: s, repository: repo));
      await tester.runAsync(() async {});
      await tester.pumpAndSettle();

      final title = find.text('Missa hodierna');
      final paragraph = tester.renderObject<RenderParagraph>(title);
      final lines = paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 14),
          )
          .map((b) => b.top.round())
          .toSet()
          .length;
      expect(lines, scale == 1.0 ? 1 : greaterThan(1));
      final ribbon = find.byWidgetPredicate(
        (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Ribbon',
      );
      final rule = find.byType(Divider).first;
      expect(
        tester.getTopLeft(ribbon).dy,
        closeTo(tester.getCenter(rule).dy, 1),
      );
    });
  }
}
