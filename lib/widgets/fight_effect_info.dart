// The words of an effect, said once (v2.10.312, the user: a glossary pop-in
// for every effect icon, and the live impact on the fighter it sits on): the
// general rule ("Poison: loses health at the start of each of its turns...")
// and the impact now ("Next turn: -4 HP, 2 turns left"). The icons' pop-ins,
// the die sheet's legend and the fighters' plates all read these.
import '../combat/element_stacks.dart' show chillPercentPerStack;
import '../combat/status_effect.dart'
    show StatusEffect, StatusEffectType, StatusTick, statusSourceElectricity;
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart' show trFor;
import 'fight_effect_icons.dart' show FightEffect;

/// The chip of a stun: the electric one when Shock set it (v2.10.334), the
/// plain bolt for every other stun (a bash).
FightEffect stunChipOf(StatusEffect stun) =>
    stun.type == StatusEffectType.stun && stun.source == statusSourceElectricity
        ? FightEffect.shocked
        : FightEffect.stun;

/// The general rule of [effect], or '' when it has none here.
String fightEffectRule(AppLanguage lang, FightEffect effect) =>
    switch (effect) {
      FightEffect.poison => trFor(lang, 'gloss_poison'),
      FightEffect.burn => trFor(lang, 'gloss_burn'),
      FightEffect.stun => trFor(lang, 'gloss_stun'),
      FightEffect.shocked => trFor(lang, 'gloss_shocked'),
      FightEffect.weaken => trFor(lang, 'gloss_weaken'),
      FightEffect.block => trFor(lang, 'gloss_block'),
      _ => '',
    };

/// What [effect] does to the fighter now: [n] its strength (a poison's damage,
/// a weaken's percent, a block's points), [turns] what is left of it, and
/// [damage] the fighter's own blow (a weaken then says how much it cuts).
/// [cutting] the Chill stacks left when the fighter strikes (a foe's falls by
/// one first), [n] unless said. '' for an effect with no number to say.
String fightEffectImpact(
  AppLanguage lang,
  FightEffect effect, {
  int n = 0,
  int turns = 0,
  int damage = 0,
  int max = 3,
  int? cutting,
  StatusTick? tick,
}) {
  String fill(String key, Map<String, String> values) {
    var out = trFor(lang, key);
    values.forEach((k, v) => out = out.replaceAll('{$k}', v));
    return out;
  }

  switch (effect) {
    case FightEffect.poison:
      return fill('impact_poison', {'n': '$n', 'turns': '$turns'});
    case FightEffect.burn:
      final storm =
          tick?.doused ?? false ? ' ${trFor(lang, 'impact_burn_storm')}' : '';
      if (tick != null && tick.reasons.isNotEmpty) {
        // The sky changed the tick (rain halves it): "−2 → −1 HP (Rain)".
        return '${fill('impact_burn_sky', {
              'from': '${tick.base}',
              'n': '${tick.amount}',
              'why': tick.reasons.map((r) => trFor(lang, r)).join(', '),
              'turns': '${tick.turnsLeft}'
            })}$storm';
      }
      return '${fill('impact_burn', {
            'n': '${tick?.amount ?? n}',
            'turns': '${tick?.turnsLeft ?? turns}'
          })}$storm';
    case FightEffect.chill:
      // n stacks out of max: each cuts its hits, at max it freezes.
      final left = cutting ?? n;
      return fill(left > 0 ? 'impact_chill' : 'impact_chill_fades', {
        'n': '$n',
        'max': '$max',
        'cut': '${left * chillPercentPerStack}',
      });
    case FightEffect.shock:
      return fill('impact_shock', {'n': '$n', 'max': '$max'});
    case FightEffect.frozen:
      return fill('impact_frozen', {'turns': '$turns'});
    case FightEffect.stun:
    case FightEffect.shocked:
      return fill('impact_stun', {'turns': '$turns'});
    case FightEffect.weaken:
      final cut = damage > 0 ? (damage * n / 100).round() : 0;
      return cut > 0
          ? fill('impact_weaken_dmg', {
              'd': '$cut',
              'n': '$n',
              'turns': '$turns',
            })
          : fill('impact_weaken', {'n': '$n', 'turns': '$turns'});
    case FightEffect.block:
      return fill('impact_block', {'n': '$n'});
    default:
      return '';
  }
}

/// The pop-in's body: the impact now, then the general rule under it.
String fightEffectBody(
  AppLanguage lang,
  FightEffect effect, {
  int n = 0,
  int turns = 0,
  int damage = 0,
  int max = 3,
  StatusTick? tick,
}) {
  final impact = fightEffectImpact(
    lang,
    effect,
    n: n,
    turns: turns,
    damage: damage,
    max: max,
    tick: tick,
  );
  final rule = fightEffectRule(lang, effect);
  return [
    if (impact.isNotEmpty) impact,
    if (rule.isNotEmpty) rule,
  ].join('\n\n');
}
