// A whole-screen weather layer (the Tower's fights, v2.10.57): the fog is a
// few soft veils kept to the upper part of the screen, never a hard slab over
// the board, the spell chips or the Roll Dice button; the dust is its motes
// alone, no wash over the screen. The small side-view scenes keep their look.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/side_view/side_view.dart';

Future<ByteData> _draw(SideParticles kind, double intensity, bool soft) async {
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec);
  const size = ui.Size(200, 400);
  paintSideParticles(canvas, size, kind, intensity, 3, 200 / 100, soft: soft);
  final img = await rec.endRecording().toImage(200, 400);
  return (await img.toByteData())!;
}

int _alpha(ByteData d, int x, int y) => d.getUint8((y * 200 + x) * 4 + 3);

void main() {
  test(
    'soft fog: nothing over the bottom third, no hard edge anywhere',
    () async {
      final d = await _draw(SideParticles.fog, 1.0, true);
      var lowest = 0, steepest = 0;
      for (var y = 0; y < 400; y++) {
        final a = _alpha(d, 100, y);
        if (y >= 268 && a > lowest) lowest = a;
        if (y > 0) {
          final step = (a - _alpha(d, 100, y - 1)).abs();
          if (step > steepest) steepest = step;
        }
      }
      expect(lowest, 0, reason: 'the controls stay clear');
      expect(steepest, lessThan(8), reason: 'a soft edge, not a slab');
    },
  );

  test('soft dust: no wash over the screen', () async {
    final d = await _draw(SideParticles.dust, 1.0, true);
    var covered = 0;
    for (var y = 0; y < 400; y += 4) {
      for (var x = 0; x < 200; x += 4) {
        if (_alpha(d, x, y) > 0) covered++;
      }
    }
    expect(covered, lessThan(50 * 100 ~/ 4), reason: 'motes, not a tint');
  });

  test('the side view keeps its fog slabs and its dust wash', () async {
    final fog = await _draw(SideParticles.fog, 0.6, false);
    var a = 0;
    for (var y = 0; y < 400; y++) {
      a = a < _alpha(fog, 100, y) ? _alpha(fog, 100, y) : a;
    }
    expect(a, greaterThan(20));
    final dust = await _draw(SideParticles.dust, 0.6, false);
    expect(_alpha(dust, 2, 2), greaterThan(20));
  });
}
