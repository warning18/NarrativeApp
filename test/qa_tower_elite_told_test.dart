// QA guard (the replay of 26 December 2026; for 2.10.530): no Elite comes
// unannounced. The fight drew one of its own as it opened (12 % on a lone
// foe), which no page could tell: floor 2 of a first climb was an Elite and
// nothing had said so. Every lone fight of new climbs is opened on the real
// fight screen, with a random that lets every chance fall: it is an Elite
// exactly when its floor says so (the Descent's:
// qa_descent_map_truth_test.dart; the flag's star:
// qa_tower_flag_star_test.dart).
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart'
    show towerLootContextOf, towerXpOf;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerFloorKind, towerEliteToldRules, towerRulesLive;
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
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

  testWidgets('a fight is an Elite exactly when its floor says so', (
    tester,
  ) async {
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
      // On the rules that settle it, live or not yet.
      final start = climb152(
        seed,
        rules: max(towerRulesLive, towerEliteToldRules),
      );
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
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              key: UniqueKey(),
              home: FightScreen(
                enemyId: screen.enemyId,
                enemy: screen.enemy,
                modifiers: screen.modifiers,
                random: _EveryChance(),
              ),
            ),
          ),
        );
        for (var i = 0; i < 40 && elite == null; i++) {
          await settleRounds(tester, rounds: 1, realMs: 5);
        }
        final where = 'seed $seed, floor $n (${floor.enemyIds.single})';
        expect(elite, isNotNull, reason: '$where: the fight did not open');
        alone++;
        if (floor.elite) elites++;
        if (elite != floor.elite) {
          wrong.add(
            '$where: the floor says ${floor.elite ? 'an' : 'no'} '
            'Elite, the fight opens ${elite! ? 'with one' : 'without'}',
          );
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    debugPrint(
      'TOWER ELITES $alone lone foes, $elites told Elites, '
      '${wrong.length} wrong',
    );
    expect(wrong, isEmpty, reason: '\n${wrong.join('\n')}');
    expect(alone, greaterThan(50));
    expect(elites, greaterThan(0));
  }, timeout: const Timeout(Duration(minutes: 4)));

  // The user's choice of 26 December 2026: an Elite the chance made pays its
  // coins and its loot as an Elite, its Tower XP as an ordinary floor.
  test(
    'an Elite told ahead pays coins and loot, and an ordinary floor\'s XP',
    () {
      final rules = max(towerRulesLive, towerEliteToldRules);
      final wrong = <String>[];
      var drawn = 0, planned = 0, plain = 0;
      for (var seed = 1; seed <= 150; seed++) {
        // The same climb before the rule: its Elites are the floors' own.
        final old = climb152(seed, rules: towerEliteToldRules - 1);
        final now = climb152(seed, rules: rules);
        for (var n = 1; n < 30; n++) {
          final floor = towerFloorOf(now.copyWith(floor: n), data152);
          if (floor.kind != TowerFloorKind.fight ||
              floor.enemyIds.length > 1 ||
              floor.elitePack) {
            continue;
          }
          final own = towerFloorOf(old.copyWith(floor: n), data152).elite;
          final won = towerAfterFight(
            now.copyWith(floor: n),
            data152,
            won: true,
            healthLeft: now.health,
          );
          final band = (n - 1) ~/ 10 + 1;
          final coins = won.coins - now.coins;
          final xp = towerXpOf(won) - towerXpOf(now);
          final loot = towerLootContextOf(floor).isElite;
          final where = 'seed $seed, floor $n';
          final (wantCoins, wantXp) = floor.elite
              ? (band * (towerCoinsPerBand + towerCoinsElite), own ? 3 : 2)
              : (band * towerCoinsPerBand, 2);
          if (coins != wantCoins) {
            wrong.add('$where: $coins coins, not $wantCoins');
          }
          if (xp != wantXp) wrong.add('$where: $xp XP, not $wantXp');
          if (loot != floor.elite) wrong.add('$where: Elite loot $loot');
          if (!floor.elite) {
            plain++;
          } else {
            own ? planned++ : drawn++;
          }
        }
      }
      debugPrint(
        'TOWER ELITE PAY $drawn drawn, $planned planned, $plain plain',
      );
      expect(
        wrong,
        isEmpty,
        reason: '${wrong.length}:\n${wrong.take(20).join('\n')}',
      );
      expect(drawn, greaterThan(30));
      expect(planned, greaterThan(30));
    },
  );
}
