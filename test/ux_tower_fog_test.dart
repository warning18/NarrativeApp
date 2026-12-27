// The Tower's fog never lies over a control (v2.10.197, the user: "remove the
// fog squares over the different buttons, it's too bad"): a button, a tab or a
// panel wears no veil of it, and the fog is a mist drawn behind the content, in
// the backdrop. A button in fog is the same pixels as a button in clear weather.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_mist.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';
import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';

import 'support/pump.dart';

Widget _app(WeatherKind kind, GlobalKey key, {bool backdrop = false}) =>
    MaterialApp(
      home: Scaffold(
        body: WeatherScope(
          id: 'fog_test',
          kind: kind,
          fall: 1,
          child: RepaintBoundary(
            key: key,
            child: backdrop
                ? TowerBackdrop(
                    floor: 3,
                    child: Center(
                      child: InkButton(label: 'Take', onPressed: () {}),
                    ),
                  )
                : ColoredBox(
                    color: const Color(0xFF0B0D14),
                    child: Center(
                      child: InkButton(label: 'Take', onPressed: () {}),
                    ),
                  ),
          ),
        ),
      ),
    );

Future<List<int>> _pixels(WidgetTester tester, GlobalKey key, Finder of) async {
  final rect = tester.getRect(of);
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final origin = box.localToGlobal(Offset.zero);
  late List<int> out;
  await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final bytes = data!.buffer.asUint8List();
    out = [];
    for (var y = rect.top.floor(); y < rect.bottom.ceil(); y++) {
      for (var x = rect.left.floor(); x < rect.right.ceil(); x++) {
        final i =
            (((y - origin.dy.round()) * image.width) +
                (x - origin.dx.round())) *
            4;
        out.addAll(bytes.sublist(i, i + 4));
      }
    }
  });
  return out;
}

void main() {
  testWidgets('a button in fog is the same pixels as in clear weather', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 600));
    final key = GlobalKey();
    await tester.pumpWidget(_app(WeatherKind.clear, key));
    await tester.pump(const Duration(seconds: 3));
    final button = find.byType(FilledButton);
    final clear = await _pixels(tester, key, button);
    await tester.pumpWidget(_app(WeatherKind.fog, key));
    await tester.pump(const Duration(seconds: 3));
    final fog = await _pixels(tester, key, button);
    expect(fog, clear);
    // No veil painter is in the tree.
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is InkSkyPainter,
      ),
      findsNothing,
    );
  });

  testWidgets('the fog is a mist in the backdrop, never over the controls', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 600));
    final key = GlobalKey();
    await tester.pumpWidget(_app(WeatherKind.fog, key, backdrop: true));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(InkMist), findsOneWidget);
    // The mist sits before the content in the backdrop's stack.
    final stack = tester.widget<Stack>(
      find
          .descendant(
            of: find.byType(TowerBackdrop),
            matching: find.byType(Stack),
          )
          .first,
    );
    final mist = stack.children.indexWhere((w) => w is InkMist);
    final content = stack.children.indexWhere((w) => w is Center);
    expect(mist, greaterThanOrEqualTo(0));
    expect(mist, lessThan(content));
    // It takes no tap.
    expect(
      find.descendant(
        of: find.byType(InkMist),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
    // Clear weather has no mist.
    await tester.pumpWidget(_app(WeatherKind.clear, key, backdrop: true));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.descendant(
        of: find.byType(InkMist),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the wisp covers the whole screen and takes no tap', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 600));
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeatherScope(
            id: 'wisp_test',
            kind: WeatherKind.fog,
            fall: 1,
            child: Stack(
              children: [
                Center(
                  child: InkButton(label: 'Take', onPressed: () => taps++),
                ),
                const Positioned.fill(child: InkMist(wisp: true)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    // Edge to edge: the layer is the screen's size.
    expect(tester.getSize(find.byType(InkMist)), const Size(360, 600));
    // A tap goes through it.
    await tester.tap(find.byType(FilledButton));
    expect(taps, 1);
    await tester.pumpWidget(const SizedBox());
  });
}
