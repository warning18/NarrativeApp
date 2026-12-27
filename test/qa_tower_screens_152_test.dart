// QA, L3 of v2.10.152: a read-through of the Tower screens that changed since
// v2.10.101, drawn in the real app at 360 x 740 (ratio 1, text scale 1.0),
// English and French. Only with QA_SHOTS=<folder>: pictures in
// <folder>/<en|fr>/NN-name.png, `_overflow.txt` (every layout error, with the
// screen it met) and `_audit.txt` (texts cut by an ellipsis, buttons small or
// off the screen). QA_SHOTS_ONLY=arrival,bargain,onechoice,foedice,doll,
// settings (a comma list) draws only those groups. The run is in
// test/support/tower_screens_152.dart. It never edits lib/ or assets/.
//
//   QA_SHOTS=/tmp/claude-0/shots152 flutter test --timeout none \
//       test/qa_tower_screens_152_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart'
    show towerPerkPurse;
import 'package:narrative_data_app/data/tower/tower_dice.dart' show towerDiceOf;
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart' show trFor;
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  final out = Platform.environment['QA_SHOTS'];
  if (out == null || out.isEmpty) {
    test('the Tower screens are drawn only with QA_SHOTS', () {});
    return;
  }
  final only = (Platform.environment['QA_SHOTS_ONLY'] ?? '')
      .split(',')
      .where((s) => s.isNotEmpty)
      .toSet();
  bool wanted(String group) => only.isEmpty || only.contains(group);

  setUpAll(() {
    Directory(out).createSync(recursive: true);
    if (only.isEmpty) {
      for (final f in ['_overflow.txt', '_audit.txt', '_states.txt']) {
        final file = File('$out/$f');
        if (file.existsSync()) file.deleteSync();
      }
    }
  });
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    towerPouchOverride = false;
    towerDoorsOverride = false;
  });
  tearDown(() {
    towerPanelLayout.value = null;
    towerDoorsOverride = null;
    towerPouchOverride = null;
    towerFreshBargainsOverride = null;
    towerFreshDoorsOverride = null;
  });

  void note(String text) {
    File('$out/_states.txt')
        .writeAsStringSync('$text\n', mode: FileMode.append);
    debugPrint('QA152 $text');
  }

  Future<Rig152> rig(
    WidgetTester tester,
    AppLanguage lang,
    String group,
  ) async {
    await tester.runAsync(loadAppFonts);
    final r = Rig152(tester, out, lang)..screen = group;
    r.listen();
    return r;
  }

  const langs = [AppLanguage.en, AppLanguage.fr];

  // -------------------------------------------------------------------------
  // 4. The floor-arrival pop-in.
  for (final lang in langs) {
    if (!wanted('arrival')) break;
    testWidgets('floor arrival ${lang.name}', (tester) async {
      final r = await rig(tester, lang, 'arrival');
      final base = climb152(5);
      TowerRun at(int floor, {int heat = 0, int seed = 5}) =>
          withHeat152(climb152(seed).copyWith(floor: floor), heat);
      // The first seed whose [floor] (at [heat]) has a row of [kind].
      TowerRun? scan(
        TowerFloorEffectKind kind, {
        List<int>? floors,
        int heat = 0,
        int minRows = 1,
      }) {
        for (var seed = 1; seed < 200; seed++) {
          for (final f in floors ?? [for (var i = 2; i <= 30; i++) i]) {
            final run = at(f, heat: heat, seed: seed);
            final rows = towerFloorEffectsOf(run, data152);
            if (rows.any((e) => e.kind == kind) && rows.length >= minRows) {
              return run;
            }
          }
        }
        return null;
      }

      TowerRun? plain;
      for (var seed = 1; seed < 100 && plain == null; seed++) {
        for (var f = 2; f < 9 && plain == null; f++) {
          if (towerFloorEffectsOf(at(f, seed: seed), data152).isEmpty) {
            plain = at(f, seed: seed);
          }
        }
      }
      TowerRun? plainQuiet;
      for (var seed = 1; seed < 100 && plainQuiet == null; seed++) {
        for (var f = 2; f < 9 && plainQuiet == null; f++) {
          final run = climb152(seed, events: 0).copyWith(floor: f);
          if (towerFloorEffectsOf(run, data152).isEmpty) plainQuiet = run;
        }
      }
      final hexed =
          at(7).copyWith(bargainDeals: {6: 'courtier:4'}, bargainTaken: {6});
      final cases = <(String, TowerRun?)>[
        ('plain-banner', plain),
        ('plain-banner-no-event', plainQuiet),
        ('boss-floor-10', at(10)),
        ('warden-floor-5', at(5)),
        ('ambush', scan(TowerFloorEffectKind.ambush)),
        (
          'elite',
          scan(
            TowerFloorEffectKind.elite,
            floors: [
              for (var i = 2; i <= 30; i++)
                if (i % 5 != 0) i,
            ],
          ),
        ),
        ('hex', hexed),
        ('affixes', scan(TowerFloorEffectKind.affix, minRows: 2)),
        (
          'weather',
          scan(
            TowerFloorEffectKind.weather,
            floors: [
              for (var i = 11; i <= 30; i++)
                if (i % 5 != 0) i,
            ],
          ),
        ),
        ('storm', scan(TowerFloorEffectKind.storm, floors: [5, 10, 15, 20])),
        ('heat3-floor-8', at(8, heat: 3)),
        ('heat5-floor-8', at(8, heat: 5)),
        ('heat5-boss-10', at(10, heat: 5)),
        ('heat3-boss-10', at(10, heat: 3)),
      ];
      // The busiest floor found (most rows), Heat 5 with a Hex on a storm.
      var busiest = at(10, heat: 5);
      var most = 0;
      for (var seed = 1; seed < 120; seed++) {
        for (final f in [5, 10, 15, 20, 25, 30]) {
          final run = at(f, heat: 5, seed: seed).copyWith(
            bargainDeals: {f - 1: 'courtier:4'},
            bargainTaken: {f - 1},
          );
          final n = towerFloorEffectsOf(run, data152).length;
          if (n > most) {
            most = n;
            busiest = run;
          }
        }
      }
      cases.add(('busiest-$most-rows', busiest));
      expect(base.floor, 1);

      for (final (name, run) in cases) {
        r.screen = 'arrival $name';
        if (run == null) {
          note('[${r.code}] arrival $name: NO STATE FOUND');
          continue;
        }
        final rows = towerFloorEffectsOf(run, data152);
        note(
          '[${r.code}] arrival $name: seed ${run.seed} floor ${run.floor} '
          'heat ${run.heat} rows ${rows.map((e) => e.kind.name).join(',')}',
        );
        await r.boot(runPrefs152(run, arrival: true));
        await r.tapKey('menu_tower', rounds: 6);
        await r.tapKey('tower_continue', rounds: 2);
        for (var i = 0; i < 25; i++) {
          if (r.has('tower_arrival_panel') || r.has('tower_arrival_banner')) {
            break;
          }
          await r.settle(1);
        }
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(
          Duration(milliseconds: name.startsWith('plain') ? 120 : 250),
        );
        if (!(r.has('tower_arrival_panel') || r.has('tower_arrival_banner'))) {
          note('[${r.code}] arrival $name: THE POP-IN NEVER SHOWED');
        }
        await r.shot('arrival-$name', pauseMs: 0, audit: false);
      }
      r.flush();
    });
  }

  // -------------------------------------------------------------------------
  // 5. The Bargain card of the six characters.
  for (final lang in langs) {
    if (!wanted('bargain')) break;
    testWidgets('bargains ${lang.name}', (tester) async {
      final r = await rig(tester, lang, 'bargain');
      for (final deal in TowerBargainDeal.values) {
        final floors = deal == TowerBargainDeal.tally
            ? [2, 3, 4]
            : deal == TowerBargainDeal.broker
                ? [12, 13, 14, 16, 17]
                : [7, 8, 9];
        var run = findEvent152(TowerEventKind.bargain, floors);
        if (run == null) {
          note('[${r.code}] bargain ${deal.name}: NO BARGAIN LANDING FOUND');
          continue;
        }
        run = run.copyWith(
          coins: 60,
          potions: 2,
          bargainDeals: {...run.bargainDeals, run.store!: deal.name},
        );
        r.screen = 'bargain ${deal.name}';
        final view = towerEventOf(run, data152)!;
        note(
          '[${r.code}] bargain ${deal.name}: seed ${run.seed} store floor '
          '${run.store} deal ${view.deal} cost ${view.dealCost} gain '
          '${view.dealGain} maxHealthCost ${view.maxHealthCost}',
        );
        await r.boot(runPrefs152(run));
        await r.openTower();
        if (!r.has('tower_bargain')) {
          note(
            '[${r.code}] bargain ${deal.name}: THE CARD IS NOT ON SCREEN: '
            '${r.texts()}',
          );
        }
        await r.shotScrolling('bargain-${deal.name}', pages: 2);
        final accept = find.byKey(const Key('tower_bargain_accept'));
        final refuse = find.byKey(const Key('tower_bargain_refuse'));
        if (accept.evaluate().isEmpty || refuse.evaluate().isEmpty) {
          note('[${r.code}] bargain ${deal.name}: accept/refuse MISSING');
        } else {
          final a = tester.getRect(accept.first);
          final f = tester.getRect(refuse.first);
          note('[${r.code}] bargain ${deal.name}: accept $a refuse $f');
        }
      }
      r.flush();
    });
  }

  // -------------------------------------------------------------------------
  // 1. The one-choice landing steps.
  for (final lang in langs) {
    if (!wanted('onechoice')) break;
    testWidgets('one choice ${lang.name}', (tester) async {
      final r = await rig(tester, lang, 'onechoice');

      // The door step (a fork's landing): the Shrine, the Cache.
      towerDoorsOverride = true;
      TowerRun fork(
        int k,
        List<String> doors, {
        List<String> taken = const [],
      }) =>
          towerDealDoors(
            climb152(5, rules: 12).copyWith(
              floor: towerForkFloors[k] + 1,
              crest: towerForkFloors[k],
              doors: taken,
              doorOffer: doors,
              health: 15,
              coins: 20,
            ),
            data: data152,
          );
      for (final (name, run) in [
        ('shrine-cache-parley', fork(0, ['shrine', 'cache', 'parley'])),
        (
          'rest-shortcut-elite',
          fork(1, ['rest', 'shortcut', 'elite'], taken: ['merchant']),
        ),
        (
          'merchant-cache-shrine',
          fork(2, ['merchant', 'cache', 'shrine'], taken: ['rest', 'parley']),
        ),
      ]) {
        r.screen = 'door step $name';
        await r.boot(runPrefs152(run));
        await r.openTower();
        if (!r.has('tower_door_step')) {
          note('[${r.code}] door step $name: NOT SHOWN: ${r.texts()}');
        }
        await r.shotScrolling('door-$name', pages: 2);
        for (final i in [0, 1, 2]) {
          if (await r.tapKey('tower_door_$i', rounds: 4)) {
            await r.shot('door-$name-picked$i');
          }
        }
      }
      towerDoorsOverride = false;

      // The merchant's store: a menu of goods, one pop-in each.
      final shop = findEvent152(TowerEventKind.merchant, [10]);
      if (shop == null) {
        note('[${r.code}] store: NO MERCHANT LANDING FOUND');
      } else {
        r.screen = 'store menu';
        await r.boot(runPrefs152(shop.copyWith(coins: 40)));
        await r.openTower();
        await r.shotScrolling('store-menu', pages: 2);
        final goods = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('tower_good_') &&
              !(w.key! as ValueKey<String>).value.startsWith(
                    'tower_good_dialog',
                  ) &&
              (w.key! as ValueKey<String>).value != 'tower_good_buy',
        );
        final n = goods.evaluate().length;
        note('[${r.code}] store: $n goods');
        for (var i = 0; i < n && i < 4; i++) {
          final g = find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('tower_good_') &&
                !(w.key! as ValueKey<String>).value.startsWith(
                      'tower_good_dialog',
                    ) &&
                (w.key! as ValueKey<String>).value != 'tower_good_buy',
          );
          if (g.evaluate().length <= i) break;
          await tester.ensureVisible(g.at(i));
          await tester.pump();
          await tester.tap(g.at(i), warnIfMissed: false);
          await r.settle(8);
          await r.shot('store-good-$i');
          // Close the pop-in again.
          final close = find.byKey(const Key('tower_good_back'));
          if (close.evaluate().isNotEmpty) {
            await tester.tap(close.first, warnIfMissed: false);
          } else {
            await tester.tapAt(const Offset(180, 20));
          }
          await r.settle(6);
        }
      }

      // The event step: a shortcut, a parley.
      for (final kind in [TowerEventKind.shortcut, TowerEventKind.parley]) {
        final run = findEvent152(kind, [
          for (var f = 2; f < 29; f++)
            if (f % 5 != 0) f,
        ]);
        if (run == null) {
          note('[${r.code}] event ${kind.name}: NO LANDING FOUND');
          continue;
        }
        r.screen = 'event ${kind.name}';
        note(
          '[${r.code}] event ${kind.name}: seed ${run.seed} floor ${run.floor}',
        );
        await r.boot(runPrefs152(run));
        await r.openTower();
        await r.shotScrolling('event-${kind.name}', pages: 2);
      }

      // The pedlar's pop-in (Purse) and the Fight-with-a-die buttons.
      TowerRun? purse;
      for (final id in data152.dice.keys) {
        final run = towerStart(
          seed: 3,
          raceId: 'human',
          professionId: 'warrior',
          events: towerEventsLive,
          rules: towerRulesLive,
          perks: [towerPerkPurse],
          startUnlocks: [id],
          unlocksOwned: 1,
          data: data152,
        ).copyWith(floor: 3, coins: 9);
        if (towerDiceOf(run, data152).length >= 2) {
          purse = run;
          break;
        }
      }
      if (purse == null) {
        note('[${r.code}] pedlar: NO TWO-DICE START FOUND');
      } else {
        r.screen = 'pedlar';
        await r.boot(runPrefs152(purse));
        await r.openTower();
        if (!r.has('tower_pedlar_dialog')) {
          note('[${r.code}] pedlar: NOT SHOWN: ${r.texts()}');
        }
        await r.shot('pedlar-popin');
        await r.tapKey('tower_pedlar_no', rounds: 8);
        r.screen = 'fight with a die';
        await r.shotScrolling('landing-fight-with-die', pages: 2);
      }

      // The plain landing (one Fight button) of the same climb.
      r.screen = 'plain landing';
      final plain = climb152(11, events: 0).copyWith(floor: 2);
      await r.boot(runPrefs152(plain));
      await r.openTower();
      await r.shotScrolling('landing-plain', pages: 2);
      r.flush();
    });
  }

  // -------------------------------------------------------------------------
  // 1b. The card tables: a hand with one stat card (the trial), the lone oath.
  for (final lang in langs) {
    if (!wanted('tables')) break;
    testWidgets('card tables ${lang.name}', (tester) async {
      final r = await rig(tester, lang, 'tables');
      TowerRun won(int seed, int floor, {bool one = false}) {
        final at = climb152(seed).copyWith(floor: floor, oneStatCard: one);
        final run = at.copyWith(health: towerHeroOf(at, data152).maxHealth);
        return towerAfterFight(run, data152, won: true, healthLeft: run.health);
      }

      final lone = climb152(5).copyWith(
        status: TowerStatus.choosing,
        offer: [
          TowerReward(
            TowerRewardKind.clanOath,
            id: climb152(5).oathsLeft.first,
          ),
        ],
      );
      for (final (name, run) in [
        ('hand-floor-4', won(3, 4)),
        ('hand-floor-4-one-stat-card', won(3, 4, one: true)),
        ('hand-floor-9-one-stat-card', won(5, 9, one: true)),
        ('hand-floor-14', won(5, 14)),
        ('lone-oath', lone),
      ]) {
        r.screen = 'table $name';
        note(
          '[${r.code}] table $name: status ${run.status.name} offer '
          '${run.offer.map((o) => '${o.kind.name}:${o.id}').join(',')} '
          'picks ${towerPendingPicks(run)}',
        );
        await r.boot(runPrefs152(run));
        await r.openTower();
        if (r.has('loot_sheet_take')) {
          await r.shot('table-$name-0-loot');
          await r.tapKey('loot_sheet_take', rounds: 10);
        }
        await r.settle(10);
        await r.shotScrolling('table-$name', pages: 2);
      }
      r.flush();
    });
  }

  // -------------------------------------------------------------------------
  // 2. Foe dice in the Tower fight.
  for (final lang in langs) {
    if (!wanted('foedice')) break;
    testWidgets('foe dice ${lang.name}', (tester) async {
      final r = await rig(tester, lang, 'foedice');
      for (final (name, floor, seed, race, calling) in [
        ('single-floor-3', 3, 3, 'human', 'warrior'),
        ('pack-floor-23', 23, 3, 'human', 'warrior'),
        ('boss-floor-10', 10, 3, 'human', 'warrior'),
        ('ranger-pack-floor-23', 23, 3, 'elf', 'ranger'),
        ('mage-boss-floor-10', 10, 3, 'elf', 'mage'),
        ('rogue-single-floor-3', 3, 3, 'human', 'rogue'),
      ]) {
        r.screen = 'foe dice $name';
        final run = climb152(
          seed,
          race: race,
          calling: calling,
        ).copyWith(floor: floor);
        await r.boot(runPrefs152(run), fightSeed: 1);
        await r.openTower();
        await r.tapKey('tower_fight', rounds: 12);
        await r.settle(6);
        await r.shot('fight-$name-1-entry');
        final enter = find.text(trFor(lang, 'enter_battle_button'));
        if (enter.evaluate().isNotEmpty) {
          await tester.ensureVisible(enter);
          await tester.pump();
          await tester.tap(enter, warnIfMissed: false);
          await r.settle(4);
          await r.shot('fight-$name-2-entered');
          await r.settle(8);
        }
        final roll = find.text(trFor(lang, 'roll_dice_button'));
        if (roll.evaluate().isNotEmpty) {
          await r.shot('fight-$name-3-before-roll');
          await tester.tap(roll.first, warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 150));
          await r.shot('fight-$name-4-rolling');
          await tester.pump(const Duration(milliseconds: 250));
          await r.shot('fight-$name-5-tray', audit: false);
          await r.settle(40);
        } else {
          note('[${r.code}] foe dice $name: no Roll button: ${r.texts()}');
        }
        await r.shot('fight-$name-6-icons');
        final chips = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('foe_die_chip_'),
        );
        note('[${r.code}] foe dice $name: ${chips.evaluate().length} chips');
        for (var i = 0; i < chips.evaluate().length && i < 2; i++) {
          await tester.tap(chips.at(i), warnIfMissed: false);
          await r.settle(8);
          await r.shot('fight-$name-7-detail$i');
          await tester.tapAt(const Offset(180, 30));
          await r.settle(6);
        }
      }
      r.flush();
    });
  }

  // -------------------------------------------------------------------------
  // 3. The hero doll on the creation screen.
  for (final lang in langs) {
    if (!wanted('doll')) break;
    testWidgets('hero doll ${lang.name}', (tester) async {
      final r = await rig(tester, lang, 'doll');
      const peoples = ['dwarf', 'elf', 'human', 'orc', 'voidkin'];
      const callings = ['cleric', 'mage', 'ranger', 'rogue', 'warrior'];
      Future<void> turn(int steps) async {
        final fig = find.byKey(const Key('rp_doll_figure'));
        if (fig.evaluate().isEmpty) return;
        final g = await tester.startGesture(tester.getCenter(fig));
        for (var k = 0; k < steps; k++) {
          await g.moveBy(const Offset(40, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await g.up();
        await r.settle(4);
      }

      for (final (pi, people) in peoples.indexed) {
        r.screen = 'doll $people';
        await r.boot({});
        await r.openTower(continueRun: false);
        if (!r.has('rp_doll_figure')) {
          note('[${r.code}] doll $people: NO DOLL ON SCREEN: ${r.texts()}');
          continue;
        }
        for (var i = 0; i < pi; i++) {
          await r.tapKey('rp_doll_next', rounds: 6);
        }
        await r.shot('doll-$people-people-east');
        await turn(4);
        await r.shot('doll-$people-people-turned4');
        await turn(4);
        await r.shot('doll-$people-people-turned8');
        // Choose the people: the callings.
        await r.tapKey('rp_doll_choose', rounds: 8);
        // The first calling shown; step through the five.
        final first = find.byKey(const Key('rp_doll_figure'));
        if (first.evaluate().isEmpty) {
          note('[${r.code}] doll $people: no figure on the callings step');
          continue;
        }
        for (final (ci, calling) in callings.indexed) {
          if (ci > 0) await r.tapKey('rp_doll_next', rounds: 6);
          r.screen = 'doll $people $calling';
          final card = find.byKey(Key('choice_card_$calling'));
          if (card.evaluate().isEmpty) {
            note('[${r.code}] doll $people: calling step $ci is not $calling');
          }
          await r.shot('doll-$people-$calling-east');
          await turn(4);
          await r.shot('doll-$people-$calling-turned4');
          await turn(4);
          await r.shot('doll-$people-$calling-turned8');
        }
        // Choose the last calling (warrior) when it is open: the summary and
        // Climb.
        if (await r.tapKey('rp_doll_choose', rounds: 8)) {
          await r.shotScrolling('doll-$people-chosen-warrior', pages: 1);
        }
      }
      r.flush();
    });
  }

  // -------------------------------------------------------------------------
  // 6. The Settings rows of the trials.
  for (final lang in langs) {
    if (!wanted('settings')) break;
    testWidgets('settings trials ${lang.name}', (tester) async {
      final r = await rig(tester, lang, 'settings');
      r.screen = 'settings';
      await r.boot({});
      await r.tapKey('menu_settings', rounds: 8);
      const rows = [
        'tower_motion_setting',
        'tower_auto_roll_setting',
        'tower_presence_setting',
        'tower_mage_mana_setting',
        'tower_one_stat_card_setting',
        'tower_early_embers_setting',
        'tower_fresh_bargains_setting',
        'tower_fresh_doors_setting',
      ];
      for (final key in rows) {
        final f = find.byKey(Key(key));
        for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
          final v = find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          );
          await tester.drag(v.first, const Offset(0, -250));
          await tester.pump(const Duration(milliseconds: 60));
        }
        if (f.evaluate().isEmpty) {
          note('[${r.code}] settings $key: ROW NOT FOUND');
          continue;
        }
        r.screen = 'settings $key';
        await tester.ensureVisible(f.first);
        await tester.pump(const Duration(milliseconds: 100));
        // Put the row near the top of the window.
        final v = find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        );
        final dy = tester.getTopLeft(f.first).dy - 80;
        await tester.drag(v.first, Offset(0, -dy), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 200));
        await r.shot('settings-$key');
      }
      r.flush();
    });
  }
}
