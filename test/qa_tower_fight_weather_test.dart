// QA guard (user feedback, v2.10.56 screenshot): in a Tower fight the fog was
// drawn as hard-edged grey slabs across the board, the dice and the Roll Dice
// button, and the dust tinted the whole screen. A weather layer may fall over a
// fight, but it must not wash it:
//
//  - the bottom action bar (the spell chips, Roll Dice) is the player's
//    controls: the weather changes at most a few of its pixels, and slightly;
//  - no row of the screen is covered edge to edge by the weather (a slab or a
//    tint has a hard top and bottom edge and a whole width; motes, veils and
//    rain do not);
//  - the weather as a whole changes only a small part of the screen.
//
// The same fight (same seed, same pumps) is drawn once in a clear sky and once
// in each weather; the weather is what differs between the two pictures.
// Before the fix (v2.10.56) fog covered 53% of the action bar with a 73-row
// slab and dust 93% with a 134-row one; the fix measures 0% / 9 rows and
// 1.2% / 5 rows.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart' show FightStage;
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;
import 'package:narrative_data_app/screens/tower/tower_sky.dart';
import 'package:narrative_data_app/widgets/fight_plates.dart'
    show FightPlateOverride;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart' show usePhone;

const _w = 412, _h = 860;
final _key = GlobalKey();

/// The fight on 412 x 860 under [sky], as raw RGBA, and the rect of the
/// bottom action bar (from the top of the first control to the screen's end).
Future<(Uint8List, Rect)> _fight(WidgetTester t, TowerSky sky) async {
  towerSkyOverride = sky;
  addTearDown(() => towerSkyOverride = null);
  await t.runAsync(loadAppFonts);
  mockTts();
  SharedPreferences.setMockInitialValues({'app_language': 'en'});
  usePhone(t, const Size(412, 860));
  await t.pumpWidget(RepaintBoundary(
      key: _key,
      child: ProviderScope(
          overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
          child: const MyApp())));
  Future<void> settle([int n = 8]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  await settle();
  final container =
      ProviderScope.containerOf(t.element(find.byType(MaterialApp)));
  await t.runAsync(() => container
      .read(playerSessionProvider.notifier)
      .loadSession(PlayerSession.fromJson({
        'raceId': 'human',
        'professionId': 'warrior',
        'ownedDiceIds': ['starter_die'],
        'equippedDiceId': 'starter_die',
        'maxHealth': 400,
        'currentHealth': 400,
      })));
  final enemy = {
    ...jsonDecode(File('assets/gamedata/enemies.json').readAsStringSync())[
        'slum_thug'] as Map<String, dynamic>,
    'maxHealth': 900,
  };
  final navigator = t.state<NavigatorState>(find.byType(Navigator).first);
  navigator.push(MaterialPageRoute<bool>(
      builder: (_) => TowerNight(
          floor: 5,
          frames: false,
          sky: true,
          drift: false,
          child: FightPlateOverride(
              asset: 'assets/visuals/tower_ink/tower_ward5.png',
              boardStage: FightStage.hall,
              floor: 5,
              child: FightScreen(
                  enemyId: 'slum_thug',
                  enemy: enemy,
                  modifiers: const EncounterModifiers(
                      tower: true,
                      forcedStage: FightStage.hall,
                      forcedGoal: FightGoal.slay))))));
  await settle();
  await t.tap(find.text('Enter Battle'));
  for (var i = 0; i < 12; i++) {
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump(const Duration(milliseconds: 100));
  }
  for (var i = 0; i < 30; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  // The bottom action bar: from the top of the Roll Dice button to the end.
  final roll = t.getRect(find.textContaining('Roll').first);
  final bar = Rect.fromLTRB(0, roll.top - 8, _w.toDouble(), _h.toDouble());
  late Uint8List px;
  await t.runAsync(() async {
    final b = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await b.toImage();
    px = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!
        .buffer
        .asUint8List();
  });
  return (px, bar);
}

int _diff(Uint8List a, Uint8List b, int x, int y) {
  final i = (y * _w + x) * 4;
  return max((a[i] - b[i]).abs(),
      max((a[i + 1] - b[i + 1]).abs(), (a[i + 2] - b[i + 2]).abs()));
}

/// What the weather did to the picture, against the clear one.
class _Effect {
  _Effect(this.screen, this.bar, this.barMax, this.slab);
  final double screen; // share of pixels changed by more than 24 of 255
  final double bar; // the same inside the action bar
  final int barMax; // the largest change inside the bar
  // The tallest slab: rows in a row where more than half of the width is one
  // unbroken run changed by more than 40 (a motes' dash is 60 px, a veil
  // changes a dark picture by 20 or so, a panel's frame is a few rows high).
  final int slab;
  @override
  String toString() =>
      'screen ${(screen * 100).toStringAsFixed(1)}%, bar ${(bar * 100).toStringAsFixed(1)}% (max $barMax), tallest slab $slab rows';
}

_Effect _effect(Uint8List clear, Uint8List sky, Rect bar) {
  var changed = 0, inBar = 0, barPixels = 0, barMax = 0;
  var slab = 0, tall = 0;
  for (var y = 0; y < _h; y++) {
    var run = 0, longest = 0;
    for (var x = 0; x < _w; x++) {
      final d = _diff(clear, sky, x, y);
      if (d > 24) changed++;
      run = d > 40 ? run + 1 : 0;
      longest = max(longest, run);
      if (y >= bar.top) {
        barPixels++;
        if (d > 24) inBar++;
        if (d > barMax) barMax = d;
      }
    }
    tall = longest > _w / 2 ? tall + 1 : 0;
    slab = max(slab, tall);
  }
  return _Effect(changed / (_w * _h), inBar / barPixels, barMax, slab);
}

void main() {
  testWidgets('the weather never washes a Tower fight or its controls',
      (t) async {
    final (clear, bar) = await _fight(t, const TowerSky(WeatherKind.clear));
    // Reproducibility is what makes the weather's difference its own.
    await _leave(t);
    final (again, _) = await _fight(t, const TowerSky(WeatherKind.clear));
    final noise = _effect(clear, again, bar);
    expect(noise.screen, lessThan(0.001), reason: 'clear twice: $noise');

    final failures = <String>[];
    for (final (name, sky) in [
      ('fog', const TowerSky(WeatherKind.fog, fall: 1)),
      ('dust', const TowerSky(WeatherKind.dust, fall: 1)),
      ('ash', const TowerSky(WeatherKind.ash, fall: 1)),
    ]) {
      await _leave(t);
      final (px, _) = await _fight(t, sky);
      final e = _effect(clear, px, bar);
      // ignore: avoid_print
      print('$name: $e');
      if (e.bar > 0.05) failures.add('$name covers the action bar: $e');
      if (e.slab > 20) failures.add('$name draws a slab over the board: $e');
      if (e.screen > 0.30) failures.add('$name washes the screen: $e');
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });
}

/// Takes the fight away (and its screens) before the next one is built.
Future<void> _leave(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(milliseconds: 100));
}
