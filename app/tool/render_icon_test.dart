// Renders the app icon sources (run: flutter test tool/render_icon_test.dart),
// then: dart run flutter_launcher_icons
//
// assets/icon/icon.png             full icon (iOS, legacy Android)
// assets/icon/icon_foreground.png  Android adaptive icon foreground
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const parchment = Color(0xFFF8F3E8);
const rubric = Color(0xFFA3201C);
const gold = Color(0xFF9A7B3A);

/// [inset] keeps the cross inside Android's adaptive-icon safe zone.
Widget icon({required bool background, double inset = 0}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Container(
    width: 1024,
    height: 1024,
    color: background ? parchment : null,
    padding: EdgeInsets.all(inset),
    child: Stack(
      alignment: Alignment.center,
      children: [
        // The adaptive-icon safe zone is the central 66%: keep the ring in it.
        Container(
          width: background ? 820 : 600,
          height: background ? 820 : 600,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: gold, width: background ? 14 : 11),
          ),
        ),
        Transform.translate(
          // The glyph sits slightly above center in the font.
          offset: Offset(0, background ? 92 : 68),
          child: Text(
            '✠',
            style: TextStyle(
              fontFamily: 'Junicode',
              fontSize: background ? 620 : 450,
              color: rubric,
              height: 1,
            ),
          ),
        ),
      ],
    ),
  ),
);

Future<void> render(WidgetTester tester, Widget w, String path) async {
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(key: key, child: w));
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('render icon', (tester) async {
    await tester.runAsync(() async {
      final loader = FontLoader('Junicode')
        ..addFont(
          Future.value(
            ByteData.sublistView(
              File('assets/fonts/Junicode-Regular.ttf').readAsBytesSync(),
            ),
          ),
        );
      await loader.load();
    });
    tester.view.physicalSize = const Size(1024, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await render(tester, icon(background: true), 'assets/icon/icon.png');
    await render(
      tester,
      icon(background: false, inset: 0),
      'assets/icon/icon_foreground.png',
    );
  });
}
