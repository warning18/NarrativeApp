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
      people =
          PeopleFight(rule, calling: peopleCallingOfSkillId(id) ?? 'warrior')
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
    // The ranger voidkin's shot strikes again first: a foe it fells counts
    // for the price.
    final again = p.takeStrikeAgain();
    if (again > 0) {
      final first = firstLiving();
      if (first != null) {
        final landed = first.takeHit(again, 'Void');
        first.health = max(0, first.health - landed);
        _peopleStat('again', landed);
      }
    }
    final open = p.openTurn(foesStanding: _foesStanding, lost: lost);
    // The rogue human's vow broken: its price, never the last point.
    if (open.vowCost > 0) {
      c.currentHealth = max(1, c.currentHealth - open.vowCost);
      _peopleStat('vowBroken');
    } else if (p.rogue && (p.lastVow?.kept ?? false)) {
      _peopleStat('vowKept');
    }
    if (open.refund > 0) {
      c.currentHealth = min(c.maxHealth, c.currentHealth + open.refund);
      _peopleStat('refund');
    }
    if (open.wave && p.ranger) {
      _rangerRoots();
    } else if (open.wave && p.rogue) {
      _rogueQuicksand();
    } else if (open.wave) {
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

  /// The ranger naga's roots as the turn opens: every foe, alone harder,
  /// the sky's extra on each.
  void _rangerRoots() {
    _peopleStat('roots');
    final living = ens.where((e) => e.isAlive).toList();
    if (living.isEmpty) return;
    final hit = peopleRootsOn(living.length);
    final extra = peopleWaveExtraOf(weather?.kind);
    for (final e in living) {
      final landed = e.takeHit(hit, 'Earth');
      e.health = max(0, e.health - landed);
      _peopleStat('rootsDealt', landed);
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
      c.currentHealth = min(c.maxHealth, c.currentHealth + peopleWaveRainHeal);
    }
  }

  /// The rogue naga's quicksand as the turn opens: the marked foe's attack
  /// halved for a turn, the sky's extra on it.
  void _rogueQuicksand() {
    final p = people!;
    final i = p.markTarget == null ? null : int.tryParse(p.markTarget!);
    p.markTarget = null;
    if (i == null || i >= ens.length || !ens[i].isAlive) return;
    final e = ens[i];
    _peopleStat('quicksand');
    e.statusEffects = applyStatusEffect(
        e.statusEffects,
        const StatusEffect(
            type: StatusEffectType.weaken,
            remainingTurns: 1,
            magnitude: peopleQuicksandWeaken));
    switch (peopleWaveExtraOf(weather?.kind)) {
      case PeopleWaveExtra.fogWeaken:
        break; // the quicksand's own halving is the stronger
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
      case PeopleWaveExtra.rainHeal:
        c.currentHealth =
            min(c.maxHealth, c.currentHealth + peopleWaveRainHeal);
      case PeopleWaveExtra.none:
        break;
    }
  }

  /// Whether face [index] of the hero's die is the troll's.
  bool _trollFaceAt(int index) {
    final id = c.diceSkillAssignments['$index'];
    return id != null &&
        peopleBaseSkillId(id) != null &&
        people?.rule == PeopleRule.troll;
  }

  /// The Tracker troll's sky (the bot): it wants the night while it stands
  /// well (the volley, strikes harder), the day when it is hurt (guards
  /// harder, more rolls). Null with no say: not a ranger troll.
  bool? get _rangerWantsNight {
    final p = people;
    if (p == null || p.rule != PeopleRule.troll || !p.ranger) return null;
    return c.currentHealth * 5 > c.maxHealth * 2;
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
    final played0 = played.linkedSkillID;
    final record = availableSkills[played0] as Map<String, dynamic>?;
    // The ranger voidkin's shot: its blow, to strike again next turn.
    final blow = record == null
        ? 0
        : ((c.baseDamage + ((record['damageMod'] as num?)?.toInt() ?? 0)) *
                ((record['damageMultiplier'] as num?)?.toDouble() ?? 0))
            .round();
    final cast = p.cast(
        foesStanding: _foesStanding, roll: random.nextDouble, blow: blow);
    // The rogue's: the naga marks the foe the die strikes now, the human's
    // vow face may guard (a study).
    if (p.rogue && p.rule == PeopleRule.naga) {
      final target = dieTarget();
      p.markTarget = target == null ? null : '${ens.indexOf(target)}';
    }
    if (cast.guard > 0) block += cast.guard;
    // The ranger human's vow: on the foe the die strikes now.
    if (cast.vow && p.ranger) {
      final target = dieTarget();
      p.vowTarget = target == null ? null : '${ens.indexOf(target)}';
    }
    if (cast.volley > 0) _peopleStat('volley');
    if (p.readied) _peopleStat('readied');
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
  ///
  /// The ranger's vow is on one foe, and its bonus the blow again, [plain]
  /// (the Called Shot's ×1.5 left out).
  int _peopleVow(int dealt, {int? plain}) {
    final p = people;
    final vowed = p?.vowTarget == null ? null : int.tryParse(p!.vowTarget!);
    final target = dieTarget();
    final vow = p?.judgeVow(
        strikes: dealt > 0,
        targetGone: vowed != null && !ens[vowed].isAlive,
        onTarget:
            vowed == null || (target != null && ens.indexOf(target) == vowed),
        blow: plain ?? dealt);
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
    // The ranger troll's volley on every foe; the night's strike bonus on
    // the first.
    if (cast != null && cast.volley > 0) {
      var first = true;
      for (final e in ens.where((e) => e.isAlive).toList()) {
        final hit = cast.volley + (first ? p.strikeBonus(cast.volley) : 0);
        first = false;
        final landed = e.takeHit(hit, 'None');
        e.health = max(0, e.health - landed);
        _peopleStat('volleyDealt', landed);
      }
    }
    // The rogue troll's hits on foes at random (the night's +3 once in all);
    // the rogue goblin's poison on every foe; the rogue voidkin's blow.
    if (cast != null && cast.hits > 0) {
      var first = true;
      for (var h = 0; h < cast.hits; h++) {
        final living = ens.where((e) => e.isAlive).toList();
        if (living.isEmpty) break;
        final e = living[random.nextInt(living.length)];
        final hit =
            peopleTwoFacesHit + (first ? p.strikeBonus(peopleTwoFacesHit) : 0);
        first = false;
        final landed = e.takeHit(hit, 'None');
        e.health = max(0, e.health - landed);
        _peopleStat('hitsDealt', landed);
      }
    }
    if (cast != null && cast.poison > 0) {
      for (final e in ens.where((e) => e.isAlive)) {
        final had = e.statusEffects
            .where((s) => s.type == StatusEffectType.poison)
            .fold<int>(0, (m, s) => max(m, s.magnitude));
        if (had >= cast.poison) continue;
        e.statusEffects = applyStatusEffect(
            e.statusEffects,
            StatusEffect(
                type: StatusEffectType.poison,
                remainingTurns: peopleStinkPoisonTurns,
                magnitude: cast.poison));
        _peopleStat('poisoned');
      }
    }
    if (cast != null && p.rogue && p.rule == PeopleRule.voidkin) {
      final target = dieTarget();
      final planned = target?.charged ?? target?.planned;
      if (target != null && target.isAlive) {
        var blow = peopleMemoryBlow(
            attacks: planned != null &&
                (planned.intent == EnemyIntent.attack ||
                    planned.intent == EnemyIntent.charge),
            damage: planned?.damage ?? 0);
        // A study: the Edge strike on the flat blow.
        final edgeTop = inkerOn ? inkerEdgeTop : simInkerEdgeTop;
        if (debugRogueVoidEdge && edgeTop > 0 && fury >= edgeTop) {
          blow = (blow * 1.5).round();
          fury = 0;
          _peopleStat('memoryEdge');
        }
        blow += p.strikeBonus(blow);
        final landed = target.takeHit(blow, 'Void');
        target.health = max(0, target.health - landed);
        _peopleStat('memoryDealt', landed);
      }
    }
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
