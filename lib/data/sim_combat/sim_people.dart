part of '../sim_combat.dart';

// The peoples' skills in the simulator (people_core.dart), as the app's
// fight plays them: the troll's rolls by day and night, the goblin's
// versions and explosion, the naga's wave as the next turn opens, the
// human's vow and the voidkin's price.

/// Studies: what the peoples' skills did in the fights simulated since the
/// last clear (key: what, value: count or amount).
@visibleForTesting
final Map<String, int> debugPeopleStats = {};

void _peopleStat(String key, [int n = 1]) =>
    debugPeopleStats.update(key, (v) => v + n, ifAbsent: () => n);

extension _SimPeople on _SimFight {
  /// The hero's people skill on the die, its rule's fight state, and its
  /// variants among the skills the fight can cast (setup).
  void _peopleSetup(Map<String, dynamic> skills) {
    void open(String id, PeopleRule rule, {bool covered = false}) {
      people = PeopleFight(rule)
        ..goblinUses = rule == PeopleRule.goblin ? peopleGoblinUses : 0
        ..skyNight = rule == PeopleRule.troll && peopleTrollNight
        ..covered = covered;
      for (final e in skills.entries) {
        if (e.key.startsWith('${id}_')) availableSkills[e.key] = e.value;
      }
    }

    for (final id in c.diceSkillAssignments.values) {
      final rule = peopleRuleOfSkill(skills[id] as Map?);
      if (rule == null) continue;
      open(id, rule);
      return;
    }
    // A card covers the troll's face: its sky still turns, each turn.
    for (final id in c.unlockedSkillIds) {
      if (peopleRuleOfSkill(skills[id] as Map?) != PeopleRule.troll) continue;
      if (peopleBaseSkillId(id) != id) continue;
      open(id, PeopleRule.troll, covered: true);
      return;
    }
  }

  int get _foesStanding => ens.where((e) => e.isAlive).length;

  /// The hero's turn opens ([lost]: stunned): the price comes back if a foe
  /// fell, the wave breaks. True when the wave won the fight.
  bool _peopleOpenTurn(bool lost) {
    final p = people;
    if (p == null) return false;
    final open = p.openTurn(foesStanding: _foesStanding, lost: lost);
    if (open.refund > 0) {
      c.currentHealth = min(c.maxHealth, c.currentHealth + open.refund);
      _peopleStat('refund');
    }
    if (open.wave) {
      _peopleStat('wave');
      final first = firstLiving();
      if (first != null) {
        // The hero's blow as a Water face strikes (gear and stats in).
        final blow = peopleWaveDamage(
            c.casterDamage(items, 'Water', itemSets: itemSets));
        final storm = weather?.storm ?? false;
        final struck = [
          first,
          if (storm)
            ...ens.where((e) => e.isAlive && !identical(e, first)).take(1),
        ];
        final extra = peopleWaveExtraOf(weather?.kind);
        for (final e in struck) {
          final landed = e.takeHit(blow, 'Water');
          e.health = max(0, e.health - landed);
          _peopleStat('waveDealt', landed);
          if (!e.isAlive) continue;
          switch (extra) {
            case PeopleWaveExtra.fogWeaken:
              e.statusEffects = applyStatusEffect(
                  e.statusEffects,
                  const StatusEffect(
                      type: StatusEffectType.weaken,
                      remainingTurns: 1,
                      magnitude: peopleWaveFogWeaken));
            case PeopleWaveExtra.dustStrip:
              e.guard = 0;
            case PeopleWaveExtra.ashBurn:
              e.statusEffects = applyStatusEffect(
                  e.statusEffects,
                  const StatusEffect(
                      type: StatusEffectType.burn,
                      remainingTurns: 2,
                      magnitude: peopleWaveAshBurn));
            case PeopleWaveExtra.snowChill:
              e.statusEffects = applyStatusEffect(
                  e.statusEffects,
                  const StatusEffect(
                      type: StatusEffectType.chill,
                      remainingTurns: 2,
                      magnitude: peopleWaveSnowChill));
            case PeopleWaveExtra.rainHeal || PeopleWaveExtra.none:
              break;
          }
        }
        if (extra == PeopleWaveExtra.rainHeal) {
          c.currentHealth =
              min(c.maxHealth, c.currentHealth + peopleWaveRainHeal);
        }
      }
    }
    return ens.every((e) => !e.isAlive);
  }

  /// A face lands (kept or rolled away): the troll's turns the sky.
  void _peopleLanded(DiceFaceResult face) {
    final p = people;
    if (p == null || p.rule != PeopleRule.troll) return;
    final id = c.diceSkillAssignments[face.faceIndex.toString()];
    if (id != null && peopleBaseSkillId(id) != null && p.turnSky()) {
      _peopleStat('skyTurned');
    }
  }

  /// This turn's rolls: the troll's day and night.
  int _peopleRolls(int rolls) => people?.rollsFor(rolls) ?? rolls;

  /// Whether [face] (assigned) is the people skill's.
  bool _peopleFace(DiceFaceResult face) =>
      people != null &&
      face.type == 'Skill' &&
      peopleBaseSkillId(face.linkedSkillID) != null;

  /// The people face as it casts this turn (the troll's side, the goblin's
  /// version), its rule played: the voidkin's price, the vow and the wave
  /// set, the goblin's next version. Returns the face and what it does
  /// besides its record.
  (DiceFaceResult, PeopleCast?) _peopleCast(DiceFaceResult face) {
    final p = people;
    if (p == null || !_peopleFace(face)) return (face, null);
    final played = face.withLinkedSkillID(
        p.faceSkillId(peopleBaseSkillId(face.linkedSkillID)!));
    final cast = p.cast(foesStanding: _foesStanding, roll: random.nextDouble);
    _peopleStat('cast');
    if (cast.night) _peopleStat('night');
    if (cast.version > 0) _peopleStat('goblin${cast.version}');
    if (cast.cost > 0) {
      c.currentHealth = max(1, c.currentHealth - cast.cost);
      _peopleStat('paid');
    }
    if (cast.vow) _peopleStat('vow');
    return (played, cast);
  }

  /// The armed vow meets this turn's blow [dealt]: the blow it adds (kept),
  /// or the health it costs (broken, never the last point).
  int _peopleVow(int dealt) {
    final vow = people?.judgeVow(strikes: dealt > 0);
    if (vow == null) return 0;
    if (vow.kept) {
      _peopleStat('vowKept');
      return vow.bonus;
    }
    _peopleStat('vowBroken');
    c.currentHealth = max(1, c.currentHealth - vow.cost);
    return 0;
  }

  /// After the blow: the goblin's explosion on everyone (the hero never
  /// below 1), the voidkin's price back if a foe fell.
  void _peopleAfter(PeopleCast? cast) {
    final p = people;
    if (p == null) return;
    if (cast != null && cast.explosion > 0) {
      _peopleStat('explode');
      for (final e in ens.where((e) => e.isAlive)) {
        e.health = max(0, e.health - cast.explosion);
      }
      c.currentHealth = max(1, c.currentHealth - cast.explosion);
    }
    final back = p.refundNow(_foesStanding);
    if (back > 0) {
      c.currentHealth = min(c.maxHealth, c.currentHealth + back);
      _peopleStat('refund');
    }
  }
}
