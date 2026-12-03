// The coin sink (the user's go of 3 December 2026 on Core's proposal; UX's
// store picture approved): climbs ended with half their coins, the late
// stores selling one boon at most. Two things to buy, behind one switch,
// off until the user has tried it; a climb saves whether it plays them
// (TowerRun.coinSink).
//
// - More boons at a stall: after the first (15, tower_coins.dart's
//   towerBoonPrice), a 2nd at [towerExtraBoonPrices] 22 and a 3rd at 30,
//   each its own three cards (TowerStream.stallBoon), halved (rounded up)
//   when sworn to the merchant's clan, as the first.
// - Smith a face at a store from floor [towerSmithFirstFloor]: one face of
//   one of the hero's dice honed +1 (an Attack, Defend or Heal face, at most
//   as many hones as its own number, face_smithing.dart's maxHonesFor), one
//   a stall, at [towerSmithPriceOf] (20, then 10 more a hone bought).
//
// The buying is tower_events.dart's (towerBuyExtraBoon, towerSmith), beside
// the stall's; towerHeroOf replays both (TowerRun.stallExtra, .smithed).

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/face_smithing.dart' show maxHonesFor;
import '../sim_combat.dart' show SimCharacter;
import 'tower_run.dart';

/// The coin sink for new climbs: off until the user has tried it (the
/// Settings row, towerCoinSinkProvider, turns it on for the player's).
const bool towerCoinSinkLive = false;

/// Tests and the simulator only: in place of [towerCoinSinkLive]; null, as
/// it says.
@visibleForTesting
bool? towerCoinSinkOverride;

/// Whether a climb begun now plays the coin sink (read once, by towerStart:
/// TowerRun.coinSink).
bool get towerCoinSinkOn => towerCoinSinkOverride ?? towerCoinSinkLive;

/// The 2nd and 3rd boons' prices at a stall (the first: towerBoonPrice).
const List<int> towerExtraBoonPrices = [22, 30];

/// The boons a stall sells at most (the first and [towerExtraBoonPrices]).
const int towerStallBoonsMax = 3;

/// The first floor whose store offers Smith a face.
const int towerSmithFirstFloor = 21;

/// Smith a face's price: this for the climb's first hone, [towerSmithStep]
/// more for each hone already bought.
const int towerSmithPrice = 20;
const int towerSmithStep = 10;

/// The faces a hone works on (face_smithing.dart's).
const Set<String> towerSmithTypes = {'Attack', 'Defend', 'Heal'};

/// The boons bought at the stall of [floor] (0 to [towerStallBoonsMax]).
int towerBoonsBoughtAt(TowerRun run, int floor) =>
    (run.stallBoons.containsKey(floor) ? 1 : 0) +
    (run.stallExtra[floor]?.length ?? 0);

/// What the next of [run]'s extra boons costs at the stall of [floor],
/// [sworn] to its clan or not: null when the climb plays no coin sink, the
/// first boon is not bought yet, or the stall is sold out.
int? towerExtraBoonPriceOf(TowerRun run, int floor, {required bool sworn}) {
  if (!run.coinSink) return null;
  final n = towerBoonsBoughtAt(run, floor);
  if (n < 1 || n >= towerStallBoonsMax) return null;
  final price = towerExtraBoonPrices[n - 1];
  return sworn ? (price + 1) ~/ 2 : price;
}

/// The next hone's price in [run] ([towerSmithPrice], then
/// [towerSmithStep] more for each bought).
int towerSmithPriceOf(TowerRun run) =>
    towerSmithPrice + towerSmithStep * run.smithAt.length;

/// The key of [dieId]'s face [face] in TowerRun.smithed.
String towerSmithKey(String dieId, int face) => '$dieId:$face';

/// The hero's dice in the smith's order: the one it rolls first, then the
/// others by id. A die index (towerSmithableFaces, towerSmith) is a place
/// in this list.
List<String> towerSmithDiceOf(SimCharacter hero) => [
      if (hero.ownedDice.containsKey(hero.diceId)) hero.diceId,
      for (final id in hero.ownedDice.keys.toList()..sort())
        if (id != hero.diceId) id,
    ];

/// One face of a die at the smith: its place, type, value now (with the
/// hones), and the hones it can still take.
typedef TowerSmithFace = ({int face, String type, int value, int honesLeft});

/// The faces of the hero's die [dieIndex] (towerSmithDiceOf) as the smith
/// sees them, [hero] being towerHeroOf's (its hones in); empty when there is
/// no such die.
List<TowerSmithFace> towerSmithFacesOf(
    TowerRun run, SimCharacter hero, int dieIndex) {
  final dice = towerSmithDiceOf(hero);
  if (dieIndex < 0 || dieIndex >= dice.length) return const [];
  final dieId = dice[dieIndex];
  final faces = hero.ownedDice[dieId]!;
  return [
    for (var i = 0; i < faces.length; i++)
      () {
        final type = faces[i]['type']?.toString() ?? '';
        final value = (faces[i]['value'] as num?)?.toInt() ?? 0;
        final hones = run.smithed[towerSmithKey(dieId, i)] ?? 0;
        final left = towerSmithTypes.contains(type)
            ? maxHonesFor(value - hones) - hones
            : 0;
        return (
          face: i,
          type: type,
          value: value,
          honesLeft: left < 0 ? 0 : left,
        );
      }(),
  ];
}

/// [hero] with [run]'s hones on its dice (towerHeroOf's last step): each
/// honed face's value raised, the die's face list copied (the tables' own
/// stay as they are).
void towerApplySmithing(TowerRun run, SimCharacter hero) {
  if (run.smithed.isEmpty) return;
  final byDie = <String, Map<int, int>>{};
  for (final MapEntry(:key, :value) in run.smithed.entries) {
    final at = key.lastIndexOf(':');
    if (at <= 0) continue;
    final face = int.tryParse(key.substring(at + 1));
    if (face == null || value <= 0) continue;
    (byDie[key.substring(0, at)] ??= {})[face] = value;
  }
  for (final MapEntry(key: dieId, value: hones) in byDie.entries) {
    final faces = hero.ownedDice[dieId];
    if (faces == null) continue;
    final honed = [
      for (var i = 0; i < faces.length; i++)
        hones[i] != null && towerSmithTypes.contains(faces[i]['type'])
            ? {
                ...faces[i],
                'value':
                    ((faces[i]['value'] as num?)?.toInt() ?? 0) + hones[i]!,
              }
            : faces[i],
    ];
    hero.ownedDice[dieId] = honed;
    if (hero.diceId == dieId) hero.diceFaces = honed;
  }
}
