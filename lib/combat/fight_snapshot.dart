// A fight's state as labelled lines (the in-app feedback note the user pastes
// to the sessions, UX's): the round, each foe's id and health, the hero's
// health and mana, the dice in play (the faces showing, the ones held), the
// active anomaly and weather, the ground (doctrine, stage, context rule) and
// the fight's modifiers (a Tower floor's included). Read-only and pure: the
// fight screen hands its numbers in ([FightSnapshotHub], fight_queries.dart's
// _snapshotNow), and nothing here changes the fight.

import 'encounter.dart' show EncounterModifiers;

/// One foe as the snapshot lists it.
class FightSnapshotFoe {
  const FightSnapshotFoe(this.id, this.health, this.maxHealth);

  /// The enemy's id (enemies.json).
  final String id;
  final int health;
  final int maxHealth;
}

/// One die in play: its member, the face it shows (null before a roll) and
/// whether it is held (locked through the next reroll).
class FightSnapshotDie {
  const FightSnapshotDie(this.memberId, this.face, {this.held = false});

  final String memberId;
  final String? face;
  final bool held;
}

/// The fight as labelled lines, in a fixed order: `round`, `foes`, `hero`,
/// `mana`, `dice`, `anomaly`, `weather`, `ground`, `modifiers`, then `odds`
/// (the hero's, hero_combat_odds.dart) and `strike` (what the hero's number
/// is made of, strike_parts.dart, while a throw waits) when given. A value is 'none' when
/// the fight has none of it.
Map<String, String> fightSnapshotOf({
  required int round,
  required List<FightSnapshotFoe> foes,
  required int heroHealth,
  required int heroMaxHealth,
  required int mana,
  required int maxMana,
  required List<FightSnapshotDie> dice,
  required EncounterModifiers modifiers,
  String? anomaly,
  String? weather,
  String? doctrine,
  String? stage,
  String? contextRule,
  String? odds,
  String? strike,
}) {
  String orNone(Iterable<String> parts) =>
      parts.isEmpty ? 'none' : parts.join(', ');
  return {
    'round': '$round',
    'foes': orNone([
      for (final f in foes) '${f.id} ${f.health}/${f.maxHealth}',
    ]),
    'hero': '$heroHealth/$heroMaxHealth',
    'mana': '$mana/$maxMana',
    'dice': orNone([
      for (final d in dice)
        '${d.memberId} ${d.face ?? '-'}${d.held ? ' (held)' : ''}',
    ]),
    'anomaly': anomaly ?? 'none',
    'weather': weather ?? 'none',
    'ground': orNone([
      if (doctrine != null) 'doctrine $doctrine',
      if (stage != null) 'stage $stage',
      if (contextRule != null) 'rule $contextRule',
    ]),
    'modifiers': fightModifiersSnapshotOf(modifiers),
    if (odds != null) 'odds': odds,
    if (strike != null) 'strike': strike,
  };
}

/// [m]'s parts that differ from a plain fight, as one line ('none' for a
/// plain fight).
String fightModifiersSnapshotOf(EncounterModifiers m) {
  String x(double v) => '×${v.toStringAsFixed(3)}';
  final parts = [
    if (m.tower) 'tower',
    if (m.chapter != null) 'chapter ${m.chapter}',
    if (m.difficultyMultiplier != 1) 'foes ${x(m.difficultyMultiplier)}',
    if (m.healthMultiplier != 1) 'foe health ${x(m.healthMultiplier)}',
    if (m.foeHealthTimes != 1) 'all foes health ${x(m.foeHealthTimes)}',
    if (m.damageMultiplier != 1) 'foe damage ${x(m.damageMultiplier)}',
    if (m.rewardMultiplier != 1) 'rewards ${x(m.rewardMultiplier)}',
    if (m.forcedAffixes.isNotEmpty)
      'affixes ${m.forcedAffixes.map((a) => a.name).join('+')}',
    if (m.forceElite) 'elite',
    if (m.isZoneBoss) 'zone boss',
    if (m.isHunt) 'hunt',
    if (m.isHunterAmbush) 'hunter ambush',
    if (m.forcedCondition != null) 'condition ${m.forcedCondition!.name}',
    if (m.forcedStage != null) 'stage ${m.forcedStage!.name}',
    if (m.forcedGoal != null) 'goal ${m.forcedGoal!.kind.name}',
    if (m.lossContinues) 'loss continues',
    if (m.isTest) 'test',
  ];
  return parts.isEmpty ? 'none' : parts.join(', ');
}

/// Where the fight on screen lends its snapshot (fightSnapshotProvider): the
/// fight attaches its reader as it opens and detaches it as it closes; UX's
/// feedback note calls [read]. Null when no fight is open.
class FightSnapshotHub {
  Object? _owner;
  Map<String, String> Function()? _reader;

  /// [owner]'s fight lends [reader] (the last fight opened wins).
  void attach(Object owner, Map<String, String> Function() reader) {
    _owner = owner;
    _reader = reader;
  }

  /// [owner]'s fight closes: its reader goes (another fight's stays).
  void detach(Object owner) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    _reader = null;
  }

  /// The open fight's snapshot; null when no fight is open.
  Map<String, String>? read() => _reader?.call();
}
