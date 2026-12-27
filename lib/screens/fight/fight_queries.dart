part of '../fight_screen.dart';

/// Lookups over the party and the enemies, and the numbers worked out
/// from them, shared by the rounds and the view.
extension _FightQueries on _FightScreenState {
  /// The fight's events (fight_events.dart): each hit and status tick, for
  /// the screen's looks. Publishing reads nothing back into the fight.
  FightEvents get _events => ref.read(fightEventsProvider);

  /// [enemy] as an event's target.
  FightTarget _foeTarget(_EnemyMember enemy) =>
      FightTarget(FightSide.foe, _enemies.indexOf(enemy), enemy.key);

  /// [member] as an event's target.
  FightTarget _memberTarget(_PartyMember member) =>
      FightTarget(FightSide.party, _party.indexOf(member), member.id);

  /// Publishes a party member's strike (or its splash) on [target]: the
  /// power worked out as _playFaceEffects plays it (the skill's rarity and
  /// tier, else the weapon in hand), only when someone listens.
  void _publishStrike({
    required FightHitKind kind,
    required _PartyMember actor,
    required DiceFaceResult face,
    required Map<String, dynamic> skills,
    required _EnemyMember target,
    required int amount,
    required bool crit,
    required String element,
    int blows = 1,
  }) {
    final events = _events;
    if (!events.hasHitListener) return;
    final skillId = face.type == 'Skill' ? _effectiveSkillId(face) : null;
    final skill =
        skillId == null ? null : skills[skillId] as Map<String, dynamic>?;
    final rarity = skill == null
        ? _weaponOf(actor)?.$2
        : skill['rarity']?.toString().toLowerCase();
    events.hit(
      FightHitEvent(
        kind: kind,
        target: _foeTarget(target),
        source: _memberTarget(actor),
        amount: amount,
        power: vfxPowerFor(
          rarity: rarity,
          tier: skill == null ? 0 : actor.skillTiers[skillId] ?? 0,
          amount: amount,
          targetMaxHealth: target.maxHealth,
          critical: crit,
        ),
        crit: crit,
        skillId: skillId,
        element: element,
        blows: blows,
        round: _roundsStarted,
        weatherMod: _sky.modFor(element),
      ),
    );
  }

  /// A log line's actor prefix — only shown once there's more than one
  /// combatant on the player's side, so a solo player (the common case
  /// through most of the game, before any ally is both recruited and
  /// active) sees the exact same unprefixed log this screen always had.
  String _actorPrefix(_PartyMember actor) =>
      _party.length > 1 ? '${actor.displayName}: ' : '';

  /// The level the enemies' Tide stops at in this fight (a claimant's,
  /// see fight_length.dart), or null.
  int? get _tideCap => fightTideCap([for (final e in _enemies) e.data]);

  /// Whether the Tide rises in this fight (not in the practice), and how far
  /// it has this round.
  bool get _tideOn => _length.rule != ContextRule.still;
  int get _tideNow => _tideOn ? tideLevel(_roundsStarted) : 0;

  /// What the Tide adds to the enemies' blows in [round], in percent.
  int _tideEnemyPercent(int round) => ((tideEnemyMultiplier(
                round,
                bossFight: _enemies.any(
                  (e) => isBossEnemy(e.enemyId, e.data),
                ),
                cap: _tideCap,
              ) -
              1) *
          100)
      .round();

  /// The highest Perception among currently-conscious party members — feeds
  /// [telegraphTierFor] for every enemy's telegraph badge. A
  /// Perception-built ally can carry the party's tactical read even if the
  /// player's own Perception is low.
  int _bestPartyPerception() {
    var best = 0;
    for (final member in _party) {
      if (member.isKnockedOut) continue;
      if (member.perception > best) best = member.perception;
    }
    return best;
  }

  /// The telegraph tier the party actually reads [enemy] at this round --
  /// [telegraphTierFor] off the party's best Perception, one step worse
  /// under a Dark battlefield, and nothing at all during an Ambush's
  /// opening round.
  /// [read] is Perception added to the party's own (the Tower's foe dice
  /// on the early floors, EncounterModifiers.foeDiceRead); 0 elsewhere.
  TelegraphTier _effectiveTierFor(_EnemyMember enemy, {int read = 0}) {
    if (_condition == BattlefieldCondition.ambush && _roundsStarted <= 1) {
      return TelegraphTier.none;
    }
    // Fog, dust and snow take from the party's read (v1.208).
    final tier = telegraphTierFor(
      _bestPartyPerception() + read - _groundPerceptionPenalty,
      enemy.guile,
    );
    return _condition == BattlefieldCondition.dark ? darkenedTier(tier) : tier;
  }

  /// The tier the page shows [enemy]'s next move at: [_effectiveTierFor],
  /// except that in the Tower and the Descent an attack read at the
  /// category tier is told in full, its number on the foe's plate and as
  /// the lost part of the hero's bar (the user's rule of 26 December 2026:
  /// when the page says a foe will attack, it says how much). "?" stays
  /// "?" (an Ambush's opening, a Dark ground, fog, a high guile), the
  /// target tier stays a target, and the story reads as before. What the
  /// read earns (the spoils' Perception slot, the elements known) still
  /// reads [_effectiveTierFor].
  TelegraphTier _shownTierFor(_EnemyMember enemy, {int read = 0}) {
    // The Tower's rule (towerMovesAlwaysTold): told unless the screen says
    // it is hidden ([_hiddenWhyKey]).
    if (widget.modifiers.tower && towerMovesAlwaysTold) {
      return _hiddenWhyKey(enemy) != null || enemy.pendingMove == null
          ? TelegraphTier.none
          : TelegraphTier.full;
    }
    final tier = _effectiveTierFor(enemy, read: read);
    if (!widget.modifiers.tower || tier != TelegraphTier.category) return tier;
    final pending = enemy.pendingMove;
    return pending != null &&
            (pending.release || pending.move.intent == EnemyIntent.attack)
        ? TelegraphTier.full
        : tier;
  }

  /// Why [enemy]'s next move is hidden in the Tower and the Descent
  /// (towerMovesAlwaysTold), the words a tap on its "?" says: an Ambush's
  /// opening round, a Dark floor, a sky that hides the foes' moves (fog);
  /// null when nothing hides it.
  /// A keen eye sees through the fog and the dark (towerSeeThroughFog,
  /// towerSeeThroughDark): the party's best Perception less the foe's guile.
  String? _hiddenWhyKey(_EnemyMember enemy) {
    if (_condition == BattlefieldCondition.ambush && _roundsStarted <= 1) {
      return 'intent_hidden_ambush';
    }
    final eye = _bestPartyPerception() - enemy.guile;
    if (_condition == BattlefieldCondition.dark && eye < towerSeeThroughDark) {
      return 'intent_hidden_dark';
    }
    if ((_sky.pair?.hides ?? false) && eye < towerSeeThroughFog) {
      return 'intent_hidden_fog';
    }
    return null;
  }

  /// What a keen eye read [enemy]'s move through, for the words a tap on it
  /// says (the dark first): null when nothing hides it.
  String? _seenThroughKey(_EnemyMember enemy) {
    if (_hiddenWhyKey(enemy) != null) return null;
    if (_condition == BattlefieldCondition.ambush && _roundsStarted <= 1) {
      return null;
    }
    if (_condition == BattlefieldCondition.dark) return 'intent_seen_dark';
    if (_sky.pair?.hides ?? false) return 'intent_seen_fog';
    return null;
  }

  /// Whether [enemy] is winding up (v2.10.441, QA's play of 2.10.411: a
  /// wind-up always seen the round before it lands): its next move is a
  /// wind-up (EnemyIntent.charge), or it holds one that lands on its next
  /// turn ([_EnemyMember.chargedBlow]). In the Tower it shows whatever the
  /// party's read ([_effectiveTierFor]), a Dark ground included; an Ambush's
  /// opening round stays blind (being surprised is its rule). Outside the
  /// Tower, false: the story reads wind-ups by Perception as before.
  bool _foeWindingUp(_EnemyMember enemy) => foeWindupShown(
        tower: widget.modifiers.tower,
        alive: enemy.isAlive,
        ambushOpening:
            _condition == BattlefieldCondition.ambush && _roundsStarted <= 1,
        holdsCharge: enemy.chargedBlow != null,
        releasing: enemy.pendingMove?.release ?? false,
        pendingIntent: enemy.pendingMove?.move.intent,
      );

  /// [_foeWindingUp] for each foe standing, by its key: what the foes'
  /// tiles read (the wind-up chip, foe_die.dart's FoeWindUpChip).
  Map<String, bool> get _foesWindingUp => {
        for (final e in _enemies)
          if (e.isAlive) e.key: _foeWindingUp(e),
      };

  /// [member]'s odds as the fight rolls them, and the party's read of each
  /// foe still standing (hero_combat_odds.dart; the passive stat display).
  HeroCombatOdds heroCombatOdds(_PartyMember member) => heroCombatOddsFor(
        professionId: member.professionId,
        dexterity: member.dexterity,
        luck: member.luck,
        perception: member.perception,
        nudgesLeft: _nudgesLeft,
        gearDodge: member.gear.dodgeChance,
        gearCrit: member.gear.critChance,
        gearBlock: member.gear.blockChance,
        luckBonus: member.isPlayer && _luckyCoinArmed ? _luckyCoinLuckBonus : 0,
        chainBonus: member.isPlayer ? _core.ledgerChain : 0,
        cannotDodge: member.isPlayer && _core.has(Spec.briarGuard),
        telegraph: {
          for (final e in _enemies)
            if (e.currentHealth > 0) e.key: _effectiveTierFor(e),
        },
      );

  /// The elements [enemy] is known to be weak to or to resist. Its
  /// weaknesses show from the start of the fight (v1.994, the user's call:
  /// the ×3 is there to be aimed at). Its resistances are learned: all of
  /// them once the party reads it at the category tier or better, or has
  /// beaten its kind before; otherwise only the ones a hit has revealed
  /// this fight.
  ({List<String> weak, List<String> resist}) _knownElementsFor(
    _EnemyMember enemy,
  ) {
    final tier = _effectiveTierFor(enemy);
    final knowsAll = tier == TelegraphTier.category ||
        tier == TelegraphTier.full ||
        (ref.read(playerSessionProvider).enemyKillCounts[enemy.enemyId] ?? 0) >
            0;
    bool known(String e) => knowsAll || enemy.revealedElements.contains(e);
    return (
      weak: enemyWeaknesses(enemy.data),
      resist: enemyResistances(enemy.data).where(known).toList(),
    );
  }

  /// Records whether any living enemy reads at the full tier right now --
  /// the spoils chest's Perception extra slot.
  void _noteTelegraphReads() {
    for (final enemy in _enemies) {
      if (!enemy.isAlive || enemy.pendingMove == null) continue;
      if (_effectiveTierFor(enemy) == TelegraphTier.full) {
        _fullTelegraphRead = true;
      }
    }
  }

  /// True when some living enemy's pre-rolled next move is aimed at
  /// [member] AND the party can currently read that telegraph at all (see
  /// [_effectiveTierFor]) -- the condition under which a Defend face rolled
  /// by [member] braces for the visible blow ([_telegraphBraceMultiplier]).
  bool _isTelegraphedTarget(_PartyMember member) {
    for (final enemy in _enemies) {
      final pending = enemy.pendingMove;
      if (!enemy.isAlive || pending == null || pending.targetId != member.id) {
        continue;
      }
      if (_effectiveTierFor(enemy) != TelegraphTier.none) {
        return true;
      }
    }
    return false;
  }

  _PartyMember? _memberById(String id) {
    for (final member in _party) {
      if (member.id == id) return member;
    }
    return null;
  }

  /// A member's attack damage behind [face]: base, equipment, stat
  /// scaling, alignment gear, unique/set gear and the face's element
  /// bonus. The one formula [_confirmRoll], [_previewRoll] and the face
  /// sheet all use, so a number shown is a number dealt.
  int _totalDamageFor(
    _PartyMember actor,
    DiceFaceResult face,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
  ) {
    final availableSkills = _availableSkillsFor(actor, skills);
    final element = _elementFor(face, availableSkills);
    // The day's sky and the ground's anomaly dampen or feed the element
    // (v1.208, v1.241).
    return _groundDamage(
      strikeDamageFor(
        baseDamage: actor.baseDamage,
        equippedItemIds: actor.equippedItemIds,
        items: items,
        element: element,
        gearAttack: actor.gear.attackDamage,
        strength: actor.strength,
        dexterity: actor.dexterity,
        constitution: actor.constitution,
        intelligence: actor.intelligence,
        alignmentLabel: _alignmentLabel,
      ),
      element,
      byParty: true,
    );
  }

  /// The enemy a strike by [actor] lands on if confirmed now: the only
  /// enemy in a solo fight, the aimed one in a pack, or the first still
  /// standing when the aimed one has gone down (the same redirect
  /// [_confirmRoll] makes). Null when nothing is left to hit.
  _EnemyMember? _strikeTargetFor(_PartyMember actor) {
    if (_enemies.length == 1) {
      return _enemies.first.isAlive ? _enemies.first : null;
    }
    final key = _selectedTargets[actor.id];
    final picked = key == null ? null : _enemyByKey(key);
    if (picked != null && picked.isAlive) return picked;
    return _firstLivingEnemy();
  }

  /// [enemy]'s effects as its blow will find them: its Chill falls by one
  /// at its turn, before it strikes (#1842). The story shows them as they
  /// stand. [turnsAhead]: a blow that lands that many turns later (each turn
  /// spent before it wears the statuses down).
  /// [strike]: the hero's face on the table; a full Edge's Low Blow weakens
  /// the foe it is aimed at before it strikes (inker_core.dart).
  List<StatusEffect> _effectsAtBlow(
    _EnemyMember enemy, {
    int turnsAhead = 0,
    _FacePreview? strike,
  }) {
    var effects = enemy.statusEffects;
    if (_inker &&
        strike != null &&
        strike.payoff &&
        strike.target?.key == enemy.key &&
        inkerStarter('lowblow')) {
      effects = applyWeakenOver(
        effects,
        const StatusEffect(
          type: StatusEffectType.weaken,
          remainingTurns: 1,
          magnitude: inkerLowBlowPercent,
        ),
      );
    }
    for (var i = 0; i < turnsAhead; i++) {
      effects = tickStatusEffects(_foeDecay(enemy, effects));
    }
    return widget.modifiers.tower ? _foeDecay(enemy, effects) : effects;
  }

  /// [enemy]'s stacks after the fall that opens its turn (element_stacks
  /// .dart). Rime: the foes' Chill holds (a boss's falls; drawer_rime.dart).
  List<StatusEffect> _foeDecay(_EnemyMember enemy, [List<StatusEffect>? of]) =>
      _rime
          ? rimeDecay(of ?? enemy.statusEffects, resists: _resistsStacks(enemy))
          : decayStacks(of ?? enemy.statusEffects);

  /// What [enemy]'s Poison and Burn take as its turn opens, before it strikes.
  int _ticksBeforeBlow(_EnemyMember enemy) => [
        for (final type in const [
          StatusEffectType.poison,
          StatusEffectType.burn
        ])
          nextTickFor(enemy.statusEffects, type, sky: _sky).amount,
      ].fold(0, (a, b) => a + b);

  /// The faces on the table once they have landed: what the foes' blows will
  /// find when they are confirmed. Empty before.
  Map<String, _FacePreview> _plannedFaces(
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
  ) =>
      (_awaitingDecision || _landing) && !_rolling
          ? _previewShown(skills, items, ref.read(appLanguageProvider))
          : const {};

  bool get _leaderStanding =>
      _enemies.any((e) => e.isAlive && e.hasAffix(EnemyAffix.packLeader));

  /// What [move] from [enemy] hits for before the target's defences:
  /// Weaken on the enemy, Frenzied when it is low, and a standing pack
  /// leader's boost to the rest of the pack.
  /// [round]: the round it lands in, this one when not said (a wind-up lands
  /// in the next: that round's Tide and anomaly, the statuses left by then).
  /// [plan]: the faces on the table, for a blow told before they are confirmed.
  int _incomingDamage(
    _EnemyMember enemy,
    EnemyMoveResult move, {
    required bool leaderStanding,
    int? mirrorFrom,
    bool announced = false,
    int? round,
    Map<String, _FacePreview> plan = const {},
  }) {
    final lands = round ?? _roundsStarted;
    // A Mirror sends back the party's best blow of the round (see
    // dice_tamper.dart): the best landed, a spell's included, or while the
    // dice are still on the table, the best they would land.
    final base = move.tamper == DiceTamper.mirror
        ? mirrorDamage(
            bestPartyHit: mirrorFrom ?? _bestHitThisRound,
            enemyDamage: enemy.damage,
          )
        : move.damage;
    var damage = applyWeaken(
      base,
      announced
          ? _effectsAtBlow(
              enemy,
              turnsAhead: lands - _roundsStarted,
              strike: plan.values.where((p) => p.payoff).firstOrNull,
            )
          : enemy.statusEffects,
    );
    // The sky dampens or feeds the enemy's element too (v1.208).
    damage = _groundDamage(damage, move.element, byParty: false, round: lands);
    damage = _sky.foeBlow(damage);
    // [plan]: the dice on the table strike first, and may send it under.
    final health = enemy.currentHealth -
        plan.values.fold<int>(0, (sum, p) => sum + p.shownOn(enemy)) -
        (announced ? _ticksBeforeBlow(enemy) : 0);
    if (enemy.hasAffix(EnemyAffix.frenzied) &&
        health < enemy.maxHealth * frenziedHealthThreshold) {
      damage = (damage * frenziedDamageMultiplier).round();
    }
    if (leaderStanding && !enemy.hasAffix(EnemyAffix.packLeader)) {
      damage = (damage * packLeaderAllyDamageMultiplier).round();
    }
    // Provoked by a heavy blow, or pressing a party that only defended
    // (v1.215, see enemy_response.dart).
    final answer = responseDamageMultiplier(
      provoked: enemy.provoked,
      pressing: enemy.pressing,
    );
    if (answer != 1.0) damage = (damage * answer).round();
    // A pact's curse, while it runs (see signs.dart); then the Tide and
    // the place's rule (context_rules.dart).
    // A beast tires (foe_kind.dart).
    return foeBlow(
      _length.rule.blow(
        _signs.enemyDamage(damage),
        lands,
        byParty: false,
        bossFight: _enemies.any((e) => isBossEnemy(e.enemyId, e.data)),
        enemyTideCap: _tideCap,
      ),
      enemy.data,
      lands,
      boss: isBossEnemy(enemy.enemyId, enemy.data),
    );
  }

  /// Whether this fight plays armour as a meter (combat/armour_meter.dart):
  /// a Tower fight its climb's switch, any other fight the story's switch.
  bool get _armourMeterOn => widget.modifiers.tower
      ? widget.modifiers.armourMeter
      : armourMeterStoryOn;

  /// [member]'s meter raised by [amount] armour, never past the cap.
  void _addArmourMeter(_PartyMember member, int amount) {
    member.armourMeter = armourMeterGained(
      member.armourMeter,
      amount,
      member.maxHealth,
      cap: _meterCapOf(member),
    );
  }

  /// [member]'s meter cap: half of max health, three quarters for a
  /// Bastion Carver holding Bedrock (carver_bastion.dart).
  int _meterCapOf(_PartyMember member) => bastionMeterCap(
        member.maxHealth,
        bedrock: member.isPlayer && _bastionKit.contains(BastionSkill.bedrock),
      );

  /// [member]'s meter once the dice on the table have played, as
  /// [_confirmRoll] fills it: a share of each heal that lands on [member]
  /// ([armourMeterFromHeal], whoever rolled it, [_healTargetFor]) and of
  /// [member]'s own Mana face ([armourMeterFromMana]), up to the cap. The
  /// block is added after, in the foes' turn ([armourMeterRaised]).
  /// Bastion's Ram, paid, halves the player's meter first when the die on
  /// the table strikes, as [_applyHeroCore] does before those gains.
  int _meterAfterPlannedFaces(
    _PartyMember member,
    Map<String, _FacePreview> previews,
  ) {
    var start = member.armourMeter;
    if (_bastionRam &&
        member.isPlayer &&
        (previews[member.id]?.result.damageDealt ?? 0) > 0) {
      start ~/= 2;
    }
    var gain = 0;
    for (final entry in previews.entries) {
      final preview = entry.value;
      final actor = _memberById(entry.key);
      if (actor == null) continue;
      if (entry.key == member.id && preview.result.manaGained > 0) {
        gain += armourMeterFromMana(preview.result.manaGained);
      }
      if (preview.healing > 0) {
        final healed = _roleOf(preview.result) == FaceRole.heal
            ? _healTargetFor(actor)
            : actor;
        if (healed.id == member.id) {
          gain += armourMeterFromHeal(preview.healing);
        }
      }
    }
    return armourMeterGained(
      start,
      gain,
      member.maxHealth,
      cap: _meterCapOf(member),
    );
  }

  /// [member]'s armour with no element's resist: what fills the meter as
  /// the fight opens (_mitigationFor less the resist).
  int _armourOf(_PartyMember member, Map<String, dynamic> items) =>
      _mitigationFor(member, '', items);

  /// How much of a hit of [element] [target]'s armor soaks: base armor,
  /// gear (with its stat scaling, alignment bonus and set/unique effects),
  /// an armed Iron Skin charm and the gear's resist to the element. Block
  /// comes on top of this.
  int _mitigationFor(
    _PartyMember target,
    String element,
    Map<String, dynamic> items,
  ) {
    final scaling = equipmentScalingBonusFor(
      target.equippedItemIds,
      items,
      strength: target.strength,
      dexterity: target.dexterity,
      constitution: target.constitution,
      intelligence: target.intelligence,
    );
    final aligned = alignmentGearBonusFor(
      target.equippedItemIds,
      items,
      _alignmentLabel,
    );
    return target.armor +
        equipmentBonusFor(target.equippedItemIds, items, 'armor') +
        scaling.armorBonus +
        aligned.armorBonus +
        target.gear.armor +
        (target.isPlayer && _ironSkinArmed ? _ironSkinArmorBonus : 0) +
        _elementalResist(element, target.equippedItemIds, items);
  }

  /// [member]'s block in the foes' turn: up already, or what the dice on the
  /// table would raise.
  int _plannedBlock(_PartyMember member, Map<String, _FacePreview> previews) {
    final planned = previews[member.id];
    return planned == null
        ? member.block
        : max(member.block, planned.block + (_spellBlock[member.id] ?? 0));
  }

  /// [member]'s armour meter as the foes' turn finds it: the dice on the table
  /// played, their block in it.
  int _meterAtFoesTurn(
    _PartyMember member,
    Map<String, _FacePreview> previews,
  ) =>
      armourMeterRaised(
        _meterAfterPlannedFaces(member, previews),
        _plannedBlock(member, previews),
        member.maxHealth,
        cap: _meterCapOf(member),
      );

  /// The telegraphed hit as it would land: [enemy]'s pending move against
  /// its target, less the target's armor, resist and block -- the block
  /// already up, or the one the dice on the table would raise. Null when
  /// nothing is telegraphed.
  /// The foes' first turn of an ambush (they strike before the party).
  bool get _isAmbushRound =>
      _condition == BattlefieldCondition.ambush && _roundsStarted <= 1;

  ({int raw, int net, int absorbed, int meter})? _expectedHit(
    _EnemyMember enemy,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
  ) {
    final pending = enemy.pendingMove;
    if (pending == null) return null;
    final target = _memberById(pending.targetId);
    if (target == null || target.isKnockedOut) return null;
    // The dice on the table from the moment they land: the landing beat
    // (_landing, before Reroll and Confirm come up) reads them as the foes'
    // bars already do (_roundPlan), so the hero's bar and the meter chip
    // don't show the read before the roll for that beat.
    final previews = _plannedFaces(skills, items);
    final raw = _incomingDamage(
      enemy,
      pending.move,
      leaderStanding: _leaderStanding,
      announced: true,
      plan: previews,
      mirrorFrom: previews.isEmpty
          ? null
          : previews.values.fold<int>(
              _bestHitThisRound,
              (best, p) => max(best, p.damage),
            ),
    );
    final block = _plannedBlock(target, previews);
    if (_armourMeterOn) {
      // The meter (armour_meter.dart): the element's resist cuts the blow,
      // the meter as it will stand in the foes' turn (this turn's block in
      // it) soaks the rest. [absorbed] is what the meter takes.
      final resist = _elementalResist(
            pending.move.element,
            target.equippedItemIds,
            items,
          ) +
          armourMeterFlatCut(_armourOf(target, items));
      final meter = _meterAtFoesTurn(target, previews);
      final cut = max(0, raw - resist);
      final soak = armourMeterSoak(cut, meter);
      return (
        raw: raw,
        net: soak.damage,
        absorbed: cut - soak.damage,
        meter: meter,
      );
    }
    final net = max(
      0,
      raw - block - _mitigationFor(target, pending.move.element, items),
    );
    return (raw: raw, net: net, absorbed: min(raw, block), meter: 0);
  }

  /// The acting members whose face as played this round (see
  /// [_playedFaces], [played] when already worked out) strikes: an Attack
  /// or a Skill face. What a pack fight aims, and what a surge lands on.
  Set<String> _strikerIds([Map<String, DiceFaceResult>? played]) => {
        for (final entry in (played ?? _playedFaces()).entries)
          if (entry.value.type == 'Attack' || entry.value.type == 'Skill')
            entry.key,
      };

  /// Who cashes in a ready momentum surge this round: the member the
  /// player picked, when their played face is a strike; otherwise the
  /// first acting member playing an Attack face, then a Skill face -- an
  /// Attack first, so the surge isn't spent on a skill face that only
  /// heals. [played] is [_playedFaces] when already worked out.
  String? _surgeRecipient([Map<String, DiceFaceResult>? played]) {
    if (_momentum < _momentumNeeded) return null;
    final faces = played ?? _playedFaces();
    final strikers = _strikerIds(faces);
    final picked = _surgeActorId;
    if (picked != null && strikers.contains(picked)) return picked;
    for (final actor in _actingParty) {
      if (faces[actor.id]?.type == 'Attack') return actor.id;
    }
    for (final actor in _actingParty) {
      if (strikers.contains(actor.id)) return actor.id;
    }
    return null;
  }

  /// Every acting member's [_FacePreview] for the faces on the table,
  /// keyed by member id: empty while the dice are still spinning. Walks
  /// the party in the confirm's own order so the momentum surge lands on
  /// the same strike it will land on.
  /// The hero's face on its target WITH the class bar's payoff, as Confirm
  /// will play it (the damage preview, #1745, UX-2): the face resolved with
  /// no random critical, then the payoff (heroPayoffDamage: the Tracker's
  /// Called Shot, the Inker's Flurry with its sure criticals at a full Edge
  /// and Twist the Knife, the Carver's Shoulder In and heavy blow), then
  /// the party's combos and the foe's armour unless the blow pierces. What
  /// is still left to chance (a critical roll, a dodge) is not counted: the
  /// sure minimum. [pierces]: the blow ignores armour; [payoff]: a full bar
  /// changed the number. Null before a roll, or when the hero plays no face.
  /// What the target makes of it (its weakness, its guard) is [_blowsLanding].
  /// [sum] keeps where the number comes from (strike_parts.dart).
  ({int damage, bool pierces, bool payoff})? _heroPayoffPreview(
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    AppLanguage lang, {
    StrikeLedger? sum,
  }) {
    final plan = _roundPlan(skills, items, lang);
    final heroes = _actingParty.where((m) => m.isPlayer);
    if (heroes.isEmpty) return null;
    final hero = heroes.first;
    final preview = plan.previews[hero.id];
    final face = _playedFaces()[hero.id];
    if (preview == null || face == null) return null;
    final target = preview.target;
    var raw = preview.result.damageDealt;
    if (sum != null) _sumStrike(sum, hero, face, raw, skills, items);
    final calledShot = raw > 0 && _tracker && trackerShotReady(_trackerAim);
    final flurry = raw > 0 && _core.core == ProfessionCore.flurry;
    final edge = flurry && _inker && inkerEdgeReady(_inkerEdge);
    // Each Flurry hit as Confirm resolves it (#1866): a full Edge makes both
    // sure criticals, the party's momentum the first alone.
    int? second;
    if (flurry) {
      if (edge) {
        raw = _resolveFor(
          hero,
          face,
          skills,
          items,
          lang,
          surge: true,
        ).damageDealt;
      }
      second = _resolveFor(
        hero,
        face,
        skills,
        items,
        lang,
        surge: edge,
      ).damageDealt;
    }
    final fury = raw > 0 && _core.core == ProfessionCore.fury;
    final heavy = fury && _core.fury >= furyMax;
    final verdict = raw > 0 &&
        _core.core == ProfessionCore.trail &&
        _core.verdict &&
        _core.has(Spec.corsairsEye);
    final dealt = heroPayoffDamage(
      raw,
      calledShot: calledShot,
      flurry: flurry,
      second: second,
      twist: edge &&
              inkerStarter('twist') &&
              target != null &&
              target.currentHealth * 2 < target.maxHealth
          ? inkerTwistDamage
          : 0,
      shoulder: fury ? _bastionShoulder : 0,
      heavyMultiplier: heavy
          ? (_core.has(Spec.lanternVanguard)
              ? vanguardHeavyMultiplier
              : furyHeavyMultiplier)
          : null,
      ram: fury && _bastionRam ? hero.armourMeter : 0,
      verdict: verdict ? _core.mods.verdict : null,
    );
    final pierces = calledShot ||
        verdict ||
        preview.result.extras.pierces ||
        (heavy &&
            (_core.has(Spec.lanternVanguard) ||
                (_carver && _carverOverflow == 0 && _carverEdgeOn)));
    final skied = face.type == 'Attack' || face.type == 'Skill'
        ? _sky.strike(dealt)
        : dealt;
    sum?.reach(StrikePart.calling, dealt);
    final combined = comboDamage(skied, plan.combos);
    sum?.reach(StrikePart.bonuses, combined);
    final damage =
        target == null || pierces || face.hasKeyword(FaceKeyword.pierce)
            ? combined
            : strikeDamageAfterAffixes(
                combined,
                face.type,
                armored: target.hasAffix(EnemyAffix.armored),
              );
    sum?.reach(StrikePart.foe, damage);
    return (
      damage: damage,
      pierces: pierces,
      payoff: calledShot || edge || heavy,
    );
  }

  /// Whether [enemy] could still resist [element] for all the party knows: a
  /// real element, never tried on it, no weakness of its, its card not read.
  bool _mayResist(_EnemyMember enemy, String element) {
    if (element.isEmpty ||
        element == 'None' ||
        enemy.triedElements.contains(element)) {
      return false;
    }
    final tier = _effectiveTierFor(enemy);
    return tier != TelegraphTier.category &&
        tier != TelegraphTier.full &&
        (ref.read(playerSessionProvider).enemyKillCounts[enemy.enemyId] ?? 0) ==
            0 &&
        !enemyWeaknesses(enemy.data).contains(element);
  }

  /// What a strike of [damage] on [target] takes off each foe it reaches, by
  /// foe key, the splash included (#1848): [_landHitOnEnemy] and
  /// [_splashFrom] worked out in their order, with nothing changed. A
  /// resistance the party does not know yet is left out, so the number never
  /// gives it away; with [sure] every element not tried on a foe yet counts
  /// as resisted, whether it is or not: the least the strike does. [health] and [guards] are the foes' as the round's
  /// earlier strikes leave them, and are moved on by this one; [edges] the
  /// Compact edges left ([edge]: this strike may spend one).
  Map<String, int> _blowsLanding(
    _EnemyMember target,
    int damage,
    String element, {
    required DiceFaceResult face,
    required SkillExtras extras,
    required Set<PartyCombo> combos,
    required bool pierce,
    required bool edge,
    required Map<String, int> health,
    required Map<String, int> guards,
    required List<int> edges,
    bool sure = false,
    StrikeLedger? sum,
  }) {
    final landed = <String, int>{};
    void land(
      _EnemyMember enemy,
      int blow, {
      bool edge = false,
      StrikeLedger? sum,
    }) {
      if (blow <= 0) return;
      var hit = blow + _rimeHitBonus(enemy, blow, spell: false);
      sum?.add(StrikePart.calling, hit - blow);
      final cold = hit;
      hit = _length.rule.blow(
        hit,
        _roundsStarted,
        byParty: true,
        element: element,
        bossFight: _enemies.any((e) => isBossEnemy(e.enemyId, e.data)),
      );
      sum?.add(StrikePart.bonuses, hit - cold);
      final secret = enemyResistances(enemy.data).contains(element) &&
          !_knownElementsFor(enemy).resist.contains(element);
      if (sure && _mayResist(enemy, element)) {
        hit = max(1, (hit * resistanceMultiplier).round());
      } else if (!secret) {
        hit = damageAfterElement(hit, enemy.data, element);
      }
      if (!pierce) {
        if (edge && guards[enemy.key]! > 0 && edges.first > 0) {
          edges.first--;
          guards[enemy.key] = 0;
        }
        final through = damageThroughGuard(hit, guards[enemy.key]!);
        guards[enemy.key] = through.guard;
        hit = through.damage;
        if (enemy.role != SquadRole.guard &&
            _enemies.any(
              (e) =>
                  e != enemy && health[e.key]! > 0 && e.role == SquadRole.guard,
            )) {
          hit -= (hit * guardCoverShare).round();
        }
      }
      health[enemy.key] = max(0, health[enemy.key]! - hit);
      landed[enemy.key] = (landed[enemy.key] ?? 0) + hit;
    }

    final blows = max(1, extras.strikes);
    for (var i = 0; i < blows; i++) {
      if (i > 0 && health[target.key]! <= 0) break;
      land(
        target,
        blows > 1 ? (damage / blows).round() : damage,
        edge: edge,
        sum: sum,
      );
    }
    if (sum != null) {
      // The blows rounded one by one, then what the foe makes of them.
      if (blows > 1) {
        sum.add(StrikePart.face, (damage / blows).round() * blows - damage);
      }
      sum.reach(StrikePart.foe, landed[target.key] ?? damage);
    }
    final share = extras.splashShare > 0
        ? extras.splashShare
        : face.hasKeyword(FaceKeyword.cleave)
            ? cleaveSplashShare
            : combos.contains(PartyCombo.volley)
                ? volleySplashShare
                : 0.0;
    final limit = extras.splashShare > 0 ? extras.splashTargets : 0;
    var reached = 0;
    if (share > 0) {
      for (final other in _enemies) {
        if (other.key == target.key || health[other.key]! <= 0) continue;
        if (limit > 0 && reached >= limit) break;
        reached++;
        land(other, (damage * share).round());
      }
    }
    return landed;
  }

  Map<String, _FacePreview> _previewRoll(
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    AppLanguage lang,
  ) =>
      _roundPlan(skills, items, lang).previews;

  _EnemyMember? _enemyByKey(String key) {
    for (final enemy in _enemies) {
      if (enemy.key == key) return enemy;
    }
    return null;
  }

  _EnemyMember? _firstLivingEnemy() {
    for (final enemy in _enemies) {
      if (enemy.isAlive) return enemy;
    }
    return null;
  }

  /// A single display string naming every enemy in this fight — the
  /// enemy's own name for a solo fight (unchanged from before packs
  /// existed), or every distinct name in the pack joined together, each
  /// prefixed with a "Nx " count when it appears more than once (e.g. "2x
  /// Harbor Rat, Dock Overseer").
  String _battleTitle() {
    if (_enemies.length == 1) {
      return _enemies.first.data['enemyName']?.toString() ??
          _enemies.first.enemyId;
    }
    final counts = <String, int>{};
    final order = <String>[];
    for (final enemy in _enemies) {
      final name = enemy.data['enemyName']?.toString() ?? enemy.enemyId;
      if (!counts.containsKey(name)) order.add(name);
      counts[name] = (counts[name] ?? 0) + 1;
    }
    return order
        .map(
          (name) => (counts[name] ?? 1) > 1 ? '${counts[name]}x $name' : name,
        )
        .join(', ');
  }

  /// Rolls [_banterChance] for a random active, still-conscious ally
  /// (other than [excludeId], so nobody reacts to their own crit, dodge or
  /// knockout) to say a short line from their own companions.json banter
  /// fields for [kind] — null whenever there's simply nobody around to
  /// react (a solo player, or every ally already knocked out), the line
  /// rolled against and missed, or the chosen companion has no line
  /// authored for this language/moment.
  _LogEntry? _rollBanter({required _BanterKind kind, String? excludeId}) {
    final candidates = _party
        .where((m) => !m.isPlayer && !m.isKnockedOut && m.id != excludeId)
        .toList();
    if (candidates.isEmpty || _random.nextDouble() >= _banterChance) {
      return null;
    }
    final speaker = candidates[_random.nextInt(candidates.length)];
    final companion = _companions[speaker.id] as Map<String, dynamic>?;
    if (companion == null) return null;
    final lang = ref.read(appLanguageProvider);
    final line = companion[_banterFieldFor(kind, lang)]?.toString();
    if (line == null || line.isEmpty) return null;
    return _LogEntry('${speaker.displayName}: "$line"', _LogKind.banter);
  }

  Map<String, dynamic> _availableSkillsFor(
    _PartyMember actor,
    Map<String, dynamic> skills,
  ) {
    return <String, dynamic>{
      for (final entry in skills.entries)
        if (((entry.value as Map<String, dynamic>)['isUnlocked'] as bool? ??
                false) ||
            actor.unlockedSkillIds.contains(entry.key))
          entry.key: applySkillTier(
            entry.value as Map<String, dynamic>,
            actor.skillTiers[entry.key] ?? 0,
            wardRanks: widget.modifiers.towerWardRanks,
            rankFloor: widget.modifiers.towerRankFloor,
            baseDamage: actor.baseDamage,
          ),
    };
  }

  /// Every party member able to act this round — conscious, and not
  /// currently Stunned (see status_effect.dart; a stunned member is
  /// skipped for the round entirely, announced in [_startPartyRound]).
  /// In Dexterity order, the quickest first (v1.213, see turn_order.dart).
  List<_PartyMember> get _actingParty => actingOrder(
        _party
            .where(
              (m) =>
                  !m.isKnockedOut &&
                  !isStunned(m.statusEffects) &&
                  !_sittingOut.contains(m.id),
            )
            .toList(),
        (m) => m.dexterity,
      );

  /// [member]'s place in this round's order (1 is first), or null when
  /// they act alone or not at all.
  int? _orderOf(_PartyMember member) {
    final acting = _actingParty;
    if (acting.length < 2) return null;
    final index = acting.indexWhere((a) => a.id == member.id);
    return index < 0 ? null : index + 1;
  }

  /// The fight as labelled lines for the feedback note (fight_snapshot.dart):
  /// lent to fightSnapshotProvider while the fight is open.
  Map<String, String> _snapshotNow() {
    final hero = _party.where((m) => m.isPlayer).firstOrNull;
    return fightSnapshotOf(
      round: _roundsStarted,
      foes: [
        for (final e in _enemies)
          FightSnapshotFoe(e.enemyId, e.currentHealth, e.maxHealth),
      ],
      heroHealth: hero?.currentHealth ?? 0,
      heroMaxHealth: hero?.maxHealth ?? 0,
      mana: _mana,
      maxMana: _maxMana,
      dice: [
        for (final m in _party)
          FightSnapshotDie(
            m.id,
            _currentFaces[m.id]?.faceName,
            held: _dieLocks.locked.contains(m.id),
          ),
      ],
      modifiers: widget.modifiers,
      anomaly: _anomaly?.anomaly.id,
      weather: _sky.kind.name,
      doctrine: _doctrine?.factionId,
      stage: _stage.name,
      contextRule: _length.rule.name,
      odds: hero == null ? null : heroOddsLine(heroCombatOdds(hero)),
      strike: hero == null || !_awaitingDecision || _rolling
          ? null
          : _shownPlan(
              ref.read(localizedDbProvider(skillsSchema)).value ?? const {},
              ref.read(localizedDbProvider(itemsSchema)).value ?? const {},
              ref.read(appLanguageProvider),
            ).previews[hero.id]?.parts?.toString(),
    );
  }
}
