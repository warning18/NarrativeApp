// The Heat record per calling (R6, docs/proposals/tower-round-core.md):
// TowerProgress.heatWonBy, raised by a win, saved, and filled from the old
// account-wide heatWon for a save from before it.

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

TowerRun _run(
  String calling,
  int heat, {
  TowerStatus status = TowerStatus.won,
}) =>
    TowerRun(
      seed: 1,
      raceId: 'human',
      professionId: calling,
      health: 10,
      status: status,
      heat: heat,
    );

void main() {
  group('a win', () {
    test('raises its calling\'s record only', () {
      final p = const TowerProgress().afterRun(_run('mage', 2));
      expect(p.heatWonByCalling('mage'), 2);
      expect(p.heatWonByCalling('warrior'), -1);
      expect(p.heatWonBy, {'mage': 2});
      expect(p.heatWon, 2);
    });

    test('a lower Heat does not lower it; a loss does not count', () {
      final p = const TowerProgress()
          .afterRun(_run('mage', 3))
          .afterRun(_run('mage', 1))
          .afterRun(_run('rogue', 4, status: TowerStatus.dead));
      expect(p.heatWonByCalling('mage'), 3);
      expect(p.heatWonByCalling('rogue'), -1);
      expect(p.heatWon, 3);
    });

    test('the account-wide heatWon is as before', () {
      final p = const TowerProgress()
          .afterRun(_run('mage', 3))
          .afterRun(_run('rogue', 1));
      expect(p.heatWon, 3, reason: 'a lower win elsewhere keeps the Heats');
      expect(p.heatWonBy, {'mage': 3, 'rogue': 1});
      expect(p.heatOpen, 4);
    });
  });

  group('the save', () {
    test('round-trips', () {
      final p = const TowerProgress()
          .afterRun(_run('mage', 3))
          .afterRun(_run('cleric', 0));
      final back = TowerProgress.fromJson(p.toJson());
      expect(back.heatWonBy, {'mage': 3, 'cleric': 0});
      expect(back.heatWon, 3);
    });

    test('a fresh record writes no heatWonBy', () {
      expect(const TowerProgress().toJson().containsKey('heatWonBy'), isFalse);
    });

    test('an old save fills every unlocked calling with its heatWon', () {
      final old = {
        'marks': 0,
        'runs': 4,
        'wins': 2,
        'heatWon': 3,
        'unlocked': ['cleric'],
      };
      final p = TowerProgress.fromJson(old);
      expect(p.heatWon, 3);
      expect(p.professions, {'warrior', 'mage', 'rogue', 'cleric'});
      expect(p.heatWonBy, {for (final c in p.professions) c: 3});
      expect(p.heatWonByCalling('ranger'), -1, reason: 'not unlocked');
    });

    test('an old save with no Heat won gets an empty record', () {
      final p = TowerProgress.fromJson({'marks': 5, 'runs': 2, 'wins': 0});
      expect(p.heatWon, -1);
      expect(p.heatWonBy, isEmpty);
    });

    test('a save that has heatWonBy is read as is, even empty', () {
      final kept = TowerProgress.fromJson({
        'wins': 3,
        'heatWon': 3,
        'heatWonBy': {'mage': 1},
      });
      expect(kept.heatWonBy, {'mage': 1});
      expect(kept.heatWon, 3);
      final empty = TowerProgress.fromJson({
        'wins': 3,
        'heatWon': 3,
        'heatWonBy': <String, dynamic>{},
      });
      expect(empty.heatWonBy, isEmpty);
      expect(empty.heatWon, 3);
    });

    test('a migrated save keeps the same Heats open', () {
      final old = TowerProgress.fromJson({'wins': 1, 'heatWon': 2});
      expect(old.heatOpen, 3);
      final again = TowerProgress.fromJson(old.toJson());
      expect(again.heatWonBy, old.heatWonBy);
      expect(again.heatOpen, 3);
    });
  });
}
