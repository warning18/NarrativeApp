// A Descent's way tells its fight's condition before it (2.10.541, Core's
// descentNodeConditionOf): an Ambush or the Dark shows on the way's card as
// the floor page's red tag says it; a way with none shows nothing, and a
// descent begun before 541 tells nothing.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/data/factions.dart' show ClanData;
import 'package:narrative_data_app/data/feature_unlocks.dart';
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_begin.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

/// A descent begun as the app begins one, walked down (each fight won)
/// until a depth whose ways hold a told Ambush or Dark beside a way with
/// none.
(TowerRun, DescentNode, BattlefieldCondition, DescentNode) _toldWay() {
  for (var seed = 1; seed < 40; seed++) {
    var run = towerBeginRun(
        seed: seed,
        raceId: 'human',
        professionId: 'ranger',
        progress: const TowerProgress(),
        data: data152,
        descent: true);
    for (var guard = 0; guard < 80 && !run.isOver; guard++) {
      if (descentNeedsRoute(run)) {
        final ways = descentWaysOf(run);
        final told = {
          for (final n in ways) n: descentNodeConditionOf(run, n, data152)
        };
        final warned = told.entries
            .where((e) =>
                e.value == BattlefieldCondition.ambush ||
                e.value == BattlefieldCondition.dark)
            .firstOrNull;
        final quiet = told.entries.where((e) => e.value == null).firstOrNull;
        if (warned != null && quiet != null) {
          return (run, warned.key, warned.value!, quiet.key);
        }
        run = descentStep(
            run,
            ways
                .firstWhere((n) => n.kind == DescentNodeKind.fight,
                    orElse: () => ways.first)
                .id,
            data: data152);
      } else if (run.status == TowerStatus.climbing) {
        final full = run.copyWith(health: towerHeroOf(run, data152).maxHealth);
        run =
            towerAfterFight(full, data152, won: true, healthLeft: full.health);
      } else if (run.status == TowerStatus.choosing) {
        run = run.atPouchStep
            ? towerOpenPouch(run, data152, 0)
            : towerPick(run, data152, null);
      } else {
        break;
      }
    }
  }
  throw StateError('no told way');
}

/// The feature ladder past the ambush at 1140: the fight's conditions
/// open, as the fight reads them (a new session's ladder has them closed,
/// and then neither the fight nor the way tells one).
Future<void> _openConditions(WidgetTester tester, Rig152 rig) =>
    tester.runAsync(() => rig.container
        .read(playerSessionProvider.notifier)
        .setStoryFlag(GameFeature.conditions.flag, true,
            data: const ClanData()));

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets(
      'a way tells its Ambush or Dark; a quiet way and an old '
      'descent tell nothing', (tester) async {
    await tester.runAsync(loadAppFonts);
    final (run, warned, condition, quiet) = _toldWay();
    const size = Size(360, 640);
    for (final language in AppLanguage.values) {
      final rig = Rig152(tester, '/tmp/ux_descent_way_warning', language);
      await rig.boot(runPrefs152(run), size: size);
      usePhone(tester, size, bars: (24, 48));
      await _openConditions(tester, rig);
      await rig.openTower();
      await rig.settle(20);
      expect(find.byKey(const Key('tower_descent_route')), findsOneWidget);
      final tag = find.byKey(Key('descent_condition_${warned.id}'));
      expect(tag, findsOneWidget, reason: '$language: ${condition.name}');
      expect(
          find.descendant(
              of: tag,
              matching: find.text(trFor(language,
                  'condition_${condition == BattlefieldCondition.ambush ? 'ambush' : 'dark'}_tag'))),
          findsOneWidget);
      expect(
          find.descendant(
              of: find.byKey(Key('descent_way_${warned.id}')), matching: tag),
          findsOneWidget,
          reason: 'on its own way\'s card');
      expect(find.byKey(Key('descent_condition_${quiet.id}')), findsNothing);
    }

    // The conditions not open yet: the fight plays none, the way tells none.
    final closed =
        Rig152(tester, '/tmp/ux_descent_way_warning', AppLanguage.en);
    await closed.boot(runPrefs152(run), size: size);
    usePhone(tester, size, bars: (24, 48));
    await closed.openTower();
    await closed.settle(20);
    expect(find.byKey(Key('descent_way_${warned.id}')), findsOneWidget);
    expect(find.byKey(Key('descent_condition_${warned.id}')), findsNothing);

    // A descent begun before 541: its fight rolls its own, untold.
    final rig = Rig152(tester, '/tmp/ux_descent_way_warning', AppLanguage.en);
    final old =
        TowerRun.fromJson({...run.toJson()}..remove('descentConditionTold'));
    await rig.boot(runPrefs152(old), size: size);
    usePhone(tester, size, bars: (24, 48));
    await _openConditions(tester, rig);
    await rig.openTower();
    await rig.settle(20);
    expect(find.byKey(const Key('tower_descent_route')), findsOneWidget);
    expect(find.byKey(Key('descent_condition_${warned.id}')), findsNothing);
  });
}
