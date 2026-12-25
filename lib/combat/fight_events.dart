// What a fight tells the screen's looks as it happens (hooks for UX's fight
// panels and skill effects): each blow that lands, and each round's status
// ticks. Plumbing only: the fight publishes what it has already worked out
// (the damage, the critical roll, the skill and its element) after it has
// applied it, and nothing here is read back by a rule, so a listener can
// never change a fight's outcome. See docs/simulation/fight-hooks.md.
import 'dart:async';

import 'skill_vfx.dart' show VfxTier, vfxTierFor;
import '../data/weather_effects.dart' show WeatherMod;
import 'element_stacks.dart' show StackEvent, StackEventKind;
import 'status_effect.dart' show StatusEffectType;

/// Which side of the fight a hit or a tick landed on.
enum FightSide {
  /// One of the foes ([FightTarget.index] is its place in the fight's foes,
  /// 0 the first; [FightTarget.id] its key, `enemy_0`...).
  foe,

  /// The hero or an ally ([FightTarget.index] is its place in the party, 0
  /// the hero; [FightTarget.id] `player` or the companion's id).
  party,
}

/// Who a hit or a tick landed on.
class FightTarget {
  const FightTarget(this.side, this.index, this.id);

  final FightSide side;
  final int index;
  final String id;

  bool get isFoe => side == FightSide.foe;

  /// The hero himself (not an ally).
  bool get isPlayer => side == FightSide.party && id == 'player';

  @override
  bool operator ==(Object other) =>
      other is FightTarget &&
      other.side == side &&
      other.index == index &&
      other.id == id;

  @override
  int get hashCode => Object.hash(side, index, id);

  @override
  String toString() => 'FightTarget(${side.name} $index $id)';
}

/// Where a hit came from.
enum FightHitKind {
  /// A party member's Attack or Skill face on the foe it aimed at (all its
  /// blows: a Gale Cut's three count as one hit, [FightHitEvent.blows] 3).
  strike,

  /// The share of a strike that a Cleave, a Volley or a chain skill
  /// carries to another foe.
  splash,

  /// A Damage spell on one of its foes.
  spell,

  /// A foe's move on a party member.
  foeMove,
}

/// One hit, after it was applied.
class FightHitEvent {
  const FightHitEvent({
    required this.kind,
    required this.target,
    required this.amount,
    required this.power,
    required this.crit,
    required this.element,
    required this.round,
    this.source,
    this.skillId,
    this.blows = 1,
    this.dodged = false,
    this.weatherMod = WeatherMod.none,
  });

  final FightHitKind kind;
  final FightTarget target;

  /// Who struck (a party member for a strike, a splash or a spell; the foe
  /// for a foe's move).
  final FightTarget? source;

  /// The health it took off [target] (0: blocked, absorbed or dodged).
  final int amount;

  /// How strongly the effect of this hit plays: vfxPowerFor (skill_vfx.dart)
  /// with the same inputs the fight's own effect is played with.
  final double power;

  /// [power] as a tier (vfxTierFor): light, normal, strong, mighty.
  VfxTier get tier => vfxTierFor(power);

  /// The engine's critical roll for the face (PlayerActionResult.isCritical:
  /// criticalChanceFor's roll, or a Momentum surge's guaranteed critical).
  /// A splash shares its strike's. Spells and foes' moves never crit.
  final bool crit;

  /// The skill behind it: the linked skill of a Skill face, the spell's id,
  /// the foe's move id; null for a plain Attack face, '' for a foe's plain
  /// attack.
  final String? skillId;

  /// The element it hit with, as the game data spells it: 'None' (physical),
  /// 'Fire', 'Ice', 'Water', 'Wind', 'Earth', 'Electricity', 'Light',
  /// 'Void'. A foe's plain attack is 'None'. Poison is a status, not an
  /// element: a poisoning skill says so through its [skillId].
  final String element;

  /// A strike's blows (a multi-blow skill); 1 otherwise.
  final int blows;

  /// A foe's move the member dodged ([amount] 0).
  final bool dodged;

  /// What the fight's sky did to [element] on this hit: fed it
  /// ("Charged!"), dampened it ("Doused") or nothing (weather_effects.dart).
  final WeatherMod weatherMod;

  /// The round it landed in (1 the first).
  final int round;

  @override
  String toString() => 'FightHitEvent(${kind.name} $target -$amount '
      '${tier.name}${crit ? ' crit' : ''} skill=$skillId $element r$round)';
}

/// One status tick at the start of a round, after it was applied.
class FightStatusTickEvent {
  const FightStatusTickEvent({
    required this.target,
    required this.amount,
    required this.status,
    required this.round,
  });

  final FightTarget target;

  /// The health it took off [target].
  final int amount;

  /// The status that ticked: Poison or Burn, the statuses that deal damage
  /// each round.
  final StatusEffectType status;

  /// [status] as a string id: 'poison'.
  String get statusId => status.name;

  final int round;

  @override
  String toString() =>
      'FightStatusTickEvent($target -$amount $statusId r$round)';
}

/// The Watchfire's burn at the round's end (the Kindler's fire, a cleric's
/// Watchfire), after it was applied: one event per foe it burned (one, or
/// every foe standing under the Beacon). Display data only.
class FightWatchfireBurnEvent {
  const FightWatchfireBurnEvent({
    required this.target,
    required this.amount,
    required this.round,
    this.light = false,
  });

  final FightTarget target;

  /// The health it took off [target].
  final int amount;

  /// The burn is Light (the Beacon, the Road Exorcists).
  final bool light;

  /// The round it opens: the fire of round n burns as round n + 1 begins,
  /// after the foes' turn.
  final int round;

  @override
  String toString() =>
      'FightWatchfireBurnEvent($target -$amount${light ? ' light' : ''} '
      'r$round)';
}

/// What a status event says happened ([FightStatusEvent]): a Burn set;
/// a Chill stack (its stacks in power), a freeze or a boss shrugging it off,
/// a shatter (its bonus in power), a melt; a Charge stack, a shock or a
/// boss's discharge (its damage in power), a rain storm's critical; a
/// chain's jump. In the fight's order: hit → status set → trigger.
enum FightStatusKind {
  burned,
  chilled,
  frozen,
  freezeResisted,
  shattered,
  melted,
  charged,
  shocked,
  shockResisted,
  stormCrit,
  chained,
}

/// A status set on [target] by the hit just published, right after it (the
/// fight's order: hit → status set → trigger): "BURNING!". [power] is the
/// damage a turn, [turns] how long it lasts.
class FightStatusEvent {
  const FightStatusEvent({
    required this.target,
    required this.kind,
    required this.power,
    required this.turns,
    required this.round,
  });

  final FightTarget target;
  final FightStatusKind kind;
  final int power;
  final int turns;
  final int round;

  @override
  String toString() =>
      'FightStatusEvent(${kind.name} $target $power×$turns r$round)';
}

/// A foe raised its guard on its turn: [amount] of block until its next
/// turn. View only.
class FightFoeGuardEvent {
  const FightFoeGuardEvent({
    required this.target,
    required this.name,
    required this.amount,
    required this.round,
  });

  final FightTarget target;

  /// The foe's name as the fight shows it.
  final String name;
  final int amount;
  final int round;

  @override
  String toString() => 'FightFoeGuardEvent($target $name +$amount r$round)';
}

/// Why a foe's wind-up ended without its heavy blow.
enum FightWindupEnd {
  /// The party dealt enough to it in a round (chargeBroken): it reels and
  /// loses its next turn too.
  broken,

  /// It was stunned when its turn came: the held blow is lost.
  stunned,
}

/// A foe's wind-up ended without its heavy blow ([why]). View only.
class FightWindupLostEvent {
  const FightWindupLostEvent({
    required this.target,
    required this.name,
    required this.why,
    required this.round,
  });

  final FightTarget target;
  final String name;
  final FightWindupEnd why;
  final int round;

  @override
  String toString() =>
      'FightWindupLostEvent($target $name ${why.name} r$round)';
}

/// A Burn put out on [target] by a hit of [cause] ('Water' or 'Ice'):
/// "Put out".
class FightDouseEvent {
  const FightDouseEvent({
    required this.target,
    required this.cause,
    required this.round,
  });

  final FightTarget target;
  final String cause;
  final int round;

  @override
  String toString() => 'FightDouseEvent($target $cause r$round)';
}

/// The foes as the fight rolled them, once, as it is set up (the Tower's
/// death recap, fight_recap.dart): whether its lone foe is an Elite, and
/// each foe's affixes (EnemyAffix names), in the foes' order.
class FightFoesRolledEvent {
  const FightFoesRolledEvent({required this.elite, required this.affixes});

  final bool elite;
  final List<List<String>> affixes;

  @override
  String toString() => 'FightFoesRolledEvent(elite $elite $affixes)';
}

/// The fight ended (the "so close" line after a fall, v2.10.437): each
/// foe's health left and max health, in the foes' order.
class FightEndedEvent {
  const FightEndedEvent(
      {required this.won, required this.foeHealth, required this.foeMaxHealth});

  final bool won;
  final List<int> foeHealth;
  final List<int> foeMaxHealth;

  @override
  String toString() => 'FightEndedEvent(won $won $foeHealth / $foeMaxHealth)';
}

/// Whether the fight waits for the presentation's queue at all
/// ([FightEvents.idle]). The tests turn it off (test/flutter_test_config.dart:
/// their pumps are timed without the words' queue), and the ones about the
/// wait turn it back on (test/fight_beats_test.dart).
bool fightWaitsForBeats = true;

/// The longest the fight waits on the presentation's queue at one step
/// ([FightEvents.idle]).
const Duration fightBeatsTimeout = Duration(seconds: 4);

/// The fight's events, as streams: subscribe to [hits] and [ticks]. Both
/// are synchronous broadcast streams, so a listener runs at the moment the
/// fight publishes, before the screen rebuilds.
class FightEvents {
  final StreamController<FightHitEvent> _hits =
      StreamController<FightHitEvent>.broadcast(sync: true);
  final StreamController<FightStatusTickEvent> _ticks =
      StreamController<FightStatusTickEvent>.broadcast(sync: true);

  final StreamController<FightFoesRolledEvent> _rolled =
      StreamController<FightFoesRolledEvent>.broadcast(sync: true);
  final StreamController<FightDouseEvent> _douses =
      StreamController<FightDouseEvent>.broadcast(sync: true);
  final StreamController<FightEndedEvent> _ended =
      StreamController<FightEndedEvent>.broadcast(sync: true);

  final StreamController<FightStatusEvent> _statuses =
      StreamController<FightStatusEvent>.broadcast(sync: true);
  final StreamController<FightFoeGuardEvent> _guards =
      StreamController<FightFoeGuardEvent>.broadcast(sync: true);
  final StreamController<FightWindupLostEvent> _windupsLost =
      StreamController<FightWindupLostEvent>.broadcast(sync: true);

  /// Every guard a foe raises ([FightFoeGuardEvent]).
  Stream<FightFoeGuardEvent> get guards => _guards.stream;

  /// Every wind-up broken or lost ([FightWindupLostEvent]).
  Stream<FightWindupLostEvent> get windupsLost => _windupsLost.stream;

  final StreamController<FightWatchfireBurnEvent> _burns =
      StreamController<FightWatchfireBurnEvent>.broadcast(sync: true);

  /// Every Watchfire burn at a round's end ([FightWatchfireBurnEvent]).
  Stream<FightWatchfireBurnEvent> get burns => _burns.stream;

  /// Every status set ([FightStatusEvent]), right after the hit that set it.
  Stream<FightStatusEvent> get statuses => _statuses.stream;

  /// Every Burn put out ([FightDouseEvent]).
  Stream<FightDouseEvent> get douses => _douses.stream;

  /// Set by the presentation (UX-2's FightBeatQueue): completes once every
  /// queued word, number and pop-in has played, at once when none is (and
  /// when the fight is skipped or its effects are off). Null: nothing to
  /// wait for (tests, the simulator). The fight awaits [idle] before its
  /// next actions (the sync hook, next PR).
  Future<void> Function()? beatsIdle;

  /// What the fight will await before its next action (the user's
  /// "everything one after the other"): [beatsIdle], never longer than
  /// [fightBeatsTimeout], so a stuck animation cannot hold a fight.
  Future<void> idle() {
    final wait = beatsIdle;
    if (wait == null || !fightWaitsForBeats) return Future.value();
    return wait().timeout(fightBeatsTimeout, onTimeout: () {});
  }

  Stream<FightHitEvent> get hits => _hits.stream;
  Stream<FightStatusTickEvent> get ticks => _ticks.stream;

  /// The foes as rolled ([FightFoesRolledEvent]), once a fight.
  Stream<FightFoesRolledEvent> get rolled => _rolled.stream;

  /// The fight's end ([FightEndedEvent]), once a fight.
  Stream<FightEndedEvent> get ended => _ended.stream;

  /// Whether anyone listens to [hits] (the fight works a hit's power out
  /// only then).
  bool get hasHitListener => _hits.hasListener;

  /// Publishes [event] (the fight calls it; nothing to do with no listener).
  void hit(FightHitEvent event) {
    if (_hits.hasListener) _hits.add(event);
  }

  /// Publishes [event] (the fight calls it).
  void tick(FightStatusTickEvent event) {
    if (_ticks.hasListener) _ticks.add(event);
  }

  /// Publishes [event] (the fight calls it as it sets its foes up).
  void foesRolled(FightFoesRolledEvent event) {
    if (_rolled.hasListener) _rolled.add(event);
  }

  /// Publishes [event] (the fight calls it as a status is set).
  void status(FightStatusEvent event) {
    if (_statuses.hasListener) _statuses.add(event);
  }

  /// Publishes [event] (the fight calls it as a foe raises its guard).
  void foeGuard(FightFoeGuardEvent event) {
    if (_guards.hasListener) _guards.add(event);
  }

  /// Publishes [event] (the fight calls it as a wind-up ends unspent).
  void windupLost(FightWindupLostEvent event) {
    if (_windupsLost.hasListener) _windupsLost.add(event);
  }

  /// Publishes [event] (the fight calls it as the Watchfire burns).
  void burn(FightWatchfireBurnEvent event) {
    if (_burns.hasListener) _burns.add(event);
  }

  /// Publishes [event] (the fight calls it as a Burn goes out).
  void douse(FightDouseEvent event) {
    if (_douses.hasListener) _douses.add(event);
  }

  /// Publishes [event] (the fight calls it as it ends).
  void fightEnded(FightEndedEvent event) {
    if (_ended.hasListener) _ended.add(event);
  }

  void dispose() {
    _hits.close();
    _ticks.close();
    _rolled.close();
    _douses.close();
    _ended.close();
    _burns.close();
    _guards.close();
    _windupsLost.close();
    _statuses.close();
  }
}

/// The status events of [events] (element_stacks.dart) on [target], in
/// their order: "Chilled 2/3", "Frozen!", "Shatter!", "Shocked!".
List<FightStatusEvent> statusEventsOf(
        FightTarget target, List<StackEvent> events, int round) =>
    [
      for (final e in events)
        FightStatusEvent(
            target: target,
            kind: switch (e.kind) {
              StackEventKind.chilled => FightStatusKind.chilled,
              StackEventKind.frozen => FightStatusKind.frozen,
              StackEventKind.freezeResisted => FightStatusKind.freezeResisted,
              StackEventKind.shattered => FightStatusKind.shattered,
              StackEventKind.melted => FightStatusKind.melted,
              StackEventKind.charged => FightStatusKind.charged,
              StackEventKind.shocked => FightStatusKind.shocked,
              StackEventKind.shockResisted => FightStatusKind.shockResisted,
              StackEventKind.stormCrit => FightStatusKind.stormCrit,
            },
            power: e.stacks > 0 ? e.stacks : e.amount,
            turns: 0,
            round: round),
    ];
