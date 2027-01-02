part of '../fight_screen.dart';

// The goblin's machine in the app's fight (rules 40, goblin_machine.dart),
// as the simulator plays it (sim_goblin.dart): the parts the kept faces add,
// and the shot.

extension _FightGoblin on _FightScreenState {
  GoblinMachine? get _machine => _people?.machine;

  /// The machine opens with the climb's parts.
  void _goblinOpen(PeopleFight p) {
    final m = p.machine = GoblinMachine(
        calling: p.calling,
        parts: min(
            widget.modifiers.goblinParts, widget.modifiers.goblinKit.maxParts),
        kit: widget.modifiers.goblinKit,
        coins: widget.modifiers.goblinCoins);
    goblinPartsLeft = m.parts;
    goblinCoinsSpent = 0;
  }

  /// The hero's [face], kept, adds its parts.
  void _goblinAssemble(DiceFaceResult face) {
    final m = _machine;
    if (m == null) return;
    m.assemble(
        ownFace: face.type == 'Skill' &&
            peopleBaseSkillId(face.linkedSkillID) != null);
    goblinPartsLeft = m.parts;
    _peopleTick.value++;
  }

  /// Whether the hero may fire now: as a spell may be cast.
  bool get _goblinCanFire => (_machine?.canFire ?? false) && _goblinFree;

  /// Whether a spare part may be bought now.
  bool get _goblinCanBuy => (_machine?.canBuy ?? false) && _goblinFree;

  /// The hero's turn, nothing moving.
  bool get _goblinFree =>
      _started && !_over && !_rolling && !_foesBusy && _peopleHero != null;

  /// Buys the spare part (once a fight).
  void _goblinBuy() {
    final m = _machine;
    if (m == null || !_goblinCanBuy || !m.buy()) return;
    goblinPartsLeft = m.parts;
    goblinCoinsSpent = m.spent;
    _peopleTick.value++;
    _update(() => _log.add(_LogEntry(
        trFor(ref.read(appLanguageProvider), 'goblin_part_bought_log')
            .replaceAll('{n}', '${m.spent}'),
        _LogKind.info)));
  }

  /// Fires: the risk drawn, every part spent, the shot played at once.
  void _goblinFire() {
    final m = _machine;
    final hero = _peopleHero;
    if (m == null || hero == null || !_goblinCanFire) return;
    final lang = ref.read(appLanguageProvider);
    final hpBefore = hero.currentHealth;
    final manaBefore = _mana;
    final foeHpBefore = {for (final e in _enemies) e.key: e.currentHealth};
    final shot = m.fire(_random.nextDouble);
    if (shot == null) return;
    // The shot begins the fight, as the first roll does: Back takes back
    // neither the parts nor the risk drawn (QA, 2 January 2027).
    _commitFight(const {});
    goblinPartsLeft = m.parts;
    final entries = <_LogEntry>[];
    void say(String key, _LogKind kind, {int n = 0, String name = ''}) =>
        entries.add(_LogEntry(
            trFor(lang, key)
                .replaceAll('{n}', '$n')
                .replaceAll('{t}',
                    '${kind == _LogKind.enemyDamage ? goblinStinkTurns : shot.poisonTurns}')
                .replaceAll('{name}', name),
            kind));
    if (shot.backfired) say('goblin_backfire_${m.calling}_log', _LogKind.info);
    _goblinStrike(m, shot, hero, entries, lang);
    for (final e in _enemies.where((e) => e.isAlive)) {
      if (shot.poison > 0 &&
          !e.statusEffects.any((s) =>
              s.type == StatusEffectType.poison && s.magnitude > shot.poison)) {
        e.statusEffects = applyStatusEffect(
            e.statusEffects,
            StatusEffect(
                type: StatusEffectType.poison,
                remainingTurns: shot.poisonTurns,
                magnitude: shot.poison));
      }
      if (shot.weaken > 0) {
        e.statusEffects = applyStatusEffect(
            e.statusEffects,
            StatusEffect(
                type: StatusEffectType.weaken,
                remainingTurns: shot.weakenTurns,
                magnitude: shot.weaken));
      }
      if (shot.foesHealed > 0) {
        e.currentHealth = min(e.maxHealth, e.currentHealth + shot.foesHealed);
      }
    }
    if (shot.poison > 0) {
      say('goblin_shot_poison_log', _LogKind.info, n: shot.poison);
    }
    if (shot.weaken > 0) {
      say(
          shot.weakenTurns > 1
              ? 'goblin_shot_weaken_turns_log'
              : 'goblin_shot_weaken_log',
          _LogKind.info,
          n: shot.weaken);
    }
    _goblinMend(shot, hero, say);
    if (shot.ink > 0 || shot.inkLost > 0) {
      final before = _mana;
      _mana = min(_maxMana, _mana + shot.ink);
      // The counter waits for the jet's crescent, then counts up.
      if (shot.ink > 0 && !shot.backfired && _hpLag) {
        final ms = goblinImpactMs('ink_pump');
        _manaHold = before;
        _hpTimers['goblin_mana']?.cancel();
        _hpTimers['goblin_mana'] =
            Timer(Duration(milliseconds: _goblinHoldMs(ms)), () {
          _hpTimers.remove('goblin_mana');
          _manaHold = null;
          if (mounted) _update(() {});
        });
      }
      if (shot.ink > 0) {
        say('goblin_shot_ink_log', _LogKind.mana, n: _mana - before);
      }
      final full = _mana;
      _mana = max(0, _mana - shot.inkLost);
      if (shot.inkLost > 0) {
        say('goblin_cost_ink_log', _LogKind.info, n: full - _mana);
      }
      _drawerChanged();
    }
    if (shot.spellBonus > 0) {
      _people!.spellBonusPending =
          max(_people!.spellBonusPending, shot.spellBonus);
      say('goblin_shot_spell_log', _LogKind.info, n: shot.spellBonus);
    }
    // Strength and Dexterity are damage, a point each; Dexterity dodge too.
    final lent = shot.strength + shot.dexterity;
    hero.baseDamage += lent;
    hero.dexterity += shot.dexterity;
    if (lent != 0) {
      say(
          lent > 0
              ? 'goblin_shot_damage_lent_log'
              : 'goblin_shot_damage_lost_log',
          _LogKind.info,
          n: lent.abs());
    }
    m.healLent += shot.wisdom;
    if (shot.wisdom > 0) {
      say('goblin_shot_heal_lent_log', _LogKind.info, n: shot.wisdom);
    }
    _goblinPay(m, shot, hero, say);
    if (shot.backfired) {
      _goblinBackfireReveal(shot, hero, hpBefore, manaBefore, foeHpBefore);
      // The poison laid on the foes (and on the hero) shows on the impact.
      if (shot.poison > 0 || shot.selfPoison > 0) {
        _goblinHoldMarks(goblinBackfireClipOf(shot.parts).impactMs,
            hero: shot.selfPoison > 0);
      }
    } else if (shot.poison > 0 || shot.weaken > 0 || shot.stuns) {
      _goblinHoldMarks(goblinImpactMs(
          _FightGoblinBench._goblinWeaponOf(m.calling),
          parts: shot.parts));
    }
    _checkChargeBreaks(entries, lang);
    _advanceBossPhases(entries, lang, _peopleSkills);
    _noteGoalProgress(entries, lang);
    _noteSkittishFlights(entries, lang);
    _feedSignKills(entries, lang);
    _peopleTick.value++;
    _update(() {
      _log.addAll(entries);
      _autoAssignTargets();
    });
    if (_enemies.every((e) => !e.isAlive)) {
      unawaited(Future<void>.delayed(const Duration(milliseconds: 400), () {
        if (mounted && !_over) unawaited(_finishFight(won: true));
      }));
    }
  }

  /// The hammer's blow or the crossbow's arrows, on the hero's foe; the
  /// arrows left move on when it falls, with the extra at three parts.
  void _goblinStrike(GoblinMachine m, GoblinShot shot, _PartyMember hero,
      List<_LogEntry> entries, AppLanguage lang) {
    m.landed = const [];
    final first = _strikeTargetFor(hero) ?? _firstLivingEnemy();
    if (first == null) return;
    final weapon = trFor(lang, 'goblin_weapon_${m.calling}');
    final landed = <_EnemyMember, int>{};
    // The blow lands on the weapon's impact frame: its number, the health's
    // drop and the shake wait for it (a backfire has no blow on the foe).
    final impactMs = shot.backfired
        ? goblinBackfireClipOf(shot.parts).impactMs
        : goblinImpactMs(_FightGoblinBench._goblinWeaponOf(m.calling),
            parts: shot.parts);
    void hit(_EnemyMember e, int damage, {bool pierce = false}) {
      final before = e.currentHealth;
      final done =
          _landHitOnEnemy(e, damage, 'None', entries, lang, pierce: pierce);
      e.currentHealth = max(0, e.currentHealth - done);
      _bestHitThisRound = max(_bestHitThisRound, done);
      landed[e] = (landed[e] ?? 0) + done;
      if (impactMs > 0 && done > 0) {
        // The hold is paced by the game's speed, the clip is not: its
        // length is put back to real time.
        _holdHp('e:${e.key}', before, _goblinHoldMs(impactMs));
      }
    }

    if (shot.damage > 0) {
      if (shot.breaksGuard) first.guard = 0;
      hit(first, shot.damage);
    }
    if (shot.sweep > 0) {
      for (final e in _enemies.where((e) => e.isAlive && e != first).toList()) {
        hit(e, shot.sweep);
      }
    }
    for (var i = 0; i < shot.arrows; i++) {
      final e = first.isAlive || !shot.spills ? first : _firstLivingEnemy();
      if (e == null || !e.isAlive) break;
      hit(e, shot.arrowDamage, pierce: shot.pierces);
    }
    m.landed = [
      for (final MapEntry(key: e, value: n) in landed.entries)
        (foe: e.key, amount: n),
    ];
    for (final MapEntry(key: e, value: n) in landed.entries) {
      // Only the number, in an ordinary hit's colour, on the impact frame:
      // no ring and no flash (the moment layer draws the blow).
      _vfx.play(
          style: VfxStyle.impact,
          target: _enemyAimKey(e.key),
          delayMs: impactMs,
          text: '-$n',
          textKind: VfxTextKind.damage,
          landed: true,
          hit: false);
      entries.add(_LogEntry(
          trFor(lang, 'goblin_shot_log')
              .replaceAll('{weapon}', weapon)
              .replaceAll('{name}', e.displayName)
              .replaceAll('{n}', '$n'),
          _LogKind.playerDamage));
    }
    if (impactMs > 0 && landed.isNotEmpty) {
      _hpTimers['goblin_shake']?.cancel();
      _hpTimers['goblin_shake'] =
          Timer(Duration(milliseconds: impactMs), _triggerShake);
    }
    if (shot.stuns &&
        first.isAlive &&
        !isBossEnemy(first.enemyId, first.data)) {
      first.statusEffects = applyStatusEffect(first.statusEffects,
          const StatusEffect(type: StatusEffectType.stun, remainingTurns: 1));
      entries.add(_LogEntry(
          trFor(lang, 'goblin_shot_stun_log')
              .replaceAll('{name}', first.displayName),
          _LogKind.info));
    }
  }

  /// The Healing Machine: the heal, a bad effect lifted, the block.
  void _goblinMend(GoblinShot shot, _PartyMember hero,
      void Function(String, _LogKind, {int n}) say) {
    final block = shot.block;
    if (shot.heal > 0) {
      final healed = min(shot.heal, hero.maxHealth - hero.currentHealth);
      final before = hero.currentHealth;
      hero.currentHealth += healed;
      if (healed > 0) {
        say('goblin_shot_heal_log', _LogKind.playerHeal, n: healed);
        // The heal shows on the steam's full frame: the number and the bar.
        if (!shot.backfired) {
          final ms = goblinImpactMs('healing_machine');
          _holdHp('m:${hero.id}', before, _goblinHoldMs(ms));
          _vfx.play(
              style: VfxStyle.heal,
              target: _memberCardKey(hero.id),
              delayMs: ms,
              text: '+$healed',
              textKind: VfxTextKind.heal,
              landed: true,
              hit: false);
        }
      }
    }
    if (shot.cleanses && hero.statusEffects.isNotEmpty) {
      hero.statusEffects = hero.statusEffects.skip(1).toList();
      say('goblin_shot_cleanse_log', _LogKind.playerHeal);
    }
    if (block > 0) {
      _spellBlock[hero.id] = (_spellBlock[hero.id] ?? 0) + block;
      hero.block += block;
      say('goblin_shot_block_log', _LogKind.playerBlock, n: block);
    }
  }

  /// A clip's [ms] put back to real time (the game's pace divides its own
  /// holds) and a few ms on, so the bar drops on the frame, never before it.
  int _goblinHoldMs(int ms) {
    final pace = max(0.1, _foeTime(1000).inMilliseconds / 1000);
    return (ms / pace).round() + 45;
  }

  /// The poison, weaken and stun marks on the foes' plates wait for the
  /// burst, so they show on it and not before.
  void _goblinHoldMarks(int ms, {bool hero = false}) {
    if (!_hpLag) return;
    _goblinMarksHeld
      ..clear()
      ..addAll([
        for (final e in _enemies)
          if (e.isAlive) e.key,
        if (hero) 'hero',
      ]);
    _hpTimers['goblin_marks']?.cancel();
    _hpTimers['goblin_marks'] =
        Timer(Duration(milliseconds: _goblinHoldMs(ms)), () {
      _hpTimers.remove('goblin_marks');
      _goblinMarksHeld.clear();
      if (mounted) _update(() {});
    });
  }

  /// What a backfire costs, shown on its impact frame: the word, the malus
  /// on the hero (health, ink, poison) and the foes that it healed.
  void _goblinBackfireReveal(GoblinShot shot, _PartyMember hero, int hpBefore,
      int manaBefore, Map<String, int> foeHpBefore) {
    if (!_effectsOn) return;
    final ms = goblinBackfireClipOf(shot.parts).impactMs;
    final key = _memberAimKey(hero.id);
    _word(EffectWordKind.backfire, key, delayMs: ms, eager: true);
    final lost = hpBefore - hero.currentHealth;
    if (lost > 0) {
      _holdHp('m:${hero.id}', hpBefore, _goblinHoldMs(ms));
      _vfx.play(
          style: VfxStyle.impact,
          target: key,
          delayMs: ms,
          text: '-$lost',
          textKind: VfxTextKind.hurt,
          landed: true,
          hit: false);
    }
    final inkLost = manaBefore - _mana;
    if (inkLost > 0) {
      _manaHold = manaBefore;
      _hpTimers['goblin_mana']?.cancel();
      _hpTimers['goblin_mana'] =
          Timer(Duration(milliseconds: _goblinHoldMs(ms)), () {
        _hpTimers.remove('goblin_mana');
        _manaHold = null;
        if (mounted) _update(() {});
      });
      _vfx.play(
          style: VfxStyle.impact,
          target: key,
          delayMs: ms + 120,
          text: '-$inkLost',
          textKind: VfxTextKind.mana,
          landed: true,
          hit: false);
    }
    if (shot.selfPoison > 0) {
      _word(EffectWordKind.poison, key, delayMs: ms);
    }
    if (shot.foesHealed > 0) {
      for (final e in _enemies.where((e) => e.isAlive)) {
        final before = foeHpBefore[e.key];
        if (before == null || e.currentHealth <= before) continue;
        _holdHp('e:${e.key}', before, _goblinHoldMs(ms));
        _vfx.play(
            style: VfxStyle.impact,
            target: _enemyAimKey(e.key),
            delayMs: ms,
            text: '+${e.currentHealth - before}',
            textKind: VfxTextKind.heal,
            landed: true,
            hit: false);
      }
    }
  }

  /// The backfire's malus (the ink's apart), never the last health point.
  void _goblinPay(GoblinMachine m, GoblinShot shot, _PartyMember hero,
      void Function(String, _LogKind, {int n}) say) {
    if (shot.hurt > 0) {
      final before = hero.currentHealth;
      hero.currentHealth = max(1, hero.currentHealth - shot.hurt);
      say('goblin_cost_health_log', _LogKind.enemyDamage,
          n: before - hero.currentHealth);
    }
    if (shot.halvesGuard) {
      m.guardHalved = true;
      say('goblin_cost_guard_log', _LogKind.info);
    }
    if (shot.aimLost > 0 && _tracker && _trackerAim > 0) {
      _trackerAim = max(0, _trackerAim - shot.aimLost);
      say('goblin_cost_aim_log', _LogKind.info, n: shot.aimLost);
    }
    if (shot.selfPoison > 0) {
      final poison =
          min(shot.selfPoison, (hero.currentHealth - 1) ~/ goblinStinkTurns);
      if (poison > 0) {
        hero.statusEffects = applyStatusEffect(
            hero.statusEffects,
            StatusEffect(
                type: StatusEffectType.poison,
                remainingTurns: goblinStinkTurns,
                magnitude: poison));
        say('goblin_cost_poison_log', _LogKind.enemyDamage, n: poison);
      }
    }
    if (shot.foesHealed > 0) {
      say('goblin_cost_foes_log', _LogKind.info, n: shot.foesHealed);
    }
  }
}
