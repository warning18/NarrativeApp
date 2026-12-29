// The tabs' guard (2.10.480, the user's choice): at rest no word of the page
// stands under the bookmarks' tags (the floor's title, its chips, the door's
// title, the clans' title), at 360x640 and 320x640 at 1.3x in French and at
// 360x800 in English; once the page scrolls, its words fade out under the
// tags (tower_tabs_fade) rather than run beneath them.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_tabs_clear.dart'
    show TowerTabsFade;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    towerDiscoveryOn = false;
    towerDoorsOverride = true;
  });
  tearDown(() => towerDoorsOverride = null);
  final data = towerDataFromAssets();
  final seed = [
    for (var s = 1; s < 200; s++)
      if (towerDoorDrawOf(s, 0).contains('rest')) s,
  ].first;
  TowerRun doorStep() => towerDealDoors(towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          rules: 12,
          data: data)
      .copyWith(floor: 4, health: 15, status: TowerStatus.climbing));

  TowerRun clans() => climb152(3).copyWith(
      floor: 3,
      status: TowerStatus.choosing,
      table: TowerTableKind.levelUp,
      offer: const []);

  testWidgets('no words under the tags at rest; the fade once scrolled',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    for (final (lang, w, h, scale) in [
      ('fr', 360.0, 640.0, 1.0),
      ('en', 360.0, 800.0, 1.0),
      ('fr', 320.0, 640.0, 1.3),
    ]) {
      for (final (name, make) in <(String, TowerRun Function())>[
        ('cleared', () => landing152(climb152(3), 4)),
        ('landing', () => climb152(3).copyWith(floor: 4)),
        ('doorstep', doorStep),
        ('clans', clans),
        // The scrolled case read the fade on the doors' page, which has no
        // tags since round 2 (they wait behind the bag): no Tower page that
        // scrolls under the tags is left to read it on.
      ]) {
        if (name.startsWith('scrolled') && h != 640) continue;

        mockTts();
        final run = make();
        SharedPreferences.setMockInitialValues({
          'tutorial_enabled': false,
          'app_language': lang,
          ...runPrefs152(run),
          'tower_run_v1': jsonEncode(run.toJson()),
        });
        usePhone(tester, Size(w, h));
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        final c = ProviderContainer();
        addTearDown(c.dispose);
        await tester.pumpWidget(UncontrolledProviderScope(
            container: c, child: const MaterialApp(home: TowerFloorScreen())));
        await settleRounds(tester, rounds: 30, realMs: 30);
        // The fade is always there (so the page keeps its scroll); it is
        // drawn only once the page has scrolled.
        if (name == 'clans') {
          // The clans' title on its dark band, below the tags.
          expect(find.byKey(const Key('tower_pantheon_title_band')),
              findsOneWidget);
        }
        // The fork's doors (doorstep, and this landing with the doors on).
        if (name == 'doorstep' || name == 'landing') {
          // The doors' bare page (less is more, round 2): no tags at rest,
          // the hero's portrait opens them.
          for (final b in ['stats', 'gear', 'dice', 'spells']) {
            expect(find.byKey(Key('tower_bookmark_$b')), findsNothing,
                reason: '$name $b');
          }
          expect(find.byKey(const Key('tower_hero_portrait')), findsOneWidget);
          await tester.pumpWidget(const SizedBox());
          continue;
        }
        final fade = find.byWidgetPredicate((w) => w is TowerTabsFade && w.on);
        if (name.startsWith('scrolled')) {
          final sc = find.byType(Scrollable);
          for (var i = 0; i < 2; i++) {
            await tester.drag(sc.first, const Offset(0, -110));
            await settleRounds(tester, rounds: 8, realMs: 30);
          }
          // Scrolled, the words fade out under the tags.
          expect(fade, findsOneWidget, reason: '$name: no fade when scrolled');
        } else {
          // At rest, nothing fades: no word stands under the tags.
          expect(fade, findsNothing, reason: '$name: a fade at rest');
        }
        // The one tag left on the page (2.10.555): the hero's portrait.
        final tags = [
          for (final e
              in find.byKey(const Key('tower_hero_portrait')).evaluate())
            tester.getRect(find.byWidget(e.widget)),
        ];
        final under = <String>[];
        // Scrolled, words may pass under the tags: the fade covers them.
        expect(tags, isNotEmpty, reason: '$name: no tags');
        if (!name.startsWith('scrolled')) {
          final box = tags.reduce((a, b) => a.expandToInclude(b)).deflate(1);
          for (final e in find.byType(RichText).evaluate()) {
            final ro = e.renderObject;
            if (ro is! RenderParagraph || !ro.attached || !ro.hasSize) continue;
            final inTag = find
                .ancestor(
                    of: find.byWidget(e.widget),
                    matching: find.byWidgetPredicate((x) =>
                        x.key is ValueKey<String> &&
                        (x.key! as ValueKey<String>)
                            .value
                            .startsWith('tower_hero_portrait')))
                .evaluate()
                .isNotEmpty;
            if (inTag) continue;
            // The glyphs as drawn (a heading's box runs the page's width,
            // its words only as far as they go; a shrunk one is scaled).
            final words = ro.text.toPlainText();
            if (words.trim().isEmpty) continue;
            final toPage = ro.getTransformTo(null);
            for (final line in ro.getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: words.length))) {
              final r = MatrixUtils.transformRect(toPage, line.toRect());
              if (r.overlaps(box)) {
                under.add(words);
                break;
              }
            }
          }
          expect(under, isEmpty,
              reason: '$lang ${w.round()}x${h.round()} x$scale $name: '
                  'words under the tags');
        }
        tester.platformDispatcher.clearTextScaleFactorTestValue();
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 80)));
      }
    }
  });
}
