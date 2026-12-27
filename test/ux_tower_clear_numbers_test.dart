// v2.10.144, clear numbers: a gear card in hand shows its numbers against the
// worn piece with both icons, and a foe that can wind up wears its plate on
// the landing. With UX_SHOTS=<folder> it saves the pictures.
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
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_windup_preview.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/utils/pixel_icons/game_pixel_icons.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

Future<void> settle(WidgetTester tester, [int n = 10]) =>
    settleRounds(tester, rounds: n, realMs: 40);

/// The weakest weapon: the piece worn in the pictures (an old friend's gift).
String _worn(TowerData data) {
  final weapons = [
    for (final MapEntry(:key, :value) in data.items.entries)
      if ((value as Map)['equipSlot'] == 'Weapon') key,
  ]..sort((a, b) => towerGearScore(a, data).compareTo(towerGearScore(b, data)));
  return weapons.first;
}

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final shotKey = GlobalKey();
  final data = towerDataFromAssets();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  /// A loot table (rules 4) whose card 0 is the gear [id].
  TowerRun table(String id) {
    final start = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      rules: 4,
      data: data,
      events: 0,
    );
    final hero = towerHeroOf(start, data);
    final run = towerAfterFight(
      start,
      data,
      won: true,
      healthLeft: hero.currentHealth,
      potionsLeft: start.potions,
      maxHealthBefore: hero.maxHealth,
    );
    expect(run.table, TowerTableKind.loot);
    final withOffer = run.copyWith(
      offer: [
        TowerReward(TowerRewardKind.gear, id: id),
        ...run.offer.skip(1),
      ],
    );
    // The worn piece: an old friend's gift, read back from the saved run.
    final json =
        jsonDecode(jsonEncode(withOffer.toJson())) as Map<String, dynamic>;
    json['startGear'] = TowerReward(
      TowerRewardKind.gear,
      id: _worn(data),
    ).toJson();
    return TowerRun.fromJson(json);
  }

  Future<ProviderContainer> boot(
    WidgetTester tester,
    TowerRun run,
    double w,
    String lang,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'app_language': lang,
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, Size(w, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: RepaintBoundary(
          key: shotKey,
          child: const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: TowerFloorScreen(),
          ),
        ),
      ),
    );
    await settle(tester, 30);
    return ProviderScope.containerOf(
      tester.element(find.byType(TowerFloorScreen)),
    );
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final b =
          shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  String weaponAbove() {
    final score = towerGearScore(_worn(data), data);
    return [
      for (final MapEntry(:key, :value) in data.items.entries)
        if ((value as Map)['equipSlot'] == 'Weapon' &&
            towerGearScore(key, data) > score)
          key,
    ].first;
  }

  testWidgets('a gear card in hand shows its effect with its comparison only', (
    tester,
  ) async {
    await boot(tester, table(weaponAbove()), 360, 'en');
    expect(find.byKey(const Key('tower_card_0')), findsOneWidget);
    // The numbers: the attack row with its delta against the worn piece.
    expect(find.textContaining('ATK', findRichText: true), findsWidgets);
    expect(find.textContaining('+', findRichText: true), findsWidgets);
    // v2.10.411: no "vs your ..." line and no worn piece's icon; the kind
    // line is the piece's own category (a weapon here), not "Gear".
    expect(find.textContaining('vs your'), findsNothing);
    expect(find.text('Nothing worn in this slot yet'), findsNothing);
    // One picture of the piece: the item art on the card.
    expect(find.byType(ItemPixelIcon), findsAtLeastNWidgets(1));
    // Lift the gear card (a point of it as drawn, inside the hand's box).
    final c0 = tester.renderObject<RenderBox>(
      find.byKey(const Key('tower_card_0')),
    );
    final fan = tester.getRect(find.byType(ClanHandFan));
    await tester.tapAt(
      Offset(fan.left + 10, c0.localToGlobal(Offset(0, c0.size.height / 2)).dy),
    );
    await settle(tester, 6);
    // The kind word is on the card in hand (a resting card leaves its small
    // print off, 2.10.520).
    final card = find.byKey(const Key('tower_card_0'));
    expect(
      find.descendant(of: card, matching: find.text('WEAPON')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('GEAR')),
      findsNothing,
    );
    await shot(tester, 'gear-card-numbers-360');
  });

  testWidgets('a foe with a wind-up wears its plate on the landing', (
    tester,
  ) async {
    // A climb whose first foe can wind up.
    TowerRun? found;
    for (var seed = 1; seed < 80 && found == null; seed++) {
      final run = towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: 4,
        data: data,
        events: 0,
      );
      if (towerFoeWindUpOf(run, data).any((w) => w != null)) found = run;
    }
    final start = found!;
    final windUps = towerFoeWindUpOf(start, data);
    await boot(tester, start, 360, 'en');
    for (var i = 0; i < windUps.length && i < 3; i++) {
      expect(
        find.byKey(Key('tower_windup_plate_$i')),
        windUps[i] == null ? findsNothing : findsOneWidget,
      );
    }
    expect(find.textContaining('Can wind up'), findsWidgets);
    await shot(tester, 'windup-landing-360');
  });
}
