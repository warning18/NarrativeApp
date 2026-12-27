// The pouch backs as a tattoo (v2.10.201, the user: "yes, ship it"): Art's six
// tiles are bundled and decode, the back is drawn from them on the picture
// panel's cream (the band round the edge, the spine, the yantras), without the
// old coloured bar, and the picture on it is smaller so the band shows.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_styled_card.dart';
import 'package:narrative_data_app/screens/tower/tower_tattoo_back.dart';

import 'support/pump.dart';

void main() {
  testWidgets('the tiles decode and the back is a band of ink on cream', (
    tester,
  ) async {
    usePhone(tester, const Size(300, 420));
    expect(towerTattooBack.value, isTrue, reason: 'on by default');
    late TowerTattooTiles tiles;
    await tester.runAsync(() async => tiles = await TowerTattooTiles.load());
    expect([
      for (final i in [tiles.band, tiles.corner, tiles.cap, tiles.spine])
        i.width,
    ], everyElement(16));
    expect(tiles.yantra1.width, 22);
    expect(tiles.yantra2.width, 28);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF05060A),
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: const TowerCardBack(
                height: 262,
                band: Color(0xFFC9A24B),
                halo: false,
                emblem: SizedBox(width: 98, height: 50),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    late ui.Image image;
    late List<int> px;
    await tester.runAsync(() async {
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      image = await box.toImage(pixelRatio: 1);
      px = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!
          .buffer
          .asUint8List();
    });
    int at(int x, int y) {
      final i = (y * image.width + x) * 4;
      return (px[i] << 16) | (px[i + 1] << 8) | px[i + 2];
    }

    // Inside the card (its inner box starts 7 px in): the cream field, the dark
    // ink of the band along the top edge, and no gold bar at the very top.
    final ink = <int>{};
    for (var x = 12; x < image.width - 12; x++) {
      ink.add(at(x, 10));
    }
    expect(ink.length, greaterThan(1), reason: 'the band has ink and cream');
    expect(ink, isNot(contains(0xC9A24B)), reason: 'no coloured bar on top');
    final cream = at(image.width ~/ 2 - 30, 80);
    expect(cream, 0xE7D5B3);
    await tester.pumpWidget(const SizedBox());
  });
}
