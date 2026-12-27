// The Tower's practice fight and the phone's Back: it said "No retreat in the
// Tower" and stayed. In a lesson it leaves, as Skip does.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

import 'skill_fight_harness.dart' show settle;
import 'support/practice_open.dart';

void main() {
  testWidgets('Back leaves the practice, in the middle of a round', (
    tester,
  ) async {
    await openPractice(tester, 'warrior');
    await practicePress(tester);
    expect(practiceIsOpen(), isTrue);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(trFor(AppLanguage.en, 'tower_no_retreat')), findsNothing);
    expect(practiceIsOpen(), isFalse);
    expect(find.byKey(const Key('host')), findsOneWidget);
    // The fight's last timers run out.
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });
}
