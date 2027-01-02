// The Tower's brutalist plates of its 30 floors (2.10.566, the user's yes of
// 1 January 2027): the Roots 1-4 and the Wells 6-9, crushing on odd floors
// and immense on even ones, the zone's bonfire room on the floor page; the
// wardens and bosses keep their plates under the zone's tone; every
// plate drawn with its floor where the page's figures stand.
import 'dart:io';

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart'
    show inkBoneLight;
import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';
import 'package:narrative_data_app/theme/palette.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show farFloorOf, simpleFightPage, simpleFightPlate;
import 'package:narrative_data_app/widgets/fight_plates.dart';
import 'package:narrative_data_app/widgets/tower_brutal_plates.dart';

void main() {
  test('each floor has its plate; the wardens and bosses keep theirs', () {
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    String? fight(int f) => simpleFightPlate(floor: f, descent: false);
    expect(fight(1), '$towerBrutalDir/roots_crushing.png');
    expect(fight(2), '$towerBrutalDir/roots_vast.png');
    expect(fight(3), fight(1));
    expect(fight(6), '$towerBrutalDir/wells_vast.png');
    expect(fight(7), '$towerBrutalDir/wells_crushing.png');
    // A guardian's floor stands in its own zone's immense hall (2 Jan 2027).
    expect(fight(5), '$towerBrutalDir/roots_vast.png');
    expect(fight(15), '$towerBrutalDir/galleries_vast.png');
    expect(fight(25), '$towerBrutalDir/outerwall_vast.png');
    expect(fight(10), isNull);
    expect(fight(11), '$towerBrutalDir/galleries_crushing.png');
    expect(fight(16), '$towerBrutalDir/shaft_vast.png');
    expect(fight(29), '$towerBrutalDir/crown_crushing.png');
    for (final f in [20, 30]) {
      expect(fight(f), isNot(startsWith(towerBrutalDir)), reason: '$f');
    }
    expect(simpleFightPlate(floor: 2, descent: true),
        isNot(startsWith(towerBrutalDir)));
    expect(towerBrutalRoom(4), '$towerBrutalDir/roots_bonfire.png');
    expect(towerBrutalRoom(9), '$towerBrutalDir/wells_bonfire.png');
    expect(towerBrutalRoom(27), '$towerBrutalDir/crown_bonfire.png');
    expect(towerBrutalRoom(5), '$towerBrutalDir/roots_bonfire.png');
    expect(towerBrutalRoom(15), '$towerBrutalDir/galleries_bonfire.png');
    expect(towerBrutalRoom(25), '$towerBrutalDir/outerwall_bonfire.png');
    expect(towerIsWardenFloor(5) && towerIsWardenFloor(15), isTrue);
    for (final f in [10, 20, 30, 31]) {
      expect(towerBrutalRoom(f), isNull, reason: '$f');
    }
    expect(towerBrutalTone(5), isNotNull);
    expect(towerBrutalTone(10), isNotNull);
    for (final f in [15, 20, 25, 30]) {
      expect(towerBrutalTone(f), isNotNull, reason: '$f');
    }
    expect(towerBrutalTone(31), isNull);
  });

  test('every plate is there, with its floor row, inside the picture', () {
    for (final f in [
      for (var f = 1; f <= 30; f++)
        if (f % 5 != 0) f
    ]) {
      for (final asset in [
        simpleFightPlateOf(f),
        towerBrutalRoom(f)!,
      ]) {
        expect(File(asset).existsSync(), isTrue, reason: asset);
        final plate = brutalPlateOf(asset)!;
        expect(plate.row, inExclusiveRange(plate.rows ~/ 2, plate.rows),
            reason: asset);
      }
      // The foes keep the stand of Art's page plates (anchor B).
      expect(farFloorOf(simpleFightPlateOf(f)).y, closeTo(178 / 320, 1e-9));
    }
    expect(brutalPlateOf('assets/visuals/tower_plates/gen_t1.png'), isNull);
  });

  test('the switch off gives every floor its old plates back', () {
    towerBrutalPlatesOn = false;
    addTearDown(() => towerBrutalPlatesOn = true);
    expect(towerBrutalFightPlate(1), isNull);
    expect(towerBrutalRoom(1), isNull);
    expect(towerBrutalTone(5), isNull);
  });

  testWidgets('the decoded plates are let go past a few', (t) async {
    final assets = [
      for (final f in [1, 2, 6, 7]) simpleFightPlateOf(f),
      '$towerBrutalDir/roots_bonfire.png',
      '$towerBrutalDir/wells_bonfire.png',
    ];
    for (final a in assets) {
      FightPlateImages.of(a);
      await t.runAsync(() async {
        for (var i = 0; i < 50 && FightPlateImages.of(a) == null; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
    }
    expect(FightPlateImages.kept.length, FightPlateImages.keep);
    // The last ones asked for are the ones kept.
    expect(FightPlateImages.kept.last, assets.last);
    expect(FightPlateImages.kept, isNot(contains(assets.first)));
  });

  // QA's read of 2.10.566: the floor page's small grey words over the rooms'
  // upper walls. Behind them the room lies under its veil and the text veil;
  // the lightest point there keeps 4.5 : 1 with the grey, on every room and
  // phone.
  testWidgets('the small words read at 4.5 : 1 over every room\'s top band',
      (t) async {
    double lin(int c) {
      final v = c / 255;
      return v <= .04045 ? v / 12.92 : pow((v + .055) / 1.055, 2.4).toDouble();
    }

    double lum(int r, int g, int b) =>
        .2126 * lin(r) + .7152 * lin(g) + .0722 * lin(b);
    int ch(Color c, int shift) => (c.toARGB32() >> shift) & 0xFF;
    final grey =
        lum(ch(inkBoneLight, 16), ch(inkBoneLight, 8), ch(inkBoneLight, 0));
    const page = Palette.night8;
    final worst = <String>[];
    for (final zone in [
      'roots',
      'wells',
      'galleries',
      'shaft',
      'outerwall',
      'crown'
    ]) {
      final asset = '$towerBrutalDir/${zone}_bonfire.png';
      final plate = brutalPlateOf(asset)!;
      final pixels = await t.runAsync(() async {
        final codec =
            await ui.instantiateImageCodec(File(asset).readAsBytesSync());
        final image = (await codec.getNextFrame()).image;
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        return (data!, image.width, image.height);
      });
      final (data, w, h) = pixels!;
      // The floor 1, 11, 21, ... of its zone: the page's ground line is the
      // same for every floor of a zone.
      final floor = {
        'roots': 1,
        'wells': 6,
        'galleries': 11,
        'shaft': 16,
        'outerwall': 21,
        'crown': 26
      }[zone]!;
      for (final box in const [
        Size(360, 640),
        Size(384, 832),
        Size(430, 932)
      ]) {
        final s = box.width / 360;
        final top = towerRoomTopOf(box, floor, plate);
        var light = 0.0;
        for (var y = 0.0; y < towerRoomTextVeilFull * box.height; y += 2) {
          final row = ((y - top) / s).floor();
          if (row < 0 || row >= h) continue;
          final a = towerRoomTextVeilAt(y / box.height);
          final keep = (1 - towerRoomVeil) * (1 - a);
          for (var x = 0; x < w; x++) {
            final i = (row * w + x) * 4;
            int mix(int c, int shift) => (data.getUint8(i +
                            (shift == 16
                                ? 0
                                : shift == 8
                                    ? 1
                                    : 2)) *
                        keep +
                    ch(page, shift) * (1 - keep))
                .round();
            light = max(light, lum(mix(0, 16), mix(0, 8), mix(0, 0)));
          }
        }
        final ratio = (grey + .05) / (light + .05);
        if (ratio < 4.5) {
          worst.add(
              '$zone at ${box.width.toInt()}: ${ratio.toStringAsFixed(2)}');
        }
      }
    }
    expect(worst, isEmpty);
  });
}

String simpleFightPlateOf(int floor) => towerBrutalFightPlate(floor)!;
