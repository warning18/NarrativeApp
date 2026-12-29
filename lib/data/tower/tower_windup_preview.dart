// What a floor's landing can warn of before the fight (UX's "clear numbers
// and danger", v2.10.144): each foe's wind-up, the blow it releases, at the
// floor's own scale. Read-only; it changes no rule.

import '../../combat/combat_engine.dart';
import '../../combat/fight_numbers.dart';
import '../../combat/foe_die.dart';
import 'tower_hero.dart';
import 'tower_run.dart';
import 'tower_weather.dart' show towerFightWeatherOf;

/// For each foe of the floor [run] fights next (TowerFloor.enemyIds'
/// order): the blow its wind-up releases (its die's Windup face, the
/// foe_die.dart odds at full health), at the floor's scale as the fight
/// builds it: the hero's level, the chapter's curve with the floor's extra
/// and its weather, the floor's damage factor, an Elite, a pack. A squad's
/// roles and the fight's goal, set as the fight opens, are not in it. Null
/// for a foe whose die has no Windup face (or missing from the tables).
List<int?> towerFoeWindUpOf(TowerRun run, TowerData data) {
  final floor = towerFloorOf(run, data);
  final hero = towerHeroOf(run, data);
  final modifiers = floor.modifiersFor(
    run.professionId,
    raceId: run.raceId,
    unlocksOwned: run.unlocksOwned,
    weather: towerFightWeatherOf(run, floor),
  );
  final pack = packStatMultipliers[floor.enemyIds.length] ?? 1.0;
  return [
    for (var i = 0; i < floor.enemyIds.length; i++)
      () {
        final id = floor.enemyIds[i];
        final raw = data.enemies[id];
        if (raw is! Map<String, dynamic>) return null;
        final curve = difficultyCurveFor(
          chapter: floor.chapter,
          zoneMultiplier: modifiers.difficultyMultiplier,
          isBoss: isBossEnemy(id, raw),
        );
        var damage =
            (scaledDamage((raw['damage'] as num?)?.toInt() ?? 0, hero.level) *
                    curve.damage *
                    modifiers.damageMultiplier *
                    pack)
                .round();
        final elite = floor.elitePack || (i == 0 && floor.elite);
        if (elite) damage = (damage * eliteStatMultiplier).round();
        final faces = enemyDieFacesOf(
          {...raw, 'damage': damage},
          data.skills,
          healthPercent: 100,
        );
        final windUps = [
          for (final f in faces)
            if (f.category == MoveCategory.charge) f.damage,
        ];
        return windUps.isEmpty ? null : windUps.reduce((a, b) => a > b ? a : b);
      }(),
  ];
}
