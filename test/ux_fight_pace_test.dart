// The fight's pace settings (theme/fight_pace.dart): Normal (the default) is
// 1.5 times today's timings, Slow 2 times, Fast today's; the Dice speed's 2x
// and 4x override both; Settings offers the two rows and a tap sets them.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/skill_vfx.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/theme/fight_pace.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/widgets/effect_word.dart';

import 'support/pump.dart';

void main() {
  tearDown(() {
    PaceNow.chosenAction = FightPace.normal.factor;
    PaceNow.chosenAnim = FightPace.normal.factor;
    PaceNow.fastForward = false;
  });

  test('Normal is 1.5x, Slow 2x, Fast is today; the Dice speed overrides', () {
    expect(FightPace.values.map((p) => p.factor), [2.0, 1.5, 1.0]);
    expect(PaceNow.action, 1.5, reason: 'the default is slower than before');
    expect(PaceNow.actionTime(const Duration(milliseconds: 400)),
        const Duration(milliseconds: 600));
    PaceNow.chosenAnim = FightPace.slow.factor;
    expect(PaceNow.animTime(const Duration(milliseconds: 1000)),
        const Duration(milliseconds: 2000));
    expect(EffectWordLayer.lengthFor(false), 1400);
    expect(vfxPace, closeTo(1.22 * 2, 1e-9));
    PaceNow.chosenAnim = FightPace.fast.factor;
    expect(vfxPace, closeTo(1.22, 1e-9), reason: 'Fast is as before');
    PaceNow.fastForward = true;
    expect(PaceNow.action, 1.0);
    expect(PaceNow.anim, 1.0);
  });

  testWidgets('Settings has both rows, and a tap sets and saves the pace',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 880));
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: buildAppTheme(ColorScheme.fromSeed(seedColor: Colors.brown)),
        home: const SettingsScreen(),
      ),
    ));
    final c =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final action = find.byKey(const Key('action_pace_setting'));
    await tester.scrollUntilVisible(action, 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('anim_pace_setting')), findsOneWidget);
    expect(c.read(actionPaceProvider), FightPace.normal);
    await tester.tap(find.descendant(of: action, matching: find.text('Slow')));
    await tester.pump();
    expect(c.read(actionPaceProvider), FightPace.slow);
    expect(PaceNow.action, 2.0);
    expect(c.read(animPaceProvider), FightPace.normal,
        reason: 'the two rows are separate');
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('fight_action_pace'), 'slow');
  });
}
