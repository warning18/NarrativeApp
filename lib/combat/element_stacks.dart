// Chill and Charge (the user's "Chill: hits weaker, and if it accumulates,
// at some point it freezes the opponent; physical attacks can break the
// frozen enemy, making a critical. Electricity: when you accumulate too
// much, it can stun"), both ways: a hero's Ice or Electricity hit stacks on
// a foe, a foe's on a hero. Off behind [chillOn] and [shockOn] until swept.
//
// - Chill (Ice): each hit that lands adds stacks (1, a skill's `dot` power
//   for the Ice skills that say more); each stack cuts the chilled one's
//   hits by [chillPercentPerStack] (applyWeaken). At [stacksToTrigger] (2
//   under snow) the fighter is Frozen: it loses its next turn, the stacks
//   go. A boss (or a foe with phases) resists: it stays at the cap.
// - Shatter: a physical hit (element 'None') on a Frozen fighter is a sure
//   critical (×[shatterBonusShare] more) and ends the freeze.
// - Fire melts the Chill and the freeze.
// - Charge (Electricity): each hit adds charge; at [stacksToTrigger] (2
//   under rain) it discharges: Shocked, the next turn lost; a boss resists
//   and takes [shockResistShare] of the striker's base instead.
// - The stacks fall by one at each of the fighter's turns.
// - Storms: under a rain storm an Electricity hit has [stormCritChance] to
//   strike critical; under a snow storm an Ice hit has [snowstormFreezeChance]
//   to freeze at once.
//
// Everything here is pure; the fight and the simulator apply the outcome.
import 'dart:math';

import '../data/climate.dart' show WeatherKind;
import '../data/weather_effects.dart';
import 'status_effect.dart';

/// Whether Ice hits chill (and freeze, shatter, melt). Live since v2.10.326.
const bool chillLive = true;
bool? chillOverride;
bool get chillOn => chillOverride ?? chillLive;

/// Whether Electricity hits charge (and shock, chain). Live since v2.10.326.
const bool shockLive = true;
bool? shockOverride;
bool get shockOn => shockOverride ?? shockLive;

/// The stacks that freeze or shock; one fewer under snow (Chill) or rain
/// (Charge).
const int stacksToTriggerBase = 3;

/// What one Chill stack cuts from the chilled one's hits, in percent.
const int chillPercentPerStack = 10;

/// What a shatter adds to the hit that breaks the ice (a critical's ×1.5).
const double shatterBonusShare = 0.5;

/// What a boss takes when it shrugs a shock off: this share of the
/// striker's base damage.
const double shockResistShare = 0.20;

/// A rain storm's extra chance for an Electricity hit to strike critical.
const double stormCritChance = 0.10;

/// A snow storm's chance for an Ice hit to freeze at once.
const double snowstormFreezeChance = 0.10;

/// The stacks of [type] (Chill or Charge) that trigger under [sky].
int stacksToTrigger(StatusEffectType type, {WeatherEffects? sky}) {
  final kind = sky?.kind;
  if (type == StatusEffectType.chill && kind == WeatherKind.snow) {
    return stacksToTriggerBase - 1;
  }
  if (type == StatusEffectType.shock && kind == WeatherKind.rain) {
    return stacksToTriggerBase - 1;
  }
  return stacksToTriggerBase;
}

/// The stacks of [type] on a fighter with [effects] (0 when none):
/// "Chill 2/3".
int stacksOf(List<StatusEffect> effects, StatusEffectType type) =>
    effects.where((e) => e.type == type).fold(0, (s, e) => s + e.magnitude);

/// Whether the fighter with [effects] is Frozen.
bool isFrozen(List<StatusEffect> effects) =>
    effects.any((e) => e.type == StatusEffectType.frozen);

/// What one hit set off ([StackOutcome.events], in the fight's order).
enum StackEventKind {
  chilled,
  frozen,
  freezeResisted,
  shattered,
  melted,
  charged,
  shocked,
  shockResisted,
  stormCrit,
}

class StackEvent {
  const StackEvent(this.kind, {this.stacks = 0, this.amount = 0});
  final StackEventKind kind;

  /// The stacks after the hit (chilled, charged).
  final int stacks;

  /// The damage it added (shattered, shockResisted, stormCrit).
  final int amount;

  @override
  String toString() => 'StackEvent(${kind.name} $stacks/$amount)';
}

/// The outcome of a hit on a fighter: their [effects] after it, the
/// [bonus] damage it adds (a shatter, a storm's critical, a boss's shock),
/// and the [events] it set off, in order.
class StackOutcome {
  const StackOutcome(this.effects,
      {this.bonus = 0, this.events = const [], this.crit = false});
  final List<StatusEffect> effects;
  final int bonus;
  final List<StackEvent> events;

  /// The hit became a critical (a shatter or a storm's).
  final bool crit;
}

List<StatusEffect> _without(
        List<StatusEffect> effects, Set<StatusEffectType> types) =>
    [
      for (final e in effects)
        if (!types.contains(e.type)) e,
    ];

List<StatusEffect> _withStacks(
        List<StatusEffect> effects, StatusEffectType type, int stacks) =>
    [
      ..._without(effects, {type}),
      if (stacks > 0)
        StatusEffect(
            type: type, remainingTurns: statusLastingTurns, magnitude: stacks),
    ];

/// What a hit of [element] that dealt [landed] does to the stacks of the
/// fighter it struck ([effects]): [power] stacks (a skill's `dot` power),
/// under [sky]; [resists], a boss or a foe with phases; [strikerBase], the
/// striker's base damage (a boss's shock); [roll] gives a number in
/// [0, 1), asked for only under a storm (so the switch off, or a calm sky,
/// draws nothing).
StackOutcome stackAfterHit(
  List<StatusEffect> effects,
  String element, {
  required int landed,
  int power = 1,
  WeatherEffects? sky,
  bool resists = false,
  int strikerBase = 0,
  double Function()? roll,
}) {
  if (landed <= 0) return StackOutcome(effects);
  final events = <StackEvent>[];
  var bonus = 0;
  var crit = false;
  var next = effects;

  // A physical hit shatters the ice: a sure critical, the freeze ends.
  if (chillOn && element == 'None' && isFrozen(next)) {
    final extra = max(1, (landed * shatterBonusShare).round());
    bonus += extra;
    crit = true;
    next = _without(next, {StatusEffectType.frozen});
    events.add(StackEvent(StackEventKind.shattered, amount: extra));
    return StackOutcome(next, bonus: bonus, events: events, crit: crit);
  }

  // Fire melts the Chill and the freeze.
  if (chillOn && element == 'Fire') {
    if (stacksOf(next, StatusEffectType.chill) > 0 || isFrozen(next)) {
      next = _without(next, {StatusEffectType.chill, StatusEffectType.frozen});
      events.add(const StackEvent(StackEventKind.melted));
    }
    return StackOutcome(next, events: events);
  }

  if (chillOn && element == 'Ice' && !isFrozen(next)) {
    final cap = stacksToTrigger(StatusEffectType.chill, sky: sky);
    final snowstorm = sky != null && sky.storm && sky.kind == WeatherKind.snow;
    final instant = snowstorm && roll != null && roll() < snowstormFreezeChance;
    var stacks = stacksOf(next, StatusEffectType.chill) + max<int>(1, power);
    if (instant) stacks = max<int>(stacks, cap);
    if (stacks >= cap) {
      if (resists) {
        next = _withStacks(next, StatusEffectType.chill, cap);
        events.add(StackEvent(StackEventKind.chilled, stacks: cap));
        events.add(const StackEvent(StackEventKind.freezeResisted));
      } else {
        next = [
          ..._without(next, {StatusEffectType.chill}),
          const StatusEffect(type: StatusEffectType.frozen, remainingTurns: 1),
        ];
        events.add(StackEvent(StackEventKind.chilled, stacks: cap));
        events.add(const StackEvent(StackEventKind.frozen));
      }
    } else {
      next = _withStacks(next, StatusEffectType.chill, stacks);
      events.add(StackEvent(StackEventKind.chilled, stacks: stacks));
    }
    return StackOutcome(next, events: events);
  }

  if (shockOn && element == 'Electricity') {
    final rainstorm = sky != null && sky.storm && sky.kind == WeatherKind.rain;
    if (rainstorm && roll != null && roll() < stormCritChance) {
      final extra = max(1, (landed * shatterBonusShare).round());
      bonus += extra;
      crit = true;
      events.add(StackEvent(StackEventKind.stormCrit, amount: extra));
    }
    final cap = stacksToTrigger(StatusEffectType.shock, sky: sky);
    final stacks = stacksOf(next, StatusEffectType.shock) + max<int>(1, power);
    if (stacks >= cap) {
      next = _without(next, {StatusEffectType.shock});
      events.add(StackEvent(StackEventKind.charged, stacks: cap));
      if (resists) {
        final extra = max(1, (strikerBase * shockResistShare).round());
        bonus += extra;
        events.add(StackEvent(StackEventKind.shockResisted, amount: extra));
      } else {
        next = applyStatusEffect(
            next,
            const StatusEffect(
                type: StatusEffectType.stun,
                remainingTurns: 1,
                source: statusSourceElectricity));
        events.add(const StackEvent(StackEventKind.shocked));
      }
    } else {
      next = _withStacks(next, StatusEffectType.shock, stacks);
      events.add(StackEvent(StackEventKind.charged, stacks: stacks));
    }
    return StackOutcome(next, bonus: bonus, events: events, crit: crit);
  }
  return StackOutcome(next);
}

/// The fighter's stacks at their turn: one Chill and one Charge fewer.
List<StatusEffect> decayStacks(List<StatusEffect> effects) {
  if (!chillOn && !shockOn) return effects;
  var next = effects;
  for (final type in const [StatusEffectType.chill, StatusEffectType.shock]) {
    final stacks = stacksOf(next, type);
    if (stacks > 0) next = _withStacks(next, type, stacks - 1);
  }
  return next;
}

/// The Chill's cut on the chilled one's hits, in percent (applyWeaken adds
/// it to a Weaken's).
int chillCutPercent(List<StatusEffect> effects) => chillOn
    ? stacksOf(effects, StatusEffectType.chill) * chillPercentPerStack
    : 0;

/// A skill's stacks a hit ([SkillDot] power for Chill or Charge), 1 else.
int stackPowerOf(Map<String, dynamic>? skill, String element) {
  final dot = SkillDot.of(skill);
  if (dot == null) return 1;
  if (element == 'Ice' && dot.status == StatusEffectType.chill) {
    return dot.power;
  }
  if (element == 'Electricity' && dot.status == StatusEffectType.shock) {
    return dot.power;
  }
  return 1;
}

// --- Foes' critical hits ----------------------------------------------------

/// Whether a foe's blow can strike critical, as a hero's does (the user's
/// "enemy and player are the same"). Off: the user's "remove enemy crit for
/// now" (v2.10.326), until the melee callings have an answer to them.
const bool foeCritLive = false;
bool? foeCritOverride;
bool get foeCritOn => foeCritOverride ?? foeCritLive;

/// A foe's chance to strike critical (a hero with no Luck's: 5 %), and
/// what it adds (×1.5).
const double foeCritChance = 0.05;
const double foeCritMultiplier = 1.5;

/// A foe's blow of [damage] when [roll] (asked for only while [foeCritOn]
/// and the blow lands) falls under [foeCritChance]: ×[foeCritMultiplier],
/// and whether it was critical.
({int damage, bool crit}) foeCritBlow(int damage, double Function() roll) {
  if (!foeCritOn || damage <= 0) return (damage: damage, crit: false);
  if (roll() >= foeCritChance) return (damage: damage, crit: false);
  return (damage: (damage * foeCritMultiplier).round(), crit: true);
}
