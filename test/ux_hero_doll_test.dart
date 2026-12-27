// The Tower's hero doll (v2.10.145): the figure lookup by (people, calling,
// direction) with its fallbacks, the silhouette and the badge, the arrows, and
// the drag that turns a figure once its eight directions exist. Pictures with
// UX_SHOTS=<folder>.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/race_profession_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/widgets/hero_doll.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

Set<String> _turntable(String people, String calling) =>
    {for (final d in heroDollDirections) '${people}_${calling}_$d'};

/// The lit pip of the ring.
int litOf(WidgetTester tester) => (tester
        .widget<CustomPaint>(find.descendant(
            of: find.byKey(const Key('rp_doll_ring')),
            matching: find.byType(CustomPaint)))
        .painter! as dynamic)
    .lit as int;

void main() {
  freshBundlePerTest();
  final shots = Platform.environment['UX_SHOTS'];

  test('the figure lookup: turntable, then east idle, then the silhouette', () {
    final files = _turntable('elf', 'warrior');
    final turning = heroDollFigureOf('elf', 'warrior', 3, files: files);
    expect(turning.turnable, isTrue);
    expect(turning.asset, '${heroDollFolder}elf_warrior_north_east.png');
    // Without all eight directions: the east idle of the calling.
    final partial = {...files}..remove('elf_warrior_west');
    final east = heroDollFigureOf('elf', 'warrior', 2, files: partial);
    expect(east.turnable, isFalse);
    expect(east.asset, 'assets/visuals/heroes/warrior_idle_east.png');
    // A dwarf keeps their own figure whatever the calling.
    expect(heroDollFigureOf('dwarf', 'mage', 0).asset,
        'assets/visuals/heroes/dwarf_idle_east.png');
    // An elf with no calling yet is a silhouette.
    expect(heroDollFigureOf('elf', null, 0).silhouette, isTrue);
  });

  Future<GlobalKey> open(WidgetTester tester,
      {Set<String> files = const {},
      Map<String, Object> prefs = const {},
      bool bundled = false}) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues(
        {'tutorial_enabled': false, ...prefs});
    usePhone(tester, const Size(360, 780));
    final boundary = GlobalKey();
    await tester.pumpWidget(ProviderScope(
      overrides: bundled
          ? const []
          : [heroDollFilesProvider.overrideWith((ref) => files)],
      child: RepaintBoundary(
        key: boundary,
        child: MaterialApp(
            home: TowerNight(
                child: RaceProfessionScreen(
                    locks: const {'cleric': 'Bought with marks: 15'},
                    onChosen: (_, __) async {}))),
      ),
    ));
    await settleRounds(tester, rounds: 15, realMs: 20);
    return boundary;
  }

  Future<void> shot(
      WidgetTester tester, GlobalKey boundary, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final b =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('the doll: people, silhouette, calling, badge, Choose',
      (tester) async {
    final framed = await open(tester);
    // People step: the first people, one figure at a time.
    expect(find.byKey(const Key('rp_doll_figure')), findsOneWidget);
    expect(find.byKey(const Key('rp_doll_choose')), findsOneWidget);
    expect(find.byKey(const Key('rp_doll_ring')), findsNothing,
        reason: 'no turntable: the figure faces east, no ring');
    await shot(tester, framed, 'doll_people_a_360');
    // Dwarf, then the elf: a silhouette that waits for the calling.
    await tester.tap(find.byKey(const Key('rp_doll_next')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    expect(find.byKey(const Key('choice_card_elf')), findsOneWidget);
    expect(find.textContaining('waits for your calling'), findsOneWidget);
    await shot(tester, framed, 'doll_people_b_360');
    // Back to the dwarf, choose: the callings, with the badge.
    await tester.tap(find.byKey(const Key('rp_doll_prev')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    expect(find.byKey(const Key('rp_doll_badge')), findsOneWidget);
    // The badge never covers the hint line (the L3, #1378).
    final hint = find.byKey(const Key('rp_doll_turn_hint'));
    if (hint.evaluate().isNotEmpty) {
      expect(
          tester
              .getRect(find.byKey(const Key('rp_doll_badge')))
              .overlaps(tester.getRect(hint)),
          isFalse);
    }
    expect(find.textContaining('keeps their own figure'), findsOneWidget);
    // The cleric is padlocked: Choose is off.
    expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('rp_doll_choose')))
            .onPressed,
        isNull);
    await tester.tap(find.byKey(const Key('rp_doll_next')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    await shot(tester, framed, 'doll_calling_360');
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    expect(find.byKey(const Key('rp_start')), findsOneWidget);
  });

  testWidgets('a figure with its eight directions turns under the finger',
      (tester) async {
    // Elf (second people) and a calling: the warrior is last of the callings.
    final framed = await open(tester, files: _turntable('elf', 'warrior'));
    await tester.tap(find.byKey(const Key('rp_doll_next')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    await tester.tap(find.byKey(const Key('rp_doll_prev')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    expect(find.byKey(const Key('rp_doll_ring')), findsOneWidget);
    // The hint went with the first arrow: it is not said twice.
    expect(find.byKey(const Key('rp_doll_turn_hint')), findsNothing);
    final before = litOf(tester);
    // A drag of two steps on the figure turns it and stays on the choice.
    final g = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('rp_doll_figure'))));
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(heroDollStepPixels, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await settleRounds(tester, rounds: 6, realMs: 20);
    final after = litOf(tester);
    expect(after, isNot(before));
    expect(find.byKey(const Key('choice_card_warrior')), findsOneWidget,
        reason: 'a drag on the figure turns it, it does not change the choice');
    await shot(tester, framed, 'doll_turned_360');
    // A swipe beside the figure changes the choice.
    final zone = tester.getRect(find.byKey(const Key('rp_doll_swipe')));
    await tester.flingFrom(
        Offset(zone.left + 50, zone.center.dy), const Offset(-300, 0), 800);
    await settleRounds(tester, rounds: 10, realMs: 20);
    expect(find.byKey(const Key('choice_card_warrior')), findsNothing);
  });

  // QA (lean-b): the turn hint is said once, then goes at the first arrow,
  // swipe or turn, and never comes back on the calling step.
  testWidgets('the turn hint goes at the first arrow', (tester) async {
    await open(tester, files: _turntable('elf', 'warrior'));
    // The line under the figure ("Swipe, or tap an arrow") too, its room kept.
    bool swipeLine() => tester
        .widget<Visibility>(find
            .ancestor(
                of: find.byKey(const Key('rp_doll_note')),
                matching: find.byType(Visibility))
            .first)
        .visible;
    expect(swipeLine(), isTrue);
    await tester.tap(find.byKey(const Key('rp_doll_next')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    expect(find.byKey(const Key('rp_doll_turn_hint')), findsNothing,
        reason: 'another people shown: the hint is done');
    expect(swipeLine(), isFalse, reason: 'an arrow used: the line is done');
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    expect(find.byKey(const Key('rp_doll_turn_hint')), findsNothing,
        reason: 'the calling step does not say it again');
  });

  testWidgets('the turn hint is there on a first visit', (tester) async {
    await open(tester, files: _turntable('dwarf', 'warrior'));
    expect(find.byKey(const Key('rp_doll_turn_hint')), findsOneWidget);
  });

  testWidgets('a returning player has the last people and calling picked',
      (tester) async {
    await open(tester,
        prefs: {'tower_last_race': 'orc', 'tower_last_calling': 'rogue'});
    // Orc is picked (the doll opens on it) and so is the calling: Climb is
    // one tap.
    expect(find.byKey(const Key('choice_card_orc')), findsOneWidget);
    expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('rp_start')))
            .onPressed,
        isNotNull);
  });

  testWidgets('the bundled figures: every people turns, in every calling',
      (tester) async {
    final framed = await open(tester, bundled: true);
    for (final (i, people)
        in ['dwarf', 'elf', 'human', 'orc', 'voidkin'].indexed) {
      if (i > 0) {
        await tester.tap(find.byKey(const Key('rp_doll_next')));
        await settleRounds(tester, rounds: 10, realMs: 20);
      }
      expect(find.byKey(Key('choice_card_$people')), findsOneWidget);
      // The people stands in as a warrior and turns under the finger.
      expect(find.byKey(const Key('rp_doll_ring')), findsOneWidget,
          reason: '$people: the turntable is bundled');
      final before = litOf(tester);
      final g = await tester.startGesture(
          tester.getCenter(find.byKey(const Key('rp_doll_figure'))));
      for (var k = 0; k < 6; k++) {
        await g.moveBy(const Offset(heroDollStepPixels, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await settleRounds(tester, rounds: 6, realMs: 20);
      expect(litOf(tester), isNot(before), reason: '$people turns');
      await shot(tester, framed, 'doll_turn_$people');
    }
    // No silhouette and no "waits" line any more.
    expect(find.byKey(const Key('rp_doll_badge')), findsNothing,
        reason: 'a figure that turns needs no calling badge');
    expect(find.textContaining('waits for your calling'), findsNothing);
  });

  testWidgets('the elves with weapons: warrior, mage and rogue turn',
      (tester) async {
    final framed = await open(tester, bundled: true);
    // The elf is the second people; choosing it moves on to the callings
    // (cleric, mage, ranger, rogue, warrior).
    await tester.tap(find.byKey(const Key('rp_doll_next')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    for (final (name, arrows) in [('mage', 1), ('rogue', 2), ('warrior', 1)]) {
      for (var i = 0; i < arrows; i++) {
        await tester.tap(find.byKey(const Key('rp_doll_next')));
        await settleRounds(tester, rounds: 10, realMs: 20);
      }
      expect(find.byKey(Key('choice_card_$name')), findsOneWidget);
      // Turned a quarter round, so the weapon shows from the side.
      final g = await tester.startGesture(
          tester.getCenter(find.byKey(const Key('rp_doll_figure'))));
      for (var k = 0; k < 4; k++) {
        await g.moveBy(const Offset(heroDollStepPixels, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await settleRounds(tester, rounds: 6, realMs: 20);
      await shot(tester, framed, 'doll_elf_$name');
    }
  });

  testWidgets('a dwarf on the Calling step has no badge once the figure turns',
      (tester) async {
    await open(tester, bundled: true);
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await settleRounds(tester, rounds: 10, realMs: 20);
    expect(find.byKey(const Key('choice_card_cleric')), findsOneWidget);
    expect(find.byKey(const Key('rp_doll_ring')), findsOneWidget);
    expect(find.byKey(const Key('rp_doll_badge')), findsNothing);
  });
}
