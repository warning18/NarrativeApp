// The Settings page is a list of folds, one open at a time (the UX review of
// 26 December): a test that wants a row opens the fold that holds it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const settingsFolds = [
  'settings_group_fights',
  'settings_group_tower',
  'language',
  'theme_mode_section',
  'settings_group_story',
  'voice_section_title',
  'interface_section_title',
  'updates_section',
  'app_mode_section_title',
  'dev_tools_section',
];

/// Opens the fold of Settings that holds [row] (nothing when it is shown).
Future<void> openSettingsFoldFor(WidgetTester tester, Finder row) async {
  // The page builds when its settings have loaded.
  for (var i = 0;
      i < 30 &&
          find
              .byKey(const Key('settings_fold_head_language'))
              .evaluate()
              .isEmpty;
      i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  for (final fold in settingsFolds) {
    if (row.evaluate().isNotEmpty) return;
    final head = find.byKey(Key('settings_fold_head_$fold'));
    if (head.evaluate().isEmpty) continue;
    await tester.scrollUntilVisible(
      head,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(head);
    await tester.pump(const Duration(milliseconds: 400));
  }
}
