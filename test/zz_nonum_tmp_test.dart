import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  testWidgets('no number', (tester) async {
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    final run = towerStart(seed: 5, raceId: 'human', professionId: 'warrior', rules: 7, data: data);
    final container = ProviderContainer();
    await container.read(appLanguageProvider.notifier).setLanguage(AppLanguage.en);
    final none = <String>[];
    final all = <String>[];
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: Consumer(builder: (c, ref, _) {
          for (final id in data.skills.keys) {
            final p = towerCardPowerLine(ref, run, data, TowerReward(TowerRewardKind.skill, id: id));
            if (p == null) none.add(id); else all.add('$id: $p');
          }
          return const SizedBox();
        }))));
    debugPrint('NONUM ${none.length}/${data.skills.length}: ${none.join(',')}');
    for (final a in all.where((a) => a.contains('·') || a.length > 28).take(12)) {
      debugPrint('POWER $a');
    }
  });
}
