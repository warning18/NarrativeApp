// PICTURES (UX_SHOTS=<folder>) of a season layer prototype (not wired): leaves,
// petals and flakes from Art's sprites falling over a Tower floor. Test-only.
import 'dart:convert';
import 'dart:math';
import 'dart:math' as math;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart' show FightStage;
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;
import 'package:narrative_data_app/widgets/fight_plates.dart'
    show FightPlateOverride;
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_storm.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

import 'support/fonts.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final key = GlobalKey();
  final data = towerDataFromAssets();
  String? season;
  final seasonT = ValueNotifier<double>(0);
  final seasonImgs = <String, ui.Image>{};

  Future<void> loadSprites() async {
    for (final f in Directory('/tmp/seasonspr').listSync()) {
      final n = f.uri.pathSegments.last.replaceAll('.png', '');
      if (seasonImgs.containsKey(n)) continue;
      final c = await ui.instantiateImageCodec(
          File(f.path).readAsBytesSync());
      seasonImgs[n] = (await c.getNextFrame()).image;
    }
  }

  Future<void> pumpFor(WidgetTester t, double seconds,
      [double step = 0.5]) async {
    for (var s = 0.0; s < seconds; s += step) {
      await t.pump(Duration(milliseconds: (step * 1000).round()));
    }
  }

  Future<void> boot(WidgetTester t, TowerSky sky,
      {int heat = 0, int floor = 5, bool fight = false}) async {
    towerSkyOverride = sky;
    addTearDown(() => towerSkyOverride = null);
    await t.runAsync(loadAppFonts);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('flutter_tts'), (c) async => 1);
    final run = towerStart(
            seed: 3,
            raceId: 'human',
            professionId: 'warrior',
            rules: 4,
            data: data)
        .copyWith(floor: floor, coins: 12);
    final json = jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>;
    json['heat'] = heat;
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(json),
    });
    rootBundle.clear();
    InkSprites.reset();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(412, 860);
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(ProviderScope(
        child: RepaintBoundary(
            key: key,
            child: Stack(textDirection: TextDirection.ltr, children: [
          const MaterialApp(
              debugShowCheckedModeBanner: false, home: TowerFloorScreen()),
          if (season != null)
            IgnorePointer(
                child: CustomPaint(
                    size: Size.infinite,
                    painter: _SeasonPainter(season!, seasonT, seasonImgs))),
        ]))));
    for (var i = 0; i < 8; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)));
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name, {double ratio = 1.5}) async {
    if (shots == null) return;
    await t.runAsync(() async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: ratio);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }


  Future<void> still(WidgetTester t, String name) async {
    for (final s in [8.0, 14.0]) {
      seasonT.value = s;
      await t.pump(const Duration(milliseconds: 16));
      await shot(t, '$name-${s.toInt()}');
    }
    for (var i = 0; i < 16; i++) {
      seasonT.value = 14 + i * 0.1;
      await t.pump(const Duration(milliseconds: 16));
      await shot(t, '$name-gif/${i.toString().padLeft(2, '0')}', ratio: 1);
    }
  }

  for (final s in ['none', 'autumn', 'winter', 'spring', 'summer']) {
    testWidgets('season $s', skip: shots == null, (t) async {
      await t.runAsync(loadSprites);
      season = s == 'none' ? null : s;
      addTearDown(() => season = null);
      await boot(t, const TowerSky(WeatherKind.clear), floor: 5);
      await still(t, 'season-$s');
    });
  }
}

class _SeasonPainter extends CustomPainter {
  _SeasonPainter(this.season, this.time, this.imgs) : super(repaint: time);
  final String season;
  final ValueNotifier<double> time;
  final Map<String, ui.Image> imgs;

  static const _sets = {
    'autumn': ['leaf1', 'leaf2', 'leaf3', 'a_ginkgo', 'a_elm', 'a_aspen', 'a_curled', 'a_willow'],
    'spring': ['petal', 'sakura2', 'sakura3', 'blossom', 'petal', 'sakura2', 's_fresh', 's_pair'],
    'summer': ['s_fresh', 's_pair', 's_samara', 's_fresh'],
    'winter': ['w_holly', 'w_pine'],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final r = math.Random(season.hashCode);
    final names = _sets[season]!;
    final count = switch (season) { 'autumn' => 26, 'spring' => 30, 'summer' => 9, _ => 4 };
    final paint = Paint()..filterQuality = FilterQuality.none..isAntiAlias = false;
    final w = size.width, h = size.height;
    for (var i = 0; i < count; i++) {
      final img = imgs[names[r.nextInt(names.length)]]!;
      final x0 = r.nextDouble();
      final speed = switch (season) { 'autumn' => 28.0, 'spring' => 22.0, 'summer' => 10.0, _ => 20.0 } * (0.7 + r.nextDouble() * 0.7);
      final phase = r.nextDouble();
      final sway = 14 + r.nextDouble() * 22;
      final spin = (r.nextDouble() - 0.5) * 2.2;
      final scale = r.nextDouble() < 0.5 ? 2.0 : 1.5;
      final span = h + 40;
      final up = season == 'summer' ? -1.0 : 1.0;
      var y = (t * speed * up + phase * span) % span;
      if (up < 0) y = span - y;
      y -= 20;
      final x = x0 * w + math.sin(t * 0.9 + phase * 6.28) * sway + (season == 'summer' ? t * 6 % w : 0);
      canvas.save();
      canvas.translate(x % w, y);
      canvas.rotate(season == 'summer' ? math.sin(t + phase * 6) * 0.6 : t * spin + phase * 6.28);
      canvas.scale(scale);
      final o = season == 'summer' ? 0.85 : 1.0;
      canvas.drawImage(img, Offset(-img.width / 2, -img.height / 2), paint..color = Color.fromRGBO(255, 255, 255, o));
      canvas.restore();
    }
    if (season == 'winter') {
      final p = Paint()..isAntiAlias = false;
      for (var i = 0; i < 70; i++) {
        final x0 = r.nextDouble(), phase = r.nextDouble();
        final sp = 18 + r.nextDouble() * 26;
        final y = (t * sp + phase * h) % h;
        final x = x0 * w + math.sin(t * 0.7 + phase * 6.28) * 10;
        final big = r.nextDouble() < 0.25;
        p.color = Colors.white.withValues(alpha: big ? 0.95 : 0.7);
        canvas.drawRect(Rect.fromLTWH((x / 2).floorToDouble() * 2, (y / 2).floorToDouble() * 2, big ? 3 : 2, big ? 3 : 2), p);
      }
    }
  }

  @override
  bool shouldRepaint(_SeasonPainter old) => old.season != season;
}
