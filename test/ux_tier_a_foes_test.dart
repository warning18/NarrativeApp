// The Tower's five tier A foes wear Art's figures (v2.10.340): each foe id has
// its sprite, the file is its frame size, and its feet stand where the frame's
// foot inset says (the same stance as the live figures they were drawn from).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/fight_sprites.dart';

void main() {
  const frames = {
    'catacomb_ghoul': 48,
    'bone_sexton': 48,
    'drowned_pilgrim': 48,
    'hollow_reflection': 48,
    'void_hound': 60,
  };

  for (final MapEntry(key: id, value: size) in frames.entries) {
    testWidgets('$id has its figure, $size px, feet on the inset row', (
      tester,
    ) async {
      final set = enemyFightSprite(id);
      expect(set, isNotNull, reason: '$id has no figure');
      expect(set!.frameWidth, size);
      expect(set.frameHeight, size);
      final bytes = File(set.idleAsset).readAsBytesSync();
      final (w, h, rgba) = (await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(bytes);
        final image = (await codec.getNextFrame()).image;
        final data = (await image.toByteData())!;
        return (image.width, image.height, data.buffer.asUint8List());
      }))!;
      expect((w, h), (size, size), reason: '${set.idleAsset} size');
      // The lowest row with an opaque pixel: the feet.
      var feet = -1;
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          if (rgba[(y * w + x) * 4 + 3] > 0) feet = y;
        }
      }
      expect(feet, size - 1 - set.footInset, reason: '$id feet row');
    });
  }
}
