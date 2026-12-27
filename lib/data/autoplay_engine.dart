import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../combat/combat_engine.dart';
import '../combat/dice_faces.dart';
import '../combat/face_smithing.dart';
import '../models/ally_state.dart'
    show equipmentBonusFor, equipmentScalingBonusFor;
import '../models/story_node.dart';
import 'ability_check.dart' show abilityModifierFor;
import 'autoplay_build.dart';
import 'camp_state.dart' show harborHouseId;
import 'harbour.dart' show harbourAwaited;
import 'journey_rules.dart' show watchesPerDay;
import 'land_crossing.dart';
import 'item_origin_here.dart';
import 'materials.dart' show materialCountsOf;
import '../providers/chapter_loop_provider.dart' show reachedChapterProvider;
import '../providers/clans_provider.dart' show loadClanData;
import '../providers/geography_provider.dart' show loadGeography;
import '../gamedata/db_schema.dart'
    show
        companionsSchema,
        housesSchema,
        landEventsSchema,
        landRoutesSchema,
        shopsSchema;
import '../providers/offers_provider.dart' show loadOfferTables;
import 'clan_crisis.dart' show mainClanOf;
import 'factions.dart' show alliesOf;
import 'offers.dart' show preferredSuitor;
import '../providers/game_db_providers.dart' show gameDbRepositoryProvider;
import '../providers/player_session_provider.dart';
import '../providers/politics_provider.dart';
import '../providers/story_providers.dart';
import '../providers/training_provider.dart';
import 'chapter_loop.dart';
import 'chapter_spine.dart';
import 'politics_events.dart'
    show
        ChoiceGate,
        CoastWorld,
        choicePoliticsGate,
        choicePoliticsKey,
        enterPoliticsKey;
import 'story_repository.dart';
import 'zone_gating.dart';
import 'road_hazards.dart' show meetRoadHazard;
import 'camp_rolls.dart' show banishLengths;
import 'training.dart'
    show StatPickOffer, TrainingPath, statPickFor, statPickPriority;

/// How an [autoplayToNode] or [autoplayToChapter] run ended.
enum AutoplayStatus {
  reachedTarget,
  alreadyThere,
  noPathFound,
  stuckInCombat,
  stepCapReached,
}

/// Which choice [autoplayToChapter] favors at each branch point, mirroring
/// `playthrough_simulator_screen.dart`'s [SimStrategy] — that screen only
/// ever plays out an isolated, throwaway copy of gold/alignment/flags for
/// statistics, though, never the real session, so its logic can't be reused
/// directly here.
enum AutoplayStrategy { random, favorGood, favorEvil, maximizeGold }

/// What a "Play to chapter" walk did, for its report (the simulator
/// screen's summary): the choices taken, in order, the fights and the
/// banners (clan offers) taken. Only the walk that is kept counts: an
/// attempt undone starts it afresh.
class AutoplayLog {
  final List<({String nodeId, String text})> choices = [];
  final List<({String enemyId, String name, bool won, bool forced})> fights =
      [];
  final List<({int chapter, String factionId, String gift})> banners = [];

  void clear() {
    choices.clear();
    fights.clear();
    banners.clear();
  }
}

class AutoplayResult {
  const AutoplayResult({
    required this.status,
    required this.stepsApplied,
    this.stuckEnemyName,
    this.attempts = 1,
    this.forcedWins = 0,
  });

  final AutoplayStatus status;

  /// How many choice-steps were actually applied before stopping — nonzero
  /// even on [AutoplayStatus.stuckInCombat], since everything earned before
  /// the fight it couldn't clear is still real, persisted progress.
  final int stepsApplied;

  /// Set only for [AutoplayStatus.stuckInCombat] — the enemy the simulated
  /// player couldn't beat after every retry.
  final String? stuckEnemyName;

  /// How many full attempts [autoplayToChapter] made: a failed attempt is
  /// undone and the walk starts again from where it began.
  final int attempts;

  /// Fights the last, forced attempt could not win and pushed through
  /// anyway (see [autoplayToChapter]).
  final int forcedWins;

  AutoplayResult _withAttempts(int attempts) => AutoplayResult(
    status: status,
    stepsApplied: stepsApplied,
    stuckEnemyName: stuckEnemyName,
    attempts: attempts,
    forcedWins: forcedWins,
  );
}

/// The shortest forward path of (nodeId the choice starts from, the choice
/// itself) hops from [fromNodeId] to [toNodeId], following every non-ending
/// choice edge in the whole graph — unlike the map's own layout BFS
/// (`chapter_grid_layout.dart`), this isn't restricted to same-chapter
/// edges, since autoplay needs to be able to cross chapter boundaries.
/// Returns null if [toNodeId] isn't reachable going forward from here (the
/// player may already be past it, or it may be genuinely unreachable).
List<MapEntry<String, StoryChoice>>? _findChoicePath(
  StoryData story, {
  required String fromNodeId,
  required String toNodeId,
}) {
  if (fromNodeId == toNodeId) return const [];
  final cameFrom = <String, MapEntry<String, StoryChoice>>{};
  final visited = <String>{fromNodeId};
  final queue = Queue<String>()..add(fromNodeId);
  while (queue.isNotEmpty) {
    final current = queue.removeFirst();
    final node = story.nodeFor(current);
    if (node == null) continue;
    for (final choice in node.choices) {
      if (choice.isEnding) continue;
      final nextId = choice.nextId;
      if (!story.nodes.containsKey(nextId) || visited.contains(nextId)) {
        continue;
      }
      visited.add(nextId);
      cameFrom[nextId] = MapEntry(current, choice);
      if (nextId == toNodeId) {
        final path = <MapEntry<String, StoryChoice>>[];
        var id = toNodeId;
        while (cameFrom.containsKey(id)) {
          final entry = cameFrom[id]!;
          path.add(MapEntry(entry.key, entry.value));
          id = entry.key;
        }
        return path.reversed.toList();
      }
      queue.add(nextId);
    }
  }
  return null;
}

/// Creates a character the moment autoplay walks through a
/// `opensCharacterCreation` choice (always node 0's "Choose who you
/// are..." today) — without this, the simulated session never gets a
/// race/profession/equipped die, and every subsequent fight is an
/// automatic, unwinnable loss (`_simulateFight` bails out immediately once
/// it finds no faces on a null equipped die), surfacing as "stuck" against
/// whichever enemy happens to be first on the path. Picks a random
/// race/profession, mirroring the live game's own "Randomize" convenience
/// on [RaceProfessionScreen] — this is a testing tool, not a place to make
/// a considered build choice. No-ops if the session somehow already has a
/// character (shouldn't happen in practice: this choice only exists at the
/// very first node, so autoplay can only ever walk through it once, at the
/// very start of a fresh session).
Future<void> _maybeCreateCharacter(
  WidgetRef ref, {
  required Map<String, dynamic> races,
  required Map<String, dynamic> professions,
  Random? random,
  String? raceId,
  String? professionId,
  int? runSeed,
}) async {
  final session = ref.read(playerSessionProvider);
  if (session.raceId.isNotEmpty && session.professionId.isNotEmpty) return;
  if (races.isEmpty || professions.isEmpty) return;
  random ??= Random();
  final raceIds = races.keys.toList();
  final professionIds = professions.keys.toList();
  // The simulator screen's pickers, else random as the live "Randomize".
  raceId = races.containsKey(raceId)
      ? raceId!
      : raceIds[random.nextInt(raceIds.length)];
  professionId = professions.containsKey(professionId)
      ? professionId!
      : professionIds[random.nextInt(professionIds.length)];
  await ref
      .read(playerSessionProvider.notifier)
      .startNewGame(
        raceId: raceId,
        race: races[raceId] as Map<String, dynamic>,
        professionId: professionId,
        profession: professions[professionId] as Map<String, dynamic>,
      );
  // A seeded walk keeps its character's own seed too (startNewGame draws
  // one at random): the same seed, the same run, offers included.
  if (runSeed != null) {
    final notifier = ref.read(playerSessionProvider.notifier);
    await notifier.loadSession(
      ref.read(playerSessionProvider).copyWith(runSeed: runSeed),
    );
  }
}

/// Plays out one simulated fight against [enemy] for the player alone (an
/// active ally's presence doesn't change this — a testing-tool
/// simplification, not something a real fight would do), using the exact
/// same combat_engine.dart functions and scaling a live fight uses: the
/// player's equipped die, one rolled face per turn (no reroll-up-to-3 —
/// another deliberate simplification, since autoplay isn't trying to model
/// optimal play), and the enemy's own skill moves. Returns true and applies
/// the real win rewards via [PlayerSessionNotifier.applyCombatResult] the
/// moment the player wins; returns false without touching session state at
/// all on a loss, so the caller can just retry — mirroring how a real lost
/// fight doesn't persist anything either (full-heal-on-loss is a no-op to
/// skip replicating here).
/// Before a chapter's main quest is taken from its camp ([fromNodeId]),
/// the chapter is explored the quick way: its expeditions (not its main
/// zone) are cleared with their rewards, and the places they find are
/// found. The live camp opens its main quest only once enough of the
/// chapter is done (see chapter_loop.dart); autoplay walks the story's own
/// edges, so it takes the main quest regardless, but leaves the session as
/// a player's would be.
Future<void> _exploreChapterBeforeMainQuest(
  WidgetRef ref, {
  required StoryData story,
  required String fromNodeId,
  required StoryChoice choice,
  required Map<String, dynamic> zones,
}) async {
  if (!choice.mainQuest || zones.isEmpty) return;
  final camp = story.nodeFor(fromNodeId)?.settlement;
  final chapter = camp?.chapter;
  if (camp == null || !camp.isCamp || chapter == null) return;
  final notifier = ref.read(playerSessionProvider.notifier);
  final found = <String>[];
  for (final entry in zones.entries) {
    final zone = entry.value;
    if (zone is! Map<String, dynamic> || zoneIsMain(zone)) continue;
    if (((zone['chapter'] as num?)?.toInt() ?? 1) != chapter) continue;
    await notifier.completeZone(
      entry.key,
      rewardGold: (zone['rewardGold'] as num?)?.toInt() ?? 0,
      rewardFlag: zone['rewardFlag']?.toString(),
      rewardMaterials: materialCountsOf(zone, 'rewardMaterials'),
    );
    found.addAll(zoneDiscoveries(zone).map(placeFoundFlag));
  }
  final held = ref.read(playerSessionProvider).flags;
  final missing = found.where((f) => !held.contains(f)).toSet().toList();
  if (missing.isNotEmpty) {
    await notifier.applyChoiceEffects(flagsToAdd: missing);
  }
}

/// One autoplay fight, player against [enemy] (already scaled: its
/// `damage` at the party's level, [enemyMaxHealth] its scaled health), the
/// way the fight screen plays the enemy's intents (see enemy_intent.dart):
/// a wind-up swings nothing and lands its blow the next turn unless the
/// player breaks it (then the enemy loses that turn), a guard soaks the
/// player's next hits until the enemy acts again, a rally raises its damage
/// (at most [maxRallyStacks] times), and a heal mends it, scaled the way
/// its health was. Ends when either side drops or after [maxTurns].
@visibleForTesting
({int playerHealth, int enemyHealth}) autoplayDuel({
  required List<Map<String, dynamic>> diceFaces,
  required Map<String, String> assignments,
  required Map<String, dynamic> skills,
  required int playerDamage,
  required int playerArmor,
  required int playerHealth,
  required int playerMaxHealth,
  required Map<String, dynamic> enemy,
  required int enemyMaxHealth,
  required Random random,
  int maxTurns = 60,
}) {
  var enemyHealth = enemyMaxHealth;
  final baseDamage = (enemy['damage'] as num?)?.toInt() ?? 0;
  final baseMaxHealth = (enemy['maxHealth'] as num?)?.toInt();
  var guard = 0;
  int? chargedBlow;
  var rallyPercent = 0;
  var rallies = 0;
  // A real fight can't run forever either (the player or the enemy always
  // eventually hits 0); this is just a safety valve against a pathological
  // stat combination stalemating the loop.
  for (var turn = 0; turn < maxTurns && diceFaces.isNotEmpty; turn++) {
    var face = rollDie(diceFaces, random);
    face = applyFaceAssignment(
      face,
      diceFaces[face.faceIndex],
      assignments[face.faceIndex.toString()],
    );
    final result = resolvePlayerFace(face, skills, playerDamage);
    final through = damageThroughGuard(result.damageDealt, guard);
    guard = through.guard;
    enemyHealth = max(0, enemyHealth - through.damage);
    playerHealth = min(playerMaxHealth, playerHealth + result.healingDone);
    if (enemyHealth <= 0) break;

    // The enemy's turn: a raised guard lasts until now.
    guard = 0;
    final held = chargedBlow;
    if (held != null) {
      chargedBlow = null;
      if (chargeBroken(
        damageThisRound: through.damage,
        maxHealth: enemyMaxHealth,
      )) {
        continue; // staggered: the blow never lands, the turn is lost
      }
      playerHealth = max(
        0,
        playerHealth - max(0, held - result.blockAmount - playerArmor),
      );
      if (playerHealth <= 0) break;
      continue;
    }
    final move = resolveEnemyMove(
      enemy: {...enemy, 'damage': baseDamage * (100 + rallyPercent) ~/ 100},
      skills: skills,
      enemyCurrentHealth: enemyHealth,
      enemyMaxHealth: enemyMaxHealth,
      random: random,
    );
    final heal = scaledEnemyHeal(
      move.healAmount,
      maxHealth: enemyMaxHealth,
      baseMaxHealth: baseMaxHealth,
    );
    switch (move.intent) {
      case EnemyIntent.charge:
        chargedBlow = move.damage;
      case EnemyIntent.guard:
        guard = move.guardAmount;
      case EnemyIntent.rally:
        if (rallies < maxRallyStacks) {
          rallies++;
          rallyPercent += move.rallyPercent;
        }
      case EnemyIntent.heal:
        enemyHealth = min(enemyMaxHealth, enemyHealth + heal);
      // A Hex, Silence or Curse works on the fight screen's dice; this
      // quick model rolls one die with no rerolls, so it costs the enemy
      // its turn and nothing else.
      case EnemyIntent.tamper:
        break;
      case EnemyIntent.attack:
        playerHealth = max(
          0,
          playerHealth - max(0, move.damage - result.blockAmount - playerArmor),
        );
        // An attack that also mends (Shadow Step) mends after the hit.
        enemyHealth = min(enemyMaxHealth, enemyHealth + heal);
    }
    if (playerHealth <= 0) break;
  }
  return (playerHealth: playerHealth, enemyHealth: enemyHealth);
}

/// Fights [enemy] up to [retries] times, stopping at the first win: the
/// retry rule of both autoplay walks. Whether it was won.
Future<bool> _fightWithRetries(
  int retries, {
  required WidgetRef ref,
  required String? enemyId,
  required Map<String, dynamic> enemy,
  required Map<String, dynamic> dice,
  required Map<String, dynamic> skills,
  required Map<String, dynamic> items,
  required Random random,
}) async {
  for (var attempt = 0; attempt < retries; attempt++) {
    if (await _simulateFight(
      ref: ref,
      enemyId: enemyId,
      enemy: enemy,
      dice: dice,
      skills: skills,
      items: items,
      random: random,
    )) {
      return true;
    }
  }
  return false;
}

/// The walk stops at [enemy], which beat every retry.
AutoplayResult _stuckAt(
  Map<String, dynamic> enemy,
  String? enemyId,
  int stepsApplied,
) => AutoplayResult(
  status: AutoplayStatus.stuckInCombat,
  stepsApplied: stepsApplied,
  stuckEnemyName: enemy['enemyName']?.toString() ?? enemyId,
);

Future<bool> _simulateFight({
  required WidgetRef ref,
  required String? enemyId,
  required Map<String, dynamic> enemy,
  required Map<String, dynamic> dice,
  required Map<String, dynamic> skills,
  required Map<String, dynamic> items,
  required Random random,
  bool forceWin = false,
}) async {
  final session = ref.read(playerSessionProvider);
  // The die as the Hammersmith left it (see face_smithing.dart).
  final diceFaces = smithedFaces(
    (dice[session.equippedDiceId]?['faces'] as List?)
            ?.cast<Map<String, dynamic>>() ??
        const <Map<String, dynamic>>[],
    session.diceUpgrades[session.equippedDiceId ?? ''],
  );
  if (diceFaces.isEmpty && !forceWin) return false;

  final playerScalingBonus = equipmentScalingBonusFor(
    session.equippedItemIds,
    items,
    strength: session.strength,
    dexterity: session.dexterity,
    constitution: session.constitution,
    intelligence: session.intelligence,
  );
  final playerDamage =
      session.baseDamage +
      equipmentBonusFor(session.equippedItemIds, items, 'attackDamage') +
      playerScalingBonus.damageBonus;
  final playerArmor =
      session.baseArmor +
      equipmentBonusFor(session.equippedItemIds, items, 'armor') +
      playerScalingBonus.armorBonus;
  final assignments = limitedFaceAssignments(
    diceFaces,
    session.diceSkillAssignments[session.equippedDiceId] ??
        const <String, String>{},
    skills,
  );

  final enemyMaxHealth = enemyScaledMaxHealth(
    (enemy['maxHealth'] as num?)?.toInt() ?? 1,
    session.level,
  );
  final enemyDamage = scaledDamage(
    (enemy['damage'] as num?)?.toInt() ?? 0,
    session.level,
  );
  final duel = autoplayDuel(
    diceFaces: diceFaces,
    assignments: assignments,
    skills: skills,
    playerDamage: playerDamage,
    playerArmor: playerArmor,
    playerHealth: session.currentHealth > 0
        ? session.currentHealth
        : session.maxHealth,
    playerMaxHealth: session.maxHealth,
    enemy: {...enemy, 'damage': enemyDamage},
    enemyMaxHealth: enemyMaxHealth,
    random: random,
  );
  var playerHealth = duel.playerHealth;
  final enemyHealth = duel.enemyHealth;
  if (playerHealth <= 0 || enemyHealth > 0) {
    if (!forceWin) return false;
    // A forced win: the walk goes on, the party battered but standing.
    playerHealth = max(1, session.maxHealth ~/ 4);
  }

  final goldGain = scaledReward(
    (enemy['goldReward'] as num?)?.toInt() ?? 0,
    session.level,
  );
  final xpGain = scaledReward(
    (enemy['xpReward'] as num?)?.toInt() ?? 0,
    session.level,
  );
  final loot = <String>[];
  final lootTable =
      (enemy['lootTable'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
  for (final entry in lootTable) {
    final dropRate = (entry['dropRate'] as num?)?.toDouble() ?? 0;
    if (random.nextDouble() * 100 <= dropRate) {
      final itemId = entry['itemID']?.toString();
      if (itemId != null && itemId.isNotEmpty) loot.add(itemId);
    }
  }
  await ref
      .read(playerSessionProvider.notifier)
      .applyCombatResult(
        hpAfter: playerHealth,
        enemyId: enemyId,
        goldGain: goldGain,
        xpGain: xpGain,
        itemsGained: loot,
        origin: itemOriginHere(ref),
      );
  return true;
}

/// The politics [choice] carries from [fromNodeId] (v1.195), applied as a
/// tap applies them: once.
Future<void> _applyPolitics(
  WidgetRef ref,
  StoryData story,
  String fromNodeId,
  StoryChoice choice,
) async {
  if (!choice.hasPolitics) return;
  final index = story.nodeFor(fromNodeId)?.choices.indexOf(choice) ?? -1;
  if (index < 0) return;
  await applyStoryPoliticsNow(
    ref,
    choice.politics!,
    nodeId: fromNodeId,
    key: choicePoliticsKey(fromNodeId, index),
  );
}

/// The politics scene [nodeId] carries on entry (v1.195), once.
Future<void> _applyEnterPolitics(
  WidgetRef ref,
  StoryData story,
  String nodeId,
) async {
  final politics = story.nodeFor(nodeId)?.politicsOnEnter;
  if (politics == null || politics.isEmpty) return;
  await applyStoryPoliticsNow(
    ref,
    politics,
    nodeId: nodeId,
    key: enterPoliticsKey(nodeId),
  );
}

/// What follows the fights of one autoplay step: the land crossed, the
/// choice's effects and unlocks, the politics, the hazard on the road, and
/// the move to the next node. Shared by [autoplayToNode] and
/// [_playTowardChapter].
Future<void> _finishAutoplayStep(
  WidgetRef ref,
  StoryData story,
  StoryChoice choice,
  String fromNodeId,
  String? firstEnemyId,
  Random random,
) async {
  final sessionNotifier = ref.read(playerSessionProvider.notifier);
  final playNotifier = ref.read(storyPlayProvider.notifier);
  await _crossLand(ref, choice, random);

  if (choice.hasEffects) {
    await sessionNotifier.applyChoiceEffects(
      goldMod: choice.goldMod,
      alignmentMod: choice.alignmentMod,
      healAmount: choice.healAmount,
      shortfallWounds: choice.shortfallWounds,
      flagsToAdd: choice.flagsToAdd,
      bannerPieceId: choice.grantsBannerPieceId,
      itemId: choice.grantItemId,
      materials: choice.grantMaterials,
      questIDToProgress: choice.questIDToProgress,
      approvalMods: choice.approvalMods,
      origin: itemOriginHere(ref),
    );
  }
  await _applyPolitics(ref, story, fromNodeId, choice);
  if (choice.hasUnlocks) {
    await sessionNotifier.unlockContent(
      shopId: choice.unlockShopId,
      questId: choice.unlockQuestId,
      enemyId: firstEnemyId,
      shopUnlockNodeId: fromNodeId,
    );
    if ((choice.unlockShopId ?? '').isNotEmpty) {
      await sessionNotifier.checkAchievements();
    }
  }

  // A hazard on the road there (v1.197), taken as a player would.
  await meetRoadHazard(
    ref,
    story,
    fromNodeId: fromNodeId,
    toNodeId: choice.nextId,
  );
  playNotifier.choose(choice.nextId);
  await _applyEnterPolitics(ref, story, choice.nextId);
}

/// Walks the shortest choice-path from the player's current story position
/// to [targetNodeId], applying each step's real effects — gold/alignment/
/// heal/flags/quest-progress, shop/quest unlocks, achievement checks, and a
/// genuine simulated combat for any triggered fight — via the exact same
/// [PlayerSessionNotifier] methods a live choice tap calls (see
/// `_ChoiceButton` in story_player_screen.dart). Deliberately skips
/// procedural excursions (`SubNodeEngine`) for determinism: this is a
/// testing tool for reaching a target with a real earned state quickly, not
/// a faithful re-play of everything a human could have seen along the way.
Future<AutoplayResult> autoplayToNode(
  WidgetRef ref, {
  required StoryData story,
  required String targetNodeId,
  required Map<String, dynamic> dice,
  required Map<String, dynamic> skills,
  required Map<String, dynamic> items,
  required Map<String, dynamic> enemies,
  required Map<String, dynamic> races,
  required Map<String, dynamic> professions,
  Map<String, dynamic> zones = const {},
  int maxCombatRetries = 8,
}) async {
  final playState = ref.read(storyPlayProvider);
  if (playState.currentNodeId == targetNodeId) {
    return const AutoplayResult(
      status: AutoplayStatus.alreadyThere,
      stepsApplied: 0,
    );
  }
  final path = _findChoicePath(
    story,
    fromNodeId: playState.currentNodeId,
    toNodeId: targetNodeId,
  );
  if (path == null) {
    return const AutoplayResult(
      status: AutoplayStatus.noPathFound,
      stepsApplied: 0,
    );
  }

  final playNotifier = ref.read(storyPlayProvider.notifier);
  final random = Random();
  var stepsApplied = 0;

  for (final step in path) {
    final fromNodeId = step.key;
    final choice = step.value;

    if (choice.opensCharacterCreation) {
      await _maybeCreateCharacter(ref, races: races, professions: professions);
      playNotifier.choose(choice.nextId);
      stepsApplied += 1;
      continue;
    }

    await _exploreChapterBeforeMainQuest(
      ref,
      story: story,
      fromNodeId: fromNodeId,
      choice: choice,
      zones: zones,
    );

    // Autoplay only ever resolves the first enemy of a multi-enemy pack
    // choice -- it's a dev "jump ahead in the story" tool, not a
    // balance-accurate pack simulator (see FightScreen for the real
    // multi-enemy resolution). This keeps every existing single-enemy
    // choice (the overwhelming majority) completely unaffected.
    final firstEnemyId = choice.allTriggerEnemyIds.isEmpty
        ? null
        : choice.allTriggerEnemyIds.first;

    if (choice.triggersCombat) {
      final enemy = enemies[firstEnemyId] as Map<String, dynamic>?;
      if (enemy != null) {
        final won = await _fightWithRetries(
          maxCombatRetries,
          ref: ref,
          enemyId: firstEnemyId,
          enemy: enemy,
          dice: dice,
          skills: skills,
          items: items,
          random: random,
        );
        if (!won) return _stuckAt(enemy, firstEnemyId, stepsApplied);
      }
    }

    await _finishAutoplayStep(
      ref,
      story,
      choice,
      fromNodeId,
      firstEnemyId,
      random,
    );
    stepsApplied += 1;
  }

  return AutoplayResult(
    status: AutoplayStatus.reachedTarget,
    stepsApplied: stepsApplied,
  );
}

/// Plays real choices forward from the player's current story position
/// until reaching [targetChapter] (or a node beyond it), applying every
/// step's true effects exactly like [autoplayToNode] does -- the
/// difference is *which* choice gets taken at each branch. [autoplayToNode]
/// walks the single shortest graph path to one fixed node; this instead
/// makes an ongoing, branching choice at every node using [strategy] (the
/// same weighting `playthrough_simulator_screen.dart`'s statistics-only
/// simulator uses), stopping the moment the live position reaches the
/// target chapter so the player can keep going manually from there with a
/// real, earned session -- the "simulate up to a chapter, then take over"
/// capability [firstNodeIdForChapter]'s doc comment already anticipated.
///
/// Deliberately skips procedural excursions ([SubNodeEngine]), same as
/// [autoplayToNode] and for the same reason: this is a fast way to reach a
/// target with real state, not a faithful replay of everything a human
/// could see along the way.
///
/// Forced: a run that falls short -- a fight lost after every retry, a
/// dead end, the step cap -- is undone (session and story position back to
/// where the walk began) and played again with fresh rolls and choices, up
/// to [maxAttempts] times. The last attempt also pushes through any fight
/// it cannot win, so the walk always reaches the chapter unless the story
/// itself offers no way there. [onAttempt] reports each attempt as it
/// starts.
///
/// Before handing back, the player gets the best build the session allows
/// (see [planAutoplayBuild]): stat points spent, the best carried gear
/// worn, the best skills on the die. With a [seed] the whole run is
/// deterministic (each attempt its own stream); without one it rolls fresh.
Future<AutoplayResult> autoplayToChapter(
  WidgetRef ref, {
  required StoryData story,
  required int targetChapter,
  required AutoplayStrategy strategy,
  required Map<String, dynamic> dice,
  required Map<String, dynamic> skills,
  required Map<String, dynamic> items,
  required Map<String, dynamic> enemies,
  required Map<String, dynamic> races,
  required Map<String, dynamic> professions,
  Map<String, dynamic> zones = const {},
  int maxSteps = 200,
  int maxCombatRetries = 8,
  int maxAttempts = 10,
  int? seed,
  Map<String, dynamic>? shops,
  Map<String, dynamic>? houses,
  void Function(int attempt)? onAttempt,
  String? raceId,
  String? professionId,
  AutoplayLog? log,
}) async {
  final startChapter = chapterForNode(
    ref.read(storyPlayProvider).currentNodeId,
  );
  if (startChapter != null && startChapter >= targetChapter) {
    return const AutoplayResult(
      status: AutoplayStatus.alreadyThere,
      stepsApplied: 0,
    );
  }

  final savedSession = ref.read(playerSessionProvider);
  final savedPlay = ref.read(storyPlayProvider);
  late AutoplayResult result;
  var attempts = 0;
  for (var attempt = 1; attempt <= maxAttempts; attempt++) {
    attempts = attempt;
    if (attempt > 1) {
      await ref.read(playerSessionProvider.notifier).loadSession(savedSession);
      ref.read(storyPlayProvider.notifier).restore(savedPlay);
    }
    onAttempt?.call(attempt);
    log?.clear();
    final last = attempt == maxAttempts;
    result = await _playTowardChapter(
      ref,
      story: story,
      targetChapter: targetChapter,
      strategy: strategy,
      dice: dice,
      skills: skills,
      items: items,
      enemies: enemies,
      races: races,
      professions: professions,
      zones: zones,
      // The forced attempt gets room for long hub loops too.
      maxSteps: last ? maxSteps * 3 : maxSteps,
      maxCombatRetries: maxCombatRetries,
      forceWins: last,
      random: seed == null ? Random() : Random(seed * 1009 + attempt),
      raceId: raceId,
      professionId: professionId,
      runSeed: seed == null ? null : 1 + seed * 7919,
      log: log,
    );
    if (result.status == AutoplayStatus.reachedTarget) break;
  }
  if (result.status == AutoplayStatus.reachedTarget) {
    await applyArrivalTopUp(
      ref,
      chapter: targetChapter,
      items: items,
      professions: professions,
      shops:
          shops ??
          await ref.read(gameDbRepositoryProvider(shopsSchema)).loadRecords(),
    );
  }
  // Left as a player would leave it: the banners due taken, then the
  // gear and the die set, the harbour built and the party seated.
  await _takeAutoplayOffers(
    ref,
    log: log,
    random: seed == null ? Random() : Random(seed * 7919),
  );
  await applyAutoplayBuild(
    ref,
    items: items,
    skills: skills,
    dice: dice,
    professions: professions,
  );
  await buildAwaitedHarbour(ref, houses: houses);
  await _seatAutoplayParty(ref, houses: houses);
  return result._withAttempts(attempts);
}

/// Takes every clan offer due (the banners the live game would ask the
/// player to pick, one card after another), the simulator's way
/// (preferredSuitor): kept to the main clan and its allies when there is
/// one. The offers wait while the clans are not open yet, as in the game.
/// Returns how many were taken.
Future<int> _takeAutoplayOffers(
  WidgetRef ref, {
  AutoplayLog? log,
  Random? random,
}) async {
  final notifier = ref.read(playerSessionProvider.notifier);
  final tables = await loadOfferTables(ref);
  var taken = 0;
  // A guard: each take removes one offer due.
  for (var i = 0; i < 64; i++) {
    final offer = await notifier.ensureOffer(tables, random: random);
    if (offer == null) break;
    final s = ref.read(playerSessionProvider);
    final main = mainClanOf(s.politics);
    final suitor = preferredSuitor(
      offer,
      fillsEmptyFace: (_) => false,
      heldSigns: s.heldSigns,
      signs: tables.signs,
      politics: s.politics,
      data: tables.data,
      healthy: s.currentHealth * 2 > s.maxHealth,
      keepTo: main.isEmpty
          ? null
          : {main, ...alliesOf(main, s.politics, tables.data)},
    );
    if (suitor == null) break;
    if (!await notifier.acceptSuitor(suitor.factionId, tables: tables)) break;
    taken++;
    log?.banners.add((
      chapter: ref.read(reachedChapterProvider),
      factionId: suitor.factionId,
      gift: suitor.gift.id,
    ));
  }
  return taken;
}

/// Seats the recruited companions not yet in the party, up to the camp's
/// party capacity (partyCapacityFor), as the Camp's party page would.
Future<void> _seatAutoplayParty(
  WidgetRef ref, {
  Map<String, dynamic>? houses,
}) async {
  final notifier = ref.read(playerSessionProvider.notifier);
  final records =
      houses ??
      await ref.read(gameDbRepositoryProvider(housesSchema)).loadRecords();
  final companions = await ref
      .read(gameDbRepositoryProvider(companionsSchema))
      .loadRecords();
  for (final ally in ref.read(playerSessionProvider).recruitedAllies) {
    final s = ref.read(playerSessionProvider);
    final capacity = partyCapacityFor(s.builtHouseIds, records);
    if (s.activeAllyIds.length >= capacity) break;
    if (s.activeAllyIds.contains(ally.companionId)) continue;
    final companion = companions[ally.companionId] as Map<String, dynamic>?;
    await notifier.setAllyActive(
      ally.companionId,
      true,
      partyCapacity: capacity,
      requiredHouseId: companion?['requiredHouseId']?.toString(),
      companions: companions,
    );
  }
}

/// Builds the camp's harbour when the walk has founded the camp without it
/// (see harbour.dart): the camp's tour would have the player build it with
/// the story's grant first thing, and "Play to chapter" hands back a camp
/// whose Eel can sail. A no-op when it stands, or the pack can't pay for
/// it. [houses]: houses.json's records, loaded when null.
Future<void> buildAwaitedHarbour(
  WidgetRef ref, {
  Map<String, dynamic>? houses,
}) async {
  final session = ref.read(playerSessionProvider);
  if (!harbourAwaited(
    flags: session.flags,
    builtHouseIds: session.builtHouseIds,
  )) {
    return;
  }
  final records =
      houses ??
      await ref.read(gameDbRepositoryProvider(housesSchema)).loadRecords();
  final harbour = records[harborHouseId];
  if (harbour is! Map<String, dynamic>) return;
  await ref
      .read(playerSessionProvider.notifier)
      .buildHouse(
        harborHouseId,
        (harbour['buildCost'] as num?)?.toInt() ?? 0,
        requiredFlags: requiredFlagsOf(harbour),
        materialCost: materialCountsOf(harbour, 'materialCost'),
      );
}

/// Brings a character that reached [chapter] up to where a typical run
/// arrives there ([planArrivalTopUp]): the XP and gold as a won fight's
/// reward (its levels give their stat points and a full heal), the tier's
/// gear into the pack. [shops]: shops.json's records.
Future<void> applyArrivalTopUp(
  WidgetRef ref, {
  required int chapter,
  required Map<String, dynamic> items,
  required Map<String, dynamic> shops,
  required Map<String, dynamic> professions,
}) async {
  final session = ref.read(playerSessionProvider);
  final topUp = planArrivalTopUp(
    session,
    chapter: chapter,
    items: items,
    shops: shops,
    professions: professions,
  );
  if (topUp.isEmpty) return;
  final notifier = ref.read(playerSessionProvider.notifier);
  await notifier.applyCombatResult(
    hpAfter: session.currentHealth,
    xpGain: topUp.xp,
    goldGain: topUp.gold,
    itemsGained: topUp.items,
    items: items,
  );
  // The levels' clan offers are the top-up's, not the walk's: a jump to
  // chapter 8 would otherwise hand back ten offer dialogs in a row. Those
  // it queued (appended after the walk's own) are dropped; the walk's stay.
  final after = ref.read(playerSessionProvider);
  final kept = session.pendingOffers.length;
  if (after.pendingOffers.length > kept) {
    await notifier.loadSession(
      after.copyWith(pendingOffers: after.pendingOffers.sublist(0, kept)),
    );
  }
}

/// Applies [planAutoplayBuild]'s build to the live session: the stat
/// points (as stat picks), then the gear (a score can open it), then the
/// die's faces -- planned again once the picks are taken, since a pick may
/// raise another gain than the build's stat.
Future<void> applyAutoplayBuild(
  WidgetRef ref, {
  required Map<String, dynamic> items,
  required Map<String, dynamic> skills,
  required Map<String, dynamic> dice,
  required Map<String, dynamic> professions,
}) async {
  final notifier = ref.read(playerSessionProvider.notifier);
  final before = ref.read(playerSessionProvider);
  if (before.professionId.isEmpty) return;
  var build = planAutoplayBuild(
    before,
    items: items,
    skills: skills,
    dice: dice,
    professions: professions,
  );
  // The points are stat picks (training.dart): the offer statPickFor takes
  // for the build's stat.
  if (build.statPoints > 0) {
    final paths = await ref.read(trainingPathsProvider.future);
    while (ref.read(playerSessionProvider).pendingStatPicks > 0) {
      final s = ref.read(playerSessionProvider);
      final offer = await notifier.ensureStatPick(
        paths,
        random: Random(s.level * 31 + s.statPoints),
      );
      if (offer.isEmpty) break;
      final pick = await _workStatPick(
        ref,
        offer,
        build.statToRaise,
        paths,
        Random(s.level * 37 + s.statPoints),
      );
      if (!await notifier.takeStatPick(statPickFor(pick, build.statToRaise))) {
        break;
      }
    }
    build = planAutoplayBuild(
      ref.read(playerSessionProvider),
      items: items,
      skills: skills,
      dice: dice,
      professions: professions,
    );
  }
  for (final entry in build.equip.entries) {
    await notifier.equipItem(entry.value, slot: entry.key, items: items);
  }
  final dieId = before.equippedDiceId;
  final faces = build.faceAssignments;
  if (dieId == null || faces == null) return;
  final current =
      ref.read(playerSessionProvider).diceSkillAssignments[dieId] ??
      const <String, String>{};
  for (final index in current.keys.toList()..sort()) {
    if (!faces.containsKey(index)) {
      await notifier.clearDiceFaceSkill(dieId, int.parse(index));
    }
  }
  for (final entry in faces.entries) {
    if (current[entry.key] != entry.value) {
      await notifier.assignSkillToDiceFace(
        dieId,
        int.parse(entry.key),
        entry.value,
      );
    }
  }
}

/// The camp's roll houses on a stat pick (camp_rolls.dart, the note's
/// autoplay policy): Banish a card raising neither [stat] nor
/// statPickPriority for 5 draws while 2 charges or more are left; Reroll
/// while no card raises them; Raise the card taken when it raises [stat].
/// [random] is the powers' own draw. Returns the pick on the table.
Future<List<StatPickOffer>> _workStatPick(
  WidgetRef ref,
  List<StatPickOffer> offer,
  String stat,
  Map<String, TrainingPath> paths,
  Random random,
) async {
  final notifier = ref.read(playerSessionProvider.notifier);
  bool wants(StatPickOffer o) =>
      o.gains.containsKey(stat) || statPickPriority.any(o.gains.containsKey);
  var cards = offer;
  for (var i = 0; i < cards.length; i++) {
    final rolls = campRollsOf(ref.read(playerSessionProvider));
    if ((rolls.banish ?? 0) < 2) break;
    if (wants(cards[i])) continue;
    cards = await notifier.banishStatPickOffer(
      i,
      banishLengths.first,
      paths,
      random: random,
    );
  }
  while ((campRollsOf(ref.read(playerSessionProvider)).reroll ?? 0) > 0 &&
      !cards.any(wants)) {
    final again = await notifier.rerollStatPick(paths, random: random);
    if (identical(again, cards) || again.isEmpty) break;
    cards = again;
  }
  final at = statPickFor(cards, stat);
  if (cards[at].gains.containsKey(stat) && notifier.canRaiseStatPickOffer(at)) {
    cards = await notifier.raiseStatPickOffer(at, paths, random: random);
  }
  return cards;
}

/// How many times a walk sets out on a land route it lost before it is
/// let through (see [_crossLand]).
const int _crossingTries = 3;

/// A land route [choice] crosses (see land_crossing.dart), played without
/// a player: each lost crossing carries the party back to set out again,
/// up to [_crossingTries] times, after which the walk goes on regardless
/// (a testing tool is never stopped on the road).
Future<void> _crossLand(
  WidgetRef ref,
  StoryChoice choice,
  Random random,
) async {
  if (!choice.crossesLand) return;
  final routes = await ref
      .read(gameDbRepositoryProvider(landRoutesSchema))
      .loadRecords();
  final route = landRouteFor(routes, choice.landRouteId!);
  if (route == null) return;
  final events = landEventsFrom(
    await ref.read(gameDbRepositoryProvider(landEventsSchema)).loadRecords(),
  );
  final notifier = ref.read(playerSessionProvider.notifier);
  final chapter = ref.read(reachedChapterProvider);
  // Who holds the road, and how they take the party (wave 16).
  final politics = ref.read(playerSessionProvider).politics;
  final road = crossingRuler(
    route,
    await loadGeography(ref),
    politics,
    await loadClanData(ref),
  );
  final rulers = rulerPool(events, road.clanId, road.band);
  for (var i = 0; i < _crossingTries; i++) {
    final session = ref.read(playerSessionProvider);
    final result = resolveCrossing(
      road.route,
      events,
      health: session.currentHealth,
      maxHealth: session.maxHealth,
      gold: session.gold,
      modifierFor: (ability) => abilityModifierFor(ability, session),
      random: random,
      chapter: chapter,
      rulers: rulers,
    );
    await notifier.applyChoiceEffects(
      goldMod: result.gold,
      healAmount: result.health - session.currentHealth,
      goldIsProfit: false,
    );
    await notifier.passTime(watchesPerDay * result.days, chapter: chapter);
    if (result.arrived) return;
  }
}

/// One walk of [autoplayToChapter]. With [forceWins], a fight still lost
/// after [maxCombatRetries] is won anyway.
Future<AutoplayResult> _playTowardChapter(
  WidgetRef ref, {
  required StoryData story,
  required int targetChapter,
  required AutoplayStrategy strategy,
  required Map<String, dynamic> dice,
  required Map<String, dynamic> skills,
  required Map<String, dynamic> items,
  required Map<String, dynamic> enemies,
  required Map<String, dynamic> races,
  required Map<String, dynamic> professions,
  required Map<String, dynamic> zones,
  required int maxSteps,
  required int maxCombatRetries,
  required bool forceWins,
  required Random random,
  String? raceId,
  String? professionId,
  int? runSeed,
  AutoplayLog? log,
}) async {
  var forcedWins = 0;
  final playNotifier = ref.read(storyPlayProvider.notifier);
  var stepsApplied = 0;
  // The clans, for the choices' politics gates (v1.196).
  final clans = await loadClanData(ref);

  StoryChoice pickChoice(List<StoryChoice> pool) {
    if (strategy == AutoplayStrategy.random || pool.length == 1) {
      return pool[random.nextInt(pool.length)];
    }
    int score(StoryChoice c) {
      switch (strategy) {
        case AutoplayStrategy.favorGood:
          return c.alignmentMod;
        case AutoplayStrategy.favorEvil:
          return -c.alignmentMod;
        case AutoplayStrategy.maximizeGold:
          return c.goldMod;
        case AutoplayStrategy.random:
          return 0;
      }
    }

    final best = pool.map(score).reduce(max);
    final tied = pool.where((c) => score(c) == best).toList();
    return tied[random.nextInt(tied.length)];
  }

  for (var step = 0; step < maxSteps; step++) {
    final currentNodeId = ref.read(storyPlayProvider).currentNodeId;
    final currentChapter = chapterForNode(currentNodeId);
    if (currentChapter != null && currentChapter >= targetChapter) {
      return AutoplayResult(
        status: AutoplayStatus.reachedTarget,
        stepsApplied: stepsApplied,
        forcedWins: forcedWins,
      );
    }

    final node = story.nodeFor(currentNodeId);
    if (node == null || node.choices.isEmpty) {
      // A dead end or true ending short of the target chapter -- there's
      // nowhere further forward to walk.
      return AutoplayResult(
        status: AutoplayStatus.noPathFound,
        stepsApplied: stepsApplied,
        forcedWins: forcedWins,
      );
    }

    // Never deliberately walk into a true ending while still short of the
    // target -- that would strand the player with nothing left to play,
    // exactly what this feature exists to avoid. Only fall back to one if
    // every choice here ends the story.
    final session = ref.read(playerSessionProvider);
    // A choice behind a politics gate that fails (v1.196) is not taken,
    // unless nothing else is left.
    final gateWorld = CoastWorld(
      data: clans,
      chapter: ref.read(reachedChapterProvider),
    );
    final ungated = [
      for (final c in node.choices)
        if (choicePoliticsGate(
              c,
              politics: session.politics,
              flags: session.flags,
              world: gateWorld,
            ) ==
            ChoiceGate.open)
          c,
    ];
    final choices = ungated.isNotEmpty ? ungated : node.choices;
    final nonEndingChoices = choices.where((c) => !c.isEnding).toList();
    final candidatePool = nonEndingChoices.isNotEmpty
        ? nonEndingChoices
        : choices;

    bool meetsRequirements(StoryChoice c) {
      final target = story.nodeFor(c.nextId);
      if (target == null || !target.hasRequirements) return true;
      if (session.gold < target.reqGold) return false;
      if (target.reqAlignmentScore != null &&
          session.alignmentScore < target.reqAlignmentScore!) {
        return false;
      }
      if (target.reqAlignmentMax != null &&
          session.alignmentScore > target.reqAlignmentMax!) {
        return false;
      }
      if (session.charisma < target.reqCharisma) return false;
      return target.reqFlags.every(session.flags.contains);
    }

    final meeting = candidatePool.where(meetsRequirements).toList();
    final pool = meeting.isNotEmpty ? meeting : candidatePool;
    final choice = pickChoice(pool);

    if (choice.isEnding) {
      return AutoplayResult(
        status: AutoplayStatus.noPathFound,
        stepsApplied: stepsApplied,
        forcedWins: forcedWins,
      );
    }

    log?.choices.add((nodeId: currentNodeId, text: choice.text));
    if (choice.opensCharacterCreation) {
      await _maybeCreateCharacter(
        ref,
        races: races,
        professions: professions,
        random: random,
        raceId: raceId,
        professionId: professionId,
        runSeed: runSeed,
      );
      playNotifier.choose(choice.nextId);
      stepsApplied += 1;
      continue;
    }

    await _exploreChapterBeforeMainQuest(
      ref,
      story: story,
      fromNodeId: currentNodeId,
      choice: choice,
      zones: zones,
    );

    // See the matching comment in autoplayToNode -- autoplay only ever
    // resolves the first enemy of a multi-enemy pack choice.
    final firstEnemyId = choice.allTriggerEnemyIds.isEmpty
        ? null
        : choice.allTriggerEnemyIds.first;

    if (choice.triggersCombat) {
      final enemy = enemies[firstEnemyId] as Map<String, dynamic>?;
      if (enemy != null) {
        var won = await _fightWithRetries(
          maxCombatRetries,
          ref: ref,
          enemyId: firstEnemyId,
          enemy: enemy,
          dice: dice,
          skills: skills,
          items: items,
          random: random,
        );
        var forced = false;
        if (!won && forceWins) {
          won = await _simulateFight(
            ref: ref,
            enemyId: firstEnemyId,
            enemy: enemy,
            dice: dice,
            skills: skills,
            items: items,
            random: random,
            forceWin: true,
          );
          forcedWins += 1;
          forced = true;
        }
        log?.fights.add((
          enemyId: firstEnemyId!,
          name: enemy['enemyName']?.toString() ?? firstEnemyId,
          won: won,
          forced: forced,
        ));
        if (!won) return _stuckAt(enemy, firstEnemyId, stepsApplied);
      }
    }

    await _finishAutoplayStep(
      ref,
      story,
      choice,
      currentNodeId,
      firstEnemyId,
      random,
    );
    stepsApplied += 1;
  }

  return AutoplayResult(
    status: AutoplayStatus.stepCapReached,
    stepsApplied: stepsApplied,
    forcedWins: forcedWins,
  );
}
