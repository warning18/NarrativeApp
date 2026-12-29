import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/screens/tower/tower_pouch_step.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/widgets/clan_offer_gifts.dart'
    show handSideBySide;
import 'package:narrative_data_app/screens/tower/tower_print_card.dart' show towerPrintHalo;
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final out = Platform.environment['PR_OUT'] ?? '/tmp/pr/out';
  final lang = Platform.environment['PR_LANG'] ?? 'fr';
  final w = double.parse(Platform.environment['PR_W'] ?? '384');
  final scale = double.parse(Platform.environment['PR_SCALE'] ?? '1');
  final on = Platform.environment['PR_ON'] != '0';
  setUp(() {
    towerPrintCardsOn = on;
    handSideBySide = Platform.environment['PR_SIDE'] == '1';
    towerPrintHalo = Platform.environment['PR_HALO'] == '1';
    towerPouchTakeOn = true;
  });
  tearDown(() {
    towerPrintCardsOn = false;
    handSideBySide = false;
    towerPrintHalo = false;
    towerPouchOverride = null;
  });
  final sets = <String, List<TowerReward>>{
    'gear': [
      TowerReward(TowerRewardKind.gear, id: 'sword_t6'),
      TowerReward(TowerRewardKind.gear, id: 'armor_leather'),
      TowerReward(TowerRewardKind.gear, id: 'sovereign_crown')
    ],
    'gear2': [
      TowerReward(TowerRewardKind.gear, id: 'shield_t4'),
      TowerReward(TowerRewardKind.gear, id: 'dagger_t1'),
      TowerReward(TowerRewardKind.gear, id: 'staff_t6')
    ],
    'skills': [
      TowerReward(TowerRewardKind.skill, id: 'fireball'),
      TowerReward(TowerRewardKind.skill, id: 'second_wind'),
      TowerReward(TowerRewardKind.skill, id: 'warrior_whirlwind')
    ],
    'spells': [
      TowerReward(TowerRewardKind.spell, id: 'spell_arcane_bolt'),
      TowerReward(TowerRewardKind.spell, id: 'spell_mending_light'),
      TowerReward(TowerRewardKind.spell, id: 'spell_sanctified_ground')
    ],
    'loot': [
      TowerReward(TowerRewardKind.bundle, id: 'p2a1'),
      TowerReward(TowerRewardKind.purse, amount: 12),
      TowerReward(TowerRewardKind.die, id: 'iron_die')
    ],
    'rarA': [
      TowerReward(TowerRewardKind.skill, id: 'improvised_strike'),
      TowerReward(TowerRewardKind.skill, id: 'second_wind'),
      TowerReward(TowerRewardKind.skill, id: 'fireball')
    ],
    'long': [
      TowerReward(TowerRewardKind.gear, id: 'harborwatch_lantern'),
      TowerReward(TowerRewardKind.skill, id: 'tower_unbreakable_will'),
      TowerReward(TowerRewardKind.spell, id: 'spell_sanctified_ground')
    ],
    'gamble': [
      TowerReward(TowerRewardKind.gear, id: 'sword_t4'),
      TowerReward(TowerRewardKind.gamble),
      TowerReward(TowerRewardKind.bundle, id: 'p1a1')
    ],
    'tablet': [TowerReward(TowerRewardKind.skill, id: 'tower_unbreakable_will'), TowerReward(TowerRewardKind.spell, id: 'spell_mana_ward'), TowerReward(TowerRewardKind.spell, id: 'spell_venom_hex')],
    'rarB': [
      TowerReward(TowerRewardKind.skill, id: 'warrior_whirlwind'),
      TowerReward(TowerRewardKind.skill, id: 'blazing_shadow'),
      TowerReward(TowerRewardKind.gear, id: 'sovereign_crown')
    ],
  };
  for (final name
      in (Platform.environment['PR_SETS'] ?? sets.keys.join(',')).split(',')) {
    final cfg = (name, 5, 'warrior', false, -1);
    testWidgets('page ${cfg.$1}', (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      towerPouchOverride = cfg.$4;
      final start = towerStart(
          seed: cfg.$2,
          raceId: 'human',
          professionId: cfg.$3,
          rules: 7,
          data: data);
      final run0 = towerAfterFight(start.copyWith(floor: 3), data,
          won: true, healthLeft: start.health);
      final run = run0.copyWith(
          gambleOutcome: TowerGambleOutcome.hoard,
          offer: sets[cfg.$1],
          table: cfg.$1.startsWith('gear') ||
                  cfg.$1 == 'loot' ||
                  cfg.$1 == 'gamble'
              ? TowerTableKind.loot
              : TowerTableKind.levelUp);
      SharedPreferences.setMockInitialValues({
        'app_language': lang,
        'tower_run_v1': jsonEncode(run.toJson()),
        'tutorial_enabled': false
      });
      usePhone(tester, Size(w, 832));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container
          .read(appLanguageProvider.notifier)
          .setLanguage(lang == 'fr' ? AppLanguage.fr : AppLanguage.en);
      final key = GlobalKey();
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
              key: key,
              child: MaterialApp(
                  builder: (c, child) => MediaQuery(
                      data: MediaQuery.of(c)
                          .copyWith(textScaler: TextScaler.linear(scale)),
                      child: child!),
                  theme: buildAppTheme(container
                      .read(appPaletteProvider)
                      .schemeFor(Brightness.light)),
                  home: const TowerFloorScreen()))));
      await settleRounds(tester, rounds: 30, realMs: 20);
      if (cfg.$5 >= 0) {
        await tester.tap(find.byKey(Key('tower_pouch_${cfg.$5}')));
        await tester.pump(const Duration(milliseconds: 60));
        await tester.tap(find.byKey(Key('tower_pouch_${cfg.$5}')));
        await settleRounds(tester, rounds: 30, realMs: 20);
      }
      for (var i = 0;
          i < 40 && find.byKey(const Key('tower_card_0')).evaluate().isEmpty;
          i++) {
        await settleRounds(tester, rounds: 5, realMs: 40);
      }
      debugPrint(
          'SET ${cfg.$1} card0=${find.byKey(const Key('tower_card_0')).evaluate().length} status=${run.status} floor=${run.floor} offer=${run.offer.length}');
      Directory(out).createSync(recursive: true);
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await b.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$out/${cfg.$1}${Platform.environment['PR_TAG'] ?? ''}-${on ? 'print' : 'old'}.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
    });
  }
}
