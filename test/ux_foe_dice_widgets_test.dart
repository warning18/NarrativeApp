// The foes' dice, as the screen draws them (v2.10.141, version B): the tray's
// dice and the icons under the bars follow the party's read (none and target a
// face-down "?", category the move's icon, full its name and number); a
// wind-up is a big red plate; a broken charge is grey; the pop-in fills what
// the read gives and puts "?" in the rest, and shows the Open Eyes "then".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/combat_engine.dart'
    show EnemyIntent, MoveCategory, TelegraphTier;
import 'package:narrative_data_app/combat/foe_die.dart';
import 'package:narrative_data_app/widgets/foe_die.dart';

import 'support/pump.dart';

FoeDieFace _strike(int damage) => FoeDieFace(
      skillId: '',
      intent: EnemyIntent.attack,
      category: MoveCategory.attack,
      damage: damage,
      element: '',
    );
FoeDieFace _windup(int damage) => FoeDieFace(
      skillId: 'heavy',
      intent: EnemyIntent.attack,
      category: MoveCategory.charge,
      damage: damage,
      element: '',
    );

FoeDieView _view(
  TelegraphTier tier, {
  bool locked = false,
  bool live = false,
  bool broken = false,
  FoeDieFace? next,
}) =>
    foeDieViewOf(
      enemyKey: 'e0',
      enemyId: 'rat',
      tier: tier,
      faces: locked
          ? [_windup(18)]
          : [_strike(4), _strike(4), _windup(18), _strike(4)],
      landed: locked ? 0 : 0,
      targetId: 'hero',
      locked: locked,
      live: live,
      broken: broken,
      next: next,
    );

void main() {
  testWidgets('the icon, the tray and the pop-in follow the read', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 800));
    Future<void> show(Widget w) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: ProviderContainer(),
          child: MaterialApp(
            home: Scaffold(body: Center(child: w)),
          ),
        ),
      );
      await tester.pump();
    }

    // The icon: "?" without a read, the kind's icon at category, the move at
    // full; a wind-up is the red plate; a broken one is grey.
    for (final (tier, text) in [
      (TelegraphTier.none, null),
      (TelegraphTier.target, null),
      (TelegraphTier.category, null),
      (TelegraphTier.full, 'Strike −4'),
    ]) {
      await show(FoeDieChip(view: _view(tier)));
      expect(
        find.text('?'),
        tier.index < 2 ? findsOneWidget : findsNothing,
        reason: '$tier',
      );
      expect(
        find.text('Strike −4'),
        text == null ? findsNothing : findsOneWidget,
        reason: '$tier',
      );
    }
    await show(FoeDieChip(view: _view(TelegraphTier.full, locked: true)));
    expect(find.text('Wind-up −18'), findsOneWidget);
    expect(find.text('releases next'), findsOneWidget);
    await show(
      FoeDieChip(view: _view(TelegraphTier.full, locked: true, broken: true)),
    );
    expect(
      find.text('releases next'),
      findsNothing,
      reason: 'a broken charge is no warning any more',
    );
    // A foe rolled at its own turn (the iron golem): "?" whatever the read.
    await show(FoeDieChip(view: _view(TelegraphTier.full, live: true)));
    expect(find.text('?'), findsOneWidget);

    // The tray: the banner, one die for each foe that throws.
    await show(FoeDieTray(views: [_view(TelegraphTier.full)]));
    expect(find.byKey(const Key('foe_turn_banner')), findsOneWidget);
    expect(find.text('Foe’s turn'), findsOneWidget);
    expect(find.text('Strike −4'), findsOneWidget);
    await show(FoeDieTray(views: [_view(TelegraphTier.none)]));
    expect(find.text('Strike −4'), findsNothing);

    // The pop-in: all of it at full, "?" for the rest below.
    await show(
      Consumer(
        builder: (context, ref, _) => TextButton(
          key: const Key('open'),
          onPressed: () => showFoeDieDetail(
            context,
            ref,
            view: _view(TelegraphTier.full, next: _windup(18)),
            foeName: 'Brine Jack',
            targetName: (id) => 'You',
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('foe_die_detail_e0')), findsOneWidget);
    expect(find.textContaining('Brine Jack · Strike −4'), findsOneWidget);
    expect(find.text('4 (before your armour)'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.byKey(const Key('foe_die_then_e0')), findsOneWidget);
    expect(find.textContaining('then: Wind-up −18'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await show(
      Consumer(
        builder: (context, ref, _) => TextButton(
          key: const Key('open'),
          onPressed: () => showFoeDieDetail(
            context,
            ref,
            view: _view(TelegraphTier.none),
            foeName: 'Brine Jack',
            targetName: (id) => 'You',
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Brine Jack · ?'), findsOneWidget);
    expect(find.text('You'), findsNothing, reason: 'no read, no target');
    expect(find.text('?'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
