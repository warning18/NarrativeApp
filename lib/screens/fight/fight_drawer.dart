part of '../fight_screen.dart';

/// The Drawer's orientations in the fight (drawer_rime.dart; the core is
/// fight_rounds.dart's _drawerPourFace), and the pool's listenable for the
/// mana meter.
///
/// Rime: a pour that lands the pool exactly on the cost of an Ice spell the
/// Drawer knows chills the foe that hits hardest and can still freeze (once
/// a round; the user's pick, trigger (a)); a pour past the top melts every
/// foe's Chill; the Chill holds (a boss's falls); a foe is never frozen by
/// the Drawer two turns running; its ice holds against its own Shatter;
/// Brittle, Rime Bite, Glass Shards and Absolute Zero.
///
/// No hold (the user, 16 December): every Mana face pours the moment it
/// lands, and a pour past the top costs its melt.
extension _FightDrawer on _FightScreenState {
  /// The foes a Rime landing or spell can still freeze this round.
  bool _rimeCanFreeze(_EnemyMember e) =>
      e.isAlive &&
      !_resistsStacks(e) &&
      !isFrozen(e.statusEffects) &&
      !rimeFrozenLastRound(e, _roundsStarted);

  /// A boss, or a foe with phases: it resists the freeze.
  bool _resistsStacks(_EnemyMember e) =>
      isBossEnemy(e.enemyId, e.data) || e.phases.isNotEmpty;

  /// The costs of the Ice spells the Drawer knows (Rime's landing).
  List<int> _rimeIceCosts() {
    final session = ref.read(playerSessionProvider);
    return [
      for (final id in _drawerKnownSpellIds(session))
        if (_spells[id]?.element == 'Ice') _spellCost(_spells[id]!),
    ];
  }

  /// The spells a Drawer knows in this fight: its own, and Rime's first
  /// build while the orientations are not offered yet (the trial kit).
  List<String> _drawerKnownSpellIds(PlayerSession session) => [
        ...session.knownSpellIds,
        if (_rime)
          for (final id in rimeTrialSpellsAt(widget.modifiers.towerFloor))
            if (!session.knownSpellIds.contains(id)) id,
      ];

  /// After a pour that left [overflow] past the top: Rime's melt, or its
  /// landing (once a round).
  void _rimeAfterPour(int overflow) {
    if (!_rime) return;
    if (overflow > 0) {
      for (final e in _enemies) {
        e.statusEffects = rimeMelt(e.statusEffects);
      }
      return;
    }
    if (_rimeLanded ||
        !rimeLandingOf(_mana, _maxMana, overflow, iceCosts: _rimeIceCosts())) {
      return;
    }
    _rimeLanded = true;
    final living = _enemies.where((e) => e.isAlive).toList();
    if (rimeLandingChillsAll) {
      for (final e in living) {
        _rimeChillFoe(e, rimeExactChill);
      }
    } else {
      final open = living.where(_rimeCanFreeze).toList();
      if (open.isNotEmpty) {
        _rimeChillFoe(
          open.reduce((a, b) => a.damage >= b.damage ? a : b),
          rimeExactChill,
        );
      }
    }
  }

  /// Lays [power] of the Drawer's Chill on [e] (a foe frozen last round
  /// stays at the cap), then Absolute Zero when the fight's Chill reaches
  /// it.
  void _rimeChillFoe(_EnemyMember e, int power) {
    if (!e.isAlive) return;
    final outcome = rimeChill(
      e.statusEffects,
      power,
      resists: _resistsStacks(e),
      frozenLastRound: rimeFrozenLastRound(e, _roundsStarted),
    );
    e.statusEffects = outcome.effects;
    for (final event in statusEventsOf(
      _foeTarget(e),
      outcome.events,
      _roundsStarted,
    )) {
      _events.status(event);
    }
    _rimeChillLaid += power;
    if (_rimeSkills.contains(DrawerRimeSkill.absoluteZero) &&
        !_rimeZeroUsed &&
        _rimeChillLaid >= rimeAbsoluteZeroChill) {
      _rimeZeroUsed = true;
      for (final f in _enemies.where(_rimeCanFreeze).toList()) {
        f.statusEffects = rimeChill(
          f.statusEffects,
          rimeFreezeStacks,
          resists: false,
          frozenLastRound: false,
        ).effects;
      }
    }
  }

  /// What a hit of the Drawer's of [landed] adds on [e]: Brittle on a
  /// Frozen foe, Rime Bite per Chill for a [spell].
  int _rimeHitBonus(_EnemyMember e, int landed, {required bool spell}) {
    if (!_rime || landed <= 0) return 0;
    var bonus = 0;
    if (_rimeSkills.contains(DrawerRimeSkill.brittle) &&
        isFrozen(e.statusEffects)) {
      bonus += (landed * rimeBrittleShare).round();
    }
    if (spell && _rimeSkills.contains(DrawerRimeSkill.rimeBite)) {
      bonus += stacksOf(e.statusEffects, StatusEffectType.chill);
    }
    return bonus;
  }

  /// After the Drawer's own Shatter of [amount] on [e]: its ice holds, and
  /// Glass Shards splashes half on the other foes.
  void _rimeAfterShatter(_EnemyMember e, int amount) {
    if (!_rime) return;
    e.statusEffects = rimeAfterOwnShatter(e.statusEffects);
    if (!_rimeSkills.contains(DrawerRimeSkill.glassShards)) return;
    final splash = amount ~/ 2;
    if (splash <= 0) return;
    for (final other in _enemies) {
      if (identical(other, e) || !other.isAlive) continue;
      other.currentHealth = max(0, other.currentHealth - splash);
    }
  }

  /// Tells the pool's listeners the pool moved.
  void _drawerChanged() {
    if (_drawer) _drawerTick.value++;
  }
}
