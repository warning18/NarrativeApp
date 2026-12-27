// The Tower's motion setting (Full, Short, Off) and Reduce Motion: the helper's
// durations, the step switcher (Off cuts, Reduce Motion fades in 100 ms, Full
// plays within the 400 ms budget) and the Settings row that sets it.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/settings_fold.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_motion.dart';

import 'support/pump.dart';

Widget _switcher(String step, {bool reduce = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: TowerStepSwitcher(
          stepKey: step,
          child: Text(step, key: Key('is_$step')),
        ),
      ),
    );

void main() {
  test(
      'the helper: Full as asked, Short and Reduce Motion a 100 ms fade, Off zero',
      () {
    const full = TowerMotion(TowerMotionMode.full);
    const short = TowerMotion(TowerMotionMode.short);
    const off = TowerMotion(TowerMotionMode.off);
    const reduced = TowerMotion(TowerMotionMode.full, reduceMotion: true);
    expect(full.of(TowerMotion.fly), TowerMotion.fly);
    expect(short.of(TowerMotion.fly), TowerMotion.fade);
    expect(reduced.of(TowerMotion.fly), TowerMotion.fade);
    expect(off.of(TowerMotion.fly), Duration.zero);
    expect(reduced.full, isFalse);
    // Nothing the player waits on goes over the 400 ms budget.
    for (final d in [TowerMotion.step, TowerMotion.open, TowerMotion.fly]) {
      expect(d.inMilliseconds, lessThanOrEqualTo(400));
    }
    // The pouch's tear is the one longer move, 0.8 to 1.2 s (the user).
    expect(TowerMotion.tear.inMilliseconds, inInclusiveRange(800, 1200));
  });

  testWidgets(
    'Off cuts at once, Reduce Motion fades in 100 ms, Full within 400',
    (tester) async {
      Future<ProviderContainer> boot(
        TowerMotionMode mode, {
        bool reduce = false,
      }) async {
        await tester.pumpWidget(const SizedBox());
        SharedPreferences.setMockInitialValues({'tower_motion': mode.name});
        final c = ProviderContainer();
        addTearDown(c.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: c,
            child: _switcher('doors', reduce: reduce),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        c.read(towerMotionProvider); // loaded
        await tester.pump();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: c,
            child: _switcher('doors', reduce: reduce),
          ),
        );
        return c;
      }

      // Off: the old step is gone on the first frame of the change.
      var c = await boot(TowerMotionMode.off);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: c, child: _switcher('step')),
      );
      await tester.pump();
      expect(find.byKey(const Key('is_doors')), findsNothing);
      expect(find.byKey(const Key('is_step')), findsOneWidget);

      // Reduce Motion on Full: still fading at 50 ms, gone by 150 ms.
      c = await boot(TowerMotionMode.full, reduce: true);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: _switcher('step', reduce: true),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(const Key('is_doors')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('is_doors')), findsNothing);

      // Full: the step left is still there at 150 ms, gone by 400 ms.
      c = await boot(TowerMotionMode.full);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: c, child: _switcher('step')),
      );
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byKey(const Key('is_doors')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const Key('is_doors')), findsNothing);
      expect(find.byKey(const Key('is_step')), findsOneWidget);
    },
  );

  testWidgets('the Settings row sets and saves the choice', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 780));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SettingsScreen())),
    );
    await tester.pump();
    final row = find.byKey(const Key('tower_motion_setting'));
    await openSettingsFoldFor(tester, row);
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.descendant(of: row, matching: find.text('Off')));
    await tester.pump();
    final c = ProviderScope.containerOf(tester.element(row));
    expect(c.read(towerMotionProvider), TowerMotionMode.off);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('tower_motion'), 'off');
  });
}
