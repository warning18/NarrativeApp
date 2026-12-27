// A foe's plate stands over the real top of its sprite (Core-2, 25 Dec 2026:
// the Cultist Acolyte's hood went 4 px under its own plate). The plates were
// laid out for foes 54 image px tall; the taller ones are listed in
// foeTallPx (fight_simple.dart) with their real height.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_boss_scene.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/fight_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

/// The asset the page draws [id] with (fight_simple.dart's choice).
String? _assetOf(String id) {
  final front = 'assets/visuals/foes_front/${id}_south.png';
  return bossSouthAsset(id) ??
      (File(front).existsSync() ? front : null) ??
      enemyFightSprite(id)?.idleAsset;
}

void main() {
  testWidgets('every foe is no taller than the plates were laid out for', (
    tester,
  ) async {
    final ids = (jsonDecode(
      File('assets/gamedata/enemies.json').readAsStringSync(),
    ) as Map)
        .keys
        .cast<String>();
    final tall = <String>[];
    await tester.runAsync(() async {
      for (final id in ids) {
        final asset = _assetOf(id);
        if (asset == null) {
          continue;
        }
        final h = (await bossFrameOf(asset)).box.height.round();
        if (h > foeTopPxOf(id)) {
          tall.add('$id is $h px, listed ${foeTopPxOf(id)}');
        }
      }
    });
    expect(
      tall,
      isEmpty,
      reason: 'add the foe to foeTallPx (fight_simple.dart)',
    );
  });

  for (final id in foeTallPx.keys) {
    testWidgets('$id: its plate clears its head', (tester) async {
      await tester.runAsync(loadAppFonts);
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = was);
      await openStill(
        tester,
        Still(
          'tops',
          (_) async {},
          floor: 3,
          faces: [attack()],
          foes: [
            (id, foe(id, health: 90)),
            ('inquisition_auxiliary', foe('inquisition_auxiliary', health: 90)),
          ],
        ),
        AppLanguage.fr,
        '',
        size: const Size(360, 640),
        bars: (24.0, 48.0),
      );
      rectOf(String k) => tester.getRect(keyed((x) => x == k).first);
      final plate = rectOf('enemy_slot_enemy_0');
      final figure = rectOf('simple_foe_enemy_0');
      expect(
        plate.bottom,
        lessThanOrEqualTo(figure.top + 0.5),
        reason: '$id: the plate $plate lies over its figure $figure',
      );
    });
  }

  // Three foes on a short screen: the middle one stands further back, and the
  // row's lowering never puts its plate over its horns.
  testWidgets('three foes, 360x640: every plate clears its own foe', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    const ids = ['street_bandit', 'demon_imp', 'white_soldier'];
    await openStill(
      tester,
      Still(
        'tops3',
        (_) async {},
        floor: 23,
        faces: [attack()],
        foes: [for (final id in ids) (id, foe(id, health: 90))],
      ),
      AppLanguage.en,
      '',
      size: const Size(360, 640),
      bars: (41.0, 48.0),
    );
    for (var i = 0; i < 3; i++) {
      final plate = tester.getRect(
        keyed((x) => x == 'enemy_slot_enemy_$i').first,
      );
      final figure = tester.getRect(
        keyed((x) => x == 'simple_foe_enemy_$i').first,
      );
      // The figure's box starts 12 dp over the horns (the picture shows the
      // plate's edge on them before the fix, 8 dp lower: 183).
      expect(
        plate.bottom,
        lessThanOrEqualTo(figure.top + 12.5),
        reason: '${ids[i]}: the plate $plate lies over its figure $figure',
      );
    }
  });
}
