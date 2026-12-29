// QA guard (25 December 2026): everyone in a Tower fight is PAINTED, not only
// given a place. Pictures of the page showed fights with no hero and a foe
// missing, their boxes in order. Here one app goes from fight to fight as a
// player does, and each figure's own pixels are looked for on the page.
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/pump.dart';

const _all = bool.fromEnvironment('QA_PAINTED_ALL');
const _small = (Size(360, 640), (24.0, 48.0));
const _user = (Size(384, 832), (41.0, 48.0));
const _callings = ['warrior', 'mage', 'rogue', 'cleric', 'ranger'];
const _one = ['harbor_rat'];
const _three = ['street_bandit', 'harbor_rat', 'demon_imp'];

/// Who fights, whom, under which sky, on which phone, one after the other.
final _fights = [
  if (_all)
    for (final phone in [_small, _user])
      for (final sky in [WeatherKind.clear, WeatherKind.fog])
        for (final foes in [_one, _three])
          for (final calling in _callings) (calling, foes, sky, phone)
  else ...[
    ('warrior', _one, WeatherKind.clear, _small),
    ('mage', _three, WeatherKind.fog, _user),
    ('rogue', _three, WeatherKind.clear, _small),
    ('cleric', _one, WeatherKind.fog, _user),
    ('ranger', _three, WeatherKind.fog, _small),
    // The first hero again: their picture is kept by now.
    ('warrior', _three, WeatherKind.clear, _user),
  ],
];

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  Finder figure(String key) => find.descendant(
      of: keyed((k) => k == key),
      matching: find.byWidgetPredicate((w) =>
          w is CustomPaint &&
          // The hero who breathes has his own painter (2.10.558).
          const {'_SceneFigurePainter', '_BreathPainter'}
              .contains('${w.painter.runtimeType}')));

  /// How much the page looks like [key]'s own picture where it stands: 1 the
  /// very same, 0 nothing of it; null, no picture is there to paint.
  Future<double?> likeness(Scene scene, String key) async {
    final tester = scene.tester;
    final at = figure(key);
    if (at.evaluate().isEmpty) return null;
    final rect = tester.getRect(at.first);
    final painter = tester.widget<CustomPaint>(at.first).painter as dynamic;
    final dynamic frame = '${painter.runtimeType}' == '_BreathPainter'
        ? painter.still
        : painter.frame;
    final sprite = frame.image as ui.Image;
    final box = frame.box as Rect;
    return tester.runAsync(() async {
      final page = await (scene.boundary.currentContext!.findRenderObject()!
              as RenderRepaintBoundary)
          .toImage();
      final got = (await page.toByteData())!,
          own = (await sprite.toByteData())!;
      double lum(ByteData d, int width, int x, int y) {
        final o = (y * width + x) * 4;
        return .3 * d.getUint8(o) +
            .59 * d.getUint8(o + 1) +
            .11 * d.getUint8(o + 2);
      }

      final a = <double>[], b = <double>[];
      for (var y = 0; y < box.height; y++) {
        for (var x = 0; x < box.width; x++) {
          final sx = box.left.round() + x, sy = box.top.round() + y;
          if (own.getUint8((sy * sprite.width + sx) * 4 + 3) < 200) continue;
          final px = (rect.left + (x + .5) * rect.width / box.width).floor();
          final py = (rect.top + (y + .5) * rect.height / box.height).floor();
          if (px < 0 || py < 0 || px >= page.width || py >= page.height) {
            continue;
          }
          a.add(lum(own, sprite.width, sx, sy));
          b.add(lum(got, page.width, px, py));
        }
      }
      page.dispose();
      final ma = a.reduce((x, y) => x + y) / a.length;
      final mb = b.reduce((x, y) => x + y) / b.length;
      var ab = 0.0, aa = 0.0, bb = 0.0;
      for (var i = 0; i < a.length; i++) {
        ab += (a[i] - ma) * (b[i] - mb);
        aa += (a[i] - ma) * (a[i] - ma);
        bb += (b[i] - mb) * (b[i] - mb);
      }
      return bb == 0 ? 0.0 : ab / sqrt(aa * bb);
    });
  }

  testWidgets('from fight to fight, every figure is painted', (tester) async {
    final wrong = <String>[];
    Scene? scene;
    for (final (i, (calling, foes, sky, (screen, bars))) in _fights.indexed) {
      const health = {'maxHealth': 90, 'currentHealth': 90};
      final still = Still('painted', (_) async {},
          calling: calling,
          sky: sky,
          faces: [attack()],
          foes: [for (final id in foes) (id, foe(id, health: 90))],
          session: health);
      final keys = [
        'simple_hero',
        for (final (j, _) in foes.indexed) 'simple_foe_enemy_$j',
      ];
      final blank = {for (final k in keys) k: 0};
      if (scene == null) {
        scene = await openStill(tester, still, AppLanguage.fr, '',
            size: screen, bars: bars);
      } else {
        // The last fight left, the next one entered, the app never closed.
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .popUntil((r) => r.isFirst);
        await scene.tick(20);
        usePhone(tester, screen, bars: bars);
        await scene.tick(4);
        await pushStill(scene, still, onFrame: () {
          for (final k in keys) {
            if (keyed((x) => x == k).evaluate().isNotEmpty &&
                figure(k).evaluate().isEmpty) {
              blank[k] = blank[k]! + 1;
            }
          }
        });
      }
      final where = 'fight ${i + 1} ($calling, ${foes.length} foes, '
          '${sky.name}, ${screen.width.round()}x${screen.height.round()})';
      final said = <String>[];
      for (final k in keys) {
        final like = await likeness(scene, k);
        said.add('$k ${like?.toStringAsFixed(2)} blank ${blank[k]}');
        if (like == null) {
          wrong.add('$where: $k has a place and no picture');
        } else if (like < .8) {
          wrong.add('$where: $k is not seen on the page '
              '(${like.toStringAsFixed(2)} of 1)');
        }
      }
      if (_all) debugPrint('PAINTED $where: ${said.join(', ')}');
    }
    expect(wrong, isEmpty, reason: wrong.join('\n'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }, timeout: const Timeout(Duration(minutes: 8)));
}
