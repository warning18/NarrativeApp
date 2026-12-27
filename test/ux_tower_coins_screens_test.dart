// Tower coins on their screens (v2.10.1): the chip, Reroll and Banish on the
// card table, the marks screen's Perks tab, the door's perk slots and the end
// tally. Pictures with UX_SHOTS=<folder> (412 EN, 360 FR).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/tower/tower_marks_shop.dart'
    show towerLooksTabOn, towerMarksCounts;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_marks_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';

import 'package:narrative_data_app/widgets/ink_popup.dart';

final _data = towerDataFromAssets();

TowerRun _table({int coins = 20, int heat = 0}) => towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: _data,
      heat: heat,
      events: 0,
      rules: 2,
    ).copyWith(
      floor: 5,
      coins: coins,
      status: TowerStatus.choosing,
      table: TowerTableKind.loot,
      offer: const [
        TowerReward(TowerRewardKind.skill, id: 'second_wind'),
        TowerReward(TowerRewardKind.skill, id: 'shadow_step'),
        TowerReward(TowerRewardKind.skill, id: 'void_blast'),
      ],
    );

final _full = TowerProgress(
  marks: 214,
  bestFloor: 23,
  runs: 9,
  wins: 3,
  unlocked: {for (final u in towerUnlocks) u.id},
  perks: const {'purse', 'early_word'},
  worn: const ['purse'],
);

String _prog(TowerProgress p) => jsonEncode(p.toJson());

Future<void> _settle(WidgetTester t) => settleRounds(t, rounds: 12, realMs: 30);

/// The Level Up a cleared floor owes, closed (the table is under it).
Future<void> _noLevelUp(WidgetTester t) async {
  final level = find.byType(LevelUpScreen);
  if (level.evaluate().isNotEmpty) {
    Navigator.of(t.element(level)).pop();
    await _settle(t);
  }
}

Future<ProviderContainer> _open(
  WidgetTester t,
  Widget screen, {
  Map<String, Object> prefs = const {},
  Size size = const Size(400, 2400),
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  usePhone(t, size);
  final c = ProviderContainer();
  addTearDown(c.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(home: screen),
    ),
  );
  await _settle(t);
  return c;
}

void main() {
  setUp(() => towerLooksTabOn = true);
  tearDown(() => towerLooksTabOn = false);
  final shots = Platform.environment['UX_SHOTS'];
  setUp(rootBundle.clear);

  testWidgets('the table: coin chip, Reroll and Banish spend coins', (t) async {
    final c = await _open(
      t,
      const TowerFloorScreen(),
      prefs: {towerRunPrefsKey: jsonEncode(_table().toJson())},
    );
    await _noLevelUp(t);
    // The spoils sheet first, then the cards.
    final take = find.text('Take');
    if (take.evaluate().isNotEmpty) {
      await t.tap(take.first);
      await _settle(t);
    }
    await _noLevelUp(t);
    // The table of rules 2 (the styled cards) has no chip: the purse is read in
    // the pop-in of the ways to change the hand (below).
    // Reroll and Banish are in the "Change the hand" pop-in (v2.10.139).
    expect(find.byKey(const Key('tower_reroll')), findsNothing);
    expect(find.byKey(const Key('tower_hand_change')), findsOneWidget);
    await t.tap(find.byKey(const Key('tower_hand_change')));
    await _settle(t);
    expect(find.byKey(const Key('tower_hand_dialog')), findsOneWidget);
    expect(
      find.text('Coins to spend: 20'),
      findsWidgets,
      reason: 'the purse is in the pop-in',
    );
    expect(find.byKey(const Key('tower_hand_skip')), findsOneWidget);
    await t.tap(find.byKey(const Key('tower_reroll')));
    await _settle(t);
    expect(c.read(towerProvider).value!.run!.coins, lessThan(20));
    final after = c.read(towerProvider).value!.run!.coins;
    // The reroll dealt a hand of its own: put the three skills back (Banish
    // takes skills, dice and spells, not gear), then tap one.
    final dealt = c.read(towerProvider).value!.run!;
    await c
        .read(towerProvider.notifier)
        .setRun(dealt.copyWith(offer: _table().offer));
    await _settle(t);
    // Banish works on the card in hand: none is until one is tapped.
    await t.tap(find.byKey(const Key('tower_card_1')));
    await _settle(t);
    await t.tap(find.byKey(const Key('tower_hand_change')));
    await _settle(t);
    await t.tap(find.byKey(const Key('tower_banish')));
    await _settle(t);
    // Cancel and Banish on one row, both clear of the iron frame.
    expect(find.text('Cancel'), findsOneWidget);
    _clearOfFrame(t, find.widgetWithText(TextButton, 'Cancel'));
    _clearOfFrame(t, find.byKey(const Key('tower_banish_yes')));
    expect(
      t.getRect(find.widgetWithText(TextButton, 'Cancel')).center.dy,
      closeTo(
        t.getRect(find.byKey(const Key('tower_banish_yes'))).center.dy,
        1,
      ),
    );
    await t.tap(find.byKey(const Key('tower_banish_yes')));
    await _settle(t);
    expect(c.read(towerProvider).value!.run!.coins, lessThan(after));
    expect(c.read(towerProvider).value!.run!.banished, isNotEmpty);
  });

  testWidgets('the marks screen: Perks tab buys and wears', (t) async {
    final c = await _open(
      t,
      const TowerMarksScreen(),
      prefs: {towerMarksPrefsKey: _prog(_full)},
    );
    expect(find.byKey(const Key('tower_tree_full')), findsOneWidget);
    await t.tap(find.byKey(const Key('tower_marks_tab_1')));
    await _settle(t);
    expect(find.text('Worn'), findsOneWidget);
    await t.tap(find.byKey(const Key('tower_perk_early_word')));
    await _settle(t);
    expect(
      c.read(towerProvider).value!.progress.worn,
      isNot(equals(const ['purse'])),
    );
    await t.tap(find.byKey(const Key('tower_marks_tab_2')));
    await _settle(t);
    expect(find.byKey(const Key('tower_trim_ash')), findsOneWidget);
  });

  // The Marks screen, round 2 (the UX review of 26 December): one open per
  // test (a second open in one test leaves the first provider's state).
  TowerProgress marks({
    int marks = 0,
    Set<String> unlocked = const {},
    Set<String> perks = const {},
    List<String> worn = const [],
    Set<String> trims = const {},
    String? trim,
  }) =>
      TowerProgress(
        marks: marks,
        runs: 9,
        wins: 3,
        bestFloor: 23,
        unlocked: unlocked,
        perks: perks,
        worn: worn,
        trims: trims,
        trim: trim,
      );
  final allUnlocks = {for (final u in towerUnlocks) u.id};

  Future<void> openMarks(WidgetTester t, TowerProgress p, [int? tab]) async {
    await _open(
      t,
      const TowerMarksScreen(),
      prefs: {towerMarksPrefsKey: _prog(p)},
    );
    if (tab != null) {
      await t.tap(find.byKey(Key('tower_marks_tab_$tab')));
      await _settle(t);
    }
  }

  testWidgets('Marks round 2: no perk owned, no count of worn ones', (t) async {
    await openMarks(t, marks(), 1);
    expect(find.byKey(const Key('tower_perks_worn_count')), findsNothing);
  });

  testWidgets('Marks round 2: the Perks tab counts what is worn', (t) async {
    await openMarks(
      t,
      marks(unlocked: allUnlocks, perks: {'purse'}, worn: ['purse']),
      1,
    );
    expect(
      find.byKey(const Key('tower_door_slot_0')),
      findsNothing,
      reason: 'the door slots box is gone from the screen',
    );
    expect(find.byKey(const Key('tower_perks_worn_count')), findsOneWidget);
    expect(find.text('Worn 1/1'), findsOneWidget);
  });

  testWidgets('Marks round 2: one flat red Buy, a folded list, a lit tab', (
    t,
  ) async {
    final owned = towerUnlocks.first.id;
    await openMarks(t, marks(marks: 500, unlocked: {owned}));
    final buys = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('tower_buy_') &&
          !(w.key! as ValueKey<String>).value.startsWith('tower_buy_perk_') &&
          !(w.key! as ValueKey<String>).value.startsWith('tower_buy_trim_'),
    );
    expect(buys, findsWidgets);
    final first = t.getSize(buys.first);
    for (final e in buys.evaluate()) {
      expect(t.getSize(find.byWidget(e.widget)), first, reason: 'one size');
    }
    final red = t.widget<Material>(
      find.descendant(of: buys.first, matching: find.byType(Material)).first,
    );
    expect(red.color, const Color(0xFFC1121A), reason: 'the game\'s red');
    expect(find.byKey(const Key('tower_owned_fold')), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_tab_lit_0')), findsOneWidget);
  });

  testWidgets('Marks: an unlock that needs another says which, only then', (
    t,
  ) async {
    await openMarks(t, marks(marks: 500));
    final line = find.byKey(
      const Key('tower_unlock_first_tide_die'),
      skipOffstage: false,
    );
    expect(line, findsOneWidget);
    expect(t.widget<Text>(line).data, startsWith('First: '));
    expect(
      find.byKey(
        const Key('tower_unlock_first_shield_t5'),
        skipOffstage: false,
      ),
      findsNothing,
      reason: 'a row that needs nothing has no line',
    );
    // Once the first is bought, the line is gone.
    await openMarks(t, marks(marks: 500, unlocked: {'flame_die'}));
    expect(
      find.byKey(const Key('tower_unlock_first_tide_die'), skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets(
      'Marks round 2: the perks fold while the Unlocks are not all '
      'bought', (t) async {
    await openMarks(t, marks(marks: 500), 1);
    expect(find.byKey(const Key('tower_perks_fold')), findsOneWidget);
  });

  testWidgets('Marks round 2: a perk sells with the same Buy once open', (
    t,
  ) async {
    await openMarks(t, marks(marks: 500, unlocked: allUnlocks), 1);
    expect(find.byKey(const Key('tower_perks_fold')), findsNothing);
    expect(find.byKey(const Key('tower_buy_perk_purse')), findsOneWidget);
  });

  testWidgets('Marks round 2: the Looks tab is hidden, its trims stay saved', (
    t,
  ) async {
    towerLooksTabOn = false;
    await openMarks(t, marks(marks: 100, trims: {'moth'}, trim: 'moth'));
    expect(find.byKey(const Key('tower_marks_tab_0')), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_tab_1')), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_tab_2')), findsNothing);
  });

  testWidgets(
      'Marks round 2: switched on, the Looks are sealed until every '
      'Unlock is bought', (t) async {
    towerLooksTabOn = true;
    await openMarks(t, marks(marks: 100), 2);
    expect(find.byKey(const Key('tower_looks_locked')), findsOneWidget);
  });

  testWidgets('Marks round 2: switched on, a trim sells with the red Buy', (
    t,
  ) async {
    towerLooksTabOn = true;
    await openMarks(t, marks(marks: 100, unlocked: allUnlocks), 2);
    expect(find.byKey(const Key('tower_buy_trim_moth')), findsOneWidget);
  });

  // The Looks tab is hidden: its trims light no number (the end page's, the
  // Marks screen's own tab count).
  for (final looksOn in [false, true]) {
    testWidgets(
      'Marks round 2: only a trim is affordable: the end page\'s number is '
      '${looksOn ? 'lit' : 'not lit'}',
      (t) async {
        towerLooksTabOn = looksOn;
        final run = _table().copyWith(status: TowerStatus.dead, floor: 23);
        await _open(
          t,
          TowerEndScreen(
            run: run,
            progress: TowerProgress(
              marks: 12,
              runs: 9,
              wins: 3,
              bestFloor: 23,
              unlocked: {for (final u in towerUnlocks) u.id},
            ),
            firstWinBonus: 0,
          ),
        );
        expect(
          find.byKey(const Key('tower_end_marks_lit')),
          looksOn ? findsOneWidget : findsNothing,
        );
      },
    );
  }

  // ONE count for both screens: the Marks screen's tabs and the end page's
  // button light the same numbers (a save rich in marks, clans and callings
  // open).
  testWidgets('Marks round 2: both screens give the same count', (t) async {
    towerLooksTabOn = false;
    const p = TowerProgress(marks: 5000, runs: 20, wins: 5, bestFloor: 30);
    final counts = towerMarksCounts(p);
    final total = counts.unlocks + counts.perks + counts.looks;
    expect(total, greaterThan(0), reason: 'something to buy');
    // The end page's number is that total.
    final run = _table().copyWith(status: TowerStatus.dead, floor: 23);
    await _open(t, TowerEndScreen(run: run, progress: p, firstWinBonus: 0));
    expect(find.byKey(const Key('tower_end_marks_lit')), findsOneWidget);
    expect(
      t.widget<Text>(find.byKey(const Key('tower_end_marks_lit'))).data,
      '$total',
    );
    // The Marks screen's tabs: the unlocks' number is the same count.
    await _open(
      t,
      const TowerMarksScreen(),
      prefs: {towerMarksPrefsKey: _prog(p)},
    );
    expect(
      t.widget<Text>(find.byKey(const Key('tower_marks_tab_lit_0'))).data,
      '${counts.unlocks}',
    );
  });

  testWidgets(
    'Marks round 2: the record sits quietly at the foot of the page',
    (t) async {
      await _open(
        t,
        const TowerMarksScreen(),
        prefs: {
          towerMarksPrefsKey: _prog(
            const TowerProgress(marks: 5, runs: 9, wins: 3, bestFloor: 23),
          ),
        },
      );
      final line = find.byKey(const Key('tower_record_line'));
      await t.ensureVisible(line);
      expect(t.widget<Text>(line).data, contains('23'));
      expect(t.widget<Text>(line).data, contains('9'));
      expect(t.widget<Text>(line).data, contains('3'));
    },
  );

  testWidgets('the end tally', (t) async {
    final run = _table().copyWith(status: TowerStatus.dead, floor: 23);
    await _open(
      t,
      TowerEndScreen(run: run, progress: _full, firstWinBonus: 20),
    );
    // The tally is folded under Details.
    await t.tap(find.byKey(const Key('tower_end_details')));
    await _settle(t);
    expect(find.byKey(const Key('tower_end_banked')), findsOneWidget);
    expect(find.byKey(const Key('tower_end_first_win')), findsOneWidget);
    expect(find.textContaining('Coins left: 20'), findsOneWidget);
  });

  Future<void> shot(
    WidgetTester t,
    String name,
    double w,
    Widget screen, {
    Map<String, Object> prefs = const {},
    double h = 900,
    AppLanguage lang = AppLanguage.en,
    Future<void> Function()? act,
  }) async {
    SharedPreferences.setMockInitialValues({
      ...prefs,
      'app_language': lang.name,
    });
    final key = GlobalKey();
    t.view.physicalSize = Size(w, h);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(child: MaterialApp(home: screen)),
      ),
    );
    await _settle(t);
    await act?.call();
    expect(t.takeException(), isNull, reason: name);
    await t.runAsync(() async {
      final r = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await r.toImage(pixelRatio: 2);
      final b = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png').writeAsBytesSync(b!.buffer.asUint8List());
    });
    await t.pumpWidget(const SizedBox());
  }

  testWidgets('Tower coins pictures', skip: shots == null, (t) async {
    await t.runAsync(loadAppFonts);
    Directory(shots!).createSync(recursive: true);
    mockTts();
    for (final (w, lang, l) in [
      (412.0, AppLanguage.en, 'en'),
      (360.0, AppLanguage.fr, 'fr'),
    ]) {
      final n = w.toInt();
      await shot(
        t,
        'table-$n-$l',
        w,
        const TowerFloorScreen(),
        prefs: {towerRunPrefsKey: jsonEncode(_table(coins: 12).toJson())},
        h: 1300,
        lang: lang,
        act: () async {
          await _noLevelUp(t);
          final take = find.text(lang == AppLanguage.en ? 'Take' : 'Prendre');
          if (take.evaluate().isNotEmpty) {
            await t.tap(take.first);
            await _settle(t);
          }
          await _noLevelUp(t);
        },
      );
      await shot(
        t,
        'perks-$n-$l',
        w,
        const TowerMarksScreen(),
        prefs: {towerMarksPrefsKey: _prog(_full)},
        h: 1100,
        lang: lang,
        act: () async {
          await t.tap(find.byKey(const Key('tower_marks_tab_1')));
          await _settle(t);
        },
      );
      await shot(
        t,
        'door-$n-$l',
        w,
        const TowerStartScreen(),
        prefs: {towerMarksPrefsKey: _prog(_full.copyWith(heatWon: 2))},
        h: 1500,
        lang: lang,
      );
      await shot(
        t,
        'end-$n-$l',
        w,
        TowerEndScreen(
          run: _table(
            coins: 9,
            heat: 3,
          ).copyWith(status: TowerStatus.dead, floor: 23),
          progress: _full,
          firstWinBonus: 20,
        ),
        h: 1300,
        lang: lang,
      );
    }
  });
}

/// Whether [button] stands wholly inside the iron frame of the dialog around
/// it, clear of the frame's ring (consistency PR 2: no button cut by it).
void _clearOfFrame(WidgetTester t, Finder button) {
  final dialog = find.ancestor(of: button, matching: find.byType(Material));
  final frame = t.widgetList<Material>(dialog).firstWhere(
        (m) => m.shape is InkPopupBorder,
        orElse: () => throw TestFailure('no iron frame around the button'),
      );
  final box = t.getRect(find.byWidget(frame));
  final ring = (frame.shape! as InkPopupBorder).inset;
  final r = t.getRect(button);
  expect(
    box.deflate(ring - 0.5).contains(r.topLeft) &&
        box.deflate(ring - 0.5).contains(r.bottomRight),
    isTrue,
    reason: 'button $r cut by the frame $box (ring $ring)',
  );
}
