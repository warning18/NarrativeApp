// The end of a climb is one screen (UX-2, less is more): the red plate and the
// bank line (the total after the gain), a death's recap (the killer and its
// hint), the way on pinned at the foot in one width, and what can move the
// player (a mastery rank gained) said outside Details only when it happens;
// the Marks number lights only when something can be bought.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_recap.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  freshBundlePerTest();
  final data = towerDataFromAssets();

  TowerRun dead() => towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'mage',
        data: data,
      ).copyWith(
        floor: 12,
        status: TowerStatus.dead,
        killer: const TowerKiller(
          floor: 12,
          foeId: 'tower_slum_thug',
          round: 4,
          cause: TowerDeathCause.attrition,
        ),
      );

  Future<void> open(
    WidgetTester tester,
    Size size,
    TowerRun run,
    TowerProgress progress,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
    usePhone(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: TowerEndScreen(run: run, progress: progress),
        ),
      ),
    );
    await settleRounds(tester, rounds: 14, realMs: 20);
  }

  for (final size in const [Size(384, 832), Size(360, 640)]) {
    testWidgets(
        'a death at ${size.width.toInt()}x${size.height.toInt()}: the '
        'plate, the bank, the recap and every button on one screen', (
      tester,
    ) async {
      await open(
        tester,
        size,
        dead(),
        const TowerProgress(marks: 140, bestFloor: 12),
      );
      Finder key(String k) => find.byKey(Key(k));
      // The total after the gain, on its own line under the plate.
      expect(key('tower_end_bank'), findsOneWidget);
      expect(
        find.descendant(
          of: key('tower_end_bank'),
          matching: find.textContaining('140'),
        ),
        findsNothing,
        reason: 'the key is on the Text itself',
      );
      expect(tester.widget<Text>(key('tower_end_bank')).data, contains('140'));
      // Everything the player acts on is on the screen, none below it.
      for (final k in const [
        'tower_end_earned',
        'tower_end_bank',
        'tower_recap_panel',
        'tower_recap_hint',
        'tower_end_details',
        'tower_end_again_same',
        'tower_end_again',
        'tower_end_marks',
        'tower_end_back',
      ]) {
        final r = tester.getRect(key(k));
        expect(
          r.bottom,
          lessThanOrEqualTo(size.height),
          reason: '$k ends at ${r.bottom} on a ${size.height} dp screen',
        );
        expect(r.top, greaterThanOrEqualTo(0), reason: k);
      }
      // The way on: the two lower buttons share one width, the main one is
      // as wide as both together.
      final a = tester.getSize(key('tower_end_again')).width;
      final m = tester.getSize(key('tower_end_marks')).width;
      expect(a, closeTo(m, 1));
      expect(
        tester.getSize(key('tower_end_again_same')).width,
        greaterThan(a * 1.8),
      );
      // Nothing happened that moves the player: no sign, no lit number (140
      // marks buy a perk or an unlock, so the number is lit).
      expect(key('tower_end_news_rank'), findsNothing);
      // The tally is folded; one tap opens it.
      expect(key('tower_end_banked'), findsNothing);
      await tester.tap(key('tower_end_details'));
      await settleRounds(tester, rounds: 8, realMs: 20);
      expect(key('tower_end_banked'), findsOneWidget);
    });
  }

  testWidgets(
      'a rank gained is a line outside Details; the Marks number is '
      'lit only when something can be bought', (tester) async {
    final run = dead();
    await open(
      tester,
      const Size(384, 832),
      run,
      const TowerProgress(marks: 0, bestFloor: 12),
    );
    expect(find.byKey(const Key('tower_end_marks_lit')), findsNothing);
    expect(find.byKey(const Key('tower_end_news_rank')), findsNothing);
    expect(find.byKey(const Key('tower_end_news_clan_dominion')), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await open(
      tester,
      const Size(384, 832),
      run,
      const TowerProgress(marks: 500, bestFloor: 12, mastery: {'mage': 78}),
    );
    expect(find.byKey(const Key('tower_end_marks_lit')), findsOneWidget);
    expect(find.byKey(const Key('tower_end_news_rank')), findsOneWidget);
  });
}
