// QA guard (third pass on the new fight page, 24 December 2026): the shield on
// the hero's plate is the armour meter, which the blows drain, not the gear's
// fixed armour. A player spent four Fury on an empty meter that read 6. The
// same seeded fight is played on today's page, whose chip tells the meter, and
// on the new one.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/tower_sweep.dart' show sweepPouchChoice;

/// The bot's climb as it stands before the first plain fight with three foes (a
/// giant has one page only: nothing to compare).
Map<String, TowerRun> _scenes() {
  final kept = <String, TowerRun>{};
  void look(TowerRun run) {
    if (run.status != TowerStatus.climbing ||
        run.pendingGear != null ||
        towerLandingStepOf(run, data152) != TowerLandingStep.fight) {
      return;
    }
    final foes = towerFloorOf(run, data152).enemyIds;
    if (foes.length == 3) kept.putIfAbsent('three foes', () => run);
  }

  for (var seed = 1; seed <= 200 && kept.isEmpty; seed++) {
    playTowerRun(
      seed: seed,
      data: data152,
      professionId: 'warrior',
      progress: towerAllUnlocked,
      pouchChoice: sweepPouchChoice,
      onTable: (run, i) =>
          look(towerBotGear(towerPick(run, data152, i), data152)),
      onFight: (run, _) => look(run),
    );
  }
  return kept;
}

/// The number beside the shield of the hero's plate; 0 when there is none.
int _shield(WidgetTester tester, {required bool today}) {
  final where = today
      ? keyed((k) => k == 'armour_chip_player')
      : keyed((k) => k == 'party_slot_player');
  if (where.evaluate().isEmpty) return 0;
  if (today) {
    for (final e
        in find
            .descendant(of: where.first, matching: find.byType(Text))
            .evaluate()) {
      final n = RegExp(r'\d+').firstMatch((e.widget as Text).data ?? '');
      if (n != null) return int.parse(n[0]!);
    }
    return 0;
  }
  final icon = find.descendant(
    of: where.first,
    matching: find.byWidgetPredicate(
      (w) => w is Icon && w.icon == Icons.shield_outlined,
    ),
  );
  if (icon.evaluate().isEmpty) return 0;
  final row = find.ancestor(of: icon.first, matching: find.byType(Row)).first;
  for (final e
      in find.descendant(of: row, matching: find.byType(Text)).evaluate()) {
    final n = RegExp(r'\d+').firstMatch((e.widget as Text).data ?? '');
    if (n != null) return int.parse(n[0]!);
  }
  return 0;
}

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() => simpleFightPage = was);
  final scenes = _scenes();

  for (final MapEntry(key: name, value: scene) in scenes.entries) {
    testWidgets('$name: the shield shown is the armour left, turn after turn', (
      tester,
    ) async {
      final onError = FlutterError.onError;
      final shown = <bool, List<int>>{};
      for (final today in [true, false]) {
        simpleFightPage = !today;
        final rig = Rig152(tester, Directory.systemTemp.path, AppLanguage.en)
          ..screen = 'shield shown';
        rig.listen();
        final run = scene.copyWith(
          health: towerHeroOf(scene, data152).maxHealth,
        );
        await rig.boot(
          runPrefs152(run),
          size: const Size(360, 800),
          fightSeed: 3,
        );
        await rig.openTower();
        await rig.settle(14);
        for (final k in ['tower_event_intro', 'tower_ambush_banner']) {
          if (rig.has(k)) await rig.tapKey(k);
        }
        FightPageDriver hand() => FightPageDriver.of(tester, AppLanguage.en);
        final fight = keyed(
          (k) => k.startsWith('tower_fight') && !k.contains('faces'),
        );
        for (var i = 0; i < 6 && !hand().canRoll; i++) {
          if (fight.evaluate().isNotEmpty) {
            await tester.ensureVisible(fight.first);
            await tester.pump();
            await tester.tap(fight.first, warnIfMissed: false);
            await rig.settle(12);
          }
          await hand().enter();
          await rig.settle(12);
        }
        Future<bool> until(bool Function() done) async {
          for (var i = 0; i < 600 && !done(); i++) {
            await tester.pump(const Duration(milliseconds: 50));
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 2)),
            );
          }
          return done();
        }

        final turns = shown[today] = <int>[];
        for (var round = 1; round <= 4; round++) {
          if (!await until(() => hand().canRoll)) break;
          await rig.settle(6);
          turns.add(_shield(tester, today: today));
          await hand().roll();
          if (!await until(() => hand().canConfirm)) break;
          await hand().confirm();
          await rig.settle(4);
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      }
      FlutterError.onError = onError;
      final real = shown[true]!;
      expect(real.length, greaterThan(2), reason: 'the fight went round');
      expect(
        real.toSet().length,
        greaterThan(1),
        reason: 'the armour never moved: nothing to check ($real)',
      );
      expect(shown[false], real);
    });
  }
}
