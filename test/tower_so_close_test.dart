// The "so close" line's facts (v2.10.437, UX-3's picture study): each foe's
// health left and max health as the fight ended, and the hero's biggest
// single blow, from FightRecap into the saved TowerKiller.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/fight_recap.dart';
import 'package:narrative_data_app/data/tower/tower_recap.dart';

void main() {
  test('the recorder keeps the biggest blow and the foes at the end', () {
    final r = FightRecapRecorder()
      ..heroBlow(4)
      ..heroBlow(11)
      ..heroBlow(7)
      ..foesAtEnd([0, 6, 0], [20, 30, 15]);
    final recap = r.build();
    expect(recap.biggestBlow, 11);
    expect(recap.foeHealthLeft, [0, 6, 0]);
    expect(recap.foeMaxHealth, [20, 30, 15]);
    expect(recap.foesStanding, 1);
    // Nothing seen: empty, 0.
    final none = FightRecapRecorder().build();
    expect(none.foeHealthLeft, isEmpty);
    expect(none.biggestBlow, 0);
    expect(none.foesStanding, 0);
  });

  test('the killer saves them; a killer saved before reads empty', () {
    const k = TowerKiller(
        floor: 10,
        foeId: 'inquisition_legate',
        cause: TowerDeathCause.plain,
        foeHealthLeft: [6],
        foeMaxHealth: [120],
        biggestBlow: 14);
    final back = TowerKiller.fromJson(k.toJson())!;
    expect(back.foeHealthLeft, [6]);
    expect(back.foeMaxHealth, [120]);
    expect(back.biggestBlow, 14);
    expect(back.foesStanding, 1);
    final old = k.toJson()
      ..remove('foeHealth')
      ..remove('foeMax')
      ..remove('biggestBlow');
    final read = TowerKiller.fromJson(old)!;
    expect(read.foeHealthLeft, isEmpty);
    expect(read.biggestBlow, 0);
  });
}
