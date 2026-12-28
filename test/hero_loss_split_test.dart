// The hero's told loss in its parts (QA's newcomer review, finding 5): the
// plate's "-N" is always the told blows (as the foes' plates show them, before
// his defences), less what his Block and armour take, plus the poison or burn
// that ticks as the round opens. Read on every frame of a real Tower fight
// against a foe whose every blow poisons (Plague Bite), so the tick is met.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart'
    show FightHeroPlate;
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'support/tower_foes_turn.dart';

void main() {
  testWidgets('the plate\'s loss is blow - blocked + tick', (tester) async {
    final foes =
        jsonDecode(File('assets/gamedata/enemies.json').readAsStringSync())
            as Map<String, dynamic>;
    addTearDown(() => closeFoesApp(tester));
    final fight = await openFoesFight(tester,
        floor: foesPlainFloor,
        ambush: false,
        extraPrefs: {
          'combat_dice_speed': 'quad',
          'gamedb_enemies': jsonEncode({
            for (final e in foes.entries)
              e.key: {
                ...(e.value as Map<String, dynamic>),
                'maxHealth': 400,
                'skillMoves': [
                  {
                    'skillID': 'plague_bite',
                    'condition': 'Chance',
                    'requiredElement': 'None',
                    'chance': 100,
                    'healthThreshold': 0,
                    'priority': 1,
                  }
                ],
              },
          }),
        });
    var read = 0, ticked = 0, blocked = 0;
    void check() {
      final plates = find.byType(FightHeroPlate).evaluate();
      final split = debugHeroLossSplit;
      if (plates.isEmpty || split == null) return;
      final shown = (plates.first.widget as FightHeroPlate).incoming;
      if (shown == 0 && split.blow == 0 && split.tick == 0) return;
      read++;
      expect(split.blow - split.blocked + split.tick, shown,
          reason: 'blow ${split.blow} blocked ${split.blocked} '
              'tick ${split.tick}');
      expect(split.blocked, inInclusiveRange(0, split.blow));
      if (split.tick > 0) {
        ticked++;
        expect(split.tickKind, StatusEffectType.poison);
      } else {
        expect(split.tickKind, isNull);
      }
      if (split.blocked > 0) blocked++;
    }

    for (var hand = 0; hand < 3; hand++) {
      for (var i = 0; i < 60; i++) {
        await fight.step();
        check();
      }
      await fight.playHand();
      check();
    }
    expect(read, greaterThan(10));
    expect(ticked, greaterThan(0), reason: 'the poison never ticked on it');
    expect(blocked + ticked, greaterThan(0));
  }, timeout: const Timeout(Duration(minutes: 4)));
}
