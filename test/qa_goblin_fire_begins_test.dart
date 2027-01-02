// QA: firing the goblin's weapon begins the fight, as the first roll does.
// The weapon can be fired before that roll (its parts come from the fight
// before); while Back still left the page with nothing spent, a player could
// fire, see a backfire, go back with every part and skip that shot (the
// fight's draws are its own: the same shot always backfired).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/fight_page_driver.dart';
import 'support/tower_screens_152.dart';

void main() {
  testWidgets('a shot fired before the first roll is not taken back by Back',
      (tester) async {
    rootBundle.clear();
    InkSprites.reset();
    final run = climb152(3, race: 'dwarf', events: 0)
        .copyWith(floor: 2, goblinParts: 4);
    expect(run.goblinMachine, isTrue);
    final rig = Rig152(tester, '', AppLanguage.en)..listen();
    await rig.boot(runPrefs152(run), size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(10);
    final fight = keyed((k) =>
        k == 'tower_fight' ||
        (k.startsWith('tower_fight_') && !k.contains('faces')));
    await tester.ensureVisible(fight.first);
    await tester.tap(fight.first, warnIfMissed: false);
    await rig.settle(14);
    final page = FightPageDriver.of(tester);
    await page.enter();
    for (var i = 0; i < 100 && !page.canRoll; i++) {
      await rig.settle(1);
    }
    final api = peopleFightApi!;
    expect(api.state.machine!.parts, 4);
    expect(api.canFire(), isTrue);
    api.fire();
    await rig.settle(4);
    final begun = rig.container.read(towerProvider).value?.run?.fightBegun;
    await tester.binding.handlePopRoute();
    await rig.settle(20);
    final stays = find.byType(FightScreen).evaluate().isNotEmpty;
    // The page closed first: an open fight would hang a failing test.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    expect(begun, isTrue, reason: 'the shot did not begin the fight');
    expect(stays, isTrue, reason: 'Back left the fight, the shot undone');
  });
}
