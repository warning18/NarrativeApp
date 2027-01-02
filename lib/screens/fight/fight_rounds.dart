part of '../fight_screen.dart';

/// Rolling and confirming the party's dice and the party's round (the
/// enemies' turn: fight_enemy_turn.dart; the signs: fight_sign_rounds.dart).
extension _FightRounds on _FightScreenState {
  /// What the Tower's sky (rules 29) makes of a strike or a heal, after the
  /// log's own words for the face: ' (Dusty air: 66)'; '' when it changes
  /// nothing.
  String _skyNote(PlayerActionResult result, AppLanguage lang) {
    final strikes = result.damageDealt > 0;
    final plain = strikes ? result.damageDealt : result.healingDone;
    final said =
        strikes ? _sky.strike(plain) : (plain * _sky.healFactor).round();
    return said == plain ? '' : ' (${_skyName(lang)}$said)';
  }

  /// The sky's name and its colon in the log; on the Tower's pairs the French
  /// one has its no-break space.
  String _skyName(AppLanguage lang) =>
      '${trFor(lang, 'weather_${_sky.kind.name}')}'
      '${_sky.pair != null && lang == AppLanguage.fr ? '\u00a0' : ''}: ';

  /// What [raw] healing from [actor]'s [face] heals this round: the heal
  /// rule (heal_rules.dart), the same as the simulator's. [count] false:
  /// the round's preview, which counts no heal (fight_dice_rules.dart).
  int _healDealt(_PartyMember actor, DiceFaceResult face, int raw,
          {bool count = true}) =>
      _healOf(actor, HealSource.face, raw,
          count: count,
          noHealFaces: actor.isPlayer &&
              face.type == 'Heal' &&
              _core.has(Spec.briarGuard) &&
              _core.mods.noHealFaces);

  /// What [raw] healing from [source], given by [actor], heals this round
  /// (heal_rules.dart): the shrine, the ground's rule, and the fatigue
  /// ([count] false: not counted), never the cleric's.
  int _healOf(_PartyMember actor, HealSource source, int raw,
          {bool count = true, bool noHealFaces = false}) =>
      healDealt(
        source: source,
        // The Healing Machine lends every heal of the hero's (rules 40).
        raw: raw > 0 && actor.isPlayer && source != HealSource.potion
            ? raw + (_people?.machine?.healLent ?? 0)
            : raw,
        noHealFaces: noHealFaces,
        sky: _sky.healFactor,
        shrine: _condition == BattlefieldCondition.shrine,
        watchfire: actor.isPlayer && _core.core == ProfessionCore.watchfire,
        roundRule: (amount) => _length.rule.heal(amount, _roundsStarted),
        fatigue: (amount) => _length.tire(actor.id, amount, count: count),
      );

  /// Milliseconds between one party member's effect and the next, so a
  /// round of dice reads as a sequence rather than one flash. The Tower plays
  /// each action alone (v2.10.184: the effect flies figure to figure, the
  /// number pops, a beat).
  int get _fxStagger => _hpLag
      ? _foeTime(playerActMs).inMilliseconds
      : (160 * PaceNow.action).round();

  /// The Drawer's core (drawer_core.dart): [face], just landed on the
  /// player's die, pours its mana into the pool at once (what passes the
  /// top is lost, as at a confirm; Tempest will read it). A face that is
  /// not Mana pours nothing, and the confirm adds the whole of what it
  /// gives.
  void _drawerPourFace(_PartyMember actor, DiceFaceResult face) {
    if (face.type != 'Mana') {
      _drawerPoured = 0;
      return;
    }
    // As the face will resolve, the wisdom's bonus with it (no critical
    // yet: that is rolled at confirm, and adds then).
    final mana = drawerPourOf(
        _signedValue(actor, face).value, wisdomManaBonusFor(actor.wisdom));
    _drawerPoured = mana;
    final pour = drawerPour(_mana, mana, _maxMana);
    _mana = pour.pool;
    _drawerOverflow += pour.overflow;
    // Brimming Hand: once a round, a pour that leaves the pool 1 or 2 short
    // of full fills it.
    if (_drawerStarters && mana > 0) {
      final brim = drawerBrimOf(_mana, _maxMana, used: _drawerBrimmed);
      if (brim > 0) {
        _mana += brim;
        _drawerBrimmed = true;
      }
    }
    _rimeAfterPour(pour.overflow);
    _drawerChanged();
  }

  /// The Carver's core (carver_core.dart): [face], just landed on the
  /// player's die, carves 1 Fury if it strikes (an Attack face, or a Skill
  /// face that deals damage); at the top, the notch is the round's
  /// overflow. The confirm adds no Fury for the hit.
  void _carverCarveFace(DiceFaceResult face, Map<String, dynamic> skills) {
    final skill = face.type == 'Skill'
        ? skills[face.linkedSkillID.isEmpty
            ? 'heavy_attack'
            : face.linkedSkillID] as Map<String, dynamic>?
        : null;
    if (!carverFaceStrikes(face.type, skill)) return;
    final cut = carverCarve(_core.fury);
    _carverOverflow += cut.overflow;
    _carverChanged();
    if (cut.fury == _core.fury) return;
    _core.fury = cut.fury;
    if (_core.fury == furyMax) {
      _log.add(_LogEntry(trFor(ref.read(appLanguageProvider), 'fury_full_log'),
          _LogKind.info));
    }
  }

  /// Tells the Fury bar that Fury, the overflow or an art moved.
  void _carverChanged() {
    if (_carver) _carverTick.value++;
  }

  /// The Kindler (kindler_core.dart): [face], just landed on the player's
  /// die, kindles the Watchfire if it is a kindling face; Ember Ward: once a
  /// round, a Defend face [rolledAway] kindles too.
  void _kindlerOnFace(
      _PartyMember actor, DiceFaceResult face, Map<String, dynamic> skills,
      {bool rolledAway = false}) {
    final skill = face.type == 'Skill'
        ? skills[face.linkedSkillID] as Map<String, dynamic>?
        : null;
    final kindles = !rolledAway && kindlerFaceKindles(face.type, skill);
    final ward = rolledAway &&
        face.type == 'Defend' &&
        !_kindlerWardUsed &&
        kindlerStarter('ward');
    if (!kindles && !ward) return;
    if (ward) _kindlerWardUsed = true;
    _core.fire = kindlerFireAfter(_core.fire, kindlerKindle, actor.maxHealth);
    _kindlerTick.value++;
  }

  /// The Tracker's warning: at the top of the Aim, whether the Trail's next
  /// face (the one the ranger sees ahead) strikes, so a reroll would scatter
  /// the Aim.
  bool _trackerNextScatters() {
    if (!_tracker || !trackerShotReady(_trackerAim)) return false;
    final index = _core.aheadIndex;
    final hero = _party.where((m) => m.isPlayer);
    if (index == null || hero.isEmpty) return false;
    if (index < 0 || index >= hero.first.dieFaces.length) return false;
    // As it will land: a Curse, a Silence and an Echo counted (#1842).
    final face = _playedFor(hero.first, _faceAhead(hero.first, index));
    final skills =
        ref.read(localizedDbProvider(skillsSchema)).value ?? const {};
    final skill = face.type == 'Skill'
        ? skills[face.linkedSkillID.isEmpty
            ? 'heavy_attack'
            : face.linkedSkillID] as Map<String, dynamic>?
        : null;
    return carverFaceStrikes(face.type, skill);
  }

  /// The face the Trail shows ahead on [actor]'s die, face [index]: in the
  /// Tower as it lands under this round's tampering, in the story as printed.
  DiceFaceResult _faceAhead(_PartyMember actor, int index) {
    final printed = faceFromJson(actor.dieFaces[index], index);
    return widget.modifiers.tower ? _landedFace(actor, printed) : printed;
  }

  /// [face], just landed on [actor]'s die, as the calling's meter counts it:
  /// an Echo as the face it copies (#1842), on a climb begun since; a climb
  /// begun before keeps the type printed on it.
  DiceFaceResult _meterFace(_PartyMember actor, DiceFaceResult face) =>
      widget.modifiers.towerDecFixes ? _playedFor(actor, face) : face;

  /// Whether the hero's face on the table is a Called Shot: a full Aim and a
  /// face that deals damage, as Confirm plays it (_applyHeroCore).
  bool _trackerShotOnTable() {
    if (!_tracker || !trackerShotReady(_trackerAim) || _rolling) return false;
    final hero = _actingParty.where((m) => m.isPlayer).firstOrNull;
    if (hero == null || !_currentFaces.containsKey(hero.id)) return false;
    final preview = _previewRoll(
        ref.read(localizedDbProvider(skillsSchema)).value ?? const {},
        ref.read(localizedDbProvider(itemsSchema)).value ?? const {},
        ref.read(appLanguageProvider))[hero.id];
    return (preview?.result.damageDealt ?? 0) > 0;
  }

  /// The Tracker (tracker_core.dart): [face], just landed on the player's
  /// die, carves 1 Aim if it strikes (past the top the Aim scatters);
  /// Steady Breath: once a round, a face that does not strike carves 1 too.
  void _trackerOnFace(DiceFaceResult face, Map<String, dynamic> skills) {
    if (face.type == 'Empty') return;
    final skill = face.type == 'Skill'
        ? skills[face.linkedSkillID.isEmpty
            ? 'heavy_attack'
            : face.linkedSkillID] as Map<String, dynamic>?
        : null;
    if (carverFaceStrikes(face.type, skill)) {
      final patience = trackerStarter('patience') && !_trackerPatienceUsed;
      final cut = trackerCarve(_trackerAim, patience: patience);
      if (cut.scattered && patience) _trackerPatienceUsed = true;
      _trackerAim = cut.aim;
    } else if (!_trackerBreathUsed &&
        trackerStarter('breath') &&
        _trackerAim < trackerAimTop) {
      _trackerBreathUsed = true;
      _trackerAim++;
    } else {
      return;
    }
    _trackerTick.value++;
  }

  /// The Inker (inker_core.dart): [face], just landed on the player's
  /// die, carves 1 Edge if it strikes; Quick Hands: once a round, a face
  /// [rolledAway] that does not strike carves 1 too.
  void _inkerOnFace(DiceFaceResult face, Map<String, dynamic> skills,
      {bool rolledAway = false}) {
    final skill = face.type == 'Skill'
        ? skills[face.linkedSkillID.isEmpty
            ? 'heavy_attack'
            : face.linkedSkillID] as Map<String, dynamic>?
        : null;
    final strikes = carverFaceStrikes(face.type, skill);
    if (strikes && !rolledAway) {
      _inkerEdge = inkerCarve(_inkerEdge);
    } else if (!strikes &&
        rolledAway &&
        !_inkerQuickUsed &&
        inkerStarter('quick') &&
        face.type != 'Empty') {
      _inkerQuickUsed = true;
      _inkerEdge = inkerCarve(_inkerEdge);
    } else {
      return;
    }
    _inkerTick.value++;
  }

  /// [face] landed on [actor]'s die: the player's calling is paid for it
  /// (its mana, fire, Aim, Edge or Fury), whether a roll, a nudge or a Hex
  /// put it there.
  void _faceLanded(
      _PartyMember actor, DiceFaceResult face, Map<String, dynamic> skills) {
    if (!actor.isPlayer) return;
    // The troll's face turns the sky as it lands (rules 39).
    _peopleLanded(actor, face);
    face = _meterFace(actor, face);
    if (_drawer) _drawerPourFace(actor, face);
    if (_kindler) _kindlerOnFace(actor, face, skills);
    if (_tracker) _trackerOnFace(face, skills);
    if (_inker) _inkerOnFace(face, skills);
    if (_carver) _carverCarveFace(face, skills);
  }

  /// Set Your Feet (a Carver starter): once a round, a Defend face the
  /// player rolls away keeps its block in the armour meter, as if it had
  /// stood ([face] was showing before the reroll).
  void _carverFeet(_PartyMember actor, DiceFaceResult face) {
    if (_carverFeetUsed ||
        face.type != 'Defend' ||
        !_armourMeterOn ||
        !_carverFeetOn) {
      return;
    }
    final block = _signedValue(actor, face, keep: true).value;
    if (block <= 0) return;
    _carverFeetUsed = true;
    actor.armourMeter = armourMeterRaised(
        actor.armourMeter, block, actor.maxHealth,
        cap: _meterCapOf(actor));
  }

  /// Whether Blood Price can carve the last notch now (carver_core.dart).
  bool _carverCanPayPrice() {
    if (!_carverPriceOn || _over || _foeTurn || _foesBusy) {
      return false;
    }
    final player = _party.firstWhere((m) => m.isPlayer);
    return carverPriceCovers(_core.fury, player.currentHealth, player.maxHealth,
        used: _carverPriceUsed);
  }

  /// Blood Price: Pain's cost in health for the last notch, once a round.
  void _carverPayPrice() {
    if (!_carverCanPayPrice()) return;
    final player = _party.firstWhere((m) => m.isPlayer);
    _update(() {
      _carverPriceUsed = true;
      player.currentHealth -= carverPriceCost(player.maxHealth);
      _core.fury = furyMax;
      _log.add(_LogEntry(trFor(ref.read(appLanguageProvider), 'fury_full_log'),
          _LogKind.info));
    });
    _carverChanged();
  }

  /// Bastion's art named [art] (carver_bastion.dart), if it is one.
  BastionSkill? _bastionArt(String art) => switch (art) {
        'brace' => BastionSkill.brace,
        'shoulderIn' => BastionSkill.shoulderIn,
        'ram' => BastionSkill.ram,
        _ => null,
      };

  int _bastionArtCost(BastionSkill art) => switch (art) {
        BastionSkill.brace => bastionBraceCost,
        BastionSkill.shoulderIn => bastionShoulderCost,
        _ => bastionRamCost,
      };

  /// Whether the player may use Bastion's [art] now: in the kit, not used
  /// this round, the Fury to pay it, between rolls.
  bool _bastionCanUseArt(String art) {
    final skill = _bastionArt(art);
    if (skill == null ||
        !_carver ||
        !_bastionKit.contains(skill) ||
        _bastionArtsUsed.contains(skill) ||
        _over ||
        _foeTurn ||
        _foesBusy ||
        _rolling) {
      return false;
    }
    if (skill == BastionSkill.brace && !_armourMeterOn) return false;
    if (_bastionArtDudKey(art) != null) return false;
    return _core.fury >= _bastionArtCost(skill);
  }

  /// Why Bastion's [art] would do nothing now (carver_bastion.dart's
  /// bastionArtDud), a string key for the dimmed chip; null otherwise.
  String? _bastionArtDudKey(String art) {
    final skill = _bastionArt(art);
    final player = _party.where((m) => m.isPlayer).firstOrNull;
    if (skill == null || player == null) return null;
    return bastionArtDud(skill,
        meter: player.armourMeter,
        cap: _meterCapOf(player),
        rolled: _awaitingDecision || _landing);
  }

  /// Uses Bastion's [art]: Brace raises the meter now; Shoulder In and Ram
  /// wait for the round's strike (a round with no strike wastes them).
  void _bastionUseArt(String art) {
    if (!_bastionCanUseArt(art)) return;
    final skill = _bastionArt(art)!;
    final player = _party.firstWhere((m) => m.isPlayer);
    _update(() {
      _bastionArtsUsed.add(skill);
      _core.fury -= _bastionArtCost(skill);
      switch (skill) {
        case BastionSkill.brace:
          _addArmourMeter(player, bastionBraceMeter);
        case BastionSkill.shoulderIn:
          _bastionShoulder = bastionShoulderBonus(player.armourMeter);
        default:
          _bastionRam = true;
      }
    });
    _carverChanged();
  }

  /// Rolls a die for every acting party member at once — one face per
  /// member, shown side by side — instead of each combatant taking a
  /// separate sequential turn. The first roll of a round just shows its
  /// results and waits for a keep/reroll decision (see [_confirmRoll]); the
  /// 3rd roll is forced — there's no more choice left, so it locks in and
  /// resolves automatically after a beat. In the Tower and the Descent it
  /// waits for Confirm too, as its line says: a nudge, an aim, a spell or a
  /// potion may still come first (the December players).
  Future<void> _rollDice(
    Map<String, dynamic> diceDb,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
  ) async {
    if (_over ||
        _rolling ||
        _settlingRound ||
        _foeTurn ||
        _foePhase ||
        _landing ||
        _rollCount >= _rollCap) {
      // No hand starts while the foes throw or strike (a tap on their tray
      // still lands their dice, fight_foe_dice.dart).
      return;
    }
    // The first roll commits the fight (FightScreen.onFirstRoll).
    _commitFight(items);
    final acting = _actingParty;
    // The locks kept through this roll are frozen for the round.
    _dieLocks.rolled();

    final rolled = <String, DiceFaceResult>{};
    final isReroll = _rollCount > 0;
    for (final actor in acting) {
      // A die kept (locked) through a reroll shows its current face again.
      if (isReroll && _lockedActorIds.contains(actor.id)) {
        final kept = _currentFaces[actor.id];
        if (kept != null) rolled[actor.id] = kept;
        continue;
      }
      // The die as smithed at the Hammersmith (see _ensurePartyBuilt).
      final faces = actor.dieFaces;
      if (faces.isEmpty) continue;
      // The ranger's Trail draws the die as a deck (profession_cores.dart).
      final face = actor.isPlayer && _core.core == ProfessionCore.trail
          ? _trailFace(faces)
          : actor.isPlayer && _practiceLeft.isNotEmpty
              ? _practiceFace(faces)
              : rollDie(faces, _random);
      rolled[actor.id] = _landedFace(actor, face);
    }
    if (rolled.isEmpty) return;
    // The practice fight's coach hears it (practice_fight.dart).
    practiceNote(isReroll ? PracticeUntil.rerolled : PracticeUntil.rolled);

    _update(() {
      _rolling = true;
      _rollingTo = rolled;
    });
    if (_quick) {
      _rollController.value = 1;
    } else {
      // Reduced motion: a short drop and a settle, no bounce.
      _rollController.duration = _still
          ? const Duration(milliseconds: diceDropReducedMs)
          : PaceNow.animTime(
              diceTimeFor(diceThrowBase, ref.read(diceSpeedProvider)));
      // A tap on the board lands them at once (_landDiceNow): the throw's
      // future is then left to be forgotten, the dice already at rest.
      final landNow = _landNow = Completer<void>();
      await Future.any<void>([
        _rollController.forward(from: 0),
        landNow.future,
      ]);
      _landNow = null;
    }
    if (!mounted) return;

    final rollNumber = _rollCount + 1;
    final forced = rollNumber >= _rollCap;
    final hexed = widget.modifiers.towerDecFixes &&
        _hexPending &&
        rollNumber == 1 &&
        !forced;
    _update(() {
      _rolling = false;
      _landing = true;
      _rollingTo = const {};
      _rollCount = rollNumber;
      // Ember Ward (the Kindler): a Defend face rolled away.
      if (_kindler && isReroll) {
        for (final actor in acting) {
          final before = _currentFaces[actor.id];
          if (!actor.isPlayer || before == null) continue;
          if (_lockedActorIds.contains(actor.id)) continue;
          _kindlerOnFace(actor, _meterFace(actor, before), skills,
              rolledAway: true);
        }
      }
      // Quick Hands (the Inker): a face rolled away that does not strike.
      if (_inker && isReroll) {
        for (final actor in acting) {
          final before = _currentFaces[actor.id];
          if (!actor.isPlayer || before == null) continue;
          if (_lockedActorIds.contains(actor.id)) continue;
          _inkerOnFace(_meterFace(actor, before), skills, rolledAway: true);
        }
      }
      // Set Your Feet: a Defend face rolled away keeps its block.
      if (_carver && isReroll) {
        for (final actor in acting) {
          final before = _currentFaces[actor.id];
          if (!actor.isPlayer || before == null) continue;
          if (_lockedActorIds.contains(actor.id)) continue;
          _carverFeet(actor, before);
        }
      }
      _currentFaces
        ..clear()
        ..addAll(rolled);
      // The calling's meter, as each face lands (a kept die once). A die a
      // Hex will turn waits for the face it ends on.
      if (!hexed) {
        for (final actor in acting) {
          final face = rolled[actor.id];
          if (face == null) continue;
          if (isReroll && _lockedActorIds.contains(actor.id)) continue;
          _faceLanded(actor, face, skills);
        }
      }
      if (_core.broadsideFired) {
        _core.broadsideFired = false;
        _log.add(_LogEntry(
            trFor(ref.read(appLanguageProvider), 'spec_broadside_log'),
            _LogKind.info));
      }
      // A Steady face that just landed stays put (see face_keywords.dart).
      _noteSteadyFaces(
          rolled.keys.where((id) => !_lockedActorIds.contains(id)).toList());
      _awaitingDecision = false;
    });
    // The dice rest with their faces up for a beat before they can be
    // tapped (scaled by the dice speed; none with reduced motion or a
    // quick resolve).
    if (!_quick && !_still) {
      await Future.delayed(PaceNow.actionTime(
          diceTimeFor(diceLandBase, ref.read(diceSpeedProvider))));
      if (!mounted) return;
    }
    _update(() {
      _landing = false;
      _awaitingDecision = !forced || widget.modifiers.tower;
      _autoAssignTargets();
    });
    // A Hex laid last round takes the best die of this first roll.
    if (rollNumber == 1 && !forced) {
      _springHex(skills, items);
      if (hexed) {
        _update(() {
          for (final actor in acting) {
            final face = _currentFaces[actor.id];
            if (face != null) _faceLanded(actor, face, skills);
          }
        });
      }
    }

    if (forced && !widget.modifiers.tower) {
      // No choice left — give the player a beat to see the 3rd faces land
      // before they resolve on their own.
      await Future.delayed(PaceNow.actionTime(diceTimeFor(
          const Duration(milliseconds: 700), ref.read(diceSpeedProvider))));
      if (!mounted) return;
      await _confirmRoll(skills, items);
    }
  }

  /// A tap on the board while the dice tumble: they land now (the face reads
  /// and the rest follow as after a full throw).
  void _landDiceNow() {
    final landNow = _landNow;
    if (!_rolling || landNow == null || landNow.isCompleted) return;
    _rollController.value = 1;
    landNow.complete();
  }

  /// Aims every acting member whose played face strikes (see
  /// [_strikerIds]) at the first living enemy unless they already picked
  /// one still standing -- a roll is never blocked on a pick; the enemy
  /// column is where a pick is changed. Also keeps [_selectedActorId] on a
  /// member who has something to aim.
  void _autoAssignTargets() {
    if (_enemies.length <= 1) return;
    final strikers = _strikerIds();
    for (final actor in _actingParty) {
      if (!strikers.contains(actor.id)) {
        _selectedTargets.remove(actor.id);
        continue;
      }
      if (_companionsAutoAim && !actor.isPlayer) {
        final focus = _focusTargetFor();
        if (focus != null) _selectedTargets[actor.id] = focus.key;
        continue;
      }
      final current = _selectedTargets[actor.id];
      final picked = current == null ? null : _enemyByKey(current);
      if (picked != null && picked.isAlive) continue;
      final fallback = _firstLivingEnemy();
      if (fallback != null) _selectedTargets[actor.id] = fallback.key;
    }
    final selected = _selectedActorId;
    if (selected == null ||
        !_selectedTargets.containsKey(selected) ||
        (_companionsAutoAim && selected != 'player')) {
      _selectedActorId = _selectedTargets.containsKey('player')
          ? 'player'
          : _companionsAutoAim || _selectedTargets.isEmpty
              ? null
              : _selectedTargets.keys.first;
    }
  }

  /// Where an auto-aiming companion strikes (see
  /// [companionAutoTargetProvider]): the enemy the player is aiming at, so
  /// the party focuses fire, else the living enemy closest to going down.
  _EnemyMember? _focusTargetFor() {
    final playerPick = _selectedTargets['player'];
    final picked = playerPick == null ? null : _enemyByKey(playerPick);
    if (picked != null && picked.isAlive) return picked;
    _EnemyMember? weakest;
    for (final enemy in _enemies) {
      if (!enemy.isAlive) continue;
      if (weakest == null || enemy.currentHealth < weakest.currentHealth) {
        weakest = enemy;
      }
    }
    return weakest;
  }

  /// True once every acting member whose played face strikes has picked a
  /// target — always true for a solo fight (nothing to pick), used to gate
  /// the Confirm button when `_enemies.length > 1` so a roll can never
  /// resolve against an unset target.
  bool get _allTargetsPicked {
    if (_enemies.length <= 1) return true;
    return _strikerIds().every(_selectedTargets.containsKey);
  }

  /// Locks in every acting member's currently-shown rolled face and applies
  /// all of their effects together, whether by tapping Confirm or the 3rd
  /// roll forcing it — then, once at least one enemy still stands, hands
  /// the turn straight to them (there's no more per-member turn order to
  /// advance through).
  Future<void> _confirmRoll(
      Map<String, dynamic> skills, Map<String, dynamic> items) async {
    if (_currentFaces.isEmpty || _over) return;
    practiceNote(PracticeUntil.confirmed);
    final lang = ref.read(appLanguageProvider);

    // Safety-net backfill for the forced-3rd-roll path (no player input is
    // possible there) -- picks the first living enemy so a roll can never
    // silently miss for lack of a target.
    if (_enemies.length > 1) {
      for (final id in _strikerIds()) {
        if (_selectedTargets.containsKey(id)) continue;
        final fallback = _firstLivingEnemy() ?? _enemies.first;
        _selectedTargets[id] = fallback.key;
      }
    }

    for (final enemy in _enemies) {
      enemy.elementsHitThisRound = {};
    }
    // Every health bar as it stood before this round's actions: held there
    // until the last number has popped (the Tower).
    final hpBefore = _hpSnapshot();
    final hpSteps = <({int atMs, Map<String, int> shown})>[];
    // Only a Defend face played this round arms the guard signs.
    _signGuardArmed = false;

    final newEntries = <_LogEntry>[];
    var fxIndex = 0;
    String? lastCritActorId;
    String? lastDamagedEnemyKey;
    var lastEnemyDamage = 0;
    var hitsLanded = 0;
    var bonusRollsNext = 0;
    var manaGained = 0;
    // Taunt (v1.162): the member who kept the biggest Defend face this round
    // draws the enemies' attacks in a party fight (see _takeEnemyTurn).
    String? guardianId;
    var guardianBlock = 0;
    // The faces as played (an Echo copies the one before it), each resolved
    // with its own critical roll in party order, then what they add up to
    // (see party_combos.dart).
    final played = _playedFaces();
    // The people skill (rules 39): its side or version, its rule played.
    final peopleCast = _peopleCastPlayed(played, newEntries, lang);
    final surgeTo = _surgeRecipient(played);
    final results = <String, PlayerActionResult>{};
    for (final actor in _actingParty) {
      final face = played[actor.id];
      if (face == null) continue;
      final isStrike = face.type == 'Attack' || face.type == 'Skill';
      results[actor.id] = _resolveFor(actor, face, skills, items, lang,
          surge: isStrike && actor.id == surgeTo, rollCritical: true);
    }
    _applyHeroCore(played, results, skills, items, lang, newEntries);
    // A human's promise armed meets the hero's face (rules 39).
    final peopleVow = _peopleVow(results, newEntries, lang);
    final combos = partyCombosFor([for (final r in results.values) _roleOf(r)]);
    for (final actor in _actingParty) {
      final face = played[actor.id];
      final result = results[actor.id];
      if (face == null || result == null) continue;

      final availableSkills = _skillsForFace(actor, face, skills);
      // The Lantern Vanguard's heavy blow is Fire (specialisations.dart).
      final element =
          actor.isPlayer && _core.heavy && _core.has(Spec.lanternVanguard)
              ? vanguardElement
              : _elementFor(face, availableSkills);
      final isStrike = face.type == 'Attack' || face.type == 'Skill';
      // A Water or Ice skill puts its player's own burn out.
      if (face.type == 'Skill') {
        actor.statusEffects = selfDouse(actor.statusEffects, element);
      }
      final extras = result.extras;
      final pierce = face.hasKeyword(FaceKeyword.pierce) ||
          extras.pierces ||
          (actor.isPlayer && _core.piercing) ||
          // The ranger troll's readied shot ignores guard (rules 39).
          // Not the face that readies it (the simulator's takeReadied).
          (actor.isPlayer &&
              (_people?.readiedNow ?? false) &&
              result.damageDealt > 0);
      final fxDelay = fxIndex++ * _fxStagger +
          (_hpLag ? _foeTime(playerActGlowMs).inMilliseconds : 0);
      var dealt = 0;
      var drainedFx = 0;
      // Momentum: the built-up hits cash in as a guaranteed critical on
      // the strike the player picked (see _surgeRecipient), and the
      // counter starts over from it.
      final surge = isStrike && actor.id == surgeTo;
      if (surge) {
        _momentum = 0;
        _surgeActorId = null;
      }
      final healing = _healDealt(actor, face, result.healingDone);
      // A heal mends the member it is aimed at (heal_target.dart): by
      // default the most wounded one standing. What heals past full counts
      // on them.
      final healed = healing > 0 && _roleOf(result) == FaceRole.heal
          ? _healTargetFor(actor)
          : actor;
      final watchfire =
          actor.isPlayer && _core.core == ProfessionCore.watchfire;
      if (watchfire && healing > 0) {
        _watchfireOnHeal(actor, healing, newEntries, lang, healed: healed);
      }
      final kind = result.damageDealt > 0
          ? _LogKind.playerDamage
          : healing > 0
              ? _LogKind.playerHeal
              : result.blockAmount > 0
                  ? _LogKind.playerBlock
                  : result.manaGained > 0
                      ? _LogKind.mana
                      : _LogKind.info;

      if (result.isCritical) lastCritActorId = actor.id;
      // Any member's Mana face feeds the one shared pool.
      // A Drawer's face poured as it landed: only the rest is added now.
      if (result.manaGained > 0) {
        manaGained += _drawer && actor.isPlayer
            ? drawerManaAtConfirm(result.manaGained, _drawerPoured)
            : result.manaGained;
      }
      // The armour meter: a share of a Mana face's mana wards its roller.
      if (_armourMeterOn && result.manaGained > 0) {
        _addArmourMeter(actor, armourMeterFromMana(result.manaGained));
      }
      // A mend sign turns the player's healing past full into block (worked
      // out before the heal lands).
      final signShield = actor.isPlayer && face.type == 'Heal'
          ? _signs.shieldFromOverheal(
              healing: healing,
              currentHealth: healed.currentHealth,
              maxHealth: healed.maxHealth)
          : 0;
      // The Stitch-Thrust: healing past full strikes the foe (step 3c).
      if (actor.isPlayer && healing > 0) {
        _stitchThrust(overheal(healing, healed.currentHealth, healed.maxHealth),
            newEntries, lang);
      }
      healed.currentHealth =
          min(healed.maxHealth, healed.currentHealth + healing);
      // The armour meter: a share of each heal raises it too.
      if (_armourMeterOn) {
        _addArmourMeter(healed, armourMeterFromHeal(healing));
      }
      if (healed != actor) {
        _fx(VfxStyle.heal, _memberAimKey(healed.id),
            delayMs: fxDelay, text: '+$healing', textKind: VfxTextKind.heal);
        newEntries.add(_LogEntry(
            trFor(lang, 'heal_target_log')
                .replaceAll('{name}', actor.displayName)
                .replaceAll('{target}', healed.displayName)
                .replaceAll('{n}', '$healing'),
            _LogKind.playerHeal));
      }
      if (!extras.isNone) {
        bonusRollsNext +=
            _applySkillExtrasOnCaster(actor, healing, extras, newEntries, lang);
      }
      // A Shelter passes part of every Heal to the rest of the party.
      if (combos.contains(PartyCombo.shelter) &&
          _roleOf(result) == FaceRole.heal &&
          healing > 0) {
        _shelterFrom(actor, healed, healing, newEntries, lang);
      }
      final braced = result.blockAmount > 0 && _isTelegraphedTarget(actor);
      var block = braced
          ? result.blockAmount * _telegraphBraceMultiplier
          : result.blockAmount;
      if (_condition == BattlefieldCondition.highGround && block > 0) {
        block = (block * highGroundBlockMultiplier).round();
      }
      // The hammer's backfire halves the next guard (rules 40).
      if (actor.isPlayer) block = _people?.machine?.guardOf(block) ?? block;
      // By day the troll's guard blocks more (rules 39).
      if (actor.isPlayer && face.type == 'Defend' && block > 0) {
        block += _people?.dayGuardNow ?? 0;
      }
      // The cleric's kept promise grows the guard (rules 39).
      if (actor.isPlayer) block += _people?.takeVowGuard() ?? 0;
      // A spell's block this round (Mana Ward, War Shout) stacks under the
      // face's own -- see [_spellBlock].
      // A parry (v1.214): the Defend face met an enemy's coming blow
      // instead of guarding its roller.
      _EnemyMember? parryEnemy;
      if (face.type == 'Defend' && block > 0) {
        final parryKey = _parryTargets[actor.id];
        final candidate = parryKey == null ? null : _enemyByKey(parryKey);
        if (candidate != null && _canParryEnemy(candidate)) {
          parryEnemy = candidate;
        }
      }
      // With the armour meter, the Glacial Ward and a Defend face dealt as
      // the ranger's Verdict count double into it.
      if (_armourMeterOn &&
          (face.linkedSkillID == glacialWardSkillId ||
              (actor.isPlayer && _core.verdict && face.type == 'Defend'))) {
        block *= 2;
      }
      actor.block = (parryEnemy != null ? 0 : block) +
          (_spellBlock[actor.id] ?? 0) +
          signShield;
      // The weak links' Fury (step 3c): the Vigil's Defend face, the
      // Penitents' Mana face.
      if (actor.isPlayer &&
          _core.core == ProfessionCore.fury &&
          ((face.type == 'Defend' && _core.has(Spec.standfast)) ||
              (face.type == 'Mana' && _core.has(Spec.burningPenance)))) {
        _addFury(newEntries, lang);
      }
      // The Last Watch: a Defend face feeds the fire.
      if (actor.isPlayer &&
          face.type == 'Defend' &&
          block > 0 &&
          _core.has(Spec.longVigil) &&
          _core.mods.defendFeedsFire) {
        _core.fire = min(
            (actor.maxHealth * watchfireCapShare).round(), _core.fire + block);
      }
      // A ward (Glacial Ward, Thornwall) wounds whoever strikes it.
      actor.reflect = result.blockAmount > 0 ? extras.reflect : null;
      if (parryEnemy != null) {
        final amount = parryAmount(block);
        parryEnemy.parryBlock += amount;
        newEntries.add(_LogEntry(
            trFor(lang, 'parry_set_log')
                .replaceAll('{name}', actor.displayName)
                .replaceAll('{enemy}', parryEnemy.displayName)
                .replaceAll('{n}', '$amount'),
            _LogKind.playerBlock));
      }
      if (result.blockAmount > 0 && actor.block > guardianBlock) {
        guardianId = actor.id;
        guardianBlock = actor.block;
      }
      newEntries.add(_LogEntry(
          '${_actorPrefix(actor)}${result.message}'
          '${_skyNote(result, lang)}',
          kind));
      if (actor.isPlayer) {
        _applySignFaceExtras(
            actor, face, result, healing, signShield, newEntries, lang);
      }
      if (surge) {
        newEntries.add(_LogEntry(
            trFor(lang, 'momentum_surge_message'), _LogKind.playerDamage));
      }
      if (braced) {
        newEntries.add(_LogEntry(
          '${actor.displayName} ${trFor(lang, 'braced_suffix')} (${actor.block})',
          _LogKind.playerBlock,
        ));
      }

      _EnemyMember? target;
      var redirected = false;
      if (isStrike) {
        target = _strikeTargetFor(actor);
        // The picked enemy went down to an earlier hit this same round --
        // the blow carries on to the next one standing rather than
        // vanishing into a corpse while the log claims a hit.
        final key = _selectedTargets[actor.id];
        final picked = key == null ? null : _enemyByKey(key);
        redirected = _enemies.length > 1 &&
            target != null &&
            picked != null &&
            !picked.isAlive;
      }

      if (redirected && target != null) {
        newEntries.add(_LogEntry(
          '${trFor(lang, 'redirected_hit_prefix')} ${target.displayName}',
          _LogKind.info,
        ));
      }

      // The rogue's kept promise's bonus on this strike, for its own gold
      // number (2.10.566).
      var rogueKept = 0;
      if (target != null) {
        final armored = target.hasAffix(EnemyAffix.armored);
        // A Flank or a Volley lands every strike harder.
        // The Vigil's oath (rules 38): the hero's hits deal less.
        final costed = _oathStruck(
            actor, comboDamage(_sky.strike(result.damageDealt), combos));
        // The Compact's riposte (rules 38): its store rides the hit.
        final riposte = _oathRiposte(actor, costed);
        // By night the troll's strike deals more (rules 39).
        final night = actor.isPlayer ? _people?.strikeBonus(costed) ?? 0 : 0;
        // The ranger troll's readied shot hits harder (spent).
        final readied =
            actor.isPlayer && (_people?.takeReadied(costed) ?? false)
                ? peopleReadiedShot
                : 0;
        // The rogue's kept promise: its bonus on this strike (spent).
        final doubled =
            actor.isPlayer ? _people?.takeWordBonus(costed) ?? 0 : 0;
        rogueKept = doubled;
        final struck = costed +
            riposte +
            (actor.isPlayer ? peopleVow : 0) +
            night +
            readied +
            doubled;
        final damage = pierce
            ? struck
            : strikeDamageAfterAffixes(struck, face.type, armored: armored);
        if (result.damageDealt > 0 &&
            face.type == 'Attack' &&
            armored &&
            !pierce) {
          newEntries.add(_LogEntry(
            '${target.displayName} ${trFor(lang, 'armored_absorbs_suffix')}',
            _LogKind.info,
          ));
        }
        final wasAlive = target.isAlive;
        // A skill of several blows (Gale Cut) lands them one by one: a
        // raised guard soaks the first and the rest go through.
        final blows = max(1, extras.strikes);
        var landed = 0;
        var blowsLanded = 0;
        for (var blow = 1; blow <= blows; blow++) {
          if (blow > 1 && !target.isAlive) break;
          final share = blows > 1 ? (damage / blows).round() : damage;
          final one = _landHitOnEnemy(target, share, element, newEntries, lang,
              pierce: pierce, edge: actor.isPlayer);
          target.currentHealth = max(0, target.currentHealth - one);
          landed += one;
          if (one > 0) blowsLanded++;
          if (blows > 1 && one > 0) {
            newEntries.add(_LogEntry(
              trFor(lang, 'skill_blow_lands')
                  .replaceAll('{i}', '$blow')
                  .replaceAll('{n}', '$one'),
              _LogKind.playerDamage,
            ));
          }
        }
        dealt = landed;
        _oathRiposteSpent(riposte, landed, newEntries, lang);
        // The Dominion's oath (rules 38): the log says what it added.
        final blowBonus = actor.isPlayer ? _oathBlowBonus(face) : 0;
        if (blowBonus > 0 && landed > 0) {
          newEntries.add(_LogEntry(
              trFor(lang, 'tower_oath_blow_log')
                  .replaceAll('{n}', '$blowBonus'),
              _LogKind.playerDamage));
        }
        _publishStrike(
            kind: FightHitKind.strike,
            actor: actor,
            face: face,
            skills: availableSkills,
            target: target,
            amount: landed,
            crit: result.isCritical,
            element: element,
            blows: blows);
        _bestHitThisRound = max(_bestHitThisRound, landed);
        if (landed > target.topHitDamage) {
          target.topHitDamage = landed;
          target.topHitterId = actor.id;
        }
        if (landed > 0) {
          lastDamagedEnemyKey = target.key;
          lastEnemyDamage = landed;
          hitsLanded += max(1, blowsLanded);
          // The Crow's Price steals on each hit the player lands.
          if (actor.isPlayer) _crowsHits++;
          // The Mire's oath (rules 38): the hero's hit poisons.
          final mire = widget.modifiers.towerOath?.poisonOnHit ?? 0;
          if (actor.isPlayer && mire > 0 && target.isAlive) {
            target.statusEffects = applyStatusEffect(
                target.statusEffects,
                StatusEffect(
                    type: StatusEffectType.poison,
                    remainingTurns: oathMirePoisonTurns,
                    magnitude: oathMirePoisonAfter(
                        target.statusEffects
                            .where((e) => e.type == StatusEffectType.poison)
                            .fold<int>(0, (m, e) => max(m, e.magnitude)),
                        mire)));
            _oathTally.mireLast = target.statusEffects
                .where((e) => e.type == StatusEffectType.poison)
                .fold<int>(0, (m, e) => max(m, e.magnitude));
          }
          // Lifesteal (a Bloodthorn Blade, the full Hollow Court set) and
          // mana on hit (a Siphon Wand) pay out per landed hit.
          final drained = actor.gear.lifestealFor(landed);
          if (drained > 0 && actor.currentHealth < actor.maxHealth) {
            drainedFx = drained;
            actor.currentHealth =
                min(actor.maxHealth, actor.currentHealth + drained);
            newEntries.add(_LogEntry(
              '${actor.displayName} ${trFor(lang, 'lifesteal_suffix')} '
              '$drained ${trFor(lang, 'hp_label')}.',
              _LogKind.playerHeal,
            ));
          }
          if (actor.gear.manaOnHit > 0) manaGained += actor.gear.manaOnHit;
        }
        if (wasAlive && !target.isAlive) {
          _lastKillWasCritical = result.isCritical;
        }
        if (actor.isPlayer) {
          _applySpecsOnHit(actor, target, landed, newEntries, lang);
        }
        if (element != 'None' && landed > 0) {
          target.elementsHitThisRound.add(element);
          _reactOnHit(target, element, landed, newEntries, lang);
        }
        // A Fire strike sets its Burn (status_effect.dart), a skill that
        // traded its hit for one included.
        _setBurn(
            target,
            burnForStrike(
                faceType: face.type,
                element: element,
                skill: face.type == 'Skill'
                    ? availableSkills[_effectiveSkillId(face)]
                        as Map<String, dynamic>?
                    : null,
                baseDamage: actor.baseDamage,
                dealt: landed),
            newEntries,
            lang);
        // An Ice or Electricity strike stacks, a physical one shatters
        // (element_stacks.dart).
        _stacksOnHit(target, element, landed, newEntries, lang,
            power: stackPowerOf(
                face.type == 'Skill'
                    ? availableSkills[_effectiveSkillId(face)]
                        as Map<String, dynamic>?
                    : null,
                element),
            strikerBase: actor.baseDamage);
        // A Cleave, or any strike of a Volley, catches the rest of the pack
        // (a Cleave for more).
        final cleave = face.hasKeyword(FaceKeyword.cleave);
        if (damage > 0 && extras.splashShare > 0) {
          // A chain or a volley skill (Chain Lightning, Rain of Arrows).
          _splashFrom(actor, target, damage, extras.splashShare, element,
              pierce, newEntries, lang,
              limit: extras.splashTargets,
              logKey:
                  extras.splashTargets > 0 ? 'skill_chain_hits' : 'splash_hits',
              face: face,
              skills: availableSkills,
              crit: result.isCritical);
        } else if (damage > 0 &&
            (cleave || combos.contains(PartyCombo.volley))) {
          _splashFrom(
              actor,
              target,
              damage,
              cleave ? cleaveSplashShare : volleySplashShare,
              element,
              pierce,
              newEntries,
              lang,
              face: face,
              skills: availableSkills,
              crit: result.isCritical);
        }
        final rawInflicted = result.inflictedStatus;
        // The Fen's Terms: a poison the player inflicts runs longer.
        final inflicted = rawInflicted != null && actor.isPlayer
            ? _signs.playerInflicted(rawInflicted)
            : rawInflicted;
        // The status lands on the one struck, or on every enemy standing
        // (Winter's Hush); a second status rides beside it.
        final laid = [
          if (inflicted != null) inflicted,
          if (extras.secondStatus != null) extras.secondStatus!,
        ];
        if (laid.isNotEmpty) {
          for (final enemy in extras.statusAll
              ? _enemies.where((e) => e.isAlive).toList()
              : [target]) {
            for (final status in laid) {
              enemy.statusEffects =
                  applyStatusEffect(enemy.statusEffects, status);
              newEntries.add(_LogEntry(
                _statusInflictedMessage(status, enemy.displayName, lang),
                _LogKind.info,
              ));
            }
          }
        }
        // A strike sign's status, on the player's Attack face that landed.
        if (actor.isPlayer && face.type == 'Attack' && landed > 0) {
          _rollSignStatuses(_signs.strikeStatuses, target, newEntries, lang);
        }
      }
      // The Lantern Vanguard's heavy blow raises the armour meter.
      if (_armourMeterOn &&
          actor.isPlayer &&
          _core.heavy &&
          _core.has(Spec.lanternVanguard) &&
          result.damageDealt > 0) {
        _addArmourMeter(
            actor, (result.damageDealt * vanguardMeterShare).floor());
      }
      // Pain: the strike hurt its roller too.
      if (face.hasKeyword(FaceKeyword.pain) && result.damageDealt > 0) {
        final cost = painCost(
            maxHealth: actor.maxHealth, currentHealth: actor.currentHealth);
        if (cost > 0) {
          // The Berserker with the armour meter pays from the meter first.
          if (_armourMeterOn && actor.isPlayer && _core.has(Spec.berserker)) {
            final paid = painFromMeter(cost, actor.armourMeter);
            actor.armourMeter = paid.meter;
            actor.currentHealth -= paid.life;
          } else {
            actor.currentHealth -= cost;
          }
          // The Berserker's life paid feeds Fury (specialisations.dart);
          // the Tar-Hands bleed it into the foe.
          if (actor.isPlayer && _core.has(Spec.berserker)) {
            for (var i = 0; i < _core.mods.painFury; i++) {
              _addFury(newEntries, lang);
            }
            if (_core.mods.painBleeds && target != null && target.isAlive) {
              target.currentHealth = max(0, target.currentHealth - cost);
            }
          }
          _fx(VfxStyle.drain, _memberAimKey(actor.id),
              delayMs: fxDelay + 250,
              text: '-$cost',
              textKind: VfxTextKind.hurt);
          newEntries.add(_LogEntry(
            trFor(lang, 'pain_costs')
                .replaceAll('{name}', actor.displayName)
                .replaceAll('{n}', '$cost'),
            _LogKind.enemyDamage,
          ));
        }
      }
      _playFaceEffects(
        actor: actor,
        face: face,
        skills: availableSkills,
        element: element,
        result: result,
        target: target,
        // A kept promise's bonus flies as its own gold number just after
        // (2.10.566): the hit's number here is the plain hit.
        dealt: dealt -
            _peoplePromisePart(
                actor, target, dealt, peopleVow + rogueKept, fxDelay),
        // A heal on another member shows on their card (above).
        healing: healed == actor ? healing : 0,
        block: block,
        drained: drainedFx,
        delayMs: fxDelay,
      );
      // This action's own bars drop after its number (the Tower).
      if (_hpLag) {
        hpSteps.add((
          atMs: (fxIndex - 1) * playerActMs +
              playerActGlowMs +
              playerFlightMs +
              playerNumberMs,
          shown: _hpSnapshot(),
        ));
      }
    }

    // A Growth face grows each time it's used; an Echo repeats the face
    // played before it, so the round's faces are remembered.
    for (final entry in played.entries) {
      if (entry.value.hasKeyword(FaceKeyword.growth)) {
        final key = '${entry.key}:${entry.value.faceIndex}';
        _growthUses[key] = (_growthUses[key] ?? 0) + 1;
      }
      _lastPlayedFaces[entry.key] = entry.value;
    }
    _bonusRollsNext += bonusRollsNext;
    // The people skill after the blows (rules 39): the swell's or the
    // debt's blow, an explosion.
    _peopleAfter(peopleCast, newEntries, lang);
    manaGained += _applyAfterFaceCombos(combos, newEntries, lang);
    _applyDuos(newEntries, lang);
    _feedSignKills(newEntries, lang);

    _guardianId =
        _party.where((m) => !m.isKnockedOut).length > 1 ? guardianId : null;
    _checkChargeBreaks(newEntries, lang);
    _applyEnemyResponses(played, results, newEntries, lang);
    // A phase the round's blows crossed is said once the last has landed, as
    // the giant's bar takes the phase's heal (_holdHpSteps' last step): the
    // name and its "+4" come together, after the blow's number.
    _advanceBossPhases(newEntries, lang, skills,
        afterMs: !_effectsOn || _quick || fxIndex == 0
            ? 0
            : _hpLag
                ? _foeTime((fxIndex - 1) * playerActMs +
                        playerActGlowMs +
                        playerFlightMs +
                        playerNumberMs +
                        playerBarMs)
                    .inMilliseconds
                : (fxIndex - 1) * _fxStagger + (450 * PaceNow.action).round());

    if (hitsLanded > 0) {
      final before = _momentum;
      // The Crows' oath (rules 38): it builds faster.
      _momentum = min(
          _momentumNeeded,
          _momentum +
              hitsLanded * (widget.modifiers.towerOath?.momentumRate ?? 1));
      if (before < _momentumNeeded && _momentum >= _momentumNeeded) {
        newEntries.add(
            _LogEntry(trFor(lang, 'momentum_ready_message'), _LogKind.info));
      }
    }

    // Each acting member's own effects count down once their turn is over
    // (see tickStatusEffects) -- ticking at the start of the round instead
    // silently ate the first (and, under Wisdom resistance, only) turn of
    // every Weaken landed on the party.
    for (final actor in _actingParty) {
      actor.statusEffects = tickStatusEffects(actor.statusEffects);
    }

    if (lastCritActorId != null) {
      final banter =
          _rollBanter(kind: _BanterKind.crit, excludeId: lastCritActorId);
      if (banter != null) newEntries.add(banter);
    }

    if (manaGained > 0) {
      final overflow = _mana + manaGained - _maxMana;
      // Kept in the fight; the session takes it when the fight ends
      // (applyCombatResult, applyRetreat: v1.713).
      _mana = min(_maxMana, _mana + manaGained);
      _censerBurn(overflow, newEntries, lang);
      _drawerChanged();
    }

    _noteGoalProgress(newEntries, lang);
    _noteFightLength(newEntries, lang);
    _noteSkittishFlights(newEntries, lang);

    if (_hpLag) {
      _holdHpSteps(hpBefore, hpSteps,
          (fxIndex - 1) * playerActMs + playerActMs - playerBeatMs);
    }
    _update(() {
      _awaitingDecision = false;
      _rollCount = 0;
      _drawerPoured = 0;
      _drawerOverflow = 0;
      _carverOverflow = 0;
      _carverChanged();
      _carverFeetUsed = false;
      _inkerQuickUsed = false;
      _kindlerWardUsed = false;
      _trackerBreathUsed = false;
      _bastionOverbuiltUsed = false;
      _bastionArtsUsed.clear();
      _bastionShoulder = 0;
      _bastionRam = false;
      _carverPriceUsed = false;
      _rimeLanded = false;
      _drawerBrimmed = false;
      _drawerVeinUsed = false;
      _drawerHandsUsed = false;
      _currentFaces.clear();
      _selectedTargets.clear();
      _parryTargets.clear();
      _dieLocks.clear();
      _healTargets.clear();
      _steadyActorIds.clear();
      _selectedActorId = null;
      if (lastDamagedEnemyKey != null) {
        _lastDamagedEnemyKey = lastDamagedEnemyKey;
        _lastEnemyDamageTaken = lastEnemyDamage;
      }
      _log.addAll(newEntries);
      _settlingRound = true;
    });

    // Give the round's effects time to land before the enemy answers.
    await _settleBeat(Duration(
        milliseconds: _quick
            ? 60
            : _effectsOn
                ? (_hpLag
                    ? fxIndex * _fxStagger
                    : max(
                        (400 * PaceNow.action).round(),
                        (fxIndex - 1) * _fxStagger +
                            (450 * PaceNow.action).round()))
                : (400 * PaceNow.action).round()));
    if (!mounted) return;
    // Every word and number of the party's turn has played before the foes
    // answer or the fight ends (in the Tower the first foe starts while the
    // words finish: _wordsOverlapFoe).
    if (!_wordsOverlapFoe || _enemies.every((e) => !e.isAlive)) {
      await _beatsIdle();
    }
    if (!mounted || _over) return;
    _settlingRound = false;

    if (_enemies.every((e) => !e.isAlive)) {
      unawaited(_finishFight(won: true));
      return;
    }

    unawaited(_takeEnemyTurn(skills, items));
  }

  /// Waits for the presentation's queue before the fight's next action
  /// (FightEvents.idle: UX-2's FightBeatQueue, at most 4 s; at once in
  /// tests and with nothing queued).
  Future<void> _beatsIdle() => _events.idle();

  /// A Skittish enemy that's been hurt enough runs for it -- out of the
  /// fight, but taking part of its share of the spoils with it. Checked
  /// after every party action that can hurt one: a confirmed roll and a
  /// cast spell.
  void _noteSkittishFlights(List<_LogEntry> entries, AppLanguage lang) {
    for (final enemy in _enemies) {
      if (!enemy.isAlive || !enemy.hasAffix(EnemyAffix.skittish)) continue;
      if (enemy.currentHealth < enemy.maxHealth * skittishFleeThreshold) {
        enemy.fled = true;
        enemy.currentHealth = 0;
        entries.add(_LogEntry(
          '${enemy.displayName} ${trFor(lang, 'flees_suffix')}',
          _LogKind.info,
        ));
      }
    }
  }

  /// The word of a member who loses the round: frozen, else stunned.
  EffectWordKind _lostRoundKind(_PartyMember member) =>
      member.statusEffects.any((e) => e.type == StatusEffectType.frozen)
          ? EffectWordKind.frozen
          : EffectWordKind.stun;

  /// Starts a fresh party round — called once every enemy's turn resolves
  /// without ending the fight. This is also where every still-conscious
  /// party member's own status effects take hold for the round about to
  /// start: Poison ticks its damage and Stun determines who's excluded from
  /// [_actingParty]. A stunned member's effects count down here (the stun
  /// consumed their turn); everyone else's count down once they've actually
  /// acted, in [_confirmRoll]. If nobody is able to act at all, the round is
  /// skipped straight through to the enemies' next turn rather than
  /// stalling on a roll nobody can make.
  void _startPartyRound(
      Map<String, dynamic> skills, Map<String, dynamic> items) {
    final lang = ref.read(appLanguageProvider);
    final newEntries = <_LogEntry>[];
    var playerDied = false;
    _roundsStarted++;
    // No health held from an earlier round stays on a bar.
    _clearHpHolds();
    widget.onRound?.call(_roundsStarted);
    // The foes' dice, thrown first (fight_foe_dice.dart).
    _openFoePhase();
    // The Tower's automatic first roll, once the round has opened.
    _armAutoFirstRoll();
    // A Silence laid in the enemies' turn hangs over this round's dice; the
    // round's best hit (what a Mirror sends back) starts over.
    _silenced = _silencePending;
    _silencePending = false;
    // The Writ (v1.212, see doctrine.dart) silences every third round.
    final writ = _writFalls(_roundsStarted);
    if (writ) _silenced = true;
    _bestHitThisRound = 0;
    _signGuardArmed = false;
    // The fight styles with the armour meter (combat/armour_meter.dart):
    // the Briar Guard regains some, the Long Vigil adds some above half
    // health.
    if (_armourMeterOn) {
      // The block of the round before is in the meter already: one no blow
      // met must not be read, nor folded in, a second time (#1813).
      if (widget.modifiers.tower) {
        for (final m in _party) {
          m.block = 0;
        }
      }
      final hero = _party.where((m) => m.isPlayer && !m.isKnockedOut);
      for (final m in hero) {
        if (_core.has(Spec.briarGuard)) {
          m.armourMeter = briarMeterRegained(m.armourMeter, m.armourOpening);
        }
        if (_core.has(Spec.longVigil) && m.currentHealth * 2 > m.maxHealth) {
          _addArmourMeter(m, longVigilMeterPerRound);
        }
      }
    }
    // An enemy that fell in their turn (poison, thorns, a guard sign)
    // feeds a kill-heal sign now.
    _feedSignKills(newEntries, lang);
    // The ground's anomaly: its omen, its break, its tick, its end.
    _groundRoundStart(newEntries, lang);
    // The Tide, risen this round (fight_length.dart).
    final tide = _tideNow;
    if (tide > 0) {
      newEntries.add(_LogEntry(
          trFor(lang, tide == 1 ? 'tide_turns_log' : 'tide_rises_log')
              .replaceAll('{party}', '${(tidePartyStep * tide * 100).round()}')
              .replaceAll('{enemies}', '${_tideEnemyPercent(_roundsStarted)}'),
          _LogKind.info));
    }
    // The place's rule (context_rules.dart): its omen, its rise, its toll,
    // the watch.
    final watch = _contextRoundStart(newEntries, lang);
    // The ranger sees the next face of the Trail.
    _noteTrailAhead(newEntries, lang);
    if (_silenced) {
      newEntries.add(_LogEntry(
          trFor(lang, writ ? 'writ_log' : 'silence_round_note'),
          _LogKind.enemyDamage));
    }

    for (final member in _party) {
      if (member.isKnockedOut) continue;
      // The member's Chill and Charge fall by one as the round opens
      // (element_stacks.dart).
      member.statusEffects = decayStacks(member.statusEffects);
      // Poison, then a Burn (status_effect.dart: a foe's Fire burns the
      // party as the party's burns a foe), each its own tick.
      for (final type in const [
        StatusEffectType.poison,
        StatusEffectType.burn
      ]) {
        if (member.isKnockedOut) break;
        final poison = type == StatusEffectType.poison
            ? poisonDamageFor(member.statusEffects)
            : nextTickFor(member.statusEffects, type, sky: _sky).amount;
        final fromKey = type == StatusEffectType.poison
            ? 'from_poison_suffix'
            : 'from_burn_suffix';
        if (poison > 0) {
          _fx(
              type == StatusEffectType.poison
                  ? VfxStyle.poison
                  : VfxStyle.flame,
              _memberAimKey(member.id),
              text: '-$poison',
              textKind: VfxTextKind.hurt);
          member.currentHealth = max(0, member.currentHealth - poison);
          if (member.isPlayer) _people?.hurt(poison);
          _events.tick(FightStatusTickEvent(
              target: _memberTarget(member),
              amount: poison,
              status: type,
              round: _roundsStarted));
          newEntries.add(_LogEntry(
            member.isPlayer
                ? '${trFor(lang, 'you_take_damage_prefix')} $poison '
                    '${trFor(lang, 'damage_word')} ${trFor(lang, fromKey)}.'
                : '${member.displayName} ${trFor(lang, 'takes_damage_word')} '
                    '$poison ${trFor(lang, 'damage_word')} ${trFor(lang, fromKey)}.',
            _LogKind.enemyDamage,
          ));
          if (member.isKnockedOut) {
            if (member.isPlayer) {
              playerDied = true;
            } else {
              _anyKnockedOut = true;
              _lastKnockedOutAllyName = member.displayName;
              newEntries.add(_LogEntry(
                '${member.displayName} ${trFor(lang, 'is_knocked_out_suffix')}',
                _LogKind.defeat,
              ));
              final banter =
                  _rollBanter(kind: _BanterKind.ko, excludeId: member.id);
              if (banter != null) newEntries.add(banter);
            }
          }
        }
      }
      // The Vigil's oath (rules 38): the hero heals as the round opens.
      final vigil = widget.modifiers.towerOath?.roundHeal ?? 0;
      if (vigil > 0 && member.isPlayer && !member.isKnockedOut) {
        final before = member.currentHealth;
        member.currentHealth =
            min(member.maxHealth, member.currentHealth + vigil);
        _oathTally.vigil(member.currentHealth - before);
        if (member.currentHealth > before) {
          _fx(VfxStyle.heal, _memberAimKey(member.id),
              text: '+${member.currentHealth - before}',
              textKind: VfxTextKind.heal);
        }
      }
      // The Tower's stun rule: the hero lost the last round, so what would
      // cost this one too falls off (_sittingOut is still the last round's).
      if (widget.modifiers.towerStunRule &&
          member.isPlayer &&
          !member.isKnockedOut &&
          _sittingOut.contains(member.id) &&
          isStunned(member.statusEffects)) {
        member.statusEffects = withoutLostTurn(member.statusEffects);
        // A giant's page has the hero's plate over their head.
        _word(EffectWordKind.shrugged, _memberAimKey(member.id),
            beside: _colossus != null);
        newEntries.add(_LogEntry(
          '${member.displayName}: ${trFor(lang, 'word_shrugged')}',
          _LogKind.info,
        ));
      }
      if (!member.isKnockedOut && isStunned(member.statusEffects)) {
        _fx(VfxStyle.stun, _memberAimKey(member.id), delayMs: 200);
        newEntries.add(_LogEntry(
          '${member.displayName} ${trFor(lang, 'stunned_skip_turn_suffix')}',
          _LogKind.info,
        ));
      }
    }

    // Taken before ticking: a member stunned this round sits it out even
    // though the tick below may expire that very stun for the round after.
    _sittingOut = {
      for (final member in _party)
        if (!member.isKnockedOut && isStunned(member.statusEffects)) member.id,
    };
    // The peoples' skills (rules 39): the hero's turn opens (the troll's
    // day or night, the naga's swell rising, a promise armed).
    final peopleWon = !playerDied &&
        _peopleOpenTurn(
            _party.any((m) => m.isPlayer && _sittingOut.contains(m.id)),
            newEntries,
            lang,
            skills,
            items);
    final canAct = _actingParty.isNotEmpty;
    final out = _party
        .where((m) => m.isPlayer && _sittingOut.contains(m.id))
        .firstOrNull;
    _roundLostWord =
        out == null ? null : 'word_${_lostRoundKind(out).name}_party';

    for (final member in _party) {
      if (member.isKnockedOut || !isStunned(member.statusEffects)) continue;
      member.statusEffects = tickStatusEffects(member.statusEffects);
    }

    // A telegraph is a promise about WHO gets hit -- if poison just took
    // that member down, re-aim the cached move now so the badge never names
    // someone who's already out (the move itself is untouched).
    final conscious = _party.where((m) => !m.isKnockedOut).toList();
    if (conscious.isNotEmpty) {
      for (final enemy in _enemies) {
        final pending = enemy.pendingMove;
        if (pending == null || !enemy.isAlive) continue;
        final cachedTarget = _memberById(pending.targetId);
        if (cachedTarget != null && !cachedTarget.isKnockedOut) continue;
        enemy.pendingMove = _PendingEnemyMove(
          move: pending.move,
          targetId: conscious[_random.nextInt(conscious.length)].id,
          release: pending.release,
        );
      }
    }
    _noteTelegraphReads();
    for (final enemy in _enemies) {
      enemy.damageThisRound = 0;
      enemy.hitWeaknessThisRound = false;
      enemy.parryBlock = 0;
      enemy.topHitDamage = 0;
      enemy.topHitterId = null;
    }
    // A rain storm puts the burns out as the round turns.
    _stormDouseBurns(newEntries, lang);

    final sellswordWon =
        !playerDied && !peopleWon && _sellswordStrikes(newEntries, lang);
    // Last round's blocks go before the spare die, so its own stays (#1842).
    _spellBlock.clear();
    // An ambush's first party round (the enemies struck first): the spare
    // die opens it here, else in [_startFight].
    final spareWon = !playerDied &&
        !sellswordWon &&
        _roundsStarted == 1 &&
        _spareDieOpens(newEntries, lang, skills, items);
    // What is left of the Watchfire burns as the round turns.
    final fireWon = !playerDied &&
        !sellswordWon &&
        !spareWon &&
        _burnWatchfire(newEntries, lang);

    _update(() {
      _log.addAll(newEntries);
      _rollCount = 0;
      _drawerPoured = 0;
      _drawerOverflow = 0;
      _carverOverflow = 0;
      _carverChanged();
      _carverFeetUsed = false;
      _inkerQuickUsed = false;
      _kindlerWardUsed = false;
      _trackerBreathUsed = false;
      _bastionOverbuiltUsed = false;
      _bastionArtsUsed.clear();
      _bastionShoulder = 0;
      _bastionRam = false;
      _carverPriceUsed = false;
      _rimeLanded = false;
      _drawerBrimmed = false;
      _drawerVeinUsed = false;
      _drawerHandsUsed = false;
      _bonusRolls = _bonusRollsNext;
      _bonusRollsNext = 0;
      _currentFaces.clear();
      _selectedTargets.clear();
      _dieLocks.clear();
      _healTargets.clear();
      _steadyActorIds.clear();
      _guardianId = null;
      _selectedActorId = null;
      _awaitingDecision = false;
      // A fresh round with nothing hit yet on any enemy — otherwise a
      // round skipped outright below (nobody able to act) would hand
      // _takeEnemyTurn last round's stale hits, letting an
      // OnHitByElement reaction fire again for an element nobody
      // actually struck with this round.
      for (final enemy in _enemies) {
        enemy.elementsHitThisRound = {};
      }
    });

    if (playerDied) {
      _finishFight(won: false);
      return;
    }
    if (fireWon && widget.modifiers.tower && _roundsStarted > 1) {
      // The fire burns as the last round closes, before any die of this one
      // (#1840): the fight was won in the round before.
      _roundsStarted--;
      widget.onRound?.call(_roundsStarted);
    }
    if (peopleWon || sellswordWon || spareWon || fireWon || (watch ?? false)) {
      _finishFight(won: true);
      return;
    }
    if (watch == false) {
      _brokenUp();
      return;
    }

    if (!canAct) {
      unawaited(_takeEnemyTurn(skills, items));
    }
  }

  /// The Tower's Spare die (rules 10, [EncounterModifiers.openingDieFaces]):
  /// as the party's first round opens, before the player's own roll, the
  /// spare die is rolled once (no reroll, no lock) and its face is played
  /// by the player, as the headless fight's spare turn does
  /// (sim_fight_party_turn.dart): its skill placed, the signs and the
  /// tampering on it ([_landedFace]), resolved with its own critical roll
  /// ([_resolveFor]). A strike lands on the player's target (the first
  /// enemy standing), with its status; a heal mends the player; a block
  /// stacks under the first face's own, as a spell's ([_spellBlock]); mana
  /// joins the pool. Nothing when the fight has no opening die or the
  /// player cannot act. Returns true when it ends the fight. From
  /// [_startFight], or [_startPartyRound] after an ambush.
  bool _spareDieOpens(List<_LogEntry> entries, AppLanguage lang,
      Map<String, dynamic> skills, Map<String, dynamic> items) {
    final faces = widget.modifiers.openingDieFaces;
    if (faces.isEmpty) return false;
    final player = _party.where((m) => m.isPlayer).firstOrNull;
    if (player == null ||
        player.isKnockedOut ||
        _sittingOut.contains(player.id) ||
        isStunned(player.statusEffects)) {
      return false;
    }
    // The spare die stands in for the player's own while it is played.
    final ownFaces = player.dieFaces;
    final ownPlaced = player.diceSkillAssignments;
    player.dieFaces = faces;
    player.diceSkillAssignments = widget.modifiers.openingDieAssignments;
    try {
      final face = _landedFace(player, rollDie(faces, _random));
      final result = _resolveFor(player, face, skills, items, lang,
          surge: false, rollCritical: true);
      final available = _skillsForFace(player, face, skills);
      final element = _elementFor(face, available);
      final healing = _healDealt(player, face, result.healingDone);
      if (healing > 0) {
        player.currentHealth =
            min(player.maxHealth, player.currentHealth + healing);
      }
      if (result.blockAmount > 0) {
        _spellBlock[player.id] =
            (_spellBlock[player.id] ?? 0) + result.blockAmount;
      }
      if (result.manaGained > 0) {
        _mana = min(_maxMana, _mana + result.manaGained);
      }
      entries.add(_LogEntry(
          '${_actorPrefix(player)}'
          '${trFor(lang, 'tower_spare_die_log').replaceAll('{text}', result.message)}',
          result.damageDealt > 0
              ? _LogKind.playerDamage
              : healing > 0
                  ? _LogKind.playerHeal
                  : result.blockAmount > 0
                      ? _LogKind.playerBlock
                      : result.manaGained > 0
                          ? _LogKind.mana
                          : _LogKind.info));
      final strike = face.type == 'Attack' || face.type == 'Skill';
      final target = strike ? _strikeTargetFor(player) : null;
      if (target != null && result.damageDealt > 0) {
        final pierce = face.hasKeyword(FaceKeyword.pierce) ||
            result.extras.pierces ||
            _core.piercing;
        // The Tower oath's cost (rules 38), as on every hero hit.
        final costed = _oathStruck(player, _sky.strike(result.damageDealt));
        // The Compact's riposte (rules 38): its store rides the hit.
        final riposte = _oathRiposte(player, costed);
        final struck = costed + riposte;
        final damage = pierce
            ? struck
            : strikeDamageAfterAffixes(struck, face.type,
                armored: target.hasAffix(EnemyAffix.armored));
        final landed = _landHitOnEnemy(target, damage, element, entries, lang,
            pierce: pierce, edge: true);
        target.currentHealth = max(0, target.currentHealth - landed);
        _oathRiposteSpent(riposte, landed, entries, lang);
        _publishStrike(
            kind: FightHitKind.strike,
            actor: player,
            face: face,
            skills: available,
            target: target,
            amount: landed,
            crit: result.isCritical,
            element: element);
        if (landed > 0) {
          _lastDamagedEnemyKey = target.key;
          _lastEnemyDamageTaken = landed;
        }
        final status = result.inflictedStatus;
        if (status != null && target.isAlive) {
          final laid = _signs.playerInflicted(status);
          target.statusEffects = applyStatusEffect(target.statusEffects, laid);
          entries.add(_LogEntry(
              _statusInflictedMessage(laid, target.displayName, lang),
              _LogKind.info));
        }
      }
    } finally {
      player.dieFaces = ownFaces;
      player.diceSkillAssignments = ownPlaced;
    }
    _noteSkittishFlights(entries, lang);
    return _enemies.every((e) => !e.isAlive);
  }

  /// The hired sellsword strikes the weakest enemy standing, at the start
  /// of each of the party's rounds: from [_startPartyRound], and from
  /// [_startFight] for the first. Returns true when the blow ends the
  /// fight.
  bool _sellswordStrikes(List<_LogEntry> entries, AppLanguage lang) {
    if (_sellswordStrike <= 0) return false;
    final standing = _enemies.where((e) => e.isAlive).toList()
      ..sort((a, b) => a.currentHealth.compareTo(b.currentHealth));
    if (standing.isEmpty) return false;
    final target = standing.first;
    final dealt = min(_sellswordStrike, target.currentHealth);
    target.currentHealth -= dealt;
    _fx(VfxStyle.slash, _enemyAimKey(target.key),
        text: '-$dealt', textKind: VfxTextKind.hurt);
    entries.add(_LogEntry(
      trFor(lang, 'sellsword_strikes')
          .replaceAll('{name}', target.displayName)
          .replaceAll('{n}', '$dealt'),
      _LogKind.playerDamage,
    ));
    return _enemies.every((e) => !e.isAlive);
  }
}
