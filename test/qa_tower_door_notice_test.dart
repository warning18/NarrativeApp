// QA: the door page's line on the clans' standing stays readable when one
// card moves several clans at once (three or more at one door in eleven), in
// French with large text on a small phone as on a tall one; and no weather
// falls over it, nor over the Level Up's choice of a stat.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show towerDoorNotice;
import 'package:narrative_data_app/widgets/weather_holes.dart' show NoWeather;

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/tower_sweep.dart' show sweepPouchChoice;

/// The smallest letters a player is asked to read, in dp.
const _readable = 10.0;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('no weather over the stat to raise, its title and its button',
      (tester) async {
    (TowerRun, int)? found;
    for (var seed = 1; seed < 60 && found == null; seed++) {
      playTowerRun(
          seed: seed,
          data: data152,
          professionId: 'warrior',
          raceId: 'human',
          progress: towerAllUnlocked,
          pouchChoice: sweepPouchChoice,
          onTable: (run, _) {
            final i =
                run.offer.indexWhere((c) => c.kind == TowerRewardKind.statPick);
            if (i >= 0) found ??= (run, i);
          });
    }
    final (run, i) = found ?? (throw StateError('no stat card'));
    rootBundle.clear();
    InkSprites.reset();
    final rig = Rig152(tester, '', AppLanguage.fr);
    await rig.boot(runPrefs152(run), size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(24);
    await tester.tap(find.byKey(Key('tower_card_$i')).first,
        warnIfMissed: false);
    await rig.settle(12);
    await tester.tap(find.byKey(const Key('tower_take')).first,
        warnIfMissed: false);
    await rig.settle(20);
    final confirm = find.byKey(const Key('tower_stat_confirm'));
    final title = find.textContaining(
        RegExp('choisissez une caractéristique', caseSensitive: false));
    final there = confirm.evaluate().length;
    final wet = [
      for (final (what, f) in [('the button', confirm), ('the title', title)])
        if (f.evaluate().isNotEmpty &&
            find
                .ancestor(of: f.first, matching: find.byType(NoWeather))
                .evaluate()
                .isEmpty)
          what,
    ];
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    expect(there, 1, reason: 'the stat step is up');
    expect(wet, isEmpty, reason: 'the weather falls over $wet');
  });

  /// A table whose card moves [clans] clans and lands on a door.
  (TowerRun, int)? table(int clans) {
    (TowerRun, int)? found;
    for (var seed = 1; seed < 200 && found == null; seed++) {
      playTowerRun(
          seed: seed,
          data: data152,
          professionId: 'warrior',
          raceId: 'human',
          progress: towerAllUnlocked,
          pouchChoice: sweepPouchChoice,
          onTable: (run, _) {
            for (var i = 0; i < run.offer.length && found == null; i++) {
              // A rank-up asks nothing more: the door comes next.
              if (run.offer[i].kind != TowerRewardKind.rankUp) continue;
              final next = towerPick(run, data152, i);
              if (next.isOver || !towerDoorPending(next)) continue;
              final was = towerStandingOf(run, data152);
              final now = towerStandingOf(next, data152);
              if (now.keys.where((c) => now[c] != was[c]).length == clans) {
                found = (run, i);
              }
            }
          });
    }
    return found;
  }

  for (final clans in [1, 3]) {
    final at = table(clans);
    for (final (size, scale) in const [
      (Size(360, 640), 1.3),
      (Size(384, 832), 1.0),
    ]) {
      testWidgets('$clans clan(s) moved, ${size.width.round()} wide, x$scale',
          (tester) async {
        final (run, i) = at ?? (throw StateError('no such table'));
        rootBundle.clear();
        InkSprites.reset();
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final rig = Rig152(tester, '', AppLanguage.fr);
        await rig.boot(runPrefs152(run), size: size);
        await rig.openTower();
        await rig.settle(24);
        final card = find.byKey(Key('tower_card_$i'));
        await tester.ensureVisible(card.first);
        await tester.tap(card.first, warnIfMissed: false);
        await rig.settle(12);
        await tester.tap(find.byKey(const Key('tower_take')).first,
            warnIfMissed: false);
        await rig.settle(30);
        final notice = find.byKey(const Key('tower_door_notice'));
        final shown = notice.evaluate().length;
        final said = towerDoorNotice.value;
        final dry = find
            .ancestor(of: notice, matching: find.byType(NoWeather))
            .evaluate()
            .isNotEmpty;
        var smallest = double.infinity;
        for (final e in find
            .descendant(of: notice, matching: find.byType(RichText))
            .evaluate()) {
          final line = e.widget as RichText;
          final drawn = line.textScaler.scale(line.text.style?.fontSize ?? 14) *
              e.renderObject!.getTransformTo(null).entry(0, 0);
          if (drawn < smallest) smallest = drawn;
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
        expect(shown, 1, reason: 'the door page says nothing ($said)');
        expect(dry, isTrue, reason: 'the weather falls over the line');
        expect(smallest, greaterThanOrEqualTo(_readable),
            reason: '"$said" is drawn ${smallest.toStringAsFixed(1)} dp high');
      });
    }
  }
}
