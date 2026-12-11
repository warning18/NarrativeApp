import 'dart:math';

import '../data/weather_effects.dart';

/// The status effects combat supports. Kept as a closed set (rather than a
/// fully generic effect system) because that's what every caller actually
/// needs to distinguish on: which stat bleeds every turn (Poison, Burn),
/// whose turn disappears (Stun), or how hard a hit lands (Weaken) — see
/// [StatusEffect.magnitude] for how each one reads it. Burn (v2.10, behind
/// [burnOn]) is set by a hero's Fire hit and put out by Water or Ice.
enum StatusEffectType { poison, stun, weaken, burn }

/// Parses a `skills.json`/`enemies.json` `inflictsStatus` string value
/// ("Poison"/"Stun"/"Weaken") into a [StatusEffectType], or null for an
/// absent/empty/unrecognized value — the caller's cue that this skill or
/// move doesn't inflict anything.
StatusEffectType? statusEffectTypeFromString(String? value) {
  switch (value) {
    case 'Poison':
      return StatusEffectType.poison;
    case 'Stun':
      return StatusEffectType.stun;
    case 'Weaken':
      return StatusEffectType.weaken;
    case 'Burn':
      return StatusEffectType.burn;
    default:
      return null;
  }
}

/// One active affliction on a combatant, on either side of a fight.
/// Immutable — [tick] returns a new instance rather than mutating in
/// place, so the fight screen's per-member effect lists stay in charge of
/// when a list actually changes.
class StatusEffect {
  const StatusEffect({
    required this.type,
    required this.remainingTurns,
    this.magnitude = 0,
  });

  final StatusEffectType type;

  /// Turns left, counting the one about to resolve. An effect is dropped
  /// once this reaches 0 after [tick].
  final int remainingTurns;

  /// Poison and Burn: flat damage dealt at the start of each of the
  /// afflicted combatant's rounds. Weaken: percent (0-100) reduction applied to every
  /// hit the afflicted combatant lands while it's active. Unused by Stun —
  /// a turn is either skipped or it isn't, there's no strength to it.
  final int magnitude;

  StatusEffect tick() => StatusEffect(
        type: type,
        remainingTurns: remainingTurns - 1,
        magnitude: magnitude,
      );
}

/// Applies [incoming], replacing any existing effect of the same type
/// rather than stacking with it — landing a second Poison hit on an
/// already-poisoned target refreshes its duration/magnitude to the new hit
/// instead of compounding into an ever-growing tick, which would make
/// dogpiling a single status trivially dominant over any other tactic.
List<StatusEffect> applyStatusEffect(
    List<StatusEffect> current, StatusEffect incoming) {
  return [
    for (final effect in current)
      if (effect.type != incoming.type) effect,
    incoming,
  ];
}

/// Total Poison damage to apply this round, from every Poison effect
/// active on the combatant. [applyStatusEffect] never leaves more than one
/// of the same type active at once, but this stays a sum rather than
/// assuming that.
int poisonDamageFor(List<StatusEffect> effects) => effects
    .where((e) => e.type == StatusEffectType.poison)
    .fold(0, (sum, e) => sum + e.magnitude);

bool isStunned(List<StatusEffect> effects) =>
    effects.any((e) => e.type == StatusEffectType.stun);

/// Reduces [damage] by however much active Weaken effects currently cut it
/// — unchanged with none active. Magnitude is a percent reduction, summed
/// across effects and clamped to 100 so a poorly-authored value (or several
/// stacked from different sources) can't flip the result negative.
int applyWeaken(int damage, List<StatusEffect> effects) {
  final totalPercent = effects
      .where((e) => e.type == StatusEffectType.weaken)
      .fold(0, (sum, e) => sum + e.magnitude)
      .clamp(0, 100);
  if (totalPercent <= 0) return damage;
  return (damage * (1 - totalPercent / 100)).round();
}

/// Shortens [effect]'s duration by [wisdom]'s resistance — 1 round off per
/// 5 points of Wisdom, rounded down. Never drops it below 1 round: Wisdom
/// makes a status wear off faster, it doesn't grant outright immunity, so
/// even a very high-Wisdom character still feels an affliction land.
StatusEffect applyWisdomResistance(StatusEffect effect, int wisdom) {
  if (wisdom <= 0) return effect;
  final reduced = effect.remainingTurns - (wisdom ~/ 5);
  return StatusEffect(
    type: effect.type,
    remainingTurns: reduced < 1 ? 1 : reduced,
    magnitude: effect.magnitude,
  );
}

/// Advances every effect in [effects] by one round, dropping any that have
/// now expired. Called once per combatant per round, at the point their
/// own turn ends — so a freshly-applied effect always gets its full stated
/// duration of turns before counting down at all.
List<StatusEffect> tickStatusEffects(List<StatusEffect> effects) {
  return [
    for (final ticked in effects.map((e) => e.tick()))
      if (ticked.remainingTurns > 0) ticked,
  ];
}

// --- Burn --------------------------------------------------------------------

/// Whether a hero's Fire hit sets a Burn on the foe it lands on (and Water
/// or Ice puts it out). Off until the simulator sweep is read.
const bool burnLive = false;

/// Tests and the sweep pin [burnOn]; null follows [burnLive].
bool? burnOverride;

bool get burnOn => burnOverride ?? burnLive;

/// The turns a Burn lasts once set.
const int burnTurns = 2;

/// The share of the Fire hit that lands that burns each turn after.
const double burnShare = 0.05;

/// The sweep's [burnShare] (TOWER_SWEEP_BURN_SHARE); null keeps it.
double? burnShareOverride;

/// The Burn a Fire hit of [landed] sets: [burnTurns] turns at
/// [burnShare] of the hit a turn, at least 1. Null for a hit that did
/// nothing.
StatusEffect? burnFromHit(int landed) => landed <= 0
    ? null
    : StatusEffect(
        type: StatusEffectType.burn,
        remainingTurns: burnTurns,
        magnitude: max(1, (landed * (burnShareOverride ?? burnShare)).round()));

/// [current] with [incoming] Burn in: the turns start again, and the
/// burn keeps the larger of the two per-turn damages, so a small Fire hit
/// never cools a big burn.
List<StatusEffect> applyBurn(
    List<StatusEffect> current, StatusEffect incoming) {
  final now = burnDamageFor(current);
  return applyStatusEffect(
    current,
    StatusEffect(
      type: StatusEffectType.burn,
      remainingTurns: max(incoming.remainingTurns, burnTurnsLeft(current)),
      magnitude: max(now, incoming.magnitude),
    ),
  );
}

/// [effects] with every Burn put out (a Water or Ice hit).
List<StatusEffect> douseBurn(List<StatusEffect> effects) => [
      for (final effect in effects)
        if (effect.type != StatusEffectType.burn) effect,
    ];

/// Whether a hit of [element] puts a Burn out.
bool dousesBurn(String element) => element == 'Water' || element == 'Ice';

/// The Burn damage the combatant takes at the start of its next turn (0
/// when not burning): "Burn: −N HP next turn".
int burnDamageFor(List<StatusEffect> effects) => effects
    .where((e) => e.type == StatusEffectType.burn)
    .fold(0, (sum, e) => sum + e.magnitude);

/// The turns the Burn has left, counting the next tick (0 when not
/// burning): "T turns left".
int burnTurnsLeft(List<StatusEffect> effects) => effects
    .where((e) => e.type == StatusEffectType.burn)
    .fold(0, (most, e) => max(most, e.remainingTurns));

/// What a landed hit of [element] for [landed] does to [effects] while
/// [burnOn]: Fire sets (or feeds) a Burn, Water and Ice put it out, any
/// other element leaves it. Unchanged with the switch off.
List<StatusEffect> burnAfterHit(
    List<StatusEffect> effects, String element, int landed) {
  if (!burnOn || landed <= 0) return effects;
  if (element == 'Fire') {
    final burn = burnFromHit(landed);
    return burn == null ? effects : applyBurn(effects, burn);
  }
  if (dousesBurn(element) && burnDamageFor(effects) > 0) {
    return douseBurn(effects);
  }
  return effects;
}

// --- The next tick -----------------------------------------------------------

/// Whether the sky's Fire factor (weather_effects.dart: rain ×0.7, snow
/// ×0.75, fog ×0.9, dust ×1.15, ash ×1.2) reaches a Burn's tick as it
/// reaches a Fire hit. Off until swept.
const bool burnSkyLive = false;

/// Tests and the sweep pin [burnSkyOn]; null follows [burnSkyLive].
bool? burnSkyOverride;

bool get burnSkyOn => burnSkyOverride ?? burnSkyLive;

/// The next tick of one damage-over-time status on a fighter: what the
/// status says ([base]), what it deals ([amount]) and why the two differ
/// ([reasons], string ids such as 'weather_rain'), with the turns it has
/// left counting this tick. The fight and the simulator deal [amount]; the
/// fight's pop-ins read the rest, so no screen works the rule out again.
class StatusTick {
  const StatusTick({
    required this.type,
    required this.base,
    required this.amount,
    required this.turnsLeft,
    this.reasons = const [],
  });

  final StatusEffectType type;
  final int base;
  final int amount;
  final int turnsLeft;
  final List<String> reasons;

  @override
  String toString() =>
      'StatusTick(${type.name} $base→$amount ×$turnsLeft $reasons)';
}

/// The next tick of [type] (Poison or Burn) on a fighter with [effects]
/// under [sky]: 0 when the fighter has none. A Burn under a sky with a
/// Fire factor ticks by it while [burnSkyOn] (at least 1).
StatusTick nextTickFor(List<StatusEffect> effects, StatusEffectType type,
    {WeatherEffects? sky}) {
  final base = switch (type) {
    StatusEffectType.poison => poisonDamageFor(effects),
    StatusEffectType.burn => burnDamageFor(effects),
    _ => 0,
  };
  final turns = effects
      .where((e) => e.type == type)
      .fold(0, (most, e) => max(most, e.remainingTurns));
  if (base <= 0 ||
      type != StatusEffectType.burn ||
      sky == null ||
      !burnSkyOn ||
      sky.factorFor('Fire') == 1) {
    return StatusTick(type: type, base: base, amount: base, turnsLeft: turns);
  }
  return StatusTick(
    type: type,
    base: base,
    amount: max(1, sky.damage(base, 'Fire')),
    turnsLeft: turns,
    reasons: ['weather_${sky.kind.name}'],
  );
}
