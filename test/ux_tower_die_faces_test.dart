// The die's faces on screen (v2.10.163, the picture of docs/ux-shots/round-die-faces):
// the die reward card shows the die's faces as discs under its size, each
// "Fight with <die>" button has the die's faces under it, and a tap on a face
// says what it is (a skill face: the skill's name). Pictures with UX_SHOTS.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/dice_faces.dart'
    show skillDisplayName;
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_dice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_face_disc.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final key = GlobalKey();
  final data = towerDataFromAssets();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    towerPouchOverride = false;
  });
  tearDown(() => towerPouchOverride = null);

  Future<void> boot(WidgetTester tester, TowerRun run) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
      'tower_arrival_seen': '${run.seed}:${run.floor}',
    });
    usePhone(tester, const Size(360, 860));
    await tester.pumpWidget(ProviderScope(
        child: RepaintBoundary(
            key: key,
            child: const MaterialApp(
                debugShowCheckedModeBanner: false, home: TowerFloorScreen()))));
    await settleRounds(tester, rounds: 30, realMs: 40);
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('the die card shows its faces, a star says its skill',
      (tester) async {
    final start = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        rules: 4,
        data: data,
        events: 0);
    final hero = towerHeroOf(start, data);
    final cleared = towerAfterFight(start, data,
        won: true,
        healthLeft: hero.currentHealth,
        potionsLeft: start.potions,
        maxHealthBefore: hero.maxHealth);
    final dieId = data.dice.keys.firstWhere((k) => k != 'starter_die');
    final run = cleared.copyWith(offer: [
      TowerReward(TowerRewardKind.die, id: dieId),
      ...cleared.offer.skip(1),
    ]);
    await boot(tester, run);
    final faces = data.facesOf(dieId);
    // The card says d6 alone; its faces are said under the hand once it is
    // held.
    expect(
        find.descendant(
            of: find.byKey(const Key('tower_card_0')),
            matching: find.byKey(const Key('tower_card_faces'))),
        findsNothing);
    await tester.tap(find.byKey(const Key('tower_card_0')));
    await settleRounds(tester, rounds: 12, realMs: 40);
    final row = find.byKey(const Key('tower_card_faces'));
    expect(row, findsOneWidget);
    expect(find.descendant(of: row, matching: find.byType(TowerFaceDisc)),
        findsNWidgets(faces.length));
    // The card in front, as the player holds it.
    await tester.tap(find.byKey(const Key('tower_card_0')));
    await settleRounds(tester, rounds: 12, realMs: 40);
    await shot(tester, 'die_card_faces_360');
    // A tap on a skill face: its skill's name and what it does (v2.10.311), or
    // the face's own name.
    final i = faces.indexWhere((f) => f['type'] == 'Skill');
    expect(i, greaterThanOrEqualTo(0));
    final linked = faces[i]['linkedSkillID'] as String?;
    await tester.tap(
        find.descendant(of: row, matching: find.byKey(Key('tower_face_$i'))));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
        find.textContaining(linked != null
            ? skillDisplayName(linked)
            : '${faces[i]['faceName']}'),
        findsWidgets);
  });

  testWidgets('each Fight-with button has its die faces under it',
      (tester) async {
    TowerRun? run;
    for (final id in data.dice.keys) {
      final r = towerStart(
              seed: 3,
              raceId: 'human',
              professionId: 'warrior',
              events: towerEventsLive,
              rules: 4,
              perks: [towerPerkPurse],
              startUnlocks: [id],
              unlocksOwned: 1,
              data: data)
          .copyWith(floor: 3, coins: 0, pedlarAsked: {3});
      if (towerDiceOf(r, data).length >= 2) {
        run = r;
        break;
      }
    }
    expect(run, isNotNull);
    await boot(tester, run!);
    for (final d in towerDiceOf(run, data)) {
      final row = find.byKey(Key('tower_fight_faces_${d.id}'));
      await tester.ensureVisible(row);
      expect(row, findsOneWidget);
      expect(find.descendant(of: row, matching: find.byType(TowerFaceDisc)),
          findsNWidgets(d.faces.length));
    }
    await shot(tester, 'fight_with_faces_360');
  });
}
