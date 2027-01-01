// QA: what a people's power carries from a fight to the next (rules 39): the
// goblin's next version, the troll's sky and the voidkin's debt are, back on
// the floor's page, what the fight ended with, and they come back when the
// app is closed on the page after the fight and opened again. Played in the
// app, from Continue to the page after the win.
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fight_page_driver.dart';
import 'support/tower_screens_152.dart';

typedef _Carried = ({int version, bool night, int debt});

_Carried _of(TowerRun run) => (
      version: run.goblinUses % peopleGoblinVersions + 1,
      night: run.trollNight,
      debt: run.voidkinDebt
    );

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  /// The fight page of the run saved in [prefs], up to the first Roll.
  Future<void> open(
      WidgetTester tester, Rig152 rig, Map<String, Object> prefs) async {
    await rig.boot(prefs, size: const Size(384, 832), fightSeed: 5);
    await rig.openTower();
    await rig.settle(6);
    if (find.byType(FightScreen).evaluate().isEmpty) {
      final go = keyed((k) =>
          k == 'tower_fight' ||
          (k.startsWith('tower_fight_') && !k.contains('faces')));
      await tester.ensureVisible(go.first);
      await tester.tap(go.first, warnIfMissed: false);
      await rig.settle(10);
    }
    if (await FightPageDriver.of(tester).enter()) await rig.settle(8);
    await FightPageDriver.wait(tester, (p) => p.canRoll);
  }

  /// Plays rounds until [done] or the fight's end.
  Future<void> play(WidgetTester tester, bool Function() done) async {
    FightPageDriver page() => FightPageDriver.of(tester);
    for (var r = 0; r < 120 && !done(); r++) {
      await FightPageDriver.wait(
          tester, (p) => done() || p.canRoll || p.canConfirm);
      if (done()) break;
      if (!await page().confirm()) await page().roll();
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  // The cleric's shared wound: the warrior's blow fells the first foe at once.
  for (final (race, calling, goblinUses, night, debt) in const [
    ('dwarf', 'warrior', 1, false, 0),
    ('orc', 'warrior', 0, true, 0),
    ('voidkin', 'cleric', 0, false, 9),
  ]) {
    final climb = towerStart(
            seed: 1,
            raceId: race,
            professionId: calling,
            rules: towerPeopleSkillsRules,
            data: data152)
        .copyWith(goblinUses: goblinUses, trollNight: night, voidkinDebt: debt);
    void opensOn(TowerRun run, PeopleFight state) {
      expect(state.goblinUses, run.goblinUses);
      expect(state.skyNight, run.trollNight);
      expect(state.debt, run.voidkinDebt);
    }

    testWidgets('the $race\'s power goes from a fight to the next',
        (tester) async {
      final run = climb;
      final rig = Rig152(tester, '', AppLanguage.en);
      await open(tester, rig, runPrefs152(run));
      bool? won;
      final ended = rig.container
          .read(fightEventsProvider)
          .ended
          .listen((e) => won = e.won);
      addTearDown(() => unawaited(ended.cancel()));
      final state = peopleFightApi!.state;
      opensOn(run, state);
      await play(tester, () => won != null);
      expect(won, isTrue, reason: 'the first floor is won');
      // Out of the fight, its win saved by the floor's page.
      for (var i = 0; i < 200; i++) {
        await rig.settle(2);
        if (rig.container.read(towerProvider).value?.run?.status !=
            TowerStatus.climbing) {
          break;
        }
        await FightPageDriver.of(tester).hurry();
      }
      final left = (
        version: state.goblinVersion,
        night: state.skyNight,
        debt: state.debt
      );
      expect(left, isNot(_of(run)), reason: 'the fight moved it');
      expect(_of(rig.container.read(towerProvider).value!.run!), left,
          reason: 'on the page after the fight');
      expect(_of(await _saved()), left, reason: 'in the save');
    });

    testWidgets('the $race\'s fight left half-way opens as it began',
        (tester) async {
      final rig = Rig152(tester, '', AppLanguage.en);
      // A debt not at its top, so the first blow moves it.
      final run = climb.copyWith(voidkinDebt: min(climb.voidkinDebt, 3));
      await open(tester, rig, runPrefs152(run));
      final state = peopleFightApi!.state;
      bool moved() =>
          (
            version: state.goblinVersion,
            night: state.skyNight,
            debt: state.debt
          ) !=
          _of(run);
      await play(tester, moved);
      expect(moved(), isTrue, reason: 'the fight moved it');
      // The app closed there, and opened again on its save.
      final saved = await _saved();
      expect(saved.status, TowerStatus.climbing, reason: 'not won yet');
      await open(tester, rig, runPrefs152(saved));
      expect(identical(peopleFightApi!.state, state), isFalse);
      opensOn(run, peopleFightApi!.state);
    });
  }
}

Future<TowerRun> _saved() async => TowerRun.fromJson(jsonDecode(
        (await SharedPreferences.getInstance()).getString(towerRunPrefsKey)!)
    as Map<String, dynamic>);
