part of '../sim_combat.dart';

// The goblin's machine in the simulator (goblin_machine.dart, rules 40), as
// the app's fight plays it, and the bot that decides when to fire.

/// Studies: a machine's cards whatever the climb took; null, the climb's.
GoblinKit? simGoblinKit;

/// The bot buys a spare part when it brings its plan, with this many coins.
int simGoblinBuysFrom = 6;

/// Studies: the bot fires from this many parts (at most the maximum);
/// 0, never.
int simGoblinFireAt = 3;

/// The bot plays by the situation in place of [simGoblinFireAt]: three parts
/// are its plan; it builds a fourth while it stands well and the foes hold
/// more health than the shot, and fires two when a big blow or low health
/// presses.
bool simGoblinSituation = false;

/// The bot reads the fight: it fires sooner when the shot fells the foe its
/// die would leave standing, and keeps its parts when its die alone ends the
/// fight.
bool simGoblinReads = true;

extension _SimGoblin on _SimFight {
  /// The face kept adds its parts (the spare die's adds none).
  void _goblinAssemble(DiceFaceResult face) {
    final m = people?.machine;
    if (m == null || spareTurn) return;
    final own = _peopleFace(face);
    final gained = m.assemble(ownFace: own);
    final meant = m.facePartsOf(own);
    _peopleStat('parts', gained);
    if (gained < meant) _peopleStat('partsLost', meant - gained);
  }

  /// The hero's turn, before the die: the bot fires or builds.
  void _goblinTurn() {
    final m = people?.machine;
    if (m == null || stunned) return;
    _peopleStat('machineTurns');
    // A spare part, when it makes the shot the plan wants.
    if (m.canBuy && m.coins >= simGoblinBuysFrom && m.parts == 2) {
      m.buy();
      _peopleStat('bought');
    }
    if (!m.canFire || simGoblinFireAt <= 0 || _foesStanding == 0) return;
    if (!_goblinFires(m)) return;
    _peopleStat('fired${m.parts}');
    final shot = m.fire(random.nextDouble);
    if (shot == null) return;
    _peopleStat('fired');
    if (shot.backfired) _peopleStat('backfired');
    _goblinPlay(shot);
  }

  bool _goblinFires(GoblinMachine m) {
    final blow = c.casterDamage(items, 'None', itemSets: itemSets);
    final aim = dieTarget();
    if (simGoblinReads &&
        m.calling != 'cleric' &&
        _foesStanding == 1 &&
        aim != null &&
        blow >= aim.health + aim.guard) {
      return false;
    }
    final shot = m.shotOf(backfired: false);
    final ready = simGoblinSituation
        ? _goblinPressed(m, shot)
        : m.parts >= min(simGoblinFireAt, m.maxParts);
    switch (m.calling) {
      case 'cleric':
        // What it heals past full is block: worth it once the plan is met,
        // or sooner when the hero is low and all of it heals.
        final missing = c.maxHealth - c.currentHealth;
        return ready ||
            (simGoblinReads &&
                c.currentHealth * 4 < c.maxHealth &&
                missing >= shot.heal);
      case 'mage':
        return ready && c.maxMana - c.mana >= shot.ink;
      case 'rogue':
        return ready &&
            (simGoblinFireAt == 1 && !simGoblinSituation ||
                ens.any((e) =>
                    e.isAlive &&
                    !e.statusEffects.any((s) =>
                        s.type == StatusEffectType.poison &&
                        s.magnitude >= shot.poison)));
      default:
        if (ready) return true;
        if (!simGoblinReads || aim == null) return false;
        final hit = shot.damage + shot.arrows * shot.arrowDamage;
        final guard = shot.breaksGuard || shot.pierces ? 0 : aim.guard;
        return hit >= aim.health + guard && blow < aim.health + aim.guard;
    }
  }

  bool _goblinPressed(GoblinMachine m, GoblinShot shot) {
    if (m.full) return true;
    final low = c.currentHealth * 5 < c.maxHealth * 2;
    final big = ens.any((e) =>
        e.isAlive &&
        (e.charged?.damage ?? e.planned?.damage ?? 0) * 4 >= c.currentHealth);
    if (low || big) return m.parts >= (m.calling == 'mage' ? 3 : 2);
    final left =
        ens.fold<int>(0, (n, e) => n + (e.isAlive ? e.health + e.guard : 0));
    return m.parts >= 3 && left <= 2 * shot.headline.$2 + 6;
  }

  void _goblinHit(_SimEnemy e, int damage, {bool pierce = false}) {
    final landed = e.takeHit(damage, 'None', pierce: pierce);
    e.health = max(0, e.health - landed);
    _peopleStat('shotDealt', landed);
  }

  /// What a shot does.
  void _goblinPlay(GoblinShot shot) {
    final target = dieTarget();
    if (shot.damage > 0 && target != null) {
      if (shot.breaksGuard) target.guard = 0;
      _goblinHit(target, shot.damage);
      if (shot.stuns &&
          target.isAlive &&
          target.phases.isEmpty &&
          !isBossEnemy(target.id, target.data)) {
        target.statusEffects = applyStatusEffect(target.statusEffects,
            const StatusEffect(type: StatusEffectType.stun, remainingTurns: 1));
        _peopleStat('shotStuns');
      }
    }
    if (shot.sweep > 0) {
      for (final e in ens.where((e) => e.isAlive && e != target)) {
        _goblinHit(e, shot.sweep);
      }
    }
    for (var i = 0; i < shot.arrows; i++) {
      final e = shot.spills ? dieTarget() : target;
      if (e == null || !e.isAlive) break;
      _goblinHit(e, shot.arrowDamage, pierce: shot.pierces);
    }
    for (final e in ens.where((e) => e.isAlive)) {
      if (shot.poison > 0 &&
          !e.statusEffects.any((s) =>
              s.type == StatusEffectType.poison && s.magnitude > shot.poison)) {
        e.statusEffects = applyStatusEffect(
            e.statusEffects,
            StatusEffect(
                type: StatusEffectType.poison,
                remainingTurns: shot.poisonTurns,
                magnitude: shot.poison));
        _peopleStat('poisoned');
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
        e.health = min(e.maxHealth, e.health + shot.foesHealed);
      }
    }
    if (shot.heal > 0) {
      final healed = min(shot.heal, c.maxHealth - c.currentHealth);
      goblinBlock += goblinOverhealBlock(shot.heal, healed);
      c.currentHealth += healed;
      _peopleStat('shotHealed', healed);
    }
    if (shot.cleanses && c.statusEffects.isNotEmpty) {
      c.statusEffects = c.statusEffects.skip(1).toList();
      _peopleStat('shotCleansed');
    }
    goblinBlock += shot.block;
    if (shot.ink > 0) {
      final got = min(shot.ink, c.maxMana - c.mana);
      c.mana += got;
      _peopleStat('shotInk', got);
    }
    if (shot.spellBonus > 0) {
      people!.spellBonusPending =
          max(people!.spellBonusPending, shot.spellBonus);
    }
    _goblinLend(
        damage: shot.strength + shot.dexterity,
        dexterity: shot.dexterity,
        heal: shot.wisdom);
    // The malus, never the last health point.
    if (shot.hurt > 0) {
      c.currentHealth = max(1, c.currentHealth - shot.hurt);
    }
    if (shot.halvesGuard) people!.machine!.guardHalved = true;
    if (shot.aimLost > 0) fury = max(0, fury - shot.aimLost);
    if (shot.selfPoison > 0) {
      final poison =
          min(shot.selfPoison, (c.currentHealth - 1) ~/ goblinStinkTurns);
      if (poison > 0) {
        c.statusEffects = applyStatusEffect(
            c.statusEffects,
            StatusEffect(
                type: StatusEffectType.poison,
                remainingTurns: goblinStinkTurns,
                magnitude: poison));
      }
    }
    if (shot.inkLost > 0) c.mana = max(0, c.mana - shot.inkLost);
  }

  /// A stat lent for the fight: Strength and Dexterity are damage, a point
  /// each (stat_rules.dart), Dexterity dodge too; Wisdom, every heal.
  void _goblinLend({int damage = 0, int dexterity = 0, int heal = 0}) {
    c.baseDamage += damage;
    c.dexterity += dexterity;
    goblinDamageLent += damage;
    goblinDexLent += dexterity;
    people!.machine!.healLent += heal;
    if (damage != 0 || heal != 0) _peopleStat('lent', damage + heal);
  }

  /// The fight ends: what it lent goes back.
  void _goblinTakeBack() {
    c.baseDamage -= goblinDamageLent;
    c.dexterity -= goblinDexLent;
    goblinDamageLent = goblinDexLent = 0;
  }
}
