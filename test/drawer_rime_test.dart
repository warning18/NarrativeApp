// The Drawer's Rime rules (drawer_rime.dart): the exact landing, the melt,
// the Chill that holds, never frozen two turns running, the ice that holds
// against the Drawer's own Shatter, and the sweep's skill schedule.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_core.dart';
import 'package:narrative_data_app/combat/drawer_rime.dart';
import 'package:narrative_data_app/combat/element_stacks.dart';
import 'package:narrative_data_app/combat/spells.dart';
import 'package:narrative_data_app/combat/status_effect.dart';

List<StatusEffect> _chill(int n) => [
      StatusEffect(
        type: StatusEffectType.chill,
        remainingTurns: 1 << 20,
        magnitude: n,
      ),
    ];

void main() {
  tearDown(() {
    drawerCoreOverride = null;
    drawerRimeOverride = null;
    rimeLandingWindowOverride = null;
    rimeChillHoldsOverride = null;
    rimeIceHoldsOverride = null;
    rimeTriggerOverride = null;
  });

  test('the landing (trigger a): exactly an Ice spell\'s cost, not over', () {
    expect(rimeTrigger, 'spell');
    expect(rimeLandingOf(3, 8, 0, iceCosts: [1, 3]), isTrue);
    expect(rimeLandingOf(2, 8, 0, iceCosts: [1, 3]), isFalse);
    expect(rimeLandingOf(3, 3, 1, iceCosts: [3]), isFalse, reason: 'over');
    expect(rimeLandingOf(0, 8, 0, iceCosts: [0]), isFalse);
    rimeTriggerOverride = 'top';
    expect(rimeLandingOf(8, 8, 0), isTrue);
    expect(rimeLandingOf(3, 8, 0, iceCosts: [3]), isFalse);
  });

  test('a boss\'s Chill falls even in a Rime fight', () {
    rimeChillHoldsOverride = true;
    expect(
      stacksOf(rimeDecay(_chill(3), resists: true), StatusEffectType.chill),
      2,
    );
  });

  test('Rime plays only for a Drawer, and only when on', () {
    drawerCoreOverride = true;
    expect(drawerRimeFor('mage'), drawerRimeLive);
    drawerRimeOverride = true;
    expect(drawerRimeFor('mage'), isTrue);
    expect(drawerRimeFor('warrior'), isFalse);
    drawerCoreOverride = false;
    expect(drawerRimeFor('mage'), isFalse);
  });

  test('an exact landing: full, not over; the window widens it', () {
    expect(rimeExactLanding(5, 5, 0), isTrue);
    expect(rimeExactLanding(5, 5, 1), isFalse, reason: 'over the top');
    expect(rimeExactLanding(4, 5, 0), rimeLandingWindow >= 1);
    rimeLandingWindowOverride = 1;
    expect(rimeExactLanding(4, 5, 0), isTrue);
    expect(rimeExactLanding(3, 5, 0), isFalse);
  });

  test('a pour past the top melts the Chill, not the freeze', () {
    final effects = [
      ..._chill(2),
      const StatusEffect(type: StatusEffectType.frozen, remainingTurns: 1),
    ];
    final melted = rimeMelt(effects);
    expect(stacksOf(melted, StatusEffectType.chill), 0);
    expect(isFrozen(melted), isTrue);
  });

  test('the Chill holds at the foe\'s turn in a Rime fight', () {
    rimeChillHoldsOverride = true;
    expect(stacksOf(rimeDecay(_chill(2)), StatusEffectType.chill), 2);
    rimeChillHoldsOverride = false;
    expect(stacksOf(rimeDecay(_chill(2)), StatusEffectType.chill), 1);
  });

  test('the Drawer\'s Chill freezes at 3, never a foe frozen last round', () {
    final frozen = rimeChill(
      _chill(1),
      2,
      resists: false,
      frozenLastRound: false,
    );
    expect(isFrozen(frozen.effects), isTrue);
    final held = rimeChill(_chill(1), 2, resists: false, frozenLastRound: true);
    expect(isFrozen(held.effects), isFalse);
    final boss = rimeChill(_chill(1), 2, resists: true, frozenLastRound: false);
    expect(isFrozen(boss.effects), isFalse);
  });

  test('a foe noted Frozen is "frozen last round" the round after', () {
    final foe = Object();
    rimeNoteFrozen<Object>(
      [foe],
      (_) => const [
        StatusEffect(type: StatusEffectType.frozen, remainingTurns: 1),
      ],
      4,
    );
    expect(rimeFrozenLastRound(foe, 5), isTrue);
    expect(rimeFrozenLastRound(foe, 6), isFalse);
  });

  test('the ice holds against the Drawer\'s own Shatter', () {
    rimeIceHoldsOverride = true;
    expect(isFrozen(rimeAfterOwnShatter(const [])), isTrue);
    rimeIceHoldsOverride = false;
    expect(isFrozen(rimeAfterOwnShatter(const [])), isFalse);
  });

  test(
    'Rime\'s spells: Chill spells lay stacks, none offered to a calling',
    () {
      expect(rimeChillSpell(rimeColdSnapId), isTrue);
      expect(rimeChillSpell(rimeStillAirId), isTrue);
      expect(rimeChillSpell(rimeIceLanceId), isFalse);
      for (final spell in rimeSpells.values) {
        expect(spell.professionId, drawerRimeSpellsOf);
        expect(spell.manaCost, greaterThanOrEqualTo(1));
      }
      expect(rimeStillAir.status?.magnitude, 2);
      expect(rimeColdSnap.target, SpellTarget.allEnemies);
    },
  );

  test('the trial kit follows the Tower floor; whole outside the Tower', () {
    expect(rimeTrialSpellsAt(1), isEmpty);
    expect(rimeTrialSpellsAt(3), [rimeColdSnapId, rimeStillAirId]);
    expect(rimeTrialSpellsAt(0), hasLength(rimeSpells.length));
    expect(rimeTrialKitAt(4), isEmpty);
    expect(rimeTrialKitAt(12), {
      DrawerRimeSkill.brittle,
      DrawerRimeSkill.rimeBite,
    });
    expect(rimeTrialKitAt(0), DrawerRimeSkill.values.toSet());
  });

  test('the sweep\'s schedule deals standard, high and huge by band', () {
    expect(rimeSpellsAt(1), isEmpty);
    expect(rimeSpellsAt(9), hasLength(4));
    expect(rimeSkillsAt(9), {DrawerRimeSkill.brittle});
    expect(rimeSkillsAt(30), DrawerRimeSkill.values.toSet());
  });
}
