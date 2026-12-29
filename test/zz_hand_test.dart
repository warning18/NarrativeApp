// QA tool (inert without QA_HAND): the REAL app, driven by hand. The app stays
// open; it reads lines from <QA_HAND>/cmd, does them, then writes what is on
// the screen to <QA_HAND>/state (each text and each keyed control with its
// place) and a picture to <QA_HAND>/screen.png. The player's saves are kept
// in <QA_HAND>/prefs.json, so a second climb starts from the first one's.
//
// One command a line: tap <key> | text <words> | at <x> <y> | long <key> |
// dbl <key> | longat <x> <y> | drag <x1> <y1> <x2> <y2> | wait <tenths> | turn |
// shot <name> | back | restart | seed <n> | quit
// seed <n>: a climb just begun (floor 1, nothing taken) becomes the climb of
// that seed, to play one again; the app starts again, then Continue.
// QA_HAND_LANG (en), QA_HAND_WIDTH (412), QA_HAND_HEIGHT (860), and
// QA_HAND_BARS (24,48): the phone's status and navigation bars.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/fight_events.dart'
    show fightWaitsForBeats;
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show descentOverride;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart'
    show towerRunPrefsKey;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart'
    show towerArrivalWeatherStays;
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireOn;
import 'package:narrative_data_app/screens/tower/tower_discovery.dart'
    show towerDiscoveryOn;
import 'package:narrative_data_app/screens/tower/tower_entry_door.dart'
    show towerEntryPlays;
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart'
    show towerAmbushSkipsFire;
import 'package:narrative_data_app/screens/tower/tower_market_screen.dart'
    show towerMarketScreenOn;
import 'package:narrative_data_app/screens/tower/tower_pouch_step.dart'
    show towerPouchTakeOn, towerPouchUnlaceOn;
import 'package:narrative_data_app/tutorial/practice_fight.dart'
    show practiceOfferOverride;
import 'package:narrative_data_app/widgets/hero_anim.dart' show heroAnimOn;

import 'package:narrative_data_app/providers/tutorial_provider.dart' show towerLessonsFollowSwitch;
import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/zz_census.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

void main() {
  WidgetsApp.debugAllowBannerOverride = false;
  final dir = Platform.environment['QA_HAND'] ?? '';
  if (dir.isEmpty) {
    test('the hand-played app opens only with QA_HAND', () {});
    return;
  }
  String env(String k, String d) => Platform.environment[k] ?? d;
  testWidgets('the app, by hand', (tester) async {
    fightWaitsForBeats = true;
    heroAnimOn = true;
    towerLessonsFollowSwitch = true;
    towerEntryPlays = true;
    towerDiscoveryOn = true;
    towerBonfireOn = true;
    towerMarketScreenOn = true;
    towerPouchTakeOn = true;
    towerAmbushSkipsFire = true;
    towerPouchUnlaceOn = true;
    towerArrivalWeatherStays = true;
    descentOverride = null;
    // QA_HAND_PRACTICE=1: the practice fight is offered, as on a phone.
    if (env('QA_HAND_PRACTICE', '0') == '1') practiceOfferOverride = true;
    mockTts();
    InkSprites.reset();
    await tester.runAsync(loadAppFonts);
    await tester.runAsync(loadPhoneSerif);
    final errors = <String>[];
    final before = FlutterError.onError;
    FlutterError.onError = (d) {
      final where = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch(d.toString());
      errors.add('${d.exceptionAsString().split('\n').first} '
          '(${where?.group(0) ?? 'no app line'})');
    };
    addTearDown(() => FlutterError.onError = before);
    final prefsFile = File('$dir/prefs.json');
    Map<String, Object> read() => {
          'app_language': env('QA_HAND_LANG', 'en'),
          if (env('QA_HAND_FRESH', '0') != '1') 'tutorial_enabled': false,
          if (prefsFile.existsSync())
            for (final e in (jsonDecode(prefsFile.readAsStringSync())
                    as Map<String, dynamic>)
                .entries)
              e.key: e.value is List
                  ? (e.value as List).cast<String>()
                  : e.value as Object,
        };
    SharedPreferences.setMockInitialValues(read());
    final bars = [
      for (final b in env('QA_HAND_BARS', '24,48').split(',')) double.parse(b),
    ];
    usePhone(
        tester,
        Size(double.parse(env('QA_HAND_WIDTH', '412')),
            double.parse(env('QA_HAND_HEIGHT', '860'))),
        bars: (bars[0], bars[1]));
    final shotKey = GlobalKey();
    Future<void> boot() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(ProviderScope(
          key: UniqueKey(),
          child: RepaintBoundary(key: shotKey, child: const MyApp())));
    }

    Future<void> settle(int n) =>
        settleRounds(tester, rounds: n, realMs: 15, frameMs: 100);
    Future<void> save() async {
      await tester.runAsync(() async {
        final p = await SharedPreferences.getInstance();
        prefsFile.writeAsStringSync(
            jsonEncode({for (final k in p.getKeys()) k: p.get(k)}));
      });
    }

    Future<void> picture(String name) async {
      final box = shotKey.currentContext?.findRenderObject();
      if (box is! RenderRepaintBoundary) return;
      await tester.runAsync(() async {
        final image = await box.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    String? place(Element e) {
      final f = find.byElementPredicate((x) => identical(x, e)).hitTestable();
      if (f.evaluate().isEmpty) return null;
      final box = e.renderObject;
      if (box is! RenderBox || !box.hasSize) return null;
      final c = box.localToGlobal(box.size.center(Offset.zero));
      return '${c.dx.round()},${c.dy.round()}';
    }

    void state() {
      final lines = <String>[];
      final texts = <(int, int, String)>[];
      for (final e in find.byType(RichText).evaluate()) {
        final t = (e.widget as RichText).text.toPlainText().trim();
        if (t.isEmpty || (t.length == 1 && t.codeUnitAt(0) > 0xE000)) continue;
        final box = e.renderObject;
        if (box is! RenderBox || !box.hasSize || !box.attached) continue;
        final c = box.localToGlobal(box.size.center(Offset.zero));
        texts.add((c.dy.round(), c.dx.round(), t.replaceAll('\n', ' / ')));
      }
      texts.sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
      for (final (y, x, t) in texts) {
        lines.add('"$t" $x,$y');
      }
      final keys = <String>{};
      for (final e in find
          .byWidgetPredicate((w) => w.key is ValueKey<String>)
          .evaluate()) {
        final p = place(e);
        if (p != null) {
          keys.add('${(e.widget.key as ValueKey<String>).value}@$p');
        }
      }
      lines.add('KEYS ${keys.join(' ')}');
      if (errors.isNotEmpty) lines.add('ERRORS ${errors.toSet().join(' | ')}');
      errors.clear();
      File('$dir/state.tmp').writeAsStringSync('${lines.join('\n')}\n');
    }

    Finder key(String k) => find.byKey(Key(k));
    Future<String?> act(String line) async {
      final w = line.split(' ');
      final arg = w.skip(1).join(' ');
      switch (w.first) {
        case 'tap' || 'long' || 'dbl':
          final f = key(arg);
          if (f.evaluate().isEmpty) return 'no key $arg';
          // Only when it is out of reach: a player does not scroll to what they see.
          if (f.first.hitTestable().evaluate().isEmpty) await tester.ensureVisible(f.first);
          await tester.pump();
          if (w.first == 'long') {
            await tester.longPress(f.first, warnIfMissed: false);
          } else {
            await tester.tap(f.first, warnIfMissed: false);
            if (w.first == 'dbl') {
              await tester.pump(const Duration(milliseconds: 80));
              await tester.tap(f.first, warnIfMissed: false);
            }
          }
        case 'text':
          final f = find.text(arg, findRichText: true);
          if (f.evaluate().isEmpty) return 'no text $arg';
          await tester.ensureVisible(f.last);
          await tester.pump();
          await tester.tap(f.last, warnIfMissed: false);
        case 'at' || 'longat':
          final o = Offset(double.parse(w[1]), double.parse(w[2]));
          w.first == 'at' ? await tester.tapAt(o) : await tester.longPressAt(o);
        case 'drag':
          final a = Offset(double.parse(w[1]), double.parse(w[2]));
          final b = Offset(double.parse(w[3]), double.parse(w[4]));
          await tester.timedDragFrom(
              a, b - a, const Duration(milliseconds: 300));
        case 'wait':
          await settle(int.parse(w[1]));
        case 'turn':
          // Until the hero may act: the dice are rolled when they can be, and
          // it stops at Reroll and Confirm, or out of the fight.
          for (var i = 0; i < 400; i++) {
            await settle(2);
            if (find.byType(FightScreen).evaluate().isEmpty) {
              await settle(10);
              if (find.byType(FightScreen).evaluate().isEmpty) break;
            }
            if (key('fight_enter_battle').evaluate().isNotEmpty) break;
            if (key('tower_death_continue').evaluate().isNotEmpty) break;
            final page = FightPageDriver.of(
                tester,
                env('QA_HAND_LANG', 'en') == 'fr'
                    ? AppLanguage.fr
                    : AppLanguage.en);
            if (page.canConfirm) break;
            await page.roll();
          }
        case 'shot':
          await picture(arg);
          final v = tester.view.physicalSize;
          censusTo('$dir/census.jsonl', census(tester, arg, Rect.fromLTRB(0, bars[0], v.width, v.height - bars[1])));
        case 'back':
          await tester.binding.handlePopRoute();
        case 'seed':
          await save();
          final saved =
              jsonDecode(prefsFile.readAsStringSync()) as Map<String, dynamic>;
          final raw = saved[towerRunPrefsKey];
          final run = raw is String
              ? jsonDecode(raw) as Map<String, dynamic>
              : const <String, dynamic>{};
          if (run['floor'] != 1 || (run['taken'] as Map? ?? {}).isNotEmpty) {
            return 'no climb just begun to give a seed to';
          }
          // Nothing else of a climb's start is drawn from its seed.
          saved[towerRunPrefsKey] =
              jsonEncode({...run, 'seed': int.parse(arg)});
          prefsFile.writeAsStringSync(jsonEncode(saved));
          SharedPreferences.setMockInitialValues(read());
          await boot();
          await settle(10);
        case 'restart':
          await save();
          SharedPreferences.setMockInitialValues(read());
          await boot();
          await settle(10);
        default:
          return 'unknown: $line';
      }
      if (!const ['wait', 'shot', 'turn'].contains(w.first)) await settle(8);
      return null;
    }

    await boot();
    await settle(15);
    final cmd = File('$dir/cmd');
    var open = true;
    while (open) {
      await picture('screen');
      state();
      await save();
      File('$dir/state.tmp').renameSync('$dir/state');
      await tester.runAsync(() async {
        while (!cmd.existsSync()) {
          await Future<void>.delayed(const Duration(milliseconds: 40));
        }
      });
      final lines = cmd.readAsLinesSync();
      cmd.deleteSync();
      for (final line in lines.map((l) => l.trim())) {
        if (line.isEmpty) continue;
        if (line == 'quit') {
          open = false;
          break;
        }
        final wrong = await act(line);
        if (wrong != null) {
          errors.add('COMMAND: $wrong');
          break;
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  }, timeout: Timeout.none);
}
