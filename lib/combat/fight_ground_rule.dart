// The ground a fight is fought on (v1.884, round 4 item 1): its stage and
// the context rule it plays, from the place the story stands at. The fight
// screen and the playthrough simulator both call [fightGroundAt]; before
// it, the screen held these steps in two private helpers and the simulator
// played every fight on the Tide.
import '../data/geography.dart';
import 'combat_engine.dart' show isBossEnemy, zoneBossEnemyIds;
import 'context_rules.dart';
import 'encounter.dart' show EncounterModifiers;
import 'field_anomaly.dart';

/// The stage a fight at [placeId] is drawn on: [forcedStage] when the
/// scene names one; else the stage the place names (a hall for a prison or
/// a crypt); else a town's streets; else the pattern of the land's biome;
/// else open country, one of whose faces the place picks and keeps.
FightStage fightStageAt(
  Geography geography,
  String? placeId, {
  FightStage? forcedStage,
}) {
  if (forcedStage != null) return forcedStage;
  final named = fightStageFromName(geography.placeStageNameOf(placeId));
  if (named != null) return named;
  return poolStageOf(
    fightStageOf(
      geography.biomeOf(placeId)?.pattern,
      town: guardedPlaceKinds.contains(geography.locationOf(placeId)?.kind),
    ),
    placeId,
  );
}

/// Whether a fight against [enemies] is a boss's: a zone boss's
/// ([zoneBoss]), or any foe a boss.
bool isBossFight(
  Iterable<MapEntry<String, Map<String, dynamic>>> enemies, {
  bool zoneBoss = false,
}) =>
    zoneBoss ||
    enemies.any(
      (e) => isBossEnemy(e.key, e.value) || zoneBossEnemyIds.contains(e.key),
    );

/// The ground of a fight at [placeId]: its stage ([fightStageAt]) and its
/// context rule (the watch in a city, a holy place's ground, the stage's
/// own, the Tide where none applies or a boss is fought).
({FightStage stage, ContextRule rule}) fightGroundAt(
  Geography geography,
  String? placeId, {
  FightStage? forcedStage,
  bool bossFight = false,
}) {
  final stage = fightStageAt(geography, placeId, forcedStage: forcedStage);
  return (
    stage: stage,
    rule: contextRuleFor(
      stage: stage,
      bossFight: bossFight,
      // The settlement's kind, not the place's own: a district has none
      // and a building has its own (a tavern), so asking the place itself
      // never found a town (v1.891).
      city: guardedPlaceKinds.contains(geography.locationOf(placeId)?.kind),
      holy: geography.tagsOf(placeId).contains('holy'),
    ),
  );
}

/// The place a fight happens in, for its background (v1.921): the
/// launcher's own ([EncounterModifiers.placeId]: an expedition's zone, a
/// land crossing's arrival), else [storyPlace], where the story stands;
/// none in the Tower, which is its own place. No rule reads it: the stage
/// is [fightStageAt]'s.
String? fightPlaceOf(EncounterModifiers modifiers, String? storyPlace) =>
    modifiers.tower ? null : modifiers.placeId ?? storyPlace;

/// Whether a fight rolls its anomaly (rollFieldAnomaly) from where the story
/// stands: its stage, the day's sky, the place's danger and tags. Not a test
/// fight, nor one whose circumstances the story set itself (a forced
/// condition: the ambush of a sneak gone wrong), nor a Tower floor: the
/// Tower is its own place, and the story's ground and sky never reach it
/// (the headless Tower fight, towerBotFight, rolls none either). A forced
/// anomaly ([EncounterModifiers.forcedAnomaly]) is met in every fight all
/// the same; a Tower-only roll, when the Tower has one, is the Tower's own
/// and comes before this.
bool rollsStoryAnomaly(EncounterModifiers modifiers) =>
    !modifiers.isTest && !modifiers.tower && modifiers.forcedCondition == null;

/// Whether a fight with [m] reads where the story stands (its place's
/// ground, light, holder, rule and anomalies): never a Tower fight, which
/// depends only on the Tower (the bot plays it with no place).
bool readsStoryPlace(EncounterModifiers m) => !m.tower;

/// The context rule a fight with [m] plays: the Tide in the Tower (as the
/// bot plays it) or while the place rules wait on the feature ladder
/// ([placeRulesOpen] false); else the place's ([placeRule]).
ContextRule fightContextRuleFor(
  EncounterModifiers m, {
  required bool placeRulesOpen,
  required ContextRule Function() placeRule,
}) =>
    m.tower || !placeRulesOpen ? ContextRule.tide : placeRule();
