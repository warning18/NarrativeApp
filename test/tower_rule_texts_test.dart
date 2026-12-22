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
      final shared = trFor(lang, 'watchfire_tip');
      labelTower = true;
      final tower = trFor(lang, 'watchfire_tip');
      expect(tower, isNot(shared), reason: '$lang');
      expect(tower, trFor(lang, 'watchfire_tip_tower'), reason: '$lang');
      labelTower = false;
      expect(trFor(lang, 'watchfire_tip'), shared, reason: '$lang');
    }
  });

  test('a key outside the set, or with no Tower copy, keeps its text', () {
    for (final key in ['potion_button_prefix', 'gloss_block']) {
      final shared = trFor(AppLanguage.en, key);
      labelTower = true;
      expect(trFor(AppLanguage.en, key), shared, reason: key);
      labelTower = false;
    }
  });
}
