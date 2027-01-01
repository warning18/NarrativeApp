// The goblins' clan cards (rules 40, tower_goblin_offers.dart): what each
// does to the machine, who is dealt them, and the save.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_goblin_offers.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart'
    show towerLevelUpsTaken;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  TowerRun climb(
          {String race = 'dwarf',
          String calling = 'warrior',
          int rules = 40,
          int seed = 3}) =>
      towerStart(
          seed: seed,
          raceId: race,
          professionId: calling,
          data: towerDataFromAssets(),
          rules: rules);
  TowerRun holding(TowerRun run, List<String> ids) =>
      run.copyWith(goblinCards: ids);

  test('the kit counts the cards taken, and the save keeps them', () {
    final run = holding(climb(), [
      goblinBiggerWorkshop,
      goblinBiggerWorkshop,
      goblinSteadyHands,
      goblinHeavierHead,
    ]);
    final kit = towerGoblinKitOf(TowerRun.fromJson(run.toJson()));
    expect((kit.maxParts, kit.riskCut, kit.heavierHead, kit.spareParts),
        (goblinMaxParts + 2, goblinSteadyHandsCut, true, false));
    expect(towerGoblinKitOf(climb(rules: 39)).maxParts, goblinMaxParts);
  });

  test('dealt to a goblin on rules 40 alone, by the clans that sell them', () {
    const clans = [
      'dominion', 'vigil', 'compact', 'mire', 'crows', 'penitents' //
    ];
    for (final calling in ['warrior', 'ranger', 'rogue', 'cleric', 'mage']) {
      final seen = <String>{};
      for (var seed = 1; seed <= 60; seed++) {
        final run = climb(calling: calling, seed: seed);
        for (final clan in clans) {
          expect(
              towerGoblinOfferFor(
                  climb(calling: calling, seed: seed, rules: 39), clan),
              isNull);
          final card = towerGoblinOfferFor(run, clan);
          if (card == null) continue;
          final offer = towerGoblinOffers[card.id]!;
          expect(offer.clans, contains(clan));
          expect(offer.calling, anyOf('', calling));
          expect(card.clan, clan);
          seen.add(card.id);
        }
      }
      // The three common cards and the calling's own.
      expect(seen, hasLength(4), reason: calling);
      expect(
          [
            for (final clan in clans)
              towerGoblinOfferFor(climb(race: 'human', calling: calling), clan)
          ].nonNulls,
          isEmpty);
    }
  });

  test('a card taken as often as it may be is dealt no more', () {
    for (var seed = 1; seed <= 60; seed++) {
      final run = holding(climb(seed: seed), [
        for (final MapEntry(:key, :value) in towerGoblinOffers.entries)
          for (var i = 0; i < value.most; i++) key,
      ]);
      expect(towerGoblinOfferFor(run, 'compact'), isNull);
    }
  });

  test('what each card does', () {
    GoblinMachine machine(String calling, GoblinKit kit, {int parts = 0}) =>
        GoblinMachine(calling: calling, parts: parts, kit: kit, coins: 10);
    const magazine = GoblinKit(biggerMagazine: true);
    expect(machine('ranger', magazine).assemble(ownFace: true), 3);
    expect(machine('ranger', magazine).assemble(ownFace: false), 1);

    expect(machine('mage', const GoblinKit(inkTank: true)).spellCast(), 1);
    expect(machine('mage', const GoblinKit()).spellCast(), 0);

    final spare = machine('mage', const GoblinKit(spareParts: true));
    expect(spare.canBuy, isTrue);
    expect(spare.buy(), isTrue);
    expect(
        (spare.parts, spare.spent, spare.buy()), (1, goblinPartPrice, false));
    expect(machine('mage', const GoblinKit(spareParts: true), parts: 4).canBuy,
        isFalse);

    final head = machine('warrior', const GoblinKit(heavierHead: true));
    expect(head.shotAt(4, backfired: false).sweep,
        head.shotAt(4, backfired: false).damage ~/ 2);

    final sticky = machine('rogue', const GoblinKit(stickyMixture: true));
    expect((
      sticky.shotAt(1, backfired: false).weaken,
      sticky.shotAt(1, backfired: false).weakenTurns
    ), (
      goblinStickyWeaken,
      goblinStinkTurns
    ));

    GoblinShot backfire(GoblinKit kit) =>
        machine('cleric', kit, parts: 4).fire(() => 0)!;
    expect(backfire(const GoblinKit()).foesHealed, greaterThan(0));
    final filtered = backfire(const GoblinKit(safetyFilter: true));
    expect(filtered.foesHealed, 0);
    expect(filtered.heal, greaterThan(backfire(const GoblinKit()).heal));
  });

  test('a card comes on top: the Level Up keeps its own', () {
    final data = towerDataFromAssets();
    TowerRun? table;
    for (var seed = 1; seed < 400 && table == null; seed++) {
      playTowerRun(
          seed: seed,
          data: data,
          raceId: 'dwarf',
          professionId: 'warrior',
          rules: 40,
          onTable: (run, _) {
            if (run.offer.any((c) => c.kind == TowerRewardKind.goblin)) {
              table ??= run;
            }
          });
    }
    final run = table!;
    final at = run.offer.indexWhere((c) => c.kind == TowerRewardKind.goblin);
    final id = run.offer[at].id;
    // Tapped: kept, the table still open with the others.
    final took = towerPick(run, data, at);
    expect(took.goblinCards, [...run.goblinCards, id]);
    expect(took.status, TowerStatus.choosing);
    expect(took.offer, hasLength(run.offer.length - 1));
    expect(towerLevelUpsTaken(took), towerLevelUpsTaken(run));
    // Another card taken first: it comes along.
    final other = towerPick(run, data, at == 0 ? 1 : 0);
    expect(other.goblinCards, [...run.goblinCards, id]);
    expect(towerLevelUpsTaken(other), towerLevelUpsTaken(run) + 1);
    // Refused: left.
    expect(towerPick(run, data, null).goblinCards, run.goblinCards);
  });
}
