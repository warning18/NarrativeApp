// The step "Place your new skill" (v2.10.175, tower_place_skill.dart): the
// floor screen shows it while a skill card waits for its face; a tap picks a
// face and the red strip says what it loses; Place it here, Let the die
// decide and Keep my die as it is each save their choice. Pictures with
// UX_SHOTS.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  final shots = Platform.environment['UX_SHOTS'];
  final key = GlobalKey();
  final data = towerDataFromAssets();
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  final skills = [
    for (final MapEntry(:key, :value) in data.skills.entries)
      if (value is Map &&
          key != 'heavy_attack' &&
          (value['manaCost'] as num? ?? 0) == 0)
        key,
  ]..sort();

  TowerRun climb() =>
      towerStart(seed: 5, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(skillFace: true, floor: 3, taken: {
        1: TowerReward(TowerRewardKind.skill, id: skills[0]),
      });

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

  testWidgets('a waiting skill asks for its face; a tap says what is lost',
      (tester) async {
    final run = climb();
    final faces = towerSkillFacesOf(run, data);
    final open = faces.where((f) => !f.locked).toList();
    await boot(tester, run);
    expect(find.byKey(const Key('tower_place_title')), findsOneWidget);
    expect(find.byKey(const Key('tower_place_skill')), findsOneWidget);
    expect(find.byKey(const Key('tower_place_strip')), findsOneWidget);
    await shot(tester, 'place_skill_360');
    // The bot's pick carries the thumb.
    final pick = faces.where((f) => f.recommended).toList();
    if (pick.isNotEmpty) {
      expect(find.byKey(Key('tower_place_pick_${pick.first.index}')),
          findsOneWidget);
    }
    // A numbered face: its number is the loss.
    final number = open.firstWhere((f) => f.kind == TowerSkillFaceKind.number);
    await tester.tap(find.byKey(Key('tower_place_face_${number.index}')));
    await tester.pump();
    expect(find.byKey(const Key('tower_place_line')), findsOneWidget);
    await shot(tester, 'place_skill_number_360');
    // Locked faces are not taps.
    for (final f in faces.where((f) => f.locked)) {
      expect(find.byKey(Key('tower_place_locked_${f.index}')), findsOneWidget);
      expect(find.byKey(Key('tower_place_face_${f.index}')), findsNothing);
    }
  });

  testWidgets('Place it here saves the face, then the landing goes on',
      (tester) async {
    await boot(tester, climb());
    await tester.tap(find.byKey(const Key('tower_place_confirm')));
    await settleRounds(tester, rounds: 20, realMs: 40);
    expect(find.byKey(const Key('tower_place_title')), findsNothing);
  });

  testWidgets('Keep my die as it is declines', (tester) async {
    await boot(tester, climb());
    await tester.tap(find.byKey(const Key('tower_place_keep')));
    await settleRounds(tester, rounds: 20, realMs: 40);
    expect(find.byKey(const Key('tower_place_title')), findsNothing);
  });

  testWidgets('Let the die decide places', (tester) async {
    await boot(tester, climb());
    await tester.tap(find.byKey(const Key('tower_place_decide')));
    await settleRounds(tester, rounds: 20, realMs: 40);
    expect(find.byKey(const Key('tower_place_title')), findsNothing);
  });
}
