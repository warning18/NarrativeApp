part of '../sim_combat.dart';

// The peoples' skills in the simulator (people_core.dart), as the app's
// fight plays them: the troll's rolls by day and night, the goblin's
// versions and explosion, the naga's swell, the human's word and the
// voidkin's debt.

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
        ..debt = rule == PeopleRule.voidkin ? peopleVoidkinDebt : 0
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

  /// The hero's turn opens ([lost]: stunned): the troll's sky, the
  /// swell rising, a promise armed.
  void _peopleOpenTurn(bool lost) {
    final p = people;
    if (p == null) return;
    p.openTurn(lost: lost);
  }

  /// A face lands (kept or rolled away): the troll's turns the sky, the
  /// human's makes a promise.
  void _peopleLanded(DiceFaceResult face) {
    final p = people;
    if (p == null) return;
    final id = c.diceSkillAssignments[face.faceIndex.toString()];
    if (id == null || peopleBaseSkillId(id) == null) return;
    if (p.turnSky()) _peopleStat('skyTurned');
    if (p.makePromise()) _peopleStat('promise');
  }

  /// The bot holds the naga's face back while the swell is at its first
  /// level (a roll left).
  bool _peopleHoldSwell(DiceFaceResult face) =>
      people?.rule == PeopleRule.naga &&
      people!.swell <= 1 &&
      face.faceIndex < c.diceFaces.length &&
      _peopleFace(applyFaceAssignment(face, c.diceFaces[face.faceIndex],
          c.diceSkillAssignments[face.faceIndex.toString()]));

  /// This turn's rolls: the troll's day and night.
  int _peopleRolls(int rolls) => people?.rollsFor(rolls) ?? rolls;

  /// Whether [face] (assigned) is the people skill's.
  bool _peopleFace(DiceFaceResult face) =>
      people != null &&
      face.type == 'Skill' &&
      peopleBaseSkillId(face.linkedSkillID) != null;

  /// The people face as it casts this turn (the troll's side, the goblin's
  /// version), its rule played: the goblin's next version, the swell's or
  /// the debt's blow. Returns the face and what it does besides its
  /// record.
  (DiceFaceResult, PeopleCast?) _peopleCast(DiceFaceResult face) {
    final p = people;
    if (p == null || !_peopleFace(face)) return (face, null);
    final played = face.withLinkedSkillID(
        p.faceSkillId(peopleBaseSkillId(face.linkedSkillID)!));
    final cast = p.cast(roll: random.nextDouble);
    _peopleStat('cast');
    if (cast.night) _peopleStat('night');
    if (cast.version > 0) _peopleStat('goblin${cast.version}');
    if (cast.swellLevel > 0) _peopleStat('swell${cast.swellLevel}');
    if (cast.debtBlow > 0) _peopleStat('debt${p.debt}');
    return (played, cast);
  }

  /// The armed promise meets this turn's blow [dealt]: the blow it adds (kept),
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

  /// After the blow: the swell's and the debt's blows on the face's foe
  /// (the debt's through guard, then its borrowing), the goblin's
  /// explosion on everyone (the hero never below 1).
  void _peopleAfter(PeopleCast? cast) {
    final p = people;
    if (p == null || cast == null) return;
    if (cast.swellHit > 0) {
      final target = dieTarget();
      if (target != null && target.isAlive) {
        final landed = target.takeHit(cast.swellHit, 'Water');
        target.health = max(0, target.health - landed);
        _peopleStat('swellDealt', landed);
        if (target.isAlive) {
          switch (peopleSwellExtraOf(weather?.kind)) {
            case PeopleSwellExtra.fogWeaken:
              target.statusEffects = applyStatusEffect(
                  target.statusEffects,
                  const StatusEffect(
                      type: StatusEffectType.weaken,
                      remainingTurns: 1,
                      magnitude: peopleSwellFogWeaken));
            case PeopleSwellExtra.dustStrip:
              target.guard = 0;
            case PeopleSwellExtra.ashBurn:
              target.statusEffects = applyStatusEffect(
                  target.statusEffects,
                  const StatusEffect(
                      type: StatusEffectType.burn,
                      remainingTurns: 2,
                      magnitude: peopleSwellAshBurn));
            case PeopleSwellExtra.snowChill:
              target.statusEffects = applyStatusEffect(
                  target.statusEffects,
                  const StatusEffect(
                      type: StatusEffectType.chill,
                      remainingTurns: 2,
                      magnitude: peopleSwellSnowChill));
            case PeopleSwellExtra.none:
              break;
          }
        }
      }
    }
    if (cast.debtBlow > 0) {
      final target = dieTarget();
      if (target != null && target.isAlive) {
        final blow = cast.debtBlow + p.strikeBonus(cast.debtBlow);
        final landed = target.takeHit(blow, 'Void', pierce: true);
        target.health = max(0, target.health - landed);
        _peopleStat('debtDealt', landed);
      }
      c.currentHealth -= p.borrow(c.currentHealth);
    }
    if (cast.explosion > 0) {
      _peopleStat('explode');
      for (final e in ens.where((e) => e.isAlive)) {
        e.health = max(0, e.health - cast.explosion);
      }
      c.currentHealth = max(1, c.currentHealth - cast.explosion);
    }
  }

  /// A fight won: the voidkin's debt pays 3 back (up to the maximum).
  void _peopleWon() {
    final back = people?.repayWon() ?? 0;
    if (back <= 0) return;
    c.currentHealth = min(c.maxHealth, c.currentHealth + back);
    _peopleStat('debtRepaid', back);
  }
}
