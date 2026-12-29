// The playtest fixes (v2.10.159): the Perks tab says why it is shut, and the
// foe dice and the arrival pop-in say what reads them.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/combat_engine.dart'
    show EnemyIntent, MoveCategory, TelegraphTier;
import 'package:narrative_data_app/combat/foe_die.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/screens/tower/tower_marks_screen.dart';
import 'package:narrative_data_app/widgets/foe_die.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/pump.dart';

FoeDieView _view(TelegraphTier tier) => foeDieViewOf(
    enemyKey: 'e0',
    enemyId: 'rat',
    tier: tier,
    faces: const [
      FoeDieFace(
          skillId: '',
          intent: EnemyIntent.attack,
          category: MoveCategory.attack,
          damage: 4,
          element: ''),
    ],
    landed: 0,
    targetId: 'hero',
    locked: false,
    live: false,
    broken: false);

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  tearDown(() => noticesWaitForTap = true);
  testWidgets('the Perks tab says why a tap is shut', (tester) async {
    SharedPreferences.setMockInitialValues({
      towerMarksPrefsKey: '{"marks":500}',
    });
    usePhone(tester, const Size(400, 2800));
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: TowerMarksScreen())));
    await settleRounds(tester, rounds: 12, realMs: 20);
    await tester.tap(find.byKey(const Key('tower_marks_tab_1')));
    await settleRounds(tester, rounds: 8, realMs: 20);
    expect(const TowerProgress(marks: 500).treeFull, isFalse);
    expect(find.byKey(const Key('tower_perks_locked')), findsOneWidget);
    // The sealed list is folded: open it, then tap a perk.
    await tester.tap(find.byKey(const Key('tower_perks_fold')));
    await settleRounds(tester, rounds: 8, realMs: 20);
    await tester.tap(find.byKey(Key('tower_perk_${towerPerks.first.id}')));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('the foe dice say what reads them', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 800));
    Future<void> show(Widget w) async {
      await tester.pumpWidget(UncontrolledProviderScope(
          container: ProviderContainer(),
          child: MaterialApp(home: Scaffold(body: Center(child: w)))));
      await tester.pump();
    }

    await show(FoeDieTray(views: [_view(TelegraphTier.none)]));
    expect(find.byKey(const Key('foe_perception_hint')), findsOneWidget);
    await show(FoeDieTray(views: [_view(TelegraphTier.full)]));
    expect(find.byKey(const Key('foe_perception_hint')), findsNothing);

    await show(Consumer(
        builder: (context, ref, _) => TextButton(
            key: const Key('open'),
            onPressed: () => showFoeDieDetail(context, ref,
                view: _view(TelegraphTier.none),
                foeName: 'Brine Jack',
                targetName: (id) => 'You'),
            child: const Text('open'))));
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('foe_die_perception_hint_e0')), findsOneWidget);
  });

  testWidgets('the arrival pop-in hints at Perception', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 780));
    for (final hint in [true, false]) {
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
              home: Scaffold(
                  body: TowerArrival(
                      floor: 2,
                      effects: const [],
                      dicePerceptionHint: hint,
                      onClose: () {})))));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const Key('tower_arrival_perception_hint')),
          hint ? findsOneWidget : findsNothing);
    }
  });
}
