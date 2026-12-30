// What a sworn climb is and does, for the guard of the saves made before
// rules 38 (qa_old_oath_save_test.dart): written with them on 2.10.559.
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

/// [run]'s dice, health and price at its clan's stall, and its floor's fight
/// as the simulator plays it on the floor's own draws.
Map<String, Object?> swornFactsOf(TowerRun run, TowerData data) {
  final hero = towerHeroOf(run, data);
  final fighter = towerHeroOf(run, data);
  final fight = towerBotFight(
      run: run,
      floor: towerFloorOf(run, data),
      hero: fighter,
      data: data,
      random: towerRandom(run.seed, run.floor, TowerStream.fight));
  return {
    'clan': run.mainClanId,
    'dice': hero.ownedDice.keys.toList()..sort(),
    'die': hero.diceId,
    'maxHealth': hero.maxHealth,
    'boonPrice': towerStockPriceOf(run, TowerStockKind.boon, run.mainClanId),
    'fight': [fight.won, fight.rounds, fighter.currentHealth],
  };
}
