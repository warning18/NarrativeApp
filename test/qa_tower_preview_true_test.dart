// QA guard for #1848 (the players of December 2026: 21 shown, 63 dealt; 43
// shown, 22 dealt). On real Tower fights, the bot's own heroes on the floors
// they reached and the floors' own foes, every strike must take from each foe
// at least what its bar announced before Confirm: the number shown is the
// sure minimum (a critical, a tick or an ally may add to it). Since #1918 a
// resistance not met yet takes nothing from it: it is counted, with a "?".
//
// It also counts the strikes that dealt more than twice the number shown:
// criticals do it now and then, a weakness left out does it every time. Beside
// a "?" (an element not tried on the foe yet) the number is half the blow. The
// blow itself is read there (fight_events.dart), not what a poison takes after
// it: under the Mire's oath a small strike leaves up to 4 on the foe.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/fight_bars.dart';

class _Reached implements Exception {}

/// The bot's climb of [seed] as it stands before the fight of a floor at or
/// above [floor]; null when it dies sooner.
TowerRun? _at(String calling, int seed, int floor) {
  TowerRun? found;
  try {
    playTowerRun(
        seed: seed,
        data: data152,
        professionId: calling,
        progress: towerAllUnlocked,
        onTable: (run, i) {
          final next = towerBotGear(towerPick(run, data152, i), data152);
          // A landing with nothing to choose first: its fight is next.
          if (next.floor < floor ||
              next.status != TowerStatus.climbing ||
              next.pendingGear != null ||
              towerLandingStepOf(next, data152) != TowerLandingStep.fight) {
            return;
          }
          found = next;
          throw _Reached();
        });
  } on _Reached {
    // The rest of the climb is not played.
  }
  return found;
}

/// The fight's button that says [label], when it can be pressed.
Finder? _ready(WidgetTester tester, String label) {
  final text = find.text(label).hitTestable();
  if (text.evaluate().isEmpty) return null;
  final button = find.ancestor(
      of: text.first,
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));
  return button.evaluate().isNotEmpty &&
          tester.widget<ButtonStyleButton>(button.first).enabled
      ? text.first
      : null;
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  // [climbs]: a calling, the seed of the bot's climb and the floor from which
  // a fight is played ([last] rounds, no reroll).
  Future<void> play(WidgetTester tester, List<(String, int, int)> climbs,
      {int last = 3}) async {
    var strikes = 0, over = 0;
    final short = <String>[];
    for (final (calling, seed, floor) in climbs) {
      final found = _at(calling, seed, floor);
      expect(found, isNotNull,
          reason: 'the $calling of seed $seed no longer reaches floor $floor: '
              'pick another seed');
      final run = found!.copyWith(
          health: towerHeroOf(found, data152).maxHealth, decFixes: true);
      final rig = Rig152(tester, '', AppLanguage.en);
      await rig.boot(runPrefs152(run),
          size: const Size(412, 900), fightSeed: seed);
      await rig.openTower();
      await rig.settle(14);
      for (final k in ['tower_event_intro', 'tower_ambush_banner']) {
        if (!rig.has(k)) continue;
        await tester.tap(find.byKey(Key(k)).first, warnIfMissed: false);
        await rig.settle(12);
      }
      final hits = <FightHitEvent>[];
      final heard = rig.container
          .read(fightEventsProvider)
          .hits
          .where((h) => h.kind != FightHitKind.foeMove)
          .listen(hits.add);
      addTearDown(heard.cancel);
      final fight = find.textContaining('Fight with ');
      if (fight.evaluate().isNotEmpty) {
        await tester.ensureVisible(fight.first);
        await tester.pump();
        await tester.tap(fight.first, warnIfMissed: false);
        await rig.settle(12);
      } else {
        await rig.tapKey('tower_fight');
      }
      final confirm = trFor(AppLanguage.en, 'confirm_roll_button');
      final roll = trFor(AppLanguage.en, 'roll_dice_button');
      final own = towerHeroOf(run, data152).maxHealth;
      List<FightBar> foes() => [
            for (final b in fightBars(tester))
              if (b.max != own) b,
          ];
      var rounds = 0;
      for (var i = 0; i < 260 && rounds < last; i++) {
        if (_ready(tester, confirm) case final button?) {
          final before = foes();
          final least = [for (final b in before) b.current];
          hits.clear();
          await tester.tap(button);
          // Until the next Roll: the lowest each foe's bar goes.
          for (var s = 0; s < 120; s++) {
            await tester.pump(const Duration(milliseconds: 100));
            final now = foes();
            if (now.length != before.length) break;
            for (var k = 0; k < now.length; k++) {
              if (now[k].max == before[k].max && now[k].current < least[k]) {
                least[k] = now[k].current;
              }
            }
            if (_ready(tester, roll) != null) break;
          }
          rounds++;
          // The most the round's blows took from one foe, no tick counted.
          final blows = <String, int>{};
          for (final h in hits) {
            blows[h.target.id] = (blows[h.target.id] ?? 0) + h.amount;
          }
          final blow = blows.values.fold(0, (a, b) => a > b ? a : b);
          for (var k = 0; k < before.length; k++) {
            final shown = before[k].pending;
            if (shown <= 0) continue;
            strikes++;
            final sure = shown.clamp(0, before[k].current);
            final dealt = before[k].current - least[k];
            final line = '$calling floor ${run.floor} round $rounds: shown '
                '$shown, dealt $dealt, health ${before[k].current}';
            if (dealt < sure) {
              short.add(line);
            }
            // Under a "?" the number is half the blow (#1918).
            final whole = before[k].unsure ? shown * 2 : shown;
            if (dealt > whole * 2 && blow > whole * 2) over++;
          }
        } else if (_ready(tester, roll) case final button?) {
          await tester.tap(button);
        }
        await tester.pump(const Duration(milliseconds: 300));
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)));
      }
      await tester.pumpWidget(const SizedBox());
      await rig.settle(2);
    }
    expect(strikes, greaterThan(climbs.length),
        reason: 'too few strikes seen: the guard checked almost nothing');
    expect(short, isEmpty,
        reason: 'a strike dealt less than its foe\'s bar announced');
    expect(over, 0,
        reason: '$over of $strikes strikes dealt more than twice the number '
            'shown: a weakness is left out of it');
  }

  testWidgets('a strike takes at least the damage announced', (tester) async {
    await play(tester, const [
      ('rogue', 3, 11),
      ('cleric', 11, 16),
      ('ranger', 3, 11),
    ]);
  }, timeout: const Timeout(Duration(minutes: 4)));

  // #1866: the Inker's strike sometimes deals less than shown (39 announced
  // with a full Edge, 25 dealt): the momentum's sure critical was counted on
  // both Flurry hits, and twice with a full Edge.
  testWidgets('the Inker: a strike takes at least the damage announced',
      (tester) async {
    await play(
        tester,
        const [
          ('rogue', 6, 14),
          ('rogue', 8, 21),
          ('rogue', 11, 16),
        ],
        last: 5);
  }, timeout: const Timeout(Duration(minutes: 4)));
}
