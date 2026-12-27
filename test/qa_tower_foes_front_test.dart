// QA guard for the Tower's fight page, where the foes face the player: every
// foe a climb of the Tower or the Green Descent can meet is drawn from the
// front (White Soldier and Wreck Scavenger stood sideways, 24 December 2026),
// or is a giant with a page of its own. A foe without a picture is drawn there
// as the hero seen from behind (the Bone Warden in a hand-made still, 25
// December 2026): it must never be one a climb can draw.
//
// The foes are read from the pools the floors are built from (ordinary foes,
// wardens, giants, bosses, the old wardens met as Elites, the Descent's foes
// and guardians), and climbs check that nothing else comes in: an event, a
// shortcut, an ambush or an Elite plays the floor's own foes, and no skill
// brings a foe into a fight.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show colossusPageOf, simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/tower_data.dart';
import 'support/tower_sweep.dart' show sweepPouchChoice;

/// Every foe a floor of the Tower or a depth of the Descent can hold.
Set<String> _pools(Map<String, dynamic> enemies) => {
      for (var floor = 1; floor <= towerTop; floor++) ...[
        ...towerPoolOf(towerBudgetOf(floor).chapter, enemies),
        ...?towerOldWardenPoolOf(floor),
      ],
      for (final pool in towerWardens.values) ...pool,
      ...towerGiantWardens.values,
      ...towerBosses.values,
      for (final pool in descentFoePools) ...pool,
      for (final pool in descentGuardians.values) ...pool,
    };

void main() {
  final data = towerDataFromAssets();

  test('a climb meets no foe from outside the pools', () {
    final pools = _pools(data.enemies);
    final met = <String>{}, strangers = <String, String>{};
    for (final descent in [false, true]) {
      for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
        for (var seed = 1; seed <= 30; seed++) {
          playTowerRun(
            seed: seed,
            data: data,
            professionId: calling,
            progress: towerAllUnlocked,
            descent: descent,
            pouchChoice: sweepPouchChoice,
            onFight: (run, _) {
              for (final id in towerFloorOf(run, data).enemyIds) {
                met.add(id);
                if (!pools.contains(id)) {
                  strangers[id] = '${descent ? 'Descent' : 'Tower'}, '
                      'floor ${run.floor}';
                }
              }
            },
          );
        }
      }
    }
    expect(met.length, greaterThan(20), reason: 'the climbs met few foes');
    expect(strangers, isEmpty, reason: 'add their pool to _pools');
  });

  testWidgets('every foe of the pools is drawn from the front on the page', (
    tester,
  ) async {
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final pools = _pools(data.enemies);
    // Always alone on their floor: a giant's page, not this one.
    final giants = {
      for (final MapEntry(key: floor, value: id) in [
        ...towerGiantWardens.entries,
        ...towerBosses.entries,
      ])
        if (colossusPageOf(id, tower: true, foes: 1, floor: floor) != null) id,
      for (final pool in descentGuardians.values)
        for (final id in pool)
          if (colossusPageOf(id, tower: true, foes: 1) != null) id,
    };
    final ids = pools.difference(giants).toList()..sort();
    expect(ids.length, greaterThan(40));
    final wrong = <String>[];
    Scene? scene;
    for (var i = 0; i < ids.length; i += 3) {
      final three = ids.skip(i).take(3).toList();
      final still = Still(
        'front',
        (_) async {},
        faces: [attack()],
        foes: [for (final id in three) (id, foe(id))],
      );
      if (scene == null) {
        scene = await openStill(tester, still, AppLanguage.en, '', dpr: 3);
      } else {
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .popUntil((r) => r.isFirst);
        await scene.tick(10);
        await pushStill(scene, still);
      }
      for (final (at, id) in three.indexed) {
        final figure = find.descendant(
          of: keyed((k) => k == 'simple_foe_enemy_$at'),
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == '_SceneFigure',
          ),
        );
        if (figure.evaluate().isEmpty) {
          wrong.add('$id: no figure');
          continue;
        }
        final asset = (tester.widget(figure.first) as dynamic).asset as String;
        if (!asset.contains(id) ||
            ![
              '/foes_front/',
              '/boss_south/',
              '/descent/foes/',
            ].any(asset.contains)) {
          wrong.add('$id is drawn as $asset');
        }
        await tester.runAsync(() async {
          try {
            await rootBundle.load(asset);
          } catch (_) {
            wrong.add('$id: no file $asset');
          }
        });
      }
    }
    expect(
      wrong,
      isEmpty,
      reason: 'no picture seen from the front:\n${wrong.join('\n')}',
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }, timeout: const Timeout(Duration(minutes: 4)));
}
