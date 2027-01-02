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
      people = PeopleFight(rule,
          calling: peopleCallingOfSkillId(id) ?? 'warrior')
        ..goblinUses = rule == PeopleRule.goblin ? peopleGoblinUses : 0
        ..skyNight = rule == PeopleRule.troll && peopleTrollNight
        ..debt = rule == PeopleRule.voidkin ? peopleVoidkinDebt : 0
        ..covered = covered
        ..machine = rule == PeopleRule.goblin && goblinMachineOn
            ? GoblinMachine(
                calling: peopleCallingOfSkillId(id) ?? 'warrior',
                parts: min(goblinParts, (simGoblinKit ?? goblinKit).maxParts),
                kit: simGoblinKit ?? goblinKit,
                coins: goblinCoins)
            : null;
      for (final e in skills.entries) {
        if (e.key.startsWith('${id}_')) availableSkills[e.key] = e.value;
      }
    }

    for (final id in c.diceSkillAssignments.values) {
      final rule = peopleRuleOfSkill(skills[id] as Map?);
      if (rule == null) continue;
      open(peopleHeldSkillId(id), rule);
      return;
    }
    // A card covers the goblin's face: each face kept still adds a part.
    if (goblinMachineOn) {
      for (final id in c.unlockedSkillIds) {
        if (peopleRuleOfSkill(skills[id] as Map?) != PeopleRule.goblin) {
          continue;
        }
        if (peopleBaseSkillId(id) != peopleHeldSkillId(id)) continue;
        open(peopleHeldSkillId(id), PeopleRule.goblin, covered: true);
        return;
      }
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

  /// The hero's turn opens ([lost]: stunned): the ranger's arrow again,
  /// the troll's sky, the swell rising, a promise armed or judged. True when
  /// the arrow won the fight.
  bool _peopleOpenTurn(bool lost) {
    final p = people;
    if (p == null) return false;
    // The ranger voidkin's arrow strikes again first.
    final again = p.takeStrikeAgain();
    if (again > 0) {
      final first = firstLiving();
      if (first != null) {
        final landed = first.takeHit(again, 'Void');
        first.health = max(0, first.health - landed);
        _peopleStat('again', landed);
      }
    }
    final open = p.openTurn(lost: lost);
    // The rogue's promise broken: its price, never the last point.
    if (open.vowCost > 0) {
      c.currentHealth = max(1, c.currentHealth - open.vowCost);
      _peopleStat('vowBroken');
    } else if (p.rogue && (p.lastVow?.kept ?? false)) {
      _peopleStat('vowKept');
    }
    return ens.every((e) => !e.isAlive);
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

  /// A face lands (kept or rolled away): the troll's turns the sky, the
  /// human's makes a promise.
  void _peopleLanded(DiceFaceResult face) {
    final p = people;
    if (p == null) return;
    final id = c.diceSkillAssignments[face.faceIndex.toString()];
    if (id == null || peopleBaseSkillId(id) == null) return;
    if (p.turnSky()) _peopleStat('skyTurned');
    if (p.makePromise()) {
      _peopleStat('promise');
      // The ranger's names the foe the die strikes now.
      if (p.ranger) {
        final target = dieTarget();
        p.vowTarget = target == null ? null : '${ens.indexOf(target)}';
      }
    }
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
    final cast = p.cast(foesStanding: _foesStanding, roll: random.nextDouble);
    if (cast.volley > 0) _peopleStat('volley');
    if (p.readied) _peopleStat('readied');
    _peopleStat('cast');
    if (cast.night) _peopleStat('night');
    if (cast.version > 0) _peopleStat('goblin${cast.version}');
    if (cast.swellLevel > 0) _peopleStat('swell${cast.swellLevel}');
    if (cast.debtBlow > 0) _peopleStat('debt${p.debt}');
    return (played, cast);
  }

  /// The armed promise meets this turn's blow [dealt]: the blow it adds (kept),
  /// or the health it costs (broken, never the last point).
  ///
  /// The ranger's vow is on one foe, and its bonus the blow again, [plain]
  /// (the Called Shot's ×1.5 left out).
  int _peopleVow(int dealt, {bool guards = false, bool heals = false}) {
    final p = people;
    final vowed = p?.vowTarget == null ? null : int.tryParse(p!.vowTarget!);
    final target = dieTarget();
    final vow = p?.judgeVow(
        strikes: dealt > 0,
        targetGone: vowed != null && !ens[vowed].isAlive,
        onTarget:
            vowed == null || (target != null && ens.indexOf(target) == vowed),
        guards: guards,
        heals: heals);
    if (vow == null) return 0;
    if (vow.kept) {
      _peopleStat('vowKept');
      // The cleric's bonus grows the guard, else the heal.
      if (p!.cleric) {
        if (guards) {
          block += vow.bonus;
        } else {
          c.currentHealth = min(c.maxHealth, c.currentHealth + vow.bonus);
        }
        return 0;
      }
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
    // The ranger troll's volley on every foe; the night's strike bonus on
    // the first.
    if (cast.volley > 0) {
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
    if (cast.hits > 0) {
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
    if (cast.poison > 0) {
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
    if (p.rogue && p.rule == PeopleRule.voidkin) {
      final target = dieTarget();
      final planned = target?.charged ?? target?.planned;
      if (target != null && target.isAlive) {
        var blow = peopleMemoryBlow(
            attacks: planned != null &&
                (planned.intent == EnemyIntent.attack ||
                    planned.intent == EnemyIntent.charge),
            damage: planned?.damage ?? 0,
            debt: p.debt);
        blow += p.strikeBonus(blow);
        final landed = target.takeHit(blow, 'Void');
        target.health = max(0, target.health - landed);
        _peopleStat('memoryDealt', landed);
      }
    }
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
    // The ranger's roots on every foe, holding each at the top level (a
    // boss never).
    if (p.ranger && cast.swellLevel > 0) {
      final hit = peopleRangerSwellHits[cast.swellLevel - 1];
      final holds = cast.swellLevel >= peopleRangerSwellHold;
      for (final e in ens.where((e) => e.isAlive).toList()) {
        final landed = e.takeHit(hit, 'Earth');
        e.health = max(0, e.health - landed);
        _peopleStat('swellDealt', landed);
        if (holds &&
            e.isAlive &&
            e.phases.isEmpty &&
            !isBossEnemy(e.id, e.data)) {
          e.statusEffects = applyStatusEffect(
              e.statusEffects,
              const StatusEffect(
                  type: StatusEffectType.stun, remainingTurns: 1));
          _peopleStat('swellHeld');
        }
      }
    }
    // The cleric's swell heals, the mage's fills ink.
    if (p.cleric && cast.swellLevel > 0) {
      final heal = peopleClericSwellHeals[cast.swellLevel - 1];
      c.currentHealth = min(c.maxHealth, c.currentHealth + heal);
      _peopleStat('swellHealed', heal);
    }
    if (p.mage && cast.swellLevel > 0) {
      c.mana = min(c.maxMana, c.mana + peopleMageSwellInk[cast.swellLevel - 1]);
    }
    // The cleric goblin's burst heals everyone, the foes too; the mage
    // goblin's loses ink.
    if (cast.healBurst > 0) {
      _peopleStat('burst');
      c.currentHealth = min(c.maxHealth, c.currentHealth + cast.healBurst);
      for (final e in ens.where((e) => e.isAlive)) {
        e.health = min(e.maxHealth, e.health + cast.healBurst);
      }
    }
    if (cast.inkLoss > 0) c.mana = max(0, c.mana - cast.inkLoss);
    // The cleric voidkin marks the face's foe for the shared wound.
    if (cast.woundCap > 0) {
      final t = dieTarget();
      p.woundTarget = t == null ? -1 : ens.indexOf(t);
      p.woundLeft = cast.woundCap;
    }
    // The rogue's: every foe's next attack lowered.
    if (p.rogue && cast.swellLevel > 0) {
      final weak = peopleRogueSwellWeak[cast.swellLevel - 1];
      for (final e in ens.where((e) => e.isAlive)) {
        e.statusEffects = applyStatusEffect(
            e.statusEffects,
            StatusEffect(
                type: StatusEffectType.weaken,
                remainingTurns: 1,
                magnitude: weak));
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
    }
    // The debt borrows after its blow (the rogue's blow above read the debt
    // before it).
    if (cast.debtBlow > 0 || cast.debtBorrow) {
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

  /// A spell cast (rules 39): the mage's bonus and discount spent, its
  /// promise kept, the cleric's noted (PeopleFight.spellCast).
  void _peopleSpellCast() {
    _deviceSpell();
    final p = people;
    if (p == null) return;
    _peopleStat('tank', p.machine?.spellCast() ?? 0);
    if (p.mage && p.spellBonusPending > 0) {
      _peopleStat('spellBonus', p.spellBonusPending);
    }
    if (p.spellCast() != null) _peopleStat('vowKept');
  }

  /// The hero loses [taken]: the cleric voidkin's marked foe loses as much,
  /// up to what is left of the cap.
  void _peopleWound(int taken) {
    final p = people;
    if (p == null || p.woundLeft <= 0 || taken <= 0) return;
    final i = p.woundTarget;
    if (i < 0 || i >= ens.length || !ens[i].isAlive) return;
    final share = min(taken, p.woundLeft);
    p.woundLeft -= share;
    ens[i].health = max(0, ens[i].health - share);
    _peopleStat('woundDealt', share);
  }
}
