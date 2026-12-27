// The user's call (v2.10.375): "update tower only for now, keep it if
// already in story". The reworked callings (the warrior's Carver, the
// rogue's Inker, the cleric's Kindler, the ranger's Tracker) play only in
// the Tower; a story fight keeps today's warrior, rogue, cleric and ranger,
// and the mage keeps the Drawer it already has in story.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/drawer_core.dart';
import 'package:narrative_data_app/combat/inker_core.dart';
import 'package:narrative_data_app/combat/kindler_core.dart';
import 'package:narrative_data_app/combat/tracker_core.dart';

import 'support/story_calling_check.dart';

void main() {
  test('the reworked callings are Tower only; the Drawer stays in story', () {
    expect(carverCoreFor('warrior', tower: false), isFalse);
    expect(inkerCoreFor('rogue', tower: false), isFalse);
    expect(kindlerCoreFor('cleric', tower: false), isFalse);
    expect(trackerCoreFor('ranger', tower: false), isFalse);
    expect(
      drawerCoreFor('mage'),
      drawerCoreLive,
      reason: 'the mage keeps in story what it has today',
    );
    // And in the Tower they are on (the user's go).
    expect(carverCoreFor('warrior'), isTrue);
    expect(inkerCoreFor('rogue'), isTrue);
    expect(kindlerCoreFor('cleric'), isTrue);
    expect(trackerCoreFor('ranger'), isTrue);
  });

  // One fight per file (the fight screen leaves state behind): the warrior
  // here, the rogue, cleric and ranger in story_calling_*_test.dart.
  testWidgets(
    'a story fight with the warrior plays as before',
    (tester) => storyFightUnchanged(tester, 'warrior'),
  );
}
