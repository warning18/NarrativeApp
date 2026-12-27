// Words and buttons above the weather (the user's rule, #1842 b): a layer of
// weather is cut round the pieces that registered (NoWeather), reads them live,
// keeps the clip cheap (16 rects at most) and does nothing without a piece.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/weather_holes.dart';

void main() {
  tearDown(() => weatherHolesOn = true);

  final boundary = GlobalKey();

  Widget scene(List<Rect> pieces) => Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: boundary,
              child: SizedBox(
                width: 400,
                height: 400,
                child: Stack(children: [
                  const Positioned.fill(
                      child: ColoredBox(color: Color(0xFF000080))),
                  for (final r in pieces)
                    Positioned.fromRect(
                        rect: r,
                        child: const NoWeather(
                            child: ColoredBox(color: Color(0xFF008000)))),
                  // The weather: red over the whole screen, cut round the pieces.
                  const Positioned.fill(
                      child: WeatherBehindPieces(
                          child: ColoredBox(color: Color(0xFFFF0000)))),
                ]),
              ),
            )),
      );

  Future<ByteData> pixels(WidgetTester t) async {
    final data = await t.runAsync(() async {
      final o =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await o.toImage();
      return image.toByteData(format: ui.ImageByteFormat.rawRgba);
    });
    return data!;
  }

  int red(ByteData d, int x, int y) => d.getUint8((y * 400 + x) * 4);
  int green(ByteData d, int x, int y) => d.getUint8((y * 400 + x) * 4 + 1);

  testWidgets('the weather stays off a piece and falls elsewhere', (t) async {
    await t.pumpWidget(scene([const Rect.fromLTWH(50, 50, 100, 100)]));
    final d = await pixels(t);
    expect(green(d, 100, 100), 0x80,
        reason: 'inside the piece: its own ground');
    expect(red(d, 100, 100), 0);
    expect(red(d, 300, 300), 255, reason: 'outside: the weather');
  });

  testWidgets('no piece, or the switch off: the weather is whole', (t) async {
    await t.pumpWidget(scene(const []));
    expect(red(await pixels(t), 100, 100), 255);
    weatherHolesOn = false;
    await t.pumpWidget(scene([const Rect.fromLTWH(50, 50, 100, 100)]));
    await t.pump();
    expect(red(await pixels(t), 100, 100), 255);
  });

  testWidgets('at most 16 pieces are cut, the biggest ones', (t) async {
    final pieces = <Rect>[
      for (var i = 0; i < 20; i++)
        // Twenty pieces in two rows; the first sixteen are bigger.
        Rect.fromLTWH(10.0 + (i % 10) * 38, i < 10 ? 20 : 200, i < 16 ? 30 : 12,
            i < 16 ? 30 : 12),
    ];
    await t.pumpWidget(scene(pieces));
    final d = await pixels(t);
    var cut = 0;
    for (var i = 0; i < 20; i++) {
      final c = pieces[i].center;
      if (red(d, c.dx.round(), c.dy.round()) == 0) cut++;
    }
    expect(cut, 16);
    expect(
        red(d, pieces[19].center.dx.round(), pieces[19].center.dy.round()), 255,
        reason: 'a small one past the cap stays under the weather');
  });
}
