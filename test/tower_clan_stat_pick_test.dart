// The clans' stat cards on a climb at the oath's own pace (v2.10.450, the
// user's "clans do not propose intelligence for mages"): the Drawer may be
// dealt its Intelligence (the Dominion's card), and a clan's stat card lets
// the player choose between the clan's stats this calling may take, the
// choice honoured; a climb begun before deals and plays its cards as before.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

class _Stop implements Exception {}

void main() {
  final data = towerDataFromAssets();

  test('the mage alone gets its damage stat back on a paced climb', () {
    expect(towerStatCardOffDamageStat, {'cleric', 'mage', 'ranger'});
    expect(towerStatCardOffDamageStatPace, {'cleric', 'ranger'});
    expect(towerStatCardGives('mage', 'intelligence', 'intelligence'), isFalse);
    expect(
      towerStatCardGives('mage', 'intelligence', 'intelligence', pace: true),
      isTrue,
    );
    expect(
      towerStatCardGives('cleric', 'wisdom', 'wisdom', pace: true),
      isFalse,
    );
    // Only the Dominion's card holds Intelligence.
    expect(
      [
        for (final MapEntry(:key, :value) in towerClanPouchSpecs.entries)
          if (value.stats.contains('intelligence')) key,
      ],
      ['dominion'],
    );
  });

  test("a clan card's choices: the clan's stats the calling may take", () {
    expect(
      towerClanStatChoices(
        'dominion',
        'strength',
        'mage',
        'intelligence',
        pace: true,
      ),
      ['strength', 'intelligence'],
    );
    expect(
      towerClanStatChoices('mire', 'dexterity', 'cleric', 'wisdom', pace: true),
      ['dexterity'],
    );
    // Before v2.10.450: the card's own stat alone.
    expect(
      towerClanStatChoices('dominion', 'strength', 'mage', 'intelligence'),
      ['strength'],
    );
  });

  /// The first Level Up table of a mage's seeded climb (the bot's play).
  TowerRun table() {
    TowerRun? found;
    try {
      playTowerRun(
        seed: 4,
        data: data,
        raceId: 'human',
        professionId: 'mage',
        onTable: (run, _) {
          if (run.table != TowerTableKind.levelUp) return;
          found = run;
          throw _Stop();
        },
      );
    } on _Stop {
      // The table is found.
    }
    return found!;
  }

  test('the chosen stat is honoured on a paced climb, not before', () {
    final at = table();
    expect(at.clanOathPace, isTrue);
    const card = TowerReward(
      TowerRewardKind.statPick,
      id: 'strength',
      clan: 'dominion',
    );
    final run = at.copyWith(offer: [...at.offer]..[0] = card);
    final before = towerHeroOf(run, data);
    expect(towerStatChoicesOf(run, data, 0), ['strength', 'intelligence']);
    final after = towerHeroOf(
      towerPick(run, data, 0, stat: 'intelligence'),
      data,
    );
    expect(after.intelligence, greaterThan(before.intelligence));
    expect(after.strength, before.strength);
    // A stat the clan does not give: the card's own.
    final other = towerHeroOf(towerPick(run, data, 0, stat: 'luck'), data);
    expect(other.strength, greaterThan(before.strength));
    // A climb begun before: the card's stat, whatever is chosen.
    final old = run.copyWith(clanOathPace: false);
    expect(towerStatChoicesOf(old, data, 0), ['strength']);
    final oldAfter = towerHeroOf(
      towerPick(old, data, 0, stat: 'intelligence'),
      data,
    );
    expect(oldAfter.intelligence, before.intelligence);
    expect(oldAfter.strength, greaterThan(before.strength));
  });
}
