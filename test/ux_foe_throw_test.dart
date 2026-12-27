// The foes' turn, slower and thrown like dice (v2.10.165, storyboard A of
// docs/ux-shots/round-foe-throw): the foes' dice tumble together in the tray
// face down and turn up when they land; under Reduce Motion they fade in at
// rest; the icon of the foe acting is ringed in gold and a foe that has
// acted is dimmed. The foe-by-foe pacing itself runs in the fight
// (fight_foe_dice.dart) and is covered by the fight tests it must not break.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/combat_engine.dart'
    show EnemyIntent, MoveCategory, TelegraphTier;
import 'package:narrative_data_app/combat/foe_die.dart';
import 'package:narrative_data_app/widgets/foe_die.dart';

import 'support/pump.dart';

FoeDieView _view(String key) => foeDieViewOf(
      enemyKey: key,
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

void main() {
  Future<void> show(WidgetTester tester, Widget w, {bool still = false}) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 800));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: ProviderContainer(),
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(360, 800),
              disableAnimations: still,
            ),
            child: Scaffold(body: Center(child: w)),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('the dice tumble face down and turn up when they land', (
    tester,
  ) async {
    await show(
      tester,
      FoeDieTray(
        views: [_view('e0'), _view('e1')],
        tumble: const Duration(milliseconds: 900),
      ),
    );
    // Mid-tumble: the dice are in the air, no face read yet.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Strike −4'), findsNWidgets(2));
    expect(
      tester
          .widgetList<Opacity>(
            find.ancestor(
              of: find.text('Strike −4'),
              matching: find.byType(Opacity),
            ),
          )
          .map((o) => o.opacity)
          .where((o) => o == 0),
      isNotEmpty,
      reason: 'the name stays hidden while the dice tumble',
    );
    // Landed: read at the full tier (the name under each die).
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      tester
          .widgetList<Opacity>(
            find.ancestor(
              of: find.text('Strike −4'),
              matching: find.byType(Opacity),
            ),
          )
          .every((o) => o.opacity == 1),
      isTrue,
    );
  });

  testWidgets('reduce motion: the dice fade in at rest', (tester) async {
    await show(
      tester,
      FoeDieTray(
        views: [_view('e0')],
        tumble: const Duration(milliseconds: 900),
      ),
      still: true,
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.text('Strike −4'),
      findsOneWidget,
      reason: 'no tumble: at rest after the fade (120 ms)',
    );
  });

  testWidgets('the acting foe is ringed, a foe that acted is dimmed', (
    tester,
  ) async {
    await show(
      tester,
      Wrap(
        children: [
          FoeDieChip(view: _view('e0'), acting: true),
          FoeDieChip(view: _view('e1'), done: true),
          FoeDieChip(view: _view('e2')),
        ],
      ),
    );
    expect(find.byKey(const Key('foe_die_acting_e0')), findsOneWidget);
    expect(find.byKey(const Key('foe_die_acting_e1')), findsNothing);
    double opacityOf(String key) => tester
        .widget<Opacity>(
          find
              .descendant(
                of: find.byKey(Key('foe_die_chip_$key')),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    expect(opacityOf('e1'), lessThan(1));
    expect(opacityOf('e2'), 1);
  });
}
