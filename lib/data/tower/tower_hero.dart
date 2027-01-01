// The Tower's hero (v1.845): a fresh character of the run's race and
// profession, rebuilt from the run alone (its start, the levels its floors
// gave, the cards it took), so the save holds no character and a reload
// can never drift from the run.

import 'tower_oath_terms.dart' show descentOathGrowDepths, towerOathGrowFloors;
import 'tower_mastery.dart' show towerMasteryDiceTable;
import 'tower_bargains.dart'
    show towerApplyFreshBargains, towerBargainCutGivesStat;
import 'dart:math';

import '../../combat/dice_faces.dart' show emptyFaceOf;
import '../../combat/people_core.dart'
    show peopleKeepsTechnique, peopleSkillFor;
import '../../combat/combat_engine.dart' show maxSkillTier;
import '../../combat/spells.dart';
import '../../combat/stat_rules.dart' show levelHealthGain, levelStatPicks;
import '../factions.dart' show ClanData;
import '../sim_combat.dart';
import '../sim_policy.dart' show simSkillAssignments;
import '../training.dart';
import 'tower_basic_skills.dart' show towerApplyBasicSkills;
import 'tower_die_upgrades.dart';
import 'tower_clans.dart' show TowerClanTables, towerGiftHealthOf;
import 'tower_floors.dart' show TowerStream, towerRandom;
import 'tower_levelup_loot.dart';
import 'tower_rare_cards.dart'
    show
        towerApplyFuse,
        towerApplyFuseBothFaces,
        towerFusedSkillsOf,
        towerGrudgePointsOf,
        towerPoolTrim,
        towerPoolTrimOn;
import 'tower_rewards.dart';
import 'tower_rules4.dart' show towerFlaskOf;
import 'tower_run.dart';
import 'tower_tables.dart';
import 'tower_skill_face.dart' show towerApplySkillPlacements;

/// The game's tables the Tower reads, by their file name in
/// assets/gamedata/ (races, professions, game_config, dice, skills, items,
/// enemies, spells).
class TowerData {
  TowerData({
    required this.races,
    required this.professions,
    required this.gameConfig,
    required Map<String, dynamic> dice,
    required this.skills,
    required this.items,
    required Map<String, dynamic> enemies,
    required this.spells,
    this.trainingPaths = const {},
    this.clans = const TowerClanTables(),
    this.factions = const {},
    this.merges = const {},
    this.skillTrees = const {},
  })  : dice = towerMasteryDiceTable(towerDiceTable(dice)),
        enemies = towerEnemyTable(enemies),
        spellSpecs = parseSpells(spells);

  /// From the tables keyed by file name (as `gameDbProvider` or a test
  /// reads them).
  factory TowerData.fromTables(Map<String, Map<String, dynamic>> tables) =>
      TowerData(
        races: tables['races'] ?? const {},
        professions: tables['professions'] ?? const {},
        gameConfig: tables['game_config'] ?? const {},
        dice: tables['dice'] ?? const {},
        skills: tables['skills'] ?? const {},
        items: tables['items'] ?? const {},
        enemies: tables['enemies'] ?? const {},
        spells: tables['spells'] ?? const {},
        trainingPaths: trainingPathsFrom(tables['training_paths'] ?? const {}),
        clans: TowerClanTables.fromTables(
          factions: tables['factions'] ?? const {},
          relations: tables['relations'] ?? const {},
          skillTrees: tables['skill_trees'] ?? const {},
        ),
        factions: tables['factions'] ?? const {},
        merges: tables['skill_merges'] ?? const {},
        skillTrees: tables['skill_trees'] ?? const {},
      );

  /// The tables [TowerData.fromTables] reads.
  static const List<String> tableNames = [
    'races',
    'professions',
    'game_config',
    'dice',
    'skills',
    'items',
    'enemies',
    'spells',
    'training_paths',
    'factions',
    'relations',
    'skill_trees',
    'skill_merges',
  ];

  final Map<String, dynamic> races;
  final Map<String, dynamic> professions;
  final Map<String, dynamic> gameConfig;

  /// The dice as the Tower rolls them: the game's, with the Tower's own
  /// faces of its three dice ([towerDiceTable], [towerDieFaces]).
  final Map<String, dynamic> dice;
  final Map<String, dynamic> skills;
  final Map<String, dynamic> items;

  /// The foes as the Tower fights them: the game's, with the stats the Tower
  /// keeps of those the story retuned ([towerEnemyTable], [towerEnemyStats]).
  final Map<String, dynamic> enemies;
  final Map<String, dynamic> spells;
  final Map<String, SpellSpec> spellSpecs;

  /// The level-up's training paths (training_paths.json): the stat picks
  /// the player takes (v1.857, the main game's level-up).
  final Map<String, TrainingPath> trainingPaths;

  /// What the clans' offers read (docs/simulation/tower-clan-offers.md):
  /// the branches each clan sponsors, the steps between the clans, the
  /// skill trees. Empty, every clan's gift is a skill of the Tower's pool
  /// and a gift moves its clan only.
  final TowerClanTables clans;

  /// The clans' records (factions.json), raw.
  final Map<String, dynamic> factions;

  /// The skill recipes (skill_merges.json): rules 10's fuse card
  /// (tower_rare_cards.dart). Empty, no fuse card is dealt.
  final Map<String, dynamic> merges;

  /// The skill trees (skill_trees.json), raw: the clans' matrix reads the
  /// branches they sponsor (tower_clans_open.dart).
  final Map<String, dynamic> skillTrees;

  /// The clans' records parsed (the bot's fights: the standings of the
  /// clans not sworn start where the story's do), built once.
  late final ClanData clanData = ClanData.fromTables(factions: factions);

  List<Map<String, dynamic>> facesOf(String dieId) =>
      ((dice[dieId] as Map?)?['faces'] as List?)
          ?.cast<Map<String, dynamic>>() ??
      const [];
}

/// A new hero of [raceId] and [professionId] with the start unlocks
/// [unlockIds] in hand (their dice owned, their items worn): level 1, full
/// health with [towerHealthPerUnlockOf] more for each of the [unlocksOwned]
/// unlocks, no potions (the flask and the bag come with the run,
/// [towerHeroOf]). [bag]: the start's dice go to the bag, the calling's own
/// die stays in play (a run with [TowerRun.dieChoice]); else the best is
/// rolled (simDieValue, a run saved before).
SimCharacter towerFreshHero(String raceId, String professionId,
    Iterable<String> unlockIds, TowerData data,
    {int unlocksOwned = 0,
    bool bag = false,
    int rules = 1,
    bool armour = false}) {
  final hero = SimCharacter.create(
    raceId: raceId,
    race: data.races[raceId] as Map<String, dynamic>? ?? const {},
    professionId: professionId,
    profession:
        data.professions[professionId] as Map<String, dynamic>? ?? const {},
    gameConfig: data.gameConfig,
    dice: data.dice,
    spells: data.spellSpecs,
  )..potions = 0;
  for (final id in unlockIds) {
    final unlock = towerUnlockOf(id);
    if (unlock == null) continue;
    switch (unlock.kind) {
      case TowerUnlockKind.startDie:
        _takeDie(hero, unlock.value, data, bag: bag);
      case TowerUnlockKind.startItem:
        _wear(hero, unlock.value, data);
      case TowerUnlockKind.clan:
      case TowerUnlockKind.profession:
        break;
    }
  }
  final people = towerPeoplePoints[raceId] ?? 0;
  if (people > 0) hero.addAbilities({hero.preferredStat: people});
  if (unlocksOwned > 0) {
    hero.maxHealth = (hero.maxHealth *
            (1 +
                towerHealthPerUnlockFor(raceId, professionId,
                        rules: rules, armour: armour) *
                    unlocksOwned))
        .round();
    hero.currentHealth = hero.maxHealth;
  }
  return hero;
}

/// [hero] raised to [level]: each level its health ([levelHealthGain], the
/// wound kept, not healed); its stat pick waits for the player
/// (towerPendingPicks). Returns the levels gained.
int towerLevelTo(SimCharacter hero, int level) {
  var gained = 0;
  while (hero.level < level) {
    hero.level++;
    gained++;
    hero.maxHealth += levelHealthGain;
    hero.currentHealth += levelHealthGain;
  }
  return gained;
}

/// The hero's abilities as the stat picks read them.
Map<String, int> _abilitiesOf(SimCharacter hero) => {
      'strength': hero.strength,
      'dexterity': hero.dexterity,
      'constitution': hero.constitution,
      'intelligence': hero.intelligence,
      'wisdom': hero.wisdom,
      'perception': hero.perception,
      'luck': hero.luck,
      'charisma': hero.charisma,
    };

/// The [n]th stat pick of the run of [seed] (from 0), as [hero] stands
/// before it: the main game's own draw (drawStatPick, three offers and one
/// rarity), from the run's own stream so a replay draws the same.
List<StatPickOffer> towerStatPickDraw(
        SimCharacter hero, int seed, int n, TowerData data) =>
    drawStatPick(
      paths: data.trainingPaths,
      random: towerRandom(seed, n + 1, TowerStream.pick),
      professionId: hero.professionId,
      raceId: hero.raceId,
      luck: hero.luck,
      taken: hero.trainingTaken,
      stats: _abilitiesOf(hero),
    );

/// [pick] taken by [hero]: its gains, its path counted (as the session's
/// takeStatPick and the simulator's takeStatPicks).
void _towerTakePickOn(SimCharacter hero, StatPickOffer pick) {
  hero.trainingTaken[pick.pathId] = (hero.trainingTaken[pick.pathId] ?? 0) + 1;
  for (final MapEntry(:key, :value) in pick.gains.entries) {
    hero.pickedPoints[key] = (hero.pickedPoints[key] ?? 0) + value;
  }
  hero.addAbilities(pick.gains);
}

/// [reward] given to [hero]. [bag]: a die gained goes to the bag, the one
/// in play stays (a run with [TowerRun.dieChoice]); else it is rolled when
/// the simulator's worth rates it higher (a run saved before).
///
/// [merge]: the climb plays the merges' rules (TowerRun.mergeRules): a fuse
/// gives the Tower's copy of its skill.
void towerApplyReward(SimCharacter hero, TowerReward reward, TowerData data,
    {bool bag = false, bool merge = false, bool oathDie = true}) {
  switch (reward.kind) {
    case TowerRewardKind.die:
      _takeDie(hero, reward.id, data, bag: bag);
    case TowerRewardKind.skill:
      hero.unlockedSkillIds.add(reward.id);
      hero.diceSkillAssignments = simSkillAssignments(
          faces: hero.diceFaces,
          current: hero.diceSkillAssignments,
          unlocked: hero.unlockedSkillIds,
          skills: data.skills,
          tiers: hero.skillTiers);
    case TowerRewardKind.spell:
      final spell = data.spellSpecs[reward.id];
      if (spell != null && !hero.knownSpells.any((s) => s.id == reward.id)) {
        hero.knownSpells.add(spell);
      }
    case TowerRewardKind.rankUp:
      // A tier for a skill (v2.4.0), the fights' applySkillTier.
      hero.skillTiers[reward.id] =
          min((hero.skillTiers[reward.id] ?? 0) + 1, maxSkillTier);
    case TowerRewardKind.clanOath:
      // Sworn: the clan's die at once (the user's call: in the bag, with
      // [bag]); its standing is the session's (towerSessionOf).
      // (Rules 38: at step II instead, towerHeroOf.)
      if (!oathDie) break;
      if (towerClanDieOf(reward.id, data.dice) case final die?) {
        _takeDie(hero, die, data, bag: bag);
      }
    // Rules 2's loot (tower_levelup_loot.dart): gear worn when better; a
    // bundle's potions and a purse's coins are the run's (TowerRun.potions,
    // TowerRun.coins), nothing of the hero's.
    case TowerRewardKind.gear:
      // A piece bought at a rare stall (amount 1, towerRareWornGear): worn
      // whatever its score. The Stranger's sealed piece, answered: worn (1)
      // or set aside (-1, #1743).
      if (reward.amount != 0) {
        _towerWearChosen(hero, reward.id, data, reward.amount > 0);
      } else {
        _wear(hero, reward.id, data);
      }
    case TowerRewardKind.bundle:
    case TowerRewardKind.purse:
      break;
    // Rules 4 (tower_rules4.dart): a gamble gives what it turned into (its
    // own card, or the run's), never itself; the stat pick its point, apart
    // from SimCharacter.pickedPoints (not counted in the nudges' caps).
    case TowerRewardKind.gamble:
      break;
    case TowerRewardKind.statPick:
      // Rules 7's clan stat card (its clan set): its point is its nudge's
      // (towerNudgeOn, the stat's cap), not given here.
      if (reward.id.isNotEmpty && reward.clan.isEmpty) {
        hero.addAbilities({reward.id: 1});
      }
    // Rules 10 (tower_rare_cards.dart): a rare rule card is the run's rule
    // (read from TowerRun.levelUps), nothing of the hero's; the fuse card
    // fuses its recipe's two skills.
    case TowerRewardKind.rare:
    // The goblin's machine's cards, read from TowerRun.levelUps too.
    case TowerRewardKind.goblin:
      break;
    case TowerRewardKind.fuse:
      towerApplyFuse(hero, reward.id, data, merge: merge);
  }
}

/// A floor's spoils [itemIds] given to [hero]: its gear worn when better.
void towerWearSpoils(
    SimCharacter hero, Iterable<String> itemIds, TowerData data) {
  for (final id in itemIds) {
    _wear(hero, id, data);
  }
}

/// The gear choice's piece [itemId] given to [hero] (tower_gear_choice.dart):
/// [equip], worn in its slot whatever its score (the piece it replaces off);
/// else not worn. Either way among the gear owned, as a piece the automatic
/// rule does not wear (the loot never deals it again).
void _towerWearChosen(
    SimCharacter hero, String itemId, TowerData data, bool equip) {
  final item = data.items[itemId] as Map<String, dynamic>?;
  if (item == null) return;
  final slot = item['equipSlot']?.toString() ?? '';
  if (slot.isEmpty) return;
  hero.ownedItemIds.add(itemId);
  if (equip) hero.equippedBySlot[slot] = itemId;
}

/// What the gear choice adds to [floor]'s key in towerHeroOf.
String _gearChoiceKey(TowerRun run, int floor) =>
    '${switch (run.gearKept[floor]) {
      true => '=k',
      false => '=d',
      null => '',
    }}${switch (run.twinGearKept[floor]) {
      true => '=tk',
      false => '=td',
      null => '',
    }}${run.pendingGear?.floor == floor ? run.pendingGear!.twin ? '=t?' : '=?' : ''}';

void _wear(SimCharacter hero, String itemId, TowerData data) {
  final item = data.items[itemId] as Map<String, dynamic>?;
  if (item == null) return;
  final slot = item['equipSlot']?.toString() ?? '';
  if (slot.isEmpty) return;
  hero.ownedItemIds.add(itemId);
  final worn = hero.equippedBySlot[slot];
  if (worn == null || _gearScore(itemId, data) >= _gearScore(worn, data)) {
    hero.equippedBySlot[slot] = itemId;
  }
}

/// The flat score the hero wears gear by (its damage and its armour): a
/// piece is worn when it scores at least the one in its slot. The bot's
/// loot choice reads it too (tower_bot.dart).
int towerGearScore(String itemId, TowerData data) => _gearScore(itemId, data);

int _gearScore(String itemId, TowerData data) {
  final item = data.items[itemId] as Map?;
  int n(String key) => (item?[key] as num?)?.toInt() ?? 0;
  return n('attackDamage') + n('damage') + n('armor');
}

/// Rules 39 (TowerRun.peopleSkills, people_core.dart): [hero]'s people
/// technique, wherever a face holds it, becomes the skill of the people of
/// [raceId] and the hero's calling ([peopleSkillFor]); a calling not built
/// yet keeps its technique.
///
/// Rules 40 ([machine]): the goblin's face is its machine's record (`_hit`),
/// whose name and words every page then shows; rules 39 keep the old ones.
void towerApplyPeopleSkill(SimCharacter hero, String raceId, TowerData data,
    {bool machine = false}) {
  var skill = peopleSkillFor(raceId, hero.professionId);
  if (machine && data.skills.containsKey('${skill}_hit')) {
    skill = '${skill}_hit';
  }
  if (skill == null || !data.skills.containsKey(skill)) return;
  final old =
      (data.races[raceId] as Map?)?['standardSkillID']?.toString() ?? '';
  if (old.isEmpty) return;
  if (!hero.diceSkillAssignments.containsValue(old)) return;
  hero.diceSkillAssignments = {
    for (final MapEntry(:key, :value) in hero.diceSkillAssignments.entries)
      key: value == old ? skill : value,
  };
  // The goblin rogue keeps Stoneskin known (Patch-Up; the user's yes of 31
  // December 2026), and the goblin, troll and voidkin cleric and the human
  // mage their technique (1 January 2027): off the die, never offered
  // back, its merge open.
  if (!peopleKeepsTechnique(hero.professionId, raceId)) {
    hero.unlockedSkillIds.remove(old);
  }
  hero.unlockedSkillIds.add(skill);
}

/// Rules 28 (TowerRun.emptyFace): [hero]'s start dice with their one Empty
/// Face (towerEmptyFace): the starter die's second Strike ("Slash" before
/// 2.10.537, read too), the apprentice
/// die's Arcane Jab (and the mage's mastery die's, built from it). Other
/// dice, and a face already changed, as they are.
void towerApplyEmptyFace(SimCharacter hero) {
  List<Map<String, dynamic>> emptied(
      String id, List<Map<String, dynamic>> faces) {
    final i = switch (id) {
      'starter_die' => faces.length > 1 &&
              const {'Strike', 'Slash'}.contains(faces[1]['faceName'])
          ? 1
          : -1,
      'apprentice_die' ||
      'mage_mastery_die' =>
        faces.indexWhere((f) => f['faceName'] == 'Arcane Jab'),
      _ => -1,
    };
    if (i < 0) return faces;
    return [
      for (var j = 0; j < faces.length; j++)
        j == i ? emptyFaceOf(faces[j]) : faces[j],
    ];
  }

  for (final id in hero.ownedDice.keys.toList()) {
    hero.ownedDice[id] = emptied(id, hero.ownedDice[id]!);
  }
  hero.diceFaces = emptied(hero.diceId, hero.diceFaces);
}

void _takeDie(SimCharacter hero, String dieId, TowerData data,
    {bool bag = false}) {
  final faces = data.facesOf(dieId);
  if (faces.isEmpty) return;
  hero.ownedDice[dieId] = faces;
  if (!bag) hero.rollBestDie(data.skills);
}

/// [hero] rolling its owned die [dieId] from now on, its skills placed
/// afresh on its faces (simSkillAssignments); as it is when [dieId] is the
/// die in play already, or not owned.
void towerRollDie(SimCharacter hero, String dieId, TowerData data) {
  if (dieId == hero.diceId) return;
  final faces = hero.ownedDice[dieId];
  if (faces == null) return;
  hero
    ..diceId = dieId
    ..diceFaces = faces
    ..diceSkillAssignments = simSkillAssignments(
        faces: faces,
        current: const {},
        unlocked: hero.unlockedSkillIds,
        skills: data.skills,
        tiers: hero.skillTiers);
}

/// The run's hero now: rebuilt from [run]'s start, the levels of the
/// floors it cleared (its height, TowerRun.heightCleared: a fall keeps
/// them, floor events PR 1) and the cards it took, with the run's health.
///
/// The die in play is [TowerRun.dieChoice]: the dice gained wait in the
/// bag, and the chosen one, when it is not the calling's own, is rolled
/// with its skills placed afresh. A run saved before has none: each die
/// gained is rolled when the simulator's worth rates it higher, as then.
///
/// A rebuild goes on from the longest run of floors already built for this
/// [data] (v1.880): each floor's hero is kept, as a copy (SimCharacter.copy),
/// under all that made it (the run's start; each floor's picks, spoils and
/// card), so a move rebuilds only the floors it changed, not the climb.
SimCharacter towerHeroOf(TowerRun run, TowerData data) {
  final built = _builtHeroes[data] ??= {};
  // A run that chooses its die keeps the dice gained in the bag.
  final bag = run.dieChoice != null;
  // Each floor's key: all that the hero after it depends on.
  final keys = <String>[
    '${run.seed}|${run.raceId}|${run.professionId}|'
        '${run.startUnlocks.join(',')}|${run.unlocksOwned}|${run.taken[0]}'
        '${bag ? '|bag' : ''}'
        '${run.masteryDie.isEmpty ? '' : '|m${run.masteryDie}'}'
        '${run.startGear == null ? '' : '|${run.startGear}'}'
        // Rules 3's hero differs from the start (its unlocks' health).
        '${run.rules >= towerSurvivalRules ? '|r${run.rules}' : ''}'
        // The merges' rules (v2.10.449): a fuse gives the Tower's copy.
        '${run.mergeRules ? '|merge' : ''}'
        '${run.emptyFace ? '|empty' : ''}'
        // The people skill the face takes (a calling's switch may hold it).
        '${run.peopleSkills ? '|people:${peopleSkillFor(run.raceId, run.professionId)}' : ''}${run.goblinMachine ? '|machine' : ''}',
  ];
  final picksAt = <List<int>>[const []];
  // Rules 2 (tower_levelup_loot.dart): each floor's level from the Tower XP
  // paid up to it; no stat picks.
  final rules2 = run.rules >= 2;
  final levelAt = <int>[1];
  var level = 1, pick = 0, xp = towerXpStartOf(run.rules);
  for (var floor = 1; floor <= run.heightCleared; floor++) {
    if (rules2) {
      xp += run.xp[floor] ?? 0;
      level = max(level, towerXpLevelOf(xp, rules: run.rules));
      levelAt.add(level);
      picksAt.add(const []);
      keys.add('${keys.last}#$floor:x${run.xp[floor] ?? 0}:'
          '${run.loot[floor]}${_gearChoiceKey(run, floor)}:${run.taken[floor]}:'
          '${(run.levelUps[floor] ?? const []).join(',')}'
          '${run.gambles[floor] == null ? '' : '~${run.gambles[floor]!.join(',')}'}'
          '${run.stallBoons[floor] == null ? '' : '+${run.stallBoons[floor]}'}'
          '${run.stallExtra[floor] == null ? '' : '+${run.stallExtra[floor]!.join(',')}'}');
      continue;
    }
    final next = max(level, towerBudgetOf(floor).levelAfter);
    final from = min(pick, run.statPicks.length);
    pick += (next - level) * levelStatPicks;
    level = next;
    levelAt.add(level);
    final picks = run.statPicks.sublist(from, min(pick, run.statPicks.length));
    picksAt.add(picks);
    keys.add('${keys.last}#$floor:${picks.join(',')}:'
        '${(run.spoils[floor] ?? const []).join(',')}:${run.taken[floor]}'
        '${run.stallBoons[floor] == null ? '' : '+${run.stallBoons[floor]}'}'
        '${run.stallExtra[floor] == null ? '' : '+${run.stallExtra[floor]!.join(',')}'}');
  }
  // The longest run of floors already built.
  var floor = keys.length - 1;
  while (floor >= 0 && !built.containsKey(keys[floor])) {
    floor--;
  }
  late SimCharacter hero;
  // Rules 38: an oath sworn before step II's floor (the
  // guardian of floor 15, a descent's depth 12) brings its die there.
  final dieAt = run.oathTerms
      ? (run.isDescent ? descentOathGrowDepths : towerOathGrowFloors).first
      : 0;
  void oathDieDue(int floor) {
    if (dieAt == 0 || floor != dieAt) return;
    for (final f in run.taken.keys) {
      final card = run.taken[f]!;
      if (f < dieAt && card.kind == TowerRewardKind.clanOath) {
        if (towerClanDieOf(card.id, data.dice) case final die?) {
          _takeDie(hero, die, data, bag: bag);
        }
      }
    }
  }

  if (floor >= 0) {
    hero = built[keys[floor]]!.copy();
    pick = 0;
    for (var f = 1; f <= floor; f++) {
      pick += picksAt[f].length;
    }
  } else {
    hero = towerFreshHero(run.raceId, run.professionId, run.startUnlocks, data,
        unlocksOwned: run.unlocksOwned,
        bag: bag,
        rules: run.rules,
        armour: run.armourMeter);
    // Rules 39's peoples' skills (TowerRun.peopleSkills): the people's
    // technique on the sixth face becomes the skill of the people and the
    // calling (the callings built so far), from the start, so every floor's
    // cards and placements read the face the fights play.
    if (run.peopleSkills) {
      towerApplyPeopleSkill(hero, run.raceId, data, machine: run.goblinMachine);
    }
    // Rules 33: the hero weighs its ranked skills as the climb plays them.
    hero.rankFloor = run.rankFloor;
    // A clan sworn at the start: its oath on floor 0 (towerStart).
    if (run.taken[0] case final oath?) {
      towerApplyReward(hero, oath, data,
          bag: bag, merge: run.mergeRules, oathDie: dieAt == 0);
    }
    // Old friend's gear (rules 4), worn from the start.
    if (run.startGear case final gear?) {
      towerApplyReward(hero, gear, data, bag: bag, merge: run.mergeRules);
    }
    // Calling mastery's sidegrade die (rank 2), in the bag from the start.
    if (run.masteryDie.isNotEmpty) {
      _takeDie(hero, run.masteryDie, data, bag: true);
    }
    _keep(built, keys[0], hero);
    floor = 0;
    pick = 0;
  }
  for (floor++; floor <= run.heightCleared; floor++) {
    towerLevelTo(hero, levelAt[floor]);
    if (rules2) {
      // The floor's loot card, its oath, its Level Up cards (each skill or
      // rank-up its stat nudge, towerNudgeOn), the stall's boon (a Level Up
      // table bought).
      // The gear choice (tower_gear_choice.dart): a piece waiting is not
      // worn yet; one equipped is worn, one discarded never is.
      final asked = run.pendingGear?.floor == floor ? run.pendingGear : null;
      final waits = asked != null && !asked.twin;
      if (run.loot[floor] case final card?) {
        final kept = run.gearKept[floor];
        if (card.kind != TowerRewardKind.gear || (!waits && kept == null)) {
          towerApplyReward(hero, card, data, bag: bag, merge: run.mergeRules);
        } else if (!waits) {
          _towerWearChosen(hero, card.id, data, kept!);
        }
      }
      if (run.taken[floor] case final card?) {
        towerApplyReward(hero, card, data,
            bag: bag, merge: run.mergeRules, oathDie: floor >= dieAt);
      }
      oathDieDue(floor);
      for (final card in run.levelUps[floor] ?? const <TowerReward?>[]) {
        if (card == null) continue;
        towerApplyReward(hero, card, data, bag: bag, merge: run.mergeRules);
        towerNudgeOn(hero, card, data, rules: run.rules);
      }
      if (run.stallBoons[floor] case final boon?) {
        towerApplyReward(hero, boon, data, bag: bag, merge: run.mergeRules);
        towerNudgeOn(hero, boon, data, rules: run.rules);
      }
      // The coin sink's 2nd and 3rd boons, after the first.
      for (final boon in run.stallExtra[floor] ?? const <TowerReward>[]) {
        towerApplyReward(hero, boon, data, bag: bag, merge: run.mergeRules);
        towerNudgeOn(hero, boon, data, rules: run.rules);
      }
      // Rules 4: a gamble's Twin card (with its nudge); Hex's mark gives
      // nothing.
      var twin = run.twinGearKept[floor];
      for (final card in run.gambles[floor] ?? const <TowerReward>[]) {
        // A Twin's second gear waits behind the loot card's choice, so the
        // choice compares with what was worn before the floor's loot.
        // Then it is asked for itself (#1822).
        if (card.kind == TowerRewardKind.gear) {
          if (asked != null) continue;
          if (twin != null) {
            _towerWearChosen(hero, card.id, data, twin);
            twin = null;
            continue;
          }
        }
        towerApplyReward(hero, card, data, bag: bag, merge: run.mergeRules);
        towerNudgeOn(hero, card, data, rules: run.rules);
      }
      _keep(built, keys[floor], hero);
      continue;
    }
    // The floor's level-up picks, taken before its cards (towerPick waits
    // for them): each drawn as the hero stands then.
    for (final index in picksAt[floor]) {
      final offer = towerStatPickDraw(hero, run.seed, pick, data);
      if (index >= 0 && index < offer.length) {
        _towerTakePickOn(hero, offer[index]);
      }
      pick++;
    }
    // The floor's spoils (v1.860): its gear worn when better.
    towerWearSpoils(hero, run.spoils[floor] ?? const [], data);
    final card = run.taken[floor];
    if (card != null) {
      towerApplyReward(hero, card, data,
          bag: bag, merge: run.mergeRules, oathDie: floor >= dieAt);
    }
    oathDieDue(floor);
    // The boon bought at the stall on this floor's landing (v2.10.0).
    if (run.stallBoons[floor] case final boon?) {
      towerApplyReward(hero, boon, data, bag: bag, merge: run.mergeRules);
    }
    for (final boon in run.stallExtra[floor] ?? const <TowerReward>[]) {
      towerApplyReward(hero, boon, data, bag: bag, merge: run.mergeRules);
    }
    _keep(built, keys[floor], hero);
  }
  // The die the player chose (the floors' heroes are kept on the calling's
  // own, so a new choice rebuilds nothing).
  if (run.dieChoice case final die?) towerRollDie(hero, die, data);
  // A new skill on a face the player chose (tower_skill_face.dart): the
  // lost skills gone, the die in play's faces as set.
  if (run.skillFace) towerApplySkillPlacements(run, hero, data.skills);
  // Rules 11 (towerR11GiftHealth): each gift of a weak branch taken, its
  // share of max health, after the levels and before the bargains' cuts.
  if (run.rules >= towerCallingRules) {
    var share = 0.0;
    for (final card in [
      ...run.taken.values,
      for (final cards in run.levelUps.values) ...cards.nonNulls,
      ...run.stallBoons.values,
      for (final cards in run.stallExtra.values) ...cards,
    ]) {
      share += towerGiftHealthOf(card, data.clans, run.rules);
    }
    if (share > 0) hero.maxHealth += (hero.maxHealth * share).round();
  }
  // The bargains taken (floor events PR 4), after the levels so a later
  // level never gives the cut back: each its point to the calling's damage
  // stat and its max health cut, as saved.
  for (final MapEntry(key: floor, value: cut) in run.bargains.entries) {
    if (cut <= 0) continue;
    // The Cup-Factor's cut (fresher Bargains) pays coins, not a point.
    if (towerBargainCutGivesStat(run, floor)) {
      hero.addAbilities({hero.preferredStat: towerBargainPoints});
    }
    hero.maxHealth = max(1, hero.maxHealth - cut);
  }
  // The Hooded Stranger's blood price (rules 19, tower_stranger.dart): its
  // max health cut, as saved (its hone is TowerRun.smithed's).
  for (final cut in run.bloodCuts.values) {
    if (cut > 0) hero.maxHealth = max(1, hero.maxHealth - cut);
  }
  // Fresher Bargains (tower_bargains.dart): the Croupier's Luck, the
  // Courtier's max health (the Smith's faces are a die upgrade, below).
  towerApplyFreshBargains(run, hero);
  // Rules 10's Grudge (tower_rare_cards.dart): a point to the damage stat a
  // setback and a bargain taken, outside the nudges' caps.
  final grudge = towerGrudgePointsOf(run);
  if (grudge > 0) hero.addAbilities({hero.preferredStat: grudge});
  hero.currentHealth = run.health.clamp(0, hero.maxHealth);
  hero.mana = hero.maxMana;
  // The flask, filled every floor (towerFlaskOf: rules 4's perks too), and
  // the bag the spoils filled.
  hero.potions = towerFlaskOf(run) + run.potions;
  // The faces the climb changed, as Story's die upgrades (the Deaf Smith's
  // Bargain, the coin sink's hones; tower_die_upgrades.dart), on the hero
  // returned only.
  towerApplyDieUpgrades(hero, towerDieUpgradesOf(run, data));
  // Rules 28's one Empty Face (TowerRun.emptyFace): the start dice's.
  if (run.emptyFace) towerApplyEmptyFace(hero);
  // The basic faces as skills (tower_basic_skills.dart): each worth its
  // skill's rank, after the smith's work (a recast face counts as its new
  // kind).
  if (run.basicSkills) towerApplyBasicSkills(hero, data.skills);
  // A hero who cannot cast in a real fight (the Carver, towerCastsSpells)
  // knows no spell: a card taken on a save from before, or a start spell,
  // is never cast by the bot either (#1854).
  if (!towerCastsSpells(run.professionId, run.rules)) hero.knownSpells.clear();
  // The merges' rules (tower_rare_cards.dart, v2.10.449): the merged skill
  // on every face its halves held, last.
  if (run.mergeRules) towerApplyFuseBothFaces(hero, data);
  return hero;
}

/// The heroes built so far, by [TowerData] (towerHeroOf): each floor's,
/// under its key.
final Expando<Map<String, SimCharacter>> _builtHeroes = Expando();

/// The most floors kept for one [TowerData]: a batch of climbs keeps about
/// thirty a climb; past this the oldest go first.
const int _builtHeroesKept = 4096;

void _keep(Map<String, SimCharacter> built, String key, SimCharacter hero) {
  if (built.length >= _builtHeroesKept) built.remove(built.keys.first);
  built[key] = hero.copy();
}

/// What the offer reads of [hero] in [run].
TowerHeroView towerHeroView(TowerRun run, SimCharacter hero) => TowerHeroView(
      raceId: run.raceId,
      professionId: run.professionId,
      clanIds: run.clanIds,
      health: hero.currentHealth,
      maxHealth: hero.maxHealth,
      equippedItemIds: hero.equippedItemIds.toSet(),
      ownedDiceIds: hero.ownedDice.keys.toSet(),
      unlockedSkillIds: hero.unlockedSkillIds,
      knownSpellIds: {for (final s in hero.knownSpells) s.id},
      diceFaces: hero.diceFaces,
      diceSkillAssignments: hero.diceSkillAssignments,
      skillTiers: hero.skillTiers,
      skillFace: run.skillFace,
      basicSkills: run.basicSkills,
      castsSpells: towerCastsSpells(run.professionId, run.rules),
      baseDamage: hero.baseDamage,
      wardRanks: run.wardRanks,
      rankFloor: run.rankFloor,
      // The cards taken, the stall's boons and the cards banished (v2.10.0):
      // none is offered again.
      takenIds: {
        for (final r in run.taken.values)
          if (r.id.isNotEmpty) r.id,
        for (final r in run.stallBoons.values)
          if (r.id.isNotEmpty) r.id,
        for (final cards in run.stallExtra.values)
          for (final r in cards)
            if (r.id.isNotEmpty) r.id,
        // Rules 2's Level Up cards.
        for (final cards in run.levelUps.values)
          for (final r in cards)
            if (r != null && r.id.isNotEmpty) r.id,
        // Rules 4: a gamble's cards and Old friend's gear.
        for (final cards in run.gambles.values)
          for (final r in cards)
            if (r.kind != TowerRewardKind.gamble && r.id.isNotEmpty) r.id,
        if (run.startGear case final gear?) gear.id,
        ...run.banishedIds,
        // Rules 10 (tower_rare_cards.dart): the skills fused away, and with
        // the filler cut the skills the climb almost never deals.
        ...towerFusedSkillsOf(hero),
        if (run.fillerCut && towerPoolTrimOn) ...towerPoolTrim,
      },
    );
