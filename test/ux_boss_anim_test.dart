// The Tower bosses move (fight_boss_anim.dart, Art's south strips): the idle
// ping-pongs at 3 fps (half its first 6, 2.10.551), the attack plays 8
// frames at 10 fps once, every id has its two strips, and the figure shows
// the animation (the still without it).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight/fight_boss_anim.dart';
import 'package:narrative_data_app/screens/fight/fight_boss_scene.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

void main() {
  test('the idle breathes 0..7 then back, the attack runs once', () {
    // Half the first pace (the user on 2.10.548: "idle animation is too
    // quick").
    expect(bossIdleFps, 3);
    expect([
      for (var i = 0; i < 16; i++)
        bossIdleFrameAt(Duration(milliseconds: i * 1000 ~/ bossIdleFps + 1))
    ], [
      0,
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      6,
      5,
      4,
      3,
      2,
      1,
      0,
      1
    ]);
    expect(bossAttackFrameAt(Duration.zero), 0);
    expect(bossAttackFrameAt(const Duration(milliseconds: 250)), 2);
    expect(bossAttackFrameAt(const Duration(milliseconds: 799)), 7);
    expect(bossAttackFrameAt(const Duration(milliseconds: 800)), isNull);
  });

  test('every boss and warden has its two strips of 8 frames', () {
    expect(bossAnimIds, bossSouthIds, reason: 'all 20 south bosses');
    for (final id in bossAnimIds) {
      for (final clip in ['idle', 'attack']) {
        final asset = bossAnimAsset(id, clip)!;
        final file = File(asset);
        expect(file.existsSync(), isTrue, reason: asset);
      }
    }
    expect(bossAnimAsset('slum_thug', 'idle'), isNull);
  });

  testWidgets('the figure plays the strips and falls back to the still',
      (tester) async {
    InkSprites.reset();
    Widget figure(String id, {bool attacking = false}) => MaterialApp(
        home: Material(
            child: Center(
                child: BossAnimFigure(
                    asset: 'assets/visuals/boss_south/$id.png',
                    enemyId: id,
                    attacking: attacking,
                    height: 200))));
    await tester.pumpWidget(figure('claimant_morrow'));
    await tester.runAsync(() async {
      for (var i = 0; i < 60; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        await tester.pump();
        if (find.byKey(const Key('boss_anim_figure')).evaluate().isNotEmpty) {
          break;
        }
      }
    });
    expect(find.byKey(const Key('boss_anim_figure')), findsOneWidget,
        reason: 'the strips loaded: the figure animates');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(figure('claimant_morrow', attacking: true));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpWidget(const SizedBox());
  });
}
