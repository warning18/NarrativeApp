// 447's line on a clan's gift card: before any oath the oath's way (a word and
// four pips, the two this gift adds lit); after an oath only the skill rank
// "Standing n/6". Never both on one screen.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart';
import 'package:narrative_data_app/screens/tower/tower_oath_line.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final start = towerStart(
    seed: 5,
    raceId: 'human',
    professionId: 'warrior',
    rules: 23,
    data: data,
  );
  final clan = start.clanPool.first;
  final sworn = start.copyWith(
    taken: {
      ...start.taken,
      0: TowerReward(TowerRewardKind.clanOath, id: clan),
    },
  );

  test(
    'before an oath the pips say what the gift adds, capped at the oath',
    () {
      expect(towerOathSworn(start), isFalse);
      final p = towerOathPipsFor(start, data, clan)!;
      expect(p.max, towerOathStepOf(start));
      expect(p.now + p.gain <= p.max, isTrue);
      expect(p.gain, lessThanOrEqualTo(2));
      expect(towerOathSworn(sworn), isTrue);
      expect(towerOathPipsFor(sworn, data, clan), isNull);
    },
  );

  testWidgets(
    'a gift card shows the oath pips before an oath, the rank after',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      SharedPreferences.setMockInitialValues({
        'app_language': 'en',
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(360, 640));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container
          .read(appLanguageProvider.notifier)
          .setLanguage(AppLanguage.en);
      final host = ValueNotifier<TowerRun>(start);
      final gift = TowerReward(
        TowerRewardKind.skill,
        id: 'precision_thrust',
        clan: clan,
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildAppTheme(
              container.read(appPaletteProvider).schemeFor(Brightness.light),
            ),
            home: Scaffold(
              body: Center(
                child: ValueListenableBuilder<TowerRun>(
                  valueListenable: host,
                  builder: (_, run, __) => Consumer(
                    builder: (c, ref, _) => SizedBox(
                      width: 122,
                      height: 201,
                      child: towerStyledCardFor(ref, run, data, gift),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await settleRounds(tester, rounds: 12, realMs: 30);
      expect(find.byKey(const Key('tower_oath_pips')), findsOneWidget);
      expect(find.byKey(const Key('tower_oath_pip_3')), findsOneWidget);
      expect(find.textContaining('Standing'), findsNothing);
      host.value = sworn;
      await settleRounds(tester, rounds: 6, realMs: 30);
      expect(find.byKey(const Key('tower_oath_pips')), findsNothing);
      expect(find.textContaining('Standing'), findsOneWidget);
      expect(find.text('Oath'), findsNothing);
    },
  );
}
