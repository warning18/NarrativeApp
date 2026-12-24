// A ward that deals no damage ranks up in block, never into a strike
// (#1842), on a climb begun with it (TowerRun.wardRanks).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_hp_bar.dart';
import 'package:narrative_data_app/screens/tower/tower_rank_die.dart';

import 'dec_fight_harness.dart';
import 'skill_fight_harness.dart' show gamedata;
import 'support/tower_data.dart';
import 'support/todays_fight_page.dart';

void main() {
  pinTodaysFightPage();
  final skills = gamedata('skills.json');
  Map<String, dynamic> skill(String id) => skills[id] as Map<String, dynamic>;

  test('its block grows by one a rank, its multiplier stays 0', () {
    for (final id in ['warrior_thornwall', 'mage_glacial_ward']) {
      final block = skill(id)['blockAmount'] as int;
      for (var tier = 1; tier <= maxSkillTier; tier++) {
        final s = applySkillTier(skill(id), tier, wardRanks: true);
        expect(s['blockAmount'], block + tier);
        expect(s['damageMultiplier'], 0);
      }
      final before = applySkillTier(skill(id), 1);
      expect(before['blockAmount'], block, reason: 'the story, an older climb');
      expect(before['damageMultiplier'], closeTo(0.1, 1e-9));
      final row = towerRankDieNumbers(skill(id), 0, wardRanks: true).single;
      expect(row,
          (key: 'tower_rank_die_block', from: '$block', to: '${block + 1}'));
    }
    expect(applySkillTier(skill('heavy_attack'), 2, wardRanks: true),
        applySkillTier(skill('heavy_attack'), 2),
        reason: 'a strike ranks up as before');
  });

  test('a climb saved before it keeps the old rank-ups', () {
    final data = towerDataFromAssets();
    final run = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        clanId: 'vigil',
        unlocksOwned: 0,
        data: data);
    expect(TowerRun.fromJson(run.toJson()..remove('wardRanks')).wardRanks,
        isFalse);
    expect(TowerRun.fromJson(run.copyWith(wardRanks: true).toJson()).wardRanks,
        isTrue);
  });

  testWidgets('a Thornwall ranked up strikes nobody', (tester) async {
    for (final wardRanks in [true, false]) {
      final fight = await enterDecFight(tester,
          professionId: 'warrior',
          faces: [
            {
              'faceName': 'Thornwall',
              'type': 'Skill',
              'value': 0,
              'linkedSkillID': 'warrior_thornwall',
            }
          ],
          // It winds up: no blow meets the thorns this round.
          foes: [
            sturdyFoe({
              'skillMoves': [always('heavy_windup')],
            })
          ],
          session: {
            // Strong enough for a tenth of a strike to land.
            'strength': 20,
            'baseDamage': 14,
            'ownedItemIds': ['sword_t10'],
            'equippedItemIds': ['sword_t10'],
            'unlockedSkillIds': ['warrior_thornwall'],
            'skillTiers': {'warrior_thornwall': 1}
          },
          modifiers: EncounterModifiers(
              tower: true, calmOpening: true, towerWardRanks: wardRanks));
      int foe() => tester
          .widgetList<InkHpBar>(find.byType(InkHpBar))
          .firstWhere((b) => b.max != 400)
          .current;
      final full = foe();
      await fight.roll();
      await fight.confirm();
      expect(foe(), wardRanks ? full : lessThan(full),
          reason: 'wardRanks $wardRanks');
      await fight.end();
    }
  });
}
