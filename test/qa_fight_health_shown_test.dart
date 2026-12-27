// QA guard (found on the Caged Flame, 24 December 2026): the health a fight
// shows is the real one. On every frame a number goes up only when that
// figure's health really did, and at each "Your turn" it is the health the
// fight counts with: the hero's and every foe's, on a giant and on three
// foes, on today's page and on the new one, with fast taps and without.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/tower_sweep.dart' show sweepPouchChoice;

/// The bot's climbs as they stand before the Caged Flame (floor 15) and
/// before the first plain fight with three foes.
Map<String, TowerRun> _scenes() {
  final kept = <String, TowerRun>{};
  void look(TowerRun run) {
    if (run.status != TowerStatus.climbing ||
        run.pendingGear != null ||
        towerLandingStepOf(run, data152) != TowerLandingStep.fight) {
      return;
    }
    final foes = towerFloorOf(run, data152).enemyIds;
    if (foes.contains('tower_lantern_giant')) {
      kept.putIfAbsent('the Caged Flame', () => run);
    } else if (foes.length == 3) {
      kept.putIfAbsent('three foes', () => run);
    }
  }

  for (var seed = 1; seed <= 200 && kept.length < 2; seed++) {
    playTowerRun(
      seed: seed,
      data: data152,
      professionId: 'warrior',
      progress: towerAllUnlocked,
      pouchChoice: sweepPouchChoice,
      onTable: (run, i) =>
          look(towerBotGear(towerPick(run, data152, i), data152)),
      onFight: (run, _) => look(run),
    );
  }
  return kept;
}

/// The health the plate keyed [slot] shows now; null when it shows none.
/// "23/40", "23 / 40", or "23", an arrow and what a blow on its way leaves.
int? _shown(WidgetTester tester, String slot) {
  final plate = keyed((k) => k == slot);
  if (plate.evaluate().isEmpty) return null;
  final own = find.descendant(
    of: plate.first,
    matching: keyed((k) => k == 'fight_plate_hp'),
  );
  for (final from in [own, plate]) {
    final texts = find.descendant(
      of: from,
      matching: find.byType(Text),
      matchRoot: true,
    );
    if (texts.evaluate().isEmpty) continue;
    for (final e in texts.evaluate()) {
      final said = (e.widget as Text).data ?? '';
      final m = RegExp(from == own ? r'^(\d+)' : r'^(\d+) ?/ ?\d+$')
          .firstMatch(said);
      if (m != null) return int.parse(m[1]!);
    }
  }
  return null;
}

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });
  tearDown(() => simpleFightPage = was);
  final scenes = _scenes();

  test('both scenes were met', () => expect(scenes, hasLength(2)));

  for (final MapEntry(key: name, value: scene) in scenes.entries) {
    for (final (page, fast) in [(false, false), (true, false), (true, true)]) {
      testWidgets('$name, ${page ? 'the new page' : 'today\'s page'}'
          '${fast ? ', fast taps' : ''}: the health shown is the real one', (
        tester,
      ) async {
        simpleFightPage = page;
        final onError = FlutterError.onError;
        final rig = Rig152(tester, Directory.systemTemp.path, AppLanguage.en)
          ..screen = 'health shown';
        rig.listen();
        final wrong = <String>[];
        var turns = 0, seen = 0;
        try {
          final run = scene.copyWith(
            health: towerHeroOf(scene, data152).maxHealth,
          );
          await rig.boot(
            runPrefs152(run),
            size: const Size(360, 800),
            fightSeed: 3,
          );
          await rig.openTower();
          await rig.settle(14);
          for (final k in ['tower_event_intro', 'tower_ambush_banner']) {
            if (rig.has(k)) await rig.tapKey(k);
          }
          final fight = keyed(
            (k) => k.startsWith('tower_fight') && !k.contains('faces'),
          );
          if (fight.evaluate().isNotEmpty) {
            await tester.ensureVisible(fight.first);
            await tester.pump();
            await tester.tap(fight.first, warnIfMissed: false);
            await rig.settle(12);
          }
          FightPageDriver hand() => FightPageDriver.of(tester, AppLanguage.en);
          Map<String, String> now() =>
              ProviderScope.containerOf(
                tester.element(find.byType(MaterialApp).first),
              ).read(fightSnapshotProvider).read() ??
              const {};
          for (var i = 0; i < 6 && !hand().canRoll; i++) {
            await hand().enter();
            await rig.settle(12);
          }

          /// Each figure's real health, by its plate.
          Map<String, int> real() {
            final s = now();
            if (s.isEmpty) return const {};
            int first(String t) =>
                int.parse(RegExp(r'(\d+)/\d+').firstMatch(t)![1]!);
            return {
              'party_slot_player': first(s['hero']!),
              for (final (i, f) in s['foes']!.split(', ').indexed)
                'enemy_slot_enemy_$i': first(f),
            };
          }

          final shownBefore = <String, int>{}, realBefore = <String, int>{};
          // What a figure really won back and its number has yet to show.
          final owed = <String, int>{};
          // A giant wins health back as it changes phase, in the same step as
          // the blow that took it there: its real health never shows the rise,
          // the page tells it ("The Cage Opens +23"). Each told once.
          final told = <String>{};
          // A rise with no reason yet: the words may come a moment after it.
          final early = <({String slot, int up, int frame, String said})>[];
          void phaseTold(int frame) {
            for (final e in keyed(
              (k) => RegExp(r'^colossus_phase_\d+$').hasMatch(k),
            ).evaluate()) {
              final key = (e.widget.key! as ValueKey<String>).value;
              if (!told.add(key)) continue;
              final words = [
                for (final t
                    in find
                        .descendant(
                          of: find.byWidget(e.widget),
                          matching: find.byType(Text),
                        )
                        .evaluate())
                  (t.widget as Text).data ??
                      (t.widget as Text).textSpan?.toPlainText() ??
                      '',
              ].join(' ');
              final heal = int.tryParse(
                RegExp(r'\+(\d+)').firstMatch(words)?[1] ?? '',
              );
              if (heal == null) continue;
              const slot = 'enemy_slot_enemy_0';
              final due = early.indexWhere(
                (r) => r.slot == slot && r.up == heal && frame - r.frame <= 30,
              );
              due < 0
                  ? owed[slot] = (owed[slot] ?? 0) + heal
                  : early.removeAt(due);
            }
          }

          var frame = 0;
          Future<void> tick() async {
            await tester.pump(const Duration(milliseconds: 32));
            if (++frame % 4 == 0) {
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 2)),
              );
            }
            phaseTold(frame);
            for (final MapEntry(key: slot, value: health) in real().entries) {
              final before = realBefore[slot] ?? health;
              if (health > before) {
                owed[slot] = (owed[slot] ?? 0) + health - before;
              }
              realBefore[slot] = health;
              final shown = _shown(tester, slot);
              if (shown == null) continue;
              seen++;
              final last = shownBefore[slot] ?? shown;
              if (shown > last) {
                final up = shown - last;
                if (up > (owed[slot] ?? 0)) {
                  early.add((
                    slot: slot,
                    up: up,
                    frame: frame,
                    said:
                        'round ${now()['round']}: $slot goes from $last up '
                        'to $shown, really $health',
                  ));
                }
                owed[slot] = 0;
              }
              shownBefore[slot] = shown;
            }
          }

          Future<bool> until(bool Function() done) async {
            for (var i = 0; i < 1500 && !done(); i++) {
              if (now().isEmpty) return false;
              if (fast && i % 8 == 0 && hand().foesTurn) await hand().hurry();
              await tick();
            }
            return done();
          }

          for (var round = 1; round <= 4; round++) {
            if (!await until(() => hand().canRoll)) break;
            for (var i = 0; i < 6; i++) {
              await tick();
            }
            turns++;
            for (final MapEntry(key: slot, value: health) in real().entries) {
              final shown = _shown(tester, slot);
              if (shown != null && shown != health) {
                wrong.add(
                  '"Your turn", round $round: $slot shows $shown, '
                  'really $health',
                );
              }
            }
            await hand().roll();
            if (!await until(() => hand().canConfirm)) break;
            await hand().confirm();
            for (var i = 0; i < 6; i++) {
              await tick();
            }
          }
          wrong.addAll([for (final r in early) r.said]);
        } finally {
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 5));
          FlutterError.onError = onError;
        }
        expect(turns, greaterThan(1), reason: 'the fight never went round');
        expect(seen, greaterThan(200), reason: 'no health number was read');
        expect(wrong, isEmpty, reason: wrong.join('\n'));
      });
    }
  }
}
