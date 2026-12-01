// QA guard (B3 of docs/qa/tower-round-qa.md): every widget key the Tower's
// screens carry (`Key('tower_...')`) is named by at least one test, so a
// screen that no longer builds, or a key that was renamed, shows as a test
// that fails and not as a line the player stopped seeing. The keys no test
// names yet are pinned below (the list only shrinks: write a test that finds
// a key, then delete its line); a NEW key with no test fails the day it lands.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keys (or the stems of keys built with `$`) the Tower's screens carry that
/// no test names yet.
const _unreferenced = <String>{
  'tower_aim_splash',
  'tower_banish_no',
  'tower_bm_nudges',
  'tower_check_modal',
  'tower_door_pick_',
  'tower_door_pick_none',
  'tower_end_back',
  'tower_end_coins_lost',
  'tower_end_earned',
  'tower_end_fight_left',
  'tower_end_heat_ash',
  'tower_end_heat_opened',
  'tower_end_line',
  'tower_end_next_perk',
  'tower_event_revisit',
  'tower_event_shortcut_won',
  'tower_event_vignette_',
  'tower_face_strip',
  'tower_foe_',
  'tower_health',
  'tower_hero_figure',
  'tower_ladder_bands',
  'tower_ladder_number',
  'tower_ladder_ward_',
  'tower_merchant_half_price',
  'tower_oath_moment_',
  'tower_parley_forgo',
  'tower_standing_toast',
  'tower_unlock_',
};

void main() {
  test('every tower_* key of the screens is named by a test', () {
    final keys = <String>{};
    final pattern = RegExp(r"Key\('(tower_[a-z0-9_]*)");
    for (final f in Directory('lib/screens')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      for (final m in pattern.allMatches(f.readAsStringSync())) {
        keys.add(m.group(1)!);
      }
    }
    final tests = [
      for (final f in Directory('test')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) =>
              f.path.endsWith('.dart') &&
              !f.path.endsWith('qa_tower_keys_test.dart')))
        f.readAsStringSync()
    ].join('\n');
    expect(keys.length, greaterThan(100), reason: 'the scan found no keys');
    final missing = {
      for (final k in keys)
        if (!tests.contains(k)) k
    };
    expect(missing.difference(_unreferenced), isEmpty,
        reason: 'a new tower_* key no test names: write one that finds it');
    expect(_unreferenced.difference(missing), isEmpty,
        reason: 'a key is named by a test now: delete its line from '
            '_unreferenced');
  });
}
