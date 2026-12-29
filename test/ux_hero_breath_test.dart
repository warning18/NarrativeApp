// The hero's slow breath from behind (v2.10.558, Art's hand-off): a 6.8 s loop
// of six frames, the figure alone, off with Reduce Motion or the settings.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart'
    show PersistedFlagNotifier, heroIdleAnimProvider;
import 'package:narrative_data_app/screens/fight/fight_boss_scene.dart'
    show BossFrame;
import 'package:narrative_data_app/screens/fight/fight_hero_breath.dart';
import 'package:narrative_data_app/widgets/hero_anim.dart' show heroAnimOn;

const _north = 'assets/visuals/heroes/doll/human_warrior_north.png';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the loop is 6.8 s: 2448, 544, 408 ms, twice', () {
    expect(heroBreathLoopMs, 6800);
    expect(heroBreathFrameAt(Duration.zero), 0);
    expect(heroBreathFrameAt(const Duration(milliseconds: 2447)), 0);
    expect(heroBreathFrameAt(const Duration(milliseconds: 2448)), 1);
    expect(heroBreathFrameAt(const Duration(milliseconds: 2992)), 2);
    expect(heroBreathFrameAt(const Duration(milliseconds: 3400)), 3);
    expect(heroBreathFrameAt(const Duration(milliseconds: 6392)), 5);
    expect(heroBreathFrameAt(const Duration(milliseconds: 6800)), 0,
        reason: 'the loop starts again');
  });

  test('only the hero\'s back view has a breath; all 25 strips are there', () {
    expect(heroBreathAssetOf('assets/visuals/hero_north/warrior.png'), isNull);
    expect(heroBreathAssetOf('assets/visuals/boss_south/rat_matriarch.png'),
        isNull);
    expect(heroBreathAssetOf(_north),
        'assets/visuals/heroes/doll_breath/human_warrior_north_breath_6f.png');
    var n = 0;
    for (final people in const ['human', 'elf', 'dwarf', 'orc', 'voidkin']) {
      for (final calling in const [
        'warrior',
        'mage',
        'rogue',
        'cleric',
        'ranger'
      ]) {
        final strip = heroBreathAssetOf(
            'assets/visuals/heroes/doll/${people}_${calling}_north.png')!;
        expect(File(strip).existsSync(), isTrue, reason: strip);
        n++;
      }
    }
    expect(n, 25);
  });

  Future<BossFrame> still(WidgetTester tester) async {
    final image = await tester.runAsync(() async {
      final bytes = await rootBundle.load(_north);
      final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
      return (await codec.getNextFrame()).image;
    });
    return BossFrame(image!, const Rect.fromLTWH(10, 4, 28, 44));
  }

  Widget host(BossFrame f, {bool reduced = false}) => ProviderScope(
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox(
                width: 56,
                height: 88,
                child: HeroBreathLayer(asset: _north, still: f)),
          ),
        ),
      );

  testWidgets('it breathes, and stops with Reduce Motion', (tester) async {
    heroAnimOn = true;
    addTearDown(() => heroAnimOn = false);
    final f = await still(tester);
    await tester.pumpWidget(host(f));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('hero_breath')), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue,
        reason: 'the loop runs on a ticker');
    await tester.pumpWidget(host(f, reduced: true));
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse,
        reason: 'Reduce Motion shows the still');
  });

  testWidgets('the hero\'s idle setting turns it off', (tester) async {
    heroAnimOn = true;
    addTearDown(() => heroAnimOn = false);
    final f = await still(tester);
    await tester.pumpWidget(ProviderScope(
        overrides: [
          heroIdleAnimProvider.overrideWith(
              (ref) => PersistedFlagNotifier('x', defaultValue: false))
        ],
        child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
                data: const MediaQueryData(),
                child: SizedBox(
                    width: 56,
                    height: 88,
                    child: HeroBreathLayer(asset: _north, still: f))))));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
