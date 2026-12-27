// The hero in a fight is the one the player chose (the review of 26
// December): every people with every calling has a back view, the file exists,
// and a hero without one keeps the old stand-in.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight/fight_boss_scene.dart';

void main() {
  test('all 25 chosen heroes have a back view', () {
    for (final people in ['human', 'elf', 'dwarf', 'orc', 'voidkin']) {
      for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
        final asset = heroDollNorthAsset(people, calling);
        expect(
          asset,
          'assets/visuals/heroes/doll/${people}_${calling}_north.png',
        );
        expect(File(asset!).existsSync(), isTrue, reason: asset);
      }
    }
  });

  test('no figure before the character is made, or for an unknown calling', () {
    expect(heroDollNorthAsset('', ''), isNull);
    expect(heroDollNorthAsset('human', 'bard'), isNull);
    expect(heroDollNorthAsset('goblin', 'warrior'), isNull);
  });

  test(
    'the hero plate starts after the widest figure of each people',
    () async {
      for (final people in ['human', 'elf', 'dwarf', 'orc', 'voidkin']) {
        for (final calling in [
          'warrior',
          'mage',
          'rogue',
          'cleric',
          'ranger',
        ]) {
          final asset = heroDollNorthAsset(people, calling)!;
          final codec = await ui.instantiateImageCodec(
            File(asset).readAsBytesSync(),
          );
          final image = (await codec.getNextFrame()).image;
          final bytes = (await image.toByteData())!.buffer.asUint8List();
          var minX = image.width, maxX = -1;
          for (var y = 0; y < image.height; y++) {
            for (var x = 0; x < image.width; x++) {
              if (bytes[(y * image.width + x) * 4 + 3] > 8) {
                if (x < minX) minX = x;
                if (x > maxX) maxX = x;
              }
            }
          }
          // The figure is centred on its box: its half width, one pixel of rim.
          final half = (maxX + 1 - minX) / 2 + 1;
          expect(
            heroHalfWidthPx(people, calling),
            greaterThanOrEqualTo(half),
            reason: asset,
          );
        }
      }
    },
  );
}
