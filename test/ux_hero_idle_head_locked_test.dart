// The hero's idle strips keep one face (v2.10.176, tool/lock_hero_heads.py):
// PixelLab drew each frame's head again (an eye that came and went, hair and
// skin that changed colour). The head of every idle strip is now the same
// picture in all four frames, set at each frame's own vertical bob.
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/hero_anim.dart';

const _cell = 48;

/// The rows of the head every strip holds the same in all its frames (the
/// shortest head is 15 rows).
const _headRows = 12;

void main() {
  testWidgets('every idle strip has the same head in all four frames',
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
          return (bytes, image.width);
        });
        final (bytes, width) = rgba!;
        int alpha(int f, int x, int y) =>
            bytes[(y * width + f * _cell + x) * 4 + 3];
        int top(int f) {
          for (var y = 0; y < _cell; y++) {
            for (var x = 0; x < _cell; x++) {
              if (alpha(f, x, y) != 0) return y;
            }
          }
          return 0;
        }

        int px(int f, int x, int y) {
          final o = (y * width + f * _cell + x) * 4;
          return bytes[o] << 24 |
              bytes[o + 1] << 16 |
              bytes[o + 2] << 8 |
              bytes[o + 3];
        }

        // No empty row inside the figure: the head sits on the body, with no
        // gap (a floating head) in any frame.
        for (var f = 0; f < 4; f++) {
          var bottom = 0;
          for (var y = 0; y < _cell; y++) {
            for (var x = 0; x < _cell; x++) {
              if (alpha(f, x, y) != 0) bottom = y;
            }
          }
          for (var y = top(f); y <= bottom; y++) {
            var any = false;
            for (var x = 0; x < _cell; x++) {
              if (alpha(f, x, y) != 0) any = true;
            }
            expect(any, isTrue,
                reason: '$people $call frame $f has an empty row $y');
          }
        }

        // A piece of the head of frame 0, 12 rows tall with a good many
        // pixels in it (the face, not an empty corner), is found again whole
        // in every other frame: at some shift of a few rows (each frame's own
        // bob). Frames drawn one by one by PixelLab never hold such a piece.
        final top0 = top(0);
        bool sameAt(int f, int r0, int dy) {
          var opaque = 0;
          for (var y = 0; y < _headRows; y++) {
            final a0 = y + r0, af = y + r0 + dy;
            if (a0 < 0 || a0 >= _cell || af < 0 || af >= _cell) return false;
            for (var x = 0; x < _cell; x++) {
              if (alpha(0, x, a0) != 0) opaque++;
              if (px(f, x, af) != px(0, x, a0)) return false;
            }
          }
          return opaque > 80;
        }

        for (var f = 1; f < 4; f++) {
          var found = false;
          for (var r0 = top0 - 2; r0 <= top0 + 8 && !found; r0++) {
            for (var dy = -4; dy <= 4 && !found; dy++) {
              found = sameAt(f, r0, dy);
            }
          }
          expect(found, isTrue,
              reason: '$people $call frame $f does not hold the head of '
                  'frame 0');
        }
      }
    }
  });
}
