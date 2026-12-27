// v2.10.156: Art's Tower pictures are wired: the arrival pop-in's nine icons,
// the five Bargain characters (each deal shows its own), the offer cards'
// icons. Every picture the code names exists. Pictures with UX_SHOTS=<folder>.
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
import 'package:narrative_data_app/data/tower/tower_fresh.dart'
    show TowerBargainDeal;
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/screens/tower/tower_peaceful_cards.dart';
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

  Future<void> shot(WidgetTester tester, String name, [GlobalKey? of]) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final b =
          (of ?? shotKey).currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('every picture the wiring names exists', (tester) async {
    for (final kind in TowerFloorEffectKind.values) {
      expect(
        File(towerArrivalAsset(kind)).existsSync(),
        isTrue,
        reason: 'arrival icon ${kind.name}',
      );
    }
    for (final name in ['gold', 'gear', 'skill', 'fuse', 'stat']) {
      expect(
        File('assets/visuals/tower_icons/offer_$name.png').existsSync(),
        isTrue,
        reason: 'offer icon $name',
      );
    }
    expect(
      File('assets/visuals/tower_icons/tag_dice.png').existsSync(),
      isTrue,
    );
    for (final deal in TowerBargainDeal.values) {
      expect(
        towerNpcNames,
        contains(towerBargainNpcOf(deal)),
        reason: '${deal.name} has a character',
      );
    }
  });

  testWidgets('each Bargain shows its own character', (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    usePhone(tester, const Size(360, 560));
    for (final deal in TowerBargainDeal.values) {
      SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
      rootBundle.clear();
      InkSprites.reset();
      final boundary = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          child: RepaintBoundary(
            key: boundary,
            child: MaterialApp(
              key: UniqueKey(),
              debugShowCheckedModeBanner: false,
              theme: buildAppTheme(
                AppPalette.stitchedInk.schemeFor(Brightness.light),
              ),
              home: TowerNight(
                floor: 12,
                child: Scaffold(
                  body: TowerBackdrop(
                    floor: 12,
                    child: SafeArea(
                      child: ListView(
                        padding: const EdgeInsets.all(12),
                        children: [
                          TowerBargainCard(
                            maxHealthCost: 7,
                            stat: 'strength',
                            deal: deal,
                            dealCost: 4,
                            dealGain: 1,
                            onAccept: () {},
                            onRefuse: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await settleRounds(tester, rounds: 16, realMs: 20);
      expect(
        find.byKey(Key('tower_npc_${towerBargainNpcOf(deal)}')),
        findsOneWidget,
        reason: deal.name,
      );
      await shot(tester, 'bargain_${deal.name}', boundary);
    }
  });

  testWidgets("the arrival pop-in draws Art's icon for every kind", (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
    usePhone(tester, const Size(360, 780));
    final boundary = GlobalKey();
    final effects = [
      for (final kind in TowerFloorEffectKind.values)
        TowerFloorEffect(
          kind: kind,
          nameKey: 'tower_floor_boss',
          lineKey: 'tower_arrival_ambush_line',
          red:
              kind != TowerFloorEffectKind.weather &&
              kind != TowerFloorEffectKind.heat,
          args: const {'n': '10'},
        ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xFF05060A),
            body: RepaintBoundary(
              key: boundary,
              child: TowerArrival(floor: 10, effects: effects, onClose: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(Image), findsAtLeastNWidgets(effects.length));
    await shot(tester, 'arrival_icons_360', boundary);
  });

  testWidgets("the offer cards wear Art's icons", (tester) async {
    final run = table('sword_t1').copyWith(
      offer: [
        const TowerReward(TowerRewardKind.gear, id: 'sword_t6'),
        const TowerReward(TowerRewardKind.purse, amount: 5),
        const TowerReward(TowerRewardKind.statPick),
      ],
    );
    await boot(tester, run, 360, 'en');
    expect(find.byKey(const Key('tower_card_0')), findsOneWidget);
    expect(find.byKey(const Key('tower_card_2')), findsOneWidget);
    await shot(tester, 'offer_icons_360');
  });
}
