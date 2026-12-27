// The calling mastery dice read their own names on every Tower button
// (#1763): never their id ("Rogue Mastery Die"), in French as in English.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_mastery.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show towerDieName;

void main() {
  for (final language in AppLanguage.values) {
    testWidgets('a mastery die is named, not spelled (${language.name})', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final names = <String, String>{};
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                for (final die in towerMasteryDice.values) {
                  names[die.id] = towerDieName(ref, die.id);
                }
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      await tester.runAsync(
        () =>
            container.read(appLanguageProvider.notifier).setLanguage(language),
      );
      await tester.pump();
      for (final die in towerMasteryDice.values) {
        expect(names[die.id], trFor(language, die.nameKey), reason: die.id);
        expect(names[die.id], isNot(contains('Mastery')), reason: die.id);
      }
    });
  }
}
