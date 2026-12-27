// The Tower's death recap on the end screen, its panel: a boss that burst the hero down, an Elite with an affix. 412 EN and
// 360 FR. Pictures with UX_SHOTS=<folder>.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_recap.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

TowerRun _dead(TowerKiller killer) => TowerRun(
      seed: 1,
      raceId: 'human',
      professionId: 'warrior',
      floor: killer.floor,
      health: 0,
      status: TowerStatus.dead,
      killer: killer,
    );

void main() {
  final shots = Platform.environment['UX_SHOTS'];

  // One test for every case (a second one in a file leaks the first's state).
  testWidgets('the recap on the end screen, panel and card', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final killers = <(String, TowerKiller)>[
      (
        'boss',
        const TowerKiller(
          floor: 20,
          foeId: 'slum_thug',
          boss: true,
          round: 4,
          hits: [
            TowerKillerHit(source: 'slum_thug', skill: 'hit', damage: 14),
            TowerKillerHit(source: 'slum_thug', skill: 'hit', damage: 22),
            TowerKillerHit(source: 'slum_thug', skill: 'hit', damage: 31),
          ],
          potionsLeft: 1,
          cause: TowerDeathCause.boss,
          healthBefore: 60,
          maxHealth: 80,
          potionsBefore: 1,
        ),
      ),
      (
        'elite',
        const TowerKiller(
          floor: 12,
          foeId: 'slum_thug',
          elite: true,
          affixes: ['venomous'],
          round: 3,
          hits: [
            TowerKillerHit(source: 'slum_thug', skill: 'hit', damage: 9),
            TowerKillerHit(source: '', skill: 'poison', damage: 6),
          ],
          potionsLeft: 0,
          cause: TowerDeathCause.status,
          affix: 'venomous',
          healthBefore: 40,
          maxHealth: 70,
        ),
      ),
    ];
    for (final (lang, width) in <(String, double)>[('en', 412), ('fr', 360)]) {
      {
        for (final (name, killer) in killers) {
          SharedPreferences.setMockInitialValues({'app_language': lang});
          usePhone(tester, Size(width, 1500));
          final key = GlobalKey();
          await tester.pumpWidget(
            ProviderScope(
              child: RepaintBoundary(
                key: key,
                child: MaterialApp(
                  home: TowerEndScreen(
                    run: _dead(killer),
                    progress: const TowerProgress(bestFloor: 14),
                  ),
                ),
              ),
            ),
          );
          await settleRounds(tester, rounds: 12, realMs: 30);
          final why = '$name $lang';
          expect(tester.takeException(), isNull, reason: why);
          expect(
            find.byKey(const Key('tower_recap_panel')),
            findsOneWidget,
            reason: why,
          );
          expect(
            find.byKey(const Key('tower_recap_foe')),
            findsOneWidget,
            reason: why,
          );
          expect(
            find.byKey(const Key('tower_recap_hint')),
            findsOneWidget,
            reason: '$why: Narrative\'s hint line',
          );
          if (shots != null) {
            Directory(shots).createSync(recursive: true);
            await tester.runAsync(() async {
              final b = key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
              final image = await b.toImage(pixelRatio: 2);
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              File('$shots/recap-$name-$lang-${width.toInt()}-panel.png')
                  .writeAsBytesSync(bytes!.buffer.asUint8List());
            });
          }
          await tester.pumpWidget(const SizedBox());
        }
      }
    }
  });
}
