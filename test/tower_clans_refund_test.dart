// The clans from the hero made a rule (v2.10.201, the user's call): the
// marks a player paid for clans come back once, as the record loads.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_clans_open.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';

void main() {
  tearDown(() => towerClansOpenOverride = false);

  test('the clans bought are worth their marks, paid back once', () {
    const none = TowerProgress(marks: 5);
    expect(none.clansRefund, 0);
    expect(none.withClansRefunded().marks, 5);
    const two = TowerProgress(marks: 5, unlocked: {'crows', 'vigil'});
    expect(two.clansRefund, 10 + 20);
    final paid = two.withClansRefunded();
    expect(paid.marks, 35);
    expect(paid.clansRefunded, isTrue);
    expect(paid.unlocked, two.unlocked);
    expect(paid.clansRefund, 0);
    expect(identical(paid.withClansRefunded(), paid), isTrue);
    // Saved and read back.
    final back = TowerProgress.fromJson(
      jsonDecode(jsonEncode(paid.toJson())) as Map<String, dynamic>,
    );
    expect(back.clansRefunded, isTrue);
    expect(back.marks, 35);
    expect(
      const TowerProgress().toJson().containsKey('clansRefunded'),
      isFalse,
    );
  });

  test('the record loads with the refund paid, once, and saved', () async {
    towerClansOpenOverride = true;
    SharedPreferences.setMockInitialValues({
      towerMarksPrefsKey: jsonEncode(
        const TowerProgress(
          marks: 3,
          unlocked: {'crows', 'vigil', 'compact'},
        ).toJson(),
      ),
    });
    final save = await TowerSave.open();
    final first = save.loadProgress();
    expect(first.marks, 3 + 10 + 20 + 30);
    expect(first.clansRefunded, isTrue);
    await Future<void>.delayed(Duration.zero);
    final again = (await TowerSave.open()).loadProgress();
    expect(again.marks, first.marks);
    // Off (the suite's default): the record as it was.
    towerClansOpenOverride = false;
    SharedPreferences.setMockInitialValues({
      towerMarksPrefsKey: jsonEncode(
        const TowerProgress(marks: 3, unlocked: {'crows'}).toJson(),
      ),
    });
    expect((await TowerSave.open()).loadProgress().marks, 3);
  });
}
