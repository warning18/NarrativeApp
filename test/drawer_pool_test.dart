// The Drawer's pool (professions v2 §1), a sketch behind its switches.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/drawer_pool.dart';

void main() {
  setUp(() => drawerOverride = true);
  tearDown(() {
    drawerOverride = null;
    drawerDryOverride = null;
    drawerBrimOverride = null;
    drawerSpillOverride = null;
  });

  test('off by default: no state plays', () {
    drawerOverride = null;
    expect(drawerLive, isFalse);
    expect([drawerDryOn, drawerBrimOn, drawerSpillOn], [false, false, false]);
    expect(drawerCast(3, 1, 8), isNull, reason: 'no life drawn while off');
    expect(drawerBacklash(4), 0);
  });

  test('the states: dry, steady, brim, overflow (the elf\'s fine line)', () {
    expect(drawerStateOf(0, 8), DrawerState.dry);
    expect(drawerStateOf(1, 8), DrawerState.dry);
    expect(drawerStateOf(5, 8), DrawerState.steady);
    expect(drawerStateOf(7, 8), DrawerState.steady);
    expect(drawerStateOf(7, 8, raceId: 'elf'), DrawerState.brim);
    expect(drawerStateOf(8, 8), DrawerState.brim);
    expect(drawerStateOf(9, 8), DrawerState.overflow);
  });

  test('pouring: spill past full; the voidkin tears instead', () {
    final p = drawerPour(6, 4, 8);
    expect([p.mana, p.spill, p.tears], [10, 2, 0]);
    final v = drawerPour(6, 6, 8, raceId: 'voidkin');
    expect([v.mana, v.spill, v.tears], [12, 0, 1]);
    // Two more points: past full by 6, a second tear.
    expect(drawerPour(12, 2, 8, raceId: 'voidkin', tornBefore: 4).tears, 1);
  });

  test('casting: plain, the brim\'s perfect line, dry from life (or armour)',
      () {
    expect(drawerCast(3, 5, 8)!.mana, 3);
    final brim = drawerCast(3, 8, 8)!;
    expect([brim.mana, brim.crit], [0, true]);
    final dry = drawerCast(3, 1, 8)!;
    expect([dry.mana, dry.life, dry.wild, dry.power], [1, 4, true, 1.5]);
    final dwarf = drawerCast(3, 0, 8, raceId: 'dwarf')!;
    expect([dwarf.life, dwarf.armour], [0, 6]);
    // Short but steady: not castable.
    expect(drawerCast(5, 3, 8), isNull);
    // Each state's own switch.
    drawerBrimOverride = false;
    expect(drawerCast(3, 8, 8)!.crit, isFalse);
    drawerDryOverride = false;
    expect(drawerCast(3, 1, 8), isNull);
  });

  test('spill: aimed at a foe (the orc burns), unaimed backlashes', () {
    expect(drawerSpillOnFoe(3).damage, 6);
    expect(drawerSpillOnFoe(3, raceId: 'orc').burns, isTrue);
    expect(drawerBacklash(3), 3);
    expect(drawerCanAim(DrawerSpillAim.ally), isFalse);
    expect(drawerCanAim(DrawerSpillAim.ally, raceId: 'human'), isTrue);
    expect(drawerShiftElement('Fire'), 'Ice');
    expect(drawerShiftElement('Wind'), 'Fire');
    expect(drawerShiftElement('Light'), 'Light');
  });
}
