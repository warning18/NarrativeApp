// PICTURES (UX_SHOTS=<folder>) of the Tower's art wiring (v2.10.51): a fight
// against a ward or a boss in its own figure (TW_FOE=<enemy id>), the floor's
// coin chip and dice panel, a loot table's die card, and a spoils card.
// Run each scene by name; without UX_SHOTS they are skipped.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;
import 'package:narrative_data_app/screens/tower/tower_spoils_view.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'package:narrative_data_app/widgets/fight_plates.dart'
    show FightPlateOverride;

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

Future<void> _settle(WidgetTester tester, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Map<String, dynamic> _gamedata(String name) =>
    jsonDecode(File('assets/gamedata/$name').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final foe = Platform.environment['TW_FOE'] ?? 'knell_keeper';
  final shotKey = GlobalKey();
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

  testWidgets('scene: fight', skip: shots == null, (tester) async {
    await tester.runAsync(loadAppFonts);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(
      RepaintBoundary(
        key: shotKey,
        child: ProviderScope(
          overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
          child: const MyApp(),
        ),
      ),
    );
    await _settle(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await tester.runAsync(
      () => container
          .read(playerSessionProvider.notifier)
          .loadSession(
            PlayerSession.fromJson({
              'raceId': 'human',
              'professionId': 'warrior',
              'ownedDiceIds': ['starter_die'],
              'equippedDiceId': 'starter_die',
              'maxHealth': 400,
              'currentHealth': 400,
            }),
          ),
    );
    final enemy = {
      ..._gamedata('enemies.json')[foe] as Map<String, dynamic>,
      'maxHealth': 900,
    };
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.push(
      MaterialPageRoute<bool>(
        builder: (_) => TowerNight(
          floor: 5,
          frames: false,
          child: FightPlateOverride(
            asset: 'assets/visuals/tower_ink/tower_ward5.png',
            boardStage: FightStage.hall,
            floor: 5,
            child: FightScreen(
              enemyId: foe,
              enemy: enemy,
              modifiers: const EncounterModifiers(
                forcedStage: FightStage.hall,
                forcedGoal: FightGoal.slay,
              ),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
    await tester.tap(find.text('Enter Battle'));
    await _settle(tester, 12);
    await shot(tester, 'fight-$foe');
  });

  final data = towerDataFromAssets();
  Future<ProviderContainer> boot(WidgetTester tester, TowerRun run) async {
    await tester.runAsync(loadAppFonts);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    rootBundle.clear();
    InkSprites.reset();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 900);
    addTearDown(tester.view.reset);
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
    await _settle(tester, 30);
    return ProviderScope.containerOf(
      tester.element(find.byType(TowerFloorScreen, skipOffstage: false)),
    );
  }

  TowerRun start(int rules) => towerStart(
    seed: 3,
    raceId: 'human',
    professionId: 'warrior',
    rules: rules,
    data: data,
  );

  testWidgets('scene: floor, coins and dice', skip: shots == null, (
    tester,
  ) async {
    // A bag of dice of several shapes: the dice taken on the first floors.
    final run = start(1).copyWith(
      floor: 5,
      coins: 12,
      taken: {
        1: const TowerReward(TowerRewardKind.die, id: 'void_die'),
        2: const TowerReward(TowerRewardKind.die, id: 'flame_die'),
        3: const TowerReward(TowerRewardKind.die, id: 'storm_die'),
      },
      crest: 4,
    );
    await boot(tester, run);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await _settle(tester, 4);
    await shot(tester, 'floor-coins-dice');
  });

  testWidgets('scene: die card', skip: shots == null, (tester) async {
    final hero = towerHeroOf(start(4), data);
    final won = towerAfterFight(
      start(4),
      data,
      won: true,
      healthLeft: hero.currentHealth,
      potionsLeft: start(4).potions,
      maxHealthBefore: hero.maxHealth,
    );
    final run = won.copyWith(
      offer: [
        const TowerReward(TowerRewardKind.die, id: 'flame_die'),
        ...won.offer.skip(1),
      ],
    );
    await boot(tester, run);
    await shot(tester, 'die-card');
  });

  testWidgets('scene: spoils', skip: shots == null, (tester) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 900);
    addTearDown(tester.view.reset);
    final run = start(1).copyWith(
      floor: 3,
      coins: 9,
      potions: 2,
      antidotes: 1,
      spoils: {
        3: ['potion_major', 'antidote'],
      },
    );
    await tester.pumpWidget(
      ProviderScope(
        child: RepaintBoundary(
          key: shotKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: TowerNight(
              child: Scaffold(
                body: TowerSpoilsView(run: run, coinsGained: 3, onTake: () {}),
              ),
            ),
          ),
        ),
      ),
    );
    await _settle(tester, 12);
    await shot(tester, 'spoils');
  });

  testWidgets('scene: marks', skip: shots == null, (tester) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      towerMarksPrefsKey: jsonEncode({
        'marks': 37,
        'bestFloor': 12,
        'runs': 5,
        'wins': 1,
      }),
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: RepaintBoundary(
          key: shotKey,
          child: const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: TowerStartScreen(),
          ),
        ),
      ),
    );
    await _settle(tester, 12);
    await shot(tester, 'marks');
  });

  testWidgets('scene: pedlar', skip: shots == null, (tester) async {
    final json = jsonDecode(
      jsonEncode(start(4).copyWith(coins: 12).toJson()),
    ) as Map<String, dynamic>;
    json['perks'] = ['purse'];
    await boot(tester, TowerRun.fromJson(json));
    expect(find.byKey(const Key('tower_buy_potion')), findsOneWidget);
    await shot(tester, 'pedlar');
  });

  testWidgets('scene: bookmark dice', skip: shots == null, (tester) async {
    final run = start(1).copyWith(
      floor: 5,
      coins: 12,
      taken: {
        1: const TowerReward(TowerRewardKind.die, id: 'void_die'),
        2: const TowerReward(TowerRewardKind.die, id: 'flame_die'),
        3: const TowerReward(TowerRewardKind.die, id: 'storm_die'),
      },
      crest: 4,
    );
    await boot(tester, run);
    await tester.tap(find.byKey(const Key('tower_bookmark_dice')));
    await _settle(tester, 10);
    await shot(tester, 'bookmark-dice');
  });
}
