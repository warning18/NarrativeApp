part of '../fight_screen.dart';

/// Which companions.json banter line a moment calls for -- see
/// [_FightScreenState._rollBanter].
enum _BanterKind { crit, dodge, fightStart, pack, ko, chest }

String _banterFieldFor(_BanterKind kind, AppLanguage lang) {
  final base = switch (kind) {
    _BanterKind.crit => 'critLine',
    _BanterKind.dodge => 'dodgeLine',
    _BanterKind.fightStart => 'fightStartLine',
    _BanterKind.pack => 'packLine',
    _BanterKind.ko => 'koLine',
    _BanterKind.chest => 'chestLine',
  };
  return lang == AppLanguage.fr ? '${base}Fr' : base;
}

/// Broad categories a combat-log line falls into, used to color and icon
/// each line so the log reads at a glance instead of as a wall of text.
/// How long a won fight's rewards stay on screen before the fight closes
/// itself (see `_leaveAfterVictory`; at once with reduced motion).
const Duration victoryAutoLeaveDelay = Duration(milliseconds: 1500);

enum _LogKind {
  info,
  playerDamage,
  playerHeal,
  playerBlock,
  enemyDamage,
  victory,
  defeat,
  banter,
  mana,
  phase,
}

class _LogEntry {
  const _LogEntry(this.text, this.kind);

  final String text;
  final _LogKind kind;
}

/// What confirming one member's rolled face would do, worked out with the
/// same numbers as [_FightScreenState._confirmRoll] but without the dice's
/// luck: no random critical (a momentum surge, which is a guaranteed one,
/// is counted), the target's Armored affix applied, the battlefield's
/// heal/block multipliers applied, and the same target the confirm would
/// pick. Shown on the die tile, on the enemy card's health bar and in the
/// face sheet, so the player sees the number before committing to it.
class _FacePreview {
  const _FacePreview({
    required this.result,
    required this.target,
    required this.damage,
    required this.healing,
    required this.block,
    required this.surge,
    this.payoffDamage,
    this.payoff = false,
    this.pierces = false,
    this.landed = const {},
    this.sureDamage,
    this.sureLanded = const {},
    this.parts,
    this.selfCost = 0,
    this.ink = 0,
  });

  /// The same preview with a full meter's payoff counted in, for what is
  /// shown only (#1745): [damage] stays what the rules around the preview
  /// (the Hex, a mirror) read.
  /// [landed]: what each foe reached loses to it (#1848).
  _FacePreview withPayoff(({int damage, bool pierces, bool payoff}) p,
          Map<String, int> landed, Map<String, int> sure,
          {StrikeParts? parts,
          int selfCost = 0,
          int healMore = 0,
          int guardMore = 0,
          int ink = 0}) =>
      _FacePreview(
        result: result,
        target: target,
        damage: damage,
        healing: healing + healMore,
        block: block + guardMore,
        surge: surge,
        payoffDamage: landed[target?.key] ?? p.damage,
        payoff: p.payoff,
        pierces: p.pierces,
        landed: landed,
        sureDamage: sure[target?.key],
        sureLanded: sure,
        parts: parts,
        selfCost: selfCost,
        ink: ink,
      );

  /// What the hero pays himself for this face (rules 39): the voidkin's
  /// debt borrowed (3, less under the top, never his last point), a broken
  /// promise's 2. 0 for none.
  final int selfCost;

  /// The ink this face adds beside its own (rules 39: the mage naga's
  /// swell). 0 for none.
  final int ink;

  /// Where [shown] comes from (strike_parts.dart); its total is [shown]. The
  /// hero's strike alone: null for a companion or a face that strikes no foe.
  final StrikeParts? parts;

  /// The damage as Confirm will play it, with the Fury, Edge or Aim payoff
  /// when the bar is full: null when it is [damage] (no payoff, no hero).
  final int? payoffDamage;

  /// True when a full bar changed the number shown (the meter's colour).
  final bool payoff;

  /// The blow ignores armour (a Called Shot, a Carver's True Edge).
  final bool pierces;

  /// What each foe this blow reaches would lose, by foe key, its splash
  /// included.
  final Map<String, int> landed;

  /// What [target] loses at the least: [shown], or less when it may resist an
  /// element the party has not tried on it. A KO is promised on it alone.
  /// Null in the plain plan, which is not shown.
  final int? sureDamage;

  /// What each foe this blow reaches surely loses (an element not tried on
  /// it yet counted as resisted): a KO on a splashed foe is promised on it.
  final Map<String, int> sureLanded;

  /// What [enemy] would lose to this blow, as its bar shows it.
  int shownOn(_EnemyMember enemy) =>
      landed[enemy.key] ?? (target?.key == enemy.key ? shown : 0);

  /// Whether [enemy] may lose more than what is told: an element not tried on
  /// it yet counts as resisted (#1918), so its plate says the sure loss, "?".
  bool unsureOn(_EnemyMember enemy) =>
      (sureLanded[enemy.key] ?? shownOn(enemy)) < shownOn(enemy);

  /// The face resolved with no random critical.
  final PlayerActionResult result;

  /// The enemy this face would hit: null for a face that does not strike,
  /// or when nothing is left standing.
  final _EnemyMember? target;

  /// Damage [target] would take after its affixes; the face's own damage
  /// when there is no target.
  final int damage;

  /// Healing the member would get, after the battlefield's multiplier.
  final int healing;

  /// Block the member would hold, after bracing and the battlefield's
  /// multiplier.
  final int block;

  /// True when this strike cashes in the momentum meter as a guaranteed
  /// critical (only the round's first strike does).
  final bool surge;

  /// The damage to show: [damage] with the payoff counted in.
  int get shown => payoffDamage ?? damage;

  /// True when the blow drops [target] for certain ([sureDamage]).
  bool get lethal => _fells(sureDamage ?? shown);

  /// Whether losing [damage] ends [target]: no health left or
  /// so little that a struck foe falls (fight_length.dart's [executes]).
  bool _fells(int damage) {
    final foe = target;
    if (foe == null) return false;
    return damage >= foe.currentHealth ||
        (sureDamage != null &&
            damage > 0 &&
            executes(
                health: foe.currentHealth - damage,
                maxHealth: foe.maxHealth,
                boss: isBossEnemy(foe.enemyId, foe.data)));
  }

  /// True when what is shown would drop [target], but a resistance the party
  /// has not met yet could save it: no KO is promised, nor any health left.
  bool get mayFell => !lethal && _fells(shown);
}

/// The skill a rolled 'Skill' face actually resolves to — mirrors
/// combat_engine.dart's own fallback so the preview always matches what
/// pressing Confirm will actually do.
String _effectiveSkillId(DiceFaceResult face) =>
    face.linkedSkillID.isEmpty ? 'heavy_attack' : face.linkedSkillID;

/// The element a rolled face actually hits with (faceHitElement): the
/// linked skill's own `element` for a Skill face (the skill is what's
/// actually cast), else the face's own -- an elemental die's element.
/// Used to look up gear's `<prefix>DmgBonus` and to record what the enemy
/// was just hit with for `OnHitByElement`.
String _elementFor(DiceFaceResult face, Map<String, dynamic> skills) =>
    faceHitElement(face.type, face.element, skills[_effectiveSkillId(face)]);

/// The equipment bonus for [element] off [equippedItemIds] — 0 for 'None'
/// or any element without a known item-field prefix (see
/// [elementFieldPrefixes]).
int _elementalDamageBonus(
  String element,
  List<String> equippedItemIds,
  Map<String, dynamic> items,
) {
  return elementalDamageBonusFor(element, equippedItemIds, items);
}

/// The equipment resist for [element] off [equippedItemIds] — 0 for 'None'
/// or any element without a known item-field prefix.
int _elementalResist(
  String element,
  List<String> equippedItemIds,
  Map<String, dynamic> items,
) {
  final prefix = elementFieldPrefixes[element];
  if (prefix == null) return 0;
  return equipmentBonusFor(equippedItemIds, items, '${prefix}Resist');
}

/// The log line announcing a status effect just landed on [targetName] —
/// shared by the player/ally-inflicted (enemy target) and enemy-inflicted
/// (party target) paths so both read the same way.
String _statusInflictedMessage(
    StatusEffect effect, String targetName, AppLanguage lang) {
  final suffixKey = switch (effect.type) {
    StatusEffectType.poison => 'poisoned_suffix',
    StatusEffectType.stun => 'stunned_suffix',
    StatusEffectType.weaken => 'weakened_suffix',
    StatusEffectType.burn => 'burning_suffix',
    StatusEffectType.chill => 'chilled_suffix',
    StatusEffectType.shock => 'charged_suffix',
    StatusEffectType.frozen => 'frozen_suffix',
  };
  return '$targetName ${trFor(lang, suffixKey)}';
}

/// One combatant on the player's side of a fight — the player themself, or
/// one currently-active ally. Ephemeral, fight-scoped state only (mirrors
/// how the player's own HP was already tracked as local widget state before
/// this screen supported more than one combatant per side); persisted back
/// to [PlayerSession]/[AllyState] only once the fight ends.
class _PartyMember {
  _PartyMember({
    required this.id,
    required this.displayName,
    required this.isPlayer,
    required this.maxHealth,
    required this.baseDamage,
    required this.armor,
    required this.currentHealth,
    required this.equippedItemIds,
    required this.unlockedSkillIds,
    required this.diceSkillAssignments,
    required this.equippedDiceId,
    this.skillTiers = const {},
    this.strength = 0,
    this.dexterity = 0,
    this.constitution = 0,
    this.intelligence = 0,
    this.wisdom = 0,
    this.luck = 0,
    this.perception = 0,
    this.professionId = '',
    this.gear = GearEffects.none,
    this.dieFaces = const [],
    this.approval = 0,
  });

  /// This member's die as it rolls: its dice.json faces with the
  /// Hammersmith's work on them (see face_smithing.dart).
  List<Map<String, dynamic>> dieFaces;

  /// A companion's approval of the player (see approval.dart) -- what opens
  /// their duo techniques; 0 for the player.
  final int approval;

  final String id;
  final String displayName;
  final bool isPlayer;

  /// What this member's worn sets and unique items add up to (see
  /// gear_effects.dart) -- resolved once at party build.
  final GearEffects gear;

  /// A [UniqueEffect.secondWind] charge, spent the first time a blow would
  /// have dropped this member this fight.
  late bool secondWindAvailable = gear.secondWind;

  /// What this member's thorns still owe in fractions this fight.
  final ThornsBank thornsBank = ThornsBank();

  /// What the player's strike, guard and mend signs' shares still owe in
  /// fractions this fight (SignEffects.strikeBase and friends).
  final FractionBank strikeBank = FractionBank();
  final FractionBank guardBank = FractionBank();
  final FractionBank mendBank = FractionBank();
  final int maxHealth;

  /// Not final: the goblin's machine lends the hero some for the fight
  /// (rules 40), as it does [dexterity].
  int baseDamage;
  final int armor;
  final List<String> equippedItemIds;
  List<String> unlockedSkillIds;

  /// Ability scores, used only to resolve each equipped item's own
  /// `scalingStat` bonus (see [equipmentScalingBonusFor]) — not part of the
  /// die-roll math itself, exactly like [PlayerSession]'s own scores.
  final int strength;
  int dexterity;
  final int constitution;
  final int intelligence;

  /// Amplifies this member's own healing (see [resolvePlayerFace]'s
  /// `wisdomHealBonus`) and shortens the duration of status effects landed
  /// on them (see [applyWisdomResistance]) -- not part of the equipment
  /// scaling system above, since it isn't gear-driven.
  final int wisdom;

  /// Feeds this member's own critical-hit chance (see
  /// [criticalChanceFor]) -- not part of the equipment scaling system
  /// above, since it isn't gear-driven either.
  final int luck;

  /// Feeds [telegraphTierFor] via [_FightScreenState._bestPartyPerception]
  /// -- the whole party reads an enemy's telegraphed next move off
  /// whoever's Perception is currently highest, not the player's alone.
  final int perception;

  /// The member's profession: what its Perception does in a fight (a
  /// warrior's block, a ranger's or rogue's crit and dodge, see
  /// stat_rules.dart).
  final String professionId;

  /// skillId -> tier — only the player has these (see
  /// [PlayerSession.skillTiers]); allies leave this empty, so their skills
  /// always resolve at base numbers.
  final Map<String, int> skillTiers;

  /// faceIndex (as string) -> skillId. For the player this is their
  /// currently-equipped die's slice of [PlayerSession.diceSkillAssignments];
  /// for an ally it's their own flat [AllyState.diceSkillAssignments] as-is.
  Map<String, String> diceSkillAssignments;
  String? equippedDiceId;

  int currentHealth;
  int block = 0;

  /// Armour as a fight meter (combat/armour_meter.dart), when the fight
  /// plays it (_armourMeterOn): filled as the fight opens, raised by the
  /// block of each turn, drained by the foes' blows, gone at its end.
  int armourMeter = 0;

  /// What [armourMeter] was filled with as the fight opened (the chip's
  /// full mark).
  int armourOpening = 0;

  /// The status this member's shield lays on the enemy that strikes it
  /// (Glacial Ward, Thornwall), for the round the shield stands.
  StatusEffect? reflect;

  /// Poison/Stun/Weaken currently afflicting this member — see
  /// status_effect.dart. Applied by an enemy's moves, ticked down once per
  /// round in [_FightScreenState._startPartyRound].
  List<StatusEffect> statusEffects = [];

  bool get isKnockedOut => currentHealth <= 0;
}

/// One enemy's move+target for its NEXT turn, pre-rolled and cached ahead
/// of time so a telegraph preview can show the party exactly what's coming
/// -- see [_FightScreenState._preRollMoveFor]. [_FightScreenState._takeEnemyTurn]
/// applies this same cached result rather than re-rolling either half; only
/// [targetId] ever gets a live fallback re-pick, if the cached target was
/// knocked out in the meantime.
class _PendingEnemyMove {
  const _PendingEnemyMove(
      {required this.move,
      required this.targetId,
      this.release = false,
      this.roll});

  final EnemyMoveResult move;

  /// The foe's own die's throw that chose [move] (foe_real_dice.dart, the
  /// trial on): its die, the face it landed on and that face's type, for
  /// the screen's throw. Null when the trial is off.
  final FoeDieRoll? roll;

  /// True when this is the blow a wind-up (see [_EnemyMember.chargedBlow])
  /// releases: executing it spends the charge.
  final bool release;

  /// The [_PartyMember.id] this move is aimed at.
  final String targetId;
}

/// One enemy on the opposing side of a fight — the pack-fight counterpart to
/// [_PartyMember]. A solo fight is simply a pack of one; every fight this
/// screen ran before multi-enemy packs existed is `_enemies.length == 1`,
/// behaviorally unchanged.
class _EnemyMember {
  _EnemyMember({
    required this.key,
    required this.enemyId,
    required this.displayName,
    this.plateName = '',
    required this.data,
    required this.maxHealth,
    required this.damage,
    required this.guile,
    required this.hasReactiveMoves,
    required this.currentHealth,
    this.affixes = const [],
    this.faction = '',
  });

  /// The name without its affix title ("Unmade Knight" for "Frenzied Skittish
  /// Unmade Knight"), for a plate too narrow for the title; '' when unset.
  final String plateName;

  /// The faction whose doctrine this enemy fights under ('' for none).
  final String faction;

  /// This enemy's place in its pack's squad (v1.215, see squad.dart), if
  /// it has one.
  SquadRole? role;

  /// How it answers what the party does (v1.215, see enemy_response.dart).
  EnemyResponse response = EnemyResponse.none;

  /// Provoked by a heavy blow, or pressing a party that only defended: its
  /// next blow lands harder, once.
  bool provoked = false;
  bool pressing = false;

  /// The hardest blow the party landed on this enemy this round, and who
  /// landed it (what a counter answers).
  int topHitDamage = 0;
  String? topHitterId;

  /// Block parries have set on this enemy's coming blow (v1.214, see
  /// parry.dart); spent when it strikes, cleared each round.
  int parryBlock = 0;

  /// The elements that have struck this enemy lately, by the round they
  /// struck in (v1.214, see element_reaction.dart): a partner element
  /// springs a reaction.
  final Map<String, int> elementMarks = {};

  /// The pack's captain, the mark of a Rout (v1.212, see fight_goal.dart).
  bool isCaptain = false;

  /// A `healsOnce` boss (the claimants, see fight_length.dart) that has
  /// mended itself once this fight: no more heals, by phase or by move.
  bool healSpent = false;
  bool get healBlocked => healSpent && healsOnce(data);

  /// Notes a heal of this enemy: a `healsOnce` boss spends its one heal,
  /// and its heal moves (read from [skills]) leave its list.
  void noteHeal(Map<String, dynamic> skills) {
    if (!healsOnce(data)) return;
    healSpent = true;
    data = withoutHealMoves(data, skills);
  }

  /// True once a Subdue's fighter has broken and yielded: out of the
  /// fight like a defeated one, paying a ransom instead of its spoils.
  bool yielded = false;

  /// Gold this enemy has lifted off the party (the Short Con, see
  /// doctrine.dart), carried until it is defeated.
  int stash = 0;

  /// This enemy's affixes (see enemy_affix.dart) -- rolled once at fight
  /// start, or forced by the encounter for a hunt's quarry.
  final List<EnemyAffix> affixes;

  bool hasAffix(EnemyAffix affix) => affixes.contains(affix);

  /// True once a Skittish enemy has run from the fight -- it's out of the
  /// fight like a defeated one, but yields only part of its reward.
  bool fled = false;

  /// Fight-scoped unique id (e.g. `enemy_0`, `enemy_1`) -- NOT [enemyId],
  /// since a pack may contain two of the same enemy. Used to key
  /// [_FightScreenState._selectedTargets] and this fight's health bars.
  final String key;

  /// The raw gamedata id (e.g. `harbor_rat`) -- may repeat across pack
  /// members. Used for reward/loot summing and unlock-tracking on a win.
  final String enemyId;

  /// This enemy's display name -- Elite-prefixed for a solo Elite
  /// encounter, and disambiguated with a " #2"/" #3" suffix when a pack
  /// has more than one enemy sharing the same base name.
  final String displayName;

  /// This enemy's own gamedata record (Elite-name-adjusted for a solo
  /// Elite) — everywhere this screen used to read `widget.enemy`/
  /// `_enemyData` directly, per-enemy code now reads this instead. Base
  /// numeric fields (`maxHealth`/`damage`/`goldReward`/`xpReward`/
  /// `lootTable`/`guile`) are read straight from here since Elite only
  /// changes the display name, never these.
  Map<String, dynamic> data;

  final int maxHealth;

  /// Player-level-scaled (and Elite-multiplied for a solo Elite) damage --
  /// climbs when a boss phase enrages it.
  int damage;

  /// This enemy's own Guile (see db_schema.dart's enemiesSchema) — read
  /// once at fight start, never changes mid-fight.
  final int guile;

  /// True if this enemy's own skillMoves include an `OnHitByElement`
  /// condition — such an enemy is never pre-rolled (see
  /// [_FightScreenState._preRollMoveFor]'s doc comment) and so never
  /// telegraphs; it live-rolls its move exactly as every enemy did before
  /// telegraphing existed.
  final bool hasReactiveMoves;

  int currentHealth;

  /// Poison/Stun/Weaken currently afflicting THIS enemy.
  List<StatusEffect> statusEffects = [];

  /// Elements the party hit THIS enemy with in the round that just
  /// resolved — per-enemy (a sibling enemy being hit with Fire shouldn't
  /// make this one react to Fire too), reset fresh at the top of every
  /// [_FightScreenState._confirmRoll].
  Set<String> elementsHitThisRound = {};

  /// This enemy's move+target for its NEXT turn, pre-rolled and cached --
  /// see [_FightScreenState._preRollMoveFor]. Null for a
  /// [hasReactiveMoves] enemy (never pre-rolled) or before the first
  /// pre-roll has run.
  _PendingEnemyMove? pendingMove;

  /// The blow of [pendingMove] has landed this round (the party's bar stops
  /// announcing it); cleared with the next pre-roll.
  bool pendingSpent = false;

  /// The move after [pendingMove], pre-rolled too while the party sees an
  /// intent one round further (Open Eyes, see signs.dart's
  /// intentLookahead); it becomes [pendingMove] next round.
  _PendingEnemyMove? nextMove;

  /// This enemy's boss phases (see [parseBossPhases]), highest threshold
  /// first; empty for an ordinary enemy.
  List<BossPhase> phases = const [];

  /// How many of [phases] have been entered so far -- only ever climbs, so
  /// a phase's heal lifting the enemy back above its threshold never
  /// replays it.
  int phaseIndex = 0;

  BossPhase? get currentPhase => phaseIndex > 0 && phaseIndex <= phases.length
      ? phases[phaseIndex - 1]
      : null;

  /// Block from a raised guard (see EnemyIntent.guard): it soaks the
  /// party's hits and drops when the enemy's next turn comes round.
  int guard = 0;

  /// The blow a wind-up is holding (see EnemyIntent.charge): released on
  /// the enemy's next turn unless the party breaks it (see chargeBroken).
  EnemyMoveResult? chargedBlow;

  /// Set when the party broke the wind-up: the enemy reels and loses its
  /// next turn.
  bool staggered = false;

  /// Damage the party has dealt this enemy since the current round began,
  /// and whether any of it hit a weakness: what breaks a wind-up.
  int damageThisRound = 0;
  bool hitWeaknessThisRound = false;

  /// How many rallies have raised this enemy's damage (capped at
  /// maxRallyStacks).
  int rallyStacks = 0;

  /// Elements this enemy was hit with this fight that turned out to be a
  /// weakness or a resistance: shown on its card from then on.
  final Set<String> revealedElements = {};

  /// The elements the party has struck it with, whatever they did: what it
  /// makes of them is no secret any more (the forecast's KO, #1848).
  final Set<String> triedElements = {};

  /// The enemy's unscaled max health in enemies.json -- what its heals
  /// scale from (see scaledEnemyHeal).
  int get baseMaxHealth => (data['maxHealth'] as num?)?.toInt() ?? maxHealth;

  bool get isAlive => currentHealth > 0;
}

/// What the fight-length rules (fight_length.dart) keep count of over a
/// fight: each member's heals so far (healing fatigue), and the pack's
/// leader and whether the pack has broken.
class _FightLength {
  final Map<String, int> _heals = {};

  /// The fight's context rule (context_rules.dart), set with the ground.
  ContextRule rule = ContextRule.tide;

  /// The pack's leader (an enemy key), once worked out; '' for none.
  String? leaderKey;
  bool packBroken = false;

  /// How many heals [memberId] has given this fight (for the fight screen's
  /// fatigue mark; nothing is counted).
  int healsBy(String memberId) => _heals[memberId] ?? 0;

  /// [amount] tired as [memberId]'s next heal (fatiguedHeal, the heals it
  /// gave this fight); [count] false: the round's preview, nothing counted.
  /// The heal rule (heal_rules.dart) calls it after the place's rule.
  int tire(String memberId, int amount, {bool count = true}) {
    if (amount <= 0) return amount;
    final before = _heals[memberId] ?? 0;
    if (count) _heals[memberId] = before + 1;
    return fatiguedHeal(amount, before);
  }
}

/// The hero's profession core over a fight (profession_cores.dart): Fury
/// built up, the Watchfire's fire, the Trail's deck.
class _HeroCore {
  _HeroCore(this.core,
      {this.specs = const {},
      this.halved = const {},
      this.roundOf,
      SpecMods? mods})
      : mods = mods ?? SpecMods.none;

  final ProfessionCore core;

  /// The specialisations on the core (specialisations.dart), and the
  /// numbers their variants, upgrades and ranks set (spec_variants.dart).
  final Set<Spec> specs;
  final SpecMods mods;

  /// The specialisations a cold clan halves (specsByStanding): they play
  /// the odd rounds only, [roundOf] telling the round being played.
  final Set<Spec> halved;
  final int Function()? roundOf;
  bool has(Spec spec) =>
      specs.contains(spec) &&
      (!halved.contains(spec) || halvedPlaysIn(roundOf?.call() ?? 1));

  /// What the variants keep over the fight: the gold stolen, the enemies
  /// whose fall was felt, the Tribunal's refill, the Wickwardens' lingering
  /// fire.
  int gold = 0;
  final Set<String> fallen = {};
  bool wellRefilled = false;

  /// The Second Broadside's redraw: spent this fight, and just now (to be
  /// told in the log).
  bool broadsideUsed = false;
  bool broadsideFired = false;

  /// The Pitch Hand: this strike's second hit landed, and slows.
  bool pitched = false;
  bool fireLingered = false;
  int fury = 0;
  int fire = 0;

  /// The face index the Trail deals next, as the fight last peeked at it
  /// (for the fight screen: it never peeks itself, which would deal the
  /// deck early).
  int? aheadIndex;
  TrailDeck? _deck;

  /// The Ledger Knife's chain: critical chance the misses have built.
  double ledgerChain = 0;

  /// This round's strike: a heavy blow, its critical hits, whether it
  /// Pierces, and where in the Trail's run its face came (the first, the
  /// Verdict).
  bool heavy = false;
  int crits = 0;
  bool piercing = false;
  bool firstOfRun = false;
  bool verdict = false;

  /// The Trail's deck for a die of [faceCount] faces (dealt anew if the
  /// die changed).
  TrailDeck deckFor(int faceCount, Random random) {
    final deck = _deck;
    if (deck != null && deck.faceCount == faceCount) return deck;
    return _deck = TrailDeck(faceCount, random);
  }
}
