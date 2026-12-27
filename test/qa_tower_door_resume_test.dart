// QA guard: on the Tower's door, a climb under way can be gone on with, and a
// new one begun, whatever the phone. On a short phone the Green Descent's card
// covered the first (L3 of 2.10.433), then the phone's bars left 15 of its 54
// dp on a page that does not scroll (L3 of 2.10.498, #1764).
// The real app, between the phone's bars: both buttons whole on the page,
// tappable, clear of each other and of the card or sign, a Tower climb and a
// descent saved, in French. Every place is printed with QA_DOOR_ALL=1.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

/// The phones, with their status and navigation bars.
const _phones = [
  (Size(320, 640), (24.0, 48.0)),
  (Size(360, 640), (24.0, 48.0)),
  (Size(360, 720), (24.0, 48.0)),
  (Size(412, 732), (24.0, 48.0)),
  (Size(384, 832), (41.0, 48.0)),
  (Size(412, 915), (48.0, 24.0)),
];

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() {
    descentOverride = null;
    towerDiscoveryOn = false;
  });
  final data = towerDataFromAssets();

  // At the foot: nothing, the Descent's closed sign (a climb played, none
  // won), or its card.
  for (final foot in ['nothing', 'sign', 'card']) {
    testWidgets('with $foot at the foot: both buttons are whole', (
      tester,
    ) async {
      mockTts();
      final wrong = <String>[];
      for (final descent in [false, true]) {
        final run = descent
            ? descentStart(
                seed: 3,
                raceId: 'human',
                professionId: 'warrior',
                data: data,
              )
            : towerStart(
                seed: 3,
                raceId: 'human',
                professionId: 'warrior',
                data: data,
              );
        for (final (size, bars) in _phones) {
          descentOverride = foot != 'nothing';
          towerDiscoveryOn = foot == 'sign';
          SharedPreferences.setMockInitialValues({
            'app_language': 'fr',
            'tutorial_enabled': false,
            towerRunPrefsKey: jsonEncode(run.copyWith(floor: 7).toJson()),
            if (foot == 'sign') ...{
              'tower_discovery_v1': '{"unlocked":["marks"]}',
              towerMarksPrefsKey: jsonEncode(
                const TowerProgress(runs: 1).toJson(),
              ),
            },
          });
          usePhone(tester, size, bars: bars);
          await tester.pumpWidget(
            ProviderScope(key: UniqueKey(), child: const MyApp()),
          );
          await settleRounds(tester, rounds: 6, realMs: 20);
          tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .push(
                MaterialPageRoute<void>(
                  builder: (_) => const TowerStartScreen(),
                ),
              );
          await settleRounds(tester, rounds: 14, realMs: 30);

          final where =
              '${size.width.round()}x${size.height.round()}, '
              '${descent ? 'a descent' : 'a climb'}';
          final page = Rect.fromLTRB(
            0,
            bars.$1,
            size.width,
            size.height - bars.$2 - 12,
          );
          Finder key(String k) => find.byKey(Key(k));
          expect(
            key('tower_descent_card').evaluate().isNotEmpty,
            foot == 'card',
            reason: where,
          );
          expect(
            key('tower_descent_locked').evaluate().isNotEmpty,
            foot == 'sign',
            reason: where,
          );
          final buttons = {
            'Continue': key('tower_continue'),
            'Enter': key('tower_climb'),
          };
          final places = <String, Rect>{};
          for (final MapEntry(key: name, value: f) in buttons.entries) {
            expect(f, findsOneWidget, reason: '$where: $name');
            final r = places[name] = tester.getRect(f);
            final seen = r.intersect(page);
            if (seen.height < r.height - .5 || seen.width < r.width - .5) {
              wrong.add(
                '$where: $name shows ${seen.height.round()} of '
                '${r.height.round()}',
              );
            }
            if (f.hitTestable().evaluate().isEmpty) {
              wrong.add('$where: $name cannot be tapped');
            }
          }
          if (places['Continue']!.overlaps(places['Enter']!)) {
            wrong.add('$where: the two buttons overlap');
          }
          for (final k in ['tower_descent_card', 'tower_descent_locked']) {
            if (key(k).evaluate().isEmpty) continue;
            for (final MapEntry(key: name, value: r) in places.entries) {
              if (r.overlaps(tester.getRect(key(k)))) {
                wrong.add('$where: $name lies on the $foot');
              }
            }
          }
          if (Platform.environment['QA_DOOR_ALL'] == '1') {
            debugPrint('DOOR $foot $where $places page $page');
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
        }
      }
      expect(wrong, isEmpty, reason: '\n${wrong.join('\n')}');
    }, timeout: const Timeout(Duration(minutes: 4)));
  }
}
