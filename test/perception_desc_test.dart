// Perception's line on the Stats page names the Tower's thresholds as the
// rules hold them (towerSeeThroughFog, towerSeeThroughDark), never typed in.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

void main() {
  test("Perception's line says the fog's and the dark's thresholds", () {
    for (final language in AppLanguage.values) {
      final line = trFor(language, 'perception_desc');
      expect(line, isNot(contains('{')), reason: '$language');
      expect(line, contains('$towerSeeThroughFog'), reason: '$language');
      expect(line, contains('$towerSeeThroughDark'), reason: '$language');
    }
  });
}
