// The hero's idle strips keep one face (v2.10.176, tool/lock_hero_heads.py):
// PixelLab drew each frame's head again (an eye that came and went, hair and
// skin that changed colour). The head of every idle strip is now the same
// picture in all four frames, set at each frame's own vertical bob.
import 'dart:typed_data';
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

        final top0 = top(0);
        for (var f = 1; f < 4; f++) {
          final dy = top(f) - top0;
          for (var y = 0; y < _headRows; y++) {
            for (var x = 0; x < _cell; x++) {
              expect(px(f, x, y + top0 + dy), px(0, x, y + top0),
                  reason: '$people $call frame $f differs from frame 0 at '
                      '($x, $y)');
            }
          }
        }
        expect(Uint8List.view(bytes.buffer).isNotEmpty, isTrue);
      }
    }
  });
}
