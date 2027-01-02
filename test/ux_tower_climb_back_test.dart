// The climb's dark (tower_transition.dart, 2.10.567): Back does nothing while
// it comes down (the manager's read of #2004: Back there popped the floor
// page and left a fight marked as on, combatActive true until a restart).
// Tap Fight, Back during the dark: the fight still opens over the floor
// page, and once it is left nothing says a fight is on.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/combat_active_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/widgets/tower_transition.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUpAll(loadAppFonts);
  testWidgets('Back during the climb: the fight opens, then nothing is left on',
      (tester) async {
    towerTransitionsOff = false;
    towerBonfireOn = true;
    addTearDown(() {
      towerTransitionsOff = true;
      towerBonfireOn = false;
    });
    rootBundle.clear();
    InkSprites.reset();
    final run = climb152(1, race: 'human', rules: 39, events: 0);
    final rig = Rig152(tester, '/tmp/ux_tower_climb_back', AppLanguage.en);
    await rig.boot({...runPrefs152(run), 'tower_auto_first_roll': false},
        size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(20);
    bool inFight() => find.byType(FightScreen).evaluate().isNotEmpty;
    String? last;
    var tapped = false;
    for (var i = 0; i < 60 && !tapped; i++) {
      final next = [
        'tower_vica_line_tap',
        'tower_event_intro',
        'tower_confirm',
        if (last == 'tower_card_0') 'tower_take',
        'tower_card_0',
        'tower_fight',
        'tower_foe_banner',
      ].where(rig.has).firstOrNull;
      if (next == null) {
        await rig.settle(4);
        continue;
      }
      last = next;
      if (next == 'tower_fight' || next == 'tower_foe_banner') {
        await tester.tap(find.byKey(Key(next)), warnIfMissed: false);
        tapped = true;
      } else {
        await rig.tapKey(next, rounds: 6);
      }
    }
    expect(tapped, isTrue, reason: 'Fight was never offered');
    // The dark is coming down: Back.
    // (The fight's data loads first, in real time.)
    for (var i = 0; i < 300 && !towerClimbing.value; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(towerClimbing.value, isTrue, reason: 'the climb is on');
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(TowerFloorScreen), findsOneWidget,
        reason: 'Back popped the floor page during the dark');
    for (var i = 0; i < 80 && !inFight(); i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(inFight(), isTrue, reason: 'the fight opened over the floor page');
    expect(towerClimbing.value, isFalse);
    expect(rig.container.read(combatActiveProvider), isTrue);
    await rig.settle(10);
    // Back before the first roll: the floor was not fought.
    await tester.binding.handlePopRoute();
    for (var i = 0; i < 80 && inFight(); i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await rig.settle(10);
    expect(inFight(), isFalse);
    expect(rig.container.read(combatActiveProvider), isFalse);
    expect(find.byType(TowerFloorScreen), findsOneWidget);
  });
}
