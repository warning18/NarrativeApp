part of '../fight_screen.dart';

/// What the whole party's dice add up to this round, worked out without
/// the dice's luck: each acting member's [_FacePreview], the party combos
/// the faces make and the duo techniques that would fire.
class _RoundPlan {
  const _RoundPlan({
    required this.previews,
    required this.combos,
    required this.duos,
  });

  static const _RoundPlan empty =
      _RoundPlan(previews: {}, combos: {}, duos: []);

  final Map<String, _FacePreview> previews;
  final Set<PartyCombo> combos;
  final List<DuoTechnique> duos;
}

/// The dice's own rules (v1.182): keywords, party combos, duo techniques,
/// the enemies' tampering and Luck nudges.
extension _FightDiceRules on _FightScreenState {
  /// A rolled face of [actor]'s die as it lands this round: the player's
  /// skill pick, the player's strike signs, then the fight's tampering
  /// (see [_tampered]).
  DiceFaceResult _landedFace(_PartyMember actor, DiceFaceResult rawRoll) {
    final lang = ref.read(appLanguageProvider);
    final faces = actor.dieFaces;
    final face = applyFaceAssignment(
      rawRoll,
      rawRoll.faceIndex < faces.length ? faces[rawRoll.faceIndex] : null,
      actor.diceSkillAssignments[rawRoll.faceIndex.toString()],
      language: lang,
    );
    // The people skill (rules 39) shows the side or version it casts now.
    return _tampered(
        actor, _signedFace(actor, _peopleShown(actor, face)), lang);
  }

  /// [face] with the player's strike signs on it: an Attack face takes
  /// their keywords, and their element when it has none of its own. What
  /// the element and keywords do from there is the face's own business
  /// (the gear's elemental bonus, weaknesses, a Cleave's splash...).
  DiceFaceResult _signedFace(_PartyMember actor, DiceFaceResult face) {
    if (!actor.isPlayer || face.type != 'Attack') return face;
    var signed = face;
    // The Berserker's Attack faces are Pain strikes (specialisations.dart).
    if (_core.has(Spec.berserker)) {
      signed = signed.withKeywords({...signed.keywords, FaceKeyword.pain});
    }
    if (_signs.strikeKeywords.isNotEmpty) {
      signed =
          signed.withKeywords({...signed.keywords, ..._signs.strikeKeywords});
    }
    if (_signs.strikeElement.isNotEmpty && face.element == 'None') {
      signed = signed.withElement(_signs.strikeElement);
    }
    return signed;
  }

  /// [face]'s number with the player's guard, mend and spell signs on it
  /// (see SignEffects.guardValue and friends): their shares through the
  /// actor's banks, kept only when [keep] (the confirm, not a preview).
  DiceFaceResult _signedValue(_PartyMember actor, DiceFaceResult face,
      {bool keep = false}) {
    if (!actor.isPlayer || _signs.isEmpty) return face;
    return switch (face.type) {
      'Defend' => face.withValue(
          _signs.guardValue(face.value, bank: actor.guardBank, keep: keep)),
      'Heal' => face.withValue(_signs.mendValue(
          face.value, wisdomHealBonusFor(actor.wisdom),
          bank: actor.mendBank, keep: keep)),
      'Mana' => face.withValue(_signs.manaValue(face.value)),
      _ => face,
    };
  }

  /// [face] of [actor]'s die under the enemies' tampering this round: a
  /// Curse on the face, then a Silence over the round.
  DiceFaceResult _tampered(
      _PartyMember actor, DiceFaceResult face, AppLanguage lang) {
    if (_cursedFaces[actor.id]?.contains(face.faceIndex) ?? false) {
      face =
          cursedFace(face).withFaceName(rolledFaceName(cursedFace(face), lang));
    }
    if (_silenced && face.type == 'Skill') {
      final silenced = silencedFace(face);
      face = silenced.withFaceName(silenced.type == 'Empty'
          ? trFor(lang, 'silenced_face_label')
          : rolledFaceName(silenced, lang));
    }
    return face;
  }

  /// The member [actor]'s heal mends (heal_target.dart): the one picked
  /// with [_setHealTarget] while standing, else the most wounded standing
  /// member (the healer on a tie). Companions who aim on their own take the
  /// default.
  _PartyMember _healTargetFor(_PartyMember actor) {
    final pickedId = _healTargets[actor.id];
    final picked = pickedId == null || (_companionsAutoAim && !actor.isPlayer)
        ? null
        : _memberById(pickedId);
    if (picked != null && !picked.isKnockedOut) return picked;
    final i = defaultHealTarget([
      for (final m in _party) (current: m.currentHealth, max: m.maxHealth),
    ], _party.indexOf(actor));
    return i < 0 ? actor : _party[i];
  }

  /// Aims [actorId]'s heal at [memberId] for this round: the combat board
  /// (UX-2's) calls it when a heal die is pointed at a party member.
  void _setHealTarget(String actorId, String memberId) {
    if (_memberById(memberId) == null) return;
    _healTargets[actorId] = memberId;
  }

  /// A tap on [actorId]'s landed die (the user's lock rules, die_locks.dart):
  /// the first selects it (and aims [_selectedActorId] at it, so its target
  /// shows), the second locks it.
  DieTap _tapDie(String actorId) {
    final tap = _dieLocks.tap(actorId);
    if (tap == DieTap.selected) _selectedActorId = actorId;
    return tap;
  }

  /// Whether [actorId]'s lock can be released: locked, not frozen by a roll
  /// triggered since, and not a Steady face.
  bool _canReleaseDie(String actorId) =>
      _dieLocks.canRelease(actorId) && !_steadyActorIds.contains(actorId);

  /// Releases [actorId]'s lock (a double tap); false when it can't.
  bool _releaseDie(String actorId) =>
      _canReleaseDie(actorId) && _dieLocks.release(actorId);

  bool _isDieLocked(String actorId) => _dieLocks.locked.contains(actorId);

  /// Marks every member whose face just landed Steady: kept through the
  /// rerolls, and not to be released.
  void _noteSteadyFaces(Iterable<String> memberIds) {
    for (final id in memberIds) {
      final face = _currentFaces[id];
      if (face != null && face.hasKeyword(FaceKeyword.steady)) {
        _steadyActorIds.add(id);
        _lockedActorIds.add(id);
      } else {
        _steadyActorIds.remove(id);
      }
    }
  }

  /// [face] as [actor] plays it: an Echo copies [previous] (the face played
  /// before it this round), else what they played last round.
  DiceFaceResult _playedFor(_PartyMember actor, DiceFaceResult face,
      {DiceFaceResult? previous}) {
    if (!face.hasKeyword(FaceKeyword.echo)) return face;
    final source = previous ?? _lastPlayedFaces[actor.id];
    if (source == null) return face;
    final lang = ref.read(appLanguageProvider);
    final echoTag = ' (${trFor(lang, 'keyword_echo')})';
    // An echo of an echo is named once, not once a round.
    final name = source.faceName.endsWith(echoTag)
        ? source.faceName.substring(0, source.faceName.length - echoTag.length)
        : source.faceName;
    final copy = _tampered(
        actor,
        DiceFaceResult(
          faceIndex: face.faceIndex,
          faceName: name,
          type: source.type,
          value: source.value,
          linkedSkillID: source.linkedSkillID,
          element: source.element,
          channeledFrom: source.channeledFrom,
          keywords: {...source.keywords}..remove(FaceKeyword.echo),
        ),
        lang);
    return copy.withFaceName('${copy.faceName}$echoTag');
  }

  /// The faces the party plays this round, by member id in acting order:
  /// the landed faces, with an Echo copying the face played before it (the
  /// first in line repeats what they played last round). The copy plays
  /// under this round's tampering like any face that lands now: a Silence
  /// blanks a copied skill, a Curse on the Echo face makes it a Pain strike.
  Map<String, DiceFaceResult> _playedFaces() {
    final played = <String, DiceFaceResult>{};
    DiceFaceResult? previous;
    for (final actor in _actingParty) {
      final landed = _currentFaces[actor.id];
      if (landed == null) continue;
      final face = _playedFor(actor, landed, previous: previous);
      played[actor.id] = face;
      previous = face;
    }
    return played;
  }

  /// What Growth and Steady add to [face] for [actor] this round.
  int _flatBonusFor(_PartyMember actor, DiceFaceResult face) {
    var bonus = 0;
    if (face.hasKeyword(FaceKeyword.growth)) {
      bonus += (_growthUses['${actor.id}:${face.faceIndex}'] ?? 0) * growthStep;
    }
    if (face.hasKeyword(FaceKeyword.steady)) bonus += steadyBonus;
    return bonus;
  }

  /// The skills [actor] can cast with [face]: their own, plus the skill an
  /// Echo copied from someone else (at its base tier).
  Map<String, dynamic> _skillsForFace(
      _PartyMember actor, DiceFaceResult face, Map<String, dynamic> skills) {
    final own = _availableSkillsFor(actor, skills);
    if (face.type != 'Skill') return own;
    final id = _effectiveSkillId(face);
    if (own.containsKey(id) || !skills.containsKey(id)) return own;
    return {...own, id: skills[id]};
  }

  /// [face] resolved for [actor]: Growth and Steady on its number (or, on a
  /// skill, on its damage), Pain doubling a strike. A critical is rolled
  /// only when [rollCritical] (the confirm); [surge] forces one. [again]
  /// is the same face struck a second time (a Flurry): it rolls its own
  /// critical but spends nothing the first already spent (the signs'
  /// banked shares, the Relicbreaker's mana).
  PlayerActionResult _resolveFor(
    _PartyMember actor,
    DiceFaceResult face,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    AppLanguage lang, {
    required bool surge,
    bool rollCritical = false,
    bool again = false,
  }) {
    final keep = rollCritical && !again;
    final bonus = _flatBonusFor(actor, face);
    final basic =
        face.type == 'Attack' || face.type == 'Defend' || face.type == 'Heal';
    final played = _signedValue(
        actor, bonus > 0 && basic ? face.withValue(face.value + bonus) : face,
        keep: keep);
    final damage =
        _strikeBaseFor(actor, played, skills, items, bonus: bonus, keep: keep);
    // The Relicbreaker's mana makes a sure critical of the player's strike;
    // the Ledger Knife's misses raise the chance.
    final strike = played.type == 'Attack' || played.type == 'Skill';
    final sureCrit = keep &&
        actor.isPlayer &&
        strike &&
        _core.has(Spec.relicbreaker) &&
        _mana >= _core.mods.relicThreshold;
    if (sureCrit) _mana -= _core.mods.relicThreshold;
    final result = resolvePlayerFace(
      played,
      _skillsForFace(actor, played, skills),
      damage,
      language: lang,
      activeEffects: actor.statusEffects,
      wisdomHealBonus: wisdomHealBonusFor(actor.wisdom),
      wisdomManaBonus: wisdomManaBonusFor(actor.wisdom),
      luck: rollCritical
          ? actor.luck +
              (actor.isPlayer && _luckyCoinArmed ? _luckyCoinLuckBonus : 0)
          : 0,
      random: rollCritical ? _random : null,
      // The Inker's Edge strike: both Flurry hits are sure criticals.
      forceCritical: surge ||
          sureCrit ||
          (rollCritical &&
              actor.isPlayer &&
              strike &&
              _inker &&
              inkerEdgeReady(_inkerEdge)),
      alignmentLabel: _alignmentLabel,
      critChanceBonus: rollCritical
          ? actor.gear.critChance +
              perceptionCritBonus(actor.professionId, actor.perception) +
              (actor.isPlayer ? _core.ledgerChain : 0)
          : 0,
      // With the armour meter, a skill that strikes from armour (Bastion
      // Slam) reads the meter as it stands.
      armor: _armourMeterOn ? actor.armourMeter : actor.armor,
    );
    if (!played.hasKeyword(FaceKeyword.pain) || result.damageDealt <= 0) {
      return result;
    }
    final doubled = result.damageDealt * painDamageMultiplier;
    return PlayerActionResult(
      damageDealt: doubled,
      healingDone: result.healingDone,
      blockAmount: result.blockAmount,
      message: '${result.message} (${trFor(lang, 'keyword_pain')}: $doubled)',
      inflictedStatus: result.inflictedStatus,
      isCritical: result.isCritical,
      manaGained: result.manaGained,
      extras: result.extras,
    );
  }

  /// The Compact's riposte (rules 38): what its store adds to [actor]'s hit
  /// of [struck] (the hero's), 0 else. Read only: the preview and the hit
  /// add it; [_oathRiposteSpent] empties the store once the hit lands.
  int _oathRiposte(_PartyMember actor, int struck) {
    final oath = widget.modifiers.towerOath;
    if (oath == null || !actor.isPlayer || struck <= 0) return 0;
    return oath.riposteFrom(_oathStore);
  }

  /// The riposte's [bonus] rode a hit that [landed]: the store empties and
  /// the log says so. A hit that lands nothing (a raised guard soaks it
  /// whole) keeps the store for the next (QA's call, 29 December 2026).
  void _oathRiposteSpent(
      int bonus, int landed, List<_LogEntry> log, AppLanguage lang) {
    if (bonus <= 0 || landed <= 0) return;
    _oathStore = 0;
    _oathTally.riposte(bonus);
    log.add(_LogEntry(
        trFor(lang, 'tower_oath_riposte_struck_log')
            .replaceAll('{n}', '$bonus'),
        _LogKind.playerDamage));
  }

  /// [struck], a strike of [actor]'s, after the Tower oath's cost (rules 38:
  /// the Vigil's hits deal less, never under 1); the hero's alone.
  int _oathStruck(_PartyMember actor, int struck) {
    final oath = widget.modifiers.towerOath;
    return oath == null || !actor.isPlayer ? struck : oath.hitAfterCost(struck);
  }

  /// What [actor]'s damage is worth behind [played] before the face is
  /// resolved: [_totalDamageFor], Growth and Steady ([bonus]) on a skill, and
  /// the strike signs.
  int _strikeBaseFor(
    _PartyMember actor,
    DiceFaceResult played,
    Map<String, dynamic> skills,
    Map<String, dynamic> items, {
    required int bonus,
    bool keep = false,
  }) {
    final damage = _totalDamageFor(actor, played, skills, items) +
        (played.type == 'Skill' ? bonus : 0);
    // The player's strike signs: an Attack face's flat damage and its
    // share, and the low-health and first-round shares on any strike.
    if (!actor.isPlayer ||
        (played.type != 'Attack' && played.type != 'Skill')) {
      return damage;
    }
    final attack = played.type == 'Attack';
    return _signs.strikeBase(damage, played.value,
            attackFace: attack,
            bank: actor.strikeBank,
            keep: keep,
            percent: _signs.strikePercentFor(
              attackFace: attack,
              currentHealth: actor.currentHealth,
              maxHealth: actor.maxHealth,
              firstRound: _roundsStarted <= 1,
            )) +
        _oathBlowBonus(played);
  }

  /// The Dominion's oath (rules 38): what the hero's strike [face] gains (an
  /// Attack face's bonus, a Skill face's), 0 for another face or oath.
  int _oathBlowBonus(DiceFaceResult face) {
    final oath = widget.modifiers.towerOath;
    if (oath == null) return 0;
    return switch (face.type) {
      'Attack' => oath.attackBonus,
      'Skill' => oath.skillBonus,
      _ => 0,
    };
  }

  /// The parts of the hero's strike [face] up to [raw], the face resolved
  /// (strike_parts.dart), written in [sum].
  void _sumStrike(
    StrikeLedger sum,
    _PartyMember hero,
    DiceFaceResult face,
    int raw,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
  ) {
    final rolled = _currentFaces[hero.id];
    if (!sum.skillFace) {
      sum.add(StrikePart.face,
          rolled?.type == face.type ? rolled!.value : face.value);
    }
    final own = ref.read(playerSessionProvider).baseDamage;
    sum.add(StrikePart.rank, own);
    sum.add(StrikePart.bonuses, hero.baseDamage - own);
    // The perks' attack sits in the member's gear (fight_setup.dart).
    sum.add(
        StrikePart.gear,
        strikeGearFor(
          equippedItemIds: hero.equippedItemIds,
          items: items,
          element: _elementFor(face, _availableSkillsFor(hero, skills)),
          gearAttack: hero.gear.attackDamage - _perks.attackDamage,
          strength: hero.strength,
          dexterity: hero.dexterity,
          constitution: hero.constitution,
          intelligence: hero.intelligence,
          alignmentLabel: _alignmentLabel,
        ));
    if (sum.skillFace) {
      final base = _strikeBaseFor(hero, face, skills, items,
          bonus: _flatBonusFor(hero, face));
      sum.reach(StrikePart.bonuses, base);
      // The skill alone, before a Weaken, a momentum critical or Pain.
      sum.reach(
          StrikePart.face,
          resolvePlayerFace(face, _skillsForFace(hero, face, skills), base,
                  alignmentLabel: _alignmentLabel,
                  armor: _armourMeterOn ? hero.armourMeter : hero.armor)
              .damageDealt);
    }
    sum.reach(StrikePart.bonuses, raw);
  }

  FaceRole _roleOf(PlayerActionResult result) => faceRoleOf(
        damage: result.damageDealt,
        block: result.blockAmount,
        heal: result.healingDone,
        mana: result.manaGained,
      );

  /// Whether the face [actor] rolled this round is one of their die's own
  /// signature skill faces (and still casts it: a skill set over it since
  /// every face is a slot doesn't count).
  bool _onSignatureFace(_PartyMember actor) {
    final face = _currentFaces[actor.id];
    if (face == null || face.type != 'Skill') return false;
    if (face.faceIndex >= actor.dieFaces.length) return false;
    final raw = actor.dieFaces[face.faceIndex];
    return raw['type'] == 'Skill' &&
        (isSignatureFace(raw) || !isAssignableFace(raw)) &&
        face.linkedSkillID == (raw['linkedSkillID']?.toString() ?? '');
  }

  /// The duo techniques the acting companions' faces would fire now.
  List<DuoTechnique> _duosNow() => duosFiring([
        for (final actor in _actingParty)
          if (!actor.isPlayer)
            DuoCandidate(
              companionId: actor.id,
              approval: actor.approval,
              onSignatureFace: _onSignatureFace(actor),
            ),
      ]);

  /// The round as the screen shows it (#1745): [_roundPlan] with the hero's
  /// strike at what Confirm will deal (a full Fury, Edge or Aim counted in,
  /// and what the foe makes of it, the sure minimum). The rules around the preview (the Hex, a mirror)
  /// keep reading [_roundPlan]'s plain numbers.
  _RoundPlan _shownPlan(
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    AppLanguage lang,
  ) {
    final plan = _roundPlan(skills, items, lang);
    if (plan.previews.isEmpty) return plan;
    final played = _playedFaces();
    final heroId = _party.where((m) => m.isPlayer).firstOrNull?.id;
    // Where the hero's number comes from, kept as it is worked out.
    final sum = StrikeLedger(skillFace: played[heroId]?.type == 'Skill');
    final payoff = _heroPayoffPreview(skills, items, lang, sum: sum);
    // Each strike as it will land, in the round's order (#1848).
    final health = {for (final e in _enemies) e.key: e.currentHealth};
    final guards = {for (final e in _enemies) e.key: e.guard};
    final edges = [_edgeCharges];
    final previews = {...plan.previews};
    for (final actor in _actingParty) {
      final base = previews[actor.id];
      final face = played[actor.id];
      final target = base?.target;
      if (base == null || face == null) continue;
      // A face with no foe (a guard, a heal): the people rule's guard,
      // heal, ink and price are told all the same (rules 39).
      if (target == null) {
        final people =
            actor.isPlayer ? _peoplePreview(face, base.result) : null;
        if (people != null) {
          previews[actor.id] = base.withPayoff(
              (damage: base.damage, pierces: false, payoff: false),
              base.landed,
              base.sureLanded,
              parts: base.parts,
              selfCost: people.selfCost,
              healMore: people.heal,
              guardMore: people.guard,
              ink: people.ink);
        }
        continue;
      }
      final plain = (actor.isPlayer ? payoff : null) ??
          (
            damage: base.damage,
            pierces: base.result.extras.pierces,
            payoff: false
          );
      // The people skill (rules 39): a kept promise's bonus rides the
      // strike; the swell's and the debt's blows land after it.
      final people = actor.isPlayer ? _peoplePreview(face, base.result) : null;
      final blow = (people?.bonus ?? 0) > 0 || (people?.pierce ?? false)
          ? (
              damage: plain.damage + people!.bonus,
              pierces: plain.pierces || people.pierce,
              payoff: plain.payoff
            )
          : plain;
      final vanguard = actor.isPlayer &&
          blow.payoff &&
          _core.core == ProfessionCore.fury &&
          _core.has(Spec.lanternVanguard);
      Map<String, int> landing(
              Map<String, int> health, Map<String, int> guards, List<int> edges,
              {bool sure = false, StrikeLedger? sum}) =>
          _blowsLanding(
            target,
            blow.damage,
            vanguard
                ? vanguardElement
                : _elementFor(face, _skillsForFace(actor, face, skills)),
            face: face,
            extras: base.result.extras,
            combos: plan.combos,
            pierce: blow.pierces || face.hasKeyword(FaceKeyword.pierce),
            edge: actor.isPlayer,
            health: health,
            guards: guards,
            edges: edges,
            sure: sure,
            sum: sum,
          );
      final sureHealth = {...health}, sureGuards = {...guards};
      final sure = _peopleLanding(
          people,
          target,
          landing(sureHealth, sureGuards, [...edges], sure: true),
          sureHealth,
          sureGuards,
          sure: true);
      // The bar's word and colour ("HEAVY 20") are the Tower's and the
      // Descent's: a story fight shows the number alone.
      final said = (
        damage: blow.damage,
        pierces: blow.pierces,
        payoff: blow.payoff && widget.modifiers.tower,
      );
      final told = actor.isPlayer && payoff != null ? sum : null;
      previews[actor.id] = base.withPayoff(
          said,
          _peopleLanding(people, target,
              landing(health, guards, edges, sum: told), health, guards),
          sure,
          parts: told?.parts,
          selfCost: people?.selfCost ?? 0,
          healMore: people?.heal ?? 0,
          guardMore: people?.guard ?? 0,
          ink: people?.ink ?? 0);
    }
    return _RoundPlan(
      previews: previews,
      combos: plan.combos,
      duos: plan.duos,
    );
  }

  /// [_previewRoll] as the screen shows it (see [_shownPlan]).
  Map<String, _FacePreview> _previewShown(
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    AppLanguage lang,
  ) =>
      _shownPlan(skills, items, lang).previews;

  /// The round as the dice stand (see [_RoundPlan]).
  _RoundPlan _roundPlan(
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    AppLanguage lang,
  ) {
    if (_rolling || _currentFaces.isEmpty) return _RoundPlan.empty;
    final played = _playedFaces();
    final surgeTo = _surgeRecipient(played);
    final results = <String, PlayerActionResult>{};
    for (final actor in _actingParty) {
      final face = played[actor.id];
      if (face == null) continue;
      results[actor.id] = _resolveFor(actor, face, skills, items, lang,
          surge: actor.id == surgeTo);
    }
    final combos = partyCombosFor([for (final r in results.values) _roleOf(r)]);
    final previews = <String, _FacePreview>{};
    for (final actor in _actingParty) {
      final face = played[actor.id];
      final result = results[actor.id];
      if (face == null || result == null) continue;
      final isStrike = face.type == 'Attack' || face.type == 'Skill';
      final target = isStrike ? _strikeTargetFor(actor) : null;
      final dealt = _oathStruck(
          actor,
          comboDamage(
              isStrike ? _sky.strike(result.damageDealt) : result.damageDealt,
              combos));
      final damage = target == null
          ? dealt
          : face.hasKeyword(FaceKeyword.pierce)
              ? dealt
              : strikeDamageAfterAffixes(dealt, face.type,
                  armored: target.hasAffix(EnemyAffix.armored));
      // As the round will heal it, nothing counted (_healDealt).
      final healing = _healDealt(actor, face, result.healingDone, count: false);
      var block = result.blockAmount;
      if (block > 0 && _isTelegraphedTarget(actor)) {
        block *= _telegraphBraceMultiplier;
      }
      if (_condition == BattlefieldCondition.highGround && block > 0) {
        block = (block * highGroundBlockMultiplier).round();
      }
      if (actor.isPlayer) {
        block = _people?.machine?.guardOf(block, peek: true) ?? block;
      }
      previews[actor.id] = _FacePreview(
        result: result,
        target: target,
        damage: damage,
        healing: healing,
        block: block,
        surge: actor.id == surgeTo,
      );
    }
    return _RoundPlan(previews: previews, combos: combos, duos: _duosNow());
  }

  /// Plays the round's party combos that act after the faces: a Shield
  /// Wall's shared block and a Wellspring's mana (a Flank's and a Volley's
  /// damage, and a Shelter's heal, land with the faces in [_confirmRoll]).
  /// Returns the mana a Wellspring adds.
  int _applyAfterFaceCombos(
      Set<PartyCombo> combos, List<_LogEntry> entries, AppLanguage lang) {
    for (final combo in combos) {
      entries.add(_LogEntry(
        '${trFor(lang, comboLabelKey(combo))}! '
        '${trFor(lang, comboDescriptionKey(combo))}',
        _LogKind.playerBlock,
      ));
    }
    if (combos.contains(PartyCombo.shieldWall)) {
      var wall = 0;
      for (final member in _actingParty) {
        wall = max(wall, member.block);
      }
      for (final member in _party) {
        if (member.isKnockedOut) continue;
        member.block = max(member.block, wall);
        _fx(VfxStyle.shield, _memberAimKey(member.id), delayMs: 250);
      }
    }
    return combos.contains(PartyCombo.wellspring) ? wellspringMana : 0;
  }

  /// A Shelter: [healer]'s heal of [healing] on [healed] reaches every
  /// other party member standing (the healer too) at [shelterShare].
  void _shelterFrom(_PartyMember healer, _PartyMember healed, int healing,
      List<_LogEntry> entries, AppLanguage lang) {
    final share = (healing * shelterShare).round();
    if (share <= 0) return;
    for (final member in _party) {
      if (member.id == healed.id || member.isKnockedOut) continue;
      member.currentHealth =
          min(member.maxHealth, member.currentHealth + share);
      _fx(VfxStyle.heal, _memberAimKey(member.id),
          delayMs: 300, text: '+$share', textKind: VfxTextKind.heal);
    }
    entries.add(_LogEntry(
      trFor(lang, 'shelter_heals')
          .replaceAll('{name}', healer.displayName)
          .replaceAll('{n}', '$share'),
      _LogKind.playerHeal,
    ));
  }

  /// What a skill's [extras] do for its caster's side once its heal has
  /// landed: cleanse [caster], mend the whole party for [healing], fill the
  /// momentum. Returns the rerolls the skill grants the next round.
  int _applySkillExtrasOnCaster(_PartyMember caster, int healing,
      SkillExtras extras, List<_LogEntry> entries, AppLanguage lang) {
    final cleansed = extras.cleanse.isEmpty
        ? const <_PartyMember>[]
        : [
            for (final member in extras.healAll && extras.cleanse == 'All'
                ? _party.where((m) => !m.isKnockedOut)
                : [caster])
              if (member.statusEffects.isNotEmpty) member,
          ];
    for (final member in cleansed) {
      final after = extras.cleansed(member.statusEffects);
      if (after.length == member.statusEffects.length) continue;
      member.statusEffects = after;
      _fx(VfxStyle.radiance, _memberAimKey(member.id), delayMs: 300);
      entries.add(_LogEntry(
        trFor(lang, 'skill_cleansed').replaceAll('{name}', member.displayName),
        _LogKind.playerHeal,
      ));
    }
    if (extras.healAll && healing > 0) {
      for (final member in _party) {
        if (member.id == caster.id || member.isKnockedOut) continue;
        final before = member.currentHealth;
        member.currentHealth = min(member.maxHealth, before + healing);
        final gained = member.currentHealth - before;
        if (gained <= 0) continue;
        _fx(VfxStyle.heal, _memberAimKey(member.id),
            delayMs: 300, text: '+$gained', textKind: VfxTextKind.heal);
        entries.add(_LogEntry(
          trFor(lang, 'skill_party_mended')
              .replaceAll('{name}', member.displayName)
              .replaceAll('{n}', '$gained'),
          _LogKind.playerHeal,
        ));
      }
    }
    if (extras.chargesMomentum && _momentum < _momentumNeeded) {
      _momentum = _momentumNeeded;
      entries
          .add(_LogEntry(trFor(lang, 'momentum_ready_message'), _LogKind.info));
    }
    if (extras.bonusRolls > 0) {
      entries.add(_LogEntry(trFor(lang, 'skill_bonus_roll'), _LogKind.info));
    }
    return extras.bonusRolls;
  }

  /// A Cleave or a Volley: the rest of the enemies standing take [share] of
  /// [damage] (their guards and weaknesses count; a Pierce goes through the
  /// guards).
  void _splashFrom(
      _PartyMember actor,
      _EnemyMember target,
      int damage,
      double share,
      String element,
      bool pierce,
      List<_LogEntry> entries,
      AppLanguage lang,
      {int limit = 0,
      String logKey = 'splash_hits',
      DiceFaceResult? face,
      Map<String, dynamic> skills = const {},
      bool crit = false}) {
    final splash = (damage * share).round();
    if (splash <= 0) return;
    var reached = 0;
    for (final other in _enemies) {
      if (other.key == target.key || !other.isAlive) continue;
      // A chain stops after [limit] other enemies (0 = the whole pack).
      if (limit > 0 && reached >= limit) break;
      reached++;
      final landed = _landHitOnEnemy(other, splash, element, entries, lang,
          pierce: pierce);
      if (landed <= 0) continue;
      other.currentHealth = max(0, other.currentHealth - landed);
      // A chain's jump charges each foe it reaches (element_stacks.dart).
      if (element == 'Electricity') {
        _stacksOnHit(other, element, landed, entries, lang,
            strikerBase: actor.baseDamage, chained: true);
      }
      if (face != null) {
        _publishStrike(
            kind: FightHitKind.splash,
            actor: actor,
            face: face,
            skills: skills,
            target: other,
            amount: landed,
            crit: crit,
            element: element);
      }
      _bestHitThisRound = max(_bestHitThisRound, landed);
      _splashFx(other, landed, face: face, skills: skills, element: element);
      entries.add(_LogEntry(
        trFor(lang, logKey)
            .replaceAll('{name}', other.displayName)
            .replaceAll('{n}', '$landed'),
        _LogKind.playerDamage,
      ));
    }
  }

  /// Fires every duo technique the round's faces call for (see
  /// duo_techniques.dart), after the faces themselves.
  void _applyDuos(List<_LogEntry> entries, AppLanguage lang) {
    final french = lang == AppLanguage.fr;
    for (final duo in _duosNow()) {
      final first = _memberById(duo.first);
      final second = _memberById(duo.second);
      if (first == null || second == null) continue;
      final power = duoPower(first.baseDamage, second.baseDamage);
      final target = _strikeTargetFor(first) ??
          _strikeTargetFor(second) ??
          _firstLivingEnemy();
      entries.add(_LogEntry(
        '${duo.nameFor(french)}! ${duo.descriptionFor(french)}',
        _LogKind.phase,
      ));
      void strike(_EnemyMember enemy, int amount, {VfxStyle? style}) {
        if (!enemy.isAlive || amount <= 0) return;
        final landed = _landHitOnEnemy(enemy, amount, 'None', entries, lang);
        enemy.currentHealth = max(0, enemy.currentHealth - landed);
        _bestHitThisRound = max(_bestHitThisRound, landed);
        _fx(style ?? VfxStyle.heavySlash, _enemyAimKey(enemy.key),
            delayMs: 350, text: '-$landed', textKind: VfxTextKind.damage);
      }

      void mend(_PartyMember member, int amount) {
        if (member.isKnockedOut || amount <= 0) return;
        member.currentHealth =
            min(member.maxHealth, member.currentHealth + amount);
        _fx(VfxStyle.heal, _memberAimKey(member.id),
            delayMs: 350, text: '+$amount', textKind: VfxTextKind.heal);
      }

      switch (duo.effect) {
        case DuoEffect.stunBlow:
          if (target == null) break;
          strike(target, power, style: VfxStyle.quake);
          if (target.isAlive) {
            target.statusEffects = applyStatusEffect(
                target.statusEffects,
                const StatusEffect(
                    type: StatusEffectType.stun, remainingTurns: 1));
          }
        case DuoEffect.poisonCrit:
          if (target == null) break;
          final blow = criticalDamage(power);
          final before = target.currentHealth;
          strike(target, blow, style: VfxStyle.crit);
          final landed = before - target.currentHealth;
          if (target.isAlive) {
            target.statusEffects = applyStatusEffect(
                target.statusEffects,
                StatusEffect(
                    type: StatusEffectType.poison,
                    remainingTurns: duoPoisonTurns,
                    magnitude: max(3, landed ~/ 5)));
          }
        case DuoEffect.partyHeal:
          for (final member in _party) {
            if (member.isKnockedOut) continue;
            mend(member, (member.maxHealth * duoHealShare).round());
            member.statusEffects = [];
          }
        case DuoEffect.starfall:
          for (final enemy in [..._enemies]) {
            strike(enemy, (power * duoVolleyShare).round(),
                style: VfxStyle.volley);
          }
        case DuoEffect.weakenAll:
          for (final enemy in [..._enemies]) {
            strike(enemy, power ~/ 2, style: VfxStyle.shadow);
            if (enemy.isAlive) {
              enemy.statusEffects = applyStatusEffect(
                  enemy.statusEffects,
                  const StatusEffect(
                      type: StatusEffectType.weaken,
                      remainingTurns: duoWeakenTurns,
                      magnitude: duoWeakenPercent));
            }
          }
        case DuoEffect.partyWard:
          for (final member in _party) {
            if (member.isKnockedOut) continue;
            member.block += power ~/ 2;
            _fx(VfxStyle.stoneShield, _memberAimKey(member.id),
                delayMs: 350,
                text: '+${power ~/ 2}',
                textKind: VfxTextKind.block);
          }
        case DuoEffect.mercyShot:
          _PartyMember? worst;
          for (final member in _party) {
            if (member.isKnockedOut) continue;
            if (worst == null ||
                member.currentHealth / member.maxHealth <
                    worst.currentHealth / worst.maxHealth) {
              worst = member;
            }
          }
          if (worst != null) {
            mend(worst, (worst.maxHealth * duoMendShare).round());
          }
          if (target != null) strike(target, power, style: VfxStyle.arrow);
        case DuoEffect.bloodOath:
          if (target == null) break;
          final before = target.currentHealth;
          strike(target, (power * duoOathMultiplier).round(),
              style: VfxStyle.drain);
          final landed = before - target.currentHealth;
          mend(first, landed ~/ 4);
          mend(second, landed ~/ 4);
      }
    }
  }

  /// An enemy's Hex, Silence or Curse on the party's dice (see
  /// dice_tamper.dart), aimed at [targetId] for a Curse.
  void _applyTamper(_EnemyMember enemy, EnemyMoveResult move, String targetId,
      AppLanguage lang, int delay) {
    final key = _enemyAimKey(enemy.key);
    _fx(VfxStyle.voidRift, key, delayMs: delay);
    switch (move.tamper) {
      case DiceTamper.hex:
        _update(() {
          _hexPending = true;
          _log.add(_LogEntry(
              '${move.message} ${trFor(lang, 'tamper_hex_laid')}',
              _LogKind.enemyDamage));
        });
      case DiceTamper.silence:
        _update(() {
          _silencePending = true;
          _log.add(_LogEntry(
              '${move.message} ${trFor(lang, 'tamper_silence_laid')}',
              _LogKind.enemyDamage));
        });
      case DiceTamper.curse:
        var member = _memberById(targetId);
        if (member == null || member.isKnockedOut) {
          final conscious = _party.where((m) => !m.isKnockedOut).toList();
          if (conscious.isEmpty) return;
          member = conscious[_random.nextInt(conscious.length)];
        }
        final cursed = _cursedFaces.putIfAbsent(member.id, () => <int>{});
        final index = curseTargetFace(member.dieFaces.length, cursed, _random);
        final victim = member;
        // The Ember face lifts the Curse at once, while it lasts.
        if (index != null && victim.isPlayer && _emberCharges > 0) {
          _emberCharges--;
          _update(() => _log.add(_LogEntry(
                '${move.message} ${trFor(lang, 'sign_log_ember')}',
                _LogKind.playerHeal,
              )));
          _fx(VfxStyle.holyFire, _memberAimKey(victim.id),
              delayMs: delay + 200);
          return;
        }
        _update(() {
          if (index == null) {
            _log.add(_LogEntry(move.message, _LogKind.info));
            return;
          }
          cursed.add(index);
          final faceName = faceDisplayName(victim.dieFaces[index],
              assignedSkillId: victim.diceSkillAssignments[index.toString()],
              language: lang);
          _log.add(_LogEntry(
            '${move.message} ${trFor(lang, 'tamper_curse_laid').replaceAll('{name}', victim.displayName).replaceAll('{face}', faceName)}',
            _LogKind.enemyDamage,
          ));
        });
        _fx(VfxStyle.weaken, _memberAimKey(victim.id), delayMs: delay + 200);
      case DiceTamper.mirror:
      case null:
        _update(() => _log.add(_LogEntry(move.message, _LogKind.info)));
    }
  }

  /// A Hex laid last round rolls the best die of the party's first roll
  /// again (see [hexVictim]); a Steady die holds where it landed.
  void _springHex(Map<String, dynamic> skills, Map<String, dynamic> items) {
    if (!_hexPending) return;
    _hexPending = false;
    final lang = ref.read(appLanguageProvider);
    final plan = _roundPlan(skills, items, lang);
    final victimId = hexVictim({
      for (final entry in plan.previews.entries)
        if (!_steadyActorIds.contains(entry.key))
          entry.key: entry.value.damage +
              entry.value.healing +
              entry.value.block +
              entry.value.result.manaGained,
    });
    final victim = victimId == null ? null : _memberById(victimId);
    final before = victimId == null ? null : _currentFaces[victimId];
    if (victim == null || before == null || victim.dieFaces.isEmpty) return;
    final again = _landedFace(victim, rollDie(victim.dieFaces, _random));
    _fx(VfxStyle.voidRift, _memberAimKey(victim.id), delayMs: 100);
    _update(() {
      _currentFaces[victim.id] = again;
      // A climb begun before the December fixes keeps its Hex (#1824): both
      // faces for the Drawer and the Carver; since, _rollDice pays every
      // calling for the face that stays.
      if (!widget.modifiers.towerDecFixes) {
        if (_drawer && victim.isPlayer) _drawerPourFace(victim, again);
        if (_carver && victim.isPlayer) _carverCarveFace(again, skills);
      }
      // Rolled again, the die is kept only if it lands Steady now.
      _lockedActorIds.remove(victim.id);
      _noteSteadyFaces([victim.id]);
      _autoAssignTargets();
      _log.add(_LogEntry(
        trFor(lang, 'tamper_hex_sprung')
            .replaceAll('{name}', victim.displayName)
            .replaceAll('{from}', before.faceName)
            .replaceAll('{to}', again.faceName),
        _LogKind.enemyDamage,
      ));
    });
  }

  /// A Luck nudge: [actor]'s landed die turns to its opposite face (see
  /// nudgedFaceIndex) and is kept.
  void _nudge(_PartyMember actor) {
    if (!_awaitingDecision || _rolling || _over || _nudgesLeft <= 0) return;
    final face = _currentFaces[actor.id];
    final faces = actor.dieFaces;
    if (face == null || faces.isEmpty) return;
    final opposite = nudgedFaceIndex(face.faceIndex, faces.length);
    if (opposite == null) return;
    final flipped = _landedFace(actor, faceFromJson(faces[opposite], opposite));
    final lang = ref.read(appLanguageProvider);
    _fx(VfxStyle.crit, _memberAimKey(actor.id));
    _update(() {
      _nudgesLeft--;
      _currentFaces[actor.id] = flipped;
      // The face pays the calling's meter as a rolled one does (#1824). At
      // the top of the Aim a nudge is a steady hand: nothing scatters, and
      // the strike it turns to is the Called Shot.
      if (widget.modifiers.tower &&
          !(_tracker && trackerShotReady(_trackerAim))) {
        _faceLanded(actor, flipped,
            ref.read(localizedDbProvider(skillsSchema)).value ?? const {});
      }
      _lockedActorIds.add(actor.id);
      _noteSteadyFaces([actor.id]);
      _autoAssignTargets();
      _log.add(_LogEntry(
        trFor(lang, 'nudge_log')
            .replaceAll('{name}', actor.displayName)
            .replaceAll('{from}', face.faceName)
            .replaceAll('{to}', flipped.faceName),
        _LogKind.info,
      ));
    });
  }

  /// The face opposite [actor]'s landed one, as it would land -- what a
  /// nudge would give (shown before spending it). Null when there is none
  /// to turn to (the middle face of an odd die).
  DiceFaceResult? _nudgePreview(_PartyMember actor) {
    final face = _currentFaces[actor.id];
    final faces = actor.dieFaces;
    if (face == null || faces.isEmpty) return null;
    final opposite = nudgedFaceIndex(face.faceIndex, faces.length);
    if (opposite == null) return null;
    return _landedFace(actor, faceFromJson(faces[opposite], opposite));
  }

  // --- The hero's profession core (profession_cores.dart) -----------------

  /// The ranger's Trail: the next face of the die drawn as a deck.
  /// The Second Broadside (step 3c): once a fight, a face that would not
  /// strike goes back, and the Trail draws again.
  DiceFaceResult _trailFace(List<Map<String, dynamic>> faces) {
    final deck = _core.deckFor(faces.length, _random);
    // The practice fight's fixed faces, dealt first (once).
    if (_practiceLeft.isNotEmpty) {
      deck.preset(_practiceLeft);
      _practiceLeft.clear();
    }
    var index = deck.draw();
    final type = faces[index]['type']?.toString() ?? '';
    if (_core.has(Spec.secondBroadside) &&
        !_core.broadsideUsed &&
        type != 'Empty' &&
        !faceStrikes(type)) {
      _core.broadsideUsed = true;
      _core.broadsideFired = true;
      index = deck.draw();
    }
    _core.firstOfRun = deck.drewFirst;
    _core.verdict = deck.drewVerdict;
    // The face a reroll would deal now (the next-face tile, the Tracker's
    // scatter warning): the one after this, not the one just dealt.
    final ahead = deck.peekAhead(1);
    if (ahead.isNotEmpty) _core.aheadIndex = ahead.first;
    return faceFromJson(faces[index], index);
  }

  /// The practice fight's next fixed face (EncounterModifiers.practiceFaces).
  DiceFaceResult _practiceFace(List<Map<String, dynamic>> faces) {
    final index = _practiceLeft.removeAt(0).clamp(0, faces.length - 1);
    return faceFromJson(faces[index], index);
  }

  /// The ranger sees the face the Trail deals next.
  void _noteTrailAhead(List<_LogEntry> entries, AppLanguage lang) {
    if (_core.core != ProfessionCore.trail) return;
    final hero = _party.where((m) => m.isPlayer && !m.isKnockedOut);
    final faces =
        hero.isEmpty ? const <Map<String, dynamic>>[] : hero.first.dieFaces;
    if (faces.isEmpty) return;
    // The Returned see two faces ahead (spec_variants.dart).
    final ahead = _core
        .deckFor(faces.length, _random)
        .peekAhead(_core.has(Spec.fenGuide) ? _core.mods.trailSight : 1);
    // The fight screen's "next face" tile shows the first of them.
    if (ahead.isNotEmpty) _core.aheadIndex = ahead.first;
    String nameOf(int index) {
      final assigned = hero.first.diceSkillAssignments['$index'];
      return assigned != null && assigned.isNotEmpty
          ? skillDisplayName(assigned, language: lang)
          : faces[index]['faceName']?.toString() ?? '';
    }

    final name = [
      for (final index in ahead)
        if (nameOf(index).isNotEmpty) nameOf(index),
    ].join(', ');
    if (name.isEmpty) return;
    entries.add(_LogEntry(
        trFor(lang, 'trail_ahead_log').replaceAll('{face}', name),
        _LogKind.info));
  }

  /// The bar's big hit of this round, for its number and its flare (see
  /// [_payoffWord]).
  void _markPayoff(String wordKey, Color color) {
    // Story fights stay as they were: the Tower only.
    if (!widget.modifiers.tower) return;
    _payoffWord = tr(ref, wordKey).toUpperCase();
    _payoffColor = Color.lerp(color, Colors.white, 0.4);
    _payoffFlare.value++;
  }

  /// The hero's core on the round's results: Flurry's second strike, Fury's
  /// heavy blow, the Ash Well's doubled mana.
  void _applyHeroCore(
    Map<String, DiceFaceResult> played,
    Map<String, PlayerActionResult> results,
    Map<String, dynamic> skills,
    Map<String, dynamic> items,
    AppLanguage lang,
    List<_LogEntry> entries,
  ) {
    final heroes = _actingParty.where((m) => m.isPlayer);
    _core
      ..heavy = false
      ..crits = 0
      ..piercing = false;
    _payoffWord = null;
    _payoffColor = null;
    if (heroes.isEmpty) return;
    final hero = heroes.first;
    final face = played[hero.id];
    var result = results[hero.id];
    if (face == null || result == null) return;
    // The Tracker's Called Shot (tracker_core.dart): at the top of the Aim
    // the strike hits harder and Pierces; Hobble slows its target.
    if (_tracker && trackerShotReady(_trackerAim) && result.damageDealt > 0) {
      result = coreResult(result,
          damage: (result.damageDealt * trackerCalledShot).round());
      results[hero.id] = result;
      _core.piercing = true;
      _trackerAim = 0;
      _trackerTick.value++;
      _markPayoff('aim_label', Palette.aimGreen);
      if (trackerStarter('hobble')) {
        final key = _selectedTargets[hero.id];
        final picked = key == null ? null : _enemyByKey(key);
        final foe =
            picked != null && picked.isAlive ? picked : _firstLivingEnemy();
        if (foe != null) {
          foe.statusEffects = applyWeakenOver(foe.statusEffects, pitchSlow);
        }
      }
    }
    switch (_core.core) {
      case ProfessionCore.flurry:
        if (result.damageDealt <= 0) return;
        final edgeStrike = _inker && inkerEdgeReady(_inkerEdge);
        final second = _resolveFor(hero, face, skills, items, lang,
            surge: false, rollCritical: true, again: true);
        // The Pitch Hand: the second hit slows its target (step 3c).
        _core.pitched = _core.has(Spec.pitchHand) && second.damageDealt > 0;
        // Each hit's critical: the Ledger Knife's chain, the Relicbreaker's
        // mana (specialisations.dart).
        int hit(PlayerActionResult r) {
          if (!r.isCritical) {
            if (_core.has(Spec.ledgerKnife)) {
              _core.ledgerChain += _core.mods.ledgerStep;
            }
            return r.damageDealt;
          }
          _core.crits++;
          if (!_core.has(Spec.ledgerKnife)) return r.damageDealt;
          if (_core.mods.critsSteal) _core.gold += ledgerStealGold;
          if (!_core.mods.chainKept) _core.ledgerChain = 0;
          return ledgerCritical(r.damageDealt);
        }

        // The Inker's Edge strike: Twist the Knife on a foe below half;
        // Low Blow Weakens it; the Edge is spent (inker_core.dart).
        var twist = 0;
        if (edgeStrike) {
          final key = _selectedTargets[hero.id];
          final picked = key == null ? null : _enemyByKey(key);
          final foe =
              picked != null && picked.isAlive ? picked : _firstLivingEnemy();
          if (foe != null) {
            if (inkerStarter('twist') &&
                foe.currentHealth * 2 < foe.maxHealth) {
              twist = inkerTwistDamage;
            }
            if (inkerStarter('lowblow')) {
              foe.statusEffects = applyWeakenOver(
                  foe.statusEffects,
                  const StatusEffect(
                      type: StatusEffectType.weaken,
                      remainingTurns: 1,
                      magnitude: inkerLowBlowPercent));
            }
          }
          _inkerEdge = 0;
          _inkerTick.value++;
          _markPayoff('edge_label', Palette.edgeSteel);
        }
        result = coreResult(result,
            damage: flurryDamage(hit(result), hit(second)) + twist,
            // Either hit's critical is the blow's (QA: the second's alone
            // went unsaid).
            critical: result.isCritical || second.isCritical,
            mana: result.manaGained +
                (_core.has(Spec.relicbreaker)
                    ? _core.crits * _core.mods.relicMana
                    : 0));
        // The Ember Sisters: the mana of a critical hit heals too.
        if (_core.has(Spec.relicbreaker) &&
            _core.mods.relicHealShare > 0 &&
            _core.crits > 0) {
          hero.currentHealth = min(
              hero.maxHealth,
              hero.currentHealth +
                  (hero.maxHealth * _core.mods.relicHealShare * _core.crits)
                      .round());
        }
        entries
            .add(_LogEntry(trFor(lang, 'flurry_log'), _LogKind.playerDamage));
      case ProfessionCore.fury:
        if (result.damageDealt <= 0) return;
        // Bastion's Shoulder In: the strike leans on the meter.
        if (_bastionShoulder > 0) {
          result =
              coreResult(result, damage: result.damageDealt + _bastionShoulder);
          _bastionShoulder = 0;
        }
        if (_core.fury >= furyMax) {
          result = coreResult(result,
              damage: (result.damageDealt *
                      (_core.has(Spec.lanternVanguard)
                          ? vanguardHeavyMultiplier
                          : furyHeavyMultiplier))
                  .round());
          _core.fury = 0;
          _carverChanged();
          _core.heavy = true;
          _markPayoff('fury_heavy', Palette.flame);
          // The Lantern Vanguard's heavy blow is Fire and Pierces; the
          // Carver's True Edge (a starter): a heavy blow in a round with no
          // overflow Pierces.
          _core.piercing = _core.has(Spec.lanternVanguard) ||
              (_carver && _carverOverflow == 0 && _carverEdgeOn);
          entries.add(
              _LogEntry(trFor(lang, 'fury_heavy_log'), _LogKind.playerDamage));
        } else if (!_carver) {
          // The Carver carved this face as it landed (fight_rounds.dart).
          _addFury(entries, lang);
        }
        // Bastion's Ram: the whole meter on the strike; the meter halves.
        if (_bastionRam) {
          _bastionRam = false;
          result =
              coreResult(result, damage: result.damageDealt + hero.armourMeter);
          hero.armourMeter ~/= 2;
        }
      case ProfessionCore.ashWell:
        if (result.manaGained <= 0) return;
        result = coreResult(result,
            mana: result.manaGained *
                (_drawer ? drawerAshWellMultiplier : ashWellManaMultiplier));
      case ProfessionCore.trail:
        // Corsair's Eye: the Verdict counts double and Pierces.
        if (!_core.verdict ||
            !_core.has(Spec.corsairsEye) ||
            result.damageDealt <= 0) {
          return;
        }
        result = coreResult(result,
            damage: (result.damageDealt * _core.mods.verdict).round());
        _core.piercing = true;
        entries.add(
            _LogEntry(trFor(lang, 'spec_verdict_log'), _LogKind.playerDamage));
      case ProfessionCore.watchfire:
      case ProfessionCore.none:
        return;
    }
    results[hero.id] = result;
  }

  /// The specialisations on the hero's strike that landed [landed] on
  /// [target] (specialisations.dart): the Vanguard's heal against an Evil
  /// foe, the Fever Blade's Rot, the Trapwright's stun, the Fen Guide's
  /// poison.
  void _applySpecsOnHit(_PartyMember hero, _EnemyMember target, int landed,
      List<_LogEntry> entries, AppLanguage lang) {
    if (landed <= 0) return;
    final mods = _core.mods;
    if (_core.heavy && _core.has(Spec.lanternVanguard)) {
      if (isEvilFoe(target.data)) {
        final heal = (landed * mods.vanguardEvilHeal).round();
        if (heal > 0) {
          hero.currentHealth = min(hero.maxHealth, hero.currentHealth + heal);
          entries.add(_LogEntry(
              trFor(lang, 'spec_vanguard_heal_log').replaceAll('{n}', '$heal'),
              _LogKind.playerHeal));
        }
      }
      // The Inquisition: the heavy blow weakens.
      if (mods.vanguardWeakens && target.isAlive) {
        target.statusEffects =
            applyStatusEffect(target.statusEffects, specWeaken);
        entries.add(_LogEntry(
            _statusInflictedMessage(specWeaken, target.displayName, lang),
            _LogKind.info));
      }
    }
    if (!target.isAlive) return;
    if (_core.pitched) {
      _core.pitched = false;
      target.statusEffects = applyStatusEffect(target.statusEffects, pitchSlow);
      entries.add(_LogEntry(
          _statusInflictedMessage(pitchSlow, target.displayName, lang),
          _LogKind.info));
    }
    if (_core.has(Spec.feverBlade) && _core.crits > 0) {
      for (var i = 0; i < _core.crits; i++) {
        target.statusEffects =
            mods.withRotOf(target.statusEffects, (landed / 2).round());
      }
      entries.add(_LogEntry(
          trFor(lang, 'spec_rot_log')
              .replaceAll('{name}', target.displayName)
              .replaceAll('{n}', '${poisonDamageFor(target.statusEffects)}'),
          _LogKind.info));
    }
    // The Verdict's trap: the Scaffolders take a second foe, the
    // Quarrymen break the guard.
    if (_core.verdict && _core.has(Spec.trapwright)) {
      final caught = [
        target,
        ..._enemies.where((e) => !identical(e, target)),
      ].where((e) => e.isAlive).take(mods.stunTargets);
      for (final e in caught) {
        e.statusEffects = applyStatusEffect(e.statusEffects, mods.stun);
        if (mods.trapBreaksGuard) e.guard = 0;
        entries.add(_LogEntry(
            _statusInflictedMessage(mods.stun, e.displayName, lang),
            _LogKind.info));
      }
    }
    if (_core.firstOfRun && _core.has(Spec.fenGuide)) {
      final poison = mods.fenPoisonFor((landed / 2).round());
      target.statusEffects = applyStatusEffect(target.statusEffects, poison);
      entries.add(_LogEntry(
          _statusInflictedMessage(poison, target.displayName, lang),
          _LogKind.info));
      // The Heron's Wake: and slows.
      if (mods.fenSlows) {
        target.statusEffects =
            applyStatusEffect(target.statusEffects, specWeaken);
      }
    }
  }

  /// The Stitch-Thrust (step 3c): [over], healed past full, strikes the
  /// first enemy standing.
  void _stitchThrust(int over, List<_LogEntry> entries, AppLanguage lang) {
    if (!_core.has(Spec.stitchThrust)) return;
    final hit = stitchThrust(over);
    final enemy = _firstLivingEnemy();
    if (hit <= 0 || enemy == null) return;
    final dealt = _landHitOnEnemy(enemy, hit, 'None', entries, lang);
    entries.add(_LogEntry(
        trFor(lang, 'spec_stitch_log')
            .replaceAll('{n}', '$dealt')
            .replaceAll('{name}', enemy.displayName),
        _LogKind.playerDamage));
  }

  /// One more Fury for the warrior, said when it is full.
  void _addFury(List<_LogEntry> entries, AppLanguage lang) {
    if (_core.fury >= furyMax) return;
    _core.fury++;
    _carverChanged();
    if (_core.fury == furyMax) {
      entries.add(_LogEntry(trFor(lang, 'fury_full_log'), _LogKind.info));
    }
  }

  /// The cleric's heal of [healing] from the die: it burns the enemy the
  /// cleric faces, and what heals past full feeds the Watchfire.
  void _watchfireOnHeal(_PartyMember actor, int healing,
      List<_LogEntry> entries, AppLanguage lang,
      {_PartyMember? healed}) {
    // What heals past full on the member mended feeds the fire.
    final mended = healed ?? actor;
    _core.fire = fireAfterHeal(
        fire: _core.fire,
        healing: healing,
        currentHealth: mended.currentHealth,
        maxHealth: mended.maxHealth,
        beacon: _core.has(Spec.beacon));
    final key = _selectedTargets[actor.id];
    final picked = key == null ? null : _enemyByKey(key);
    final first =
        picked != null && picked.isAlive ? picked : _firstLivingEnemy();
    // Under the Beacon the burn strikes every enemy (specialisations.dart).
    final targets = _core.has(Spec.beacon)
        ? _enemies.where((e) => e.isAlive).toList()
        : [if (first != null) first];
    if (targets.isEmpty) return;
    // The Kindler's heals burn once, not twice (kindler_core.dart).
    final raw = (healing *
            (_kindler ? kindlerHealBurnShare : watchfireHealBurnShare) *
            (_core.has(Spec.beacon) ? _core.mods.beaconBurn : 1))
        .round();
    for (final target in targets) {
      // The Beacon's burn is Light (specialisations.dart).
      final burn = _burnsLight
          ? _landHitOnEnemy(target, raw, beaconElement, entries, lang,
              pierce: true)
          : raw;
      target.currentHealth = max(0, target.currentHealth - burn);
      target.damageThisRound += burn;
      entries.add(_LogEntry(
          trFor(lang, 'watchfire_burn_log')
              .replaceAll('{name}', target.displayName)
              .replaceAll('{n}', '$burn'),
          _LogKind.playerDamage));
    }
    _ashenHand(raw, entries, lang);
  }

  /// The Ashen Hand: a burn of the fire ([burned]) gives a mana, mends the
  /// cleric a share of it and lifts an affliction (specialisations.dart).
  void _ashenHand(int burned, List<_LogEntry> entries, AppLanguage lang) {
    if (!_core.has(Spec.ashenHand)) return;
    _mana = min(_maxMana, _mana + ashenManaPerBurn);
    final hero = _party.where((m) => m.isPlayer);
    if (hero.isNotEmpty) {
      final h = hero.first;
      h.currentHealth = min(h.maxHealth,
          h.currentHealth + (burned * _core.mods.ashenMend).round());
      if (h.statusEffects.isNotEmpty) {
        h.statusEffects =
            h.statusEffects.skip(_core.mods.ashenCleanse).toList();
      }
    }
    entries.add(_LogEntry(trFor(lang, 'spec_ashen_log'), _LogKind.mana));
  }

  /// What is left of the Watchfire burns the first enemy standing. Returns
  /// true when that ends the fight.
  bool _burnWatchfire(List<_LogEntry> entries, AppLanguage lang) {
    _longVigil(entries, lang);
    _tribunalRefill(entries, lang);
    if (_core.fire <= 0) return false;
    final first = _firstLivingEnemy();
    final targets = _core.has(Spec.beacon)
        ? _enemies.where((e) => e.isAlive).toList()
        : [if (first != null) first];
    final raw = (watchfireBurn(_core.fire) *
            (_core.has(Spec.beacon) ? _core.mods.beaconBurn : 1))
        .round();
    // The Wickwardens keep the fire one round more, once it is fed.
    if (_core.mods.fireLingers &&
        _core.has(Spec.beacon) &&
        !_core.fireLingered) {
      _core.fireLingered = true;
    } else {
      // Bank the Coals (a Kindler starter): a quarter of the fire stays.
      _core.fire = _kindler && kindlerStarter('coals')
          ? kindlerCoalsLeft(_core.fire)
          : 0;
      _core.fireLingered = false;
    }
    if (_kindler) {
      // Sanctuary (a Kindler starter): the round's burn heals.
      if (kindlerStarter('sanctuary')) {
        for (final hero in _party.where((m) => m.isPlayer)) {
          hero.currentHealth =
              min(hero.maxHealth, hero.currentHealth + kindlerSanctuaryHeal);
        }
      }
      _kindlerTick.value++;
    }
    if (targets.isEmpty) return false;
    for (final target in targets) {
      final burn = _burnsLight
          ? _landHitOnEnemy(target, raw, beaconElement, entries, lang,
              pierce: true)
          : raw;
      final before = target.currentHealth;
      target.currentHealth = max(0, target.currentHealth - burn);
      // The burn's number for the page (display only).
      _events.burn(FightWatchfireBurnEvent(
          target: _foeTarget(target),
          amount: before - target.currentHealth,
          light: _burnsLight,
          round: _roundsStarted));
      entries.add(_LogEntry(
          trFor(lang, 'watchfire_round_log')
              .replaceAll('{name}', target.displayName)
              .replaceAll('{n}', '$burn'),
          _LogKind.playerDamage));
    }
    _ashenHand(raw, entries, lang);
    return _enemies.every((e) => !e.isAlive);
  }

  /// The Censer Mage: [overflow] mana past full burns the first enemy
  /// standing, the mage's strike per point (specialisations.dart).
  void _censerBurn(int overflow, List<_LogEntry> entries, AppLanguage lang) {
    if (overflow <= 0 || !_core.has(Spec.censerMage)) return;
    final hero = _party.where((m) => m.isPlayer && !m.isKnockedOut);
    final target = _firstLivingEnemy();
    if (hero.isEmpty || target == null) return;
    final burn = _core.mods.censerBurnFor(overflow, hero.first.baseDamage);
    target.currentHealth = max(0, target.currentHealth - burn);
    // The Inquisition's smoke weakens.
    if (_core.mods.censerWeakens && target.isAlive) {
      target.statusEffects =
          applyStatusEffect(target.statusEffects, specWeaken);
    }
    entries.add(_LogEntry(
        trFor(lang, 'spec_censer_log')
            .replaceAll('{name}', target.displayName)
            .replaceAll('{n}', '$burn'),
        _LogKind.playerDamage));
  }

  /// The Long Vigil mends the cleric above half health as the round turns
  /// (specialisations.dart).
  void _longVigil(List<_LogEntry> entries, AppLanguage lang) {
    if (!_core.has(Spec.longVigil)) return;
    final hero = _party.where((m) => m.isPlayer && !m.isKnockedOut);
    if (hero.isEmpty) return;
    final mend =
        _core.mods.vigilMend(hero.first.currentHealth, hero.first.maxHealth);
    if (mend <= 0) return;
    hero.first.currentHealth += mend;
    entries.add(_LogEntry(
        trFor(lang, 'spec_vigil_log').replaceAll('{n}', '$mend'),
        _LogKind.playerHeal));
  }

  /// The fire's burns are Light under the Beacon, and the Road Exorcists'.
  bool get _burnsLight =>
      _core.has(Spec.beacon) ||
      (_core.has(Spec.ashenHand) && _core.mods.ashenLight);

  /// What a cold clan leaves of the specialisations it gave (v5.2 step 3,
  /// specsByStanding), said as the fight begins: halved ones play every
  /// other round, sleeping ones not at all.
  List<_LogEntry> _specStandingNotes(AppLanguage lang) {
    final session = ref.read(playerSessionProvider);
    final clans = ref.read(clanDataProvider);
    final infos = ref.read(offerTablesProvider).specs;
    final french = lang == AppLanguage.fr;
    return [
      for (final id in session.specIds)
        if (specNamed(id) case final spec? when coreOfSpec(spec) == _core.core)
          if (specStrengthAt(
                  session.politics.standingOf(clanOfSpec(spec), clans))
              case final strength when strength != SpecStrength.full)
            _LogEntry(
                trFor(
                        lang,
                        strength == SpecStrength.half
                            ? 'spec_halved_log'
                            : 'spec_asleep_log')
                    .replaceAll('{spec}', infos[id]?.nameFor(french) ?? id)
                    .replaceAll('{clan}',
                        clans.faction(clanOfSpec(spec))?.nameFor(lang) ?? ''),
                _LogKind.info),
    ];
  }

  /// The Tribunal: once a fight, from the fourth round, an empty Well is
  /// filled by a third (spec_variants.dart).
  void _tribunalRefill(List<_LogEntry> entries, AppLanguage lang) {
    if (!_core.has(Spec.censerMage) ||
        !_core.mods.wellRefill ||
        _core.wellRefilled ||
        _roundsStarted < tribunalFromRound ||
        _mana > 0) {
      return;
    }
    _core.wellRefilled = true;
    _mana = _core.mods.wellRefillOf(_maxMana);
    entries.add(_LogEntry(trFor(lang, 'spec_tribunal_log'), _LogKind.mana));
  }

  /// The variants on a kill (spec_variants.dart): the Brig-Born's heal,
  /// the Drowned Debt's new run of the Trail, the Barkbleeders' Rot passed
  /// on to the next foe.
  void _feedSpecKills(List<_LogEntry> entries, AppLanguage lang) {
    final mods = _core.mods;
    final heroes = _party.where((m) => m.isPlayer && !m.isKnockedOut);
    for (final enemy in _enemies) {
      if (enemy.isAlive || !_core.fallen.add(enemy.key)) continue;
      if (heroes.isEmpty) continue;
      final hero = heroes.first;
      if (_core.has(Spec.berserker) && mods.killHealShare > 0) {
        final heal = min(hero.maxHealth - hero.currentHealth,
            (hero.maxHealth * mods.killHealShare).round());
        if (heal > 0) {
          hero.currentHealth += heal;
          entries.add(_LogEntry(
              trFor(lang, 'sign_log_kill_heal').replaceAll('{n}', '$heal'),
              _LogKind.playerHeal));
        }
      }
      if (_core.has(Spec.corsairsEye) && mods.killReshuffles) {
        _core._deck?.reshuffle();
      }
      final rot = poisonDamageFor(enemy.statusEffects);
      if (_core.has(Spec.feverBlade) && mods.rotPasses && rot > 0) {
        final next = _firstLivingEnemy();
        if (next != null) {
          next.statusEffects = withRot(next.statusEffects, rot, share: 1);
          entries.add(_LogEntry(
              trFor(lang, 'spec_rot_log')
                  .replaceAll('{name}', next.displayName)
                  .replaceAll('{n}', '${poisonDamageFor(next.statusEffects)}'),
              _LogKind.info));
        }
      }
    }
  }
}
