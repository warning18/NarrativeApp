// The floor page's words over the brutalist rooms (QA's read of 2.10.566 and
// the manager's notes): measured behind the real words, on the real page, one
// floor of each zone, the calm floor and a won floor's choice. Behind each
// word the room's lightest pixel, under the room's veil and the top band's,
// keeps 4.5 : 1 with the word's own colour.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_inventory.dart'
    show towerInventoryHintKey;
import 'package:narrative_data_app/theme/palette.dart';
import 'package:narrative_data_app/widgets/tower_brutal_plates.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

/// Pictures for the manager, when asked (--dart-define=ROOM_SHOTS=dir).
const _shots = String.fromEnvironment('ROOM_SHOTS');

double _lin(int c) {
  final v = c / 255;
  return v <= .04045 ? v / 12.92 : pow((v + .055) / 1.055, 2.4).toDouble();
}

double _lum(int r, int g, int b) =>
    .2126 * _lin(r) + .7152 * _lin(g) + .0722 * _lin(b);

int _ch(Color c, int shift) => (c.toARGB32() >> shift) & 0xFF;

double _lumOf(Color c) => _lum(_ch(c, 16), _ch(c, 8), _ch(c, 0));

void main() {
  setUpAll(loadAppFonts);
  // The words stand on the floor's own page (a floor with something on
  // offer, a won floor's choice); the room lies behind it as behind the fire.
  setUp(() => towerBonfireOn = false);
  _fireView();

  for (final floor in [1, 6, 11, 16, 21, 26]) {
    for (final won in [false, true]) {
      testWidgets('floor $floor ${won ? 'won' : 'calm'}: the words read',
          (tester) async {
        rootBundle.clear();
        InkSprites.reset();
        final base = climb152(3, rules: 39, events: 0).copyWith(floor: floor);
        var run = base.copyWith(
            health: (towerHeroOf(base, data152).maxHealth * .8).round());
        if (won) {
          run = towerAfterFight(run, data152,
              won: true, healthLeft: run.health ~/ 2);
        }
        final dir = _shots.isEmpty
            ? '/tmp/ux_tower_room_text'
            : '$_shots/f${floor.toString().padLeft(2, '0')}_${won ? 'won' : 'calm'}';
        Directory('$dir/fr').createSync(recursive: true);
        final rig = Rig152(tester, dir, AppLanguage.fr);
        await rig.boot({
          ...runPrefs152(run),
          // The guide's one-time tip would lie over the words.
          towerInventoryHintKey: true,
        }, size: const Size(384, 832));
        await rig.openTower();
        await rig.settle(30);
        if (_shots.isNotEmpty) await rig.shot('page', audit: false);

        // The room, where it lies, and the box the veils cover.
        final plateFinder = find.byKey(const Key('tower_backdrop'));
        final image = tester.widget<Image>(plateFinder).image as AssetImage;
        final plateRect = tester.getRect(plateFinder);
        final box =
            tester.getRect(find.byKey(const Key('tower_room_text_veil')));
        final (data, w, h) = (await tester.runAsync(() async {
          final codec = await ui
              .instantiateImageCodec(File(image.assetName).readAsBytesSync());
          final frame = (await codec.getNextFrame()).image;
          final bytes =
              await frame.toByteData(format: ui.ImageByteFormat.rawRgba);
          return (bytes!, frame.width, frame.height);
        }))!;
        expect(brutalPlateOf(image.assetName), isNotNull);

        // The words on the page: the band, the title, the floor's name, a
        // won floor's choice.
        final words = <(String, Finder, Color)>[
          if (!won) ...[
            (
              'band',
              find.text(
                  trFor(AppLanguage.fr, 'tower_band_${(floor - 1) ~/ 10 + 1}')
                      .toUpperCase()),
              inkBoneLight
            ),
            ('title', find.byKey(const Key('tower_floor_label')), inkPaper),
            (
              'name',
              find.text(trFor(AppLanguage.fr, 'tower_floor_$floor')),
              inkBoneLight
            ),
          ] else ...[
            (
              'cleared',
              find.text(trFor(AppLanguage.fr, 'tower_cleared')
                  .replaceAll('{n}', '$floor')),
              inkPaper
            ),
            (
              'choice',
              find.byKey(const Key('tower_choose_line')),
              inkBoneLight
            ),
          ],
        ];
        final backed = <String>{};
        // The headings of the floor's lists ("SERMENTS", "ADVERSAIRES"), in
        // the same bone as the other small words.
        for (final k in ['tower_oaths_heading', 'tower_foes_heading']) {
          final f = find.descendant(
              of: find.byKey(Key(k)), matching: find.byType(Text));
          if (f.evaluate().isEmpty) continue;
          expect(tester.widget<Text>(f).style?.color, inkBoneLight,
              reason: '$k is not in bone');
          words.add((k, f, inkBoneLight));
          backed.add(k);
        }
        final low = <String>[];
        var measured = 0;
        for (final (name, finder, colour) in words) {
          if (finder.evaluate().isEmpty) continue;
          measured++;
          final r = tester.getRect(finder.first);
          final light = _lightest(data, w, h, plateRect, box, r,
              backing: backed.contains(name) ? towerHeadingBacking : 0);
          final ratio = (_lumOf(colour) + .05) / (light + .05);
          if (ratio < 4.5) low.add('$name ${ratio.toStringAsFixed(2)}');
        }
        // (An oath offered after a win stands on its own card: no word on
        // the room.)
        if (!won) expect(measured, greaterThan(0), reason: 'no word found');
        expect(low, isEmpty);
      });
    }
  }
}

void _fireView() {
  // The fire's view: the fight's word and the foes' names stand on the wall
  // (pale on the Outer Wall), over a soft dark backing of their own.
  testWidgets('floor 21 by the fire: the fight line has its backing',
      (tester) async {
    towerBonfireOn = true;
    addTearDown(() => towerBonfireOn = false);
    rootBundle.clear();
    InkSprites.reset();
    final base = climb152(3, rules: 39, events: 0).copyWith(floor: 21);
    final rig = Rig152(tester, '/tmp/ux_tower_room_text', AppLanguage.fr);
    await rig.boot({
      ...runPrefs152(base),
      towerInventoryHintKey: true,
    }, size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(30);
    final backing = find.byKey(const Key('tower_foe_banner_backing'));
    expect(backing, findsOneWidget);
    expect(
        find.descendant(
            of: backing,
            matching: find.byKey(const Key('tower_foe_banner_word'))),
        findsOneWidget);
  });
}

/// The lightest luminance of the room behind [word], under the room's veil
/// and the top band's (the page's colour over both).
double _lightest(ByteData data, int w, int h, Rect plate, Rect box, Rect word,
    {double backing = 0}) {
  const page = Palette.night8;
  final s = plate.width / w;
  var light = 0.0;
  for (var y = word.top; y < word.bottom; y += 1) {
    final row = ((y - plate.top) / s).floor();
    if (row < 0 || row >= h) continue;
    final band = towerRoomTextVeilAt((y - box.top) / box.height);
    final keep = (1 - towerRoomVeil) * (1 - band);
    for (var x = word.left; x < word.right; x += 1) {
      final col = ((x - plate.left) / s).floor();
      if (col < 0 || col >= w) continue;
      final i = (row * w + col) * 4;
      // The room under its veils, then the word's own dark backing.
      int mix(int k, int shift) =>
          ((data.getUint8(i + k) * keep + _ch(page, shift) * (1 - keep)) *
                      (1 - backing) +
                  _ch(inkBlack, shift) * backing)
              .round();
      light = max(light, _lum(mix(0, 16), mix(1, 8), mix(2, 0)));
    }
  }
  return light;
}
