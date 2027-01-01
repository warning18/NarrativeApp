// The number that decides a goblin clan card (UX, 2.10.567): printed at the
// card's foot like the other cards', read from the rules (the kit the card
// makes, the machine's own constants), never typed in.
import '../../combat/goblin_machine.dart';
import '../../data/tower/tower_goblin_offers.dart';
import '../../data/tower/tower_run.dart';

/// What the card of [id] decides: its [value] and the key of its word (the
/// plural or singular by the value), or null when it has no number (the
/// Safety Filter's is a condition, not a figure).
({String value, String word})? towerGoblinCardNumber(TowerRun run, String id) {
  if (!run.goblinMachine) return null;
  final base = run;
  final before = towerGoblinKitOf(base);
  final after = towerGoblinKitOf(base.copyWith(goblinCards: [
    ...base.goblinCards,
    id,
  ]));
  final calling = run.professionId.isEmpty ? 'warrior' : run.professionId;
  GoblinMachine machine(GoblinKit kit, {String? as}) => GoblinMachine(
      calling: as ?? calling, parts: goblinTopParts, maxParts: 7, kit: kit);
  switch (id) {
    case goblinBiggerWorkshop:
      final d = after.maxParts - before.maxParts;
      return (
        value: '+$d',
        word: d == 1 ? 'goblin_cw_part' : 'goblin_cw_parts'
      );
    case goblinSteadyHands:
      final was = machine(before).riskNow;
      final now = machine(after).riskNow;
      if (was <= 0) return null;
      final cut = 1 - now / was;
      return (
        value: (cut - 1 / 3).abs() < .04 ? '−1/3' : '−${(cut * 100).round()} %',
        word: 'goblin_cw_risk'
      );
    case goblinSpareParts:
      return (value: '$goblinPartPrice', word: 'goblin_cw_coins');
    case goblinHeavierHead:
      final shot = machine(after, as: 'warrior').shotOf(backfired: false);
      if (shot.damage <= 0) return null;
      final r = shot.sweep / shot.damage;
      return (
        value: (r - .5).abs() < .03 ? '½' : '${(r * 100).round()} %',
        word: 'goblin_cw_others'
      );
    case goblinBiggerMagazine:
      return (value: '+$goblinMagazineParts', word: 'goblin_cw_parts');
    case goblinStickyMixture:
      return (value: '−$goblinStickyWeaken %', word: 'goblin_cw_blows');
    case goblinInkTank:
      final gained =
          GoblinMachine(calling: 'mage', parts: 1, maxParts: 7, kit: after)
              .spellCast();
      return (
        value: '+$gained',
        word: gained == 1 ? 'goblin_cw_part' : 'goblin_cw_parts'
      );
  }
  return null;
}
