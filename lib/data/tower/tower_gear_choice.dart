// The Tower's gear choice (rules 2 and up): the player decides whether the
// loot card's piece of gear is worn.
//
// The choice is always on in the app (since the replace step's screen,
// v2.10.46). Off (tests only, [towerGearChoiceOverride] false), a loot
// card's gear is worn when it scores at least the piece in its slot
// (towerGearScore), as before. On,
// a loot card that gives gear (a gear card, a gamble's Gilded, a Twin whose
// first card is gear) leaves the run waiting on TowerRun.pendingGear: the
// floor's next table is not dealt and towerPick does nothing until
// [towerEquip] (worn, even when worse; the piece it replaces is off) or
// [towerDiscard] (never worn). The choice is saved by floor in
// TowerRun.gearKept, so towerHeroOf replays it; a floor without one wears
// its gear by the automatic rule, so every run saved before replays as it
// was. Old friend's start gear and rules 1's spoils stay automatic. A Twin's
// second card, when it is gear, is asked for in its turn, after the first
// ([towerTwinGearWaiting], saved in TowerRun.twinGearKept: #1822).
//
// The bot (towerBotGear) equips exactly when the automatic rule would wear
// the piece, so a batch played with the choice on matches one played off.

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'tower_events.dart' show TowerStockKind;
import 'tower_hero.dart';
import 'tower_levelup_loot.dart' show towerAfterTable;
import 'tower_rewards.dart' show TowerReward;
import 'tower_run.dart';
import 'tower_stranger.dart' show towerStrangerWareId;
import 'tower_tables.dart' show TowerRewardKind, TowerTableKind;

/// Tests only: the gear choice off (false), for the tests of the automatic
/// rule played before it; null or true, on, as in the app.
@visibleForTesting
bool? towerGearChoiceOverride;

/// Whether a loot card's gear waits for the player's choice: always in the
/// app, unless a test turns it off ([towerGearChoiceOverride]).
bool get towerGearChoiceOn => towerGearChoiceOverride ?? true;

/// [run] with its waiting piece of gear (TowerRun.pendingGear) worn in its
/// slot, whatever its score (the piece it replaces is off and lost), then
/// on as towerPick goes on after a loot card: the floor's Level Up tables,
/// its oath, or the next floor. [run] as it is when nothing waits.
TowerRun towerEquip(TowerRun run, TowerData data) => _chosen(run, data, true);

/// [run] with its waiting piece of gear dropped (never worn), then on as
/// [towerEquip]. [run] as it is when nothing waits.
TowerRun towerDiscard(TowerRun run, TowerData data) =>
    _chosen(run, data, false);

TowerRun _chosen(TowerRun run, TowerData data, bool equip) {
  final pending = run.pendingGear;
  if (pending == null || run.status != TowerStatus.choosing) return run;
  final next = pending.twin
      ? run.copyWith(
          clearPendingGear: true,
          twinGearKept: {...run.twinGearKept, pending.floor: equip},
        )
      : run.copyWith(
          clearPendingGear: true,
          gearKept: {...run.gearKept, pending.floor: equip},
        );
  if (towerTwinGearWaiting(next) case final twin?) {
    return towerAskGear(next, data, twin);
  }
  return towerAfterTable(
    run,
    next,
    data,
    towerHeroOf(next, data),
    TowerTableKind.levelUp,
  );
}

/// [run] with [gear] waiting for its answer; for an empty slot there is only
/// one, so it is worn at once and nothing is asked (#1944).
TowerRun towerAskGear(TowerRun run, TowerData data, TowerPendingGear gear) {
  final asked = run.copyWith(pendingGear: gear);
  return towerGearSlotEmpty(asked, data, gear.itemId)
      ? towerEquip(asked, data)
      : asked;
}

/// Whether [run]'s hero wears nothing in [itemId]'s slot (a piece waiting is
/// not worn).
bool towerGearSlotEmpty(TowerRun run, TowerData data, String itemId) {
  final slot = (data.items[itemId] as Map?)?['equipSlot']?.toString() ?? '';
  return slot.isNotEmpty && towerHeroOf(run, data).equippedBySlot[slot] == null;
}

/// The question of the second piece of gear a Twin gamble gave on [run]'s
/// floor (#1822), when it has not been answered; null otherwise.
TowerPendingGear? towerTwinGearWaiting(TowerRun run) {
  if (run.twinGearKept.containsKey(run.floor)) return null;
  for (final card in run.gambles[run.floor] ?? const <TowerReward>[]) {
    if (card.kind == TowerRewardKind.gear) {
      return TowerPendingGear(floor: run.floor, itemId: card.id, twin: true);
    }
  }
  return null;
}

/// The piece the Stranger's sealed bundle [ware] gave between [before] and
/// [after], when it is to be asked for (#1743): null when nothing was bought,
/// or nothing was worn in its slot (worn at once, #1944).
String? towerSealedPieceToAsk(
  TowerRun before,
  TowerRun after,
  TowerData data,
  String ware,
) {
  if (!towerGearChoiceOn ||
      identical(before, after) ||
      ware != towerStrangerWareId(TowerStockKind.sealedGear)) {
    return null;
  }
  final cards = after.stallExtra[after.store] ?? const <TowerReward>[];
  if (cards.isEmpty || cards.last.kind != TowerRewardKind.gear) return null;
  final id = cards.last.id;
  return towerGearSlotEmpty(before, data, id) ? null : id;
}

/// [run] with the sealed bundle's piece [itemId], bought at the open stall,
/// answered: worn whatever its score ([wear]) or set aside, saved on its card
/// (TowerReward.amount 1 or -1; 0, as bought, is the automatic rule's).
TowerRun towerAnswerSealed(TowerRun run, String itemId, bool wear) {
  final floor = run.store;
  final cards = [...?run.stallExtra[floor]];
  final i = cards.lastIndexWhere(
    (c) => c.kind == TowerRewardKind.gear && c.id == itemId && c.amount == 0,
  );
  if (floor == null || i < 0) return run;
  cards[i] = TowerReward(
    TowerRewardKind.gear,
    id: itemId,
    amount: wear ? 1 : -1,
  );
  return run.copyWith(stallExtra: {...run.stallExtra, floor: cards});
}

/// One stat of the gear comparison ([TowerGearCompare.rows]): its key in
/// items.json, the worn piece's value (0 with none worn) and the new one's.
/// [higherIsBetter] false for a requirement (req*).
class TowerGearStat {
  const TowerGearStat(
    this.key,
    this.worn,
    this.offered, {
    this.higherIsBetter = true,
  });

  final String key;
  final num worn;
  final num offered;
  final bool higherIsBetter;
}

/// The new piece of gear against the one worn in its slot
/// ([towerGearCompareOf]).
class TowerGearCompare {
  const TowerGearCompare({
    required this.itemId,
    required this.slot,
    required this.wornId,
    required this.better,
    required this.rows,
    required this.scalingStat,
    required this.wornScalingStat,
  });

  /// The new piece.
  final String itemId;

  /// Its equip slot.
  final String slot;

  /// The piece worn in [slot] now; null when none is.
  final String? wornId;

  /// The new piece scores at least the worn one (towerGearScore), or none is
  /// worn: what the automatic rule would wear, and the bot equips.
  final bool better;

  /// attackDamage, damage and armor always; each element's DmgBonus and
  /// Resist, and each req* stat, when either piece has it.
  final List<TowerGearStat> rows;

  /// The stat each piece scales with (items.json's scalingStat); '' none.
  final String scalingStat;
  final String wornScalingStat;
}

/// [itemId] against the piece [run]'s hero wears in its slot. While gear
/// waits (TowerRun.pendingGear), the hero is as it stood before the floor's
/// loot, so the comparison is the one the choice is made on.
TowerGearCompare towerGearCompareOf(
  TowerRun run,
  TowerData data,
  String itemId,
) {
  final hero = towerHeroOf(run, data);
  final item = (data.items[itemId] as Map?) ?? const {};
  final slot = item['equipSlot']?.toString() ?? '';
  final wornId = slot.isEmpty ? null : hero.equippedBySlot[slot];
  final worn = wornId == null ? const {} : (data.items[wornId] as Map?) ?? {};
  num n(Map m, String key) => (m[key] as num?) ?? 0;
  final keys = <String>{
    for (final m in [worn, item])
      for (final MapEntry(:key, :value) in m.entries)
        if (key is String &&
            (key.endsWith('DmgBonus') || key.endsWith('Resist')) &&
            value is num &&
            value != 0)
          key,
  }.toList()
    ..sort();
  final reqs = <String>{
    for (final m in [worn, item])
      for (final MapEntry(:key, :value) in m.entries)
        if (key is String &&
            key.startsWith('req') &&
            value is num &&
            value != 0)
          key,
  }.toList()
    ..sort();
  return TowerGearCompare(
    itemId: itemId,
    slot: slot,
    wornId: wornId,
    better: wornId == null ||
        towerGearScore(itemId, data) >= towerGearScore(wornId, data),
    rows: [
      for (final key in ['attackDamage', 'damage', 'armor', ...keys])
        TowerGearStat(key, n(worn, key), n(item, key)),
      for (final key in reqs)
        TowerGearStat(key, n(worn, key), n(item, key), higherIsBetter: false),
    ],
    scalingStat: item['scalingStat']?.toString() ?? '',
    wornScalingStat: worn['scalingStat']?.toString() ?? '',
  );
}

/// The bot's gear choice: the waiting piece equipped exactly when the
/// automatic rule would wear it ([TowerGearCompare.better]), else
/// discarded. [run] as it is when nothing waits.
TowerRun towerBotGear(TowerRun run, TowerData data) {
  while (run.pendingGear != null) {
    final next = towerGearCompareOf(run, data, run.pendingGear!.itemId).better
        ? towerEquip(run, data)
        : towerDiscard(run, data);
    if (identical(next, run)) break;
    run = next;
  }
  return run;
}
