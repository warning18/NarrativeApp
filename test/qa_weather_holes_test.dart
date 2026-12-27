// QA guard (the user's rule of December 2026, #1842 b: "words and buttons
// above the weather"): the full-screen weather layers are cut round every
// piece with its own ground (NoWeather, lib/widgets/weather_holes.dart).
//
// The cut is read as it is painted (the clip each layer pushes), whatever way
// it is made, and judged both ways:
// 1. no weather on a piece: no point of a piece that is seen lies in the part
//    the layer paints, also where two pieces overlap or one lies on another;
// 2. no hole in the art: a point the layer leaves out lies on a piece that is
//    seen (not one scrolled out of its list, nor one faded away).
// Past [weatherHolesMax] pieces the smallest may stay under the weather.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart'
    show towerSkyOverride;
import 'package:narrative_data_app/widgets/weather_holes.dart';

import 'support/fonts.dart';
import 'support/tower_guard_runs.dart';
import 'support/tower_screens_152.dart';
import 'support/weather_layers.dart' show PaintWalk;

/// Pixels let off along a piece's rim (rounding, a slanted edge).
const double _rim = 2;

/// What [box] shows on the screen: its rect within every clip above it; null
/// when it is not painted, faded away or clipped out.
Rect? _seen(RenderBox box, PaintWalk walk) {
  if (!walk.painted(box) || !box.hasSize || box.size.isEmpty) return null;
  var rect = MatrixUtils.transformRect(
      box.getTransformTo(null), Offset.zero & box.size);
  RenderObject child = box;
  for (var p = box.parent; p != null; p = p.parent) {
    final c = p.describeApproximatePaintClip(child);
    if (c != null) {
      rect =
          rect.intersect(MatrixUtils.transformRect(p.getTransformTo(null), c));
    }
    child = p;
  }
  return rect.width <= 0 || rect.height <= 0 ? null : rect;
}

/// The faults of every cut layer on the screen now.
List<String> holeFaults(WidgetTester tester) {
  final walk = PaintWalk(tester.binding.renderViews.first);
  final pieces = <Rect>[
    for (final e in find.byType(NoWeather).evaluate())
      if (_seen(e.renderObject! as RenderBox, walk) case final r?) r,
  ];
  // The pieces no other covers whole, the biggest first: past the cap the
  // small ones are let off.
  double area(Rect r) => r.width * r.height;
  final outer = <Rect>[];
  for (final p in [...pieces]..sort((a, b) => area(b).compareTo(area(a)))) {
    if (!outer.any((o) => o.expandToInclude(p) == o)) outer.add(p);
  }
  final must = outer.take(weatherHolesMax).toList();

  final out = <String>[];
  for (final e in find.byType(WeatherBehindPieces).evaluate()) {
    final layer = e.renderObject! as RenderBox;
    if (!walk.painted(layer) || layer.size.isEmpty) continue;
    final at = layer.localToGlobal(Offset.zero);
    final canvas = _Clips();
    layer.paint(TestRecordingPaintingContext(canvas), at);
    // The layer's own cut comes first; the clips after it are its content's.
    bool rains(Offset p) =>
        canvas.paths.isEmpty || canvas.paths.first.contains(p);
    final bounds = at & layer.size;
    void judge(Rect r, String what, bool Function(Offset) wrong) {
      var bad = 0, all = 0;
      Offset? first;
      for (var y = r.top + .5; y < r.bottom; y += 3) {
        for (var x = r.left + .5; x < r.right; x += 3) {
          final p = Offset(x, y);
          if (!bounds.contains(p)) continue;
          all++;
          if (!wrong(p)) continue;
          bad++;
          first ??= p;
        }
      }
      if (bad > 0) out.add('$what: $bad of $all points, first at $first');
    }

    for (final p in must) {
      judge(p.deflate(_rim), 'weather on the piece $p', rains);
    }
    judge(bounds, 'a hole where no piece is seen',
        (o) => !rains(o) && !pieces.any((p) => p.inflate(_rim).contains(o)));
  }
  return out;
}

class _Clips extends TestRecordingCanvas {
  final List<Path> paths = [];

  @override
  void noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #clipPath) {
      paths.add(invocation.positionalArguments.first as Path);
    }
    super.noSuchMethod(invocation);
  }
}

Widget _piece([Widget? child]) =>
    NoWeather(child: ColoredBox(color: const Color(0xFF008000), child: child));

Widget _scene(List<Widget> art) => Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(children: [
        ...art,
        const Positioned.fill(
            child: WeatherBehindPieces(
                child: ColoredBox(color: Color(0xFFFF0000)))),
      ]),
    );

void main() {
  final cases = <String, List<Widget>>{
    'one piece': [
      Positioned(left: 50, top: 50, width: 100, height: 100, child: _piece()),
    ],
    'two pieces that overlap': [
      Positioned(left: 50, top: 50, width: 100, height: 100, child: _piece()),
      Positioned(left: 120, top: 120, width: 100, height: 100, child: _piece()),
    ],
    'a piece the size of the one it lies in': [
      Positioned(
          left: 50, top: 50, width: 100, height: 100, child: _piece(_piece())),
    ],
    'a piece in the corner of another': [
      Positioned(left: 50, top: 50, width: 100, height: 100, child: _piece()),
      Positioned(left: 100, top: 100, width: 50, height: 50, child: _piece()),
    ],
    'a piece half scrolled out of its list': [
      Positioned(
        left: 50,
        top: 200,
        width: 200,
        height: 200,
        child: ListView(
          controller: ScrollController(initialScrollOffset: 60),
          children: [
            SizedBox(height: 100, child: _piece()),
            const SizedBox(height: 600),
          ],
        ),
      ),
    ],
    'a piece faded away': [
      Positioned(
          left: 50,
          top: 50,
          width: 100,
          height: 100,
          child: Opacity(opacity: 0, child: _piece())),
    ],
  };
  for (final MapEntry(key: name, value: art) in cases.entries) {
    testWidgets('the weather and $name', (tester) async {
      await tester.pumpWidget(_scene(art));
      expect(holeFaults(tester), isEmpty);
    });
  }

  testWidgets('a list scrolled: the holes follow its pieces', (tester) async {
    await tester.pumpWidget(_scene([
      Positioned(
        left: 50,
        top: 100,
        width: 200,
        height: 300,
        child: ListView(children: [
          for (var i = 0; i < 12; i++)
            Padding(
                padding: const EdgeInsets.all(8),
                child: SizedBox(height: 60, child: _piece())),
        ]),
      ),
    ]));
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -47));
      await tester.pump();
      expect(holeFaults(tester), isEmpty, reason: 'drag ${i + 1}');
    }
  });

  // The Tower's own pages under a storm and under the snow.
  final pages = <String, (TowerRun Function(), Future<void> Function(Rig152))>{
    'the landing': (guardFogLanding, (r) async {}),
    'the doors': (
      () => guardFork(0, const ['shrine', 'cache', 'parley']),
      (r) async {}
    ),
    'the store': (
      () => guardFork(2, const ['merchant', 'cache', 'shrine'],
          taken: const ['rest', 'parley']),
      (r) async {
        await r.tapKey('tower_door_0', rounds: 4);
        await r.tapKey('tower_door_take', rounds: 12);
      }
    ),
    'a setback': (() => guardTestLanding()!, (r) async {}),
  };
  testWidgets('the Tower\'s pages under rain and snow', (tester) async {
    await tester.runAsync(loadAppFonts);
    towerDoorsOverride = true;
    addTearDown(() {
      towerDoorsOverride = null;
      towerSkyOverride = null;
    });
    final wrong = <String>[];
    var layers = 0;
    for (final MapEntry(key: page, value: (run, go)) in pages.entries) {
      for (final sky in const [
        TowerSky(WeatherKind.rain, storm: true),
        TowerSky(WeatherKind.snow),
        TowerSky(WeatherKind.fog),
      ]) {
        rootBundle.clear();
        InkSprites.reset();
        towerSkyOverride = sky;
        final rig = Rig152(tester, '', AppLanguage.fr);
        await rig.boot(runPrefs152(run()), size: const Size(384, 832));
        await rig.openTower();
        await rig.settle(14);
        await go(rig);
        layers += find.byType(WeatherBehindPieces).evaluate().length;
        for (final f in holeFaults(tester)) {
          wrong.add('$page, ${sky.kind.name}: $f');
        }
        final list = find.byType(Scrollable);
        if (list.evaluate().isNotEmpty) {
          await tester.drag(list.first, const Offset(0, -120),
              warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 100));
          for (final f in holeFaults(tester)) {
            wrong.add('$page scrolled, ${sky.kind.name}: $f');
          }
        }
        await tester.pumpWidget(const SizedBox());
        await rig.settle(2);
      }
    }
    expect(layers, greaterThan(pages.length), reason: 'no layer was cut');
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
