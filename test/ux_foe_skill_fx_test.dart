// The foes' own skills play painted effects (v2.10.281, Art's table of the
// foe-only skills, tool/foe_skill_map.json): every enemyOnly skill of
// skills.json has the closest existing effect, whose strips are in the bundle;
// a hero's skill keeps its own; the five boss showpieces stay on a stand-in
// until their paintings come.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/painted_fx.dart';

void main() {
  final skills = jsonDecode(
    File('assets/gamedata/skills.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final foeOnly = [
    for (final e in skills.entries)
      if ((e.value as Map)['enemyOnly'] == true) e.key,
  ];

  test('every foe-only skill is mapped, to an effect whose strips exist', () {
    // Art's table has 23: the enemy-only ones it lists, and two the foes
    // use without the flag; bind_wounds and brace are the heroes' own
    // (skillFxMap) and stay there.
    expect(foeSkillFxMap.length, 23);
    for (final id in foeSkillFxMap.keys) {
      expect(skills, contains(id), reason: id);
    }
    final strips = <String>{};
    for (final id in foeOnly) {
      final fx = paintedFxFor(id);
      expect(fx, isNotNull, reason: id);
      if (foeSkillFxMap.containsKey(id)) {
        expect(fx!.onHero, isFalse, reason: '$id plays on the hero it strikes');
      }
      strips.addAll(paintedAssetsFor(fx!));
    }
    for (final strip in strips) {
      expect(
        File('assets/visuals/pixel_fx/$strip.png').existsSync(),
        isTrue,
        reason: strip,
      );
    }
  });

  test("a hero's skill keeps its own effect; the lookup knows both", () {
    expect(paintedFxFor('basic_strike')?.effect, 'stroke_cut');
    expect(paintedFxFor('heavy_windup')?.effect, 'heavy_slash');
    expect(paintedFxFor('no_such_skill'), isNull);
    expect(paintedFxFor(null), isNull);
    for (final id in foeSkillFxMap.keys) {
      expect(skillFxMap.containsKey(id), isFalse, reason: id);
    }
  });
}
