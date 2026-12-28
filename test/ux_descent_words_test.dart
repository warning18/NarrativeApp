// QA, 540: a Descent's pages speak of the descent, never of the climb. The
// Heat picker's locked line named "the plain climb" for a descent's first
// level; it names the plain descent now, in both languages.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/tower/tower_heat_view.dart';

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
}
