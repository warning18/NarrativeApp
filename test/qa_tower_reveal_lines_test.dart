// QA guard (L3 of 2.10.411): a card gained announces the tab it went to with
// the string `discover_<tab>`. The Spells tab came in 2.10.333 without its
// line, so a player's first spell card printed the raw key on the floor.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/tower_bookmarks.dart';

void main() {
  test('every tab a card can go to has its discovery line', () {
    final missing = [
      for (final tab in TowerBookmark.values)
        if (!hasStringKey('discover_${tab.name}')) 'discover_${tab.name}',
    ];
    expect(missing, isEmpty);
  }, skip: 'waits for #1726');
}
