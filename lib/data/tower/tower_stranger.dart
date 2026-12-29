// The Hooded Stranger (rules 19, v2.10.272, the user's yes to Core's
// proposal of 9 December 2026): a second keeper of the Tower's merchant
// stall, met by chance, whose wares are stranger than the bearded trader's.
//
// - Who keeps a stall: [towerKeeperOf]. The fixed shops (floors 10, 19 and
//   20, towerShopFloorsOf) are always the bearded trader's, so the safe
//   heal before each boss stays. A merchant met by chance on a landing is
//   the Stranger's [towerStrangerChance] of the time; since v2.10.275 never
//   a Market door's (the Market is its own screen, tower_market.dart: he
//   sits by the bonfire only). Before rules 19 the keeper is a look only
//   (UX-2's pick of v2.10.271, [towerKeeperLookOf]), the stock the trader's.
// - His stall: no clan (no sworn half price), no salve, no potions, no
//   boon; three of his five wares ([towerStrangerWaresOf]), each once:
//   a rare rule card shown face up ([towerStrangerRarePrice]); a sealed
//   gear piece a chest tier above the floor's, unseen
//   ([towerStrangerSealedPrice]); a weather charm, the next
//   [towerCharmFloors] floors clear ([towerStrangerCharmPrice]); a map
//   scrap, the next [towerMapFloors] floors and their doors shown
//   ([towerStrangerMapPrice]); the blood price, a die face honed as the
//   smith hones it, paid with [towerBloodShare] of the max health
//   (towerBloodHone in tower_events.dart).
// Pure, as the rest of lib/data/tower/.

import 'dart:math';

import '../../combat/loot_box.dart' show gearWeightsFor;
import '../climate.dart' show WeatherKind;
import '../sim_combat.dart' show SimCharacter;
import 'tower_doors.dart';
import 'tower_events.dart'
    show TowerEventKind, TowerStockKind, towerMapEventKindAt;
import 'tower_hero.dart';
import 'tower_memory.dart' show towerMemoryKeeperRoll;
import 'tower_levelup_loot.dart' show towerLootContextOf, towerLootTierFor;
import 'tower_rare_cards.dart';
import 'tower_rules4.dart' show towerRoundTwoOf;
import 'tower_run.dart';
import 'tower_tables.dart';
import 'tower_weather.dart';

/// The first rules whose chance merchants may be the Stranger.
const int towerStrangerRules = 19;

/// The keepers of a merchant's stall (v2.10.271's two figures).
enum TowerKeeper {
  bearded,
  hooded,

  /// The rare merchants (rules 23, tower_rare_merchants.dart): the skill,
  /// dice and relic sellers.
  skillSeller,
  diceSeller,
  relicSeller,
}

/// The share of the merchants met by chance (a landing's, a Market door's)
/// kept by the Stranger: about one climb in two meets him (measured over
/// 20,000 seeds, the whole climb's chance merchants and Market doors).
const double towerStrangerChance = .5;

/// His wares' prices in coins (no sworn half price: he is no clan's).
const int towerStrangerRarePrice = 12;
const int towerStrangerSealedPrice = 8;
const int towerStrangerCharmPrice = 6;
const int towerStrangerMapPrice = 3;

/// The blood price: the share of the max health (as it stands) a hone
/// costs, at least 1, cut for the rest of the climb. 5% (the proposal's 10%
/// cost every unlock at Heat 0 1.3 points of top, the warrior and the rogue
/// 2.4; the sweep without the blood price matched rules 18, so the price
/// moved, not the Stranger's odds).
const double towerBloodShare = .05;

/// The floors a weather charm clears, and a map scrap shows, from the floor
/// above the stall.
const int towerCharmFloors = 3;
const int towerMapFloors = 5;

/// The sealed gear's chest tier above the floor's.
const int towerSealedTiers = 1;

/// How many of his five wares a stall lays out.
const int towerStrangerWareCount = 3;

/// His wares, by id (TowerRun.bought), in the order a stall may show them.
const Map<String, TowerStockKind> towerStrangerWareIds = {
  'rare': TowerStockKind.rareCard,
  'sealed': TowerStockKind.sealedGear,
  'charm': TowerStockKind.weatherCharm,
  'map': TowerStockKind.mapScrap,
  'blood': TowerStockKind.bloodPrice,
};

/// The keeper's look before rules 19 (UX-2's v2.10.271 pick, kept byte for
/// byte so a climb begun before keeps its faces): even odds by the seed and
/// the floor.
TowerKeeper towerKeeperLookOf(int seed, int floor) =>
    Random(seed * 7919 + floor * 104729).nextInt(2) == 0
        ? TowerKeeper.bearded
        : TowerKeeper.hooded;

/// Whether the merchant met by chance after [floor] of the climb of [seed]
/// is the Stranger (the seed's own draw, apart from every stream).
bool towerStrangerRoll(
  int seed,
  int floor, {
  Map<String, double> memory = const {},
}) =>
    towerStrangerRollValue(seed, floor, memory: memory) < towerStrangerChance;

/// The keeper draw of the merchant met by chance after [floor] of the climb
/// of [seed] (0 to 1): below [towerStrangerChance] the Stranger's (or, on
/// rules 23, a rare merchant's: tower_rare_merchants.dart), else the
/// trader's. Rules 36: read through the run's [memory]
/// (towerMemoryKeeperRoll; today's draw when it weighs none).
double towerStrangerRollValue(
  int seed,
  int floor, {
  Map<String, double> memory = const {},
}) =>
    towerMemoryKeeperRoll(
      memory,
      Random(seed * 48271 + floor * 2654435 + 911).nextDouble(),
      floor,
    );

/// Whether a merchant after [floor] may be the Stranger on [rules]: rules
/// 19 or more, and not a fixed shop's floor ([floor9], towerShopFloorsOf's).
bool towerStrangerFloorFits(int floor, int rules, {bool floor9 = false}) =>
    rules >= towerStrangerRules &&
    !towerShopFloorsOf(rules, floor9: floor9).contains(floor);

/// The three wares the Stranger lays out at the stall after [floor] of the
/// climb of [seed], in the order shown: three of his five, drawn.
List<TowerStockKind> towerStrangerWaresOf(int seed, int floor) {
  final all = towerStrangerWareIds.values.toList();
  final random = Random(seed * 69621 + floor * 7247 + 3301);
  for (var i = all.length - 1; i > 0; i--) {
    final j = random.nextInt(i + 1);
    final t = all[i];
    all[i] = all[j];
    all[j] = t;
  }
  final kept = all.take(towerStrangerWareCount).toSet();
  return [
    for (final k in towerStrangerWareIds.values)
      if (kept.contains(k)) k,
  ];
}

/// The id of ware [kind] (towerStrangerWareIds).
String towerStrangerWareId(TowerStockKind kind) =>
    towerStrangerWareIds.entries.firstWhere((e) => e.value == kind).key;

/// The price in coins of ware [kind] (0 for the blood price, paid in
/// health).
int towerStrangerPriceOf(TowerStockKind kind) => switch (kind) {
      TowerStockKind.rareCard => towerStrangerRarePrice,
      TowerStockKind.sealedGear => towerStrangerSealedPrice,
      TowerStockKind.weatherCharm => towerStrangerCharmPrice,
      TowerStockKind.mapScrap => towerStrangerMapPrice,
      _ => 0,
    };

/// The rare rule card the Stranger shows at the stall after [floor] for
/// [hero] (those that fit it, as a Level Up table's), or null when the
/// climb holds one already.
String? towerStrangerRareOf(TowerRun run, int floor, SimCharacter hero) {
  if (towerRareTakenOf(run) != null) return null;
  final fits = [
    towerRareOverflow,
    if (hero.ownedDice.keys.any((id) => id != hero.diceId)) towerRareSpareDie,
    towerRareGrudge,
    if (towerRoundTwoOf(run.rules)) towerRareHexborn,
  ];
  return fits[Random(run.seed * 31 + floor * 977 + 5).nextInt(fits.length)];
}

/// The sealed gear piece of the stall after [floor] for [hero]: drawn as
/// that floor's loot would draw gear, [towerSealedTiers] chest tier higher,
/// none [hero] owns; null when no piece is left.
String? towerSealedGearOf(
  TowerRun run,
  TowerData data,
  int floor,
  SimCharacter hero,
) {
  final plan = towerFloorOf(run.copyWith(floor: floor), data);
  final context = towerLootContextOf(
    plan,
    luck: hero.luck,
    ownedItemIds: hero.ownedItemIds,
    preferredScalingStat:
        (data.professions[run.professionId] as Map?)?['preferredScalingStat']
                ?.toString() ??
            '',
    tierBonus: towerSealedTiers,
  );
  final random = Random(run.seed * 613 + floor * 8191 + 17);
  final tier = towerLootTierFor(context, random);
  final weights = gearWeightsFor(context, data.items, tier);
  final ids = weights.keys.toList()..sort();
  if (ids.isEmpty) return null;
  final total = ids.fold<double>(0, (n, id) => n + (weights[id] ?? 0));
  var r = random.nextDouble() * total;
  for (final id in ids) {
    r -= weights[id] ?? 0;
    if (r <= 0) return id;
  }
  return ids.last;
}

/// The max health the blood price costs [hero] now.
int towerBloodCostFor(SimCharacter hero) =>
    max(1, (hero.maxHealth * towerBloodShare).round());

// ---------------------------------------------------------------------------
// The weather charm and the map scrap.

/// The sky of [floor] of [run]: clear under the Stranger's weather charm
/// (TowerRun.skyClearUntil), else the floor's own (towerSkyFor on the
/// climb's rules).
TowerSky towerRunSkyOf(TowerRun run, int floor) => floor <= run.skyClearUntil
    ? const TowerSky(WeatherKind.clear)
    : run.descentUpdate
        ? descentSkyFor(run.seed, floor, clearStart: run.clearStart)
        : towerSkyFor(run.seed, floor, rules: run.rules);

/// One floor of a map scrap.
class TowerMapLine {
  const TowerMapLine({
    required this.floor,
    required this.kind,
    required this.enemyIds,
    required this.elite,
    this.event,
    this.doors = const [],
  });

  final int floor;
  final TowerFloorKind kind;

  /// The foes the floor holds (as towerFloorOf plans them now).
  final List<String> enemyIds;
  final bool elite;

  /// The floor's event as its landing will hold it (towerMapEventKindAt;
  /// null, none or not known yet): a rival, a test, a shortcut, a parley,
  /// else the store after it, a merchant or a bargain.
  final TowerEventKind? event;

  /// The doors of the fork that opens after this floor (tower_doors.dart),
  /// in the order shown; none when no fork does.
  final List<String> doors;
}

/// What [run]'s map scrap shows: the floors above the one it stands on, up
/// to TowerRun.mapUntil (none without a scrap, or past it).
List<TowerMapLine> towerMapScrapOf(TowerRun run, TowerData data) => [
      for (var f = run.floor; f <= min(run.mapUntil, towerTop); f++)
        () {
          final plan = towerFloorOf(run.copyWith(floor: f), data);
          final k = towerForkFloors.indexOf(f);
          return TowerMapLine(
            floor: f,
            kind: plan.kind,
            enemyIds: plan.enemyIds,
            elite: plan.elite || plan.elitePack,
            event: towerMapEventKindAt(run, f),
            doors: run.doorsOn && k >= 0
                ? towerDoorDrawOf(
                    run.seed,
                    k,
                    memory: run.memory,
                    testOpen: run.setbacks < towerSetbacksPerRun,
                    fresh: run.freshDoors,
                  )
                : const [],
          );
        }(),
    ];
