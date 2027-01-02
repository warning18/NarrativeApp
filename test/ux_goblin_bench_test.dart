// UX (2.10.567): the goblin's weapon bench (goblin_machine_bench.dart): the
// squares over the machine, Trigger with its one figure, the risk's pie, the
// dimmed button when it cannot fire, the cards, and the words in French.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/fight/fight_page_style.dart';
import 'package:narrative_data_app/widgets/goblin_blow_clips.dart';
import 'package:narrative_data_app/widgets/goblin_bench_layer.dart';
import 'package:narrative_data_app/widgets/goblin_machine_bench.dart';
import 'package:narrative_data_app/widgets/goblin_moment_fx.dart';

import 'support/fonts.dart';

GoblinBenchData data({
  int parts = 4,
  int maxParts = 4,
  int risk = 20,
  bool canFire = true,
  GoblinShotKind kind = GoblinShotKind.damage,
  int figure = 16,
  String? figureText,
  String? needMoreText,
  int spellBonus = 0,
}) =>
    GoblinBenchData(
        weaponId: 'boom_hammer',
        parts: parts,
        maxParts: maxParts,
        riskNow: risk,
        canFire: canFire,
        kind: kind,
        figure: figure,
        figureText: figureText,
        needMoreText: needMoreText,
        spellBonus: spellBonus);

Widget host(GoblinBenchData d,
        {String trigger = 'Trigger',
        VoidCallback? onTrigger,
        VoidCallback? onTap,
        VoidCallback? onLong,
        String? buy,
        VoidCallback? onBuy,
        bool compact = false,
        bool below = false}) =>
    MaterialApp(
        home: Scaffold(
            body: Center(
                child: GoblinBench(
                    data: d,
                    trigger: trigger,
                    pipsBelow: below,
                    compact: compact,
                    buyLabel: buy,
                    onBuy: onBuy,
                    onTrigger: onTrigger ?? () {},
                    onTap: onTap ?? () {},
                    onLongPress: onLong ?? () {}))));

void main() {
  shotSkipPressesNothing();
  pictureRule();
  backfireFirstFrame();
  test('the clips: backfire by parts, impact times, a bolt for each part', () {
    expect(goblinBackfireClipOf(1), same(backfireSmall));
    expect(goblinBackfireClipOf(3), same(backfireSmall));
    expect(goblinBackfireClipOf(4), same(backfireMedium));
    expect(goblinBackfireClipOf(5), same(backfireMedium));
    expect(goblinBackfireClipOf(6), same(backfireLarge));
    expect(goblinBackfireClipOf(7), same(backfireLarge));
    // Each within about a second.
    for (final c in [
      boomHammerBlow,
      stinkBombCloud,
      autoCrossbowVolley,
      backfireSmall,
      backfireMedium,
      backfireLarge
    ]) {
      expect(c.frames.length, c.durations.length);
      expect(c.totalMs, lessThanOrEqualTo(1500));
    }
    // The cloud's burst is on its frame 5; the crossbow's number waits for its
    // last bolt, later with more parts.
    expect(stinkBombCloud.impactFrame, 5);
    expect(goblinImpactMs('auto_crossbow', parts: 7),
        greaterThan(goblinImpactMs('auto_crossbow', parts: 2)));
    expect(goblinImpactMs('boom_hammer'), boomHammerBlow.impactMs);
  });

  testWidgets('the squares: one a slot, lit for each part, centred', (t) async {
    await t.pumpWidget(host(data(parts: 2, maxParts: 4)));
    final pips = find.descendant(
        of: find.byKey(const Key('goblin_pips')),
        matching: find.byType(Container));
    expect(pips, findsNWidgets(4));
    final row = t.getRect(find.byKey(const Key('goblin_pips')));
    final bench = t.getRect(find.byKey(const Key('goblin_bench')));
    // Centred under the weapon's picture.
    final pic = t.getRect(find.byKey(const Key('goblin_machine'))).width;
    expect(row.center.dx, closeTo(bench.left + pic / 2, 1));

    await t.pumpWidget(host(data(parts: 7, maxParts: 7)));
    expect(
        find.descendant(
            of: find.byKey(const Key('goblin_pips')),
            matching: find.byType(Container)),
        findsNWidgets(7));
  });

  testWidgets(
      'Trigger\'s tap area stays off the risk chip; the risk opens the card; '
      'Spare Parts has 32 dp to press', (t) async {
    for (final compact in [false, true]) {
      var fired = 0, tapped = 0, bought = 0;
      await t.pumpWidget(host(data(parts: 3, maxParts: 7),
          buy: '+1 part, 2 coins',
          compact: compact,
          onTrigger: () => fired++,
          onTap: () => tapped++,
          onBuy: () => bought++));
      final area = t.getRect(find.byKey(const Key('goblin_trigger')));
      final drawn = t.getRect(find.descendant(
          of: find.byKey(const Key('goblin_trigger')),
          matching: find.byType(Container)));
      // 2 dp above the drawing, none below it.
      expect(drawn.top - area.top, 2, reason: 'compact $compact');
      expect(area.bottom, drawn.bottom);
      final risk = t.getRect(find.byKey(const Key('goblin_risk')));
      expect(area.bottom, lessThanOrEqualTo(risk.top));
      // The risk chip explains itself, never fires.
      await t.tap(find.byKey(const Key('goblin_risk')));
      expect(fired, 0);
      expect(tapped, 1);
      // Spare Parts: 32 dp tall, off Trigger, pressed at its foot it buys.
      final buy = t.getRect(find.byKey(const Key('goblin_buy')));
      expect(buy.height, greaterThanOrEqualTo(32), reason: 'compact $compact');
      expect(buy.overlaps(area), isFalse);
      await t.tapAt(buy.bottomCenter - const Offset(0, 1));
      expect(bought, 1, reason: 'compact $compact');
      expect(fired, 0);
      // The first square stays inside the bench's left edge.
      await t.pumpWidget(host(data(parts: 7, maxParts: 7), compact: compact));
      expect(
          t.getRect(find.byKey(const Key('goblin_pips'))).left,
          greaterThanOrEqualTo(
              t.getRect(find.byKey(const Key('goblin_bench'))).left));
    }
  });

  testWidgets('the crossbow says arrows × damage, with no arrow mark',
      (t) async {
    await t.pumpWidget(host(
        data(kind: GoblinShotKind.arrows, figure: 20, figureText: '5 × 4')));
    expect(find.text('Trigger 5 × 4'), findsOneWidget);
    expect(find.byType(GoblinKindMark), findsNothing);
  });

  testWidgets('Spare Parts: a button only while a part can be bought',
      (t) async {
    await t.pumpWidget(host(data(parts: 3, maxParts: 7)));
    expect(find.byKey(const Key('goblin_buy')), findsNothing);
    var bought = 0;
    await t.pumpWidget(host(data(parts: 3, maxParts: 7),
        buy: '+1 part, 2 coins', onBuy: () => bought++));
    // A chip beside the risk ("+1", a coin, the price); its words are read out.
    expect(find.bySemanticsLabel('+1 part, 2 coins'), findsOneWidget);
    final area = t.getRect(find.byKey(const Key('goblin_buy')));
    // Clear of Trigger, beside the risk chip.
    final drawn = t.getRect(find.descendant(
        of: find.byKey(const Key('goblin_trigger')),
        matching: find.byType(Container)));
    expect(area.top, greaterThan(drawn.bottom));
    expect(
        area.left,
        greaterThanOrEqualTo(
            t.getRect(find.byKey(const Key('goblin_risk'))).right));
    await t.tap(find.byKey(const Key('goblin_buy')));
    expect(bought, 1);
    expect(area.height, greaterThanOrEqualTo(32));
  });

  testWidgets(
      'a machine short of parts says so; the pump shows its spell bonus',
      (t) async {
    await t.pumpWidget(host(data(
        parts: 1,
        kind: GoblinShotKind.heal,
        figure: 0,
        needMoreText: '1 more part',
        canFire: false)));
    expect(find.text('1 more part'), findsOneWidget);
    expect(find.text('Trigger'), findsNothing);
    await t.pumpWidget(
        host(data(kind: GoblinShotKind.spell, figure: 2, figureText: '+2')));
    expect(find.text('Trigger +2'), findsOneWidget);
    expect(find.byType(GoblinKindMark), findsOneWidget);
  });

  testWidgets(
      'ink and the spell bonus side by side while they fit, ink alone '
      'when they do not (both are in the card)', (t) async {
    await t.runAsync(loadAppFonts);
    Widget at(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: host(data(kind: GoblinShotKind.ink, figure: 1, spellBonus: 2)));
    await t.pumpWidget(at(1));
    expect(find.text('+2'), findsOneWidget);
    expect(find.byType(GoblinKindMark), findsNWidgets(2));
    await t.pumpWidget(at(1.3));
    final pill = t.getRect(find.byKey(const Key('goblin_trigger')));
    debugPrint(
        'PILL1.3 ${pill.width} bonus ${find.text('+2').evaluate().length}');
    expect(pill.width, lessThanOrEqualTo(GoblinBench.maxPill + 1));
  });

  testWidgets('the risk steps up with each part and is never an empty pie',
      (t) async {
    await t.pumpWidget(host(data(parts: 1, risk: 5)));
    expect(find.text('5%'), findsOneWidget);
    await t.pumpWidget(host(data(parts: 2, risk: 15)));
    await t.pump(const Duration(milliseconds: 100));
    // Counting up to the new risk, not jumping.
    final mid = (t.widget(find.descendant(
            of: find.byKey(const Key('goblin_risk')),
            matching: find.byType(Text))) as Text)
        .data!;
    expect(mid, isNot('5%'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('15%'), findsOneWidget);
    // At 0 risk with a part on the bench the pie still shows a share.
    await t.pumpWidget(host(data(parts: 1, risk: 0)));
    expect(find.byType(GoblinRiskPie), findsOneWidget);
    expect(t.widget<GoblinRiskPie>(find.byType(GoblinRiskPie)).atLeast,
        greaterThan(0));
  });

  testWidgets('Trigger says the figure and fires once tapped', (t) async {
    var fired = 0;
    await t.pumpWidget(host(data(), onTrigger: () => fired++));
    expect(find.text('Trigger 16'), findsOneWidget);
    await t.tap(find.byKey(const Key('goblin_trigger')));
    expect(fired, 1);
    expect(find.text('20%'), findsOneWidget);
  });

  testWidgets('it cannot fire: the button is dim and does nothing', (t) async {
    var fired = 0;
    await t.pumpWidget(host(data(canFire: false), onTrigger: () => fired++));
    await t.tap(find.byKey(const Key('goblin_trigger')));
    expect(fired, 0);
    final dim = t.widget<Opacity>(find.ancestor(
        of: find.byKey(const Key('goblin_trigger')),
        matching: find.byType(Opacity)));
    expect(dim.opacity, lessThan(.6));
  });

  testWidgets('no part: the bench is empty, no button, no risk', (t) async {
    await t.pumpWidget(host(data(parts: 0, risk: 0)));
    expect(find.byKey(const Key('goblin_trigger')), findsNothing);
    expect(find.byKey(const Key('goblin_risk')), findsNothing);
    expect(find.byKey(const Key('goblin_pips')), findsOneWidget);
  });

  testWidgets('a figure of poison, heal or ink carries its small mark',
      (t) async {
    await t.pumpWidget(host(data(kind: GoblinShotKind.poison, figure: 6)));
    expect(find.byType(GoblinKindMark), findsOneWidget);
    await t.pumpWidget(host(data(kind: GoblinShotKind.damage)));
    expect(find.byType(GoblinKindMark), findsNothing);
  });

  testWidgets('the French word fits its button on a small screen', (t) async {
    await t.runAsync(loadAppFonts);
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(data(figure: 40), trigger: 'Déclencher'));
    expect(t.takeException(), isNull);
    final pill = t.getRect(find.byKey(const Key('goblin_trigger')));
    // The pill stays inside the bench's width (no overflow, no wrap).
    final bench = t.getRect(find.byKey(const Key('goblin_bench')));
    expect(pill.right, lessThanOrEqualTo(bench.right));
    expect(
        t
            .getRect(find.descendant(
                of: find.byKey(const Key('goblin_trigger')),
                matching: find.byType(Container)))
            .height,
        30);
    expect(find.text('Déclencher 40'), findsOneWidget);
  });

  testWidgets('a tap and a long press reach the page', (t) async {
    var taps = 0, longs = 0;
    await t
        .pumpWidget(host(data(), onTap: () => taps++, onLong: () => longs++));
    await t.tap(find.byKey(const Key('goblin_machine')));
    await t.longPress(find.byKey(const Key('goblin_machine')));
    expect(taps, 1);
    expect(longs, 1);
  });

  testWidgets('a part that clicks in lights the square and says +1', (t) async {
    await t.pumpWidget(host(data(parts: 3)));
    await t.pumpWidget(host(const GoblinBenchData(
        weaponId: 'boom_hammer',
        parts: 4,
        maxParts: 4,
        riskNow: 20,
        canFire: true,
        kind: GoblinShotKind.damage,
        figure: 16,
        gainSerial: 1,
        lastGain: 2)));
    await t.pump(const Duration(milliseconds: 150));
    final gain = t.widget<Opacity>(find.ancestor(
        of: find.byKey(const Key('goblin_gain')),
        matching: find.byType(Opacity)));
    expect(gain.opacity, greaterThan(0));
    expect(find.text('+2'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
  });

  test('the risk turns amber from 20 and red from 40', () {
    expect(goblinRiskColour(5), fxPaper);
    expect(goblinRiskColour(19), fxPaper);
    expect(goblinRiskColour(20), fxAffliction);
    expect(goblinRiskColour(39), fxAffliction);
    // Red, lightened so it reads as text on the dark chip.
    final red = Color.lerp(fxRed, Colors.white, .4);
    expect(goblinRiskColour(40), red);
    expect(goblinRiskColour(50), red);
  });

  testWidgets('the table has column heads and notes what joins at 3 parts',
      (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: GoblinBenchCard(title: 'Boom Hammer', heads: (
      'Parts',
      'Damage',
      'Risk'
    ), rows: [
      (
        label: '2 parts',
        value: '8',
        value2: '5 %',
        note: '',
        lit: false,
        mark: null
      ),
      (
        label: '3 parts',
        value: '12',
        value2: '10 %',
        note: 'breaks guard',
        lit: true,
        mark: null
      ),
    ]))));
    expect(find.text('Damage'), findsOneWidget);
    expect(find.text('Risk'), findsOneWidget);
    expect(find.text('+ breaks guard'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('10 %'), findsOneWidget);
  });

  testWidgets('the card lists its rows, the lit ones picked out', (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: GoblinBenchCard(title: 'Boom Hammer', rows: [
      (
        label: 'Parts',
        value: '4 of 4',
        value2: '',
        note: '',
        lit: false,
        mark: null
      ),
      (
        label: 'Trigger now',
        value: '16 damage',
        value2: '',
        note: '',
        lit: true,
        mark: null
      ),
    ]))));
    expect(find.text('Boom Hammer'), findsOneWidget);
    expect(find.text('16 damage'), findsOneWidget);
  });
}

void pictureRule() {
  // The weapon is drawn at whole device pixels per art pixel (96 art px).
  testWidgets(
      'the weapon square is a whole number of device pixels per art '
      'pixel, or the room where none fits', (t) async {
    for (final dpr in [1.0, 2.0, 2.625, 2.8, 3.0, 3.5]) {
      for (final compact in [false, true]) {
        double? dp;
        t.view.devicePixelRatio = dpr;
        addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(home: Builder(builder: (context) {
          dp = GoblinBench.pictureFor(context, compact);
          return const SizedBox();
        })));
        final room =
            compact ? GoblinBench.pictureCompact : GoblinBench.pictureTall;
        expect(dp, lessThanOrEqualTo(room * 1.06), reason: 'dpr $dpr');
        final perArt = dp! * dpr / 96;
        final whole = (perArt - perArt.round()).abs() < 1e-6;
        if (!whole) {
          // No whole number fits: the room itself.
          expect(dp, room, reason: 'dpr $dpr compact $compact');
        }
        if (dpr == 2.8 && !compact) {
          expect(dp, closeTo(68.57, .01));
        }
      }
    }
  });
}

/// A backfire's first frame is the Boom Hammer's: the other four weapons show
/// their own picture in its place (QA, 2 January 2027).
void backfireFirstFrame() {
  for (final own in [false, true]) {
    testWidgets(
        'the backfire starts as ${own ? 'the weapon itself' : 'the hammer'}',
        (t) async {
      const picture = 'assets/visuals/goblin_weapons/ink_pump_7.png';
      Widget fx(int serial) => MaterialApp(
              home: Stack(children: [
            Positioned.fill(
                child: GoblinMomentFx(
                    shotSerial: serial,
                    backfired: true,
                    picture: picture,
                    bench: const Offset(150, 300),
                    hero: const Offset(60, 300),
                    foe: const Offset(200, 150),
                    backfireClip: backfireSmall,
                    benchScale: .7,
                    ownFirstFrame: own,
                    parts: 2,
                    foes: const [Offset(200, 150)]))
          ]));
      await t.pumpWidget(fx(0));
      await t.pumpWidget(fx(1));
      await t.pump(const Duration(milliseconds: 40));
      // Still the weapon (or the hammer) 200 ms in: frame 1 (and 2) of the
      // small burst are the hammer's too (0 to 290 ms).
      await t.pump(const Duration(milliseconds: 160));
      final assets = [
        for (final i in t.widgetList<Image>(find.byType(Image)))
          if (i.image is AssetImage) (i.image as AssetImage).assetName,
      ];
      expect(assets.contains(picture), own, reason: '$assets');
      expect(assets.contains(backfireSmall.frames[1]), !own, reason: '$assets');
      expect(assets.contains(backfireSmall.frames[0]), false,
          reason: '$assets');
      await t.pump(const Duration(seconds: 2));
    });
  }
}

/// A tap that skips the goblin's shot presses nothing under it (it opened a
/// foe's panel): while the moment plays the page takes every tap.
void shotSkipPressesNothing() {
  testWidgets('the tap that skips a shot presses nothing under it', (t) async {
    var under = 0;
    GoblinBenchData d(int serial) => GoblinBenchData(
        weaponId: 'boom_hammer',
        parts: 4,
        maxParts: 7,
        riskNow: 20,
        canFire: true,
        kind: GoblinShotKind.damage,
        figure: 16,
        shotSerial: serial,
        shotParts: 4);
    Widget page(int serial) => MaterialApp(
            home: Scaffold(
                body: Stack(children: [
          Positioned.fill(
              child: GestureDetector(
                  key: const Key('under'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => under++)),
          Positioned.fill(
              child: GoblinBenchLayer(
                  data: d(serial),
                  trigger: 'Trigger',
                  onTrigger: () {},
                  left: 20,
                  bottom: 40,
                  hero: const Offset(40, 500),
                  foeAt: () => const Offset(200, 200),
                  cardTitle: 'Boom Hammer',
                  nowRows: () => const [],
                  tableTitle: 'Boom Hammer',
                  tableRows: () => const [],
                  tableHeads: ('Parts', 'Damage', 'Risk'))),
        ])));
    await t.pumpWidget(page(0));
    // Nothing plays: a tap reaches what is under.
    await t.tapAt(const Offset(300, 100));
    expect(under, 1);
    // A shot plays: the tap that skips it stops at the page.
    await t.pumpWidget(page(1));
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('goblin_moment_barrier')), findsOneWidget);
    await t.tapAt(const Offset(300, 100));
    await t.pump(const Duration(milliseconds: 100));
    expect(under, 1, reason: 'the skipping tap pressed what was under it');
    // The moment is over (skipped): taps reach the page again.
    await t.pump();
    await t.pump();
    expect(find.byKey(const Key('goblin_moment_barrier')), findsNothing);
    await t.tapAt(const Offset(300, 100));
    expect(under, 2);
    await t.pump(const Duration(seconds: 2));
  });
}
