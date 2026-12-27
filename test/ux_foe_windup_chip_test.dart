// The big-hit warning (2.10.441, the user's pick): a foe winding up shows the
// hourglass sign with "Big hit! / next turn" in the die's place, whatever the
// party reads of it; the sign alone on a narrow plate; nothing once broken;
// a tap says what to do in one sentence.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/combat_engine.dart'
    show EnemyIntent, MoveCategory, TelegraphTier;
import 'package:narrative_data_app/combat/foe_die.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/widgets/foe_die.dart';

FoeDieView _view({bool broken = false, bool full = false}) => FoeDieView(
      enemyKey: 'enemy_0',
      enemyId: 'street_bandit',
      tier: full ? TelegraphTier.full : TelegraphTier.none,
      faces: full
          ? const [
              FoeDieFaceView(
                category: MoveCategory.charge,
                skillId: '',
                intent: EnemyIntent.charge,
                damage: 8,
              ),
            ]
          : const [],
      landedFace: full ? 0 : null,
      targetId: null,
      locked: false,
      live: false,
      next: null,
      broken: broken,
      stunned: false,
      gone: false,
    );

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(body: Center(child: child)),
          ),
        ),
      );

  String en(String key) => trFor(AppLanguage.en, key);

  testWidgets('a wind-up the party cannot read shows the warning', (
    tester,
  ) async {
    await pump(tester, FoeDieChip(view: _view(), windUp: FoeWindUp.next));
    expect(find.byKey(const Key('foe_windup_plate')), findsOneWidget);
    expect(find.byKey(const Key('foe_windup_sign')), findsOneWidget);
    expect(find.text(en('foe_windup_title')), findsOneWidget);
    expect(find.text(en('foe_windup_next')), findsOneWidget);
    // Not the face-down die's "?".
    expect(find.text('?'), findsNothing);
  });

  testWidgets('read in full, the warning keeps the blow\'s number', (
    tester,
  ) async {
    await pump(
      tester,
      FoeDieChip(view: _view(full: true), windUp: FoeWindUp.next),
    );
    expect(find.text('${en('foe_windup_title')} −8'), findsOneWidget);
    await pump(
      tester,
      FoeDieChip(
        view: _view(full: true),
        windUp: FoeWindUp.next,
        compact: true,
      ),
    );
    expect(find.textContaining('−8'), findsOneWidget);
  });

  testWidgets('the blow held for this turn says so', (tester) async {
    await pump(tester, FoeDieChip(view: _view(), windUp: FoeWindUp.now));
    expect(find.text(en('foe_windup_now')), findsOneWidget);
  });

  testWidgets('a narrow plate shows the sign alone', (tester) async {
    await pump(
      tester,
      FoeDieChip(view: _view(), windUp: FoeWindUp.next, compact: true),
    );
    expect(find.byKey(const Key('foe_windup_sign')), findsOneWidget);
    expect(find.byKey(const Key('foe_windup_plate')), findsNothing);
    expect(find.text(en('foe_windup_title')), findsNothing);
  });

  testWidgets('no warning without a wind-up, or once it is broken', (
    tester,
  ) async {
    await pump(tester, FoeDieChip(view: _view()));
    expect(find.byKey(const Key('foe_windup_sign')), findsNothing);
    expect(find.text('?'), findsOneWidget);
    await pump(
      tester,
      FoeDieChip(view: _view(broken: true), windUp: FoeWindUp.next),
    );
    expect(find.byKey(const Key('foe_windup_sign')), findsNothing);
  });

  testWidgets('a tap says what to do in one sentence', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => showFoeDieDetail(
                  context,
                  ref,
                  view: _view(),
                  foeName: 'Bandit',
                  windUp: FoeWindUp.next,
                  targetName: (_) => null,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('foe_windup_line_enemy_0')), findsOneWidget);
    expect(find.text(en('foe_windup_line')), findsOneWidget);
    expect(find.textContaining(en('foe_windup_title')), findsWidgets);
  });
}
