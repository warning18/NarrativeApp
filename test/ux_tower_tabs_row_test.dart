// The bookmarks' tags have a row of their own on a Tower floor (#1881): no
// title, line or card starts under a tag, on a cleared floor (its packets)
// and on a landing (its doors), in English and French, 360x640 and 360x800.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerDiscoveryOn = false);
  // One test for every case (a second test in a file leaks the first's
  // state, as in ux_tower_discovery_test).
  testWidgets('no word under the tags', (tester) async {
    await tester.runAsync(loadAppFonts);
    for (final h in [640.0, 800.0]) {
      for (final lang in ['en', 'fr']) {
        for (final landing in [false, true]) {
          mockTts();
          final run = landing
              ? climb152(3).copyWith(floor: 4)
              : landing152(climb152(3), 4);
          SharedPreferences.setMockInitialValues({
            'tutorial_enabled': false,
            'app_language': lang,
            ...runPrefs152(run),
          });
          usePhone(tester, Size(360, h));
          final c = ProviderContainer();
          addTearDown(c.dispose);
          await tester.pumpWidget(UncontrolledProviderScope(
              container: c,
              child: const MaterialApp(home: TowerFloorScreen())));
          await settleRounds(tester, rounds: 30, realMs: 30);
          final tags = [
            for (final b in ['stats', 'gear', 'dice', 'spells'])
              tester.getRect(find.byKey(Key('tower_bookmark_$b'))),
          ];
          final row = tester.getRect(find.byKey(const Key('tower_tabs_row')));
          // Every tag hangs inside the row kept for them.
          for (final t in tags) {
            expect(t.bottom, lessThanOrEqualTo(row.bottom + 1),
                reason: '$lang $h $landing $t');
          }
          final tagsBox = tags.reduce((a, b) => a.expandToInclude(b));
          // The health band stands beside the tags, never under them.
          final band = find.byKey(const Key('tower_health_band'));
          if (band.evaluate().isNotEmpty) {
            expect(tester.getRect(band).right, lessThanOrEqualTo(tagsBox.left),
                reason: 'the health band runs under the tags');
          }
          // No word of the page starts under a tag.
          bool inRow(Element e) => find
              .ancestor(
                  of: find.byWidget(e.widget),
                  matching: find.byKey(const Key('tower_tabs_row')))
              .evaluate()
              .isNotEmpty;
          for (final e in find.byType(Text).evaluate()) {
            final box = e.renderObject;
            if (box is! RenderBox || !box.attached || !box.hasSize) continue;
            if (find
                .ancestor(
                    of: find.byWidget(e.widget),
                    matching: find.byWidgetPredicate((w) =>
                        w.key is ValueKey<String> &&
                        (w.key! as ValueKey<String>)
                            .value
                            .startsWith('tower_bookmark_')))
                .evaluate()
                .isNotEmpty) {
              continue;
            }
            if (inRow(e)) continue;
            final r = box.localToGlobal(Offset.zero) & box.size;
            if (r.isEmpty || r.top >= row.bottom) continue;
            expect(r.overlaps(tagsBox.deflate(1)), isFalse,
                reason: '"${(e.widget as Text).data}" $r under the tags');
          }
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 3));
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 80)));
        }
      }
    }
  });
}
