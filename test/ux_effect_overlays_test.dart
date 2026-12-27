// Art's element overlays behind the fight's element words (v2.10.338): fire
// behind Burning!, bolts round Shocked!, an ice ring round Frozen!; eight
// frames of 128 x 64 looped while the word lives, the first frame still under
// Reduce Motion; the other words have none.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/effect_word.dart';
import 'package:narrative_data_app/widgets/effect_word_overlays.dart';

void main() {
  test('only the three element words have a strip', () {
    expect(effectOverlayStrip(EffectWordKind.burn), 'fx_element_fire');
    expect(effectOverlayStrip(EffectWordKind.shocked), 'fx_element_shock');
    expect(effectOverlayStrip(EffectWordKind.frozen), 'fx_element_frost');
    for (final k in EffectWordKind.values) {
      if ({
        EffectWordKind.burn,
        EffectWordKind.shocked,
        EffectWordKind.frozen,
      }.contains(k)) {
        continue;
      }
      expect(effectOverlayStrip(k), isNull, reason: k.name);
    }
  });

  test('the strips loop through eight frames, still on the first', () {
    expect(effectOverlayFrameAt(0, still: false), 0);
    expect(effectOverlayFrameAt(effectOverlayFrameMs * 3.5, still: false), 3);
    expect(effectOverlayFrameAt(effectOverlayFrameMs * 8.2, still: false), 0);
    expect(effectOverlayFrameAt(400, still: true), 0);
  });

  testWidgets('each strip is eight frames of 128 x 64', (tester) async {
    for (final name in ['fire', 'shock', 'frost']) {
      final bytes = File('assets/visuals/pixel_fx/fx_element_$name.png')
          .readAsBytesSync();
      final image = await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(bytes);
        return (await codec.getNextFrame()).image;
      });
      expect(
        image!.width,
        effectOverlayFrames * effectOverlayFrameW,
        reason: name,
      );
      expect(image.height, effectOverlayFrameH, reason: name);
    }
  });
}
