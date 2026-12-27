// The Tower's health bar is the fight's main readout (v2.10.222, the user:
// "show what will happen on the enemy die or health bar", no arrows): poison
// green and its next tick, a stun's ice, a weakening's stripes, the blow to
// come, what a guard soaks, a white frame when low; and the ambush's tag on
// the foes' first turn.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/combat_engine.dart'
    show EnemyIntent, MoveCategory, TelegraphTier;
import 'package:narrative_data_app/combat/foe_die.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_hp_bar.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart';
import 'package:narrative_data_app/widgets/foe_die.dart';
import 'package:narrative_data_app/widgets/foe_die_throw.dart';

import 'support/fonts.dart';
import 'support/pump.dart';

Future<void> show(WidgetTester tester, Widget bar) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(child: SizedBox(width: 300, child: bar)),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

Color fillOf(WidgetTester tester) {
  final box = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
  return ((box.decoration! as BoxDecoration).gradient! as LinearGradient)
      .colors
      .last;
}

void main() {
  testWidgets('the bar states: normal, poisoned, stunned, weakened', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    await show(tester, const InkHpBar(current: 25, max: 29));
    expect(fillOf(tester), inkRed);
    expect(find.text('25 / 29'), findsOneWidget);
    for (final k in [
      'hp_pending',
      'hp_poison_tick',
      'hp_absorbed',
      'hp_weaken',
    ]) {
      expect(find.byKey(Key(k)), findsNothing, reason: k);
    }

    await show(
      tester,
      const InkHpBar(current: 25, max: 29, poisoned: true, poisonTick: 2),
    );
    expect(fillOf(tester), inkPoison, reason: 'poison turns the fill green');
    expect(
      find.byKey(const Key('hp_poison_tick')),
      findsOneWidget,
      reason: 'its next tick is the hatched end',
    );
    expect(find.text('25 » 23 / 29'), findsOneWidget);

    await show(tester, const InkHpBar(current: 25, max: 29, stunned: true));
    expect(fillOf(tester), inkIce);

    await show(tester, const InkHpBar(current: 25, max: 29, weakened: true));
    expect(find.byKey(const Key('hp_weaken')), findsOneWidget);
    expect(fillOf(tester), inkRed, reason: 'stripes over the usual fill');

    await show(
      tester,
      const InkHpBar(
        current: 25,
        max: 29,
        poisoned: true,
        weakened: true,
        poisonTick: 2,
      ),
    );
    expect(find.byKey(const Key('hp_weaken')), findsOneWidget);
    expect(
      find.byKey(const Key('hp_poison_tick')),
      findsOneWidget,
      reason: 'two statuses at once',
    );
    // A stun shows on a poisoned (green) bar too: ice-blue rails.
    await show(
      tester,
      const InkHpBar(current: 25, max: 29, poisoned: true, stunned: true),
    );
    expect(fillOf(tester), inkPoison);
    expect(find.byKey(const Key('hp_stun')), findsOneWidget);
    await show(tester, const InkHpBar(current: 25, max: 29, stunned: true));
    expect(find.byKey(const Key('hp_stun')), findsOneWidget);
    expect(fillOf(tester), inkIce);
    await show(tester, const InkHpBar(current: 25, max: 29));
    expect(find.byKey(const Key('hp_stun')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the future: the blow, the poison after it, what a guard soaks', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    await show(tester, const InkHpBar(current: 34, max: 34, pending: 5));
    expect(find.byKey(const Key('hp_pending')), findsOneWidget);
    expect(find.text('34 » 29 / 34'), findsOneWidget);

    await show(
      tester,
      const InkHpBar(
        current: 25,
        max: 29,
        pending: 4,
        poisoned: true,
        poisonTick: 2,
      ),
    );
    expect(
      find.text('25 » 19 / 29'),
      findsOneWidget,
      reason: 'the blow, then the tick',
    );

    await show(
      tester,
      const InkHpBar(current: 25, max: 29, pending: 4, absorbed: 3),
    );
    expect(find.byKey(const Key('hp_absorbed')), findsOneWidget);
    expect(find.text('25 » 21 / 29'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a quarter of health or less has a white frame', (tester) async {
    await tester.runAsync(loadAppFonts);
    BoxDecoration frame() =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(InkHpBar),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    await show(tester, const InkHpBar(current: 6, max: 29));
    expect((frame().border! as Border).top.color, Colors.white);
    await show(tester, const InkHpBar(current: 20, max: 29));
    expect((frame().border! as Border).top.color, isNot(Colors.white));
  });

  testWidgets('an ambush says so on the foes\' first turn', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 800));
    FoeDieView view() => foeDieViewOf(
      enemyKey: 'e0',
      enemyId: 'rat',
      tier: TelegraphTier.full,
      faces: const [
        FoeDieFace(
          skillId: '',
          intent: EnemyIntent.attack,
          category: MoveCategory.attack,
          damage: 4,
          element: '',
        ),
      ],
      landed: 0,
      targetId: 'hero',
      locked: false,
      live: false,
      broken: false,
    );
    Future<void> tray(bool ambush) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: ProviderContainer(),
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: FoeDieTray(views: [view()], ambush: ambush),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await tray(false);
    expect(find.byKey(const Key('foe_ambush_tag')), findsNothing);
    await tray(true);
    expect(find.byKey(const Key('foe_ambush_tag')), findsOneWidget);
    expect(find.byType(FoeAmbushTag), findsOneWidget);
  });

  testWidgets('the foes\' throw at a full die read raises no layout error', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 640));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: ProviderContainer(),
        child: MaterialApp(
          home: Scaffold(
            body: FoeDieThrow(
              views: [
                foeDieViewOf(
                  enemyKey: 'e0',
                  enemyId: 'rat',
                  tier: TelegraphTier.full,
                  faces: const [
                    FoeDieFace(
                      skillId: '',
                      intent: EnemyIntent.attack,
                      category: MoveCategory.attack,
                      damage: 4,
                      element: '',
                    ),
                  ],
                  landed: 0,
                  targetId: 'hero',
                  locked: false,
                  live: false,
                  broken: false,
                ),
              ],
              lead: const Duration(milliseconds: 100),
              tumble: const Duration(milliseconds: 300),
            ),
          ),
        ),
      ),
    );
    // Every frame of the throw, the landed label included.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
  });
}
