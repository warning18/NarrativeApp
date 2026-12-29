// What a Tower floor does to its fight, for the floor-arrival pop-in (UX's
// docs/proposals/tower-floor-arrival.md, the user's go of 4 December 2026):
// one ordered list, so the pop-in and the floor's tags never drift apart.
// Read-only; it changes no rule.

import '../../combat/battlefield_condition.dart';
import '../../combat/enemy_affix.dart';
import 'tower_condition.dart' show towerConditionOf;
import 'tower_descent.dart' show towerFloorEmptiedOf;
import 'tower_doors.dart' show towerDoorEliteOf;
import 'tower_hero.dart';
import 'tower_rules4.dart' show towerHexedOf;
import 'tower_run.dart';
import 'tower_tables.dart';
import 'tower_weather.dart' show towerFightWeatherOf;

/// What kind of effect a row is (its glyph).
enum TowerFloorEffectKind {
  boss,
  warden,
  ambush,
  elite,
  hex,
  affix,
  weather,
  storm,

  /// Rules 29's battlefield condition, told before the fight: an Ambush, the
  /// Dark, the High Ground, a Shrine, close quarters (tower_condition.dart).
  /// Not [ambush], which skips the bonfire.
  condition,
  heat,
}

/// One row of the floor-arrival pop-in: its kind, a short title and one
/// sentence (string keys; [args] fill their placeholders, e.g. {n} the
/// floor, {name} the storm), and whether it is a danger (red).
class TowerFloorEffect {
  const TowerFloorEffect({
    required this.kind,
    required this.nameKey,
    required this.lineKey,
    required this.red,
    this.args = const {},
    String? id,
  }) : _id = id;

  final String? _id;

  /// A stable id a page keys its chip on (2.10.522, the fight page's
  /// chips): the kind's name, with what tells two apart: `elite_pack`,
  /// `affix_NAME`, `condition_NAME`, `heat_KEY`.
  String get id => _id ?? kind.name;

  final TowerFloorEffectKind kind;
  final String nameKey;
  final String lineKey;
  final bool red;

  /// The placeholders' values ('n': the floor; 'name': the storm's name key,
  /// to translate before filling).
  final Map<String, String> args;

  @override
  bool operator ==(Object other) =>
      other is TowerFloorEffect &&
      other.kind == kind &&
      other.nameKey == nameKey &&
      other.lineKey == lineKey &&
      other.red == red;

  @override
  int get hashCode => Object.hash(kind, nameKey, lineKey, red);
}

/// The ambush's and the Elite's words, and a Warden's and a hex's sentence
/// (new keys, English and French drafts; Narrative rewords).
const String towerArrivalAmbushKey = 'tower_arrival_ambush';
const String towerArrivalAmbushLineKey = 'tower_arrival_ambush_line';
const String towerArrivalEliteLineKey = 'tower_arrival_elite_line';
const String towerArrivalElitePlainLineKey = 'tower_arrival_elite_plain_line';
const String towerArrivalWardenLineKey = 'tower_arrival_warden_line';
const String towerArrivalHexLineKey = 'tower_arrival_hex_line';

/// What the floor [run] fights next does to its fight, in the pop-in's
/// order: a boss or a warden, an ambush, an Elite, a hex, each affix, the
/// weather, a certain storm, then each Heat curse in force. Empty on a
/// plain floor (the pop-in is then a short banner).
List<TowerFloorEffect> towerFloorEffectsOf(TowerRun run, TowerData data) {
  final floor = towerFloorOf(run, data);
  final weather = towerFightWeatherOf(run, floor);
  // A descent names its depth and its own gate, not the Tower floor it
  // fights as (#1778).
  final descent = run.isDescent;
  final n = {'n': '${descent ? run.floor : floor.floor}'};
  return [
    if (floor.kind == TowerFloorKind.boss)
      TowerFloorEffect(
          kind: TowerFloorEffectKind.boss,
          nameKey: descent ? 'descent_floor_boss' : 'tower_floor_boss',
          lineKey: descent
              ? 'descent_boss_line_${run.floor}'
              : 'tower_boss_line_${floor.floor}',
          red: true,
          args: n),
    if (floor.kind == TowerFloorKind.warden)
      TowerFloorEffect(
          kind: TowerFloorEffectKind.warden,
          nameKey: descent ? 'descent_floor_warden' : 'tower_floor_warden',
          lineKey: descent
              ? (run.floor == 18
                  ? 'descent_boss_line_18'
                  : 'descent_arrival_warden_line')
              : towerArrivalWardenLineKey,
          red: true,
          args: n),
    if (floor.ambush)
      const TowerFloorEffect(
          kind: TowerFloorEffectKind.ambush,
          nameKey: towerArrivalAmbushKey,
          lineKey: towerArrivalAmbushLineKey,
          red: true),
    if (floor.elite || floor.elitePack)
      TowerFloorEffect(
          kind: TowerFloorEffectKind.elite,
          // A pack whose foes are all Elites has its own words (QA: the
          // fight page had none for it).
          id: floor.elitePack && !floor.elite ? 'elite_pack' : null,
          nameKey: floor.elitePack && !floor.elite
              ? 'tower_floor_elite_pack'
              : 'tower_floor_elite',
          // No word of a chest where none is dealt (#1792); an Elite door's
          // waits for the next one.
          lineKey: towerDoorEliteOf(run) ||
                  (towerLootFloorOf(run.rules, run.floor) &&
                      !towerFloorEmptiedOf(run))
              ? towerArrivalEliteLineKey
              : towerArrivalElitePlainLineKey,
          red: true),
    if (towerHexedOf(run))
      const TowerFloorEffect(
          kind: TowerFloorEffectKind.hex,
          nameKey: 'tower_hex_tag',
          lineKey: towerArrivalHexLineKey,
          red: true),
    for (final affix in floor.affixes)
      TowerFloorEffect(
          kind: TowerFloorEffectKind.affix,
          id: 'affix_${affix.name}',
          nameKey: affixLabelKey(affix),
          lineKey: affixDescriptionKey(affix),
          red: true),
    if (weather?.effects.effectKey case final effect?)
      TowerFloorEffect(
          kind: TowerFloorEffectKind.weather,
          nameKey: 'weather_${weather!.sky.kind.name}',
          lineKey: effect,
          args: weather.effects.effectArgs,
          red: false),
    if (weather != null && weather.stormCertain)
      TowerFloorEffect(
          kind: TowerFloorEffectKind.storm,
          nameKey: 'anomaly_${weather.anomaly!.anomaly.id}',
          lineKey: 'anomaly_omen_storm',
          red: true,
          args: {'name': 'anomaly_${weather.anomaly!.anomaly.id}'}),
    if (!floor.ambush)
      if (towerConditionOf(run, floor) case final condition?)
        TowerFloorEffect(
            kind: TowerFloorEffectKind.condition,
            id: 'condition_${condition.name}',
            nameKey: conditionLabelKey(condition),
            lineKey: conditionDescriptionKey(condition),
            red: condition == BattlefieldCondition.ambush ||
                condition == BattlefieldCondition.dark),
    for (final level in towerHeatCursesOf(run.heat))
      TowerFloorEffect(
          kind: TowerFloorEffectKind.heat,
          id: 'heat_${level.nameKey}',
          nameKey: level.nameKey,
          lineKey: level.lineKey,
          red: false),
  ];
}
