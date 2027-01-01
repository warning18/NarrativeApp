part of '../sim_combat.dart';

// The goblin's machine in the simulator (goblin_machine.dart, rules 40), as
// the app's fight plays it, and the bot that decides when to fire.

/// Studies: the most parts, and the risk the clans take off. The climb's own
/// (TowerRun) once the clans' offers play.
int simGoblinMax = goblinMaxParts;
int simGoblinRiskCut = 0;

/// Studies: the bot fires from this many parts (at most the maximum);
/// 0, never.
int simGoblinFireAt = 3;

/// Studies: what the Healing Machine heals past full feeds the Watchfire.
bool simGoblinFeedsFire = false;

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
    final meant = own ? goblinFaceParts : 1;
    _peopleStat('parts', gained);
    if (gained < meant) _peopleStat('partsLost', meant - gained);
  }

  /// The hero's turn, before the die: the bot fires or builds.
  void _goblinTurn() {
    final m = people?.machine;
    if (m == null) return;
    _peopleStat('machineTurns');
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
    final ready = m.parts >= min(simGoblinFireAt, m.maxParts);
    final shot = m.shotOf(backfired: false);
    switch (m.calling) {
      case 'cleric':
        // Worth it while most of the heal lands.
        final missing = c.maxHealth - c.currentHealth;
        if (simGoblinFeedsFire && ready) return true;
        return missing >= shot.heal * (ready ? .75 : 1.0) &&
            (ready || c.currentHealth * 4 < c.maxHealth);
      case 'mage':
        return ready && c.maxMana - c.mana >= shot.ink;
      case 'rogue':
        return ready &&
            ens.any((e) =>
                e.isAlive &&
                !e.statusEffects.any((s) =>
                    s.type == StatusEffectType.poison &&
                    s.magnitude >= shot.poison));
      default:
        if (ready) return true;
        if (!simGoblinReads || aim == null) return false;
        final hit = shot.damage + shot.arrows * shot.arrowDamage;
        final guard = shot.breaksGuard || shot.pierces ? 0 : aim.guard;
        return hit >= aim.health + guard && blow < aim.health + aim.guard;
    }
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
                remainingTurns: 1,
                magnitude: shot.weaken));
      }
      if (shot.foesHealed > 0) {
        e.health = min(e.maxHealth, e.health + shot.foesHealed);
      }
    }
    if (shot.heal > 0) {
      final healed = min(shot.heal, c.maxHealth - c.currentHealth);
      // What heals past full feeds the Watchfire, as every heal does.
      if (simGoblinFeedsFire && core == ProfessionCore.watchfire) {
        fire = fireAfterHeal(
            fire: fire,
            healing: shot.heal,
            currentHealth: c.currentHealth,
            maxHealth: c.maxHealth,
            beacon: false);
      }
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
    if (shot.halvesGuard) goblinGuardHalved = true;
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
    goblinHealLent += heal;
    if (damage != 0 || heal != 0) _peopleStat('lent', damage + heal);
  }

  /// The fight ends: what it lent goes back.
  void _goblinTakeBack() {
    c.baseDamage -= goblinDamageLent;
    c.dexterity -= goblinDexLent;
    goblinDamageLent = goblinDexLent = goblinHealLent = 0;
  }

  /// A face's guard, halved once after the hammer's backfire.
  int _goblinGuard(int guard) {
    if (guard <= 0 || !goblinGuardHalved) return guard;
    goblinGuardHalved = false;
    return (guard + 1) ~/ 2;
  }
}
