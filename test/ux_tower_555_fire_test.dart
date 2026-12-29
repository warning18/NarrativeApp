// 2.10.555, the manager's check of the French picture: by the fire, at 360
// x 1.3 in French, the hero and the fire are drawn (the stage's pictures
// loaded), the hero's seat right of the climb's ladder and inside the
// screen. In a file of its own: the stage's pictures are cached for the
// whole run, and a test that ends while they load leaves them waiting.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show TowerBonfireStage, towerBonfireOn;
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    noticesWaitForTap = false;
  });
  tearDown(() => noticesWaitForTap = true);

  for (final cfg in [
    (AppLanguage.fr, const Size(360, 832), 1.3),
  ]) {
    testWidgets(
        'by the fire, ${cfg.$1.name} ${cfg.$2} x${cfg.$3}: the hero and the '
        'fire are drawn, clear of the ladder and the screen\'s edge',
        (t) async {
      await t.runAsync(loadAppFonts);
      towerBonfireOn = true;
      addTearDown(() => towerBonfireOn = false);
      final rig = Rig152(t, '', cfg.$1);
      final at3 = landing152(climb152(7, calling: 'cleric'), 2);
      await rig.boot(runPrefs152(at3), size: cfg.$2);
      t.platformDispatcher.textScaleFactorTestValue = cfg.$3;
      await rig.openTower();
      await rig.settle(30);
      // The stage's pictures load from the bundle: let them.
      // The stage's sheets load from the bundle on the real clock: wait up
      // to 6 s for the fire and the hero (as qa_tower_hero_sprite_visible).
      Set<String> drawn() =>
          (t.state(find.byType(TowerBonfireStage)) as dynamic).drawn
              as Set<String>;
      for (var i = 0; i < 75 && !drawn().containsAll(['fire', 'hero']); i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 80)));
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(drawn(), containsAll(['fire', 'hero']));
      // The hero's seat stands right of the ladder and inside the screen.
      final seat = t.getRect(find.byKey(const Key('tower_hero_tap')));
      final ladder = t.getRect(find.byKey(const Key('tower_fire_ladder')));
      expect(seat.left, greaterThanOrEqualTo(ladder.right - 1));
      expect(seat.right, lessThanOrEqualTo(cfg.$2.width));
    });
  }
}
