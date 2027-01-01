part of '../fight_screen.dart';

// The peoples' skills in the app's fight (rules 39, people_core.dart), as
// the simulator plays them (sim_people.dart): the troll's rolls by day and
// night, the goblin's versions and explosion, the naga's swell, the
// human's word and the voidkin's debt.

/// The hero's people face as the preview counts it (rules 39): a kept
/// promise's bonus on the strike, the blows that land after it (the swell's,
/// the debt's: hit, element, through guard, on whom), what the hero pays
/// himself, and what it adds to the hero's heal, guard and ink (the
/// cleric's and the mage's).
typedef _PeoplePreview = ({
  int bonus,
  List<(int, String, bool, _PeopleReach)> blows,
  int selfCost,
  int heal,
  int guard,
  int ink,
  bool pierce,
});

/// Whom a people blow lands on: the strike's foe, every foe, the first foe
/// standing (the ranger's arrow as the next turn opens, the volley's first),
/// or every foe but the first (the volley's others).
enum _PeopleReach { target, all, first, rest }

/// The face the swell's and the debt's blows land as (no keyword, no
/// splash).
const _peopleBlowFace = DiceFaceResult(
    faceIndex: 0,
    faceName: 'People',
    type: 'Attack',
    value: 0,
    linkedSkillID: '',
    element: 'None');

extension _FightPeople on _FightScreenState {
  /// The hero's people skill among [assignments] (every die's), its rule's
  /// state, and the screens' read-only handle (a Tower fight only).
  void _peopleSetup(
      Map<String, Map<String, String>> assignments, Iterable<String> unlocked) {
    if (!widget.modifiers.tower) return;
    for (final faces in assignments.values) {
      for (final id in faces.values.map(peopleHeldSkillId)) {
        final rule = peopleRuleOfSkillId(id);
        if (rule == null) continue;
        _peopleOpen(rule, id);
        _peopleApiOpen(id);
        return;
      }
    }
    // A card covers the goblin's face: each face kept still adds a part
    // (rules 40).
    if (widget.modifiers.goblinMachine) {
      for (final id in unlocked.map(peopleHeldSkillId)) {
        if (peopleRuleOfSkillId(id) != PeopleRule.goblin) continue;
        _peopleOpen(PeopleRule.goblin, id).covered = true;
        _peopleApiOpen(id);
        return;
      }
    }
    // A card covers the troll's face: its sky still turns, each turn (the
    // session's skills: the party is not set up yet).
    for (final id in unlocked) {
      if (peopleRuleOfSkillId(id) != PeopleRule.troll) continue;
      _peopleOpen(PeopleRule.troll, id).covered = true;
      _peopleApiOpen(id);
      return;
    }
  }

  /// The rule's fight state, with what the climb carried in.
  PeopleFight _peopleOpen(PeopleRule rule, String id) {
    final p = _people =
        PeopleFight(rule, calling: peopleCallingOfSkillId(id) ?? 'warrior');
    // The goblin's hammer, carried from the climb's last fight.
    if (rule == PeopleRule.goblin) {
      p.goblinUses = widget.modifiers.peopleGoblinUses;
      peopleGoblinUsesLeft = p.goblinUses;
      if (widget.modifiers.goblinMachine) _goblinOpen(p);
    }
    // The troll's sky, carried too.
    if (rule == PeopleRule.troll) {
      p.skyNight = widget.modifiers.peopleTrollNight;
      peopleTrollNightLeft = p.skyNight;
    }
    // The voidkin's debt, carried too.
    if (rule == PeopleRule.voidkin) {
      p.debt = widget.modifiers.peopleVoidkinDebt;
      peopleVoidkinDebtLeft = p.debt;
    }
    return p;
  }

  /// The screens' read-only handle on the people skill [id].
  void _peopleApiOpen(String id) {
    peopleFightApi = _peopleApi = PeopleFightApi(
      state: _people!,
      changes: _peopleTick,
      rollsNow: () => _rollCap,
      rollsNext: () {
        final p = _people!;
        final base = _maxRollsThisFight + _bonusRollsNext;
        if (p.rule != PeopleRule.troll) return base;
        return max(1,
            base + (p.nightNext ? peopleTrollNightRolls : peopleTrollDayRolls));
      },
      goblinNextFigure: () => _peopleFigure(
          _people!.rule == PeopleRule.goblin ? _people!.faceSkillId(id) : null),
      targetKey: () {
        final hero = _peopleHero;
        return hero == null ? null : _strikeTargetFor(hero)?.key;
      },
      canFire: () => _goblinCanFire,
      fire: _goblinFire,
      canBuyPart: () => _goblinCanBuy,
      buyPart: _goblinBuy,
      swellExtra: () => peopleSwellExtraOf(widget.modifiers.sky),
      heroPreview: () {
        final hero = _peopleHero;
        if (hero == null || _rolling || !_awaitingDecision) return null;
        final shown = _previewShown(
          ref.read(localizedDbProvider(skillsSchema)).value ?? const {},
          ref.read(localizedDbProvider(itemsSchema)).value ?? const {},
          ref.read(appLanguageProvider),
        )[hero.id];
        if (shown == null) return null;
        return (
          heal: shown.healing,
          guard: shown.block,
          ink: shown.result.manaGained + shown.ink,
          selfCost: shown.selfCost,
        );
      },
    );
  }

  /// [face] just landed on [actor]'s die (kept or rolled away later): the
  /// human's face makes a promise; the troll's face turns the sky, the
  /// face shown takes the side it now casts; the screens redraw.
  void _peopleLanded(_PartyMember actor, DiceFaceResult face) {
    final p = _people;
    if (p == null || !actor.isPlayer) return;
    final base =
        face.type == 'Skill' ? peopleBaseSkillId(face.linkedSkillID) : null;
    if (base == null) return;
    if (p.makePromise()) {
      // The ranger's names the foe the hero aims at now.
      if (p.ranger) p.vowTarget = _strikeTargetFor(actor)?.key;
      _log.add(_LogEntry(
          trFor(
              ref.read(appLanguageProvider),
              p.cleric
                  ? 'people_vow_made_cleric_log'
                  : p.mage
                      ? 'people_vow_made_mage_log'
                      : p.rogue
                          ? 'people_vow_made_rogue_log'
                          : p.ranger
                              ? 'people_vow_made_ranger_log'
                              : 'people_vow_made_log'),
          _LogKind.info));
      _peopleTick.value++;
      return;
    }
    if (!p.turnSky()) return;
    peopleTrollNightLeft = p.skyNight;
    final shown = _currentFaces[actor.id];
    if (shown != null && shown.faceIndex == face.faceIndex) {
      _currentFaces[actor.id] = shown.withLinkedSkillID(p.faceSkillId(base));
    }
    _log.add(_LogEntry(
        trFor(ref.read(appLanguageProvider),
            p.night ? 'people_night_log' : 'people_day_log'),
        _LogKind.info));
    _peopleTick.value++;
  }

  /// [face], just landed on [actor]'s die: the people skill's face shows
  /// the side or version it casts this turn (the card and the preview read
  /// it).
  DiceFaceResult _peopleShown(_PartyMember actor, DiceFaceResult face) {
    final p = _people;
    if (p == null || !actor.isPlayer || face.type != 'Skill') return face;
    final base = peopleBaseSkillId(face.linkedSkillID);
    return base == null ? face : face.withLinkedSkillID(p.faceSkillId(base));
  }

  /// The blow of people skill [skillId] at the hero's damage now (its card
  /// figure), 0 with none.
  int _peopleFigure(String? skillId) {
    final hero = _peopleHero;
    final skill = skillId == null
        ? null
        : _peopleSkills[skillId] as Map<String, dynamic>?;
    if (hero == null || skill == null) return 0;
    final mod = (skill['damageMod'] as num?)?.toInt() ?? 0;
    final mult = (skill['damageMultiplier'] as num?)?.toDouble() ?? 1.0;
    return ((hero.baseDamage + mod) * mult).round();
  }

  _PartyMember? get _peopleHero =>
      _party.where((m) => m.isPlayer && !m.isKnockedOut).firstOrNull;

  int get _peopleFoesStanding => _enemies.where((e) => e.isAlive).length;

  /// The troll rogue's night blades among several foes fall at random: no
  /// plate shows them, so the die's line says them in words ("3 blades at
  /// random: 7, 4, 4", the night's bonus on the first). Null on any other
  /// face or moment.
  String? _peopleRandomBladesWord(DiceFaceResult? face) {
    final p = _people;
    if (face == null ||
        p == null ||
        p.rule != PeopleRule.troll ||
        !p.night ||
        !p.rogue ||
        _peopleFoesStanding < 2 ||
        face.type != 'Skill' ||
        peopleBaseSkillId(face.linkedSkillID) == null) {
      return null;
    }
    // The night's bonus rides the first blade (as the fight plays it).
    final blades = [
      for (var h = 0; h < peopleTwoFacesHits; h++)
        peopleTwoFacesHit + (h == 0 ? p.nightStrikeNow : 0),
    ];
    return tr(ref, 'people_blades_random')
        .replaceAll('{n}', '$peopleTwoFacesHits')
        .replaceAll('{list}', blades.join(', '));
  }

  /// The hero's turn opens ([lost]: they sit it out): the ranger's arrow
  /// again, day or night, the swell rising, a promise armed or judged.
  /// True when the arrow won the fight.
  bool _peopleOpenTurn(bool lost, List<_LogEntry> entries, AppLanguage lang,
      Map<String, dynamic> skills, Map<String, dynamic> items) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return false;
    _peopleSkills = skills;
    // The ranger voidkin's arrow strikes again first.
    final again = p.takeStrikeAgain();
    if (again > 0) {
      final first = _firstLivingEnemy();
      if (first != null) {
        final landed = _landHitOnEnemy(first, again, 'Void', entries, lang);
        first.currentHealth = max(0, first.currentHealth - landed);
        // As the turn opens, on its own: the arrow's violet number.
        _peoplePowerFx(first, landed, heritageDebtColour,
            style: VfxStyle.arrow, element: 'Void', delayMs: -250);
        entries.add(_LogEntry(
            trFor(lang, 'people_again_log')
                .replaceAll('{name}', first.displayName)
                .replaceAll('{n}', '$landed'),
            _LogKind.playerDamage));
      }
    }
    final open = p.openTurn(lost: lost);
    if (p.rule == PeopleRule.troll) peopleTrollNightLeft = p.skyNight;
    _peopleTick.value++;
    if (p.rule == PeopleRule.troll) {
      entries.add(_LogEntry(
          trFor(lang, p.night ? 'people_night_log' : 'people_day_log'),
          _LogKind.info));
    }
    // The rogue's promise, judged on the health lost since it was made.
    if (open.vowCost > 0) {
      hero.currentHealth = max(1, hero.currentHealth - open.vowCost);
      entries.add(_LogEntry(
          trFor(lang, 'people_vow_broken_log')
              .replaceAll('{n}', '${open.vowCost}'),
          _LogKind.enemyDamage));
    } else if (p.rogue && (p.lastVow?.kept ?? false)) {
      entries.add(_LogEntry(
          trFor(lang, 'people_vow_kept_log')
              .replaceAll('{n}', '${p.lastVow!.bonus}'),
          _LogKind.info));
    }
    return _enemies.every((e) => !e.isAlive);
  }

  /// The hero's face in [played] as its people skill casts it this turn (the
  /// troll's side, the goblin's version), its rule played. What it does
  /// besides its record (the swell's or the debt's blow, an explosion), or
  /// null when the hero's face is no people skill.
  PeopleCast? _peopleCastPlayed(Map<String, DiceFaceResult> played,
      List<_LogEntry> entries, AppLanguage lang) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return null;
    final face = played[hero.id];
    if (face != null) _goblinAssemble(face);
    final base = face == null || face.type != 'Skill'
        ? null
        : peopleBaseSkillId(face.linkedSkillID);
    if (face == null || base == null) return null;
    played[hero.id] = face.withLinkedSkillID(p.faceSkillId(base));
    final cast =
        p.cast(foesStanding: _peopleFoesStanding, roll: _random.nextDouble);
    if (p.rule == PeopleRule.goblin) peopleGoblinUsesLeft = p.goblinUses;
    _peopleTick.value++;
    return cast;
  }

  /// The armed promise meets the hero's [result] this turn: the bonus on the
  /// strike (kept), or its price paid now (broken, never the last point).
  int _peopleVow(Map<String, PlayerActionResult> results,
      List<_LogEntry> entries, AppLanguage lang) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return 0;
    // A hero who sat the turn out keeps the promise for the next.
    final result = results[hero.id];
    if (result == null) return 0;
    // The ranger's promise names one foe: the blow on it keeps it (a fallen
    // one too).
    final vowed = p.vowTarget == null ? null : _enemyByKey(p.vowTarget!);
    final aimed = _strikeTargetFor(hero)?.key;
    final vow = p.judgeVow(
        strikes: result.damageDealt > 0,
        targetGone: p.vowTarget != null && !(vowed?.isAlive ?? false),
        onTarget: p.vowTarget == null || aimed == p.vowTarget,
        guards: result.blockAmount > 0,
        heals: result.healingDone > 0);
    if (vow == null) return 0;
    _peopleTick.value++;
    // The cleric's kept promise grows the guard, else the heal.
    if (vow.kept && p.cleric) {
      if (result.blockAmount > 0) {
        p.vowGuard = vow.bonus;
      } else {
        hero.currentHealth =
            min(hero.maxHealth, hero.currentHealth + vow.bonus);
      }
      entries.add(_LogEntry(
          trFor(
                  lang,
                  result.blockAmount > 0
                      ? 'people_vow_kept_guard_log'
                      : 'people_vow_kept_heal_log')
              .replaceAll('{n}', '${vow.bonus}'),
          result.blockAmount > 0 ? _LogKind.playerBlock : _LogKind.playerHeal));
      return 0;
    }
    if (vow.kept) {
      entries.add(_LogEntry(
          trFor(lang, 'people_vow_kept_log').replaceAll('{n}', '${vow.bonus}'),
          _LogKind.playerDamage));
      return vow.bonus;
    }
    hero.currentHealth = max(1, hero.currentHealth - vow.cost);
    entries.add(_LogEntry(
        trFor(lang, 'people_vow_broken_log').replaceAll('{n}', '${vow.cost}'),
        _LogKind.enemyDamage));
    return 0;
  }

  /// After the round's blows: the swell's and the debt's blows on the
  /// hero's foe (the debt's through guard, then its borrowing), the
  /// goblin's explosion on everyone (the hero never below 1).
  void _peopleAfter(
      PeopleCast? cast, List<_LogEntry> entries, AppLanguage lang) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null || cast == null) return;
    // The ranger troll's volley on every foe; the night's strike bonus on
    // the first.
    // The rogue's: the troll's hits on foes at random (the night's +3 once
    // in all), the goblin's poison on every foe, the voidkin's flat blow.
    if (cast.hits > 0) {
      var first = true;
      for (var h = 0; h < cast.hits; h++) {
        final living = _enemies.where((e) => e.isAlive).toList();
        if (living.isEmpty) break;
        final e = living[_random.nextInt(living.length)];
        final hit =
            peopleTwoFacesHit + (first ? p.strikeBonus(peopleTwoFacesHit) : 0);
        first = false;
        final landed = _landHitOnEnemy(e, hit, 'None', entries, lang);
        e.currentHealth = max(0, e.currentHealth - landed);
        entries.add(_LogEntry(
            trFor(lang, 'people_hits_log')
                .replaceAll('{name}', e.displayName)
                .replaceAll('{n}', '$landed'),
            _LogKind.playerDamage));
      }
    }
    if (cast.poison > 0) {
      for (final e in _enemies.where((e) => e.isAlive)) {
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
      }
      entries.add(_LogEntry(
          trFor(lang, 'people_poison_log').replaceAll('{n}', '${cast.poison}'),
          _LogKind.info));
    }
    if (p.rogue && p.rule == PeopleRule.voidkin) {
      final key = _selectedTargets[hero.id];
      final target =
          (key == null ? null : _enemyByKey(key)) ?? _firstLivingEnemy();
      if (target != null && target.isAlive) {
        var blow = _rogueMemoryFigure(target, p.debt);
        blow += p.strikeBonus(blow);
        final landed = _landHitOnEnemy(target, blow, 'Void', entries, lang);
        target.currentHealth = max(0, target.currentHealth - landed);
        _peoplePowerFx(target, landed, heritageDebtColour,
            style: VfxStyle.voidRift,
            element: 'Void',
            delayMs: _peopleHeroFxDelay);
        entries.add(_LogEntry(
            trFor(lang, 'people_memory_log')
                .replaceAll('{name}', target.displayName)
                .replaceAll('{n}', '$landed'),
            _LogKind.playerDamage));
      }
    }
    if (cast.volley > 0) {
      var first = true;
      for (final e in _enemies.where((e) => e.isAlive).toList()) {
        final hit = cast.volley + (first ? p.strikeBonus(cast.volley) : 0);
        first = false;
        final landed = _landHitOnEnemy(e, hit, 'None', entries, lang);
        e.currentHealth = max(0, e.currentHealth - landed);
        entries.add(_LogEntry(
            trFor(lang, 'people_volley_log')
                .replaceAll('{name}', e.displayName)
                .replaceAll('{n}', '$landed'),
            _LogKind.playerDamage));
      }
    }
    // The ranger's roots on every foe, holding each at the top level (a
    // boss never); the rogue's swell lowers every foe's next attack.
    if (p.ranger && cast.swellLevel > 0) {
      final hit = peopleRangerSwellHits[cast.swellLevel - 1];
      final holds = cast.swellLevel >= peopleRangerSwellHold;
      for (final e in _enemies.where((e) => e.isAlive).toList()) {
        final landed = _landHitOnEnemy(e, hit, 'Earth', entries, lang);
        e.currentHealth = max(0, e.currentHealth - landed);
        _peoplePowerFx(e, landed, heritageSwellTeal,
            style: VfxStyle.quake,
            element: 'Earth',
            delayMs: _peopleHeroFxDelay);
        entries.add(_LogEntry(
            trFor(lang, 'people_roots_log')
                .replaceAll('{name}', e.displayName)
                .replaceAll('{n}', '$landed'),
            _LogKind.playerDamage));
        if (holds && e.isAlive && !isBossEnemy(e.enemyId, e.data)) {
          e.statusEffects = applyStatusEffect(
              e.statusEffects,
              const StatusEffect(
                  type: StatusEffectType.stun, remainingTurns: 1));
          entries.add(_LogEntry(
              trFor(lang, 'people_roots_held_log')
                  .replaceAll('{name}', e.displayName),
              _LogKind.info));
        }
      }
    }
    if (p.rogue && cast.swellLevel > 0) {
      final weak = peopleRogueSwellWeak[cast.swellLevel - 1];
      for (final e in _enemies.where((e) => e.isAlive)) {
        e.statusEffects = applyStatusEffect(
            e.statusEffects,
            StatusEffect(
                type: StatusEffectType.weaken,
                remainingTurns: 1,
                magnitude: weak));
      }
      entries.add(_LogEntry(
          trFor(lang, 'people_swell_weak_log').replaceAll('{n}', '$weak'),
          _LogKind.info));
    }
    if (cast.swellHit > 0) {
      final target = _strikeTargetFor(hero);
      if (target != null) {
        final landed =
            _landHitOnEnemy(target, cast.swellHit, 'Water', entries, lang);
        target.currentHealth = max(0, target.currentHealth - landed);
        _peoplePowerFx(target, landed, heritageSwellTeal,
            style: VfxStyle.splash,
            element: 'Water',
            delayMs: _peopleHeroFxDelay);
        entries.add(_LogEntry(
            trFor(lang, 'people_swell_log')
                .replaceAll('{name}', target.displayName)
                .replaceAll('{n}', '$landed'),
            _LogKind.playerDamage));
        if (target.isAlive) {
          switch (peopleSwellExtraOf(widget.modifiers.sky)) {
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
    // The cleric's swell heals the hero, the mage's fills the ink.
    if (p.cleric && cast.swellLevel > 0) {
      final heal = peopleClericSwellHeals[cast.swellLevel - 1];
      hero.currentHealth = min(hero.maxHealth, hero.currentHealth + heal);
      entries.add(_LogEntry(
          trFor(lang, 'people_swell_heal_log').replaceAll('{n}', '$heal'),
          _LogKind.playerHeal));
    }
    // (Nothing said at level 1: it gives no ink.)
    if (p.mage &&
        cast.swellLevel > 0 &&
        peopleMageSwellInk[cast.swellLevel - 1] > 0) {
      final ink = peopleMageSwellInk[cast.swellLevel - 1];
      _mana = min(_maxMana, _mana + ink);
      _drawerChanged();
      entries.add(_LogEntry(
          trFor(lang, 'people_swell_ink_log').replaceAll('{n}', '$ink'),
          _LogKind.mana));
    }
    // The cleric goblin's machine blown up heals everyone, the foes too;
    // the mage goblin's spark costs ink.
    if (cast.healBurst > 0) {
      for (final m in _party.where((m) => !m.isKnockedOut)) {
        m.currentHealth = min(m.maxHealth, m.currentHealth + cast.healBurst);
      }
      for (final e in _enemies.where((e) => e.isAlive)) {
        e.currentHealth = min(e.maxHealth, e.currentHealth + cast.healBurst);
      }
      entries.add(_LogEntry(
          trFor(lang, 'people_burst_heal_log')
              .replaceAll('{n}', '${cast.healBurst}'),
          _LogKind.playerHeal));
    }
    // The mage's spark: its own line says the blast and the ink lost.
    if (cast.inkLoss > 0) {
      _mana = max(0, _mana - cast.inkLoss);
      _drawerChanged();
    }
    // The cleric voidkin marks the face's foe: it shares the hero's wounds
    // until the next turn opens.
    if (cast.woundCap > 0) {
      final target = _strikeTargetFor(hero);
      p.woundTarget = target == null ? -1 : _enemies.indexOf(target);
      p.woundLeft = target == null ? 0 : cast.woundCap;
      if (target != null) {
        entries.add(_LogEntry(
            trFor(lang, 'people_wound_mark_log')
                .replaceAll('{name}', target.displayName)
                .replaceAll('{n}', '${cast.woundCap}'),
            _LogKind.info));
      }
    }
    // The mage's next spell: the troll's night, the voidkin's discount.
    if (p.mage && p.rule == PeopleRule.troll && cast.night) {
      entries.add(_LogEntry(
          trFor(lang, 'people_spell_ready_log')
              .replaceAll('{n}', '$peopleMageNightSpell'),
          _LogKind.info));
    }
    if (p.mage && p.rule == PeopleRule.voidkin && p.spellDiscountPending > 0) {
      entries.add(_LogEntry(
          trFor(lang, 'people_spell_cheaper_log')
              .replaceAll('{n}', '${p.spellDiscountPending}'),
          _LogKind.info));
    }
    if (cast.debtBlow > 0) {
      final target = _strikeTargetFor(hero);
      if (target != null) {
        final blow = cast.debtBlow + p.strikeBonus(cast.debtBlow);
        final landed =
            _landHitOnEnemy(target, blow, 'Void', entries, lang, pierce: true);
        target.currentHealth = max(0, target.currentHealth - landed);
        _peoplePowerFx(target, landed, heritageDebtColour,
            style: VfxStyle.voidRift,
            element: 'Void',
            delayMs: _peopleHeroFxDelay);
        entries.add(_LogEntry(
            trFor(lang, 'people_debt_blow_log')
                .replaceAll('{name}', target.displayName)
                .replaceAll('{n}', '$landed'),
            _LogKind.playerDamage));
      }
    }
    // The debt borrows after its blow (the rogue's read the debt before).
    if (cast.debtBlow > 0 || cast.debtBorrow) {
      final taken = p.borrow(hero.currentHealth);
      peopleVoidkinDebtLeft = p.debt;
      if (taken > 0) {
        hero.currentHealth -= taken;
        entries.add(_LogEntry(
            trFor(lang, 'people_debt_borrow_log')
                .replaceAll('{n}', '$taken')
                .replaceAll('{debt}', '${p.debt}'),
            _LogKind.enemyDamage));
      }
    }
    if (cast.explosion > 0) {
      for (final e in _enemies.where((e) => e.isAlive)) {
        e.currentHealth = max(0, e.currentHealth - cast.explosion);
      }
      hero.currentHealth = max(1, hero.currentHealth - cast.explosion);
      entries.add(_LogEntry(
          trFor(
                  lang,
                  cast.inkLoss > 0
                      ? 'people_spark_explode_log'
                      : p.ranger
                          ? 'people_crossbow_explode_log'
                          : p.rogue
                              ? 'people_stink_explode_log'
                              : 'people_explode_log')
              .replaceAll('{n}', '${cast.explosion}'),
          _LogKind.playerDamage));
    }
    _peopleTick.value++;
  }

  /// The fight is won: the voidkin's debt pays 3 back (up to the maximum;
  /// what the maximum cuts off is lost, the debt is paid all the same).
  void _peopleWon() {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return;
    final back = p.repayWon();
    if (p.rule == PeopleRule.voidkin) peopleVoidkinDebtLeft = p.debt;
    if (back <= 0) return;
    final before = hero.currentHealth;
    hero.currentHealth = min(hero.maxHealth, hero.currentHealth + back);
    _heritageDebtBack = hero.currentHealth - before;
    _log.add(_LogEntry(
        trFor(ref.read(appLanguageProvider), 'people_debt_repaid_log')
            .replaceAll('{n}', '$back')
            .replaceAll('{debt}', '${p.debt}'),
        _LogKind.playerHeal));
    _peopleTick.value++;
  }

  /// What the hero's [face] kept now adds for the preview (rules 39), the
  /// face's own blow [dealt] (before the foe): an armed promise kept (a
  /// strike) or broken, the swell's or the debt's blow and the borrow.
  /// Null with nothing to add.
  _PeoplePreview? _peoplePreview(
      DiceFaceResult face, PlayerActionResult result) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return null;
    final dealt = result.damageDealt;
    final own =
        face.type == 'Skill' && peopleBaseSkillId(face.linkedSkillID) != null;
    var bonus = 0, cost = 0, heal = 0, guard = 0, ink = 0;
    var pierce = false;
    // By day the troll's guard blocks more (fight_rounds: dayGuardNow).
    if (face.type == 'Defend' && result.blockAmount > 0) {
      guard += p.dayGuardNow;
    }
    // The ranger troll's readied shot rides this blow: harder, through
    // guard (not the face that readied it).
    if (p.readiedNow && dealt > 0) {
      bonus += peopleReadiedShot;
      pierce = true;
    }
    final blows = <(int, String, bool, _PeopleReach)>[];
    final target = _strikeTargetFor(hero);
    // An armed promise meets this face, as _peopleVow judges it (the
    // ranger's on the foe it named, or a fallen one).
    // The cleric's is kept by a guard (its bonus on the guard), a heal (on
    // the heal) or a spell cast while armed; the mage's by a spell (the
    // spell's figure carries it).
    if (p.rule == PeopleRule.human && p.promiseArmed && p.cleric) {
      if (result.blockAmount > 0) {
        guard = p.wordBonusNext;
      } else if (result.healingDone > 0 || p.castWhileArmed) {
        heal = p.wordBonusNext;
      } else {
        cost += peopleVowBroken;
      }
    } else if (p.rule == PeopleRule.human && p.promiseArmed && !p.mage) {
      final named = p.vowTarget == null ? null : _enemyByKey(p.vowTarget!);
      final onTarget = p.vowTarget == null ||
          target?.key == p.vowTarget ||
          !(named?.isAlive ?? false);
      if (dealt > 0 && onTarget) {
        bonus = p.wordBonusNext;
      } else {
        cost += peopleVowBroken;
      }
    }
    // The rogue's kept promise rides this strike.
    if (p.rogue && dealt > 0) bonus += p.wordBonusPending;
    // By night the troll's strike deals more (fight_rounds: strikeBonus).
    if (dealt > 0) bonus += p.nightStrikeNow;
    // The troll's night: the ranger's volley on every foe (the night's
    // bonus on the first), the rogue's three blades (told on the one foe;
    // at random among several, not told).
    if (own && p.rule == PeopleRule.troll && p.night) {
      final standing = _peopleFoesStanding;
      if (p.ranger) {
        final volley = peopleVolleyOn(standing);
        blows.add(
            (volley + p.nightStrikeNow, 'None', false, _PeopleReach.first));
        blows.add((volley, 'None', false, _PeopleReach.rest));
      } else if (p.rogue && standing == 1) {
        for (var h = 0; h < peopleTwoFacesHits; h++) {
          blows.add((
            peopleTwoFacesHit + (h == 0 ? p.nightStrikeNow : 0),
            'None',
            false,
            _PeopleReach.target
          ));
        }
      }
    }
    if (own && p.rule == PeopleRule.naga) {
      if (p.ranger) {
        blows.add((p.swellHitNow, 'Earth', false, _PeopleReach.all));
      } else if (p.cleric) {
        heal += peopleClericSwellHeals[p.swell - 1];
      } else if (p.mage) {
        ink += peopleMageSwellInk[p.swell - 1];
      } else if (!p.rogue) {
        blows.add((p.swellHitNow, 'Water', false, _PeopleReach.target));
      }
    }
    if (own && p.rule == PeopleRule.voidkin) {
      // The ranger's arrow lands as the next turn opens, before the hero
      // acts again; the rogue's blow is the foe's own.
      if (p.ranger) {
        blows.add((p.debtBlowNow, 'Void', false, _PeopleReach.first));
      } else if (p.rogue && target != null) {
        blows.add((
          _rogueMemoryFigure(target, p.debt),
          'Void',
          false,
          _PeopleReach.target
        ));
      } else if (!p.cleric && !p.mage) {
        blows.add((p.debtBlowNow, 'Void', true, _PeopleReach.target));
      }
      cost += min(p.debtBorrowNext, max(0, hero.currentHealth - 1));
    }
    if (bonus == 0 &&
        !pierce &&
        cost == 0 &&
        heal == 0 &&
        guard == 0 &&
        ink == 0 &&
        blows.isEmpty) {
      return null;
    }
    return (
      bonus: bonus,
      blows: blows,
      selfCost: cost,
      heal: heal,
      guard: guard,
      ink: ink,
      pierce: pierce,
    );
  }

  /// [landed] with [people]'s blows landed after the strike, on [target] or,
  /// if the strike felled it, the first foe standing (as _strikeTargetFor),
  /// [health] and [guards] moved as they land.
  Map<String, int> _peopleLanding(_PeoplePreview? people, _EnemyMember target,
      Map<String, int> landed, Map<String, int> health, Map<String, int> guards,
      {bool sure = false}) {
    if (people == null || people.blows.isEmpty) return landed;
    final out = {...landed};
    for (final (hit, element, pierce, reach) in people.blows) {
      final standing = [
        for (final e in _enemies)
          if ((health[e.key] ?? 0) > 0) e
      ];
      final foes = switch (reach) {
        _PeopleReach.all => standing,
        _PeopleReach.first => [standing.firstOrNull],
        _PeopleReach.rest => standing.skip(1).toList(),
        _PeopleReach.target => [
            (health[target.key] ?? 0) > 0 ? target : standing.firstOrNull
          ],
      };
      for (final foe in foes) {
        if (foe == null || hit <= 0) continue;
        final more = _blowsLanding(foe, hit, element,
            face: _peopleBlowFace,
            extras: SkillExtras.none,
            combos: const {},
            pierce: pierce,
            edge: false,
            health: health,
            guards: guards,
            edges: [0],
            sure: sure);
        for (final MapEntry(:key, :value) in more.entries) {
          out[key] = (out[key] ?? 0) + value;
        }
      }
    }
    return out;
  }

  /// The hero lost [taken] to a foe: the cleric voidkin's marked foe
  /// loses as much, up to what is left of the cap (rules 39).
  void _peopleWound(int taken, AppLanguage lang) {
    final p = _people;
    if (p == null || p.woundLeft <= 0 || taken <= 0) return;
    final i = p.woundTarget;
    if (i < 0 || i >= _enemies.length || !_enemies[i].isAlive) return;
    final foe = _enemies[i];
    final share = min(taken, p.woundLeft);
    p.woundLeft -= share;
    foe.currentHealth = max(0, foe.currentHealth - share);
    _log.add(_LogEntry(
        trFor(lang, 'people_wound_log')
            .replaceAll('{name}', foe.displayName)
            .replaceAll('{n}', '$share'),
        _LogKind.playerDamage));
    _peopleTick.value++;
  }

  /// What the mage's people rule adds to the next spell's figure (the
  /// troll's night, a promise armed), and takes off its cost (the
  /// voidkin's debt): 0 with none (rules 39).
  int get _peopleSpellBonus => _people?.spellBonusPending ?? 0;
  int get _peopleSpellDiscount => _people?.spellDiscountPending ?? 0;

  /// A spell cast (rules 39): the mage's bonus and discount spent, its
  /// promise kept, the cleric's noted.
  void _peopleSpellCast(List<_LogEntry> entries, AppLanguage lang) {
    final p = _people;
    if (p == null) return;
    if ((p.machine?.spellCast() ?? 0) > 0) goblinPartsLeft = p.machine!.parts;
    final kept = p.spellCast();
    if (kept != null) {
      entries.add(_LogEntry(
          trFor(lang, 'people_vow_kept_spell_log')
              .replaceAll('{n}', '${kept.bonus}'),
          _LogKind.info));
    }
    _peopleTick.value++;
  }

  /// The rogue voidkin's blow on [target]: as hard as its announced move
  /// (4 when it does not attack, 12 at most), times the debt's step.
  int _rogueMemoryFigure(_EnemyMember target, int debt) {
    final move = target.nextMove?.move;
    return peopleMemoryBlow(
        attacks: move != null &&
            (move.intent == EnemyIntent.attack ||
                move.intent == EnemyIntent.charge),
        damage: move?.damage ?? 0,
        debt: debt);
  }
}
