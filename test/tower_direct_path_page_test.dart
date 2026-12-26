// The direct path's commit on the fight page (2.10.522, FightScreen.
// onFirstRoll): Back leaves the page before the first roll, with nothing
// committed; the first roll commits the fight, once, and Back is then
// refused (no retreat in the Tower); an ambush's first blow commits it
// before any roll.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show FightScreen, simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  final faces = [attack('None', 1), attack('None', 1), guard];
  const hero = {'maxHealth': 3000, 'currentHealth': 3000};

  Future<Scene> open(WidgetTester tester, void Function() onCommit,
          {bool ambush = false}) =>
      openStill(
          tester,
          Still('direct', (_) async {},
              floor: 12,
              faces: faces,
              ambush: ambush,
              onFirstRoll: onCommit,
              foes: [
                ('street_bandit', foe('street_bandit', health: 4000)),
              ],
              session: hero),
          AppLanguage.en,
          '',
          size: const Size(384, 832));

  bool onPage() => find.byType(FightScreen).evaluate().isNotEmpty;

  testWidgets('before the first roll: Back leaves, nothing committed',
      (tester) async {
    var commits = 0;
    final scene = await open(tester, () => commits++);
    expect(scene.page.canRoll, isTrue);
    expect(commits, 0);
    await tester.binding.handlePopRoute();
    await scene.tick(10);
    expect(onPage(), isFalse, reason: 'Back left the fight page');
    expect(commits, 0);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the first roll commits the fight once; Back is then refused',
      (tester) async {
    var commits = 0;
    final scene = await open(tester, () => commits++);
    await scene.roll();
    expect(commits, 1);
    await tester.binding.handlePopRoute();
    await scene.tick(10);
    expect(onPage(), isTrue, reason: 'no retreat once the fight is begun');
    // A reroll does not commit it again.
    if (scene.page.canRoll) await scene.page.roll();
    await scene.tick(5);
    expect(commits, 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets("an ambush's first blow commits the fight before any roll",
      (tester) async {
    var commits = 0;
    await open(tester, () => commits++, ambush: true);
    expect(commits, 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
