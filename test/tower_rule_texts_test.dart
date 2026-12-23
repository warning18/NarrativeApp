// The Tower's own wording of the rule texts (v2.10.431): a key of
// [towerRuleKeys] with a `<key>_tower` copy reads it while a Tower fight is
// open ([labelTower]); the story's fights keep the shared text.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

void main() {
  tearDown(() => labelTower = false);

  test('a Tower fight reads the Tower copy, the story the shared text', () {
    for (final lang in AppLanguage.values) {
      for (final key in towerRuleKeys) {
        final shared = trFor(lang, key);
        labelTower = true;
        final tower = trFor(lang, key);
        expect(tower, isNot(shared), reason: '$lang $key');
        expect(tower, trFor(lang, '${key}_tower'), reason: '$lang $key');
        labelTower = false;
        expect(trFor(lang, key), shared, reason: '$lang $key');
      }
    }
  });

  test('a key outside the set, or with no Tower copy, keeps its text', () {
    for (final key in ['potion_button_prefix', 'ash_well_tip']) {
      final shared = trFor(AppLanguage.en, key);
      labelTower = true;
      expect(trFor(AppLanguage.en, key), shared, reason: key);
      labelTower = false;
    }
  });
}
