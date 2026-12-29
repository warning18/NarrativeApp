import 'dart:math';

import '../data/climate.dart' show WeatherKind;
import '../data/weather_effects.dart';
import 'element_stacks.dart' show chillCutPercent;

/// The status effects combat supports. Kept as a closed set (rather than a
/// fully generic effect system) because that's what every caller actually
/// needs to distinguish on: which stat bleeds every turn (Poison, Burn),
/// whose turn disappears (Stun), or how hard a hit lands (Weaken) — see
/// [StatusEffect.magnitude] for how each one reads it. Burn (v2.10, behind
/// [burnOn]) is set by a hero's Fire hit and put out by Water or Ice.
enum StatusEffectType { poison, stun, weaken, burn, chill, shock, frozen }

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
    case 'Chill':
      return StatusEffectType.chill;
    case 'Shock':
      return StatusEffectType.shock;
    case 'Frozen':
      return StatusEffectType.frozen;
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
    this.ignoresWeather = false,
    this.source,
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

  /// A Burn of a skill marked `ignoresWeather` (a legendary fire): the sky
  /// neither dampens its ticks nor puts it out. False for every other.
  final bool ignoresWeather;

  /// Where the effect came from, when it matters to the plate: a Stun set by
  /// Shock (element_stacks.dart) carries [statusSourceElectricity], so it
  /// can show as electric; a shield bash's Stun and every other effect
  /// carry null. No rule reads it.
  final String? source;

  StatusEffect tick() => StatusEffect(
        type: type,
        remainingTurns: remainingTurns - 1,
        magnitude: magnitude,
        ignoresWeather: ignoresWeather,
        source: source,
      );
}

/// Applies [incoming], replacing any existing effect of the same type
/// rather than stacking with it — landing a second Poison hit on an
/// already-poisoned target refreshes its duration/magnitude to the new hit
/// instead of compounding into an ever-growing tick, which would make
/// dogpiling a single status trivially dominant over any other tactic.
/// [StatusEffect.source] of a Stun that Shock set (an Electricity hit's
/// charge, either way).
const String statusSourceElectricity = 'Electricity';

/// Whether [effects] hold a Stun that Shock set (the plate's electric stun).
bool isShockStunned(List<StatusEffect> effects) => effects.any(
      (e) =>
          e.type == StatusEffectType.stun &&
          e.source == statusSourceElectricity,
    );

List<StatusEffect> applyStatusEffect(
  List<StatusEffect> current,
  StatusEffect incoming,
) {
  return [
    for (final effect in current)
      if (effect.type != incoming.type) effect,
    incoming,
  ];
}

/// [incoming] (a Weaken a calling's starter lays: the Inker's Low Blow, the
/// Tracker's Hobble) over [current]'s, never against the player: a stronger
/// Weaken still running stays, and the longer of the two is kept (#1842).
List<StatusEffect> applyWeakenOver(
  List<StatusEffect> current,
  StatusEffect incoming,
) {
  final held =
      current.where((e) => e.type == StatusEffectType.weaken).firstOrNull;
  if (held == null) return applyStatusEffect(current, incoming);
  final best = held.magnitude > incoming.magnitude ? held : incoming;
  return applyStatusEffect(
    current,
    StatusEffect(
      type: StatusEffectType.weaken,
      remainingTurns: max(held.remainingTurns, incoming.remainingTurns),
      magnitude: best.magnitude,
      source: best.source,
    ),
  );
}

/// Total Poison damage to apply this round, from every Poison effect
/// active on the combatant. [applyStatusEffect] never leaves more than one
/// of the same type active at once, but this stays a sum rather than
/// assuming that.
int poisonDamageFor(List<StatusEffect> effects) => effects
    .where((e) => e.type == StatusEffectType.poison)
    .fold(0, (sum, e) => sum + e.magnitude);

/// Whether the fighter loses their turn: a Stun, or Frozen (element_stacks
/// .dart's Chill).
bool isStunned(List<StatusEffect> effects) => effects.any(
      (e) =>
          e.type == StatusEffectType.stun || e.type == StatusEffectType.frozen,
    );

/// [effects] without what costs a turn (a Stun, Frozen): the Tower's stun
/// rule, a round lost is not followed by another.
List<StatusEffect> withoutLostTurn(List<StatusEffect> effects) => [
      for (final e in effects)
        if (e.type != StatusEffectType.stun &&
            e.type != StatusEffectType.frozen)
          e,
    ];

/// Reduces [damage] by however much active Weaken effects currently cut it
/// — unchanged with none active. Magnitude is a percent reduction, summed
/// across effects and clamped to 100 so a poorly-authored value (or several
/// stacked from different sources) can't flip the result negative.
int applyWeaken(int damage, List<StatusEffect> effects) {
  // A Chill cuts the hits as a Weaken does (element_stacks.dart).
  final totalPercent = (effects
              .where((e) => e.type == StatusEffectType.weaken)
              .fold(0, (sum, e) => sum + e.magnitude) +
          chillCutPercent(effects))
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
/// or Ice puts it out). Live since v2.10.326 (the user's proposal A).
const bool burnLive = true;

/// Tests and the sweep pin [burnOn]; null follows [burnLive].
bool? burnOverride;

bool get burnOn => burnOverride ?? burnLive;

/// The turns a Burn lasts once set, unless its skill's `dot` says.
const int burnTurns = 2;

/// A plain Fire face's Burn (an Attack face of a Fire die, a Fire spell
/// with no `dot`): this percent of the striker's base damage a turn.
const int burnPlainPower = 5;

/// A Fire skill's light Burn by default (no `dot`): [burnSlope] × (2 −
/// its multiplier) percent of its strike base a turn, at least
/// [burnFloorPower]: the more a skill hits, the less it burns (m 1.0 →
/// 10 %, 1.5 → 5 %, 1.8 → 2 %).
const double burnSlope = 10;
const int burnFloorPower = 2;

/// What a level of the skill adds to its Burn, as to its damageMod
/// (applySkillTier): +25 % a tier.
const double burnPerTier = 0.25;

/// Whether the skills that trade their hit for a Burn (`dot.multiplier`:
/// Ember Coal and Scorched Hymn all of it, Pyre Heart half) do so; null
/// follows [burnOn]. The sweep turns them off alone.
bool? burnTradesOverride;

bool get burnTradesOn => burnTradesOverride ?? burnOn;

/// A skill record's `dot` field: the status it lays and how hard.
/// `power` is a percent of the strike base (the striker's base damage and
/// the skill's damageMod) a turn, for `turns` turns; `multiplier`, when
/// given, is the skill's own multiplier while [burnTradesOn] (what it
/// gave up for the status: 0, no hit at all).
class SkillDot {
  const SkillDot({
    required this.status,
    required this.power,
    this.turns = burnTurns,
    this.multiplier,
  });

  final StatusEffectType status;
  final int power;
  final int turns;
  final double? multiplier;

  static SkillDot? of(Map<String, dynamic>? skill) {
    final raw = skill?['dot'];
    if (raw is! Map) return null;
    final status = statusEffectTypeFromString(raw['status']?.toString());
    final power = (raw['power'] as num?)?.toInt() ?? 0;
    if (status == null || power <= 0) return null;
    return SkillDot(
      status: status,
      power: power,
      turns: (raw['turns'] as num?)?.toInt() ?? burnTurns,
      multiplier: (raw['multiplier'] as num?)?.toDouble(),
    );
  }
}

/// [skill] (a skills.json record, before its tier) with its traded
/// multiplier in while [burnTradesOn]: what applySkillTier starts from.
Map<String, dynamic> withDotTrade(Map<String, dynamic> skill) {
  if (!burnTradesOn) return skill;
  final m = SkillDot.of(skill)?.multiplier;
  if (m == null) return skill;
  return {...skill, 'damageMultiplier': m, 'baseMultiplier': m};
}

/// The Burn a strike sets while [burnOn]: [element] must be Fire.
/// [faceType] is the face played ('Attack', a plain face at
/// [burnPlainPower]; 'Skill', [skill]'s; 'Spell', a spell, as a plain
/// face; any other, none). [skill] is the tiered record of the skill cast
/// (applySkillTier: its 'skillTier' and 'baseMultiplier' kept);
/// [baseDamage] the striker's; [dealt] what the strike dealt: nothing
/// dealt, no Burn, unless the skill traded its hit for it. A skill that
/// does not strike (a heal, a buff) sets none.
StatusEffect? burnForStrike({
  required String faceType,
  required String element,
  Map<String, dynamic>? skill,
  required int baseDamage,
  required int dealt,
}) {
  if (!burnOn || element != 'Fire') return null;
  if (faceType == 'Attack' || faceType == 'Spell') {
    return dealt <= 0
        ? null
        : _burn(baseDamage * burnPlainPower / 100, burnTurns, false);
  }
  if (faceType != 'Skill' || skill == null) return null;
  final ignores = skill['ignoresWeather'] == true;
  final raw = SkillDot.of(skill);
  // A `dot` that trades the hit counts only while the trade is made: else
  // the skill hits in full and burns as any other.
  final dot = raw != null &&
          raw.status == StatusEffectType.burn &&
          (raw.multiplier == null || burnTradesOn)
      ? raw
      : null;
  if (dealt <= 0 && dot?.multiplier == null) return null;
  final tier = (skill['skillTier'] as num?)?.toInt() ?? 0;
  final damageMod = (skill['damageMod'] as num?)?.toInt() ?? 0;
  final m = (skill['baseMultiplier'] as num?)?.toDouble() ??
      (skill['damageMultiplier'] as num?)?.toDouble() ??
      1.0;
  final strikes = damageMod > 0 || m > 1 || dot != null;
  if (!strikes) return null;
  final base = baseDamage + damageMod;
  final power =
      dot?.power ?? max(burnFloorPower, (burnSlope * (2.0 - m)).round());
  return _burn(
    base * power / 100 * (1 + burnPerTier * tier),
    dot?.turns ?? burnTurns,
    ignores,
  );
}

StatusEffect? _burn(double perTurn, int turns, bool ignoresWeather) =>
    turns <= 0
        ? null
        : StatusEffect(
            type: StatusEffectType.burn,
            remainingTurns: turns,
            magnitude: max(1, perTurn.round()),
            ignoresWeather: ignoresWeather,
          );

/// [current] with [incoming] Burn in: the turns start again, and the
/// burn keeps the larger of the two per-turn damages, so a small Fire hit
/// never cools a big burn.
List<StatusEffect> applyBurn(
  List<StatusEffect> current,
  StatusEffect incoming,
) {
  final now = burnDamageFor(current);
  return applyStatusEffect(
    current,
    StatusEffect(
      type: StatusEffectType.burn,
      remainingTurns: max(incoming.remainingTurns, burnTurnsLeft(current)),
      magnitude: max(now, incoming.magnitude),
      ignoresWeather: incoming.ignoresWeather ||
          current.any(
            (e) => e.type == StatusEffectType.burn && e.ignoresWeather,
          ),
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

/// What a landed hit of [element] does to [effects] while [burnOn]: a
/// Water or Ice hit puts a Burn out. Unchanged otherwise (a Fire strike
/// sets its Burn through [burnForStrike]).
List<StatusEffect> burnAfterHit(
  List<StatusEffect> effects,
  String element,
  int landed,
) {
  if (!burnOn || landed <= 0) return effects;
  if (dousesBurn(element) && burnDamageFor(effects) > 0) {
    return douseBurn(effects);
  }
  return effects;
}

/// Whether a foe's Fire blow burns the party (and its Water or Ice puts a
/// party member's burn out), as the party's burns a foe: fighters are the
/// same on both sides (the user's rule). Null follows [burnOn]; the sweep
/// turns it off alone to measure each side.
bool? burnFoesOverride;

bool get burnFoesOn => burnFoesOverride ?? burnOn;

/// What a foe's blow does to the burn of the party member it struck:
/// [skillId] and [skill] the move's skill (empty and null for a plain
/// blow), [element] its element, [foeDamage] the foe's damage (its strike
/// base), [dealt] what it dealt. Water or Ice puts a burn out; Fire sets
/// one as a hero's Fire sets one on a foe.
List<StatusEffect> burnAfterFoeBlow(
  List<StatusEffect> effects, {
  required String skillId,
  required String element,
  Map<String, dynamic>? skill,
  required int foeDamage,
  required int dealt,
}) {
  if (!burnFoesOn) return effects;
  final plain = skillId.isEmpty;
  final hitElement = plain ? 'None' : element;
  final doused = burnAfterHit(effects, hitElement, dealt);
  return burnAfterStrike(
    doused,
    burnForStrike(
      faceType: plain ? 'Attack' : 'Skill',
      element: hitElement,
      skill: skill,
      baseDamage: foeDamage,
      dealt: dealt,
    ),
  );
}

/// [effects] of a fighter who plays a Water or Ice skill: their own burn
/// goes out (either side, while [burnOn]).
List<StatusEffect> selfDouse(List<StatusEffect> effects, String element) =>
    burnOn && dousesBurn(element) && burnDamageFor(effects) > 0
        ? douseBurn(effects)
        : effects;

/// [effects] with the Burn of [burn] in (null: unchanged).
List<StatusEffect> burnAfterStrike(
  List<StatusEffect> effects,
  StatusEffect? burn,
) =>
    burn == null ? effects : applyBurn(effects, burn);

/// A rain storm's turn of the round while [burnSkyOn]: every Burn that the
/// weather reaches goes out. Unchanged under any other sky.
List<StatusEffect> stormDouse(List<StatusEffect> effects, WeatherEffects sky) {
  if (!burnOn || !burnSkyOn || !sky.storm || sky.kind != WeatherKind.rain) {
    return effects;
  }
  if (!effects.any(
    (e) => e.type == StatusEffectType.burn && !e.ignoresWeather,
  )) {
    return effects;
  }
  return [
    for (final e in effects)
      if (e.type != StatusEffectType.burn || e.ignoresWeather) e,
  ];
}

// --- The next tick -----------------------------------------------------------

/// Whether the sky's Fire factor (weather_effects.dart: rain ×0.7, snow
/// ×0.75, fog ×0.9, dust ×1.15, ash ×1.2) reaches a Burn's tick as it
/// reaches a Fire hit, and a rainstorm puts a Burn out. Live since v2.10.326.
const bool burnSkyLive = true;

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
    this.doused = false,
  });

  final StatusEffectType type;
  final int base;
  final int amount;
  final int turnsLeft;
  final List<String> reasons;

  /// A rain storm puts the Burn out after this tick.
  final bool doused;

  @override
  String toString() =>
      'StatusTick(${type.name} $base→$amount ×$turnsLeft $reasons)';
}

/// The next tick of [type] (Poison or Burn) on a fighter with [effects]
/// under [sky]: 0 when the fighter has none. A Burn under a sky with a
/// Fire factor ticks by it while [burnSkyOn] (at least 1); a rain storm puts
/// it out as the round turns ([stormDouse]), so it has one tick left (#1826).
StatusTick nextTickFor(
  List<StatusEffect> effects,
  StatusEffectType type, {
  WeatherEffects? sky,
}) {
  final base = switch (type) {
    StatusEffectType.poison => poisonDamageFor(effects),
    StatusEffectType.burn => burnDamageFor(effects),
    _ => 0,
  };
  final lasting = effects
      .where((e) => e.type == type)
      .fold(0, (most, e) => max(most, e.remainingTurns));
  final doused = type == StatusEffectType.burn &&
      sky != null &&
      !identical(stormDouse(effects, sky), effects);
  final turns = doused ? min(1, lasting) : lasting;
  final shielded = effects.any(
    (e) => e.type == StatusEffectType.burn && e.ignoresWeather,
  );
  if (base <= 0 ||
      type != StatusEffectType.burn ||
      sky == null ||
      shielded ||
      !burnSkyOn ||
      sky.factorFor('Fire') == 1) {
    return StatusTick(
      type: type,
      base: base,
      amount: base,
      turnsLeft: turns,
      doused: doused,
    );
  }
  return StatusTick(
    type: type,
    base: base,
    amount: max(1, sky.damage(base, 'Fire')),
    turnsLeft: turns,
    reasons: ['weather_${sky.kind.name}'],
    doused: doused,
  );
}
