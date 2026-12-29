// The direct path's look on the fight page (2.10.522, the user's board of 26
// December): the fight opens on itself (no pre-battle page); before the first
// roll the back arrow stands alone in the corner and the die wears a ⇄ mark
// that opens the hero's dice in a short sheet stopping under the hero's feet
// (he and his bar stay in sight, at 384 and 360, five dice: the rows
// scroll); an ambush says "the foes strike first" in one small dark tag; the
// first roll takes the arrow and the mark away. The fire's flag carries the
// floor's fight as icons at its foot, and a guardian's floor its word.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show precacheFightFigures, resetFightFigures, simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_die_pick.dart';
import 'package:narrative_data_app/screens/tower/tower_foe_banner.dart';
import 'package:narrative_data_app/widgets/fight_entrance.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

/// A figure's painter: a foe's (`fight_figure_painted`) or the hero's, which
/// breathes from behind (`hero_breath`, 2.10.558).
final _paintedFigure = find.byWidgetPredicate((w) =>
    w.key == const Key('fight_figure_painted') ||
    w.key == const Key('hero_breath'));

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() {
    simpleFightPage = was;
  });

  final faces = [attack('None', 1), attack('None', 1), guard];
  const hero = {'maxHealth': 3000, 'currentHealth': 3000};
  final picked = <String>[];

  Widget sheet(BuildContext c, double maxHeight, VoidCallback close) =>
      TowerDiePickSheet(
          title: 'Fight with',
          maxHeight: maxHeight,
          current: 'd0',
          onPick: (id) {
            picked.add(id);
            close();
          },
          dice: [
            for (var i = 0; i < 5; i++)
              (
                id: 'd$i',
                name: 'Die $i',
                faces: faces,
                assigned: const <String, String>{}
              ),
          ]);

  Future<Scene> open(WidgetTester tester,
          {bool ambush = false, Size size = const Size(384, 832)}) =>
      openStill(
          tester,
          Still('direct', (_) async {},
              floor: 12,
              faces: faces,
              ambush: ambush,
              onFirstRoll: () {},
              dieSheet: sheet,
              foes: [
                ('street_bandit', foe('street_bandit', health: 4000)),
              ],
              session: hero),
          AppLanguage.en,
          '',
          size: size);

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  // The user's rule: the hero and every foe always visible. Their pictures
  // decode by the fire (precacheFightFigures); the page then draws them on
  // its first frames, before Roll is lit, an ambush and an Elite included.
  for (final (name, ambush, elite) in [
    ('plain', false, false),
    ('an ambush', true, false),
    ('an Elite', false, true),
  ]) {
    testWidgets('$name: the hero and the foe painted when Roll is lit',
        (tester) async {
      List<int>? firstFrame;
      resetFightFigures();
      await tester.runAsync(() => precacheFightFigures(
          raceId: 'human',
          callingId: 'warrior',
          enemyIds: const ['street_bandit']));
      final scene = await openStill(
          tester,
          Still('figures', (_) async {},
              floor: 12,
              faces: faces,
              ambush: ambush,
              elite: elite,
              onFirstRoll: () {},
              // On the page's first frame: both drawn already.
              onFirstFrame: () => firstFrame = [
                    for (final f in ['simple_hero', 'simple_foe_'])
                      find
                          .descendant(
                              of: find.byWidgetPredicate((w) =>
                                  w.key is ValueKey<String> &&
                                  (w.key! as ValueKey<String>)
                                      .value
                                      .startsWith(f) &&
                                  (w.key! as ValueKey<String>).value !=
                                      'simple_foe_turn'),
                              matching: _paintedFigure)
                          .evaluate()
                          .length,
                  ],
              foes: [
                ('street_bandit', foe('street_bandit', health: 4000)),
              ],
              session: hero),
          AppLanguage.en,
          '',
          size: const Size(384, 832));
      expect(firstFrame, [1, 1],
          reason: '$name: the hero and the foe on the first frame');
      expect(scene.page.canRoll, isTrue);
      final painted = _paintedFigure;
      expect(
          find.descendant(
              of: find.byKey(const Key('simple_hero')), matching: painted),
          findsOneWidget,
          reason: '$name: the hero');
      expect(
          find.descendant(
              of: find.byWidgetPredicate((w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>)
                      .value
                      .startsWith('simple_foe_') &&
                  (w.key! as ValueKey<String>).value != 'simple_foe_turn'),
              matching: painted),
          findsOneWidget,
          reason: '$name: the foe');
      final heroBox = tester.getRect(find.byKey(const Key('simple_hero')));
      expect(
          (Offset.zero & const Size(384, 832)).contains(heroBox.center), isTrue,
          reason: '$name: the hero inside the screen');
      await close(tester);
    });
  }

  testWidgets('no pre-battle page: the fight opens on itself', (tester) async {
    await open(tester);
    expect(find.text('Enter Battle'), findsNothing);
    expect(find.byKey(const Key('fight_enter_battle')), findsNothing);
    await close(tester);
  });

  for (final size in const [Size(384, 832), Size(360, 740)]) {
    testWidgets(
        '${size.width.round()}: the mark opens five dice under the hero, '
        'who stays in sight with his bar', (tester) async {
      picked.clear();
      final scene = await open(tester, size: size);
      expect(find.byKey(const Key('fight_direct_back')), findsOneWidget);
      await tester.tap(find.byKey(const Key('tower_die_swap')));
      await scene.tick(10);
      final pick = find.byKey(const Key('tower_die_pick'));
      expect(pick, findsOneWidget);
      final top = tester.getTopLeft(pick).dy;
      final heroBox = tester.getRect(find.byKey(const Key('simple_hero')));
      expect(heroBox.bottom, lessThanOrEqualTo(top),
          reason: 'the hero stands above the sheet');
      // Rows of 40 dp; the five do not all fit: the list scrolls.
      expect(tester.getSize(find.byKey(const Key('tower_die_pick_d0'))).height,
          TowerDiePickSheet.rowHeight);
      expect(find.byType(Scrollable), findsWidgets);
      await tester.tap(find.byKey(const Key('tower_die_pick_d1')));
      await scene.tick(5);
      expect(picked, ['d1']);
      expect(pick, findsNothing, reason: 'a pick puts the sheet away');
      await close(tester);
    });
  }

  testWidgets('a tap above the sheet puts it away', (tester) async {
    final scene = await open(tester);
    await tester.tap(find.byKey(const Key('tower_die_swap')));
    await scene.tick(10);
    await tester.tapAt(const Offset(190, 120));
    await scene.tick(5);
    expect(find.byKey(const Key('tower_die_pick_away')), findsNothing);
    expect(find.byKey(const Key('tower_die_pick')), findsNothing);
    await close(tester);
  });

  testWidgets('the first roll takes the arrow and the mark away',
      (tester) async {
    final scene = await open(tester);
    expect(find.byKey(const Key('tower_die_swap')), findsOneWidget);
    await scene.roll();
    await scene.tick(5);
    expect(find.byKey(const Key('fight_direct_back')), findsNothing);
    expect(find.byKey(const Key('tower_die_swap')), findsNothing);
    await close(tester);
  });

  testWidgets('an ambush: one dark tag, the foes strike first', (tester) async {
    await open(tester, ambush: true);
    final tag = find.byKey(const Key('fight_first_tag'));
    expect(tag, findsOneWidget);
    expect(find.descendant(of: tag, matching: find.text('Foes strike first')),
        findsOneWidget);
    await close(tester);
  });

  testWidgets('the entrance takes the tap: Roll waits, a tap ends it',
      (tester) async {
    var under = 0;
    await tester.pumpWidget(MaterialApp(
        home: FightEntrance(
            enemyId: 'street_bandit',
            name: 'Bandit',
            child: Center(
                child: ElevatedButton(
                    onPressed: () => under++, child: const Text('Roll'))))));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Roll'), warnIfMissed: false);
    await tester.pump();
    expect(under, 0, reason: 'Roll inactive while the entrance plays');
    expect(find.byKey(const Key('fight_entrance_card')), findsNothing);
    await tester.tap(find.text('Roll'));
    await tester.pump();
    expect(under, 1);
  });

  testWidgets("the flag: the fight's icons at its foot, the guardian's word",
      (tester) async {
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            home: Scaffold(
                body: Center(
                    child: TowerFoeBanner(
                        foes: const [
                          TowerFoeInfo('street_bandit', 'Bandit'),
                          TowerFoeInfo('street_bandit', 'Bandit'),
                        ],
                        readable: true,
                        onEnter: () {},
                        guardian: true,
                        marks: const [
                          TowerBannerMark('elite', Icons.star, 'Elite'),
                          TowerBannerMark('storm', Icons.thunderstorm, 'Storm'),
                        ]))))));
    await tester.pump();
    final count =
        tester.getRect(find.byKey(const Key('tower_foe_banner_count')));
    final marks =
        tester.getRect(find.byKey(const Key('tower_foe_banner_marks')));
    expect(count.bottom, lessThanOrEqualTo(marks.top),
        reason: 'the icons never cover the count');
    expect(find.byKey(const Key('tower_banner_mark_elite')), findsOneWidget);
    expect(find.byKey(const Key('tower_banner_mark_storm')), findsOneWidget);
    expect(find.byKey(const Key('tower_foe_banner_guardian')), findsOneWidget);
  });
}
