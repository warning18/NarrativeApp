// The Tower's rules 23 (v2.10.406, tower_rare_merchants.dart): three rare
// merchants each keep now and then a merchant met by chance at the bonfire,
// out of the Hooded Stranger's half: the skill seller (floors 6 to 18), the
// dice seller (6 to 24) and the relic seller (21 to 29), once a climb each,
// each with his own three wares. A climb begun on rules 22 keeps the
// Stranger's half whole.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_merchants.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_stranger.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerRareKeeperOverride = null);

  TowerRun start(int seed, {int rules = towerRulesLive}) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: rules,
        data: data,
      );

  /// The first (seed, floor) whose chance merchant [keeper] keeps.
  (int, int) stallOf(TowerRareKeeper keeper) {
    for (var seed = 1; seed < 6000; seed++) {
      final run = start(seed);
      for (var f = 2; f < 30; f++) {
        if (run.doorsOn && towerForkQuiet(f)) continue;
        if (towerRareKeeperAt(run, f) == keeper) return (seed, f);
      }
    }
    throw StateError('no stall of $keeper');
  }

  /// A climb of [seed] standing on the landing after [floor], its store
  /// open, [coins] in hand.
  TowerRun atStall(int seed, int floor, {int coins = 80}) =>
      start(seed).copyWith(floor: floor + 1, store: floor, coins: coins);

  test('rules 23 was live; 24 is now the newest', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerRareMerchantRules, 23);
  });

  test(
      "the draw: each in band takes 4% of the Stranger's half, from the "
      'bottom', () {
    expect(towerRareKeeperOfRoll(.01, 10), TowerRareKeeper.skills);
    expect(towerRareKeeperOfRoll(.05, 10), TowerRareKeeper.dice);
    // Floor 10: the relic seller is out of band, the rest the Stranger's.
    expect(towerRareKeeperOfRoll(.09, 10), isNull);
    // Floor 22: the skill seller is out of band; the dice and relic sellers
    // take the bottom.
    expect(towerRareKeeperOfRoll(.01, 22), TowerRareKeeper.dice);
    expect(towerRareKeeperOfRoll(.05, 22), TowerRareKeeper.relics);
    expect(towerRareKeeperOfRoll(.09, 22), isNull);
    expect(towerRareKeeperOfRoll(.01, 3), isNull);
    expect(towerRareKeeperOfRoll(.6, 10), isNull);
  });

  test(
      'never on rules 22, a fixed shop, a Market, a Green Descent; once a '
      'climb each; the Stranger never where one keeps', () {
    var seen = 0;
    for (var seed = 1; seed <= 3000; seed++) {
      final run = start(seed);
      final old = start(seed, rules: 22);
      final met = <TowerRareKeeper>[];
      for (var f = 1; f < 30; f++) {
        final keeper = towerRareKeeperAt(run, f);
        expect(towerRareKeeperAt(old, f), isNull);
        if (keeper == null) continue;
        seen++;
        expect(towerShopFloorsOf(run.rules), isNot(contains(f)));
        expect(towerIsMarketAt(run, f), isFalse);
        expect(towerStrangerAt(run, f), isFalse);
        final band = towerRareKeeperBand(keeper);
        expect(f, inInclusiveRange(band.first, band.last));
        expect(met, isNot(contains(keeper)), reason: 'seed $seed floor $f');
        met.add(keeper);
        expect(
            towerKeeperOf(run, f),
            switch (keeper) {
              TowerRareKeeper.skills => TowerKeeper.skillSeller,
              TowerRareKeeper.dice => TowerKeeper.diceSeller,
              TowerRareKeeper.relics => TowerKeeper.relicSeller,
            });
      }
    }
    // Rare: about one chance merchant a climb, 4 to 12% of them.
    expect(seen, inInclusiveRange(150, 450));
  });

  test('his stall: his three wares, no clan, no boon, no smith', () {
    final (seed, floor) = stallOf(TowerRareKeeper.dice);
    final run = atStall(seed, floor);
    final view = towerEventOf(run, data)!;
    expect(view.rareKeeper, TowerRareKeeper.dice);
    expect(view.keeper, TowerKeeper.diceSeller);
    expect(view.stranger, isFalse);
    expect(view.boon, isNull);
    expect(view.discount, isFalse);
    expect(
      [for (final s in view.stock!) s.id],
      ['dice_mastery', 'dice_clan', 'dice_cut'],
    );
    expect([for (final s in view.stock!) s.price], [15, 12, 10]);
    expect(towerExtraBoonPrice(run), isNull);
    expect(towerSmithOffered(run), isFalse);
    // The trader's goods are not his.
    expect(identical(towerBuy(run, data, 'salve'), run), isTrue);
    final goods = towerStoreGoodsOf(run, data);
    expect(
      [for (final g in goods) g.kind],
      [
        TowerStoreGoodKind.rareWare,
        TowerStoreGoodKind.rareWare,
        TowerStoreGoodKind.trueCut,
      ],
    );
  });

  test('the dice seller: the mastery die, a clan die, two hones', () {
    final (seed, floor) = stallOf(TowerRareKeeper.dice);
    var run = atStall(seed, floor);
    final die = towerRareMasteryDieOf(towerHeroOf(run, data), data)!;
    run = towerBuy(run, data, 'dice_mastery');
    expect(run.coins, 80 - 15);
    expect(towerHeroOf(run, data).ownedDice, contains(die));
    // Once.
    expect(identical(towerBuy(run, data, 'dice_mastery'), run), isTrue);
    // A clan's die: a choice of cards, one taken.
    run = towerBuy(run, data, 'dice_clan');
    expect(run.stallOffer, isNotEmpty);
    expect(run.stallOffer.every((c) => c.kind == TowerRewardKind.die), isTrue);
    final clanDie = run.stallOffer.first.id;
    run = towerTakeStallBoon(run, 0);
    expect(towerHeroOf(run, data).ownedDice, contains(clanDie));
    expect(run.stallBoons, isNot(contains(floor)));
    // The true cut: two hones on one face (as many as it takes).
    final hero = towerHeroOf(run, data);
    final open = towerSmithFacesOf(run, hero, 0, data)
        .where((f) => f.honesLeft > 0)
        .reduce((a, b) => a.honesLeft >= b.honesLeft ? a : b);
    final face = open.face;
    final cut = towerTrueCut(run, data, 0, face, hero: hero);
    expect(cut.coins, run.coins - 10);
    expect(
      cut.smithed.values.fold<int>(0, (a, b) => a + b),
      run.smithed.values.fold<int>(0, (a, b) => a + b) +
          (open.honesLeft < 2 ? open.honesLeft : 2),
    );
    expect(identical(towerTrueCut(cut, data, 0, face), cut), isTrue);
  });

  test(
      'the skill seller: a rank chosen, fresh skills, a fuse when a recipe '
      'fits', () {
    final (seed, floor) = stallOf(TowerRareKeeper.skills);
    var run = atStall(seed, floor);
    final hero = towerHeroOf(run, data);
    run = towerBuy(run, data, 'skill_rank', hero: hero);
    expect(run.stallOffer, isNotEmpty);
    expect(
      run.stallOffer.every((c) => c.kind == TowerRewardKind.rankUp),
      isTrue,
    );
    final skill = run.stallOffer.first.id;
    final before = hero.skillTiers[skill] ?? 0;
    // A second choice waits for the first.
    expect(identical(towerBuy(run, data, 'skill_fresh'), run), isTrue);
    run = towerTakeStallBoon(run, 0);
    expect(towerHeroOf(run, data).skillTiers[skill], before + 1);
    run = towerBuy(run, data, 'skill_fresh');
    expect(run.stallOffer, hasLength(towerRareChoiceCards));
    run = towerLeaveStore(run);
    expect(run.stallOffer, isEmpty);
    // No recipe held: no fuse on sale.
    final fuse = towerEventOf(
      atStall(seed, floor),
      data,
    )!
        .stock!
        .firstWhere((s) => s.id == 'skill_fuse');
    expect(
      fuse.affordable,
      towerRareFuseCards(
        towerHeroOf(atStall(seed, floor), data),
        data,
      ).isNotEmpty,
    );
  });

  test(
      'the relic seller: a Relic and the Sigil worn at once; the health '
      'back to full', () {
    final (seed, floor) = stallOf(TowerRareKeeper.relics);
    var run = atStall(seed, floor, coins: 80).copyWith(health: 5);
    final relic = towerEventOf(
      run,
      data,
    )!
        .stock!
        .firstWhere((s) => s.id == 'relic_piece')
        .cardId!;
    run = towerBuy(run, data, 'relic_piece');
    expect(towerHeroOf(run, data).equippedBySlot.values, contains(relic));
    // Its line, sold, still shows the one bought (#1729).
    String? shown() => towerEventOf(
          run,
          data,
        )!
            .stock!
            .firstWhere((s) => s.id == 'relic_piece')
            .cardId;
    expect(shown(), relic);
    run = towerBuy(run, data, 'relic_sigil');
    expect(shown(), relic);
    final hero = towerHeroOf(run, data);
    // Worn whatever its score (the Relic before it off, when they share a
    // slot).
    expect(hero.equippedBySlot.values, contains(towerPhoenixSigilId));
    run = towerBuy(run, data, 'relic_light', hero: hero);
    expect(run.health, towerHeroOf(run, data).maxHealth);
    expect(run.coins, 80 - 18 - 25 - 10);
    expect(run.lastEvent!.healed, greaterThan(0));
  });

  test('the bot buys from each, dearest first, and the climbs end clean', () {
    for (final keeper in TowerRareKeeper.values) {
      towerRareKeeperOverride = keeper.name;
      var bought = 0;
      for (var seed = 1; seed <= 40; seed++) {
        final r = playTowerRun(
          seed: seed,
          data: data,
          progress: towerAllUnlocked,
          events: towerEventsLive,
          rules: towerRulesLive,
        );
        expect(r.isOver, isTrue);
        for (final ids in r.bought.values) {
          bought += ids.where(towerRareWareIds.containsKey).length;
        }
      }
      expect(bought, greaterThan(0), reason: keeper.name);
    }
  });
}
