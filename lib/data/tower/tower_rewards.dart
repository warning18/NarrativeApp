// The Tower's rewards (docs/proposals/tower-mechanics.md §5). From v1.860
// (the main game's earning offers, the user's call): every floor won drops
// the story's spoils chest (its gear and potions, never its gold), a boon
// floor (towerBoonFloors) offers a choose-one of a skill, a die and a
// spell, and a clan may offer its oath after the spoils. All drawn from the
// floor's own streams.

import 'dart:math';

import '../../combat/combat_engine.dart'
    show applySkillTier, maxSkillTier, skillPowerAt;
import '../../combat/loot_box.dart';
import '../sim_growth.dart' show simSkillScore;
import '../sim_policy.dart' show simSkillAssignments;
import 'tower_basic_skills.dart' show basicSkillsOf, towerBasicRankUps;
import 'tower_clans.dart';
import 'tower_floors.dart';
import 'tower_rare_cards.dart' show towerSecondHalfChance;
import 'tower_tables.dart';
import '../../combat/carver_core.dart' show carverCoreFor;

/// One card: what it gives. [id] is the item, die, skill or spell (empty
/// for a heal, and for a clan gift that is a stat point); [amount] is a
/// heal's percent of max health, or a clan gift's stat points. [clan] is
/// the clan whose gift it is (a skill or a rank-up of the clans' offers,
/// docs/simulation/tower-clan-offers.md), '' for any other card: taken,
/// it moves the run's standing (towerStandingOf). Saved only when set, so
/// a card saved before reads as no clan's.
class TowerReward {
  const TowerReward(this.kind, {this.id = '', this.amount = 0, this.clan = ''});

  factory TowerReward.fromJson(Map<String, dynamic> json) =>
      tryFromJson(json) ??
      (throw FormatException('Unknown Tower card kind', json['kind']));

  /// A saved card, or null when [json] is not one or names a kind this
  /// version doesn't know (a save from a later version, a kind retired):
  /// a save drops that card rather than the climb.
  static TowerReward? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final kind = towerEnumOrNull(TowerRewardKind.values, json['kind']);
    if (kind == null) return null;
    return TowerReward(
      kind,
      id: json['id']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      clan: json['clan']?.toString() ?? '',
    );
  }

  final TowerRewardKind kind;
  final String id;
  final int amount;
  final String clan;

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        if (id.isNotEmpty) 'id': id,
        if (amount != 0) 'amount': amount,
        if (clan.isNotEmpty) 'clan': clan,
      };

  @override
  bool operator ==(Object other) =>
      other is TowerReward &&
      other.kind == kind &&
      other.id == id &&
      other.amount == amount &&
      other.clan == clan;

  @override
  int get hashCode => Object.hash(kind, id, amount, clan);

  @override
  String toString() => 'TowerReward(${kind.name}${id.isEmpty ? '' : ' $id'}'
      '${amount == 0 ? '' : ' $amount'}${clan.isEmpty ? '' : ' @$clan'})';
}

/// What the offer needs to know of the hero.
class TowerHeroView {
  const TowerHeroView({
    required this.raceId,
    required this.professionId,
    this.clanIds = const [],
    required this.health,
    required this.maxHealth,
    this.equippedItemIds = const {},
    this.ownedDiceIds = const {},
    this.unlockedSkillIds = const {},
    this.knownSpellIds = const {},
    this.takenIds = const {},
    this.diceFaces = const [],
    this.diceSkillAssignments = const {},
    this.skillTiers = const {},
    this.skillFace = false,
    this.basicSkills = false,
    this.castsSpells = true,
    this.baseDamage = 0,
    this.wardRanks = false,
    this.rankFloor = false,
  });

  /// The climb's rank floor (TowerRun.rankFloor), read by towerRankGains.
  final bool rankFloor;

  /// The climb's ward ranks (TowerRun.wardRanks): a ward's rank raises its
  /// block (applySkillTier), read by towerRankGains.
  final bool wardRanks;

  /// The hero's base damage: what a rank-up's main number is read with
  /// (skillPowerAt; the rank-up measure's r2).
  final int baseDamage;

  /// The hero can cast a spell in a real fight ([towerCastsSpells]): no
  /// spell card is dealt to a hero who cannot (#1854: the Carver's Fury row
  /// stands where the Spells button is).
  final bool castsSpells;

  /// The basic faces are skills (tower_basic_skills.dart): a rank-up card
  /// may raise the basic skill of a numbered face on the die.
  final bool basicSkills;

  /// The climb plays a new skill on a face the player chooses
  /// (tower_skill_face.dart): a skill card stays a skill while a face can
  /// take it.
  final bool skillFace;

  final String raceId;
  final String professionId;

  /// The clans sworn, the first (the main one) first (v1.855).
  final List<String> clanIds;

  /// The main clan, '' while none is sworn.
  String get clanId => clanIds.isEmpty ? '' : clanIds.first;
  final int health;
  final int maxHealth;
  final Set<String> equippedItemIds;
  final Set<String> ownedDiceIds;
  final Set<String> unlockedSkillIds;
  final Set<String> knownSpellIds;

  /// The ids of every card taken this run (none is offered twice).
  final Set<String> takenIds;

  /// The die in play's faces and the skills on them (face index -> skill
  /// id), and the tiers of the skills ranked up (v2.4.0): a skill card
  /// that would land on no face is a rank-up instead ([towerRankUpFor]).
  final List<Map<String, dynamic>> diceFaces;
  final Map<String, String> diceSkillAssignments;
  final Map<String, int> skillTiers;
}

/// The skill a rank-up card raises instead of [skillId] (v2.4.0, brief 2 of
/// docs/simulation/tower-roguelike-briefs.md), or null when [skillId]
/// would sit on a face of [hero]'s die (simSkillAssignments with the
/// hero's tiers, as it is placed when taken) or no skill on the die has a
/// tier left: the best of the skills on the die now (simSkillScore at its
/// tier, ties by id) below [maxSkillTier], none of [besides] (the rank-ups
/// already on the table) while one is left. Only a skill on the die (the
/// user's call, #1147), and the skill it raises stays there: the ranked
/// keep their faces when the die's skills are placed again. With none to
/// raise (every skill on the die at the last tier, or none on it) the card
/// stays the skill card it was.
String? towerRankUpFor(
  String skillId,
  TowerHeroView hero,
  Map<String, dynamic> skills, {
  Set<String> besides = const {},
}) {
  final ups = towerRankUpsFor(skillId, hero, skills);
  if (ups == null || ups.isEmpty) return null;
  for (final id in ups) {
    if (!besides.contains(id)) return id;
  }
  return ups.first;
}

/// Whether ranking [id] up once more raises its main number for [hero]
/// (skillPowerAt, at the hero's base damage): always on rules 33
/// (TowerRun.rankFloor).
bool towerRankGains(
  String id,
  TowerHeroView hero,
  Map<String, dynamic> skills,
) {
  final skill = skills[id];
  if (skill is! Map<String, dynamic>) return true;
  // A basic skill's rank adds one to every face of its kind (its rank die
  // says "+1 damage"): it always gains.
  if (basicSkillsOf(skills).containsValue(id)) return true;
  final t = hero.skillTiers[id] ?? 0;
  final now = skillPowerAt(
    skill,
    t,
    baseDamage: hero.baseDamage,
    wardRanks: hero.wardRanks,
    rankFloor: hero.rankFloor,
  );
  final next = skillPowerAt(
    skill,
    t + 1,
    baseDamage: hero.baseDamage,
    wardRanks: hero.wardRanks,
    rankFloor: hero.rankFloor,
  );
  if (now == null || next == null) return false;
  return next.value > now.value;
}

/// The skills on [hero]'s die a rank-up card could raise instead of
/// [skillId], best first ([towerRankUpFor]'s order); null when [skillId]
/// would sit on a face of the die (the card stays a skill card), empty
/// when no skill on the die has a tier left (so does it).
List<String>? towerRankUpsFor(
  String skillId,
  TowerHeroView hero,
  Map<String, dynamic> skills,
) {
  if (hero.diceFaces.isEmpty) return null;
  // A new skill on a chosen face: a skill while any face can take it.
  final placed = simSkillAssignments(
    faces: hero.diceFaces,
    current: hero.diceSkillAssignments,
    unlocked: {...hero.unlockedSkillIds, skillId},
    skills: skills,
    tiers: hero.skillTiers,
    rankFloor: hero.rankFloor,
    baseDamage: hero.baseDamage,
  );
  if (placed.values.contains(skillId)) return null;
  double score(String id) => simSkillScore(
        applySkillTier(
          skills[id] as Map<String, dynamic>,
          hero.skillTiers[id] ?? 0,
          rankFloor: hero.rankFloor,
          baseDamage: hero.baseDamage,
        ),
      );
  return [
    for (final id in hero.diceSkillAssignments.values.toSet())
      if (skills[id] is Map<String, dynamic> &&
          (hero.skillTiers[id] ?? 0) < maxSkillTier &&
          // A skill no hero earns in the Tower (a foe's, held from a climb
          // saved before v2.10.382): kept, never raised (v2.10.385).
          towerSkillRaisable(skills[id] as Map))
        id,
  ]
    ..sort((a, b) {
      final byScore = score(b).compareTo(score(a));
      return byScore != 0 ? byScore : a.compareTo(b);
    })
    // The basic faces as skills: their skills after the die's own.
    ..addAll(
      hero.basicSkills
          ? towerBasicRankUps(hero.diceFaces, skills, hero.skillTiers)
          : const [],
    )
    // Rules 33 (TowerRun.rankFloor): a rank that still raises nothing (a
    // skill with no main number, Winter's Hush) is not offered.
    ..removeWhere((id) => hero.rankFloor && !towerRankGains(id, hero, skills));
}

/// How many skills one card of a table tries before it is left off: each
/// further one a rank-up already on the table pushed aside (a die with
/// fewer skills to rank than the table has cards).
const int towerCardTries = 6;

/// The highest rarity step ([towerRarityOdds]' last).
const int maxRarityStep = 3;

/// The rarity step (0..3) a card of [floor] draws with [random].
int towerRarityStep(int floor, Random random) {
  final band = ((floor - 1) ~/ 10).clamp(0, towerRarityOdds.length - 1);
  final odds = towerRarityOdds[band];
  var roll = random.nextDouble();
  var step = odds.length - 1;
  for (var i = 0; i < odds.length; i++) {
    if (roll < odds[i]) {
      step = i;
      break;
    }
    roll -= odds[i];
  }
  final kind = towerBudgetOf(floor).kind;
  return kind == TowerFloorKind.fight ? step : min(step + 1, odds.length - 1);
}

bool _allowsAny(List? list, String id) =>
    list == null || list.isEmpty || list.map((e) => e.toString()).contains(id);

/// The clan's own die (dice.json `clan`), or null.
String? towerClanDieOf(String clanId, Map<String, dynamic> dice) {
  for (final MapEntry(:key, :value) in dice.entries) {
    if (value is Map && value['clan']?.toString() == clanId) return key;
  }
  return null;
}

/// Whether die [dieId] of [dice] has an Ink face (a `Mana` face): a
/// caster's spells are paid from it. Four of the six clan dice have none
/// (Ossuary, Tally, Lantern, Cinder): the card says so to a caster (#1861).
bool towerDieHasInk(String dieId, Map<String, dynamic> dice) {
  final faces = (dice[dieId] as Map?)?['faces'];
  return faces is List &&
      faces.any((f) => f is Map && f['type']?.toString() == 'Mana');
}

/// The cards on the table after floor [floor] is won (v1.860): on a boon
/// floor ([towerBoonFloors]) a skill, a die and a spell, one of each while
/// each has one to give. On another, the clans (docs/simulation/
/// tower-clan-offers.md): always when [clansDue] (the first floor won),
/// else on [towerOathChance] of the floors (the oath's stream, as the oath
/// came before), up to [towerSuitorsPerOffer] clans of [clanPool], each a
/// gift ([towerClanGiftFor]); and, whenever [oathOpen] (no oath sworn yet:
/// one a run, the user's call), the oath of each clan of [clanPool] at
/// [towerOathStep] in [standing] (a card of its own, first, beside the
/// gifts or alone); from [towerPityOathFloor], with none of those due, the
/// oath of the highest-standing clan ([towerPityOathClan]). Often nothing:
/// the floor's spoils ([towerSpoilsFor]) are its reward. At Heat [heat]
/// (TowerRun.heat), Pyre's boon floors, empty floors and late oath
/// (towerBoonFloorsOf, towerHeatEmptyFloorsOf, towerPityOathFloorOf).
///
/// Coins and perks (v2.10.0, docs/simulation/tower-coins.md): [random], when
/// given, draws the cards in place of the floor's offer stream (a reroll's,
/// a stall's); [avoid] are ids kept off the table while others are left (a
/// reroll's last cards); [boon] deals a boon's three whatever the floor (the
/// stall's, even on Pyre's empty floors); a boon table gets [extraSkills]
/// more skill cards (Fourth card) and its skills [rarityBonus] rarity steps
/// up (Keen eye); the late oath comes [oathSooner] floors sooner (Early word).
///
/// Every card of a table is a different gift, and a boon's or the clans'
/// table always deals three (v2.10.18, the user's call "Always three"):
/// when the draws come short, a clan left without a card tries all its
/// gifts, then a clan of the pool not dealt, then a boon card (a skill, a
/// die, a spell) takes the place. Only a short table draws more.
///
/// On rules [rules] 6 and up (towerRetuneRules, docs/proposals/
/// tower-plan-rules6.md N5) the Level Up table's third place deals a spell
/// only (the die was a trap: forced, it cost 4 points of top); when no
/// spell is left, the fill deals a skill, then a spell, and a die only when
/// nothing else is left, so the table still deals three.
/// A skill of [pool] whose recipe partner [hero] holds (not taken), drawn
/// with [random] on [towerSecondHalfChance] of the draws; null otherwise,
/// or with no [partners] (a climb without the merges' rules,
/// tower_rare_cards.dart's towerMergePartnersOf). The chance is drawn only
/// when such a skill is in [pool].
String? towerSecondHalfPick(
  Iterable<String> pool,
  TowerHeroView hero,
  Random random,
  Map<String, Set<String>> partners,
) {
  if (partners.isEmpty) return null;
  final halves = [
    for (final id in pool)
      if (!hero.takenIds.contains(id) &&
          (partners[id] ?? const <String>{}).any(
            hero.unlockedSkillIds.contains,
          ))
        id,
  ]..sort();
  if (halves.isEmpty || random.nextDouble() >= towerSecondHalfChance) {
    return null;
  }
  return halves[random.nextInt(halves.length)];
}

/// Whether a hero of [professionId] on a climb of [rules] is dealt and
/// knows spells: not the Carver on rules [towerCarverNoSpellsRules] and up,
/// whose Fury row stands where the mana row and its Spells button are
/// (#1854). The deal, the hero and the bot follow it; a climb begun before
/// keeps its spells.
bool towerCastsSpells(String professionId, int rules) =>
    !(carverCoreFor(professionId) && rules >= towerCarverNoSpellsRules);

List<TowerReward> towerOfferFor({
  required int seed,
  required int floor,
  required TowerHeroView hero,
  List<String> clanPool = const [],
  Map<String, int> standing = const {},
  Map<String, int>? oathStanding,
  int oathStep = towerOathStep,
  bool oathOpen = true,
  bool clansDue = false,
  int heat = 0,
  TowerClanTables clans = const TowerClanTables(),
  required Map<String, dynamic> items,
  required Map<String, dynamic> dice,
  required Map<String, dynamic> skills,
  required Map<String, dynamic> spells,
  Random? random,
  Set<String> avoid = const {},
  bool boon = false,
  int extraSkills = 0,
  int rarityBonus = 0,
  int oathSooner = 0,
  bool levelUp = false,
  bool levelUpOaths = true,
  int rules = 1,
  Map<String, Set<String>> halves = const {},
}) {
  final spellSlot = levelUp && rules >= towerRetuneRules;
  final drawn = random ?? towerRandom(seed, floor, TowerStream.offer);

  String? pick(List<String> pool) {
    final fresh = [
      for (final id in pool)
        if (!hero.takenIds.contains(id)) id,
    ]..sort();
    final kept = [
      for (final id in fresh)
        if (!avoid.contains(id)) id,
    ];
    final from = kept.isEmpty ? fresh : kept;
    return from.isEmpty ? null : from[drawn.nextInt(from.length)];
  }

  // [ids] not taken, in an order drawn with [drawn], those of [avoid]
  // after the others.
  List<String> drawnOrder(Iterable<String> ids) {
    final fresh = [
      for (final id in ids.toSet())
        if (!hero.takenIds.contains(id)) id,
    ]
      ..sort()
      ..shuffle(drawn);
    return [
      for (final id in fresh)
        if (!avoid.contains(id)) id,
      for (final id in fresh)
        if (avoid.contains(id)) id,
    ];
  }

  bool inPool(String key, Object? value, int step, Set<String> besides) =>
      towerSkillInPool(hero, key, value, step, besides);

  // A skill of the Tower's pool at the floor's rarity (or below), none of
  // [besides].
  String? poolSkill({Set<String> besides = const {}}) {
    for (var step = min(
      towerRarityStep(floor, drawn) + rarityBonus,
      maxRarityStep,
    );
        step >= 0;
        step--) {
      final stepPool = [
        for (final MapEntry(:key, :value) in skills.entries)
          if (inPool(key, value, step, besides)) key,
      ];
      // The merges' rules (v2.10.449): a second half on a quarter of the
      // draws.
      final half = towerSecondHalfPick(stepPool, hero, drawn, halves);
      if (half != null && !avoid.contains(half)) return half;
      final id = pick(stepPool);
      if (id != null) return id;
    }
    return null;
  }

  // Every skill of the pool at the floor's rarity or below, none of
  // [besides], in a drawn order (the ones of [avoid] last): a fill's
  // candidates ("Always three", below).
  List<String> poolSkillsAll(Set<String> besides) {
    final top = min(towerRarityStep(floor, drawn) + rarityBonus, maxRarityStep);
    return drawnOrder([
      for (var step = top; step >= 0; step--)
        for (final MapEntry(:key, :value) in skills.entries)
          if (inPool(key, value, step, besides)) key,
    ]);
  }

  TowerReward? cardOf(String id, List<TowerReward> table, {String clan = ''}) =>
      towerCardOf(hero, skills, id, table, clan: clan);

  // [besides]: the dice and spells already on the table (a fill's draw).
  TowerReward? draw(TowerRewardKind kind, {Set<String> besides = const {}}) {
    switch (kind) {
      case TowerRewardKind.die:
        final id = pick([
          for (final MapEntry(:key, :value) in dice.entries)
            if (value is Map &&
                !besides.contains(key) &&
                key != 'starter_die' &&
                !towerExcludedDice.contains(key) &&
                (value['clan'] == null || value['clan'].toString().isEmpty) &&
                !hero.ownedDiceIds.contains(key) &&
                _allowsAny(value['professions'] as List?, hero.professionId) &&
                _allowsAny(value['races'] as List?, hero.raceId))
              key,
        ]);
        return id == null ? null : TowerReward(kind, id: id);
      case TowerRewardKind.skill:
        final id = poolSkill();
        if (id == null) return null;
        // A skill with no face to land on: a tier for one on the die (the
        // boon's first card: nothing on the table yet).
        return cardOf(id, const []);
      case TowerRewardKind.spell:
        if (!hero.castsSpells) return null;
        final id = pick([
          for (final MapEntry(:key, :value) in spells.entries)
            if (value is Map &&
                !besides.contains(key) &&
                value['professionID']?.toString() == hero.professionId &&
                !hero.knownSpellIds.contains(key))
              key,
        ]);
        return id == null ? null : TowerReward(kind, id: id);
      // A boon is a skill, a die or a spell (v1.860); the clans' cards are
      // dealt apart, below.
      case TowerRewardKind.clanOath:
      case TowerRewardKind.rankUp:
      // The loot cards are rules 2's loot table's (towerLootFor).
      case TowerRewardKind.gear:
      case TowerRewardKind.bundle:
      case TowerRewardKind.purse:
      // Rules 4's cards are dealt over a table's (tower_rules4.dart).
      case TowerRewardKind.gamble:
      case TowerRewardKind.statPick:
      // Rules 10's are dealt after a Level Up table's (tower_rare_cards.dart).
      case TowerRewardKind.rare:
      case TowerRewardKind.fuse:
        return null;
    }
  }

  // A boon card for [table] that is none of its cards ("Always three"'s
  // second fill): a skill (or a rank-up) not on it, else a die, else a
  // spell (rules 6's Level Up table: a spell before a die); null when none
  // is left.
  TowerReward? boonFill(List<TowerReward> table) {
    final ids = {for (final c in table) c.id};
    for (final id in poolSkillsAll(ids)) {
      if (cardOf(id, table) case final card?) return card;
    }
    for (final kind in spellSlot
        ? [TowerRewardKind.spell, TowerRewardKind.die]
        : [TowerRewardKind.die, TowerRewardKind.spell]) {
      if (draw(kind, besides: ids) case final card?) return card;
    }
    return null;
  }

  // The oaths due: a clan at the oath's step, while none is sworn; from
  // [towerPityOathFloor] the highest-standing clan's (towerOathCardsFor).
  List<TowerReward> oathsDue() => towerOathCardsFor(
        hero: hero,
        clanPool: clanPool,
        standing: oathStanding ?? standing,
        oathStep: oathStep,
        oathOpen: oathOpen,
        floor: floor,
        heat: heat,
        oathSooner: oathSooner,
      );

  // Rules 2's Level Up table (docs/simulation/tower-levelup-loot.md): one
  // clan's card (its gift, else a skill of the pool in its name), a skill
  // or a rank-up, a die or a spell; always three, all different (the fills
  // of a boon's table); Fourth card's extra skills; the oaths due in front
  // when [levelUpOaths]. Dealt whatever the floor (Pyre's too).
  if (levelUp) {
    final cards = <TowerReward>[];
    final given = <String>{};
    final suitors = [...clanPool]..sort();
    while (suitors.isNotEmpty && cards.isEmpty) {
      final clan = suitors.removeAt(drawn.nextInt(suitors.length));
      String? gift(Set<String> besides) => towerClanGiftFor(
            clan,
            hero: hero,
            standing: standing[clan] ?? 0,
            besides: besides,
            skills: skills,
            tables: clans,
            random: drawn,
          );
      TowerReward? card;
      for (var t = 0; t < towerCardTries && card == null; t++) {
        final id = (avoid.isEmpty ? null : gift({...given, ...avoid})) ??
            gift(given) ??
            poolSkill(besides: given);
        if (id == null) break;
        given.add(id);
        card = cardOf(id, cards, clan: clan);
      }
      if (card != null) cards.add(card);
    }
    // The skill (or its rank-up), none on the table already.
    final tried = {...given};
    for (var t = 0; t < towerCardTries; t++) {
      final id = poolSkill(besides: tried);
      if (id == null) break;
      tried.add(id);
      if (cardOf(id, cards) case final card?) {
        cards.add(card);
        break;
      }
    }
    // A die or a spell, even odds; the other when the first has none. On
    // rules 6, a spell only (the fill below when none is left).
    final ids = {for (final c in cards) c.id};
    final kinds = spellSlot
        ? [TowerRewardKind.spell]
        : drawn.nextBool()
            ? [TowerRewardKind.die, TowerRewardKind.spell]
            : [TowerRewardKind.spell, TowerRewardKind.die];
    for (final kind in kinds) {
      if (draw(kind, besides: ids) case final card?) {
        cards.add(card);
        break;
      }
    }
    while (cards.length < towerLevelUpCards) {
      final card = boonFill(cards);
      if (card == null) break;
      cards.add(card);
    }
    for (var i = 0; i < extraSkills; i++) {
      final tried = {for (final c in cards) c.id};
      TowerReward? card;
      for (var t = 0; t < towerCardTries && card == null; t++) {
        final id = poolSkill(besides: tried);
        if (id == null) break;
        tried.add(id);
        card = cardOf(id, cards);
      }
      if (card == null) break;
      cards.add(card);
    }
    return [if (levelUpOaths) ...oathsDue(), ...cards];
  }

  // Pyre's floors (towerHeatEmptyFloorsOf): nothing at all, no boon and
  // no clan's card in its place (the stall's boon still deals).
  if (!boon && towerHeatEmptyFloorsOf(heat).contains(floor)) return const [];
  if (boon || towerBoonFloorsOf(heat).contains(floor)) {
    final cards = [
      for (final kind in towerBoonKinds)
        if (draw(kind) case final card?) card,
    ];
    // Always three (the user's call): a kind with none left to give, or a
    // skill already on the table, gives its place to another boon card.
    // A table of three is dealt as it was; only a fill draws more.
    while (cards.length < towerBoonKinds.length) {
      final card = boonFill(cards);
      if (card == null) break;
      cards.add(card);
    }
    // Fourth card: more skills, none already on the table (a rank-up the
    // next best skill on the die, or another skill while one is left).
    for (var i = 0; i < extraSkills; i++) {
      final tried = {for (final c in cards) c.id};
      TowerReward? card;
      for (var t = 0; t < towerCardTries && card == null; t++) {
        final id = poolSkill(besides: tried);
        if (id == null) break;
        tried.add(id);
        card = cardOf(id, cards);
      }
      if (card == null) break;
      cards.add(card);
    }
    return cards;
  }
  final oaths = oathsDue();
  if (clanPool.isEmpty) return oaths;
  // The clans' offer, on the oath's own stream (where the oath came).
  final oathRandom = towerRandom(seed, floor, TowerStream.oath);
  if (!clansDue && oathRandom.nextDouble() >= towerOathChance) return oaths;
  final suitors = [...clanPool]..sort();
  // The cards the clans' table deals: one a suitor (three: a run's pool
  // holds three clans or more).
  final due = min(towerSuitorsPerOffer, suitors.length);
  final cards = <TowerReward>[];
  final given = <String>{};
  final missed = <String>[];
  while (suitors.isNotEmpty && cards.length < towerSuitorsPerOffer) {
    final clan = suitors.removeAt(drawn.nextInt(suitors.length));
    String? gift(Set<String> besides) => towerClanGiftFor(
          clan,
          hero: hero,
          standing: standing[clan] ?? 0,
          besides: besides,
          skills: skills,
          tables: clans,
          random: drawn,
        );
    // A skill with no face to land on: a tier for one on the die, still
    // the clan's gift (its standing moves the same). A rank-up already on
    // the table (the die's skills to rank all taken by earlier clans): the
    // clan's next gift, else a skill of the pool, else no card of its own.
    TowerReward? card;
    for (var t = 0; t < towerCardTries && card == null; t++) {
      final id = (avoid.isEmpty ? null : gift({...given, ...avoid})) ??
          gift(given) ??
          poolSkill(besides: given);
      if (id == null) break;
      given.add(id);
      card = cardOf(id, cards, clan: clan);
    }
    if (card != null) {
      cards.add(card);
    } else {
      missed.add(clan);
    }
  }
  // Always three (the user's call): a clan left without a card (every gift
  // it drew already on the table) tries all its gifts, then the pool's
  // skills in its name, for one that is not (a skill that lands on a face,
  // or a rank-up of another skill); then a clan of the pool not dealt; a
  // clan offers once. Then a boon card (a skill, a die, a spell). A table
  // of three is dealt as it was; only a fill draws more.
  for (final clan in [...missed, ...suitors]) {
    if (cards.length >= due) break;
    final options = towerClanSkillsFor(
      clan,
      raceId: hero.raceId,
      professionId: hero.professionId,
      standing: standing[clan] ?? 0,
      unlocked: hero.unlockedSkillIds,
      skills: skills,
      tables: clans,
    );
    TowerReward? card;
    for (final id in [
      ...drawnOrder(options.where((id) => !given.contains(id))),
      ...poolSkillsAll(given),
    ]) {
      card = cardOf(id, cards, clan: clan);
      if (card != null) {
        given.add(id);
        break;
      }
    }
    if (card != null) cards.add(card);
  }
  while (cards.isNotEmpty && cards.length < due) {
    final card = boonFill(cards);
    if (card == null) break;
    cards.add(card);
  }
  return [...oaths, ...cards];
}

/// The cards a Level Up table of rules 2 deals (before Fourth card's and
/// the oaths in front).
const int towerLevelUpCards = 3;

/// The oaths due on [floor] won for [hero] (towerOfferFor's): while
/// [oathOpen] and none is sworn, the oath of each clan of [clanPool] at
/// [towerOathStep] in [standing]; with none of those, from the late oath's
/// floor (towerPityOathFloorOf at [heat], [oathSooner] floors sooner) the
/// oath of the highest-standing clan ([towerPityOathClan]).
List<TowerReward> towerOathCardsFor({
  required TowerHeroView hero,
  required List<String> clanPool,
  required Map<String, int> standing,
  required bool oathOpen,
  required int floor,
  int heat = 0,
  int oathSooner = 0,
  int oathStep = towerOathStep,
}) {
  final oaths = [
    if (oathOpen && hero.clanIds.isEmpty)
      for (final clan in clanPool)
        if ((standing[clan] ?? 0) >= oathStep)
          TowerReward(TowerRewardKind.clanOath, id: clan),
  ];
  // From [towerPityOathFloor] (#1153, the user's call): a climb with no
  // oath due nor sworn is offered the oath of its highest-standing clan.
  if (oaths.isEmpty &&
      oathOpen &&
      hero.clanIds.isEmpty &&
      floor >= towerPityOathFloorOf(heat) - oathSooner) {
    if (towerPityOathClan(clanPool, standing) case final clan?) {
      oaths.add(TowerReward(TowerRewardKind.clanOath, id: clan));
    }
  }
  return oaths;
}

/// The clan whose oath a climb with none due is offered from
/// [towerPityOathFloor]: the one of [clanPool] with the highest [standing],
/// the first in [clanPool]'s order on a tie; null when the pool is empty.
String? towerPityOathClan(List<String> clanPool, Map<String, int> standing) {
  String? best;
  for (final clan in clanPool) {
    if (best == null || (standing[clan] ?? 0) > (standing[best] ?? 0)) {
      best = clan;
    }
  }
  return best;
}

/// The skill [clanId] gives [hero] at [standing] (towerClanSkillsFor: the
/// next on a branch it sponsors for the hero), drawn with [random] among
/// those not in [besides]; null when it has none (the offer then gives one
/// of the Tower's pool in its name).
String? towerClanGiftFor(
  String clanId, {
  required TowerHeroView hero,
  required int standing,
  Set<String> besides = const {},
  required Map<String, dynamic> skills,
  required TowerClanTables tables,
  required Random random,
}) {
  final options = [
    for (final id in towerClanSkillsFor(
      clanId,
      raceId: hero.raceId,
      professionId: hero.professionId,
      standing: standing,
      unlocked: hero.unlockedSkillIds,
      skills: skills,
      tables: tables,
    ))
      if (!besides.contains(id) && !hero.takenIds.contains(id)) id,
  ];
  return options.isEmpty ? null : options[random.nextInt(options.length)];
}

/// The spoils chest of floor [floor] won (v1.860): the story's own chest
/// (rollLootBox: its tier from the fortune roll of a hero of [luck], a boss
/// floor's never below Gold, a warden's and an Elite's raised as an
/// Elite's), from the floor's own stream; its gear and its potions, never
/// its gold (nor its charms, tomes or materials, which the Tower has no
/// use for). From v1.865 the chest draws those slots as gear or a potion
/// instead (rollLootBox's gearAndPotionsOnly): no chest is empty.
List<String> towerSpoilsFor({
  required int seed,
  required TowerFloor floor,
  int luck = 0,
  Iterable<String> ownedItemIds = const [],
  String preferredScalingStat = '',
  required Map<String, dynamic> items,
}) {
  final chest = rollLootBox(
    LootContext(
      chapter: floor.chapter,
      playerLuck: luck,
      isElite: floor.elite || floor.kind == TowerFloorKind.warden,
      hasBossOrUnique: floor.kind == TowerFloorKind.boss,
      enemyCount: floor.enemyIds.length,
      affixCount: floor.affixes.length,
      preferredScalingStat: preferredScalingStat,
      ownedItemIds: ownedItemIds.toList(),
      signatureItemIds: const [],
    ),
    items,
    towerRandom(seed, floor.floor, TowerStream.spoils),
    // Every slot gear or a potion (v1.865): no empty chest.
    gearAndPotionsOnly: true,
  );
  return [
    for (final id in chest.itemIds)
      if ((items[id] as Map?)?['isEquippable'] == true ||
          towerSpoilsPotions.containsKey(id) ||
          id == towerSpoilsAntidote)
        id,
  ];
}

/// Whether [restricted] (a data field naming one calling or race; empty for
/// anyone) lets [id] through.
bool towerRestrictionAllows(Object? restricted, String id) {
  final r = restricted?.toString() ?? '';
  return r.isEmpty || r == id;
}

/// Whether [required] (a skill's requiredSkillID; empty for none) is
/// unlocked by [hero].
bool towerPrerequisiteMet(Object? required, TowerHeroView hero) {
  final r = required?.toString() ?? '';
  return r.isEmpty || hero.unlockedSkillIds.contains(r);
}

/// Whether skill [key] (data [value]) of rarity step [step] is one of the
/// Tower's pool the hero could be given (not unlocked, its calling and race,
/// its prerequisite met), none of [besides].
bool towerSkillInPool(
  TowerHeroView hero,
  String key,
  Object? value,
  int step, [
  Set<String> besides = const {},
]) =>
    value is Map &&
    !besides.contains(key) &&
    towerSkillRarities[step].contains(value['rarity']) &&
    towerSkillOfferable(value) &&
    !hero.unlockedSkillIds.contains(key) &&
    towerRestrictionAllows(
      value['restrictedProfessionID'],
      hero.professionId,
    ) &&
    towerRestrictionAllows(value['restrictedRaceID'], hero.raceId) &&
    towerPrerequisiteMet(value['requiredSkillID'], hero);

/// The card skill [id] makes on [table] (in [clan]'s name, if any): the
/// skill, or, with no face for it, a rank-up of the best skill on the die
/// not ranked up on [table] already. A skill card and a rank-up of one
/// skill are the same gift. Null when that card would be on the table
/// twice (no skill left to rank but those): never a duplicate.
TowerReward? towerCardOf(
  TowerHeroView hero,
  Map<String, dynamic> skills,
  String id,
  List<TowerReward> table, {
  String clan = '',
}) {
  bool onTable(String id) => table.any(
        (c) =>
            (c.kind == TowerRewardKind.skill ||
                c.kind == TowerRewardKind.rankUp) &&
            c.id == id,
      );
  final ups = towerRankUpsFor(id, hero, skills);
  if (ups == null || ups.isEmpty) {
    return onTable(id)
        ? null
        : TowerReward(TowerRewardKind.skill, id: id, clan: clan);
  }
  for (final up in ups) {
    if (!onTable(up)) {
      return TowerReward(TowerRewardKind.rankUp, id: up, clan: clan);
    }
  }
  // A new skill on a chosen face (tower_skill_face.dart): every skill to
  // raise is already raised on this table, so the card stays the new
  // skill for the player to place, the table keeping its skill.
  if (hero.skillFace && !onTable(id)) {
    return TowerReward(TowerRewardKind.skill, id: id, clan: clan);
  }
  return null;
}
