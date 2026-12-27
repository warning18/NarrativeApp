// The season's petals and leaves go behind every card, whatever its rarity
// (v2.10.154 let them fall over the rare ones; the user's weather rule since:
// nothing falls over a card's words). Each sits in an InkSeasonBehind. With
// UX_SHOTS=<folder> it saves a picture.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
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
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart'
    show InkSeasonBehind;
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

  String skillOf(String rarity) => ([
        for (final MapEntry(:key, :value) in data.skills.entries)
          if (value is Map && value['rarity'] == rarity) key,
      ]..sort())
          .first;

  testWidgets('petals go behind every card: gear and skills', (tester) async {
    final run = table('sword_t1').copyWith(
      offer: [
        const TowerReward(TowerRewardKind.gear, id: 'sword_t1'),
        const TowerReward(TowerRewardKind.gear, id: 'sword_t6'),
        TowerReward(TowerRewardKind.skill, id: skillOf('common')),
        TowerReward(TowerRewardKind.skill, id: skillOf('epic')),
      ],
    );
    await boot(tester, run, 360, 'en');
    // The styled card of a hand card sits inside its gesture box (tower_card_i).
    bool wrapped(int i) => find
        .descendant(
          of: find.byKey(Key('tower_card_$i')),
          matching: find.byType(InkSeasonBehind),
        )
        .evaluate()
        .isNotEmpty;
    // Common and rare, gear and skill alike stand in front of the petals.
    for (var i = 0; i < 4; i++) {
      expect(wrapped(i), isTrue, reason: 'card $i');
    }
    await shot(tester, 'petals_rare_360');
  });
}
