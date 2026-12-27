// The hero walks in once, then breathes (v2.10.173, widgets/hero_anim.dart):
// the walk strip first, the idle strip after; Reduce Motion, the setting off,
// the fast rounds and a missing strip each keep the still or the idle.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_bands.dart';
import 'package:narrative_data_app/widgets/fight_sprites.dart';
import 'package:narrative_data_app/widgets/hero_anim.dart';
import 'package:narrative_data_app/widgets/level_up_art.dart';

Widget _host({
  bool walkIn = true,
  bool fast = false,
  bool reduce = false,
  String race = 'dwarf',
  List<Override> overrides = const [],
}) =>
    ProviderScope(
      overrides: overrides,
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: HeroAnim(
            raceId: race,
            professionId: 'cleric',
            walkIn: walkIn,
            fast: fast,
            delayMs: 100,
            still: const SizedBox(key: Key('still'), width: 84, height: 84),
          ),
        ),
      ),
    );

/// The strips load from the bundle: real I/O, outside the fake clock.
Future<void> _loaded(WidgetTester t) async {
  await t.runAsync(() async {
    for (final what in ['idle', 'walk']) {
      await HeroAnimImages.of(
        heroAnimAsset('dwarf', 'cleric', what),
        what == 'idle' ? heroIdleFrames : heroWalkFrames,
        ink: false,
      );
    }
  });
  await t.pump();
}

void main() {
  setUp(() => heroAnimOn = true);
  tearDown(() => heroAnimOn = false);

  test('every strip the figures name is in the build', () {
    for (final people in ['human', 'elf', 'dwarf', 'orc', 'voidkin']) {
      for (final call in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
        for (final what in ['idle', 'walk']) {
          expect(
            File(heroAnimAsset(people, call, what)).existsSync(),
            isTrue,
            reason: '$people $call $what',
          );
        }
      }
    }
  });

  testWidgets('walks in, then stands and breathes', (t) async {
    await _loaded(t);
    await t.pumpWidget(_host());
    await _loaded(t);
    await t.pump(const Duration(milliseconds: 50));
    await t.pump(const Duration(milliseconds: 50));
    // The delay: nothing stands there yet.
    expect(find.byKey(const Key('still')), findsNothing);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('hero_anim_walk')), findsOneWidget);
    await t.pump(const Duration(milliseconds: 900));
    expect(find.byKey(const Key('hero_anim_idle')), findsOneWidget);
    // And it keeps breathing without walking again.
    await t.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('hero_anim_walk')), findsNothing);
    expect(find.byKey(const Key('hero_anim_idle')), findsOneWidget);
  });

  testWidgets('fast rounds: no walk-in, the idle plays', (t) async {
    await _loaded(t);
    await t.pumpWidget(_host(fast: true));
    await _loaded(t);
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('hero_anim_walk')), findsNothing);
    expect(find.byKey(const Key('hero_anim_idle')), findsOneWidget);
  });

  testWidgets('Reduce Motion keeps the still', (t) async {
    await _loaded(t);
    await t.pumpWidget(_host(reduce: true));
    await _loaded(t);
    await t.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('still')), findsOneWidget);
    expect(find.byKey(const Key('hero_anim_idle')), findsNothing);
  });

  testWidgets('the setting off keeps the still', (t) async {
    await _loaded(t);
    await t.pumpWidget(
      _host(
        overrides: [
          heroIdleAnimProvider.overrideWith(
            (ref) => PersistedFlagNotifier('x', defaultValue: false),
          ),
        ],
      ),
    );
    await _loaded(t);
    await t.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('still')), findsOneWidget);
  });

  testWidgets('a hero with no strip keeps the still', (t) async {
    await _loaded(t);
    await t.pumpWidget(_host(race: 'nobody'));
    await _loaded(t);
    await t.pump(const Duration(milliseconds: 200));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('still')), findsOneWidget);
  });

  testWidgets(
    'the level-up hero breathes, and keeps its still without people',
    (t) async {
      Widget stage(String race) => ProviderScope(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: MediaQuery(
                data: const MediaQueryData(),
                child: SizedBox(
                  width: 360,
                  child: LevelUpStage(
                    level: 3,
                    heroName: 'cleric',
                    levelLabel: 'Level',
                    raceId: race,
                    professionId: 'cleric',
                  ),
                ),
              ),
            ),
          );
      await t.pumpWidget(stage('dwarf'));
      expect(find.byKey(const Key('level_up_hero_anim')), findsOneWidget);
      await t.pumpWidget(stage(''));
      expect(find.byKey(const Key('level_up_hero_anim')), findsNothing);
      expect(find.byKey(const Key('level_up_hero')), findsOneWidget);
    },
  );

  testWidgets('the Tower floor band wears the hero animation', (t) async {
    Widget band(String race) => ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: InkHeroBand(
                plate: 'assets/visuals/fight_plates/missing.png',
                sprite: heroSpriteFor(race, 'cleric'),
                raceId: race,
                professionId: 'cleric',
                health: 1,
                healthText: '1 / 1',
                healthKey: const Key('hp'),
                title: 'You',
              ),
            ),
          ),
        );
    await t.pumpWidget(band('dwarf'));
    expect(find.byKey(const Key('tower_hero_anim')), findsOneWidget);
    await t.pumpWidget(band(''));
    expect(find.byKey(const Key('tower_hero_anim')), findsNothing);
  });
}
