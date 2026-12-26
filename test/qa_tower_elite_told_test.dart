// QA guard (the replay of 26 December 2026, 2.10.523): no Elite comes
// unannounced. The fight drew one of its own as it opened (12 % on a lone
// foe), which no page could tell: floor 2 of a first climb was an Elite and
// nothing had said so. Settled before the fight since, as the Descent's
// (qa_descent_map_truth_test.dart).
//
// - Every fight of new climbs is opened on the real fight screen, with a
//   random that lets every chance fall: it is an Elite exactly when its floor
//   says so.
// - By the fire the flag wears the star when the fight it leads to is one:
//   before that floor's fight, and from the floor won under it.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireOn;
import 'package:narrative_data_app/screens/tower/tower_fight_launcher.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

/// Every chance falls: a draw the floor did not tell always shows.
class _EveryChance implements Random {
  final _random = Random(1);
  @override
  double nextDouble() => 0;
  @override
  int nextInt(int max) => _random.nextInt(max);
  @override
  bool nextBool() => _random.nextBool();
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets('a fight is an Elite exactly when its floor says so',
      (tester) async {
    mockTts();
    SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
    usePhone(tester, const Size(384, 832));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    bool? elite;
    final heard = container
        .read(fightEventsProvider)
        .rolled
        .listen((e) => elite = e.elite);
    addTearDown(heard.cancel);

    final wrong = <String>[];
    var alone = 0, elites = 0;
    for (var seed = 1; seed <= 5; seed++) {
      final start = climb152(seed);
      for (var n = 1; n <= 30; n++) {
        final run = start.copyWith(floor: n);
        final floor = towerFloorOf(run, data152);
        if (floor.enemyIds.length > 1) continue;
        final screen = towerFightScreen(
            run,
            floor,
            {
              for (final id in floor.enemyIds)
                id: data152.enemies[id] as Map<String, dynamic>,
            },
            data: data152);
        elite = null;
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
                key: UniqueKey(),
                home: FightScreen(
                    enemyId: screen.enemyId,
                    enemy: screen.enemy,
                    modifiers: screen.modifiers,
                    random: _EveryChance()))));
        for (var i = 0; i < 40 && elite == null; i++) {
          await settleRounds(tester, rounds: 1, realMs: 5);
        }
        final where = 'seed $seed, floor $n (${floor.enemyIds.single})';
        expect(elite, isNotNull, reason: '$where: the fight did not open');
        alone++;
        if (floor.elite) elites++;
        if (elite != floor.elite) {
          wrong.add('$where: the floor says ${floor.elite ? 'an' : 'no'} '
              'Elite, the fight opens ${elite! ? 'with one' : 'without'}');
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    debugPrint('TOWER ELITES $alone lone foes, $elites told Elites, '
        '${wrong.length} wrong');
    expect(wrong, isEmpty, reason: '\n${wrong.join('\n')}');
    expect(alone, greaterThan(50));
    expect(elites, greaterThan(0));
  }, timeout: const Timeout(Duration(minutes: 4)));

  for (final won in [false, true]) {
    testWidgets(
        'the flag wears the star, ${won ? 'from the floor won under it' : 'before the fight'}',
        (tester) async {
      towerBonfireOn = true;
      addTearDown(() => towerBonfireOn = false);
      // An Elite and nothing else on its floor, the floor under it won with
      // nothing to choose.
      TowerRun? run;
      for (var seed = 1; seed <= 400 && run == null; seed++) {
        final start = climb152(seed);
        for (var n = 2; n <= 14 && run == null; n++) {
          final up = start.copyWith(floor: n);
          if (!towerFloorOf(up, data152).elite || towerAmbushFloor(up)) {
            continue;
          }
          final under = towerAfterFight(start.copyWith(floor: n - 1), data152,
              won: true, healthLeft: start.health);
          if (under.offer.isEmpty &&
              !under.atPouchStep &&
              !under.checkPending &&
              towerPick(under, data152, null).status == TowerStatus.climbing) {
            run = won ? under : up;
          }
        }
      }
      expect(run, isNotNull, reason: 'no such climb');
      final rig = Rig152(tester, '/tmp/qa_elite_told', AppLanguage.en);
      await rig.boot(runPrefs152(run!), size: const Size(384, 832));
      await rig.openTower();
      for (final k in ['tower_event_intro', 'tower_shortcut_decline']) {
        if (rig.has(k)) await rig.tapKey(k);
      }
      expect(rig.has('tower_foe_banner'), isTrue,
          reason: 'floor ${run.floor}: no flag, not by the fire');
      expect(rig.has('tower_banner_mark_elite'), isTrue,
          reason: 'the flag says nothing of the Elite it leads to');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
