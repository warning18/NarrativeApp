// Every calling open made a rule (v2.10.236, the user's call): the marks a
// player paid for callings (the cleric's 15, the ranger's 25) come back once,
// as the record loads.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_clans_open.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';

void main() {
  tearDown(() {
    towerCallingsOpenOverride = null;
    towerClansOpenOverride = null;
  });

  test('the callings bought are worth their marks, paid back once', () {
    const none = TowerProgress(marks: 5);
    expect(none.callingsRefund, 0);
    expect(none.withCallingsRefunded().marks, 5);
    // A clan bought is not a calling: the clans have their own refund.
    const both = TowerProgress(
      marks: 5,
      unlocked: {'cleric', 'ranger', 'crows'},
    );
    expect(both.callingsRefund, 15 + 25);
    final paid = both.withCallingsRefunded();
    expect(paid.marks, 45);
    expect(paid.callingsRefunded, isTrue);
    expect(paid.unlocked, both.unlocked);
    expect(paid.callingsRefund, 0);
    expect(identical(paid.withCallingsRefunded(), paid), isTrue);
    final back = TowerProgress.fromJson(
      jsonDecode(jsonEncode(paid.toJson())) as Map<String, dynamic>,
    );
    expect(back.callingsRefunded, isTrue);
    expect(back.marks, 45);
    expect(
      const TowerProgress().toJson().containsKey('callingsRefunded'),
      isFalse,
    );
  });

  test(
    'an old save that bought both callings and two clans gets it all back',
    () async {
      // The live rules: every clan and every calling open.
      towerCallingsOpenOverride = null;
      towerClansOpenOverride = null;
      expect(towerCallingsOpenOn, isTrue);
      expect(towerClansOpenOn, isTrue);
      SharedPreferences.setMockInitialValues({
        towerMarksPrefsKey: jsonEncode(
          const TowerProgress(
            marks: 3,
            unlocked: {'cleric', 'ranger', 'crows', 'vigil'},
          ).toJson(),
        ),
      });
      final first = (await TowerSave.open()).loadProgress();
      expect(first.marks, 3 + 15 + 25 + 10 + 20);
      expect(first.callingsRefunded, isTrue);
      expect(first.clansRefunded, isTrue);
      expect(first.unlocked, containsAll(['cleric', 'ranger']));
      await Future<void>.delayed(Duration.zero);
      // Paid once: read again, nothing more.
      final again = (await TowerSave.open()).loadProgress();
      expect(again.marks, first.marks);
    },
  );

  test(
    'a save already paid for its clans gets only its callings back',
    () async {
      SharedPreferences.setMockInitialValues({
        towerMarksPrefsKey: jsonEncode(
          const TowerProgress(
            marks: 40,
            unlocked: {'cleric', 'crows'},
            clansRefunded: true,
          ).toJson(),
        ),
      });
      final loaded = (await TowerSave.open()).loadProgress();
      expect(loaded.marks, 40 + 15);
    },
  );
}
