// The six clan fighters from behind play Art's idle strip, the breath baked
// into the frames (P3b scene, 2.10.459): the strip plays ping-pong at six a
// second, and no FoeBreath is ever added on top of it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/widgets/fight_figures.dart';
import 'package:narrative_data_app/widgets/foe_breath.dart';

void main() {
  for (final id in const [
    'cinder_blade',
    'lantern_warden',
    'vigil_watcher',
    'mire_courtier',
    'salt_crow',
    'ashen_penitent',
  ]) {
    testWidgets('$id: the idle strip plays, no FoeBreath', (tester) async {
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: TowerPanelStyle(
          child: Center(
            child: SizedBox(
              width: 200,
              child: FightFigures(
                  allies: [id], foes: const [], height: 80, scene: true),
            ),
          ),
        ),
      ));
      // The ink sprites decode off the test clock.
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(find.byKey(Key('fight_idle_strip_$id')), findsOneWidget);
      expect(find.byType(FoeBreath), findsNothing,
          reason: 'the breath is in the frames, never both');
      // Ping-pong: 0 up to 7, then back down to 1, six frames a second.
      final seen = <int>[];
      for (var i = 0; i < 30; i++) {
        final f = find.byWidgetPredicate(
            (w) => w.key is Key && '${w.key}'.contains('idle_strip_frame_'));
        final key = '${tester.widget(f.first).key}';
        seen.add(int.parse(
            RegExp(r'(\d+)').firstMatch(key.split('_').last)!.group(1)!));
        await tester.pump(const Duration(milliseconds: 167));
      }
      expect(seen.reduce((a, b) => a > b ? a : b), 7);
      expect(seen.reduce((a, b) => a < b ? a : b), 0);
      expect(seen.toSet().length, greaterThan(5));
    });
  }
}
