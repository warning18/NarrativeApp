// The hero on the Tower's bonfire stage is never a shadow alone (user bug,
// 18 December: "Floor 2 cleared", the hero gone, its contact shadow still
// there). The stage (tower_bonfire.dart) paints the shadow whenever it paints,
// and the hero only when its sheet loaded: a missing or empty sheet leaves a
// shadow with nobody in it. Found by QA: the five human heroes have no
// heroes/anim/<race>_<calling>_walk_east.png, so the walk in and the walk off
// showed the shadow alone.
//
// 1. every race x calling has the files the stage draws (sit, walk);
// 2. the stage, pumped through its whole cycle (the walk in, the sitting
//    down, the bob, the fight starting and the walk off), paints the hero
//    image (a second drawImageRect after the fire's) at every step once he
//    has first appeared, for a human warrior (the user's hero). One hero a
//    file: the stage caches its sheets in a static map, and a second stage
//    in one process did not paint in the test, so the other races are
//    covered by 1.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';

List<String> _ids(String file, String key) {
  final j = jsonDecode(File('assets/gamedata/$file').readAsStringSync());
  final m = j is Map && j[key] != null ? j[key] : j;
  return m is Map
      ? m.keys.cast<String>().toList()
      : [for (final e in m as List) (e as Map)['id'] as String];
}

Future<void> _real(WidgetTester tester, [int ms = 80]) async {
  await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  test('every hero has its sitting and its walking sheet for the bonfire', () {
    final missing = <String>[];
    for (final race in _ids('races.json', 'races')) {
      for (final calling in _ids('professions.json', 'professions')) {
        for (final f in [
          'assets/visuals/tower_bonfire/${race}_${calling}_sit_east.png',
          'assets/visuals/heroes/anim/${race}_${calling}_walk_east.png',
        ]) {
          if (!File(f).existsSync()) missing.add(f);
        }
      }
    }
    expect(missing, isEmpty,
        reason: 'the stage draws the hero\'s shadow without a hero while '
            'these are missing');
  });

  for (final (race, calling) in [('human', 'warrior')]) {
    testWidgets('the stage never paints a shadow alone ($race $calling)',
        (tester) async {
      Widget stage(bool leaving) => MaterialApp(
          home: SizedBox(
              width: 412,
              height: 860,
              child: TowerBonfireStage(
                  band: 1,
                  raceId: race,
                  professionId: calling,
                  leaving: leaving)));
      await tester.pumpWidget(stage(false));

      RenderObject paintBox() =>
          tester.renderObject(find.byKey(const Key('tower_bonfire')));
      // The fire first (one image), then the hero (a second).
      bool fireDrawn() =>
          ((paints..drawImageRect()) as Matcher).matches(paintBox(), {});
      bool heroDrawn() => ((paints
            ..drawImageRect()
            ..drawImageRect()) as Matcher)
          .matches(paintBox(), {});

      // The sheets load from the bundle: wait up to 6 s for the fire.
      for (var i = 0; i < 75 && !fireDrawn(); i++) {
        await _real(tester);
      }
      expect(fireDrawn(), isTrue, reason: 'the fire never loaded');

      // The hero's sheets load a little after the fire's: a step before his
      // first appearance is loading, any step after it without him is a
      // shadow alone.
      final lost = <String>[];
      var seen = false;
      void sample(String phase) {
        if (heroDrawn()) {
          seen = true;
        } else if (seen) {
          lost.add(phase);
        }
      }

      // The walk in, the sitting down and the bob (about 6 s of the real clock).
      for (var i = 0; i < 75; i++) {
        await _real(tester);
        sample('arriving/sitting step $i');
      }
      // The fight starts: he stands and walks off to the right.
      await tester.pumpWidget(stage(true));
      for (var i = 0; i < 50; i++) {
        await _real(tester);
        sample('leaving step $i');
      }
      expect(seen, isTrue, reason: 'the hero was never painted');
      expect(lost, isEmpty,
          reason: 'the shadow was painted with no hero at: '
              '${lost.take(6).join(', ')}'
              '${lost.length > 6 ? ' ... (${lost.length} steps)' : ''}');
    });
  }
}
