// French at 320 dp with the text setting at 1.3x (QA #1316): no word of the
// Tower's step screens is cut in two. A word wider than its column used to
// break mid-word ("équipement" over two lines, "Confirme / r", "NOUVELL / E");
// FitWordsText shrinks the text before a word would break. The guard reads
// every paragraph on screen and fails on a word split across two lines.
// PICTURES (UX_SHOTS=<folder>): the pouch step, an opened pouch, the Level Up
// table and its confirm step, the gear step.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:narrative_data_app/widgets/clan_offer_gifts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

/// The words split over two lines, as "text (the word)": every paragraph of
/// the screen, every run of letters (a hyphen or a slash ends a word), its
/// selection boxes on more than one line.
List<String> brokenWords(WidgetTester tester) {
  final broken = <String>[];
  void visit(RenderObject o) {
    if (o is RenderParagraph) {
      final text = o.text.toPlainText();
      for (final m
          in RegExp(r'[\p{L}\p{N}’ ]+', unicode: true).allMatches(text)) {
        if (m.end - m.start < 3) continue;
        final boxes = o.getBoxesForSelection(
            TextSelection(baseOffset: m.start, extentOffset: m.end));
        final tops = {for (final b in boxes) b.top.round()};
        if (tops.length > 1) broken.add('"${m.group(0)}" in "$text"');
      }
    }
    o.visitChildren(visit);
  }

  visit(tester.binding.renderViews.first);
  return broken;
}

/// The paragraphs under [root] (a card) that overlap each other: two texts
/// painted over one another, or a text running under its neighbour. Each
/// paragraph's own rectangle is the lines it paints.
List<String> overlappingTexts(WidgetTester tester, Finder root) {
  final out = <String>[];
  final paragraphs = <(String, Rect)>[];
  void visit(RenderObject o) {
    if (o is RenderParagraph) {
      final text = o.text.toPlainText();
      if (text.trim().isNotEmpty) {
        final boxes = o.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: text.length));
        if (boxes.isNotEmpty) {
          var r = boxes.first.toRect();
          for (final b in boxes.skip(1)) {
            r = r.expandToInclude(b.toRect());
          }
          final origin = o.localToGlobal(Offset.zero);
          paragraphs.add((text, r.shift(origin)));
        }
      }
    }
    o.visitChildren(visit);
  }

  visit(tester.renderObject(root.first));
  for (var i = 0; i < paragraphs.length; i++) {
    for (var j = i + 1; j < paragraphs.length; j++) {
      final a = paragraphs[i].$2.intersect(paragraphs[j].$2);
      if (a.width > 1 && a.height > 2) {
        out.add('"${paragraphs[i].$1}" over "${paragraphs[j].$1}"');
      }
    }
  }
  return out;
}

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final key = GlobalKey();
  final data = towerDataFromAssets();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    towerPouchOverride = true;
  });
  tearDown(() => towerPouchOverride = null);

  Future<void> settle(WidgetTester t, [int n = 30]) =>
      settleRounds(t, rounds: n, realMs: 20);

  Future<void> shot(WidgetTester t, String name) async {
    if (shots == null) return;
    await t.runAsync(() async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  Future<void> open(WidgetTester t, TowerRun run) async {
    SharedPreferences.setMockInitialValues({
      'app_language': 'fr',
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(t, const Size(320, 568));
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(const SizedBox());
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(appLanguageProvider.notifier)
        .setLanguage(AppLanguage.fr);
    await t.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: RepaintBoundary(
          key: key,
          child: const MaterialApp(
              debugShowCheckedModeBanner: false, home: TowerFloorScreen())),
    ));
    await settle(t);
  }

  TowerRun loot() {
    final start = towerStart(
        seed: 5, raceId: 'human', professionId: 'warrior', data: data);
    // Floor 4: on rules 17 the loot table comes every 3 floors (1, 4, 7...).
    return towerAfterFight(start.copyWith(floor: 4), data,
        won: true, healthLeft: start.health);
  }

  TowerRun levelUp(String calling) =>
      towerStart(seed: 5, raceId: 'human', professionId: calling, data: data)
          .copyWith(
              floor: 12,
              status: TowerStatus.choosing,
              table: TowerTableKind.levelUp);

  /// A loot table (rules 4) whose card 0 is a better weapon than the worn one:
  /// taking it asks to replace the worn piece (the gear step).
  TowerRun gearTable() {
    final weapons = [
      for (final MapEntry(:key, :value) in data.items.entries)
        if ((value as Map)['equipSlot'] == 'Weapon') key,
    ]..sort(
        (a, b) => towerGearScore(a, data).compareTo(towerGearScore(b, data)));
    final worn = weapons.first;
    final better = weapons.firstWhere(
        (w) => towerGearScore(w, data) > towerGearScore(worn, data));
    final start = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        rules: 4,
        data: data,
        events: 0);
    final hero = towerHeroOf(start, data);
    final run = towerAfterFight(start, data,
        won: true,
        healthLeft: hero.currentHealth,
        potionsLeft: start.potions,
        maxHealthBefore: hero.maxHealth);
    final withOffer = run.copyWith(offer: [
      TowerReward(TowerRewardKind.gear, id: better),
      ...run.offer.skip(1),
    ]);
    final json =
        jsonDecode(jsonEncode(withOffer.toJson())) as Map<String, dynamic>;
    json['startGear'] = TowerReward(TowerRewardKind.gear, id: worn).toJson();
    return TowerRun.fromJson(json);
  }

  // One test for every screen (a second one in a file leaks state).
  testWidgets('no word of the step screens breaks at French 320, 1.3x',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final problems = <String>[];
    void check(String where) {
      for (final w in brokenWords(tester)) {
        problems.add('$where: $w');
      }
    }

    // The loot table's pouches, then one opened.
    await open(tester, loot());
    expect(find.byKey(const Key('tower_pouch_step')), findsOneWidget);
    check('pouch step');
    await shot(tester, 'fr320-pouch-step');
    await tester.tap(find.byKey(const Key('tower_pouch_0')));
    await settle(tester);
    check('pouch opened');
    await shot(tester, 'fr320-pouch-opened');

    // The Level Up table: its ribbon, its pouches, an opened pouch, a card
    // taken to its confirm step.
    await open(tester, levelUp('warrior'));
    check('level up pouches');
    await shot(tester, 'fr320-levelup-pouches');
    await tester.tap(find.byKey(const Key('tower_pouch_0')));
    await settle(tester);
    await openClan(tester);
    await settle(tester);
    check('level up opened');
    await shot(tester, 'fr320-levelup-opened');
    // A card swiped up: the confirm step (Change / Confirm).
    final card = find.byKey(const Key('tower_card_0'));
    expect(card, findsOneWidget);
    await tester.fling(card, const Offset(0, -260), 1500, warnIfMissed: false);
    await settle(tester, 12);
    expect(find.byKey(const Key('tower_pick_confirm')), findsOneWidget,
        reason: 'the confirm step');
    check('confirm step');
    for (final o in overlappingTexts(
        tester, find.byKey(const Key('tower_pick_confirm')))) {
      problems.add('confirm step: $o');
    }
    await shot(tester, 'fr320-confirm-step');
    // Down to its buttons.
    await tester.drag(
        find.byKey(const Key('tower_pick_confirm')), const Offset(0, -900));
    await settle(tester, 6);
    check('confirm buttons');
    await shot(tester, 'fr320-confirm-buttons');

    // The gear step: the worn piece and the new one side by side (a table
    // without pouches, the card is on the table).
    towerPouchOverride = false;
    await open(tester, gearTable());
    // The first card (its left edge: the cards overlap), then Take.
    // (the hand's cards lean: a point of the first card as drawn, inside the
    // hand's box).
    final c0 =
        tester.renderObject<RenderBox>(find.byKey(const Key('tower_card_0')));
    final fan = tester.getRect(find.byType(ClanHandFan));
    await tester.tapAt(Offset(
        fan.left + 10, c0.localToGlobal(Offset(0, c0.size.height / 2)).dy));
    await settle(tester, 4);
    final takeGear = find.byKey(const Key('tower_take'));
    // At 320 and 1.3x the table runs below the fold: scroll to Take, as a
    // player would (the cleared floor's title clears the tabs, 2.10.417).
    final list = find
        .ancestor(
            of: find.byKey(const Key('tower_cleared')),
            matching: find.byType(Scrollable))
        .evaluate()
        .first;
    final position =
        ((list as StatefulElement).state as ScrollableState).position;
    position.jumpTo(position.maxScrollExtent);
    await settle(tester, 2);
    await tester.ensureVisible(takeGear);
    await tester.pump();
    await tester.tap(takeGear);
    await settle(tester, 8);
    expect(find.byKey(const Key('tower_gear_replace')), findsOneWidget,
        reason: 'the gear step');
    check('gear step');
    await shot(tester, 'fr320-gear-step');

    expect(tester.takeException(), isNull);
    expect(problems, isEmpty, reason: problems.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 4)));
}
