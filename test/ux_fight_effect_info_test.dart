// The words of an effect (v2.10.312, fight_effect_info.dart): the general rule
// and the live impact on the fighter, said the same everywhere.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';
import 'package:narrative_data_app/widgets/fight_effect_info.dart';

void main() {
  test('a poison says what it takes next turn and for how long', () {
    expect(
        fightEffectImpact(AppLanguage.en, FightEffect.poison, n: 4, turns: 2),
        'Next turn: −4 HP · 2 turns left.');
    expect(fightEffectRule(AppLanguage.en, FightEffect.poison),
        contains('start of each of its turns'));
  });

  test('a weaken says how much it cuts of the fighter\'s own blow', () {
    expect(
        fightEffectImpact(AppLanguage.en, FightEffect.weaken,
            n: 30, turns: 3, damage: 10),
        'Its hits do −3 damage (−30%) · 3 turns left.');
    // With no blow to cut it says the percent.
    expect(
        fightEffectImpact(AppLanguage.en, FightEffect.weaken, n: 30, turns: 3),
        'Its hits do −30% damage · 3 turns left.');
  });

  test('a stun and a block, in both languages', () {
    expect(fightEffectImpact(AppLanguage.en, FightEffect.stun, turns: 1),
        'Skips its next turn · 1 turn(s) left.');
    expect(fightEffectImpact(AppLanguage.fr, FightEffect.block, n: 3),
        'Bloque 3 dégâts du prochain coup.');
    final body = fightEffectBody(AppLanguage.en, FightEffect.block, n: 3);
    expect(body, startsWith('Blocks 3 damage'));
    expect(body, contains('\n\n'));
    // An effect with no words says nothing rather than an empty line.
    expect(fightEffectBody(AppLanguage.en, FightEffect.info), '');
  });

  test('a slot is ready for Burn, which Core brings as a status', () {
    expect(fightEffectImpact(AppLanguage.en, FightEffect.burn, n: 3, turns: 2),
        'Next turn: −3 HP (fire) · 2 turns left.');
    expect(fightEffectRule(AppLanguage.en, FightEffect.burn), isNotEmpty);
  });
}
