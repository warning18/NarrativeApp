// The words of an effect (v2.10.312, fight_effect_info.dart): the general rule
// and the live impact on the fighter, said the same everywhere.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';
import 'package:narrative_data_app/widgets/fight_effect_info.dart';

void main() {
  test('a poison says what it takes next turn and for how long', () {
    expect(
      fightEffectImpact(AppLanguage.en, FightEffect.poison, n: 4, turns: 2),
      'Next turn: −4 HP · 2 turns left.',
    );
    expect(
      fightEffectRule(AppLanguage.en, FightEffect.poison),
      contains('start of each of its turns'),
    );
  });

  test('a weaken says how much it cuts of the fighter\'s own blow', () {
    expect(
      fightEffectImpact(
        AppLanguage.en,
        FightEffect.weaken,
        n: 30,
        turns: 3,
        damage: 10,
      ),
      'Its hits do −3 damage (−30%) · 3 turns left.',
    );
    // With no blow to cut it says the percent.
    expect(
      fightEffectImpact(AppLanguage.en, FightEffect.weaken, n: 30, turns: 3),
      'Its hits do −30% damage · 3 turns left.',
    );
  });

  test('a stun and a block, in both languages', () {
    expect(
      fightEffectImpact(AppLanguage.en, FightEffect.stun, turns: 1),
      'Skips its next turn · 1 turn(s) left.',
    );
    expect(
      fightEffectImpact(AppLanguage.fr, FightEffect.block, n: 3),
      'Bloque 3 dégâts du prochain coup.',
    );
    final body = fightEffectBody(AppLanguage.en, FightEffect.block, n: 3);
    expect(body, startsWith('Blocks 3 damage'));
    expect(body, contains('\n\n'));
    // An effect with no words says nothing rather than an empty line.
    expect(fightEffectBody(AppLanguage.en, FightEffect.info), '');
  });

  test('a slot is ready for Burn, which Core brings as a status', () {
    expect(
      fightEffectImpact(AppLanguage.en, FightEffect.burn, n: 3, turns: 2),
      'Next turn: −3 HP (fire) · 2 turns left.',
    );
    expect(fightEffectRule(AppLanguage.en, FightEffect.burn), isNotEmpty);
  });

  test('a burn says its next tick, and what the sky did to it', () {
    expect(
      fightEffectImpact(
        AppLanguage.en,
        FightEffect.burn,
        tick: const StatusTick(
          type: StatusEffectType.burn,
          base: 2,
          amount: 2,
          turnsLeft: 2,
        ),
      ),
      'Next turn: −2 HP (fire) · 2 turns left.',
    );
    const rain = StatusTick(
      type: StatusEffectType.burn,
      base: 2,
      amount: 1,
      turnsLeft: 2,
      reasons: ['weather_rain'],
    );
    expect(
      fightEffectImpact(AppLanguage.en, FightEffect.burn, tick: rain),
      'Next turn: −2 → −1 HP (Rain) · 2 turns left.',
    );
    expect(
      fightEffectImpact(AppLanguage.fr, FightEffect.burn, tick: rain),
      'Au prochain tour\u00a0: −2 → −1 PV (Pluie) · encore 2 tours.',
    );
    // A rain storm puts it out: said after the tick (#1826).
    const storm = StatusTick(
      type: StatusEffectType.burn,
      base: 2,
      amount: 1,
      turnsLeft: 1,
      reasons: ['weather_rain'],
      doused: true,
    );
    expect(
      fightEffectImpact(AppLanguage.en, FightEffect.burn, tick: storm),
      endsWith('The storm puts out every Burn after one tick.'),
    );
  });

  test('chill, charge and frozen say their stacks and what comes next', () {
    expect(
      fightEffectImpact(AppLanguage.en, FightEffect.chill, n: 2, max: 3),
      '2/3 chill: its hits do −20%; at 3 it freezes.',
    );
    expect(
      fightEffectImpact(AppLanguage.en, FightEffect.chill, n: 1, max: 2),
      '1/2 chill: its hits do −10%; at 2 it freezes.',
      reason: 'under snow it freezes at 2',
    );
    // A foe's Chill falls by one before it strikes (#1842).
    expect(
      fightEffectImpact(
        AppLanguage.en,
        FightEffect.chill,
        n: 2,
        max: 3,
        cutting: 1,
      ),
      '2/3 chill: its hits do −10%; at 3 it freezes.',
    );
    expect(
      fightEffectImpact(
        AppLanguage.en,
        FightEffect.chill,
        n: 1,
        max: 3,
        cutting: 0,
      ),
      '1/3 chill: one point fades before its next hit; at 3 it freezes.',
    );
    expect(
      fightEffectImpact(AppLanguage.en, FightEffect.shock, n: 2, max: 3),
      '2/3 charge: at 3 it discharges and loses its next turn.',
    );
    expect(
      fightEffectImpact(AppLanguage.en, FightEffect.frozen, turns: 1),
      'Loses its next turn · 1 turn(s) left.',
    );
    expect(
      fightEffectImpact(AppLanguage.fr, FightEffect.chill, n: 2, max: 3),
      '2/3 de froid\u00a0: ses coups font −20\u00a0%\u00a0; à 3 il gèle.',
    );
  });
}
