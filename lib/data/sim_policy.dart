// The simulated player's policy (the playthrough simulator): how it plays
// the choices a real player makes between fights -- the gear it wears, the
// die it rolls, the skills it crafts and the clan banner it takes.
//
// [SimPolicy.naive] is the simulator as it always played (every CI band is
// measured with it); [SimPolicy.competent] plays those choices the way a
// competent real player would, so its numbers read as "the game for
// someone who plays it well"; [SimPolicy.typical] sits between them.
import '../combat/people_core.dart'
    show PeopleRule, peopleFaceWorth, peopleRuleOfSkill;
import 'dart:math' show max;

import '../combat/combat_engine.dart'
    show
        applySkillTier,
        channeledPower,
        elementFieldPrefixes,
        elementMultiplierFor;
import '../combat/dice_faces.dart' show isOpenSkillFace, isTowerEmptyFace;
import '../combat/face_element.dart' show faceHitElement;
import '../combat/face_keywords.dart';
import '../combat/gear_effects.dart';
import '../models/ally_state.dart' show equipmentBonusFor;
import 'sim_growth.dart' show simSkillScore;

/// The hero's die is played with the machine (the Tower's bot says so): what
/// the goblin's own face is worth to it (simFaceValue).
bool simGoblinMachinePlays = false;
double simGoblinPartWorth = 3;

/// How the simulated player plays its choices:
/// - [naive]: the simulator's old ways (gear by flat damage plus armor when
///   it comes, the die it starts with or the sage die, the 25%-favour-best
///   banner policy kept to its clan);
/// - [competent]: the best loadout per slot for the build (sets weighed),
///   the best die it owns with the signature skills placed, the merges
///   worth crafting, and the banner that raises its power most without
///   turning a clan it needs Hostile;
/// - [stubborn]: the player who never adapts (docs/proposals/
///   difficulty-pass.md): it recruits and seats companions as the
///   competent one does, takes the naive banners, buys spellbooks and
///   potions, but keeps its starting die and its starting gear for the
///   whole run (no piece worn, no die bought). The gap between it and
///   [competent] is what the gear and the dice are worth;
/// - [typical]: a real player who takes what is plainly better and
///   nothing more (docs/simulation/typical-player.md). It plays the naive
///   banners and shops (potions, gear by flat damage plus armor) and
///   recruits and seats companions as [stubborn] does; it wears a piece
///   it finds (loot, a scene's or a quest's item) when its flat attack
///   plus armor beats the worn one's ([simFlatGearScore]); and it rolls a
///   die it owns or buys when its average roll ([simDieValue]) beats the
///   one in play by [simTypicalDieMargin], with no trial fights. No sets
///   weighed, no merges.
enum SimPolicy { naive, competent, stubborn, typical }

/// A piece's worth to the typical (and the naive) player: its flat attack
/// plus armor, -1 for no piece.
int simFlatGearScore(Map<String, dynamic>? item) => item == null
    ? -1
    : ((item['attackDamage'] as num?)?.toInt() ?? 0) +
        ((item['armor'] as num?)?.toInt() ?? 0);

/// How much more a die's average roll ([simDieValue]) must be worth than
/// the one in play's for the typical player to roll it, or buy it: a
/// plainly better die, not a rounding.
const double simTypicalDieMargin = 0.25;

/// One clan offer as the run took it: when ([chapter], [source]: level,
/// boss, chapter, tome...), the banners offered (`clan:kind:gift`), the one
/// [taken] and [reason], why.
class SimOfferPick {
  const SimOfferPick({
    required this.chapter,
    required this.source,
    required this.offered,
    required this.taken,
    required this.reason,
  });

  final int chapter;
  final String source;
  final List<String> offered;
  final String taken;
  final String reason;

  /// The report's line.
  String get line =>
      'Ch$chapter $source: [${offered.join(' | ')}] -> $taken ($reason)';
}

// --- Gear --------------------------------------------------------------------

/// What a loadout is worth in a fight, in "one point of damage on every
/// hit" units: its flat attack and armor (sets' tiers included), a little
/// for its elemental bonuses and resists (they count only on a matching
/// face or blow), and the uniques' and sets' crit, dodge, block,
/// lifesteal, thorns, mana on hit and second wind. [caster]: a character
/// with spells, for whom mana on hit is worth more.
double simLoadoutValue(
  Iterable<String> loadout,
  Map<String, dynamic> items,
  Map<String, ItemSet> sets, {
  bool caster = false,
}) {
  final ids = loadout.toList();
  int sum(String field) => equipmentBonusFor(ids, items, field);
  final gear = gearEffectsFor(ids, items, sets);
  var elemental = 0, resist = 0;
  for (final prefix in elementFieldPrefixes.values) {
    elemental += sum('${prefix}DmgBonus');
    resist += sum('${prefix}Resist');
  }
  return (sum('attackDamage') + gear.attackDamage) * 1.0 +
      (sum('armor') + gear.armor) * 0.8 +
      elemental * 0.3 +
      resist * 0.1 +
      (gear.critChance + gear.dodgeChance + gear.blockChance) * 0.08 +
      gear.lifestealPercent * 0.05 +
      gear.thornsPercent * 0.03 +
      gear.manaOnHit * (caster ? 0.5 : 0.1) +
      (gear.secondWind ? 2 : 0);
}

/// The loadout (slot -> item) a competent player wears out of [owned] and
/// what is [worn]: per slot the piece that raises [simLoadoutValue] most,
/// slot after slot until nothing changes, then each set tried whole (two
/// pieces swapped at once, which one slot at a time never sees) and kept
/// when the set's bonus beats the single upgrades it replaces. [canWear]
/// is the stat requirement; a worn piece is never taken off for nothing.
Map<String, String> simBestLoadout({
  required Map<String, String> worn,
  required Iterable<String> owned,
  required Map<String, dynamic> items,
  required Map<String, ItemSet> sets,
  required bool Function(Map<String, dynamic> item) canWear,
  bool caster = false,
}) {
  final bySlot = <String, List<String>>{};
  for (final id in {...owned, ...worn.values}.toList()..sort()) {
    final item = items[id];
    if (item is! Map<String, dynamic> || item['isEquippable'] != true) {
      continue;
    }
    final slot = item['equipSlot']?.toString() ?? '';
    if (slot.isEmpty || !canWear(item)) continue;
    bySlot.putIfAbsent(slot, () => []).add(id);
  }
  var best = <String, String>{
    for (final MapEntry(:key, :value) in worn.entries)
      if (bySlot[key]?.contains(value) ?? false) key: value,
  };
  double value(Map<String, String> l) =>
      simLoadoutValue(l.values, items, sets, caster: caster);
  void climb() {
    for (var pass = 0; pass < 4; pass++) {
      var moved = false;
      for (final slot in bySlot.keys.toList()..sort()) {
        var bestValue = value(best);
        for (final id in bySlot[slot]!) {
          if (best[slot] == id) continue;
          final tried = {...best, slot: id};
          final v = value(tried);
          if (v > bestValue + 1e-9) {
            best = tried;
            bestValue = v;
            moved = true;
          }
        }
      }
      if (!moved) return;
    }
  }

  climb();
  for (final set in sets.values) {
    final tried = {...best};
    for (final id in set.itemIds) {
      final item = items[id] as Map<String, dynamic>?;
      final slot = item?['equipSlot']?.toString() ?? '';
      if (bySlot[slot]?.contains(id) ?? false) tried[slot] = id;
    }
    if (value(tried) > value(best) + 1e-9) best = tried;
  }
  climb();
  return best;
}

// --- The die -----------------------------------------------------------------

bool _isManaSkill(Map<String, dynamic> skills, String skillId) {
  final skill = skills[skillId] as Map<String, dynamic>?;
  return ((skill?['damageMultiplier'] as num?)?.toDouble() ?? 1) <= 0;
}

/// Every learned skill of [unlocked] on [faces]' open Skill faces, the best
/// on them: a mana skill on a face ([current]) keeps it, the rest go by
/// [simSkillScore] (ties by id). The simulator's assignment
/// (SimGrowth.assignSkills).
///
/// [tiers] (the Tower's rank-ups, v2.4.0; the story's simulator has none):
/// a skill ranked up (tier above 0, a mana skill too) is placed before any
/// skill with no tier, the ranked by their score at their tier, so a tier
/// once given keeps its face while the die has one (#1147: a later skill,
/// or the die rolled afresh, no longer pushes it off).
///
/// [taken]: faces already spoken for (a skill the player set there): left
/// out, no skill dealt to them (#1795).
Map<String, String> simSkillAssignments({
  required List<Map<String, dynamic>> faces,
  required Map<String, String> current,
  required Iterable<String> unlocked,
  required Map<String, dynamic> skills,
  Map<String, int> tiers = const {},
  Set<int> taken = const {},
  bool rankFloor = false,
  int baseDamage = 0,
}) {
  final open = [
    for (var i = 0; i < faces.length; i++)
      if (isOpenSkillFace(faces[i]) &&
          !isTowerEmptyFace(faces[i]) &&
          !taken.contains(i))
        i,
    // Rules 28's Empty Face last: the technique's face keeps its skill.
    for (var i = 0; i < faces.length; i++)
      if (isTowerEmptyFace(faces[i]) && !taken.contains(i)) i,
  ];
  final assignments = <String, String>{};
  final placed = <String>{};
  for (final i in open) {
    final id = current['$i'];
    if (id != null && _isManaSkill(skills, id)) {
      assignments['$i'] = id;
      placed.add(id);
    }
  }
  int tier(String id) => tiers[id] ?? 0;
  double score(String id) =>
      simSkillScore(applySkillTier(skills[id] as Map<String, dynamic>, tier(id),
          rankFloor: rankFloor, baseDamage: baseDamage));
  final ranked = [
    for (final id in unlocked)
      if (!placed.contains(id) &&
          (tier(id) > 0 || !_isManaSkill(skills, id)) &&
          skills[id] is Map<String, dynamic>)
        id,
  ]..sort((a, b) {
      final byRank = (tier(b) > 0 ? 1 : 0).compareTo(tier(a) > 0 ? 1 : 0);
      if (byRank != 0) return byRank;
      final byScore = score(b).compareTo(score(a));
      return byScore != 0 ? byScore : a.compareTo(b);
    });
  var next = 0;
  for (final i in open) {
    if (assignments.containsKey('$i')) continue;
    if (next >= ranked.length) break;
    assignments['$i'] = ranked[next++];
  }
  return assignments;
}

/// The fights a competent player's die trial plays with each die (the die
/// in play and the one it would switch to), on the same seeds.
const int simDieTrialFights = 12;

/// What a roll of the die is worth on average (faces by their weight), in
/// the same units as [simLoadoutValue]: an Attack face the character's
/// [damage] plus its value, a Skill face [damage] plus what its skill adds
/// ([simSkillScore]; the assigned one, else its own, else Heavy Attack), a
/// Defend face most of its block, a Heal face most of its mending, a Mana
/// face (and a mana skill) only for a [caster].
double simDieValue(
  List<Map<String, dynamic>> faces,
  Map<String, String> assignments,
  Map<String, dynamic> skills, {
  required int damage,
  bool caster = false,
  int maxHealth = 0,
}) {
  var total = 0.0, weights = 0.0;
  for (var i = 0; i < faces.length; i++) {
    final w = (faces[i]['weight'] as num?)?.toDouble() ?? 1.0;
    total += w *
        simFaceValue(faces, i, assignments, skills,
            damage: damage, caster: caster, maxHealth: maxHealth);
    weights += w;
  }
  return weights <= 0 ? 0 : total / weights;
}

// What the face keywords are worth in the simulator's fights (v1.1010,
// measured on 100 typical + 100 competent runs, seed 1; see
// docs/simulation/sim-truth.md).

/// Other foes standing when the hero strikes, on average: what a Cleave
/// splash reaches.
const double simCleaveOthers = 0.17;

/// The share of a strike a raised guard, a guard's cover and an Armored
/// hide take off, on average: what a Pierce keeps.
const double simPierceKept = 0.02;

/// Rounds in a fight, on average: how often a Growth face is played.
const double simFightRounds = 6.8;

/// The hero's max health per point of damage, on average across the
/// chapters (6.0 to 7.5): what a Pain strike's health costs.
const double simHealthPerDamage = 6.5;

/// What a point of health is worth in [simDieValue]'s units (a Heal face's).
const double _simHealthWorth = 0.7;

/// What face [i] of [faces] is worth when it lands, in [simDieValue]'s
/// units ([simDieValue] is their weighted mean), its keywords counted as
/// the fights play them: a Pain strike twice the blow less the health it
/// costs ([maxHealth], else [simHealthPerDamage] times [damage]); a
/// Cleave strike its splash on the foes standing beside the target
/// ([simCleaveOthers]); a Pierce strike what a guard would have taken
/// ([simPierceKept]); Steady its +[steadyBonus]; Growth the mean of what
/// it gains over a fight ([simFightRounds]). Echo counts as the face.
double simFaceValue(
  List<Map<String, dynamic>> faces,
  int i,
  Map<String, String> assignments,
  Map<String, dynamic> skills, {
  required int damage,
  bool caster = false,
  int maxHealth = 0,
}) {
  final face = faces[i];
  final keywords = faceKeywordsOf(face);
  var v = (face['value'] as num?)?.toDouble() ?? 0;
  final type = face['type']?.toString();
  // Steady and Growth on the face's own number (an Attack, Defend or Heal
  // face, as the fights apply them).
  if (type == 'Attack' || type == 'Defend' || type == 'Heal') {
    if (keywords.contains(FaceKeyword.steady)) v += steadyBonus;
    if (keywords.contains(FaceKeyword.growth)) {
      v += _simGrowthMean(faces, i);
    }
  }
  double strike(double blow) {
    var worth = blow;
    if (keywords.contains(FaceKeyword.pain)) {
      final health =
          maxHealth > 0 ? maxHealth.toDouble() : damage * simHealthPerDamage;
      worth = blow * painDamageMultiplier -
          painHealthShare * health * _simHealthWorth;
    }
    if (keywords.contains(FaceKeyword.cleave)) {
      worth += blow * cleaveSplashShare * simCleaveOthers;
    }
    if (keywords.contains(FaceKeyword.pierce)) worth += blow * simPierceKept;
    return worth;
  }

  // A skill set on a basic face, as the fight plays it (resolvePlayerFace):
  // the skill at channeled power, an Attack face still striking at least
  // its own blow and a Heal face still healing at least its own amount.
  // Until v2.10.440 this rated the face alone, so the preselected face
  // (towerBestSkillFace) never chose a plain face and overwrote a skill
  // instead (QA's play of 2.10.411).
  final held = assignments['$i'] ?? '';
  if (held.isNotEmpty &&
      (type == 'Attack' ||
          type == 'Defend' ||
          type == 'Heal' ||
          type == 'Mana')) {
    final own = switch (type) {
      'Attack' => strike(damage + v),
      'Defend' => v * 0.8,
      'Heal' => v * 0.7,
      _ => caster ? v * 1.5 : 0.0,
    };
    final skill = _isManaSkill(skills, held)
        ? (caster ? 2.0 : 0.0)
        : strike(damage + simSkillScore(skills[held] as Map<String, dynamic>?));
    final cast = skill * channeledPower;
    return type == 'Attack' || type == 'Heal' ? max(cast, own) : cast;
  }
  return switch (type) {
    'Attack' => strike(damage + v),
    'Defend' => v * 0.8,
    'Heal' => v * 0.7,
    'Mana' => caster ? v * 1.5 : 0.0,
    'Skill' => () {
        final linked = face['linkedSkillID']?.toString() ?? '';
        final id =
            assignments['$i'] ?? (linked.isEmpty ? 'heavy_attack' : linked);
        // Rules 28's Empty Face with nothing set: it casts nothing.
        if (id == 'tower_blank') return 0.0;
        // A people skill (rules 39): its rule's worth, the pending part
        // counted.
        if (peopleRuleOfSkill(skills[id] as Map?) case final rule?) {
          final calling =
              (skills[id] as Map?)?['restrictedProfessionID'] as String?;
          // The goblin's machine (rules 40): the plain hit, and a part more.
          if (simGoblinMachinePlays && rule == PeopleRule.goblin) {
            return strike(damage.toDouble()) + simGoblinPartWorth;
          }
          return peopleFaceWorth(rule, damage,
              ranger: calling == 'ranger',
              rogue: calling == 'rogue',
              cleric: calling == 'cleric',
              mage: calling == 'mage');
        }
        if (_isManaSkill(skills, id)) return caster ? 2.0 : 0.0;
        return strike(
            damage + simSkillScore(skills[id] as Map<String, dynamic>?));
      }(),
    _ => 0.0,
  };
}

/// What a Growth face [i] of [faces] adds on average when it lands: it is
/// played [simFightRounds] times its share of the die's weight in a fight,
/// and each play after the first is [growthStep] stronger than the last.
double _simGrowthMean(List<Map<String, dynamic>> faces, int i) {
  var total = 0.0;
  for (final f in faces) {
    total += (f['weight'] as num?)?.toDouble() ?? 1.0;
  }
  if (total <= 0) return 0;
  final uses = simFightRounds *
      ((faces[i]['weight'] as num?)?.toDouble() ?? 1.0) /
      total;
  return uses <= 1 ? 0 : growthStep * (uses - 1) / 2;
}

/// The element face [i] of [faces] strikes with, its skill's own first
/// (faceHitElement); null for a face that strikes nothing.
String? _simFaceElement(List<Map<String, dynamic>> faces, int i,
    Map<String, String> assignments, Map<String, dynamic> skills) {
  final face = faces[i];
  final type = face['type']?.toString() ?? '';
  if (type != 'Attack' && type != 'Skill') return null;
  final linked = face['linkedSkillID']?.toString() ?? '';
  final id = assignments['$i'] ?? (linked.isEmpty ? 'heavy_attack' : linked);
  return faceHitElement(type, face['element']?.toString() ?? '', skills[id]);
}

/// The mean element multiplier (weakness, resistance) of [element] over
/// [foes].
double _simElementFactor(String element, List<Map<String, dynamic>> foes) {
  var sum = 0.0;
  for (final f in foes) {
    sum += elementMultiplierFor(f, element);
  }
  return sum / foes.length;
}

/// Whether a striking face of [faces] carries an element one of [foes] is
/// weak to (the die the fight setup screen stars).
bool simDieHitsWeakness(
    List<Map<String, dynamic>> faces,
    Map<String, String> assignments,
    Map<String, dynamic> skills,
    List<Map<String, dynamic>> foes) {
  for (var i = 0; i < faces.length; i++) {
    final element = _simFaceElement(faces, i, assignments, skills);
    if (element == null) continue;
    if (foes.any((f) => elementMultiplierFor(f, element) > 1.0)) return true;
  }
  return false;
}

/// [simDieValue] against [foes]: each striking face's worth times its
/// element's mean multiplier over them (x3 a weakness, x0.5 a
/// resistance); the other faces as they are.
double simDieValueAgainst(
  List<Map<String, dynamic>> faces,
  Map<String, String> assignments,
  Map<String, dynamic> skills,
  List<Map<String, dynamic>> foes, {
  required int damage,
  bool caster = false,
  int maxHealth = 0,
}) {
  var total = 0.0, weights = 0.0;
  for (var i = 0; i < faces.length; i++) {
    final w = (faces[i]['weight'] as num?)?.toDouble() ?? 1.0;
    final element = _simFaceElement(faces, i, assignments, skills);
    final factor = element == null || foes.isEmpty
        ? 1.0
        : _simElementFactor(element, foes);
    total += w *
        factor *
        simFaceValue(faces, i, assignments, skills,
            damage: damage, caster: caster, maxHealth: maxHealth);
    weights += w;
  }
  return weights <= 0 ? 0 : total / weights;
}

/// Whether [die] (a dice.json record) is one the character may roll: no
/// profession or race listed, or its own among them.
bool simCanUseDie(Map<String, dynamic> die,
    {required String professionId, required String raceId}) {
  final professions = [
    for (final p in (die['professions'] as List?) ?? const []) p.toString(),
  ];
  final races = [
    for (final r in (die['races'] as List?) ?? const []) r.toString(),
  ];
  return (professions.isEmpty || professions.contains(professionId)) &&
      (races.isEmpty || races.contains(raceId));
}

/// The skill_merges.json recipes a competent player crafts at the
/// Skillwright knowing [unlocked], best first: one whose result, put on
/// the die in place of its two inputs, raises [simDieValue] (the inputs are
/// consumed, so a merge that empties a face or loses a better skill is
/// left alone). Returns the recipe's (inputs, result), or null.
({List<String> inputs, String result})? simMergeWorthIt({
  required Map<String, dynamic> merges,
  required Set<String> unlocked,
  required List<Map<String, dynamic>> faces,
  required Map<String, String> current,
  required Map<String, dynamic> skills,
  required int damage,
  bool caster = false,
}) {
  double valueWith(Set<String> known) => simDieValue(
      faces,
      simSkillAssignments(
          faces: faces, current: current, unlocked: known, skills: skills),
      skills,
      damage: damage,
      caster: caster);
  final now = valueWith(unlocked);
  ({List<String> inputs, String result})? best;
  var bestValue = now + 0.01;
  for (final key in merges.keys.toList()..sort()) {
    final recipe = merges[key];
    if (recipe is! Map) continue;
    final inputs = [
      for (final id in (recipe['inputSkillIDs'] as List?) ?? const [])
        id.toString(),
    ];
    final result = recipe['resultSkillID']?.toString() ?? key;
    if (inputs.isEmpty ||
        unlocked.contains(result) ||
        skills[result] is! Map<String, dynamic> ||
        !inputs.every(unlocked.contains)) {
      continue;
    }
    final v = valueWith({...unlocked.difference(inputs.toSet()), result});
    if (v > bestValue) {
      bestValue = v;
      best = (inputs: inputs, result: result);
    }
  }
  return best;
}
