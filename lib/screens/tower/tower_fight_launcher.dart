// Plays the fight of a Tower floor (v1.850): the fight screen of the story's
// fights, under the Tower hero's own session (TowerFightSession, Core's
// v1.849: it never reads or writes the story save), with the floor's foes and
// settings. What it says goes back to the run through towerAfterFight.
import '../../providers/fight_random_provider.dart' show fightSeedProvider;
import '../../data/tower/tower_pace.dart' show towerMageOpeningManaOf;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/field_anomaly.dart' show FightStage;
import '../../data/tower/tower_events.dart'
    show TowerEventKind, towerEventKindOf;
import '../../data/tower/tower_death_line.dart' show towerDeathLineKeyOf;
import '../../data/tower/tower_floors.dart' show TowerFloor;
import '../../data/tower/tower_hero.dart';
import '../../data/tower/tower_pouch.dart' show towerPouchesOf;
import '../../data/tower/tower_presence.dart' show towerPresenceFor;
import '../../data/tower/tower_rare_cards.dart' show towerOpeningDieOf;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_tables.dart'
    show towerEnemyRecord, towerKindlerSpellRules;
import '../../data/tower/tower_condition.dart';
import '../../data/tower/tower_weather.dart' show towerFightWeatherOf;
import '../../gamedata/db_schema.dart';
import '../../providers/game_db_providers.dart';
import '../../providers/combat_active_provider.dart';
import '../../providers/tower_fight_session.dart';
import '../fight_screen.dart';
import '../../widgets/fight_plates.dart' show FightPlateOverride;
import 'tower_backdrop.dart'
    show descentPlate, towerBackdropAsset, towerFloorPlate, towerPlateBandOf;
import 'tower_look.dart' show TowerNight;
import 'tower_packet.dart' show towerPacketAssetOf;
import 'tower_providers.dart';
import '../../data/tower/tower_gentle_start.dart';

/// Whether [run]'s floor is a rival's (TowerEventKind.rival: won within
/// towerRivalRounds, the next floor is skipped): FightScreen's `rival`
/// (UX's panels stand the two fighters side by side). Looks only.
bool towerFightIsRival(TowerRun run) =>
    towerEventKindOf(run) == TowerEventKind.rival;

/// The fight screen of [run]'s [floor], its foes' [records] by id: the
/// floor's foes and settings, and `rival` on a rival's floor. With [data],
/// rules 10's Spare die too (towerOpeningDieOf: the die rolled once as the
/// fight opens).
FightScreen towerFightScreen(
  TowerRun run,
  TowerFloor floor,
  Map<String, Map<String, dynamic>> records, {
  void Function(int round)? onRound,
  void Function(bool won)? onFinished,
  TowerData? data,
  String? Function()? deathLine,
  ({String? packet, int coins})? Function()? winLoot,
}) {
  final spare = data == null ? null : towerOpeningDieOf(run, data);
  return FightScreen(
    enemyId: floor.enemyIds.first,
    enemy: records[floor.enemyIds.first]!,
    additionalEnemyIds: floor.enemyIds.skip(1).toList(),
    additionalEnemies: {
      for (final id in floor.enemyIds.skip(1)) id: records[id]!,
    },
    modifiers: floor.modifiersFor(run.professionId,
        raceId: run.raceId,
        unlocksOwned: run.unlocksOwned,
        openingDieFaces: spare?.faces ?? const [],
        openingDieAssignments: spare?.placed ?? const {},
        weather: towerFightWeatherOf(run, floor),
        condition: towerConditionOf(run, floor),
        conditionTold: towerConditionTold(run),
        autoFirstRoll: run.autoFirstRoll,
        mageMana: towerMageOpeningManaOf(run.mageMana, floor.floor),
        shortWardens: run.shortWardens,
        firstLegate: run.firstLegate,
        upperSlope: run.upperSlope,
        blowCap: towerBlowCapOf(floor.floor, on: run.blowCap),
        foeDiceRead: towerFoeDiceReadOf(floor.floor),
        foeRealDice: run.foeRealDice,
        armourMeter: run.armourMeter,
        // The calling's core; an Inker's or Tracker's sleeps in a gated
        // descent (towerCoreSleepsOf).
        carver: towerCoreAwakeOf(run),
        coreSleeps: towerCoreSleepsOf(run),
        kindlerSpells: run.rules >= towerKindlerSpellRules,
        decFixes: run.decFixes,
        wardRanks: run.wardRanks,
        presence: data == null || !run.presence
            ? 0
            : towerPresenceFor(run, towerHeroOf(run, data), floor.kind)),
    rival: towerFightIsRival(run),
    onRound: onRound,
    onFinished: onFinished,
    towerDeathLine: deathLine,
    towerWinLoot: winLoot,
  );
}

/// Plays [run]'s floor and says how it ended; null when it was not fought (a
/// foe missing from the tables, or Back before the first roll). There is no
/// retreat in the Tower: once begun, a fight is won or lost.
Future<TowerFightResult?> towerFightFor(
    Ref ref, BuildContext context, TowerRun run, TowerData data) async {
  await ref.read(gameDbProvider(enemiesSchema).notifier).whenLoaded();
  final enemies =
      ref.read(localizedDbProvider(enemiesSchema)).value ?? const {};
  final floor = towerFloorOf(run, data);
  final records = <String, Map<String, dynamic>>{
    for (final id in floor.enemyIds)
      if (enemies[id] case final Map<String, dynamic> record)
        id: towerEnemyRecord(id, record),
  };
  // A floor may hold the same foe twice (two Harbour Rats): the records are
  // by id, so it is the distinct foes that must all be found (v1.914, QA's
  // blocker: a repeat read as a missing foe and the fight never began).
  // FightScreen spawns one foe per id in additionalEnemyIds, repeats too.
  if (records.length != floor.enemyIds.toSet().length || !context.mounted) {
    return null;
  }
  final fight = TowerFightSession(run, data);
  // The pre-battle screen open: saved, so that leaving the app and coming
  // back opens it again (TowerRun.fightOpen). The run as it was comes back
  // on Back before the first roll; the fight's result replaces it after.
  if (!run.fightOpen) {
    await ref
        .read(towerProvider.notifier)
        .setRun(run.copyWith(fightOpen: true));
    if (!context.mounted) return null;
  }
  ref.read(combatActiveProvider.notifier).state = true;
  // The floor's dice, seeded (towerFightSeedOf): a fight started again after
  // the app closed rolls the same.
  ref.read(fightSeedProvider.notifier).state = towerFightSeedOf(run);
  // The death moment's line, known once the fight's loss is saved.
  String? deathKey;
  // What the win shows: the packet that opens next and the coins paid.
  ({String? packet, int coins})? winLoot;
  final won = await Navigator.of(context).push<bool>(MaterialPageRoute(
    builder: (_) {
      final screen = fight.wrap(towerFightScreen(
        run,
        floor,
        records,
        data: data,
        onRound: (round) {
          fight.onRound(round);
          // Begun: from here the fight is won or lost, even if the app closes.
          if (round == 1) ref.read(towerProvider.notifier).beginFight();
        },
        // Over: the run as the fight left it, saved before its last screen
        // closes (an app closed there keeps the win, or the killer). The
        // floor screen sets the same run when the fight pops.
        onFinished: (won) {
          final over = fight.after(run,
              won: won, rounds: fight.rounds > 0 ? fight.rounds : null);
          if (won) {
            final pouches = towerPouchesOf(over, data);
            winLoot = (
              packet:
                  pouches.isEmpty ? null : towerPacketAssetOf(pouches.first),
              coins: over.coins > run.coins ? over.coins - run.coins : 0,
            );
          }
          if (!won && over.killer != null) {
            deathKey = towerDeathLineKeyOf(over.killer!, run.seed,
                descent: run.isDescent);
          }
          ref.read(towerProvider.notifier).fightOver(over);
        },
        deathLine: () => deathKey,
        winLoot: () => winLoot,
      ));
      // The Tower's fights wear the Tower: a warden's or a boss's floor its
      // own picture, the others their band's, the hall's stone under the dice
      // and the floor named in the ground line (looks only).
      // In the Tower's ink look (v1.1006): its dark theme and square buttons.
      return TowerNight(
        floor: run.floor,
        frames: false,
        // The simple pages draw their own weather, stopped at the die strip.
        sky: true,
        snow: !simpleFightPage,
        // The new pages draw the storm between their scene and their words.
        skyOverlay: !simpleFightPage,
        skyBottom: simpleFightPage ? simpleStripHeightOf(context) : 0,
        drift: false,
        child: FightPlateOverride(
            asset: run.isDescent
                ? simpleFightPlate(floor: run.floor, descent: true) ??
                    descentPlate(run.floor)
                : simpleFightPlate(floor: run.floor, descent: false) ??
                    towerFloorPlate(run.floor) ??
                    towerBackdropAsset(towerPlateBandOf(run.floor)),
            boardStage: FightStage.hall,
            floor: run.floor,
            child: screen),
      );
    },
  ));
  ref.read(combatActiveProvider.notifier).state = false;
  ref.read(fightSeedProvider.notifier).state = null;
  // Back before the first roll pops null: the floor was not fought (a
  // marker set all the same is taken back: the run as it was).
  if (won == null) {
    await ref
        .read(towerProvider.notifier)
        .setRun(run.copyWith(fightOpen: false));
    return null;
  }
  return TowerFightResult(
      won: won,
      healthLeft: fight.healthLeft,
      potionsLeft: fight.potionsLeft,
      antidotesLeft: fight.antidotesLeft,
      rounds: fight.rounds > 0 ? fight.rounds : null,
      recap: fight.recap);
}
