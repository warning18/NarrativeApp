// Plays the fight of a Tower floor (v1.850): the fight screen of the story's
// fights, under the Tower hero's own session (TowerFightSession, Core's
// v1.849: it never reads or writes the story save), with the floor's foes and
// settings. What it says goes back to the run through towerAfterFight.
import '../../data/tower/tower_oaths.dart' show towerOathTermsOf;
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
import '../../data/tower/tower_presence.dart' show towerPresenceFor;
import '../../data/tower/tower_goblin_offers.dart' show towerGoblinKitOf;
import '../../data/tower/tower_rare_cards.dart' show towerOpeningDieOf;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_stun_rule.dart';
import '../../data/tower/tower_tables.dart'
    show towerEnemyRecord, towerKindlerSpellRules;
import '../../data/tower/tower_condition.dart';
import '../../data/tower/tower_weather.dart' show towerFightWeatherOf;
import '../../gamedata/db_schema.dart';
import '../../providers/game_db_providers.dart';
import '../../providers/combat_active_provider.dart';
import '../../providers/tower_fight_session.dart';
import '../fight_screen.dart';
import '../../widgets/fight_plates.dart'
    show FightPlateImages, FightPlateOverride;
import '../../widgets/tower_transition.dart';
import '../../widgets/tower_brutal_plates.dart' show towerIsWardenFloor;
import 'tower_backdrop.dart'
    show descentPlate, towerBackdropAsset, towerFloorPlate, towerPlateBandOf;
import 'tower_look.dart' show TowerNight;
import 'tower_die_pick.dart' show TowerDiePickSheet, towerDieChoicesOf;
import 'tower_packet.dart'
    show TowerPacketFrame, towerPacketAssetOf, towerPacketIsBetter;
import '../../data/tower/tower_pouch.dart' show towerPouchesOf;
import 'tower_providers.dart';
import '../../data/tower/tower_dice.dart' show towerRepickDie;
import '../../l10n/app_strings.dart' show tr;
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
  VoidCallback? onFirstRoll,
  bool reopened = false,
  Widget Function(BuildContext context, double maxHeight, VoidCallback close)?
      dieSheet,
  void Function(bool won)? onFinished,
  TowerData? data,
  String? Function()? deathLine,
  ({List<String> packets, int coins})? Function()? winLoot,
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
        rankFloor: run.rankFloor,
        // The stun rule and its counterweight (tower_stun_rule.dart).
        stunRule: run.stunRule,
        // The oath's gain and cost (rules 38, tower_oaths.dart).
        oath: towerOathTermsOf(run, floor: floor.floor),
        foeHealthTimes: towerStunFoeHealthOf(run),
        // The goblin's hammer, carried from the climb's last fight (rules 39).
        peopleGoblinUses: run.goblinUses,
        goblinMachine: run.goblinMachine,
        goblinParts: run.goblinParts,
        goblinKit: towerGoblinKitOf(run),
        goblinCoins: run.coins,
        peopleTrollNight: run.trollNight,
        peopleVoidkinDebt: run.voidkinDebt,
        presence: data == null || !run.presence
            ? 0
            : towerPresenceFor(run, towerHeroOf(run, data), floor.kind)),
    rival: towerFightIsRival(run),
    onRound: onRound,
    onFirstRoll: onFirstRoll,
    reopened: reopened,
    dieSheet: dieSheet,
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
  var fight = TowerFightSession(run, data);
  // An ambush floor comes straight here (no fire): its pictures decode while
  // its banner plays (2.10.523).
  precacheFightFigures(
          raceId: run.raceId,
          callingId: run.professionId,
          enemyIds: floor.enemyIds)
      .ignore();
  // The die picked again on the fight page before its first roll (2.10.522):
  // the same fight opened again in place on the new die (towerRepickDie).
  final opened = ValueNotifier<int>(0);
  // The pre-battle screen open: saved, so that leaving the app and coming
  // back opens it again (TowerRun.fightOpen). The run as it was comes back
  // on Back before the first roll; the fight's result replaces it after.
  // The death moment's line, known once the fight's loss is saved.
  String? deathKey;
  // What the win shows: the sealed packets the next page offers, and the coins.
  ({List<String> packets, int coins})? winLoot;
  Future<void> repick(String dieId) async {
    final next = towerRepickDie(run, data, dieId);
    if (identical(next, run)) return;
    await ref
        .read(towerProvider.notifier)
        .setRun(next.copyWith(fightOpen: true));
    run = next;
    fight = TowerFightSession(run, data);
    opened.value++;
  }

  // The fight's own plate (its far floor is walked along once it is won).
  final plate = run.isDescent
      ? simpleFightPlate(floor: run.floor, descent: true) ??
          descentPlate(run.floor)
      : simpleFightPlate(floor: run.floor, descent: false) ??
          towerFloorPlate(run.floor) ??
          towerBackdropAsset(towerPlateBandOf(run.floor));
  // A giant's page keeps its own entrance and leaves by a fade.
  final giant = floor.enemyIds.isNotEmpty &&
      colossusPageOf(floor.enemyIds.first,
              tower: true,
              foes: floor.enemyIds.length,
              floor: run.isDescent ? 0 : run.floor) !=
          null;
  bool? wonNow;
  // The climb: the dark comes down over the floor page (up in the Descent),
  // then the fight opens from it (tower_transition.dart).
  // Its picture decodes while the dark comes down (a slow one waits 0.4 s
  // more at most; not at all when the steps are off, as in tests).
  final decoded = towerTransitionsOff ? null : FightPlateImages.ready(plate);
  // Back does nothing while the dark comes down (the floor page reads it):
  // the page stays, and the fight opens over it.
  towerClimbing.value = true;
  late final VoidCallback lift;
  try {
    lift = await towerClimb(context, descent: run.isDescent);
    if (decoded != null) {
      await decoded.timeout(const Duration(milliseconds: 400),
          onTimeout: () {});
    }
    if (!context.mounted) {
      lift();
      return null;
    }
    // Only now, the fight about to open, is it one (nothing to undo if the
    // page went during the dark): saved as open, so leaving the app and
    // coming back opens it again (TowerRun.fightOpen); the run as it was
    // comes back on Back before the first roll.
    if (!run.fightOpen) {
      await ref
          .read(towerProvider.notifier)
          .setRun(run.copyWith(fightOpen: true));
      if (!context.mounted) {
        lift();
        return null;
      }
    }
    ref.read(combatActiveProvider.notifier).state = true;
    // The floor's dice, seeded (towerFightSeedOf): a fight started again
    // after the app closed rolls the same.
    ref.read(fightSeedProvider.notifier).state = towerFightSeedOf(run);
  } finally {
    towerClimbing.value = false;
  }
  final route = TowerFightRoute<bool>(
    plate: plate,
    // A guardian's floor: the plate's darker tone goes with the walk.
    veil: !giant && towerIsWardenFloor(floor.floor),
    giant: giant,
    walkOn: () => wonNow ?? false,
    // The dark goes once the fight's page stands over it.
    onOpen: lift,
    builder: (_) => ValueListenableBuilder<int>(
        valueListenable: opened,
        builder: (context, times, _) {
          final screen = fight.wrap(towerFightScreen(
            run,
            floor,
            records,
            data: data,
            reopened: times > 0,
            dieSheet: (context, maxHeight, close) => Consumer(
                builder: (context, ref, _) => TowerDiePickSheet(
                    title: tr(ref, 'tower_die_pick_title'),
                    dice: towerDieChoicesOf(ref, run, data),
                    current: towerHeroOf(run, data).diceId,
                    maxHeight: maxHeight,
                    onPick: (id) {
                      close();
                      repick(id);
                    })),
            onRound: fight.onRound,
            // Begun at the first roll (or an ambush's first blow): from here the
            // fight is won or lost, even if the app closes. Before it, Back
            // leaves the page and nothing is spent (towerLeaveFight).
            onFirstRoll: () => ref.read(towerProvider.notifier).beginFight(),
            // Over: the run as the fight left it, saved before its last screen
            // closes (an app closed there keeps the win, or the killer). The
            // floor screen sets the same run when the fight pops.
            onFinished: (won) {
              wonNow = won;
              final over = fight.after(run,
                  won: won, rounds: fight.rounds > 0 ? fight.rounds : null);
              if (won) {
                winLoot = (
                  packets: [
                    for (final p in towerPouchesOf(over, data))
                      towerPacketAssetOf(p, TowerPacketFrame.closed,
                          towerPacketIsBetter(over, p))
                  ],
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
            key: ValueKey('fight_opened_$times'),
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
                asset: plate,
                boardStage: FightStage.hall,
                floor: run.floor,
                child: screen),
          );
        }),
  );
  final result = await Navigator.of(context).push<bool>(route);
  opened.dispose();
  ref.read(combatActiveProvider.notifier).state = false;
  ref.read(fightSeedProvider.notifier).state = null;
  // Back before the first roll pops null: the floor was not fought (a
  // marker set all the same is taken back: the run as it was).
  if (result == null) {
    await ref.read(towerProvider.notifier).setRun(towerLeaveFight(run));
    return null;
  }
  return TowerFightResult(
      won: result,
      healthLeft: fight.healthLeft,
      potionsLeft: fight.potionsLeft,
      antidotesLeft: fight.antidotesLeft,
      rounds: fight.rounds > 0 ? fight.rounds : null,
      recap: fight.recap,
      goblinUses: fight.people.goblinUses,
      goblinParts: fight.people.goblinParts,
      goblinSpent: fight.people.goblinSpent,
      trollNight: fight.people.trollNight,
      voidkinDebt: fight.people.voidkinDebt);
}
