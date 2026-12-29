// The medieval packs (the user's yes of 28 December 2026): the gold seal is
// the Descent's alone and means one thing (the pack's own cards are dealt at
// Gold or better); every picture a pack can wear exists; and the opened pack
// never leaves the other packs back whole for an instant after the opening (UX-3
// on 2.10.540).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_packet.dart';
import 'package:narrative_data_app/screens/tower/tower_pouch_step.dart'
    show TowerPouchStep, towerPouchTakeOn, towerPouchUnlaceOn;
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun run0([TowerMode mode = TowerMode.tower, String calling = 'mage']) =>
      towerStart(
              seed: 5,
              raceId: 'human',
              professionId: calling,
              rules: 7,
              data: data)
          .copyWith(mode: mode);

  group('the gold seal', () {
    test('never in the Tower, whatever the tier', () {
      for (var tier = 0; tier <= 4; tier++) {
        for (final kind in [
          TowerPouchKind.gear,
          TowerPouchKind.supplies,
          TowerPouchKind.purse
        ]) {
          expect(
              towerPacketIsBetter(
                  run0(), TowerPouch(kind: kind, id: kind.name, tier: tier)),
              isFalse,
              reason: '${kind.name} at tier $tier in the Tower');
        }
      }
    });

    test(
        'in the Descent when the pack\'s own cards are dealt at Gold or better',
        () {
      final run = run0(TowerMode.descent);
      for (var tier = 0; tier <= 4; tier++) {
        final supplies = TowerPouch(
            kind: TowerPouchKind.supplies, id: 'supplies', tier: tier);
        // Supplies are dealt at the table's tier: the bar is the pack's own.
        expect(
            towerPacketIsBetter(run, supplies), tier >= towerPacketBetterTier,
            reason: 'supplies at tier $tier');
        expect(towerPouchDealtTierOf(run, supplies), tier);
      }
      // A purse deals a tier under: Gold at the table is not Gold dealt.
      const purse =
          TowerPouch(kind: TowerPouchKind.purse, id: 'purse', tier: 3);
      expect(towerPacketIsBetter(run, purse),
          (towerPouchDealtTierOf(run, purse) ?? 0) >= towerPacketBetterTier);
    });

    test('never on a gamble pack or a clan\'s', () {
      final run = run0(TowerMode.descent);
      expect(
          towerPacketIsBetter(
              run,
              const TowerPouch(
                  kind: TowerPouchKind.gamble, id: 'gamble', tier: 4)),
          isFalse);
      expect(
          towerPacketIsBetter(run,
              const TowerPouch(kind: TowerPouchKind.clan, id: 'mire', tier: 4)),
          isFalse);
      expect(
          towerPacketAssetOf(
              const TowerPouch(kind: TowerPouchKind.gamble, id: 'gamble'),
              TowerPacketFrame.closed,
              true),
          isNot(contains('better')));
    });
  });

  testWidgets('every picture a pack can wear exists', (tester) async {
    for (final kind in ['gear', 'supplies', 'purse', 'gamble']) {
      for (final better in [false, true]) {
        if (kind == 'gamble' && better) continue;
        for (final frame in TowerPacketFrame.values) {
          final pouch = TowerPouch(
              kind: TowerPouchKind.values.firstWhere((k) => k.name == kind),
              id: kind);
          for (final asset in [
            towerPacketAssetOf(pouch, frame, better),
            if (frame == TowerPacketFrame.open)
              towerPacketFrontAssetOf(pouch, better),
          ]) {
            final bytes = await rootBundle.load(asset);
            expect(bytes.lengthInBytes, greaterThan(100), reason: asset);
          }
        }
      }
    }
    final back = await rootBundle.load(towerPackCardBack);
    expect(back.lengthInBytes, greaterThan(100));
  });

  test('the opening frames follow the cord, the knot, the mouth', () {
    TowerPacketFrame at(double t) => towerPacketFrameAt(t).frame;
    expect(at(0), TowerPacketFrame.closed);
    expect(at(0.12), TowerPacketFrame.tautA);
    expect(at(0.17), TowerPacketFrame.tautB);
    expect(at(0.33), TowerPacketFrame.undone);
    expect(at(0.39), TowerPacketFrame.half);
    expect(at(0.6), TowerPacketFrame.open);
    expect(at(0.9), TowerPacketFrame.open);
    expect(at(0.95), TowerPacketFrame.slumped);
    // The cards come out one after the other, the last before the hand-off
    // is done with them.
    expect(towerPacketCardStart(0), lessThan(towerPacketCardStart(1)));
    expect(towerPacketCardStart(1), lessThan(towerPacketCardStart(2)));
    expect(towerPacketCardStart(2) + towerPacketCardSpan, lessThan(1.0));
  });

  group('the opening', () {
    setUp(() {
      towerPouchOverride = true;
      towerPouchTakeOn = true;
      towerPouchUnlaceOn = true;
    });
    tearDown(() {
      towerPouchOverride = null;
      towerPouchTakeOn = false;
      towerPouchUnlaceOn = false;
    });

    testWidgets('the other packs never come back whole after the opening',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      final start = run0(TowerMode.tower, 'warrior');
      final run = towerAfterFight(start.copyWith(floor: 3), data,
          won: true, healthLeft: start.health);
      SharedPreferences.setMockInitialValues({
        'app_language': 'fr',
        'tower_run_v1': jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(360, 640));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container
          .read(appLanguageProvider.notifier)
          .setLanguage(AppLanguage.fr);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light)),
            home: const TowerFloorScreen()),
      ));
      await settleRounds(tester, rounds: 30, realMs: 20);
      expect(find.byKey(const Key('tower_pouch_step')), findsOneWidget);
      await tester.tap(find.byKey(const Key('tower_pouch_1')));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(find.byKey(const Key('tower_pouch_1')));
      var sawOpening = false;
      for (var i = 0; i < 64; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        sawOpening |=
            find.byKey(const Key('tower_pouch_unlace')).evaluate().isNotEmpty;
        // While the pouch step is on screen the opened pack is in it: a step
        // without it is the packs whole again (the step was built anew under
        // the cards, its opened pack forgotten).
        // The room stays: nothing dark covers the page while a pack opens.
        for (final box
            in tester.widgetList<ColoredBox>(find.byType(ColoredBox))) {
          final c = box.color;
          if (c.a > 0.3 && c.r == 0 && c.g == 0 && c.b == 0) {
            expect(
                tester.getSize(find.byWidget(box).first).width, lessThan(300),
                reason: 'frame $i: a dark veil covers the page');
          }
        }
        if (sawOpening && find.byType(TowerPouchStep).evaluate().isNotEmpty) {
          expect(find.byKey(const Key('tower_pouch_unlace')), findsOneWidget,
              reason: 'frame $i: the pouch step is back whole');
        }
      }
      expect(sawOpening, isTrue);
      expect(find.byKey(const Key('tower_pouch_step')), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
