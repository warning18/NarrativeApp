// The arrival panel at a Green Descent's gate (#1778) names the depth and the
// Descent's own guardian, never the Tower floor the depth fights as.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun at(int depth) {
    final run = descentStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final map = descentMapOfRun(run);
    final path = [map.entry.id];
    while (path.length < depth) {
      path.add(map.nextOf(path.last).first.id);
    }
    return run.copyWith(floor: depth, path: path);
  }

  test('a gate names its depth and its own words', () {
    for (final depth in [6, 12, 18, 24]) {
      final gate = towerFloorEffectsOf(at(depth), data).first;
      expect(gate.args['n'], '$depth', reason: 'depth $depth');
      expect(gate.nameKey, startsWith('descent_floor_'), reason: '$depth');
      expect(gate.lineKey, startsWith('descent_'), reason: '$depth');
      for (final lang in AppLanguage.values) {
        expect(
          trFor(lang, gate.lineKey),
          isNot(gate.lineKey),
          reason: '$depth ${lang.name}: a line, not its key',
        );
      }
    }
  });
}
