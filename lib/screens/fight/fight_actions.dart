part of '../fight_screen.dart';

/// Actions taken outside the dice: potions, antidotes and spells.
extension _FightActions on _FightScreenState {
  void _usePotion() {
    final session = ref.read(playerSessionProvider);
    if (session.potionCount <= 0 || _over || _foesBusy) return;
    final player = _party.firstWhere((m) => m.isPlayer);
    final lang = ref.read(appLanguageProvider);
    // At full health it would be lost (#1842): kept, and said. A Kindler's
    // fire and a Stitch-Thrust still make use of it.
    if (widget.modifiers.tower &&
        player.currentHealth >= player.maxHealth &&
        !_core.has(Spec.brimmingDraught) &&
        !_core.has(Spec.stitchThrust)) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
            SnackBar(content: Text(trFor(lang, 'potion_full_health'))));
      return;
    }
    ref.read(playerSessionProvider.notifier).consumePotion();
    // The heal rule (heal_rules.dart): the shrine and the ground's rule; a
    // potion never tires.
    final heal =
        _healOf(player, HealSource.potion, _potionHealAmount + _potionBonus);
    _potionUsed = true;
    _fx(VfxStyle.heal, _memberAimKey(player.id),
        text: '+$heal', textKind: VfxTextKind.heal);
    _update(() {
      final spilled = <_LogEntry>[];
      // The weak links (step 3c): the Brimming Draught's spill feeds the
      // fire, the Stitch-Thrust's strikes the foe.
      if (healFeedsFire(
          source: HealSource.potion,
          watchfire: _core.core == ProfessionCore.watchfire,
          brimmingDraught: _core.has(Spec.brimmingDraught))) {
        _core.fire = fireAfterHeal(
            fire: _core.fire,
            healing: heal,
            currentHealth: player.currentHealth,
            maxHealth: player.maxHealth,
            beacon: _core.has(Spec.beacon));
      }
      _stitchThrust(overheal(heal, player.currentHealth, player.maxHealth),
          spilled, lang);
      player.currentHealth = min(player.maxHealth, player.currentHealth + heal);
      _log.add(
        _LogEntry(
          '${trFor(lang, 'drink_potion_prefix')} $heal ${trFor(lang, 'hp_label')}.',
          _LogKind.playerHeal,
        ),
      );
      _log.addAll(spilled);
    });
  }

  /// Cures every active status effect (Poison/Stun/Weaken) off the player —
  /// mirrors [_usePotion]'s plumbing exactly, just against
  /// [PlayerSessionNotifier.consumeAntidote] and [_PartyMember.statusEffects]
  /// instead of health. Allies aren't cured (matches how potions are
  /// player-only too).
  void _useAntidote() {
    final session = ref.read(playerSessionProvider);
    final player = _party.firstWhere((m) => m.isPlayer);
    if (session.antidoteCount <= 0 ||
        _over ||
        _foesBusy ||
        player.statusEffects.isEmpty) {
      return;
    }
    ref.read(playerSessionProvider.notifier).consumeAntidote();
    final lang = ref.read(appLanguageProvider);
    _fx(VfxStyle.splash, _memberAimKey(player.id), element: 'Water');
    _update(() {
      player.statusEffects = [];
      _log.add(
        _LogEntry(trFor(lang, 'drink_antidote_prefix'), _LogKind.playerHeal),
      );
    });
  }

  // --- Spells --------------------------------------------------------------

  /// What [spell] would deal / heal / block if the player cast it right
  /// now -- a Damage spell rides the same total the player's dice hit
  /// with (base, gear, stat scaling, alignment, the spell's element).
  int _spellAmountNow(SpellSpec spell, Map<String, dynamic> items) {
    final player = _party.firstWhere((m) => m.isPlayer);
    final scalingBonus = equipmentScalingBonusFor(
      player.equippedItemIds,
      items,
      strength: player.strength,
      dexterity: player.dexterity,
      constitution: player.constitution,
      intelligence: player.intelligence,
    );
    final alignedBonus =
        alignmentGearBonusFor(player.equippedItemIds, items, _alignmentLabel);
    final casterDamage = player.baseDamage +
        equipmentBonusFor(player.equippedItemIds, items, 'attackDamage') +
        scalingBonus.damageBonus +
        alignedBonus.damageBonus +
        player.gear.attackDamage +
        _elementalDamageBonus(spell.element, player.equippedItemIds, items);
    // The day's sky and the ground's anomaly dampen or feed the spell's
    // element (v1.208, v1.241).
    final raw = spellAmountFor(
      spell,
      intelligence: player.intelligence,
      wisdom: player.wisdom,
      strength: player.strength,
      level: _playerLevel,
      casterDamage: casterDamage,
    );
    // Damage only on a climb with the December fixes (#1828), as their text
    // says and as the simulator plays it; a heal or a block stands.
    final amount =
        widget.modifiers.towerDecFixes && spell.effect != SpellEffectKind.damage
            ? raw
            : _groundDamage(raw, spell.element, byParty: true);
    // A spell sign lifts what spells deal and heal (not their block).
    return spell.effect == SpellEffectKind.damage ||
            spell.effect == SpellEffectKind.heal
        // The Penitents' oath (rules 38): spells hit and heal harder.
        ? (widget.modifiers.towerOath
                ?.spellAmount(_signs.spellAmount(amount)) ??
            _signs.spellAmount(amount))
        : amount;
  }

  /// What [spell] costs the player now: its mana, less a spell sign's
  /// saving (never under 1).
  int _spellCost(SpellSpec spell) {
    // The Penitents' oath (rules 38): the round's first spell is free.
    if (widget.modifiers.towerOath?.spellFree(_oathSpellsThisRound) ?? false) {
      return 0;
    }
    final cost = _baseSpellCost(spell);
    // Two Hands: once a round, a spell of another element than the last
    // costs 1 less.
    final paid = _drawerStarters
        ? drawerTwoHandsCost(cost, spell.element,
            lastElement: _drawerLastElement, used: _drawerHandsUsed)
        : cost;
    // The Penitents' oath (rules 38): a spell costs less mana.
    return widget.modifiers.towerOath?.spellCost(paid) ?? paid;
  }

  /// Whether the player can pay for [spell] now: the pool, or Open Vein's
  /// health for the one mana it is short of.
  bool _canPaySpell(SpellSpec spell) =>
      _oathSpellHealthOk && (_mana >= _spellCost(spell) || _veinPays(spell));

  /// The Penitents' oath (rules 38): no spell that would leave the hero at
  /// its health price or under.
  bool get _oathSpellHealthOk {
    final price = widget.modifiers.towerOath?.spellHealth ?? 0;
    return price == 0 ||
        _party.firstWhere((m) => m.isPlayer).currentHealth > price;
  }

  /// Whether Open Vein pays the last mana of [spell] (drawer_core.dart).
  bool _veinPays(SpellSpec spell) =>
      _drawerStarters &&
      drawerVeinCovers(_mana, _spellCost(spell),
          _party.firstWhere((m) => m.isPlayer).currentHealth,
          used: _drawerVeinUsed);

  /// [spell]'s cost before the Drawer's starters.
  int _baseSpellCost(SpellSpec spell) => max(
      1,
      (_core.core == ProfessionCore.ashWell &&
                  (!_drawer || drawerAshWellDiscount)
              ? ashWellSpellCost(_signs.spellCost(spell.manaCost))
              : _signs.spellCost(spell.manaCost)) -
          (_core.has(Spec.tempestToll) ? _core.mods.spellDiscount : 0));

  /// What a potion heals on top of its own: a perk's and a sign's.
  int get _potionBonus => _perks.potionBonus + _signs.potionBonus;

  /// Casts [spell] right now, like drinking a potion: picks its target(s)
  /// (a sheet when there's a real choice), applies the effect, spends the
  /// mana and persists it. Spells never crit, are never Weakened and
  /// ignore the Armored affix -- the number on the button is what lands.
  Future<void> _castSpell(
    SpellSpec spell,
    Map<String, dynamic> skills,
    Map<String, dynamic> items, {
    String? scrollItemId,
  }) async {
    if (_over || _rolling || _foesBusy || !_started || !_canPaySpell(spell)) {
      return;
    }
    if (scrollItemId != null &&
        !ref
            .read(playerSessionProvider)
            .inventoryItemIds
            .contains(scrollItemId)) {
      return;
    }
    final lang = ref.read(appLanguageProvider);
    final player = _party.firstWhere((m) => m.isPlayer);
    // The Burden-Bearer: a spell from a full Well hits harder
    // (specialisations.dart).
    final fullWell = spell.effect == SpellEffectKind.damage &&
        _core.has(Spec.burdenBearer) &&
        _mana >= _maxMana;
    // Rime's Glacier: block equal to the pool, before it is paid.
    final amount = spell.id == rimeGlacierId
        ? _mana
        : fullWell
            ? (_spellAmountNow(spell, items) * _core.mods.burdenMultiplier)
                .round()
            : _spellAmountNow(spell, items);
    // The Lingering Hex: the spell's status lasts longer (step 3c).
    final rawStatus = spellStatusFor(spell, level: _playerLevel);
    final status = rawStatus != null && _core.has(Spec.lingeringHex)
        ? lingered(rawStatus)
        : rawStatus;

    final enemyTargets = <_EnemyMember>[];
    final memberTargets = <_PartyMember>[];
    switch (spell.target) {
      case SpellTarget.enemy:
        final living = _enemies.where((e) => e.isAlive).toList();
        if (living.isEmpty) return;
        final picked =
            living.length == 1 ? living.first : await _pickEnemy(living, spell);
        if (picked == null) return;
        enemyTargets.add(picked);
      case SpellTarget.allEnemies:
        enemyTargets.addAll(_enemies.where((e) => e.isAlive));
      case SpellTarget.ally:
        final conscious = _party.where((m) => !m.isKnockedOut).toList();
        if (conscious.isEmpty) return;
        final picked = conscious.length == 1
            ? conscious.first
            : await _pickMember(conscious, spell);
        if (picked == null) return;
        memberTargets.add(picked);
      case SpellTarget.party:
        memberTargets.addAll(_party.where((m) => !m.isKnockedOut));
      case SpellTarget.self:
        memberTargets.add(player);
    }
    if (!mounted || _over || _rolling || _foesBusy) return;
    // The target sheet was open while the round turned (the Tower, #1812): a
    // foe fallen meanwhile takes no spell, nor is one cast without its mana.
    if (widget.modifiers.tower &&
        (enemyTargets.any((e) => !e.isAlive) || !_canPaySpell(spell))) {
      return;
    }

    final entries = <_LogEntry>[
      _LogEntry(
        scrollItemId != null
            ? '${trFor(lang, 'read_scroll_prefix')} ${spell.nameFor(lang)}. '
                '${spell.battleMessageFor(lang)}'
            : '${trFor(lang, 'cast_prefix')} ${spell.nameFor(lang)} '
                '(-${_spellCost(spell)} ${trFor(lang, 'mana_label')}). '
                '${spell.battleMessageFor(lang)}',
        _LogKind.mana,
      ),
    ];
    var hitsLanded = 0;
    final spellStyle = styleForSpell(
        vfx: spell.vfx, element: spell.element, effect: spell.effect.name);
    // A dearer spell plays bigger, and more so the more it does.
    double spellPower({int amount = 0, int maxHealth = 0}) => vfxPowerFor(
        manaCost: spell.manaCost, amount: amount, targetMaxHealth: maxHealth);
    final casterKey = _memberAimKey(player.id);
    var spellFx = 0;
    for (final enemy in enemyTargets) {
      final fxDelay = spellFx++ * 120;
      if (spell.effect != SpellEffectKind.damage) {
        _fx(spellStyle, _enemyAimKey(enemy.key),
            source: casterKey,
            element: spell.element,
            delayMs: fxDelay,
            power: spellPower());
      }
      if (spell.effect == SpellEffectKind.damage) {
        final damage = _landHitOnEnemy(
            enemy, amount, spell.element, entries, lang,
            spell: true);
        _fx(spellStyle, _enemyAimKey(enemy.key),
            source: casterKey,
            element: spell.element,
            delayMs: fxDelay,
            text: '-$damage',
            textKind: VfxTextKind.damage,
            power: spellPower(amount: damage, maxHealth: enemy.maxHealth));
        final wasAlive = enemy.isAlive;
        enemy.currentHealth = max(0, enemy.currentHealth - damage);
        _events.hit(FightHitEvent(
          kind: FightHitKind.spell,
          target: _foeTarget(enemy),
          source: _memberTarget(player),
          amount: damage,
          power: spellPower(amount: damage, maxHealth: enemy.maxHealth),
          crit: false,
          skillId: spell.id,
          element: spell.element,
          round: _roundsStarted,
          weatherMod: _sky.modFor(spell.element),
        ));
        // The Tempest Toll: the spell takes back a share as health.
        // (and the Spire-Fallen's full-Well spell; the Whisper Ledger
        // steals a few coins).
        final share =
            (_core.has(Spec.tempestToll) ? _core.mods.tempestShare : 0) +
                (fullWell ? _core.mods.burdenHealShare : 0);
        if (_core.has(Spec.tempestToll) &&
            _core.mods.spellsSteal &&
            damage > 0) {
          _core.gold += ledgerStealGold;
        }
        if (share > 0 && damage > 0) {
          final toll = (damage * share).round();
          if (toll > 0) {
            player.currentHealth =
                min(player.maxHealth, player.currentHealth + toll);
            entries.add(_LogEntry(
                trFor(lang, 'spec_toll_log').replaceAll('{n}', '$toll'),
                _LogKind.playerHeal));
          }
        }
        // A spell is one of the round's blows a Mirror can send back.
        _bestHitThisRound = max(_bestHitThisRound, damage);
        if (damage > 0) {
          hitsLanded++;
          _lastDamagedEnemyKey = enemy.key;
          _lastEnemyDamageTaken = damage;
          if (spell.element != 'None') {
            enemy.elementsHitThisRound.add(spell.element);
            // The Double Kindling: a Fire spell's reaction twice (3c).
            _reactOnHit(enemy, spell.element, damage, entries, lang,
                times: spell.element == 'Fire' && _core.has(Spec.doubleKindling)
                    ? 2
                    : 1);
          }
          _setBurn(
              enemy,
              burnForStrike(
                  faceType: 'Spell',
                  element: spell.element,
                  baseDamage: player.baseDamage,
                  dealt: damage),
              entries,
              lang);
          _stacksOnHit(enemy, spell.element, damage, entries, lang,
              strikerBase: player.baseDamage);
        }
        if (wasAlive && !enemy.isAlive) _lastKillWasCritical = false;
        entries.add(_LogEntry(
          '${enemy.displayName} ${trFor(lang, 'takes_damage_word')} $damage '
          '${trFor(lang, 'damage_word')}.',
          _LogKind.playerDamage,
        ));
      }
      // Rime's Cold Snap and Still Air lay the Drawer's Chill as stacks.
      if (status != null && enemy.isAlive && rimeChillSpell(spell.id)) {
        _fx(styleForStatus(status.type), _enemyAimKey(enemy.key),
            delayMs: fxDelay + 350);
        _rimeChillFoe(enemy, status.magnitude);
      } else if (status != null && enemy.isAlive) {
        _fx(styleForStatus(status.type), _enemyAimKey(enemy.key),
            delayMs: fxDelay + 350);
        enemy.statusEffects = applyStatusEffect(
            enemy.statusEffects, _signs.playerInflicted(status));
        entries.add(_LogEntry(
          _statusInflictedMessage(status, enemy.displayName, lang),
          _LogKind.info,
        ));
      }
      // A spell sign's status, on every enemy the spell reaches.
      _rollSignStatuses(_signs.spellStatuses, enemy, entries, lang);
    }
    for (final member in memberTargets) {
      final fxDelay = spellFx++ * 120;
      final memberKey = _memberAimKey(member.id);
      switch (spell.effect) {
        case SpellEffectKind.heal:
          // The heal rule (heal_rules.dart): the shrine, the ground's
          // rule, and the fatigue, which counts the caster's spells as its
          // heals (not the cleric's: the Watchfire doesn't tire).
          final healing = _healOf(player, HealSource.spell, amount);
          _fx(spellStyle, memberKey,
              element: spell.element,
              delayMs: fxDelay,
              text: '+$healing',
              textKind: VfxTextKind.heal,
              power: spellPower(amount: healing, maxHealth: member.maxHealth));
          // The cleric's Watchfire: a spell's heal past full feeds the
          // fire, as a die's does (profession_cores.dart).
          if (healFeedsFire(
              source: HealSource.spell,
              watchfire: _core.core == ProfessionCore.watchfire)) {
            _core.fire = fireAfterHeal(
                fire: _core.fire,
                healing: healing,
                currentHealth: member.currentHealth,
                maxHealth: member.maxHealth,
                beacon: _core.has(Spec.beacon));
          }
          member.currentHealth =
              min(member.maxHealth, member.currentHealth + healing);
          entries.add(_LogEntry(
            '${member.displayName} ${trFor(lang, 'recovers_word')} $healing '
            '${trFor(lang, 'hp_label')}.',
            _LogKind.playerHeal,
          ));
        case SpellEffectKind.block:
          var block = amount;
          if (_condition == BattlefieldCondition.highGround) {
            block = (block * highGroundBlockMultiplier).round();
          }
          _fx(spellStyle, memberKey,
              element: spell.element,
              delayMs: fxDelay,
              text: '+$block',
              textKind: VfxTextKind.block,
              power: spellPower(amount: block, maxHealth: member.maxHealth));
          _spellBlock[member.id] = (_spellBlock[member.id] ?? 0) + block;
          member.block += block;
          entries.add(_LogEntry(
            '${member.displayName} ${trFor(lang, 'gains_block_word')} $block '
            '${trFor(lang, 'block_word')}.',
            _LogKind.playerBlock,
          ));
        case SpellEffectKind.cleanse:
          _fx(spellStyle, memberKey,
              element: spell.element, delayMs: fxDelay, power: spellPower());
          member.statusEffects = [];
          entries.add(_LogEntry(
            '${member.displayName} ${trFor(lang, 'cleansed_suffix')}',
            _LogKind.playerHeal,
          ));
        case SpellEffectKind.damage:
        case SpellEffectKind.status:
          break;
      }
    }
    _checkChargeBreaks(entries, lang);
    _advanceBossPhases(entries, lang, skills);
    if (hitsLanded > 0) {
      final before = _momentum;
      // The Crows' oath (rules 38): it builds faster.
      _momentum = min(
          _momentumNeeded,
          _momentum +
              hitsLanded * (widget.modifiers.towerOath?.momentumRate ?? 1));
      if (before < _momentumNeeded && _momentum >= _momentumNeeded) {
        entries.add(
            _LogEntry(trFor(lang, 'momentum_ready_message'), _LogKind.info));
        final hero = _party.where((m) => m.isPlayer).firstOrNull;
        if (hero != null) {
          _word(EffectWordKind.momentum, _memberAimKey(hero.id));
        }
      }
    }
    _noteGoalProgress(entries, lang);
    _noteSkittishFlights(entries, lang);
    _feedSignKills(entries, lang);

    if (scrollItemId != null) {
      unawaited(
          ref.read(playerSessionProvider.notifier).consumeItem(scrollItemId));
    } else {
      // The session takes it when the fight ends (v1.713).
      final cost = _spellCost(spell);
      final oathFree =
          widget.modifiers.towerOath?.spellFree(_oathSpellsThisRound) ?? false;
      // The Penitents' oath (rules 38): the spell's health price.
      final price = widget.modifiers.towerOath?.spellHealth ?? 0;
      if (price > 0) {
        player.currentHealth = max(1, player.currentHealth - price);
      }
      _oathSpellsThisRound++;
      if (_mana < cost) {
        // Open Vein: the mana the pool is short of, paid in health.
        _drawerVeinUsed = true;
        player.currentHealth -= drawerVeinHealth;
        _mana = 0;
      } else {
        _mana -= cost;
      }
      _drawerChanged();
      if (_drawerStarters) {
        // Two Hands' own saving, not the oath's (rules 38).
        final base = _baseSpellCost(spell);
        if (!oathFree &&
            drawerTwoHandsCost(base, spell.element,
                    lastElement: _drawerLastElement, used: _drawerHandsUsed) <
                base) {
          _drawerHandsUsed = true;
        }
        _drawerLastElement = spell.element;
      }
      // The Kindler (kindler_core.dart): a spell cast feeds the Watchfire.
      if (_kindler &&
          widget.modifiers.towerKindlerSpells &&
          kindlerSpellKindle > 0) {
        _core.fire =
            kindlerFireAfter(_core.fire, kindlerSpellKindle, player.maxHealth);
        _kindlerTick.value++;
      }
    }
    _update(() {
      _log.addAll(entries);
      _autoAssignTargets();
    });
    practiceNote(PracticeUntil.spellCast);

    if (_enemies.every((e) => !e.isAlive)) {
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      unawaited(_finishFight(won: true));
    }
  }

  Future<_EnemyMember?> _pickEnemy(
      List<_EnemyMember> candidates, SpellSpec spell) {
    final lang = ref.read(appLanguageProvider);
    if (_simple || _colossus != null) {
      // The new pages: the list opens over the die strip (the foes and the
      // hero stay in sight), and a tap on a foe in the scene chooses it.
      return _openStripSheet<_EnemyMember>(
        label: trFor(lang, 'choose_target_title'),
        pickAt: (point) {
          for (final enemy in candidates) {
            final b = FigureAnchors.boxOf(_figureKey(enemy.key));
            if (b != null &&
                rectToOverlay(context, b).inflate(6).contains(point)) {
              return enemy;
            }
          }
          return null;
        },
        builder: (c, close) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                '${spell.nameFor(lang)} · ${trFor(lang, 'choose_target_title')}',
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            for (final enemy in candidates)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                minTileHeight: 48,
                leading: EnemyPixelIcon(enemy.enemyId, size: IconSize.s32),
                title: Text(enemy.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, color: Colors.white)),
                trailing: Text('${enemy.currentHealth} / ${enemy.maxHealth}',
                    style:
                        const TextStyle(fontSize: 13, color: Colors.white70)),
                onTap: () => close(enemy),
              ),
          ],
        ),
      );
    }
    return showInkSheet<_EnemyMember>(
      context: context,
      scrollControlled: false,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${spell.nameFor(lang)} · ${trFor(lang, 'choose_target_title')}',
              style: Theme.of(sheetContext).textTheme.titleMedium,
            ),
            for (final enemy in candidates)
              ListTile(
                leading: EnemyPixelIcon(enemy.enemyId, size: IconSize.s32),
                title: Text(enemy.displayName),
                subtitle: Text(
                    '${trFor(lang, 'hp_label')} ${enemy.currentHealth} / ${enemy.maxHealth}'),
                onTap: () => Navigator.of(sheetContext).pop(enemy),
              ),
          ],
        ),
      ),
    );
  }

  Future<_PartyMember?> _pickMember(
      List<_PartyMember> candidates, SpellSpec spell) {
    final lang = ref.read(appLanguageProvider);
    if (_simple || _colossus != null) {
      return _openStripSheet<_PartyMember>(
        label: trFor(lang, 'choose_target_title'),
        builder: (c, close) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                '${spell.nameFor(lang)} · ${trFor(lang, 'choose_target_title')}',
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            for (final member in candidates)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                minTileHeight: 48,
                leading: HeadAvatar(
                  id: member.isPlayer ? 'hero' : member.id,
                  name: member.displayName,
                  accent: _accentFor(member),
                  size: 32,
                ),
                title: Text(member.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, color: Colors.white)),
                trailing: Text('${member.currentHealth} / ${member.maxHealth}',
                    style:
                        const TextStyle(fontSize: 13, color: Colors.white70)),
                onTap: () => close(member),
              ),
          ],
        ),
      );
    }
    return showInkSheet<_PartyMember>(
      context: context,
      scrollControlled: false,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${spell.nameFor(lang)} · ${trFor(lang, 'choose_target_title')}',
              style: Theme.of(sheetContext).textTheme.titleMedium,
            ),
            for (final member in candidates)
              ListTile(
                leading: HeadAvatar(
                  id: member.isPlayer ? 'hero' : member.id,
                  name: member.displayName,
                  accent: _accentFor(member),
                  size: 32,
                ),
                title: Text(member.displayName),
                subtitle: Text(
                    '${trFor(lang, 'hp_label')} ${member.currentHealth} / ${member.maxHealth}'),
                onTap: () => Navigator.of(sheetContext).pop(member),
              ),
          ],
        ),
      ),
    );
  }
}
