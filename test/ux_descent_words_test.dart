// QA, 540: a Descent's pages speak of the descent, never of the climb. The
// Heat picker's locked line named "the plain climb" for a descent's first
// level; it names the plain descent now, in both languages. And the end page
// names the foe that won as the flag and the fight do: a warden is a
// Gardien ("Warden"), a boss Boss, Tower and Descent (2.10.541).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_recap.dart';
import 'package:narrative_data_app/screens/tower/tower_heat_view.dart';
import 'package:narrative_data_app/screens/tower/tower_recap_view.dart';

void main() {
  for (final (lang, climb, descent) in const [
    ('en', 'The plain climb', 'The plain descent'),
    ('fr', 'L’ascension simple', 'La descente simple'),
  ]) {
    testWidgets('the Heat picker of a descent ($lang)', (tester) async {
      SharedPreferences.setMockInitialValues({'app_language': lang});
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
              home: Scaffold(
                  body: SingleChildScrollView(
                      child: TowerHeatPicker(
                          open: 0,
                          selected: 0,
                          descent: true,
                          onChanged: (_) {}))))));
      await tester.pumpAndSettle();
      expect(find.textContaining(climb), findsNothing,
          reason: 'a descent never says "$climb"');
      expect(find.textContaining(descent), findsWidgets);
    });
  }

  for (final (lang, warden, boss) in const [
    ('en', 'Warden', 'Boss'),
    ('fr', 'Gardien', 'Boss'),
  ]) {
    testWidgets('the end page names a warden and a boss ($lang)',
        (tester) async {
      SharedPreferences.setMockInitialValues({'app_language': lang});
      late List<String> descentWarden, descentBoss, towerWarden;
      TowerKiller killer({required bool warden}) => TowerKiller(
          floor: 6,
          foeId: '',
          boss: true,
          warden: warden,
          cause: TowerDeathCause.values.first);
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(home: Consumer(builder: (context, ref, _) {
        descentWarden =
            towerRecapWordsOf(ref, killer(warden: true), '', descent: true)
                .tags;
        descentBoss =
            towerRecapWordsOf(ref, killer(warden: false), '', descent: true)
                .tags;
        towerWarden = towerRecapWordsOf(ref, killer(warden: true), '').tags;
        return const SizedBox();
      }))));
      await tester.pumpAndSettle();
      expect(descentWarden, [warden]);
      expect(descentBoss, [boss]);
      // Two foes, two words in the Tower too (the manager's rule).
      expect(towerWarden, [warden]);
    });
  }
}
