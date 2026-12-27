// Art's ten animated foe banners, the three painted boss strips and the
// painted plague hound idle (v2.10.290): every foe has a banner family and
// every family a sheet of 9 frames of 64 x 96; the boss effects name their
// strips; the hound has its sheet of 9 frames of 60.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/tower_banner_family.dart';
import 'package:narrative_data_app/widgets/foe_breath.dart';
import 'package:narrative_data_app/widgets/painted_fx.dart';

(int, int) _size(String path) {
  final b = File(path).readAsBytesSync();
  final d = ByteData.sublistView(Uint8List.fromList(b.sublist(16, 24)));
  return (d.getUint32(0), d.getUint32(4));
}

void main() {
  const families = {
    'beast', 'undead', 'outlaw', 'warden', 'cultist', //
    'construct', 'giant', 'void', 'angel', 'demon',
  };

  test('every foe stands under one of the ten banners, each a sheet of 9', () {
    final foes = jsonDecode(
      File('assets/gamedata/enemies.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final id in foes.keys) {
      expect(families, contains(towerFoeBannerFamily(id)), reason: id);
    }
    expect(towerFoeBannerFamily('no_such_foe'), 'outlaw');
    expect(towerFoeBannerFamily('plague_hound'), 'beast');
    expect(towerFoeBannerFamily('inquisition_soldier'), 'warden');
    expect(towerFoeBannerFamily('cultist_acolyte'), 'cultist');
    for (final f in families) {
      expect(
          _size('assets/visuals/tower_banners/banner_$f.png'),
          (
            576,
            96,
          ),
          reason: f);
    }
  });

  test('the boss showpieces play their painted strips', () {
    for (final (skill, strip) in [
      ('archon_eclipse', 'eclipse'),
      ('matriarch_brood_call', 'brood'),
      ('warden_bone_storm', 'bonestorm'),
    ]) {
      final fx = paintedFxFor(skill);
      expect(fx, isNotNull, reason: skill);
      expect(fx!.effect, strip);
      expect(_size('assets/visuals/pixel_fx/fx_$strip.png'), (864, 96));
    }
    expect(paintedFxFor('sovereign_unmaking')!.effect, 'void');
    expect(paintedFxFor('radiant_judgment')!.effect, 'sigil_strike');
  });

  test('only the plague hound has a painted idle, 9 frames of 60', () {
    const hound = 'assets/visuals/fighters/plague_hound_idle_west.png';
    final sheet = paintedIdleSheetOf(hound);
    expect(sheet, isNotNull);
    expect(_size(sheet!), (540, 60));
    expect(
      paintedIdleSheetOf('assets/visuals/fighters/void_hound_idle_west.png'),
      isNull,
    );
    expect(paintedIdleSheets, hasLength(1));
  });
}
