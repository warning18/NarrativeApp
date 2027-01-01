// The Tower's giants: the zone's tone is for the scenery only, and each giant
// is painted into its own plate, so its page takes no tone (QA, 1 Jan 2027:
// the tone greyed the giants' blacks, dulled the dice and made the Hollow
// Crown hazy). Set ROOM_SHOTS=dir to save the pages.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/tower_brutal_plates.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _shots = String.fromEnvironment('ROOM_SHOTS');

void main() {
  for (final (floor, giant) in [
    (20, 'tower_lantern_giant'),
    (30, 'void_sovereign'),
  ]) {
    testWidgets('floor $floor: the giant\'s page takes no zone tone',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = was);
      final scene = await openStill(
          tester,
          Still('giant_tone_$floor', (_) async {},
              floor: floor,
              faces: [attack()],
              foes: [(giant, foe(giant, health: 90))]),
          AppLanguage.fr,
          _shots,
          size: const Size(384, 832),
          bars: (24.0, 56.0));
      await scene.roll();
      expect(find.byKey(const Key('colossus_reroll')), findsOneWidget,
          reason: 'floor $floor is a giant\'s page');
      final tone = towerBrutalTone(floor)!;
      final toned =
          find.byWidgetPredicate((w) => w is ColoredBox && w.color == tone);
      expect(toned, findsNothing, reason: 'the zone tone lies over the giant');
      if (_shots.isNotEmpty) await scene.shot('floor$floor');
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
