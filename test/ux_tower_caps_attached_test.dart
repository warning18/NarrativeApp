// A cap rides its piece (user, 2 Dec 2026): snow, ash or dust, a settled leaf
// or petal, frost, none of it may float where its panel, button or element
// is not. The scope draws the snow with one painter over the whole screen, so
// it asks each piece what can be seen of it (SnowPiece.snowSight): hidden,
// faded, or clipped by a scroll view, the snow goes with it. The other caps
// are painted inside their piece and move with it.
//
// Pictures with UX_SHOTS=<folder>: a panel scrolled under a fixed header and
// a hidden and a half-faded panel, after the fix.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_snowfall.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';

import 'support/pump.dart';

const _header = 90.0;

Widget _panel(String label, {double height = 70}) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: InkPaperPanel(
        key: ValueKey(label),
        child: SizedBox(height: height, child: Text(label)),
      ),
    );

/// The pixels of [image] (rawRgba) inside [rect] that are not [bg]-dark.
int _lit(ByteData data, int width, Rect rect) {
  var n = 0;
  for (var y = rect.top.toInt(); y < rect.bottom.toInt(); y++) {
    for (var x = rect.left.toInt(); x < rect.right.toInt(); x++) {
      final i = (y * width + x) * 4;
      final r = data.getUint8(i), g = data.getUint8(i + 1);
      final b = data.getUint8(i + 2);
      if (r + g + b > 150) n++;
    }
  }
  return n;
}

void main() {
  final shots = Platform.environment['UX_SHOTS'];

  testWidgets('a snow cap is seen only where its piece is', (tester) async {
    usePhone(tester, const Size(360, 640));
    final key = GlobalKey();
    final scroll = ScrollController();
    final fade = ValueNotifier<double>(1);
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(
          key: key,
          child: WeatherScope(
            id: 'caps',
            kind: WeatherKind.snow,
            fall: 1,
            child: Material(
              color: inkBlack,
              child: Column(
                children: [
                  // A fixed header the list scrolls under.
                  const SizedBox(height: _header),
                  Expanded(
                    child: ListView(
                      controller: scroll,
                      children: [
                        _panel('a'),
                        _panel('b'),
                        // Hidden two ways, and half faded.
                        Opacity(opacity: 0, child: _panel('faded_out')),
                        Offstage(child: _panel('offstage')),
                        ValueListenableBuilder<double>(
                          valueListenable: fade,
                          builder: (_, o, __) =>
                              Opacity(opacity: o, child: _panel('half')),
                        ),
                        for (var i = 0; i < 6; i++) _panel('p$i'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // The snow's cap grows over a minute or so.
    for (var i = 0; i < 90; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    final field = inkSnowFieldOf(tester.element(find.byType(ListView)))!;
    field.overlayFlakes = false; // the falling flakes are not caps

    SnowPiece pieceOf(String label) {
      final e = find
          .descendant(
            of: find.byKey(ValueKey(label)),
            matching: find.byType(InkWeatherPiece),
          )
          .evaluate()
          .first;
      return (e as StatefulElement).state as SnowPiece;
    }

    // Hidden or faded away: no snow of it is drawn.
    expect(pieceOf('faded_out').snowSight().alpha, 0);
    expect(pieceOf('half').snowSight().alpha, closeTo(1, 0.001));
    fade.value = 0.5;
    await tester.pump();
    expect(pieceOf('half').snowSight().alpha, closeTo(0.5, 0.001));
    expect(pieceOf('a').snowSight().alpha, 1);

    // Scrolled so panel a's top edge goes under the header: the snow on it
    // must not be drawn over the header (a black band, nothing to see).
    if (shots != null) {
      Directory(shots).createSync(recursive: true);
      for (final (name, offset) in [('at-rest', 0.0), ('scrolled', 40.0)]) {
        scroll.jumpTo(offset);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/caps-$name.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    }
    scroll.jumpTo(40);
    await tester.pump(const Duration(milliseconds: 100));
    const header = Rect.fromLTWH(0, 0, 360, _header - 2);
    Future<int> litIn(Rect r) async {
      late int n;
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await b.toImage();
        final data = (await image.toByteData())!;
        n = _lit(data, image.width, r);
      });
      return n;
    }

    expect(await litIn(header), 0, reason: 'snow over the header');
    scroll.jumpTo(0);
    await tester.pump(const Duration(milliseconds: 100));
    // The same list not scrolled holds snow where the panels are.
    const body = Rect.fromLTWH(0, _header, 360, 200);
    expect(await litIn(body), greaterThan(40), reason: 'the panels have snow');
    expect(tester.takeException(), isNull);
  });
}
