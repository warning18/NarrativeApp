part of '../sim_combat.dart';

// The simulated hero's spell for the round (simulateSimFight's caster
// policy).

/// The sweep's "spell-first" player (TOWER_SWEEP_SPELLFIRST): every spell
/// the mana pays for, round after round, as the fight screen allows (it
/// sets no limit a round), with no heal kept in reserve; the die after.
/// False: the caster policy below.
bool simSpellFirst = false;

/// The sweep's spell levers: each spell after the first in a round costs
/// [simSpellStep] more mana per spell already cast ([simSpellsThisRound],
/// reset as the round opens); [simSpellCostDelta] adds to a spell's cost and
/// [simSpellAmountScale] scales what it deals, by id. Neutral by default.
int simSpellStep = 0;
int simSpellsThisRound = 0;
final Map<String, int> simSpellCostDelta = {};
final Map<String, double> simSpellAmountScale = {};

/// The Drawer's starters (drawer_core.dart): this round's Open Vein,
/// Brimming Hand and Two Hands used (reset with [simSpellsThisRound]), and
/// the fight's last spell's element (reset as a fight opens).
bool simDrawerVeinUsed = false;
bool simDrawerBrimmed = false;
bool simDrawerHandsUsed = false;
String? simDrawerLastElement;

/// The sweep's fishing Drawer (QA's sweep of v2.10.347: a player may fish
/// for Mana faces on purpose): 1, a Mana face that has poured is rerolled
/// while the pool has room (it gives nothing more at confirm); 2, every
/// face is rerolled while the pool has room and rolls are left. 0: the
/// bot's own rerolls only.
int simDrawerFish = 0;

/// The sweep's Rime bot: whether it plays the freeze lines (an ablation).
bool simRimeFreezes = true;

/// The sweep's Rime bot: whether it saves the pool for a freeze.
bool simRimeSaves = false;

/// The sweep's Rime bot lines (QA's spec): '' the plain bot, 'lock' (the
/// die strikes a foe that is not Frozen), 'shatter' (it strikes a Frozen
/// one).
String simRimeLine = '';

/// The sweep's Rime bot: whether it spends down before the die so the
/// pour can land the pool exactly full (QA's spec).
bool simRimeSpendDown = false;

/// The sweep's Rime bot: whether it builds Chill with Cold Snap while no
/// freeze is in reach (the Chill holds in a Rime fight).
bool simRimeBuilds = false;

/// The sweep's fishing Carver (carver_core.dart): 1, a striking face that
/// has carved is rerolled while Fury stays under the top (the notch is
/// kept); 2, every face is rerolled while Fury is under the top and rolls
/// are left. 0: the bot's own rerolls only.
int simCarverFish = 0;

/// Whether the player answers a wind-up the page tells (docs/simulation/
/// unread-windup.md): 0, never (the bot as ever); 1, as the page told them up
/// to 2.10.500 (the turn it lands, and the turn before when the foe is read
/// at all); 2, the turn before on every foe. One that would cost a quarter of
/// the health left has it seek a guard or a heal ([simWindUpGuards]); one that
/// would fell it has it drink.
int simWindUpReact = 0;
bool simWindUpGuards = true;

/// The Perception the foes' dice are read with on this floor, over the hero's
/// own (tower_gentle_start.dart); set by the Tower's bot.
int simFoeRead = 0;

/// Turns begun with a wind-up told, and the ones only mode 2 tells.
int debugSimWindUpsTold = 0, debugSimWindUpsNew = 0;

/// The sweep's Carver levers (carver-skills.md §0; the core's own, a blow
/// stopped whole and blows through once a turn, are carver_core.dart's
/// carverStopFury and carverThroughOnce): whether a blow that gets through
/// feeds Fury at all, and whether only Attack faces carve.
bool simCarverThroughFury = true;
bool simCarverAttackOnly = false;

/// Whether a blow got through and fed Fury this foes' turn.
bool simCarverThroughFed = false;

/// The Carver's round: its overflow so far, and the starters used.
int simCarverOverflow = 0;
bool simCarverFeetUsed = false;
bool simCarverPriceUsed = false;

/// The sweep's Inker (the rogue's rework, docs/proposals/inker-skills.md):
/// whether it plays, its fishing (1: a striking face that lands while no
/// shadow is held is rerolled, so it becomes the shadow), and its counts.
bool simInkerOn = false;
int simInkerFish = 0;

/// Sharpen: the critical chance (percent) each face rolled away this turn
/// adds to the turn's strikes (0: off).
int simInkerSharpen = 0;

/// Edge (the Inker): its top (0: off). A striking face carves 1 Edge as it
/// lands; at the top the next strike's Flurry hits are both sure criticals
/// and spend it.
int simInkerEdgeTop = 0;

/// The Inker's starters the sweep plays ('quick', 'lowblow', 'twist'), and
/// this turn's Quick Hands used.
Set<String> simInkerStarters = const {};
bool simInkerQuickUsed = false;

/// Low Blow's Weaken (percent).
int simInkerLowBlow = 20;

/// The Edge a fight opens with.
int simInkerOpen = 0;

/// The Inker's trial kit the sweep's rogue holds this fight ('venom' from
/// floor 3, 'sly' from floor 6), set by the Tower's bot by floor; and the
/// floors they come on (0: off).
Set<String> simInkerKit = const {};
int simInkerVenomFloor = 0;
int simInkerSlyFloor = 0;
int simInkerQuickUses = 0;
int simInkerVenomPower = 2;
final Map<String, int> simInkerCount = {};

/// The sweep's Kindler (the cleric's rework, docs/proposals/kindler-skills.md):
/// the fire a kindling face (a Mana face, or a Skill face that heals or
/// gives mana) adds to the Watchfire as it lands (0: off).
int simKindle = 0;
final Map<String, int> simKindleCount = {};

/// The Kindler's starters the sweep plays ('ward', 'sanctuary', 'coals'),
/// this turn's Ember Ward used, and the round-end burn's multiplier (2.0,
/// the live Watchfire's).
Set<String> simKindleStarters = const {};
bool simKindleWardUsed = false;
double simKindleBurn = 2.0;

/// What a heal from the die burns the foe for, times itself (2.0, the live
/// Watchfire's watchfireHealBurnShare).
double simKindleHealBurn = 2.0;

/// The sweep's Tracker (the ranger's rework, docs/proposals/tracker-skills.md):
/// Aim's top (0: off); a striking face carves 1 Aim as it lands; at exactly
/// the top the next strike is a Called Shot (times [simAimMult], Pierces);
/// with [simAimBust], a notch past the top scatters the Aim to 0, else it
/// is lost. The bot rerolls nothing while the shot is ready.
int simAimTop = 0;
double simAimMult = 2.0;
bool simAimBust = true;
final Map<String, int> simAimCount = {};

/// The Tracker's starters the sweep plays ('breath', 'hobble', 'patience'),
/// this turn's Steady Breath and this fight's Patience used.
Set<String> simAimStarters = const {};
bool simAimBreathUsed = false;
bool simAimPatienceUsed = false;

/// The Bastion kit the sweep's Carver holds this fight (carver_bastion.dart),
/// set by the Tower's bot by floor; empty outside a Bastion fight.
Set<BastionSkill> simBastionKit = const {};

/// Bastion's once-a-fight and once-a-round uses.
bool simBastionUnbrokenUsed = false;
bool simBastionOverbuiltUsed = false;

/// The sweep's Bastion bot: whether it spends Fury on the arts.
bool simBastionArts = true;

/// The Carver's events the sweep's climbs saw (notches carved, overflow,
/// heavy blows, fights): the income read.
final Map<String, int> simCarverCount = {};

/// Whether the simulated Drawer casts after its die (as the fight lets it:
/// the pour first), not before like the other callings.
bool simDrawerCastsAfter = true;

/// The Drawer's events the sweep's climbs saw, by name (exact landings,
/// freezes, melts, held pours, fights): a hunt for loops and dead engines.
final Map<String, int> simDrawerTally = {};

/// The floor band of the fight being swept ('f1-9', 'f10+'; set by the
/// Tower's bot): [simDrawerTally] counts each event under it too.
String simDrawerBand = '';

/// Counts [key] in [simDrawerTally], and under [simDrawerBand].
void simDrawerCount(String key) {
  simDrawerTally[key] = (simDrawerTally[key] ?? 0) + 1;
  if (simDrawerBand.isNotEmpty) {
    final banded = '$key@$simDrawerBand';
    simDrawerTally[banded] = (simDrawerTally[banded] ?? 0) + 1;
  }
}

/// Every spell the sweep's climbs cast, by id (read and cleared by the
/// sweep after each climb, to see which spells carry a run).
final Map<String, int> simSpellTally = {};

/// The Kindler's overheal (QA's line): it casts its best heal per mana at
/// any health, the overflow feeding the Watchfire. The bot's habit since
/// v2.10.427; the sweep's TOWER_SWEEP_OVERHEAL=off turns it off.
bool simKindlerOverheal = true;

/// The caster policy, one spell a round at most: heal below half, cleanse
/// an affliction, the strongest affordable damage spell (keeping the
/// cheapest heal's cost in reserve unless the spell finishes an enemy),
/// block against a heavy combined swing, a hex on an enemy that will live
/// long enough to feel it. Returns the block granted this round. [signs]
/// lower the costs, lift what spells deal and heal, and add their status.
/// [onSpellHeal] hears a heal before it lands (the Watchfire's feed).
int _castSpellIfWorth(
  SimCharacter c,
  List<_SimEnemy> ens,
  Map<String, dynamic> items,
  Random random,
  Map<String, int> casts, {
  Map<String, ItemSet> itemSets = const {},
  SignEffects signs = SignEffects.none,
  bool clash = false,
  bool react = true,
  int round = 0,
  int Function(int)? healed,
  void Function(int healing)? onSpellHeal,
  bool kindlerOverheal = false,
  int Function(int raw, String element)? partyBlow,
  bool ashWell = false,
  double fullWellMultiplier = 1,
  double fullWellHealShare = 0,
  double spellLifeShare = 0,
  int spellDiscount = 0,
  int fireReactionTimes = 1,
  bool lingeringHex = false,
  void Function()? onSpellHit,
  WeatherEffects? sky,
  bool drawerStarters = false,
  _RimeHooks? rime,
  TowerOathTerms? oath,
}) {
  final living = ens.where((e) => e.isAlive).toList();
  // The Penitents' oath (rules 38): a free spell casts with no mana.
  final free = oath?.spellFree(simSpellsThisRound) ?? false;
  if (c.knownSpells.isEmpty || living.isEmpty || (c.mana <= 0 && !free)) {
    return 0;
  }
  // The Penitents' oath: a spell's health price; none is cast that would
  // leave the hero under it.
  final price = oath?.spellHealth ?? 0;
  if (price > 0 && c.currentHealth <= price) return 0;

  int baseCostOf(SpellSpec spell) =>
      max(
          1,
          (ashWell
                  ? ashWellSpellCost(signs.spellCost(spell.manaCost))
                  : signs.spellCost(spell.manaCost)) -
              spellDiscount) +
      (simSpellCostDelta[spell.id] ?? 0) +
      simSpellStep * simSpellsThisRound;
  // Two Hands: once a round, a spell of another element than the last
  // costs 1 less.
  int costOf(SpellSpec spell) {
    if (free) return 0;
    final cost = drawerStarters
        ? drawerTwoHandsCost(baseCostOf(spell), spell.element,
            lastElement: simDrawerLastElement, used: simDrawerHandsUsed)
        : baseCostOf(spell);
    // The Penitents' oath (rules 38): a spell costs less mana.
    return oath?.spellCost(cost) ?? cost;
  }

  // Open Vein: the one mana the pool is short of, paid in health.
  bool vein(SpellSpec spell) =>
      drawerStarters &&
      drawerVeinCovers(c.mana, costOf(spell), c.currentHealth,
          used: simDrawerVeinUsed);
  int amountOf(SpellSpec spell) {
    // Rime's Glacier: block equal to the pool (before it is paid).
    if (spell.id == rimeGlacierId) return c.mana;
    final amount = spellAmountFor(
      spell,
      intelligence: c.intelligence,
      wisdom: c.wisdom,
      strength: c.strength,
      level: c.level,
      casterDamage: c.casterDamage(items, spell.element, itemSets: itemSets),
    );
    final scaled = (amount * (simSpellAmountScale[spell.id] ?? 1)).round();
    return spell.effect == SpellEffectKind.damage ||
            spell.effect == SpellEffectKind.heal
        // The Penitents' oath (rules 38): spells hit and heal harder.
        ? (oath?.spellAmount(signs.spellAmount(scaled)) ??
            signs.spellAmount(scaled))
        : scaled;
  }

  void cast(SpellSpec spell) {
    // The Penitents' oath: the spell's health price.
    if (price > 0) c.currentHealth = max(1, c.currentHealth - price);
    final cost = costOf(spell);
    if (c.mana < cost) {
      simDrawerVeinUsed = true;
      c.currentHealth -= drawerVeinHealth;
      c.mana = 0;
    } else {
      c.mana -= cost;
    }
    if (drawerStarters) {
      // Two Hands' own saving, not the oath's (rules 38).
      final base = baseCostOf(spell);
      if (!free &&
          drawerTwoHandsCost(base, spell.element,
                  lastElement: simDrawerLastElement, used: simDrawerHandsUsed) <
              base) {
        simDrawerHandsUsed = true;
      }
      simDrawerLastElement = spell.element;
    }
    casts[spell.id] = (casts[spell.id] ?? 0) + 1;
    simSpellTally[spell.id] = (simSpellTally[spell.id] ?? 0) + 1;
    simSpellsThisRound++;
  }

  final affordable =
      c.knownSpells.where((s) => costOf(s) <= c.mana || vein(s)).toList();
  if (affordable.isEmpty) return 0;

  if (c.currentHealth < 0.5 * c.maxHealth) {
    final heals = affordable
        .where((s) => s.effect == SpellEffectKind.heal)
        .toList()
      ..sort((a, b) => amountOf(b).compareTo(amountOf(a)));
    if (heals.isNotEmpty) {
      final amount = amountOf(heals.first);
      onSpellHeal?.call(healed?.call(amount) ?? amount);
      c.currentHealth = min(
        c.maxHealth,
        c.currentHealth + (healed?.call(amount) ?? amount),
      );
      cast(heals.first);
      return 0;
    }
  }

  // The Kindler's overheal (QA's best line, v2.10.427): a heal past full
  // feeds the Watchfire, so the Kindler casts its best heal at any health
  // while the fire has room.
  // The Tower's Kindler only ([kindlerOverheal]): the story's cleric
  // keeps its heal-below-half rule (boss_balance_test).
  if (simKindlerOverheal && kindlerOverheal && onSpellHeal != null) {
    final heals = affordable
        .where((s) => s.effect == SpellEffectKind.heal)
        .toList()
      ..sort((a, b) => (amountOf(b) / max(1, costOf(b)))
          .compareTo(amountOf(a) / max(1, costOf(a))));
    if (heals.isNotEmpty) {
      final amount = amountOf(heals.first);
      onSpellHeal(healed?.call(amount) ?? amount);
      c.currentHealth = min(
        c.maxHealth,
        c.currentHealth + (healed?.call(amount) ?? amount),
      );
      cast(heals.first);
      return 0;
    }
  }

  if (c.statusEffects.isNotEmpty) {
    final cleanse = affordable
        .where((s) => s.effect == SpellEffectKind.cleanse)
        .firstOrNull;
    if (cleanse != null) {
      c.statusEffects = [];
      cast(cleanse);
      return 0;
    }
  }

  // Rime's bot: a freeze in reach first (a foe topped to the live cap by
  // Cold Snap or Still Air, the cheaper first).
  if (rime != null && simRimeFreezes) {
    final chills = affordable.where((s) => rimeChillSpell(s.id)).toList()
      ..sort((a, b) => costOf(a).compareTo(costOf(b)));
    for (final spell in chills) {
      final power = spell.status?.magnitude ?? 1;
      final freezes = living
          .where((e) =>
              rime.canFreeze(e) &&
              stacksOf(e.statusEffects, StatusEffectType.chill) + power >=
                  rimeFreezeStacks)
          .toList();
      if (freezes.isEmpty) continue;
      if (spell.target == SpellTarget.allEnemies) {
        for (final e in living) {
          rime.chill(e, power);
        }
      } else {
        rime.chill(
            freezes.reduce((a, b) => a.damage >= b.damage ? a : b), power);
      }
      cast(spell);
      return 0;
    }
    // The one-round freeze: Cold Snap, then Still Air on the foe that hits
    // hardest (1 + 2 Chill), when the pool pays both.
    final snap = c.knownSpells.where((s) => s.id == rimeColdSnapId).firstOrNull;
    final still =
        c.knownSpells.where((s) => s.id == rimeStillAirId).firstOrNull;
    final open = living.where(rime.canFreeze).toList();
    if (snap != null && still != null && open.isNotEmpty) {
      if (costOf(snap) + costOf(still) <= c.mana) {
        final target = open.reduce((a, b) => a.damage >= b.damage ? a : b);
        for (final e in living) {
          rime.chill(e, snap.status?.magnitude ?? 1);
        }
        cast(snap);
        if (rime.canFreeze(target)) {
          rime.chill(target, still.status?.magnitude ?? 2);
        }
        cast(still);
        return 0;
      }
      // Saving for it: no other spell while the pool cannot pay the freeze
      // yet, unless one finishes a foe.
      if (simRimeSaves &&
          !affordable.any((s) =>
              s.effect == SpellEffectKind.damage &&
              living.any((e) => e.health <= amountOf(s)))) {
        return 0;
      }
    }
    // Building (the Chill holds in a Rime fight): Cold Snap on the foes
    // that can still be frozen, once a round, while no freeze is in reach.
    if (simRimeBuilds &&
        snap != null &&
        open.isNotEmpty &&
        costOf(snap) <= c.mana &&
        simSpellsThisRound == 0) {
      for (final e in living) {
        rime.chill(e, snap.status?.magnitude ?? 1);
      }
      cast(snap);
      return 0;
    }
  }

  final reserve = simSpellFirst
      ? null
      : c.knownSpells
          .where((s) => s.effect == SpellEffectKind.heal)
          .map(costOf)
          .fold<int?>(null, (m, v) => m == null ? v : min(m, v));
  final boss = living.any((e) => soloOnlyEnemyIds.contains(e.id));
  final damageSpells = affordable
      .where((s) => s.effect == SpellEffectKind.damage)
      .toList()
    ..sort((a, b) => amountOf(b).compareTo(amountOf(a)));

  // The Burden-Bearer: a spell from a full Well hits harder.
  final fullWell = c.mana >= c.maxMana ? fullWellMultiplier : 1.0;
  for (final spell in damageSpells) {
    // Rime's bot does not melt its own Chill with Fire.
    if (rime != null &&
        spell.element == 'Fire' &&
        living.any((e) =>
            stacksOf(e.statusEffects, StatusEffectType.chill) > 0 ||
            isFrozen(e.statusEffects))) {
      continue;
    }
    final raw = (amountOf(spell) * fullWell).round();
    final amount = partyBlow?.call(raw, spell.element) ?? raw;
    final killable = living.where((e) => e.health <= amount).toList();
    final List<_SimEnemy> targets;
    if (spell.target == SpellTarget.allEnemies) {
      if (living.length < 2 && killable.isEmpty && !boss) continue;
      targets = living;
    } else {
      targets = [
        killable.isNotEmpty
            ? killable.reduce((a, b) => a.damage >= b.damage ? a : b)
            : living.reduce((a, b) => a.damage >= b.damage ? a : b),
      ];
    }
    if (killable.isEmpty &&
        reserve != null &&
        c.mana - costOf(spell) < reserve) {
      continue;
    }
    final rawStatus = spellStatusFor(spell, level: c.level);
    final status =
        rawStatus != null && lingeringHex ? lingered(rawStatus) : rawStatus;
    for (final e in targets) {
      final before = e.health;
      // Rime: Brittle on a Frozen foe, Rime Bite per Chill.
      final hit = amount + (rime?.spellBonus(e, amount) ?? 0);
      if (clash) {
        e.landHit(hit, spell.element, round,
            react: react,
            reactionTimes: spell.element == 'Fire' ? fireReactionTimes : 1);
      } else {
        e.health = max(0, e.health - e.takeHit(hit, spell.element));
      }
      if (e.isAlive) {
        e.statusEffects = burnAfterStrike(
            e.statusEffects,
            burnForStrike(
                faceType: 'Spell',
                element: spell.element,
                baseDamage: c.baseDamage,
                dealt: before - e.health));
      }
      // The Tempest Toll: the spell takes back a share as health; the
      // Spire-Fallen's full-Well spell heals too; the Whisper Ledger steals.
      final dealtHere = before - e.health;
      if (e.isAlive && (chillOn || shockOn)) {
        final stacked = stackAfterHit(e.statusEffects, spell.element,
            landed: dealtHere,
            sky: sky,
            resists: e.resistsStacks,
            strikerBase: c.baseDamage,
            roll: random.nextDouble);
        e.statusEffects = stacked.effects;
        if (stacked.bonus > 0) e.health = max(0, e.health - stacked.bonus);
      }
      final healShare = spellLifeShare + (fullWell > 1 ? fullWellHealShare : 0);
      if (healShare > 0 && dealtHere > 0) {
        c.currentHealth =
            min(c.maxHealth, c.currentHealth + (dealtHere * healShare).round());
      }
      if (dealtHere > 0) onSpellHit?.call();
      if (spell.element != 'None') e.elementsHit.add(spell.element);
      if (status != null && e.isAlive) {
        e.statusEffects = applyStatusEffect(
          e.statusEffects,
          signs.playerInflicted(status),
        );
      }
      // A spell sign's status, on every enemy the spell reaches.
      for (final chance in signs.spellStatuses) {
        if (e.isAlive && chance.rolls(random)) {
          e.statusEffects = applyStatusEffect(e.statusEffects, chance.status);
        }
      }
    }
    cast(spell);
    return 0;
  }

  final threat = living.fold(0, (sum, e) => sum + e.damage);
  if (threat >= 0.35 * c.currentHealth ||
      (living.length >= 2 && threat >= 0.25 * c.maxHealth)) {
    final blocks = affordable
        .where((s) => s.effect == SpellEffectKind.block)
        .toList()
      ..sort((a, b) => amountOf(b).compareTo(amountOf(a)));
    if (blocks.isNotEmpty) {
      final block = amountOf(blocks.first);
      cast(blocks.first);
      return block;
    }
  }

  for (final spell in affordable.where(
    (s) => s.effect == SpellEffectKind.status,
  )) {
    final rawStatus = spellStatusFor(spell, level: c.level);
    if (rawStatus == null) continue;
    final status = lingeringHex ? lingered(rawStatus) : rawStatus;
    final candidates = living
        .where(
          (e) =>
              e.health >
                  2 * c.casterDamage(items, 'None', itemSets: itemSets) &&
              !e.statusEffects.any((x) => x.type == status.type),
        )
        .toList();
    if (candidates.isEmpty) continue;
    final target = candidates.reduce((a, b) => a.health >= b.health ? a : b);
    // Rime's Chill spells lay the live Chill's stacks.
    if (rime != null && rimeChillSpell(spell.id)) {
      for (final e
          in spell.target == SpellTarget.allEnemies ? living : [target]) {
        rime.chill(e, status.magnitude);
      }
      cast(spell);
      return 0;
    }
    target.statusEffects = applyStatusEffect(target.statusEffects, status);
    for (final chance in signs.spellStatuses) {
      if (chance.rolls(random)) {
        target.statusEffects = applyStatusEffect(
          target.statusEffects,
          chance.status,
        );
      }
    }
    cast(spell);
    return 0;
  }
  return 0;
}
