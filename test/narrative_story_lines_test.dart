// The December review's story lines (the user's go): each has its English and
// its French, and the swapped ones say the new thing.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

void main() {
  const keys = [
    'tower_enter_reason',
    'descent_start_reason',
    'tower_win_boss_10',
    'tower_win_boss_20',
    'tower_win_boss_30',
    'descent_win_boss_12',
    'descent_win_boss_18',
    'descent_win_boss_24',
    'discover_intro',
    'discover_clans',
  ];

  test('every new line reads in both languages', () {
    for (final key in keys) {
      for (final lang in AppLanguage.values) {
        expect(trFor(lang, key), isNot(key), reason: '$lang $key');
      }
    }
  });

  test('the clan step asks whose word you hear', () {
    expect(trFor(AppLanguage.en, 'tower_pantheon_title'),
        'Whose word do you hear?');
    expect(trFor(AppLanguage.en, 'tower_boss_line_10'), contains('tear'));
  });
}
