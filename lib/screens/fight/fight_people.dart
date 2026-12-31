part of '../fight_screen.dart';

// The peoples' skills in the app's fight (rules 39, people_core.dart), as
// the simulator plays them (sim_people.dart): the troll's rolls by day and
// night, the goblin's versions and explosion, the naga's wave as the next
// turn opens, the human's vow and the voidkin's price.

extension _FightPeople on _FightScreenState {
  /// The hero's people skill among [assignments] (every die's), its rule's
  /// state, and the screens' read-only handle (a Tower fight only).
  void _peopleSetup(Map<String, Map<String, String>> assignments) {
    if (!widget.modifiers.tower) return;
    for (final faces in assignments.values) {
      for (final id in faces.values) {
        final rule = peopleRuleOfSkillId(id);
        if (rule == null) continue;
        _peopleOpen(rule, id);
        _peopleApiOpen(id);
        return;
      }
    }
    // A card covers the troll's face: its sky still turns, each turn.
    final hero = _party.where((m) => m.isPlayer).firstOrNull;
    for (final id in hero?.unlockedSkillIds ?? const <String>[]) {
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
    }
    // The troll's sky, carried too.
    if (rule == PeopleRule.troll) {
      p.skyNight = widget.modifiers.peopleTrollNight;
      peopleTrollNightLeft = p.skyNight;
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
      waveFigure: () {
        final hero = _peopleHero;
        // The ranger naga's roots: fixed, a lone foe harder.
        if (_people?.ranger ?? false) {
          return peopleRootsOn(_peopleFoesStanding);
        }
        return hero == null ? 0 : peopleWaveDamage(_peopleWaterBlow(hero));
      },
      waveTargetKey: () => _firstLivingEnemy()?.key,
      waveTargetKeys: () {
        final first = _firstLivingEnemy();
        if (first == null) return const [];
        // The ranger naga's roots strike every foe.
        if (_people?.ranger ?? false) {
          return [
            for (final e in _enemies)
              if (e.isAlive) e.key
          ];
        }
        return [
          first.key,
          if (widget.modifiers.skyStorm)
            ..._enemies
                .where((e) => e.isAlive && !identical(e, first))
                .take(1)
                .map((e) => e.key),
        ];
      },
      waveExtra: () => peopleWaveExtraOf(widget.modifiers.sky),
    );
  }

  /// [face] just landed on [actor]'s die (kept or rolled away later): the
  /// troll's face turns the sky, the face shown takes the side it now
  /// casts, and the screens redraw.
  void _peopleLanded(_PartyMember actor, DiceFaceResult face) {
    final p = _people;
    if (p == null || !actor.isPlayer || p.rule != PeopleRule.troll) return;
    final base =
        face.type == 'Skill' ? peopleBaseSkillId(face.linkedSkillID) : null;
    if (base == null || !p.turnSky()) return;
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

  /// The hero's blow as a Water face strikes (gear and stats in): the
  /// wave's base. The skills and items are the fight's own.
  int _peopleWaterBlow(_PartyMember hero) => _totalDamageFor(
      hero,
      const DiceFaceResult(
          faceIndex: 0,
          faceName: 'Wave',
          type: 'Attack',
          value: 0,
          linkedSkillID: '',
          element: 'Water'),
      _peopleSkills,
      _peopleItems);

  _PartyMember? get _peopleHero =>
      _party.where((m) => m.isPlayer && !m.isKnockedOut).firstOrNull;

  int get _peopleFoesStanding => _enemies.where((e) => e.isAlive).length;

  /// The hero's turn opens ([lost]: they sit it out): day or night, the
  /// price back if a foe fell, the wave. True when the wave won the fight.
  bool _peopleOpenTurn(bool lost, List<_LogEntry> entries, AppLanguage lang,
      Map<String, dynamic> skills, Map<String, dynamic> items) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return false;
    _peopleSkills = skills;
    _peopleItems = items;
    // The ranger voidkin's shot strikes again first: a foe it fells counts
    // for the price.
    final again = p.takeStrikeAgain();
    if (again > 0) {
      final first = _firstLivingEnemy();
      if (first != null) {
        final landed = _landHitOnEnemy(first, again, 'Void', entries, lang);
        first.currentHealth = max(0, first.currentHealth - landed);
        entries.add(_LogEntry(
            trFor(lang, 'people_again_log')
                .replaceAll('{name}', first.displayName)
                .replaceAll('{n}', '$landed'),
            _LogKind.playerDamage));
      }
    }
    final open = p.openTurn(foesStanding: _peopleFoesStanding, lost: lost);
    if (p.rule == PeopleRule.troll) peopleTrollNightLeft = p.skyNight;
    _peopleTick.value++;
    if (p.rule == PeopleRule.troll) {
      entries.add(_LogEntry(
          trFor(lang, p.night ? 'people_night_log' : 'people_day_log'),
          _LogKind.info));
    }
    if (open.refund > 0) {
      hero.currentHealth =
          min(hero.maxHealth, hero.currentHealth + open.refund);
      entries.add(_LogEntry(
          trFor(lang, 'people_refund_log').replaceAll('{n}', '${open.refund}'),
          _LogKind.playerHeal));
    }
    // The rogue human's vow, judged on the damage taken since it was made.
    if (open.vowCost > 0) {
      hero.currentHealth = max(1, hero.currentHealth - open.vowCost);
      entries.add(_LogEntry(
          trFor(lang, 'people_vow_broken_log')
              .replaceAll('{n}', '${open.vowCost}'),
          _LogKind.enemyDamage));
    } else if (p.rogue && (p.lastVow?.kept ?? false)) {
      entries
          .add(_LogEntry(trFor(lang, 'people_vow_double_log'), _LogKind.info));
    }
    // The rogue naga's quicksand: the marked foe's attack halved this turn.
    if (open.wave && p.rogue) _rogueQuicksand(p, hero, entries, lang);
    if (open.wave && !p.rogue) {
      final first = _firstLivingEnemy();
      if (first != null) {
        final storm = widget.modifiers.skyStorm;
        // The ranger naga's roots: every foe, a lone one harder.
        final living = _enemies.where((e) => e.isAlive).toList();
        final blow = p.ranger
            ? peopleRootsOn(living.length)
            : peopleWaveDamage(_peopleWaterBlow(hero));
        final struck = p.ranger
            ? living
            : [
                first,
                if (storm)
                  ..._enemies
                      .where((e) => e.isAlive && !identical(e, first))
                      .take(1),
              ];
        final element = p.ranger ? 'Earth' : 'Water';
        final extra = peopleWaveExtraOf(widget.modifiers.sky);
        for (final e in struck) {
          final landed = _landHitOnEnemy(e, blow, element, entries, lang);
          e.currentHealth = max(0, e.currentHealth - landed);
          entries.add(_LogEntry(
              trFor(lang, p.ranger ? 'people_roots_log' : 'people_wave_log')
                  .replaceAll('{name}', e.displayName)
                  .replaceAll('{n}', '$landed'),
              _LogKind.playerDamage));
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
          final before = hero.currentHealth;
          hero.currentHealth =
              min(hero.maxHealth, hero.currentHealth + peopleWaveRainHeal);
          if (hero.currentHealth > before) {
            entries.add(_LogEntry(
                trFor(lang, 'people_wave_rain_log')
                    .replaceAll('{n}', '${hero.currentHealth - before}'),
                _LogKind.playerHeal));
          }
        }
      }
    }
    return _enemies.every((e) => !e.isAlive);
  }

  /// The hero's face in [played] as its people skill casts it this turn (the
  /// troll's side, the goblin's version), its rule played: the price paid,
  /// the vow and the wave set. What it does besides its record, or null
  /// when the hero's face is no people skill.
  PeopleCast? _peopleCastPlayed(Map<String, DiceFaceResult> played,
      List<_LogEntry> entries, AppLanguage lang) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return null;
    final face = played[hero.id];
    final base = face == null || face.type != 'Skill'
        ? null
        : peopleBaseSkillId(face.linkedSkillID);
    if (face == null || base == null) return null;
    final shown = face.withLinkedSkillID(p.faceSkillId(base));
    played[hero.id] = shown;
    // The ranger voidkin's shot: its blow, to strike again next turn.
    final cast = p.cast(
        foesStanding: _peopleFoesStanding,
        roll: _random.nextDouble,
        blow: _peopleFigure(shown.linkedSkillID));
    // The rogue naga marks the foe the hero aims at now; the rogue human's
    // vow face guards.
    if (p.rogue && p.rule == PeopleRule.naga) {
      p.markTarget = _selectedTargets[hero.id] ?? _firstLivingEnemy()?.key;
    }
    if (cast.guard > 0) hero.block += cast.guard;
    // The ranger human's vow: on the foe the hero aims at now.
    if (cast.vow && p.ranger) {
      p.vowTarget = _selectedTargets[hero.id] ?? _firstLivingEnemy()?.key;
    }
    if (p.rule == PeopleRule.goblin) peopleGoblinUsesLeft = p.goblinUses;
    if (cast.cost > 0) {
      hero.currentHealth = max(1, hero.currentHealth - cast.cost);
      entries.add(_LogEntry(
          trFor(lang, 'people_paid_log').replaceAll('{n}', '${cast.cost}'),
          _LogKind.enemyDamage));
    }
    if (cast.vow) {
      entries.add(_LogEntry(trFor(lang, 'people_vow_made_log'), _LogKind.info));
    }
    _peopleTick.value++;
    return cast;
  }

  /// The armed vow meets the hero's [result] this turn: the bonus on the
  /// strike (kept), or its price paid now (broken, never the last point).
  int _peopleVow(Map<String, PlayerActionResult> results,
      List<_LogEntry> entries, AppLanguage lang) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return 0;
    // A hero who sat the turn out keeps the vow for the next.
    final result = results[hero.id];
    if (result == null) return 0;
    // The ranger's vow is on one foe; its bonus the blow again, the Called
    // Shot's ×1.5 left out.
    final vowed = p.vowTarget == null ? null : _enemyByKey(p.vowTarget!);
    final aimed = _selectedTargets[hero.id] ?? _firstLivingEnemy()?.key;
    final called = _payoffWord == 'aim_label';
    final vow = p.judgeVow(
        strikes: result.damageDealt > 0,
        targetGone: p.vowTarget != null && !(vowed?.isAlive ?? false),
        onTarget: p.vowTarget == null || aimed == p.vowTarget,
        blow: called
            ? (result.damageDealt / trackerCalledShot).round()
            : result.damageDealt);
    if (vow == null) return 0;
    _peopleTick.value++;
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

  /// After the round's blows: the goblin's explosion on everyone (the hero
  /// never below 1), the voidkin's price back if a foe fell.
  void _peopleAfter(
      PeopleCast? cast, List<_LogEntry> entries, AppLanguage lang) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return;
    // The ranger troll's volley on every foe; the night's strike bonus on
    // the first.
    // The rogue's: the troll's hits on foes at random (the night's +3 once
    // in all), the goblin's poison on every foe, the voidkin's flat blow.
    if (cast != null && cast.hits > 0) {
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
    if (cast != null && cast.poison > 0) {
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
    if (cast != null && p.rogue && p.rule == PeopleRule.voidkin) {
      final key = _selectedTargets[hero.id];
      final target =
          (key == null ? null : _enemyByKey(key)) ?? _firstLivingEnemy();
      if (target != null && target.isAlive) {
        var blow = _rogueMemoryFigure(target);
        blow += p.strikeBonus(blow);
        final landed = _landHitOnEnemy(target, blow, 'Void', entries, lang);
        target.currentHealth = max(0, target.currentHealth - landed);
        entries.add(_LogEntry(
            trFor(lang, 'people_memory_log')
                .replaceAll('{name}', target.displayName)
                .replaceAll('{n}', '$landed'),
            _LogKind.playerDamage));
      }
    }
    if (cast != null && cast.volley > 0) {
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
    if (cast != null && cast.explosion > 0) {
      for (final e in _enemies.where((e) => e.isAlive)) {
        e.currentHealth = max(0, e.currentHealth - cast.explosion);
      }
      hero.currentHealth = max(1, hero.currentHealth - cast.explosion);
      entries.add(_LogEntry(
          trFor(lang, 'people_explode_log')
              .replaceAll('{n}', '${cast.explosion}'),
          _LogKind.playerDamage));
    }
    final back = p.refundNow(_peopleFoesStanding);
    if (back > 0) {
      hero.currentHealth = min(hero.maxHealth, hero.currentHealth + back);
      entries.add(_LogEntry(
          trFor(lang, 'people_refund_log').replaceAll('{n}', '$back'),
          _LogKind.playerHeal));
    }
    _peopleTick.value++;
  }

  /// The rogue voidkin's flat blow on [target]: as hard as its announced
  /// move, 4 when it does not attack, 12 at most.
  int _rogueMemoryFigure(_EnemyMember target) {
    final move = target.nextMove?.move;
    return peopleMemoryBlow(
        attacks: move != null &&
            (move.intent == EnemyIntent.attack ||
                move.intent == EnemyIntent.charge),
        damage: move?.damage ?? 0);
  }

  /// The rogue naga's quicksand as the turn opens: the marked foe's attack
  /// halved for a turn, the sky's extra on it.
  void _rogueQuicksand(PeopleFight p, _PartyMember hero,
      List<_LogEntry> entries, AppLanguage lang) {
    final key = p.markTarget;
    p.markTarget = null;
    final e = key == null ? null : _enemyByKey(key);
    if (e == null || !e.isAlive) return;
    e.statusEffects = applyStatusEffect(
        e.statusEffects,
        const StatusEffect(
            type: StatusEffectType.weaken,
            remainingTurns: 1,
            magnitude: peopleQuicksandWeaken));
    entries.add(_LogEntry(
        trFor(lang, 'people_quicksand_log').replaceAll('{name}', e.displayName),
        _LogKind.info));
    switch (peopleWaveExtraOf(widget.modifiers.sky)) {
      case PeopleWaveExtra.fogWeaken || PeopleWaveExtra.none:
        break;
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
        hero.currentHealth =
            min(hero.maxHealth, hero.currentHealth + peopleWaveRainHeal);
    }
  }
}
