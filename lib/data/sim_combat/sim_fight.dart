part of '../sim_combat.dart';

// One simulated fight (simulateSimFight): what used to be the function's
// locals, kept over the fight, and the small rules several phases share.
// The phases live beside it: sim_fight_setup.dart (the fight's opening),
// sim_fight_party_turn.dart (the round's start, the hero's die, the
// companions), sim_fight_enemy_turn.dart (the enemies' answer and turn)
// and sim_fight_end.dart (the round's end and the fight's).

/// The state of one [simulateSimFight] fight, played round by round by
/// [_SimFightRun.run].
class _SimFight {
  _SimFight({
    required this.c,
    required this.enemies,
    required this.chapter,
    required this.skills,
    required this.items,
    required this.random,
    required this.itemSets,
    required this.newGamePlusCycle,
    required this.maxRounds,
    required this.s,
    required this.perks,
    required this.clash,
    required this.clashOff,
    required this.clanStanding,
    required this.context,
    required this.reinforcement,
    required this.allies,
    this.zoneMultiplier = 1.0,
    this.affixes = const [],
    this.elite = false,
    this.rerollWeakFaces = false,
    this.condition,
    this.damageMultiplier = 1.0,
    this.spareFaces = const [],
    this.spareAssignments = const {},
    this.recap,
    this.weather,
    this.presence = 0,
    this.ashWellOpeningMana = 0,
    this.healthMultiplier = 1.0,
    this.blowCapShare,
    this.foeRealDice = false,
    this.anomaly,
    this.armourMeter = false,
    this.carverOn = false,
    this.inkerOn = false,
    this.kindlerOn = false,
    this.kindlerSpells = false,
    this.sigilHoldsShatter = false,
    this.kindlerOverheal = false,
    this.towerRules = false,
    this.wardRanks = false,
    this.rankFloor = false,
    this.stunRule = false,
    this.oath,
    this.foeHealthTimes = 1.0,
    this.trackerOn = false,
    this.peopleGoblinUses = 0,
    this.goblinMachineOn = false,
    this.goblinParts = 0,
    this.goblinKit = const GoblinKit(),
    this.goblinCoins = 0,
    this.peopleTrollNight = false,
    this.peopleVoidkinDebt = 0,
    this.rimeSkills = const {},
  });

  // simulateSimFight's arguments ([c] the character, [s] its signs).
  final SimCharacter c;
  final List<MapEntry<String, Map<String, dynamic>>> enemies;
  final int chapter;
  final Map<String, dynamic> skills;
  final Map<String, dynamic> items;
  final Random random;
  final Map<String, ItemSet> itemSets;
  final int newGamePlusCycle;
  final int maxRounds;
  final SignEffects s;
  final PerkEffects perks;
  final bool clash;
  final Set<String> clashOff;
  final num Function(String clanId)? clanStanding;
  final ContextRule? context;
  final Reinforcement reinforcement;
  final List<SimAlly> allies;

  /// The fight's own multiplier on the curve (a zone's tier, a Tower
  /// floor's extra): the fight screen's EncounterModifiers.difficultyMultiplier.
  final double zoneMultiplier;

  /// Each enemy's affixes, in [enemies] order; a lone foe made an Elite;
  /// the hero rerolling a weak face (see [simulateSimFight]).
  final List<List<EnemyAffix>> affixes;
  final bool elite;
  final bool rerollWeakFaces;

  /// The hero's Presence (fight_length.dart's waverShareOf): the foes
  /// waver sooner. 0, as before.
  final int presence;

  /// The mana a Mage's Ash Well opens with, at most its max (0: none, the
  /// core's rule; the Tower's Mage mana trial, tower_pace.dart).
  final int ashWellOpeningMana;

  /// The first foe's health factor (the fight screen's
  /// EncounterModifiers.healthMultiplier: the Tower's shorter Wardens).
  final double healthMultiplier;

  /// One foe blow's most on the hero, a share of its max health (the fight
  /// screen's EncounterModifiers.towerBlowCap: tower_gentle_start.dart);
  /// null, none.
  final double? blowCapShare;

  /// The foes' own dice decide their turns (foe_real_dice.dart, the trial):
  /// the Tower's fight, as the fight screen's EncounterModifiers.
  final bool foeRealDice;

  /// Armour as a fight meter (armour_meter.dart), as the fight screen plays
  /// it: the hero's [meter] filled as the fight opens, raised by each
  /// turn's block, drained by the blows; each ally its own.
  final bool armourMeter;

  /// Whether the warrior plays the Carver (carver_core.dart): the Tower's
  /// bot says so; a story fight only with carverStoryOn.
  final bool carverOn;

  /// Whether the rogue plays the Inker (inker_core.dart): the Tower's bot
  /// says so.
  final bool inkerOn;

  /// Whether the cleric plays the Kindler (kindler_core.dart): the Tower's
  /// bot says so; else the sweep's own switches (simKindle).
  final bool kindlerOn;

  /// The Kindler's spells feed the Watchfire (rules 24, kindler_core.dart).
  final bool kindlerSpells;

  /// Whether the Phoenix Sigil answers a blow's shatter or storm critical
  /// too (the Tower's; the story's fight as before).
  final bool sigilHoldsShatter;

  /// The Tower's cleric overheals on purpose (sim_spell_cast.dart's
  /// simKindlerOverheal): the Tower's bot says so; the story's never does.
  final bool kindlerOverheal;

  /// A Tower or Descent fight (the fight screen's modifiers.tower).
  final bool towerRules;

  /// A ward's rank adds block, not a strike (TowerRun.wardRanks).
  final bool wardRanks;

  /// A rank gains at least one on its main number (TowerRun.rankFloor).
  final bool rankFloor;

  /// The hero never loses two rounds in a row to a stun or a freeze
  /// (EncounterModifiers.towerStunRule).
  final bool stunRule;

  /// The Tower oath's gain and cost (rules 38, tower_oaths.dart); null, none.
  final TowerOathTerms? oath;

  /// Every foe's health times (EncounterModifiers.foeHealthTimes).
  final double foeHealthTimes;

  /// Whether the ranger plays the Tracker (tracker_core.dart): the Tower's
  /// bot says so; else the sweep's own switches (simAimTop).
  final bool trackerOn;

  /// The goblin's hammer's uses carried in (rules 39).
  final int peopleGoblinUses;

  /// The goblin's machine plays (rules 40), and its parts carried in.
  final bool goblinMachineOn;
  final int goblinParts;

  /// The clans' cards of the machine, and the climb's coins.
  final GoblinKit goblinKit;
  final int goblinCoins;

  /// The machine's turn and fight (sim_goblin.dart): its block, added once
  /// the round's own is set; the stats it lent.
  int goblinBlock = 0;
  GoblinDevice? device;
  int goblinDamageLent = 0;
  int goblinDexLent = 0;

  /// The troll's sky carried in (rules 39): night when true.
  final bool peopleTrollNight;

  /// The voidkin's debt carried in (rules 39).
  final int peopleVoidkinDebt;
  int get aimTop => trackerOn ? trackerAimTop : simAimTop;
  double get aimMult => trackerOn ? trackerCalledShot : simAimMult;
  bool get aimBust => trackerOn || simAimBust;
  bool aimSt(String id) =>
      trackerOn ? trackerStarter(id) : simAimStarters.contains(id);
  int get kindleFire => kindlerOn ? kindlerKindle : simKindle;
  bool kindleSt(String id) =>
      kindlerOn ? kindlerStarter(id) : simKindleStarters.contains(id);
  double get kindleHealBurn =>
      kindlerOn ? kindlerHealBurnShare : simKindleHealBurn;
  int meter = 0;

  /// The Drawer's Rime (drawer_rime.dart): its passives held this fight,
  /// whether it plays, the Chill it laid, Absolute Zero spent, and this
  /// round's exact landing (sim_drawer_rime.dart).
  final Set<DrawerRimeSkill> rimeSkills;
  late final bool rime = () {
    final on = drawerRimeFor(c.professionId);
    if (on) simDrawerCount('fights');
    return on;
  }();
  int rimeChillLaid = 0;

  /// The Drawer's spells this round, cast after its die (_openRound).
  void Function()? pendingCasts;
  bool rimeZeroUsed = false;
  bool rimeExactUsed = false;

  /// What [meter] opened the fight with (the Briar Guard's regain stops
  /// there).
  int meterOpening = 0;

  /// [meter] raised by [amount] armour, never past the cap.
  void addMeter(int amount) {
    if (amount <= 0) return;
    meter = max(meter, min(heroMeterCap, meter + amount));
  }

  /// The hero's meter cap: Bastion's Bedrock raises it (carver_bastion.dart).
  int get heroMeterCap => bastionMeterCap(c.maxHealth,
      bedrock: simBastionKit.contains(BastionSkill.bedrock));

  /// The fight opens with the enemies' turn, before the party's first
  /// roll (the fight screen's BattlefieldCondition.ambush, see
  /// [simulateSimFight]).
  bool get ambush => condition == BattlefieldCondition.ambush;

  /// The fight's battlefield condition (battlefield_condition.dart); null,
  /// none. Dark changes nothing here: the hero reads no intent.
  final BattlefieldCondition? condition;

  /// [block] raised by the High Ground, as the fight screen's.
  int highGround(int block) =>
      condition == BattlefieldCondition.highGround && block > 0
          ? (block * highGroundBlockMultiplier).round()
          : block;

  /// A damage-only multiplier on every enemy, after the curve (the fight
  /// screen's EncounterModifiers.damageMultiplier).
  final double damageMultiplier;

  /// The spare die rolled once in the first round, before the hero's own
  /// (see [simulateSimFight]); none when empty. [spareTurn] is set while it
  /// is played.
  final List<Map<String, dynamic>> spareFaces;
  final Map<String, String> spareAssignments;
  bool spareTurn = false;

  /// Records the blows the hero takes (the Tower's death recap,
  /// fight_recap.dart); null, nothing recorded. It reads nothing back.
  final FightRecapRecorder? recap;

  /// The sky and the field anomaly the fight is set under (see
  /// [simulateSimFight]); null, none.
  final WeatherEffects? weather;
  final FieldAnomalyPlan? anomaly;

  /// [amount] of [element] after the sky and the anomaly (when it is upon
  /// the fight), struck by the party or by an enemy: the fight screen's
  /// _groundDamage.
  int ground(int amount, String element, {required bool byParty}) {
    final skied = weather?.damage(amount, element) ?? amount;
    final plan = anomaly;
    if (plan == null) return skied;
    return plan.damage(skied, element, byParty: byParty, round: rounds);
  }

  /// The anomaly's ticks as a party round opens (the fight screen's
  /// _applyTicks): the hero, and every living enemy or one of them; wounds
  /// never finish anyone.
  void groundTicks() {
    final plan = anomaly;
    if (plan == null) return;
    for (final hit in plan.ticksAt(rounds)) {
      if (hit.onParty) {
        if (c.isKnockedOut) continue;
        final amount = hit.amountFor(c.maxHealth);
        if (!hit.mend) {
          recap?.hit(
              foe: -1,
              skill: 'ground',
              damage:
                  c.currentHealth - healthAfterHurt(c.currentHealth, amount),
              round: rounds);
        }
        c.currentHealth = hit.mend
            ? min(c.maxHealth, c.currentHealth + amount)
            : healthAfterHurt(c.currentHealth, amount);
        continue;
      }
      final living = [
        for (final e in ens)
          if (e.isAlive) e,
      ];
      if (living.isEmpty) continue;
      final targets =
          hit.one ? [living[random.nextInt(living.length)]] : living;
      for (final e in targets) {
        final amount = hit.amountFor(e.maxHealth);
        e.health = hit.mend
            ? min(e.maxHealth, e.health + amount)
            : healthAfterHurt(e.health, amount);
      }
    }
  }

  // What the fight keeps from round to round, set in _setup (where each
  // is explained), in the order it sets them.
  late final ContextRule? ctx;
  late int ctxRound;
  late final GearEffects gear;
  late int writ;
  late int edge;
  late int crowsHits;
  late bool silencePending;
  late bool silenced;
  late bool hexPending;
  late final Set<int> cursedFaces;
  late int emberCharges;
  late final bool lending;
  late bool secondWindAvailable;
  late final ThornsBank thornsBank;
  late final FractionBank strikeBank;
  late final FractionBank guardBank;
  late final FractionBank mendBank;
  late int phasesEntered;
  late int healsGiven;

  /// What the hero's heals healed this fight, by where they came from (as
  /// the heal rule worked them out, before what full health caps).
  late final Map<HealSource, int> healedBy;
  late bool packBroken;
  late final ProfessionCore core;
  late int fury;
  late int fire;
  late final TrailDeck? trail;
  late final ({List<String> ids, Set<Spec> halved}) held;
  late final Set<Spec> specs;
  late int specRound;
  late final SpecMods mods;
  late double ledgerChain;
  late bool wellRefilled;
  late bool fireLingered;
  late int specGold;
  late final Set<_SimEnemy> specFed;
  late bool broadsideUsed;

  /// How often each of the hero's Growth faces has been played this fight
  /// (face index -> uses): each use adds growthStep to the next (the fight
  /// screen's _growthUses).
  final Map<int, int> growthUses = {};
  late final int baseMaxHealth;
  late final double packMultiplier;
  late final bool isElite;
  late final List<bool> bossFlags;
  late FightGoal goal;
  late List<SquadRole?> roles;
  late final int? tideCap;
  late final Doctrine? doctrine;
  late final List<_SimEnemy> ens;
  late final Map<String, dynamic> availableSkills;

  /// The hero's people skill's state (people_core.dart), null with none.
  PeopleFight? people;
  late final Map<String, int> casts;
  late int manaGained;
  late int potionsUsed;

  /// The foes that fled on morale (they wavered and broke) this fight.
  late int fled;
  late int rounds;
  late final Set<_SimEnemy> fed;

  // What a round keeps between its phases, set afresh each round (see
  // _openRound, _companionsTurn and _answerPartyTurn).
  var playedDefend = false;
  var acted = false;
  var guardArmed = false;
  var stunned = false;
  // The Crows' oath (rules 38): the hits the momentum still holds through
  // this fight.
  var oathHolds = 0;
  // The Compact's store (studies: OathCompactGain), this fight.
  var oathStore = 0.0;
  var block = 0;
  // The app's fight (simEchoFaces, simMomentum, simWardBite, simBonusRolls):
  // the face played last round, the momentum, the ward on the shield, the
  // rolls granted to this round and the next.
  DiceFaceResult? lastPlayed;
  var momentum = 0;
  StatusEffect? ward;
  var bonusRolls = 0;
  var bonusRollsNext = 0;
  void countAppFight(String key) =>
      debugSimAppFight.update(key, (n) => n + 1, ifAbsent: () => 1);

  /// [f] as the hero plays it: an Echo, the face played last round.
  DiceFaceResult echoed(DiceFaceResult f) {
    final source = lastPlayed;
    if (!simEchoFaces || source == null || !f.hasKeyword(FaceKeyword.echo)) {
      return f;
    }
    countAppFight('echo');
    return DiceFaceResult(
      faceIndex: f.faceIndex,
      faceName: source.faceName,
      type: source.type,
      value: source.value,
      linkedSkillID: source.linkedSkillID,
      element: source.element,
      channeledFrom: source.channeledFrom,
      keywords: {...source.keywords}..remove(FaceKeyword.echo),
    );
  }

  var bestHit = 0;
  var alliesActing = 0;
  var alliesDefending = 0;
  SimAlly? guardian;
  var heroGuards = false;

  // Which of the clash rules are in play.
  bool on(String rule) => clash && !clashOff.contains(rule);

  /// What [raw] healing from [source] heals: the heal rule the fight
  /// screen uses (heal_rules.dart), with the ground's rule of [round]
  /// (default this round), the Shrine, and the fatigue when its clash rule
  /// is on.
  int healed(HealSource source, int raw,
      {bool noHealFaces = false, int? round}) {
    // The Healing Machine's Wisdom (rules 40): every heal of the hero's.
    if (raw > 0 && source != HealSource.potion) {
      raw += people?.machine?.healLent ?? 0;
    }
    final healing = healDealt(
      source: source,
      raw: raw,
      noHealFaces: noHealFaces,
      sky: weather?.healFactor ?? 1,
      shrine: condition == BattlefieldCondition.shrine,
      watchfire: core == ProfessionCore.watchfire,
      roundRule: switch (ctx) {
        final rule? => (amount) => rule.heal(amount, round ?? ctxRound),
        null => null,
      },
      fatigue:
          on('fatigue') ? (amount) => fatiguedHeal(amount, healsGiven++) : null,
    );
    if (healing > 0) healedBy[source] = (healedBy[source] ?? 0) + healing;
    return healing;
  }

  bool has(Spec spec) =>
      specs.contains(spec) &&
      (!held.halved.contains(spec) || halvedPlaysIn(specRound));

  // The fire's burns are Light under the Beacon, and the Road Exorcists'.
  bool burnsLight() =>
      has(Spec.beacon) || (has(Spec.ashenHand) && mods.ashenLight);
  // The Ashen Hand: a burn of the fire gives a mana and lifts an
  // affliction.
  void ashenHand(int burned) {
    c.mana = min(c.maxMana, c.mana + ashenManaPerBurn);
    c.currentHealth =
        min(c.maxHealth, c.currentHealth + (burned * mods.ashenMend).round());
    if (c.statusEffects.isNotEmpty) {
      c.statusEffects = c.statusEffects.skip(mods.ashenCleanse).toList();
    }
  }

  // The signs' lend for the fight (see _setup).
  void lendStats(int sign) {
    c.baseDamage += sign * s.stat(damageStatOf(c.professionId));
    c.strength += sign * s.stat('strength');
    c.dexterity += sign * s.stat('dexterity');
    c.constitution += sign * s.stat('constitution');
    c.intelligence += sign * s.stat('intelligence');
    c.wisdom += sign * s.stat('wisdom');
    c.luck += sign * s.stat('luck');
  }

  DifficultyCurve curveFor(MapEntry<String, Map<String, dynamic>> entry) =>
      difficultyCurveFor(
        chapter: chapter,
        zoneMultiplier: zoneMultiplier,
        newGamePlusCycle: newGamePlusCycle,
        isBoss: isBossEnemy(entry.key, entry.value),
      );

  // The goal's early end: a Rout's fallen captain routs the rest, a
  // Subdue's broken fighter yields. True when the party has won by it.
  bool goalMet() {
    if (goal.kind == FightGoalKind.rout) {
      final captain = ens.where((e) => e.isCaptain).firstOrNull;
      if (captain != null && !captain.isAlive) {
        for (final e in ens) {
          e.health = 0;
        }
      }
    } else if (goal.kind == FightGoalKind.subdue) {
      for (final e in ens) {
        if (yieldsNow(e.health, e.maxHealth)) e.health = 0;
      }
    }
    return ens.every((e) => !e.isAlive);
  }

  bool allDead() => on('goal') ? goalMet() : ens.every((e) => !e.isAlive);
  void advancePhases() {
    for (final e in ens) {
      phasesEntered += e.advancePhases();
    }
  }

  // A kill-heal sign feeds once on each enemy's fall.
  void feedKills() {
    // The variants on a kill (spec_variants.dart): the Brig-Born's heal,
    // the Drowned Debt's reshuffle, the Barkbleeders' Rot passed on.
    for (final e in ens) {
      if (e.isAlive || !specFed.add(e) || c.isKnockedOut) continue;
      if (mods.killHealShare > 0 && has(Spec.berserker)) {
        c.currentHealth = min(c.maxHealth,
            c.currentHealth + (c.maxHealth * mods.killHealShare).round());
      }
      if (mods.killReshuffles && has(Spec.corsairsEye)) trail?.reshuffle();
      final rot = poisonDamageFor(e.statusEffects);
      if (mods.rotPasses && has(Spec.feverBlade) && rot > 0) {
        final next = ens.where((o) => o.isAlive).firstOrNull;
        if (next != null) {
          next.statusEffects = withRot(next.statusEffects, rot, share: 1);
        }
      }
    }
    if (s.killHeal <= 0 || c.isKnockedOut) return;
    for (final e in ens) {
      // One that fled is no kill (fight_sign_rounds' _feedSignKills).
      if (e.isAlive || e.fled || !fed.add(e)) continue;
      c.currentHealth = min(c.maxHealth, c.currentHealth + s.killHeal);
    }
  }

  // A sign's status, rolled on [e] at its odds.
  void rollStatuses(List<SignStatusChance> chances, _SimEnemy e) {
    for (final chance in chances) {
      if (!e.isAlive || !chance.rolls(random)) continue;
      e.statusEffects = applyStatusEffect(
        e.statusEffects,
        s.playerInflicted(chance.status),
      );
    }
  }

  // A Skittish enemy hurt below the line flees (the fight screen's
  // _noteSkittishFlights, after the party's dice and after a spell): out
  // of the fight, counted as gone.
  void noteSkittishFlights() {
    for (final e in ens) {
      if (e.isAlive &&
          e.has(EnemyAffix.skittish) &&
          e.health < e.maxHealth * skittishFleeThreshold) {
        e.fled = true;
        e.health = 0;
      }
    }
  }

  _SimEnemy? firstLiving() {
    for (final e in ens) {
      if (e.isAlive) return e;
    }
    return null;
  }

  // The Stitch-Thrust: healing past full strikes the foe ([current] and
  // [max]: the health of the one mended; the hero's by default).
  void overhealed(int healing, {int? current, int? full}) {
    if (!has(Spec.stitchThrust)) return;
    final hit = stitchThrust(
        overheal(healing, current ?? c.currentHealth, full ?? c.maxHealth));
    final target = firstLiving();
    if (hit > 0 && target != null) target.health = max(0, target.health - hit);
  }

  // Who a heal mends (heal_target.dart, the game's default): the most
  // wounded member standing, the healer on a tie. 0 is the hero, then the
  // companions in order.
  int healTargetOf(int healer) => defaultHealTarget([
        (current: c.currentHealth, max: c.maxHealth),
        for (final a in allies) (current: a.currentHealth, max: a.maxHealth),
      ], healer);
  int currentOf(int i) =>
      i == 0 ? c.currentHealth : allies[i - 1].currentHealth;
  int maxOf(int i) => i == 0 ? c.maxHealth : allies[i - 1].maxHealth;
  void mend(int i, int heal) {
    if (i == 0) {
      c.currentHealth = min(c.maxHealth, c.currentHealth + heal);
      // The armour meter: a share of each heal raises it too.
      if (armourMeter) addMeter(armourMeterFromHeal(heal));
    } else {
      final a = allies[i - 1];
      a.currentHealth = min(a.maxHealth, a.currentHealth + heal);
      if (armourMeter) {
        a.meter = max(
            a.meter,
            min(armourMeterCap(a.maxHealth),
                a.meter + armourMeterFromHeal(heal)));
      }
    }
  }

  bool boss(_SimEnemy e) => isBossEnemy(e.id, e.data);
}

/// The round loop: each round's phases in turn, until a side falls or the
/// rounds run out.
extension _SimFightRun on _SimFight {
  SimFightOutcome run() {
    // An ambush: the enemies' turn before round 1, as the fight screen
    // plays it (fight_setup.dart: round 0, the enemies' turn, then the
    // party's first round). Nothing is played yet: no block, no guard.
    if (ambush) {
      final struck = _enemyTurn();
      if (struck != null) return struck;
    }
    while (rounds < maxRounds) {
      rounds++;
      final opened = _openRound();
      if (opened != null) return opened;
      if (rounds == 1 && !stunned && spareFaces.isNotEmpty) {
        _spareDieTurn();
        if (allDead()) return finish(true);
      }
      if (!stunned && c.diceFaces.isNotEmpty) _heroTurn();
      // The Drawer's spells, after its die (_openRound).
      final casts = pendingCasts;
      pendingCasts = null;
      if (casts != null) {
        casts();
        if (allDead()) return finish(true);
      }
      _companionsTurn();
      _deviceTurn();
      final answered = _answerPartyTurn();
      if (answered != null) return answered;
      // Rime: a foe Frozen now is not frozen again next round.
      if (rime) rimeNoteFrozen(ens, (e) => e.statusEffects, rounds);
      final struck = _enemyTurn();
      if (struck != null) return struck;
      final closed = _closeRound();
      if (closed != null) return closed;
    }
    return finish(false);
  }
}
