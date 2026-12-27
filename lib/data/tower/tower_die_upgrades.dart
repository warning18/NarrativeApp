// The Tower's changes to its dice's faces as Story's DieUpgrades
// (docs/proposals/tower-die-upgrades.md, the user's go of 5 December 2026):
// the Deaf Smith's Bargain and the coin-sink smith's hones, each a
// FaceUpgrade.shift. Built from the climb's own records on every
// towerHeroOf, never saved. The bot, the Dice tab and the played fight
// read them through smithedFaces, as the story reads the Hammersmith's work.

import '../../combat/dice_faces.dart' show isTowerEmptyFace;
import '../../combat/face_smithing.dart';
import '../sim_combat.dart' show SimCharacter;
import 'tower_bargains.dart' show towerBargainDealAt;
import 'tower_coin_sink.dart' show towerSmithTypes;
import 'tower_fresh.dart';
import 'tower_hero.dart' show TowerData;
import 'tower_run.dart';

/// [run]'s changes to its dice, by die id then face index: each Deaf Smith
/// deal taken (its weakest face less its loss, its best Attack face
/// [towerSmithDealGain] more) and each coin-sink hone on an Attack, Defend
/// or Heal face, summed per face. Empty when there is none.
Map<String, DieUpgrades> towerDieUpgradesOf(TowerRun run, TowerData data) {
  final shifts = <String, Map<int, int>>{};
  void add(String die, int face, int by) {
    if (by == 0) return;
    final faces = shifts[die] ??= {};
    faces[face] = (faces[face] ?? 0) + by;
  }

  for (final floor in run.bargainTaken) {
    if (towerBargainDealAt(run, floor) != TowerBargainDeal.smith) continue;
    final parts = (run.bargainDeals[floor] ?? '').split(':');
    if (parts.length < 4) continue;
    final weak = int.tryParse(parts[2]);
    final best = int.tryParse(parts[3]);
    if (weak == null || best == null) continue;
    // A record from before clan rank: the usual loss.
    final loss = parts.length > 4
        ? int.tryParse(parts[4]) ?? towerSmithDealLoss
        : towerSmithDealLoss;
    add(parts[1], weak, -loss);
    add(parts[1], best, towerSmithDealGain);
  }
  for (final MapEntry(:key, :value) in run.smithed.entries) {
    final at = key.lastIndexOf(':');
    if (at <= 0 || value <= 0) continue;
    final face = int.tryParse(key.substring(at + 1));
    if (face == null) continue;
    final die = key.substring(0, at);
    final faces = data.facesOf(die);
    if (face >= faces.length ||
        !towerSmithTypes.contains(faces[face]['type'])) {
      continue;
    }
    add(die, face, value);
  }
  return {
    for (final MapEntry(key: die, value: faces) in shifts.entries)
      die: {
        for (final MapEntry(key: face, value: by) in faces.entries)
          if (by != 0) '$face': FaceUpgrade(shift: by),
      },
  };
}

/// [hero]'s owned dice with [upgrades] worked in (smithedFaces), the die in
/// play's faces too.
void towerApplyDieUpgrades(
  SimCharacter hero,
  Map<String, DieUpgrades> upgrades,
) {
  for (final MapEntry(key: die, value: work) in upgrades.entries) {
    final faces = hero.ownedDice[die];
    if (faces == null || work.isEmpty) continue;
    final changed = smithedFaces(faces, work);
    hero.ownedDice[die] = changed;
    if (hero.diceId == die) hero.diceFaces = changed;
  }
}

/// What the fight's session carries for [hero]'s dice (towerSessionOf):
/// each owned die's faces as [hero] holds them (the smith's work and the
/// basic skills' ranks, towerHeroOf) against the data's, as a
/// FaceUpgrade.shift per face that differs. A shift lands last and never
/// below 0 (smithedFaces), so the fight rolls the hero's own numbers: the
/// ranks of Strike, Guard, Mend and Focus reach the played fight as they
/// reach the bot's (December review, group 1 b). Empty when no face moved.
Map<String, DieUpgrades> towerSessionDieUpgradesOf(
  SimCharacter hero,
  TowerData data,
) {
  final out = <String, DieUpgrades>{};
  for (final MapEntry(key: die, value: held) in hero.ownedDice.entries) {
    final raw = data.facesOf(die);
    if (raw.length != held.length) continue;
    final work = <String, FaceUpgrade>{};
    for (var i = 0; i < raw.length; i++) {
      // Rules 28's Empty Face (towerApplyEmptyFace): the whole face.
      if (isTowerEmptyFace(held[i]) && !isTowerEmptyFace(raw[i])) {
        work['$i'] = const FaceUpgrade(blank: true);
        continue;
      }
      if (raw[i]['type'] != held[i]['type']) continue;
      final by =
          ((held[i]['value'] as num?)?.toInt() ?? 0) -
          ((raw[i]['value'] as num?)?.toInt() ?? 0);
      if (by != 0) work['$i'] = FaceUpgrade(shift: by);
    }
    if (work.isNotEmpty) out[die] = work;
  }
  return out;
}
