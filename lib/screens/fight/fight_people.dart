part of '../fight_screen.dart';

// The peoples' skills in the app's fight (rules 39, people_core.dart), as
// the simulator plays them (sim_people.dart): the troll's rolls by day and
// night, the goblin's versions and explosion, the naga's swell, the
// human's word and the voidkin's debt.

/// The hero's people face as the preview counts it (rules 39): a kept
/// promise's bonus on the strike, the blows that land after it (the swell's,
/// the debt's: hit, element, through guard), what the hero pays himself.
typedef _PeoplePreview = ({
  int bonus,
  List<(int, String, bool)> blows,
  int selfCost,
});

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
  void _peopleSetup(Map<String, Map<String, String>> assignments) {
    if (!widget.modifiers.tower) return;
    for (final faces in assignments.values) {
      for (final id in faces.values) {
        final rule = peopleRuleOfSkillId(id);
        if (rule == null) continue;
        _peopleOpen(rule);
        _peopleApiOpen(id);
        return;
      }
    }
    // A card covers the troll's face: its sky still turns, each turn.
    final hero = _party.where((m) => m.isPlayer).firstOrNull;
    for (final id in hero?.unlockedSkillIds ?? const <String>[]) {
      if (peopleRuleOfSkillId(id) != PeopleRule.troll) continue;
      _peopleOpen(PeopleRule.troll).covered = true;
      _peopleApiOpen(id);
      return;
    }
  }

  /// The rule's fight state, with what the climb carried in.
  PeopleFight _peopleOpen(PeopleRule rule) {
    final p = _people = PeopleFight(rule);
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
      swellExtra: () => peopleSwellExtraOf(widget.modifiers.sky),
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
      _log.add(_LogEntry(
          trFor(ref.read(appLanguageProvider), 'people_vow_made_log'),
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

  /// The hero's turn opens ([lost]: they sit it out): day or night, the
  /// swell rising, a promise armed.
  void _peopleOpenTurn(bool lost, List<_LogEntry> entries, AppLanguage lang,
      Map<String, dynamic> skills, Map<String, dynamic> items) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return;
    _peopleSkills = skills;
    p.openTurn(lost: lost);
    if (p.rule == PeopleRule.troll) peopleTrollNightLeft = p.skyNight;
    _peopleTick.value++;
    if (p.rule == PeopleRule.troll) {
      entries.add(_LogEntry(
          trFor(lang, p.night ? 'people_night_log' : 'people_day_log'),
          _LogKind.info));
    }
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
    final base = face == null || face.type != 'Skill'
        ? null
        : peopleBaseSkillId(face.linkedSkillID);
    if (face == null || base == null) return null;
    played[hero.id] = face.withLinkedSkillID(p.faceSkillId(base));
    final cast = p.cast(roll: _random.nextDouble);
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
    final vow = p.judgeVow(strikes: result.damageDealt > 0);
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

  /// After the round's blows: the swell's and the debt's blows on the
  /// hero's foe (the debt's through guard, then its borrowing), the
  /// goblin's explosion on everyone (the hero never below 1).
  void _peopleAfter(
      PeopleCast? cast, List<_LogEntry> entries, AppLanguage lang) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null || cast == null) return;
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
          trFor(lang, 'people_explode_log')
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
  _PeoplePreview? _peoplePreview(DiceFaceResult face, int dealt) {
    final p = _people;
    final hero = _peopleHero;
    if (p == null || hero == null) return null;
    final own =
        face.type == 'Skill' && peopleBaseSkillId(face.linkedSkillID) != null;
    var bonus = 0, cost = 0;
    final blows = <(int, String, bool)>[];
    // An armed promise meets this face, as _peopleVow judges it.
    if (p.rule == PeopleRule.human && p.promiseArmed) {
      if (dealt > 0) {
        bonus = p.wordBonusNext;
      } else {
        cost += peopleVowBroken;
      }
    }
    if (own && p.rule == PeopleRule.naga) {
      blows.add((p.swellHitNow, 'Water', false));
    }
    if (own && p.rule == PeopleRule.voidkin) {
      blows.add((p.debtBlowNow, 'Void', true));
      cost += min(p.debtBorrowNext, max(0, hero.currentHealth - 1));
    }
    if (bonus == 0 && cost == 0 && blows.isEmpty) return null;
    return (bonus: bonus, blows: blows, selfCost: cost);
  }

  /// [landed] with [people]'s blows landed after the strike, on [target] or,
  /// if the strike felled it, the first foe standing (as _strikeTargetFor),
  /// [health] and [guards] moved as they land.
  Map<String, int> _peopleLanding(_PeoplePreview? people, _EnemyMember target,
      Map<String, int> landed, Map<String, int> health, Map<String, int> guards,
      {bool sure = false}) {
    if (people == null || people.blows.isEmpty) return landed;
    final out = {...landed};
    for (final (hit, element, pierce) in people.blows) {
      final foe = (health[target.key] ?? 0) > 0
          ? target
          : _enemies.where((e) => (health[e.key] ?? 0) > 0).firstOrNull;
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
    return out;
  }
}
