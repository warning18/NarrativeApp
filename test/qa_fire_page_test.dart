// QA guard (the fire page emptied, 2.10.522; found by hand on 26 December
// 2026): by the fire the health is said once, nothing at the top of the page
// lies on something else, and with the bag open every tab takes a tap at its
// middle. On a cleared floor the old header was drawn over the back arrow and
// the floor's number, and the notes button covered the Spells tab.
//
// Real app, saved climbs, the user's phone with its bars.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireOn;
import 'package:narrative_data_app/screens/tower/tower_bookmarks.dart'
    show TowerBookmark;

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

/// A climb as a won floor leaves it, nothing to choose: [elite] or plain.
TowerRun _cleared({required bool elite}) {
  TowerRun? found;
  for (var seed = 1; seed <= 40 && found == null; seed++) {
    playTowerRun(
      seed: seed,
      data: data152,
      professionId: 'warrior',
      onTable: (run, _) {
        final floor = towerFloorOf(run, data152);
        if (run.offer.isEmpty &&
            !run.checkPending &&
            towerPendingPicks(run) == 0 &&
            !run.atPouchStep &&
            run.pendingGear == null &&
            run.stallOffer.isEmpty &&
            towerEventOf(run, data152) == null &&
            (floor.elite || floor.elitePack) == elite) {
          found ??= run;
        }
      },
    );
  }
  return found ?? (throw StateError('no such floor'));
}

TowerRun _hurt(TowerRun run) =>
    run.copyWith(health: (towerHeroOf(run, data152).maxHealth * .6).round());

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    towerBonfireOn = true;
  });
  tearDown(() => towerBonfireOn = false);

  for (final (name, run) in [
    ('a floor to fight', () => climb152(3).copyWith(floor: 3)),
    ('a cleared floor', () => _cleared(elite: false)),
    ('a cleared Elite floor', () => _cleared(elite: true)),
  ]) {
    testWidgets(
      '$name: the fire page says each thing once and covers nothing',
      (tester) async {
        final saved = _hurt(run());
        final rig = Rig152(tester, '/tmp/qa_fire_page', AppLanguage.fr);
        await rig.boot(runPrefs152(saved), size: const Size(384, 832));
        usePhone(tester, const Size(384, 832), bars: (41, 48));
        await rig.openTower();
        await rig.settle(20);
        expect(rig.has('tower_bonfire'), isTrue, reason: 'not by the fire');
        if (rig.has('tower_vica_ok')) await rig.tapKey('tower_vica_ok');

        // Every line of words on the page, where it stands.
        final said = <(String, Rect)>[
          for (final e in find.byType(RichText).hitTestable().evaluate())
            if ((e.widget as RichText).text.toPlainText().trim()
                    // (An icon is a letter of its own font, U+E000 on.)
                    case final String t
                when t.isNotEmpty && t.runes.first < 0xE000)
              (t, tester.getRect(find.byWidget(e.widget))),
        ];
        final health = [
          for (final (t, _) in said)
            if (RegExp(
              '${saved.health}\\s*/\\s*'
              '${towerHeroOf(saved, data152).maxHealth}',
            ).hasMatch(t))
              t,
        ];
        expect(health, hasLength(1), reason: 'the health, told once: $said');

        // The top of the page: its words and its buttons, two by two.
        final top = <(String, Rect)>[
          for (final (t, r) in said)
            if (r.bottom < 200) ('"$t"', r),
          for (final k in ['tower_leave', 'tower_fire_sky', 'feedback_button'])
            if (rig.has(k)) (k, tester.getRect(find.byKey(Key(k)).first)),
        ];
        final over = <String>[];
        for (var i = 0; i < top.length; i++) {
          for (var j = i + 1; j < top.length; j++) {
            final (a, ra) = top[i];
            final (b, rb) = top[j];
            final both = ra.intersect(rb);
            // The words of the weather's own sign stand inside it.
            if (b == 'tower_fire_sky' && rb.inflate(1).contains(ra.center)) {
              continue;
            }
            if (both.width > 2 && both.height > 2) over.add('$a on $b ($both)');
          }
        }
        expect(over, isEmpty, reason: over.join('\n'));

        // The bag open: each tab opens its own panel, tapped at its middle.
        await rig.tapKey('tower_fire_bag');
        for (final b in TowerBookmark.values.reversed) {
          final tab = find.byKey(Key('tower_bookmark_${b.name}'));
          expect(tab, findsOneWidget);
          await tester.tapAt(tester.getCenter(tab));
          await rig.settle(10);
          expect(
            rig.has('tower_bookmark_panel_${b.name}'),
            isTrue,
            reason: 'the ${b.name} tab, tapped, does not open its panel',
          );
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  }
}
