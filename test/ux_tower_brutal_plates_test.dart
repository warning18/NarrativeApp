// The Tower's brutalist plates of its 30 floors (2.10.566, the user's yes of
// 1 January 2027): the Roots 1-4 and the Wells 6-9, crushing on odd floors
// and immense on even ones, the zone's bonfire room on the floor page; the
// wardens and bosses keep their plates under the zone's tone; every
// plate drawn with its floor where the page's figures stand.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
    expect(fight(5), isNull);
    expect(fight(10), isNull);
    expect(fight(11), '$towerBrutalDir/galleries_crushing.png');
    expect(fight(16), '$towerBrutalDir/shaft_vast.png');
    expect(fight(29), '$towerBrutalDir/crown_crushing.png');
    for (final f in [15, 20, 25, 30]) {
      expect(fight(f), isNot(startsWith(towerBrutalDir)), reason: '$f');
    }
    expect(simpleFightPlate(floor: 2, descent: true),
        isNot(startsWith(towerBrutalDir)));
    expect(towerBrutalRoom(4), '$towerBrutalDir/roots_bonfire.png');
    expect(towerBrutalRoom(9), '$towerBrutalDir/wells_bonfire.png');
    expect(towerBrutalRoom(27), '$towerBrutalDir/crown_bonfire.png');
    for (final f in [5, 10, 15, 20, 25, 30, 31]) {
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
}

String simpleFightPlateOf(int floor) => towerBrutalFightPlate(floor)!;
