// QA guard: on the Tower's door, "Resume the climb" can be tapped whatever the
// phone, with the Green Descent's card on the door too. On a short phone the
// card (bottom of the page) covered the button (the snow below the door), so a
// climb under way could not be gone on with (L3 of 2.10.433).
// Every overlap is printed with QA_DOOR_ALL=1.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

const _sizes = [
  Size(320, 640),
  Size(360, 640),
  Size(360, 720),
  Size(360, 760),
  Size(360, 800),
  Size(412, 860),
  Size(412, 915),
  Size(430, 932),
];

void main() {
  tearDown(() => descentOverride = null);

  testWidgets('Resume the climb is in the clear on the Tower\'s door',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    descentOverride = true;
    final run = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        data: towerDataFromAssets());
    final covered = <String>[];
    for (final size in _sizes) {
      SharedPreferences.setMockInitialValues({
        'app_language': 'en',
        'tutorial_enabled': false,
        'tower_run_v1': jsonEncode(run.toJson()),
      });
      usePhone(tester, size);
      final container = ProviderContainer();
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            key: UniqueKey(),
            theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light)),
            home: const TowerStartScreen()),
      ));
      await settleRounds(tester, rounds: 12, realMs: 20);
      final button = find.byKey(const Key('tower_continue'));
      expect(button, findsOneWidget, reason: '$size');
      final hit = button.hitTestable().evaluate().isNotEmpty;
      final a = tester.getRect(button);
      final b = tester.getRect(find.byKey(const Key('tower_descent_card')));
      if (Platform.environment['QA_DOOR_ALL'] == '1') {
        // ignore: avoid_print
        print('$size button $a card $b hit $hit');
      }
      if (!hit || a.overlaps(b)) covered.add('${size.width}x${size.height}');
      await tester.pumpWidget(const SizedBox());
      container.dispose();
    }
    expect(covered, isEmpty,
        reason: 'the Green Descent\'s card is over Resume the climb');
  });
}
