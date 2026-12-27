// Tower rules 11, the calling pass (docs/proposals/tower-callings.md): on a
// climb begun on rules 11, every floor's foes times the calling's
// towerR11ProfessionScale, a merchant on floor 19's landing (before the
// floor-20 boss) as well as after the bosses of 10 and 20, and each gift of
// a weak branch (towerR11GiftHealth) a tenth more max health, which the
// pouch bot reads. Rules 1 to 10 keep their numbers.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_clans.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun start({
    int seed = 7,
    int rules = 11,
    String professionId = 'rogue',
  }) =>
      towerStart(
        seed: seed,
        raceId: 'human',
        professionId: professionId,
        rules: rules,
        data: data,
      );

  test(
    'rules 11 is live; a climb begun on rules 10 or older keeps its rules',
    () {
      expect(towerRulesLive, 33);
      expect(towerRulesMax, 33);
      expect(towerCallingRules, 11);
      for (final rules in [1, 7, 9, 10, 11]) {
        expect(start(rules: rules).rules, rules);
      }
    },
  );

  test('the callings\' scale: on rules 11 only, on every floor', () {
    // v2.10.382: the cleric's 1.10 (was 1.035), after the skill pools'
    // guard (tower_tables.dart).
    expect(towerR11ProfessionScale, {
      'cleric': 1.10,
      'ranger': 1.018,
      'rogue': 1.042,
      'warrior': 1.045,
    });
    for (final calling in ['cleric', 'mage', 'ranger', 'rogue', 'warrior']) {
      for (final floor in [1, 5, 10, 19, 20, 30]) {
        final ten = towerRulesScaleOf(10, calling, floor: floor);
        expect(ten, towerRulesScaleOf(9, calling, floor: floor));
        expect(
          towerRulesScaleOf(11, calling, floor: floor),
          closeTo(ten * (towerR11ProfessionScale[calling] ?? 1.0), 1e-12),
        );
      }
    }
  });

  test('a merchant before the floor-20 boss on rules 11', () {
    expect(towerShopFloorsOf(11), {10, 19, 20});
    expect(towerShopFloorsOf(10), towerShopFloors);
    expect(towerShopFloorsOf(9), {10, 20});
    var older = 0;
    for (var seed = 1; seed <= 40; seed++) {
      TowerEventKind? landing(int rules) => towerStoreKindOf(
            start(
              seed: seed,
              rules: rules,
            ).copyWith(floor: 20, store: 19, status: TowerStatus.climbing),
          );
      expect(landing(11), TowerEventKind.merchant, reason: 'seed $seed');
      if (landing(10) == TowerEventKind.merchant) older++;
    }
    // On rules 10 only the peaceful draw's few merchants.
    expect(older, lessThan(20));
  });

  test('the weak branches\' gifts: a tenth more max health on rules 11', () {
    expect(towerR11GiftHealth.keys.toSet(), {
      'ranger_wilds',
      'rogue_trickster',
      'warrior_warlord',
      'warrior_bulwark',
    });
    const gift = TowerReward(
      TowerRewardKind.skill,
      id: 'second_wind',
      clan: 'penitents',
    );
    expect(towerGiftBranchOf(gift, data.clans), 'rogue_trickster');
    expect(towerGiftHealthOf(gift, data.clans, 11), .10);
    expect(towerGiftHealthOf(gift, data.clans, 10), 0);
    // The same skill with no clan, or a clan that does not sponsor the
    // branch, is no gift of it.
    expect(
      towerGiftBranchOf(
        const TowerReward(TowerRewardKind.skill, id: 'second_wind'),
        data.clans,
      ),
      isNull,
    );
    expect(
      towerGiftHealthOf(
        const TowerReward(
          TowerRewardKind.skill,
          id: 'second_wind',
          clan: 'dominion',
        ),
        data.clans,
        11,
      ),
      0,
    );
    int maxHealth(int rules, {bool withGift = true}) => towerHeroOf(
          start(rules: rules).copyWith(
            levelUps: {
              1: [if (withGift) gift],
            },
          ),
          data,
        ).maxHealth;
    final ten = maxHealth(10);
    expect(maxHealth(11, withGift: false), ten);
    expect(maxHealth(11), ten + (ten * .10).round());
  });

  test('the pouch bot reads a gift\'s health on rules 11', () {
    const gift = TowerReward(
      TowerRewardKind.skill,
      id: 'warrior_shield_bash',
      clan: 'compact',
    );
    expect(towerGiftBranchOf(gift, data.clans), 'warrior_bulwark');
    expect(
      towerBotPouchCardValue(gift, data, rules: 11),
      towerBotPouchCardValue(gift, data, rules: 10) + towerBotGiftHealthValue,
    );
    const other = TowerReward(
      TowerRewardKind.skill,
      id: 'second_wind',
      clan: 'vigil',
    );
    expect(
      towerBotPouchCardValue(other, data, rules: 11),
      towerBotPouchCardValue(other, data, rules: 10),
    );
  });
}
