part of '../sim_combat.dart';

// The Goblins' devices in the simulator (goblin_device.dart, a proposal,
// switched off).

extension _SimGoblinDevice on _SimFight {
  String? _deviceOfFace(DiceFaceResult face) => face.type != 'Skill'
      ? null
      : goblinDeviceOf(availableSkills[face.linkedSkillID]);

  /// The device's face kept: it is built, or repaired when it stands. True
  /// when the face was one.
  bool _deviceBuild(DiceFaceResult face) {
    final calling = _deviceOfFace(face);
    final m = people?.machine;
    if (calling == null || m == null || spareTurn) return false;
    final n = goblinDeviceNumbers;
    if (m.parts < n.cost) return false;
    m.parts -= n.cost;
    _peopleStat(device == null ? 'devBuilt' : 'devRepaired');
    device = GoblinDevice(calling, tier: c.skillTiers[face.linkedSkillID] ?? 0);
    if (n.facePart > 0) m.add(n.facePart);
    return true;
  }

  /// The coil: a spell zaps the aimed foe.
  void _deviceSpell() {
    final d = device;
    if (d == null || d.calling != 'mage') return;
    final target = dieTarget();
    if (target == null) return;
    _deviceHit(target, goblinDeviceNumbers.zap + d.tier, 'Electricity');
  }

  void _deviceHit(_SimEnemy e, int damage, [String element = 'None']) {
    final landed = e.takeHit(damage, element);
    e.health = max(0, e.health - landed);
    _peopleStat('devDealt', landed);
  }

  /// The end of the heroes' turn: the device works, then may break.
  void _deviceTurn() {
    final d = device;
    if (d == null || _foesStanding == 0) return;
    final n = goblinDeviceNumbers;
    _peopleStat('devTurns');
    final target = dieTarget();
    switch (d.calling) {
      case 'warrior':
        final front = firstLiving();
        if (front != null) {
          front.guard ~/= 2;
          _deviceHit(front, n.ram + d.tier);
        }
      case 'ranger':
        if (target != null) _deviceHit(target, n.bolt + d.tier);
      case 'rogue':
        if (target != null) {
          _deviceHit(target, n.bite + d.tier);
          if (target.isAlive && n.venom > 0) {
            _devicePoison(target, n.venom, n.venomTurns);
          }
        }
      case 'cleric':
        final got = min(n.mend + d.tier, c.maxHealth - c.currentHealth);
        c.currentHealth += got;
        _peopleStat('devHealed', got);
        // Past full health, it braces the hero instead.
        block += n.mend + d.tier - got;
        _peopleStat('devBlocked', n.mend + d.tier - got);
    }
    if (!d.breaks(random.nextDouble)) return;
    _peopleStat('devBroke');
    device = null;
    people?.machine?.add(n.back);
    if (d.calling == 'rogue') {
      for (final e in ens.where((e) => e.isAlive)) {
        _deviceHit(e, n.burst + d.tier);
      }
    }
  }

  void _devicePoison(_SimEnemy e, int magnitude, int turns) {
    if (e.statusEffects.any(
        (s) => s.type == StatusEffectType.poison && s.magnitude > magnitude)) {
      return;
    }
    e.statusEffects = applyStatusEffect(
        e.statusEffects,
        StatusEffect(
            type: StatusEffectType.poison,
            remainingTurns: turns,
            magnitude: magnitude));
  }

  /// The fight ends with it standing: taken apart, its part back.
  void _deviceTakeBack() {
    if (device == null) return;
    device = null;
    people?.machine?.add(goblinDeviceNumbers.back);
  }
}
