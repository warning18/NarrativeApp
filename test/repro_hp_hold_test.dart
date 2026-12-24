// REPRO ONLY (not for merge): the giants' page shows a stale health number.
// Run:
//   flutter test test/repro_hp_hold_test.dart --dart-define=RULES=26 \
//     --dart-define=REALHP=true --dart-define=NOROLL=true --dart-define=FLOOR=15 \
//     --dart-define=H=800 --dart-define=STATES=true --dart-define=PLAY=2
// STATES gives the Caged Flame two moves (venomous_ambush, heavy_windup at
// 100%) so the rounds are the same every time; fightRandomProvider is
// Random(7), towerStart seed 9, rules 26, warrior, 'combat_dice_speed'
// normal, no spell, no hurry. It FAILS when the plate's number (the widget's
// Text, FightHpText via _shownHp) reads more than the real health (the bar's
// Semantics label, foe.currentHealth) at the start of a later round.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/fight/fight_foe_places.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'support/tower_foes_turn.dart' show FoesFight, closeFoesApp;

const out = String.fromEnvironment('OUT',
    defaultValue: '/tmp/claude-0/s/340332922919/scratchpad/ffshots/before');

final _key = GlobalKey();

Future<void> snap(WidgetTester tester, String name,
    {double ratio = 2, bool pump = true}) async {
  if (pump) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1500)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  final bytes = await tester.runAsync(() async {
    final b = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final im = await b.toImage(pixelRatio: ratio);
    return im.toByteData(format: ui.ImageByteFormat.png);
  });
  Directory(out).createSync(recursive: true);
  File('$out/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

Future<FoesFight> open(
    WidgetTester tester, int floor, String lang, Size size) async {
  mockTts();
  simpleFightPage = true;
  foePlacesOn = !const bool.fromEnvironment('PLAIN');
  foeWingedLift =
      const String.fromEnvironment('WLIFT', defaultValue: '1.1') == '1.5'
          ? 1.5
          : 1.1;
  foeLookOverride = {
    for (final kv in const String.fromEnvironment('LOOK')
        .split(',')
        .where((x) => x.contains(':')))
      int.parse(kv.split(':')[0]): kv.split(':')[1],
  };
  await tester.runAsync(loadAppFonts);
  final data = towerDataFromAssets();
  final run0 = (const bool.fromEnvironment('DESCENT')
      ? descentStart(
          seed: const int.fromEnvironment('SEED', defaultValue: 9),
          raceId: 'human',
          professionId: 'warrior',
          data: data)
      : towerStart(
          seed: const int.fromEnvironment('SEED', defaultValue: 9),
          raceId: 'human',
          professionId: 'warrior',
          data: data,
          events: 0,
          rules: const int.fromEnvironment('RULES', defaultValue: 17)));
  final run = !const bool.fromEnvironment('DESCENT')
      ? run0.copyWith(floor: floor)
      : () {
          final map = descentMapOfRun(run0);
          final path = [map.entry.id];
          while (path.length < floor) {
            path.add(map.nodes[path.last]!.next.first);
          }
          return run0.copyWith(floor: floor, path: path);
        }();
  final foeRows =
      jsonDecode(File('assets/gamedata/enemies.json').readAsStringSync())
          as Map<String, dynamic>;
  SharedPreferences.setMockInitialValues({
    towerRunPrefsKey: jsonEncode(run.toJson()),
    'tutorial_enabled': false,
    'tower_auto_first_roll': false,
    'app_language': lang,
    'combat_dice_speed': 'normal',
    'gamedb_enemies': jsonEncode({
      for (final e in foeRows.entries)
        e.key: {
          ...(e.value as Map<String, dynamic>),
          if (!const bool.fromEnvironment('REALHP')) 'maxHealth': 400,
          if (const bool.fromEnvironment('WIN')) 'maxHealth': 3,
          if (const bool.fromEnvironment('HEAVY'))
            'skillMoves': [
              {
                'skillID': 'heavy_windup',
                'condition': 'Chance',
                'requiredElement': 'None',
                'chance': 100,
                'healthThreshold': 0,
                'priority': 3
              },
            ],
          if (const bool.fromEnvironment('STATES'))
            'skillMoves': [
              {
                'skillID': 'venomous_ambush',
                'condition': 'Chance',
                'requiredElement': 'None',
                'chance': 100,
                'healthThreshold': 0,
                'priority': 3
              },
              {
                'skillID': 'heavy_windup',
                'condition': 'Chance',
                'requiredElement': 'None',
                'chance': 100,
                'healthThreshold': 0,
                'priority': 1
              },
            ],
        },
    }),
  });
  usePhone(tester, size);
  await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        fightRandomProvider.overrideWithValue(() => Random(7)),
      ],
      child: RepaintBoundary(key: _key, child: const MyApp())));
  Future<void> settle([int n = 6]) =>
      settleRounds(tester, rounds: n, realMs: 40);
  Future<void> tapFirst(Finder target) async {
    await tester.ensureVisible(target.first);
    await tester.pump();
    await tester.tap(target.first);
    await settle();
  }

  await settle(10);
  await tapFirst(find.byKey(const Key('menu_tower')));
  await tapFirst(find.byKey(const Key('tower_continue')));
  final enter = find.byKey(const Key('fight_enter_battle'));
  final enterText =
      find.text(lang == 'fr' ? 'Entrer au combat' : 'Enter Battle');
  final fightButton = find.byWidgetPredicate((w) => switch (w.key) {
        ValueKey<String>(:final value) => value == 'tower_fight' ||
            (value.startsWith('tower_fight_') &&
                !value.startsWith('tower_fight_faces_')),
        _ => false,
      });
  Finder go() => enter.evaluate().isNotEmpty ? enter : enterText;
  for (var i = 0; i < 20 && go().evaluate().isEmpty; i++) {
    if (fightButton.evaluate().isNotEmpty) {
      await tapFirst(fightButton);
    } else {
      await settle(4);
    }
  }
  expect(go(), findsWidgets,
      reason: [
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final String t when t.isNotEmpty) t
      ].take(40).join(' | '));
  await tester.ensureVisible(go().first);
  await tester.pump();
  await tester.tap(go().first);
  await tester.pump();
  return FoesFight(tester);
}

void main() {
  final lang = const String.fromEnvironment('LANG_', defaultValue: 'en');
  final h = const int.fromEnvironment('H', defaultValue: 800).toDouble();
  const floor = int.fromEnvironment('FLOOR', defaultValue: 1);
  const name = String.fromEnvironment('NAME', defaultValue: 'shot');
  testWidgets('shot', (tester) async {
    final fight = await open(tester, floor, lang, Size(360, h));
    if (const bool.fromEnvironment('NOROLL')) {
      for (var t = 0; t < 3; t++) {
        final enter = find.byKey(const Key('fight_enter_battle'));
        if (enter.evaluate().isEmpty) break;
        await tester.ensureVisible(enter.first);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(enter.first, warnIfMissed: false);
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final roll = find.byKey(const Key('colossus_roll'));
      if (roll.evaluate().isNotEmpty) {
        await tester.tap(roll.first, warnIfMissed: false);
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
    } else {
      await fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll');
      await tester.tap(fight.rollButton.first);
      await tester.pump();
      await fight.stepUntil((l) => l.decision, 'Reroll and Confirm');
    }
    Future<void> wait(int n) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // Full rounds: the tick throws, the foe answers, roll again.
    for (var r = 0; r < const int.fromEnvironment('PLAY'); r++) {
      final tick = find.byKey(const Key('colossus_keep'));
      if (tick.evaluate().isNotEmpty) {
        await tester.tap(tick.first, warnIfMissed: false);
      }
      for (var i = 0; i < 160; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        final roll = find.byKey(const Key('colossus_roll'));
        final tap = find.byKey(const Key('colossus_foe_tap'));
        if (tap.evaluate().isNotEmpty) {
          await tester.tap(tap.first, warnIfMissed: false);
        }
        {
          final real = find.byWidgetPredicate((w) =>
              w is Semantics &&
              (w.properties.label ?? '').startsWith('The Caged Flame '));
          final shown = find.byWidgetPredicate(
              (w) => w is Text && (w.data ?? '').endsWith('/60'));
          if (real.evaluate().isNotEmpty && shown.evaluate().isNotEmpty) {
            final r0 = int.parse(
                ((real.evaluate().first.widget as Semantics).properties.label!)
                    .split(' ')
                    .reversed
                    .elementAt(2));
            final s0 = int.parse(((shown.evaluate().first.widget as Text).data!)
                .split('/')
                .first);
            if (r > 0 && i == 0) {
              expect(s0, lessThanOrEqualTo(r0),
                  reason:
                      'round $r, first frame after the tick: shown $s0, real $r0');
            }
          }
        }
        if (i % 20 == 0) {
          final sem = find.byWidgetPredicate((w) =>
              w is Semantics && (w.properties.label ?? '').contains(' / 60'));
          // ignore: avoid_print
          print(
              'ZZSEM $r t$i ${sem.evaluate().map((e) => (e.widget as Semantics).properties.label).toList()}');
          // ignore: avoid_print
          print(
              'ZZROUND $r t$i roll=${roll.evaluate().length} tap=${tap.evaluate().length} keep=${find.byKey(const Key('colossus_keep')).evaluate().length} texts=${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().where((t) => t.contains('/') || t.contains('→')).take(4).toList()}');
        }
        final live = roll.evaluate().isNotEmpty &&
            (roll.evaluate().first.widget as GestureDetector).onTap != null &&
            find.byKey(const Key('colossus_your_turn')).evaluate().isNotEmpty;
        if (live && i > 30) {
          await wait(10);
          await tester.tap(roll.first, warnIfMissed: false);
          await wait(40);
          break;
        }
      }
    }
    if (const bool.fromEnvironment('WIN')) {
      final tick = find.byKey(const Key('colossus_keep'));
      if (tick.evaluate().isNotEmpty) {
        await tester.tap(tick.first, warnIfMissed: false);
      }
      await wait(const int.fromEnvironment('WINWAIT', defaultValue: 30));
    }
    if (const bool.fromEnvironment('BRACE')) {
      final b = find.byKey(const Key('fury_chip_brace'));
      // ignore: avoid_print
      print('ZZBRACE ${b.evaluate().length}');
      if (b.evaluate().isNotEmpty)
        await tester.tap(b.first, warnIfMissed: false);
      await wait(20);
    }
    if (const bool.fromEnvironment('THROW')) {
      final tick = find.byKey(const Key('colossus_keep'));
      if (tick.evaluate().isNotEmpty) {
        await tester.tap(tick.first, warnIfMissed: false);
      }
      await wait(const int.fromEnvironment('WINWAIT', defaultValue: 20));
    }
    if (const bool.fromEnvironment('POTION')) {
      final p = find.byKey(const Key('colossus_potion'));
      if (p.evaluate().isNotEmpty)
        await tester.tap(p.first, warnIfMissed: false);
      await wait(3);
    }
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await snap(tester, '${lang}_$name');
    for (final e in find
        .byWidgetPredicate((w) =>
            w.key is ValueKey<String> &&
            ((w.key! as ValueKey<String>).value.startsWith('simple_') ||
                (w.key! as ValueKey<String>).value.startsWith('colossus_')))
        .evaluate()) {
      final k = (e.widget.key! as ValueKey<String>).value;
      final r = tester.getRect(find.byKey(ValueKey<String>(k)).first);
      // ignore: avoid_print
      print(
          'ZZRECT $k ${r.left.toStringAsFixed(0)} ${r.top.toStringAsFixed(0)} ${r.width.toStringAsFixed(0)} ${r.height.toStringAsFixed(0)}');
    }
    await closeFoesApp(tester);
  });
}
