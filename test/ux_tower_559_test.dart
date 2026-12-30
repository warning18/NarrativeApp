// 2.10.559: a mage's mana is Ink on the Tower's pages (the faces' word, the
// rank die, the no-Ink line); a die picked in the book's bag opens at its
// first faces; a tap outside the hero's panel shuts it.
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
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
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
        TowerRewardKind.die,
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
    run.copyWith(
      taken: {
        ...run.taken,
        1: const TowerReward(TowerRewardKind.skill, id: 'mage_static_charge'),
        2: const TowerReward(TowerRewardKind.die, id: 'flame_die'),
        3: const TowerReward(TowerRewardKind.skill, id: 'mage_glacial_ward'),
        4: const TowerReward(TowerRewardKind.skill, id: 'mage_chain_lightning'),
      },
    ),
    data152,
  );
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

  test('a mage\'s mana reads Ink in the Tower\'s words, a cleric\'s Mana', () {
    for (final (calling, en, fr) in const [
      ('mage', 'INK', 'ENCRE'),
      ('cleric', 'MANA', 'MANA'),
    ]) {
      expect(
          trFor(AppLanguage.en, 'face_kind_mana_abbr', calling: calling), en);
      expect(
          trFor(AppLanguage.fr, 'face_kind_mana_abbr', calling: calling), fr);
    }
    expect(trFor(AppLanguage.en, 'tower_die_no_ink', calling: 'mage'),
        'No Ink face for your spells');
    expect(trFor(AppLanguage.fr, 'tower_rank_die_mana', calling: 'mage'),
        startsWith('Encre'));
    expect(trFor(AppLanguage.en, 'tower_rank_die_mana', calling: 'cleric'),
        startsWith('Mana'));
  });

  for (final cfg in [
    (AppLanguage.en, const Size(384, 832), 1.0, 'INK'),
    (AppLanguage.fr, const Size(360, 640), 1.3, 'ENCRE'),
  ]) {
    testWidgets(
        'the book, ${cfg.$1.name}: a mage\'s faces say ${cfg.$4}; a die picked '
        'in the bag opens at its first faces; a tap outside shuts the panel',
        (t) async {
      await t.runAsync(loadAppFonts);
      final rig = Rig152(t, '', cfg.$1);
      await rig.boot(runPrefs152(_mage()), size: cfg.$2);
      t.platformDispatcher.textScaleFactorTestValue = cfg.$3;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await rig.openTower();
      await rig.settle(10);
      await openTowerTab(t, 'dice');
      expect(find.text(cfg.$4), findsWidgets, reason: 'the mana face\'s word');
      expect(find.text('MANA'), findsNothing);

      // Down at the bag, then a die picked: the page is back at the top.
      final list = find
          .ancestor(
              of: find.byKey(const Key('tower_die_face_0')),
              matching: find.byType(Scrollable))
          .first;
      final bag = find.byKey(const Key('tower_die_flame_die'));
      await t.ensureVisible(bag);
      await t.pump();
      final scroll = t.state<ScrollableState>(list).position;
      expect(scroll.pixels, greaterThan(0), reason: 'the bag is further down');
      await t.tap(bag);
      await rig.settle(6);
      expect(t.state<ScrollableState>(list).position.pixels, 0);
      expect(rig.has('tower_die_play'), isTrue, reason: 'the bag die on view');

      // A tap in the margin, outside the page: the panel shuts.
      expect(rig.has('tower_bookmark_outside'), isTrue);
      await t.tapAt(Offset(3, cfg.$2.height / 2));
      await rig.settle(6);
      expect(towerPanelOpen(), isFalse);
      expect(rig.has('tower_bookmark_outside'), isFalse);
      expect(rig.errors, isEmpty);
    });
  }
}
