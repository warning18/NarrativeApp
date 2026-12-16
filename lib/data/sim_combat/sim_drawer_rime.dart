part of '../sim_combat.dart';

// The Drawer's Rime in the simulated fight (drawer_rime.dart): the pour's
// engine (an exact landing chills every foe, a pour past the top melts),
// the bot's held pour, the Drawer's Chill, Brittle, Rime Bite, Glass
// Shards and Absolute Zero.

/// What the spell cast reads of the fight's Rime ([_castSpellIfWorth]).
class _RimeHooks {
  const _RimeHooks(this.fight);
  final _SimFight fight;

  /// Whether [e] can still be frozen by the Drawer this round, and is
  /// worth it: not the foe the hero's die will strike (a physical hit
  /// shatters the ice, and the skipped turn with it).
  bool canFreeze(_SimEnemy e) =>
      e.isAlive &&
      (rimeIceHolds || !identical(e, fight.dieTarget())) &&
      !e.resistsStacks &&
      !isFrozen(e.statusEffects) &&
      !rimeFrozenLastRound(e, fight.rounds);

  /// Lays [power] of the Drawer's Chill on [e].
  void chill(_SimEnemy e, int power) => fight.rimeChillFoe(e, power);

  /// What a spell adds on [e]: Brittle on a Frozen foe, Rime Bite per
  /// Chill.
  int spellBonus(_SimEnemy e, int amount) =>
      fight.rimeHitBonus(e, amount) +
      (fight.rimeSkills.contains(DrawerRimeSkill.rimeBite)
          ? stacksOf(e.statusEffects, StatusEffectType.chill)
          : 0);
}

extension _SimFightRime on _SimFight {
  /// The foe the hero's die strikes this round: the squad's focus or the
  /// first standing; Rime's bot lines pick around a freeze (QA's spec):
  /// rime-lock strikes a foe that is not Frozen, rime-shatter a Frozen one.
  _SimEnemy? dieTarget() {
    final plain = on('squad') ? _focusTarget(ens) : firstLiving();
    if (!rime || simRimeLine.isEmpty) return plain;
    final living = ens.where((e) => e.isAlive).toList();
    final frozen = living.where((e) => isFrozen(e.statusEffects)).toList();
    final thawed = living.where((e) => !isFrozen(e.statusEffects)).toList();
    if (simRimeLine == 'lock' && thawed.isNotEmpty) return thawed.first;
    if (simRimeLine == 'shatter' && frozen.isNotEmpty) return frozen.first;
    return plain;
  }

  /// The pour the die's Mana face would make (its first; 0 with none).
  int rimeExpectedPour() {
    for (final f in c.diceFaces) {
      if (f['type'] == 'Mana') {
        return drawerPourOf(s.manaValue((f['value'] as num?)?.toInt() ?? 0),
            wisdomManaBonusFor(c.wisdom));
      }
    }
    return 0;
  }

  /// The hooks the spell cast reads, when Rime plays.
  _RimeHooks? get rimeHooks => rime ? _RimeHooks(this) : null;

  /// Whether the bot holds a pour of [mana]: one that would pass the top
  /// while a foe has Chill to melt (else the part that fits is worth more).
  bool rimeHolds(int mana) => _tally(
      'held',
      rime &&
          c.mana + mana > c.maxMana &&
          (simRimeHoldsAll ||
              ens.any((e) =>
                  e.isAlive &&
                  stacksOf(e.statusEffects, StatusEffectType.chill) > 0)));

  bool _tally(String key, bool happened) {
    if (happened) simDrawerCount(key);
    return happened;
  }

  /// After a pour that left [overflow] past the top: the melt, or an exact
  /// landing's Chill on every foe (once a round).
  void rimeAfterPour(int overflow) {
    if (!rime) return;
    if (overflow > 0) {
      _tally(
          'melt',
          ens.any((e) =>
              e.isAlive &&
              stacksOf(e.statusEffects, StatusEffectType.chill) > 0));
      for (final e in ens) {
        e.statusEffects = rimeMelt(e.statusEffects);
      }
      return;
    }
    final iceCosts = [
      for (final s in c.knownSpells)
        if (s.element == 'Ice') s.manaCost,
    ];
    if (rimeExactUsed) {
      _tally('miss-used', true);
      return;
    }
    if (!rimeLandingOf(c.mana, c.maxMana, overflow, iceCosts: iceCosts)) {
      // Why the pour did not land (QA's log): no Ice spell known, or the
      // pool off every Ice cost.
      _tally(iceCosts.isEmpty ? 'miss-noice' : 'miss-off', true);
      return;
    }
    rimeExactUsed = true;
    _tally('exact', true);
    // The Ice cost the landing matched (QA's log: which costs play).
    _tally('land@${c.mana}', true);
    final living = ens.where((e) => e.isAlive).toList();
    if (rimeLandingChillsAll) {
      for (final e in living) {
        rimeChillFoe(e, rimeExactChill);
      }
    } else {
      final hooks = _RimeHooks(this);
      final open = living.where(hooks.canFreeze).toList();
      if (open.isNotEmpty) {
        rimeChillFoe(open.reduce((a, b) => a.damage >= b.damage ? a : b),
            rimeExactChill);
      }
    }
  }

  /// Lays [power] of the Drawer's Chill on [e] (a foe Frozen last round
  /// stays at the cap), then Absolute Zero when the fight's Chill reaches
  /// it.
  void rimeChillFoe(_SimEnemy e, int power) {
    if (!e.isAlive) return;
    final wasFrozen = isFrozen(e.statusEffects);
    e.statusEffects = rimeChill(e.statusEffects, power,
            resists: e.resistsStacks,
            frozenLastRound: rimeFrozenLastRound(e, rounds))
        .effects;
    _tally('freeze', !wasFrozen && isFrozen(e.statusEffects));
    rimeChillLaid += power;
    if (rimeSkills.contains(DrawerRimeSkill.absoluteZero) &&
        !rimeZeroUsed &&
        rimeChillLaid >= rimeAbsoluteZeroChill) {
      rimeZeroUsed = true;
      for (final f in ens.where((f) => f.isAlive).toList()) {
        if (f.resistsStacks || isFrozen(f.statusEffects)) continue;
        f.statusEffects = rimeChill(f.statusEffects, rimeFreezeStacks,
                resists: false, frozenLastRound: rimeFrozenLastRound(f, rounds))
            .effects;
      }
    }
  }

  /// Brittle: what a hit of [amount] by the hero adds on [e].
  int rimeHitBonus(_SimEnemy e, int amount) => rime &&
          rimeSkills.contains(DrawerRimeSkill.brittle) &&
          isFrozen(e.statusEffects)
      ? (amount * rimeBrittleShare).round()
      : 0;

  /// Glass Shards: a Shatter of [amount] on [struck] splashes half on the
  /// other foes.
  void rimeShards(_SimEnemy struck, int amount) {
    if (!rime || !rimeSkills.contains(DrawerRimeSkill.glassShards)) return;
    final splash = amount ~/ 2;
    if (splash <= 0) return;
    for (final e in ens) {
      if (identical(e, struck) || !e.isAlive) continue;
      e.health = max(0, e.health - splash);
    }
  }
}
