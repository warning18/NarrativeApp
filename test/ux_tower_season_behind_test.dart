// The season's leaves and petals fall behind the panels (user note on the
// door step, 2 Dec 2026): a leaf or a petal inside a panel's box is not drawn,
// so none crosses its text. The painter is run on a recording canvas with
// and without a box covering the whole screen.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_seasons.dart';

Future<int> _inked(ui.Picture picture, int w, int h) async {
  final image = await picture.toImage(w, h);
  final data = (await image.toByteData())!;
  var n = 0;
  for (var i = 3; i < data.lengthInBytes; i += 4) {
    if (data.getUint8(i) > 0) n++;
  }
  return n;
}

void main() {
  testWidgets('leaves and petals are not drawn inside a panel\'s box', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final season in [TowerSeason.spring, TowerSeason.autumn]) {
        await InkSeasonLayer.preload(season);
        final names = {
          TowerSeason.spring: [
            'petal',
            'sakura2',
            'sakura3',
            'blossom',
            's_fresh',
            's_pair',
          ],
          TowerSeason.autumn: [
            'leaf1',
            'leaf2',
            'leaf3',
            'a_ginkgo',
            'a_elm',
            'a_aspen',
            'a_curled',
            'a_willow',
          ],
        }[season]!;
        final images = {
          for (final n in names) n: await InkSeasonSprites.load(n),
        };
        const w = 360, h = 640;
        Future<int> drawn(List<Rect> behind, double t) async {
          final rec = ui.PictureRecorder();
          final canvas = Canvas(rec);
          InkSeasonPainter(
            season,
            ValueNotifier(t),
            images,
            behind: () => behind,
          ).paint(canvas, const Size(w * 1.0, h * 1.0));
          return _inked(rec.endRecording(), w, h);
        }

        final free = await drawn(const [], 30);
        expect(free, greaterThan(200), reason: '${season.name}: they fall');
        final covered = await drawn([
          const Rect.fromLTWH(-40, -40, 440, 720),
        ], 30);
        expect(covered, 0, reason: '${season.name}: all behind a full panel');
        // A panel over the middle third hides the leaves there only.
        final band = await drawn([const Rect.fromLTWH(0, 200, 360, 240)], 30);
        expect(band, lessThan(free));
        expect(band, greaterThan(0));
      }
    });
  });
}
