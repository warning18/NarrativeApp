// QA (L3 of v2.10.152): the helpers of the Tower screens read-through
// (test/qa_tower_screens_152_test.dart). A rig drives the real app at a phone
// size and in one language, draws a picture of each state, and writes down
// every layout error it meets and a small audit of what is on the screen
// (texts cut by an ellipsis, buttons small or off the screen). Test-only: it
// never edits lib/ or assets/.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';

import 'mocks.dart';
import 'pump.dart';
import 'tower_data.dart';

/// The phone of the read-through: 360 x 740 logical pixels, ratio 1.
const Size phone152 = Size(360, 740);

/// One run of the real app in one language, with its pictures and findings.
class Rig152 {
  Rig152(this.tester, this.root, this.lang);

  final WidgetTester tester;
  final String root;
  final AppLanguage lang;
  final GlobalKey boundary = GlobalKey();
  int shots = 0;
  String screen = '';
  final List<String> errors = [];
  final List<String> audits = [];
  late ProviderContainer container;

  String get code => lang == AppLanguage.fr ? 'fr' : 'en';
  String get dir => '$root/$code';

  /// Every Flutter error is written down (an overflow with the screen it met)
  /// and none stops the run.
  void listen() {
    Directory(dir).createSync(recursive: true);
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.exceptionAsString().split('\n').first;
      errors.add('[$code] $screen: $text');
    };
    addTearDown(() => FlutterError.onError = previous);
  }

  Future<void> settle([int n = 8]) =>
      settleRounds(tester, rounds: n, realMs: 40);

  /// The real app on [size], [prefs] saved, in this rig's language.
  Future<void> boot(
    Map<String, Object> prefs, {
    Size size = phone152,
    int? fightSeed,
  }) async {
    mockTts();
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      'combat_dice_speed': 'quad',
      ...prefs,
    });
    usePhone(tester, size);
    tester.platformDispatcher.textScaleFactorTestValue = 1.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (fightSeed != null)
            fightRandomProvider.overrideWithValue(() => Random(fightSeed)),
        ],
        child: RepaintBoundary(key: boundary, child: const MyApp()),
      ),
    );
    await settle(12);
    container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await tester.runAsync(
      () => container.read(appLanguageProvider.notifier).setLanguage(lang),
    );
    await settle(4);
  }

  bool has(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;

  /// Taps the widget keyed [k] (scrolled into view first); false when it is
  /// not on the screen.
  Future<bool> tapKey(String k, {int rounds = 10}) async {
    final f = find.byKey(Key(k));
    for (var i = 0; i < 6 && f.evaluate().isEmpty; i++) {
      await settle(2);
    }
    if (f.evaluate().isEmpty) {
      errors.add('[$code] $screen: could not find key $k to tap');
      return false;
    }
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.tap(f.first, warnIfMissed: false);
    await settle(rounds);
    return true;
  }

  Future<bool> tapText(String text, {int rounds = 10}) async {
    final f = find.text(text);
    if (f.evaluate().isEmpty) {
      errors.add('[$code] $screen: could not find text "$text" to tap');
      return false;
    }
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.tap(f.first, warnIfMissed: false);
    await settle(rounds);
    return true;
  }

  /// Main menu > Tower > Continue (a saved run) or Climb (none).
  Future<void> openTower({bool continueRun = true}) async {
    await tapKey('menu_tower');
    await tapKey(continueRun ? 'tower_continue' : 'tower_climb', rounds: 14);
  }

  /// Writes the picture of the screen now.
  Future<void> shot(String name, {bool audit = true, int pauseMs = 200}) async {
    if (pauseMs > 0) await tester.pump(Duration(milliseconds: pauseMs));
    final bytes = await tester.runAsync(() async {
      final object =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await object.toImage();
      return image.toByteData(format: ui.ImageByteFormat.png);
    });
    shots++;
    final file = '${shots.toString().padLeft(2, '0')}-$name';
    File('$dir/$file.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    if (audit) auditNow(file);
  }

  /// A picture, then the same screen scrolled down page by page (up to
  /// [pages] more) when its list goes on below the fold.
  Future<void> shotScrolling(String name, {int pages = 3}) async {
    await shot(name);
    ScrollPosition? main;
    for (final e in find.byType(Scrollable).evaluate()) {
      final s = (e as StatefulElement).state as ScrollableState;
      if (s.axisDirection == AxisDirection.down &&
          s.position.maxScrollExtent > 20) {
        if (main == null ||
            s.position.viewportDimension > main.viewportDimension) {
          main = s.position;
        }
      }
    }
    if (main == null) return;
    final start = main.pixels;
    for (var i = 1; i <= pages; i++) {
      if (main.pixels >= main.maxScrollExtent - 1) break;
      main.jumpTo(
        min(main.maxScrollExtent, main.pixels + main.viewportDimension * 0.85),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await shot('$name-scroll$i');
    }
    main.jumpTo(start);
    await tester.pump(const Duration(milliseconds: 200));
  }

  /// What is wrong on the screen as it is: a text cut by an ellipsis or by
  /// its line limit, a button off the screen or under 40 px, a text laid out
  /// outside the window.
  void auditNow(String file) {
    final view = Offset.zero & phone152;
    final found = <String>[];
    void walk(RenderObject o) {
      if (o is RenderParagraph) {
        final plain = o.text.toPlainText();
        if (o.didExceedMaxLines) found.add('CUT text: "$plain"');
        if (o.size.width > 0 && plain.trim().isNotEmpty) {
          try {
            final r = MatrixUtils.transformRect(
              o.getTransformTo(null),
              Offset.zero & o.size,
            );
            if (r.right > view.right + 1 || r.left < view.left - 1) {
              found.add('SIDEWAYS text outside the window: "$plain" $r');
            }
          } catch (_) {}
        }
      }
      o.visitChildren(walk);
    }

    final root = tester.binding.rootElement?.renderObject;
    if (root != null) walk(root);
    for (final e
        in find.byWidgetPredicate((w) => w is ButtonStyleButton).evaluate()) {
      final box = e.renderObject;
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final r = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
      final label = find
          .descendant(of: find.byWidget(e.widget), matching: find.byType(Text))
          .evaluate()
          .map((t) => (t.widget as Text).data ?? '')
          .join('/');
      if (r.height < 40 || r.width < 40) {
        found.add(
          'SMALL button "$label" ${r.width.round()}x${r.height.round()}',
        );
      }
      final onScreen = r.overlaps(view);
      final visible = onScreen ? r.intersect(view) : Rect.zero;
      if (onScreen && visible.height < r.height - 2) {
        found.add('PARTLY OFF button "$label" $r');
      }
    }
    if (found.isNotEmpty) {
      audits.add('[$code] $file: ${found.toSet().join(' ; ')}');
    }
  }

  /// All the texts on the screen, for the log.
  String texts([int n = 40]) => [
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final String t when t.isNotEmpty) t,
      ].take(n).join(' | ');

  void flush() {
    final out = File('$root/_overflow.txt');
    final overflow = errors.where((e) => e.contains('overflowed')).toSet();
    final other = errors.where((e) => !e.contains('overflowed')).toSet();
    final sb = StringBuffer();
    if (overflow.isEmpty) sb.writeln('[$code] $screen-set: no overflow error');
    for (final e in overflow) {
      sb.writeln('OVERFLOW $e');
    }
    for (final e in other) {
      sb.writeln('OTHER $e');
    }
    out.writeAsStringSync(sb.toString(), mode: FileMode.append);
    File('$root/_audit.txt').writeAsStringSync(
      audits.isEmpty ? '[$code] nothing\n' : '${audits.join('\n')}\n',
      mode: FileMode.append,
    );
  }
}

// ---------------------------------------------------------------------------
// States.

final TowerData data152 = towerDataFromAssets();

String arrivalSeen152(TowerRun run) => '${run.seed}:${run.floor}';

/// The prefs of a saved run (and, unless [arrival], the pop-in already seen).
Map<String, Object> runPrefs152(
  TowerRun run, {
  bool arrival = false,
  Map<String, Object> more = const {},
}) =>
    {
      towerRunPrefsKey: jsonEncode(run.toJson()),
      if (!arrival) 'tower_arrival_seen': arrivalSeen152(run),
      ...more,
    };

TowerRun climb152(
  int seed, {
  String race = 'human',
  String calling = 'warrior',
  int events = towerEventsLive,
  int rules = towerRulesLive,
}) =>
    towerStart(
      seed: seed,
      raceId: race,
      professionId: calling,
      events: events,
      rules: rules,
      data: data152,
    );

/// [run] won on [floor] and its tables left: the next landing (the helper of
/// tower_store_cards_test).
TowerRun landing152(TowerRun base, int floor) {
  final at = base.copyWith(floor: floor);
  final run = at.copyWith(health: towerHeroOf(at, data152).maxHealth);
  final won = towerAfterFight(run, data152, won: true, healthLeft: run.health);
  return towerPick(won, data152, null);
}

/// The first landing (seed, floor) whose event is a [kind] still to be
/// answered (a store open for a merchant or bargain).
TowerRun? findEvent152(
  TowerEventKind kind,
  List<int> floors, {
  int seeds = 300,
  String race = 'human',
  String calling = 'warrior',
}) {
  for (var seed = 1; seed < seeds; seed++) {
    for (final floor in floors) {
      final run = landing152(
        climb152(seed, race: race, calling: calling),
        floor,
      );
      final view = towerEventOf(run, data152);
      if (view == null || view.kind != kind) continue;
      if (kind == TowerEventKind.merchant || kind == TowerEventKind.bargain) {
        if (view.storeOpen) return run;
      } else if (view.accepted == null) {
        return run;
      }
    }
  }
  return null;
}

/// [run] at Heat [heat] (copyWith has no heat).
TowerRun withHeat152(TowerRun run, int heat) =>
    TowerRun.fromJson({...run.toJson(), 'heat': heat});
