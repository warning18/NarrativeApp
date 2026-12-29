// The hero's idle strips move the head (v2.10.267, Art's head-animated idles;
// they replaced the head-locked four-frame ones, v2.10.176): every strip of
// the 25 heroes is nine 48 px frames, the head differs from one frame to the
// next, and the loop plays 0 to 8 and back to 1 with no jump.
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/hero_anim.dart';

const _cell = 48;

/// The rows of the head.
const _headRows = 14;

void main() {
  test('the idle loop plays 0 to 8 and back to 1', () {
    expect([for (var i = 0; i < 18; i++) heroIdleFrameAt(i)],
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 7, 6, 5, 4, 3, 2, 1, 0, 1]);
    expect(heroIdleFrames, 9);
    // Half the first 130 ms (the user on 2.10.548: too quick).
    expect(heroIdleFrameMs, 260);
  });

  testWidgets('every idle strip is nine frames and the head moves',
      (tester) async {
    for (final people in ['human', 'elf', 'dwarf', 'orc', 'voidkin']) {
      for (final call in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
        final asset = heroAnimAsset(people, call, 'idle');
        final rgba = await tester.runAsync(() async {
          final data = await rootBundle.load(asset);
          final codec =
              await ui.instantiateImageCodec(data.buffer.asUint8List());
          final image = (await codec.getNextFrame()).image;
          final bytes = (await image.toByteData())!.buffer.asUint8List();
          return (bytes, image.width, image.height);
        });
        final (bytes, width, height) = rgba!;
        expect([width, height], [_cell * heroIdleFrames, _cell], reason: asset);
        // The head rows of each frame, from the figure's top.
        int top(int f) {
          for (var y = 0; y < _cell; y++) {
            for (var x = 0; x < _cell; x++) {
              if (bytes[(y * width + f * _cell + x) * 4 + 3] != 0) return y;
            }
          }
          return 0;
        }

        List<int> head(int f) {
          final t = top(0);
          return [
            for (var y = t; y < t + _headRows; y++)
              for (var x = 0; x < _cell; x++)
                ...bytes.sublist((y * width + f * _cell + x) * 4,
                    (y * width + f * _cell + x) * 4 + 4)
          ];
        }

        final first = head(0);
        expect(
            [for (var f = 1; f < heroIdleFrames; f++) head(f)].any((h) {
              for (var i = 0; i < h.length; i++) {
                if (h[i] != first[i]) return true;
              }
              return false;
            }),
            isTrue,
            reason: '$asset: the head moves');
      }
    }
  });
}
