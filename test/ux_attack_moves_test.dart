// The moves of a basic attack, an arcane bolt, a fireball and a thrown die
// (v2.10.263, the user's pick of the animation review): the blow's timing and
// its scale under FAST, the push and the shake of a light blow, the die's
// squash and the gold glow of a landed face (still ring with Reduce Motion).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/skill_vfx.dart';
import 'package:narrative_data_app/utils/face_style.dart';
import 'package:narrative_data_app/widgets/combat_vfx.dart';
import 'package:narrative_data_app/widgets/dice_throw.dart';
import 'package:narrative_data_app/widgets/die_3d.dart';

List<DieCubeFace> _faces() => [
      for (final k in FaceKind.values.take(6))
        DieCubeFace(
          glyph: Icon(k.icon, size: 20, color: k.color),
          color: k.color,
        ),
    ];

void main() {
  test('only the slash, the bolt and the fireball have moves', () {
    for (final s in VfxStyle.values) {
      expect(
        vfxHasMoves(s),
        {VfxStyle.slash, VfxStyle.bolt, VfxStyle.fireball}.contains(s),
        reason: s.name,
      );
    }
    // The bolt gathers 140 ms and crosses in 200; the fireball grows 200 ms
    // and lobs 450, all at the skills' pace (vfxPace).
    expect(
      vfxDurationMs(VfxStyle.bolt) * vfxImpactAt(VfxStyle.bolt),
      closeTo(340 * vfxPace, 1),
    );
    expect(
      vfxDurationMs(VfxStyle.fireball) * vfxImpactAt(VfxStyle.fireball),
      closeTo(650 * vfxPace, 1),
    );
  });

  testWidgets('FAST scales a blow and its number; a light blow pushes', (
    tester,
  ) async {
    final hero = GlobalKey(), foe = GlobalKey();
    final controller = CombatVfxController();
    addTearDown(controller.dispose);
    final impacts = <VfxImpact>[];
    controller.addImpactListener(impacts.add);
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            Positioned(
              left: 20,
              top: 200,
              child: SizedBox(key: hero, width: 60, height: 60),
            ),
            Positioned(
              left: 220,
              top: 40,
              child: VfxRecoil(
                controller: controller,
                anchor: foe,
                child: SizedBox(key: foe, width: 80, height: 80),
              ),
            ),
            Positioned.fill(child: CombatVfxLayer(controller: controller)),
          ],
        ),
      ),
    );
    controller.play(
      style: VfxStyle.fireball,
      target: foe,
      source: hero,
      text: '-9',
      textKind: VfxTextKind.damage,
      power: vfxPowerOfTier(VfxTier.light),
      timeScale: 1 / 3,
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // One third of the 1300 ms (and of its number's 350): impact near 217 ms.
    expect(impacts, hasLength(1));
    expect(impacts.single.tier, VfxTier.light);
    expect(impacts.single.knock, 12);
    expect(impacts.single.shake, 3);
    expect(impacts.single.dir.dx, greaterThan(0));
    expect(
      tester.binding.hasScheduledFrame,
      isFalse,
      reason: 'FAST: over in about 0.5 s',
    );
  });

  test('a thrown die squashes at each touch, and is flat in the air', () {
    final plan = DiceThrowPlan.build(
      seats: const [DiceThrowSeat(Offset(100, 200), 24)],
      board: const Size(300, 400),
      seed: 3,
    );
    final touch = plan.contacts[0].first;
    expect(plan.squash(0, 0), 0);
    expect(plan.squash(0, touch + 0.03), closeTo(0.2, 0.02));
    expect(plan.squash(0, touch + 0.1), lessThan(0.2));
    expect(plan.squash(0, 1), 0);
    final reduced = DiceThrowPlan.build(
      seats: const [DiceThrowSeat(Offset(100, 200), 24)],
      board: const Size(300, 400),
      seed: 3,
      reduced: true,
    );
    expect(reduced.squash(0, 0.5), 0);
  });

  for (final still in [false, true]) {
    testWidgets('a landed face glows gold ${still ? '(still ring)' : ''}', (
      tester,
    ) async {
      final roll = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 650),
      );
      addTearDown(roll.dispose);
      Widget die(bool rolling, DieFx fx) => MaterialApp(
            home: Center(
              child: Die3D(
                faces: _faces(),
                accent: Colors.red,
                roll: roll,
                rolling: rolling,
                fx: fx,
                still: still,
              ),
            ),
          );
      const glow = ValueKey('die_gold_glow');
      await tester.pumpWidget(die(true, DieFx.strike));
      expect(find.byKey(glow), findsNothing);
      await tester.pumpWidget(die(false, DieFx.strike));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(glow), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(glow), findsNothing, reason: 'over in $dieGlowMs ms');
      // A blank face does not glow.
      await tester.pumpWidget(die(true, DieFx.fizzle));
      await tester.pumpWidget(die(false, DieFx.fizzle));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(glow), findsNothing);
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
