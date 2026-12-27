// Texts that promised more or less than the rules do (the December 2026
// review): each one now says what the game does.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

void main() {
  tearDown(() {
    labelTower = false;
    labelCallingOverride = null;
  });

  test('the Rival door says its round limit through a slot', () {
    for (final lang in AppLanguage.values) {
      final line = trFor(lang, 'tower_door_figure_rival');
      expect(line, contains('{rounds}'), reason: '$lang');
      expect(line, contains('{to}'), reason: '$lang');
    }
  });

  test('Smoke no longer promises "one affix more"', () {
    expect(
      trFor(AppLanguage.en, 'tower_heat_smoke_line'),
      isNot(contains('one affix')),
    );
  });

  test('a Tower fight words Wavering with Charisma', () {
    final story = trFor(AppLanguage.en, 'wavering_tip');
    labelTower = true;
    final tower = trFor(AppLanguage.en, 'wavering_tip');
    expect(tower, isNot(story));
    expect(tower, contains('Charisma'));
  });

  test('a Drawer reads its own Chill and Frozen tips', () {
    for (final key in ['chill_tip', 'frozen_tip']) {
      final other = trFor(AppLanguage.en, key, calling: 'warrior');
      final own = trFor(AppLanguage.en, key, calling: 'mage');
      expect(own, isNot(other), reason: key);
      expect(own, isNot(contains('fades a little')), reason: key);
    }
  });
}
