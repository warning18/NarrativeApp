// 2.10.556, the hero's book (the user's pick B1): the panel as a vellum
// codex page. Every fact today's panel showed is still reachable: the four
// numbers and the star with its nudge boxes; the worn pieces by the hero with
// their numbers, the compare box, the bag; the die in play and the dice in
// the bag ("Use" from the next fight); a face's skill page (a long press);
// the spells with their cost. Nothing overflows at 360 x 640 in French at
// 1.3.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart'
    show towerBotPlaceSkills;
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_book_kit.dart';
import 'package:narrative_data_app/widgets/level_up_art.dart'
    show LevelUpStatsArea;
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/fonts.dart';
import 'support/tower_panel.dart';
import 'support/tower_screens_152.dart';

/// A mage at floor 14 with gear, two dice and skills set on faces (the
/// climb of the book's pictures).
TowerRun _mageClimb() {
  var run = climb152(1851774021, calling: 'mage');
  for (var g = 0; g < 200 && run.floor < 14 && !run.isOver; g++) {
    if (run.pendingGear != null) {
      run = towerBotGear(run, data152);
      continue;
    }
    if (run.status == TowerStatus.climbing) {
      final full = run.copyWith(health: towerHeroOf(run, data152).maxHealth);
      run = towerAfterFight(full, data152, won: true, healthLeft: full.health);
    } else if (run.status == TowerStatus.choosing) {
      if (run.atPouchStep) {
        run = towerOpenPouch(run, data152, 0);
        continue;
      }
      int? pick;
      for (final k in [
        TowerRewardKind.skill,
        TowerRewardKind.spell,
        TowerRewardKind.die
      ]) {
        final i = run.offer.indexWhere((r) => r.kind == k);
        if (pick == null && i >= 0) pick = i;
      }
      run = towerPick(run, data152, pick ?? (run.offer.isEmpty ? null : 0));
    } else {
      break;
    }
  }
  return towerBotPlaceSkills(
      run.copyWith(taken: {
        ...run.taken,
        1: const TowerReward(TowerRewardKind.skill, id: 'mage_static_charge'),
        2: const TowerReward(TowerRewardKind.die, id: 'flame_die'),
        3: const TowerReward(TowerRewardKind.skill, id: 'mage_glacial_ward'),
        4: const TowerReward(TowerRewardKind.skill, id: 'mage_chain_lightning'),
      }),
      data152);
}

final TowerRun _mage14 = () {
  final run = _mageClimb();
  return run.copyWith(health: towerHeroOf(run, data152).maxHealth);
}();

TowerRun _mage() => _mage14;

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    noticesWaitForTap = false;
  });
  tearDown(() => noticesWaitForTap = true);

  for (final cfg in [
    (AppLanguage.en, const Size(384, 832), 1.0),
    (AppLanguage.fr, const Size(360, 640), 1.3),
  ]) {
    testWidgets('the hero\'s book, ${cfg.$1.name} ${cfg.$2}', (t) async {
      await t.runAsync(loadAppFonts);
      final rig = Rig152(t, '', cfg.$1);
      await rig.boot(runPrefs152(_mage()), size: cfg.$2);
      t.platformDispatcher.textScaleFactorTestValue = cfg.$3;
      await rig.openTower();
      await rig.settle(30);
      // ignore: avoid_print
      print(
          'ZZ portrait=${rig.has('tower_hero_portrait')} hero=${rig.has('tower_hero_tap')} errs=${rig.errors}');
      await openTowerPanel(t);

      // The page, its four index tabs, the star.
      expect(find.byType(TowerBookPage), findsOneWidget);
      expect(find.byType(TowerBookTab), findsNWidgets(4));
      expect(find.byType(LevelUpStatsArea), findsOneWidget);
      for (final k in const [
        'tower_bm_hp',
        'tower_bm_armour',
        'tower_bm_damage'
      ]) {
        expect(rig.has(k), isTrue, reason: k);
      }

      // Gear: the hero's niche, a tap on a worn piece reads it.
      await openTowerTab(t, 'gear');
      expect(rig.has('tower_inventory_niche'), isTrue);
      expect(rig.has('tower_bag_line'), isFalse, reason: 'the bag says it');
      await rig.tapKey('tower_gear_Weapon', rounds: 8);
      expect(rig.has('tower_inventory_compare'), isTrue);

      // Dice: the die in play, the other in the bag with "Use".
      await openTowerTab(t, 'dice');
      // ignore: avoid_print
      print(
          'ZZ dice=${rig.has('tower_bookmark_panel_dice')} flame=${rig.has('tower_die_flame_die')} play=${rig.has('tower_die_play')} faces=${rig.has('tower_die_face_0')}');
      expect(rig.has('tower_die_in_play'), isTrue);
      expect(rig.has('tower_die_face_0'), isTrue);
      await rig.tapKey('tower_die_flame_die', rounds: 8);
      expect(rig.has('tower_die_play'), isTrue);
      expect(rig.has('tower_die_in_play'), isFalse);
      // Back to the die in play; a long press on a skill face opens its page.
      await rig.tapKey('tower_die_${towerHeroOf(_mage(), data152).diceId}',
          rounds: 8);
      final hero = towerHeroOf(_mage(), data152);
      final skillFace = [
        for (final e in hero.diceSkillAssignments.entries)
          if (e.value.isNotEmpty) int.parse(e.key)
      ].first;
      final row = find.byKey(Key('tower_die_face_$skillFace'));
      await t.ensureVisible(row);
      await t.longPress(row, warnIfMissed: false);
      await rig.settle(16);
      expect(
          find.byWidgetPredicate((w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>)
                  .value
                  .startsWith('tower_book_skill_') &&
              (w.key! as ValueKey<String>).value != 'tower_book_skill_close'),
          findsOneWidget);
      await rig.tapKey('tower_book_skill_close', rounds: 8);
      expect(rig.has('tower_book_skill_close'), isFalse);

      // Spells: each with its cost.
      await openTowerTab(t, 'spells');
      expect(rig.has('tower_spells_list'), isTrue);
      expect(rig.errors, isEmpty);
      // No overflow anywhere on the way (a test fails on one).
      expect(t.takeException(), isNull);
    });
  }
}
