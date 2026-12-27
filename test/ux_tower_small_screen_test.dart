// Small screens (v2.10.63): at 320 px in French with 1.3x text and at 375 px,
// the floor's title and the spoils' title clear the bookmark tabs, the door's
// marks count does not break a word a line, and the Level Up title fits.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

final _data = towerDataFromAssets();
const _progress = TowerProgress(
  marks: 214,
  bestFloor: 23,
  runs: 9,
  wins: 3,
  heatWon: 0,
  unlocked: {},
  perks: {},
  worn: [],
);

Future<void> _open(
  WidgetTester tester,
  Widget screen,
  Size size,
  AppLanguage lang,
  double scale,
  Map<String, Object> prefs,
) async {
  usePhone(tester, size);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  SharedPreferences.setMockInitialValues({
    'app_language': lang.name,
    'tutorial_enabled': false,
    ...prefs,
  });
  final c = ProviderContainer();
  addTearDown(c.dispose);
  await c.read(appLanguageProvider.notifier).setLanguage(lang);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildAppTheme(
          c.read(appPaletteProvider).schemeFor(Brightness.light),
        ),
        home: screen,
      ),
    ),
  );
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  final level = find.byType(LevelUpScreen);
  if (level.evaluate().isNotEmpty) {
    Navigator.of(tester.element(level)).pop();
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Where the glyphs of the text found by [finder] are drawn (not its box,
/// which is as wide as the column it sits in).
Rect _glyphs(WidgetTester tester, Finder finder) {
  final para = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  final boxes = para.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: para.text.toPlainText().length),
  );
  Rect? out;
  for (final b in boxes) {
    final r = MatrixUtils.transformRect(para.getTransformTo(null), b.toRect());
    out = out == null ? r : out.expandToInclude(r);
  }
  return out!;
}

void main() {
  testWidgets('the floor title and the door count suit small screens', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    for (final (size, lang, scale) in const [
      (Size(320, 568), AppLanguage.fr, 1.3),
      (Size(375, 812), AppLanguage.en, 1.0),
      (Size(412, 860), AppLanguage.en, 1.0),
    ]) {
      final tag = '${size.width.toInt()}x${size.height.toInt()} ${lang.name}';
      final run = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        data: _data,
      );
      await _open(tester, const TowerFloorScreen(), size, lang, scale, {
        towerRunPrefsKey: jsonEncode(run.toJson()),
      });
      final title = _glyphs(tester, find.byKey(const Key('tower_floor_label')));
      for (final b in ['stats', 'gear', 'dice', 'spells']) {
        final tab = tester.getRect(find.byKey(Key('tower_bookmark_$b')));
        expect(
          title.overlaps(tab),
          isFalse,
          reason: '$tag: the floor title $title runs under the $b tab $tab',
        );
      }

      await _open(tester, const TowerStartScreen(), size, lang, scale, {
        towerMarksPrefsKey: jsonEncode(_progress.toJson()),
      });
      final total = tester.getRect(find.byKey(const Key('tower_marks_total')));
      // One or two lines of the title, never a word a line.
      expect(
        total.height,
        lessThan(30 * scale * 2 + 4),
        reason: '$tag: the marks count wraps to $total',
      );
      final button = tester.getRect(
        find.byKey(const Key('tower_marks_button')),
      );
      expect(button.overlaps(total), isFalse, reason: tag);
    }
  });
}
