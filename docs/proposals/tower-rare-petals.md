# Tower: petals only on rare gear (picture first, v2.10.153)

The user's wish (via the Manager): the falling petals on Tower gear cards only on
rare gear (or the highest tier we have); common cards stay plain.

Picture: `docs/ux-shots/round-petals/petals-rare-only-360.png` (left: today, a real
360 capture; right: the proposal, the same capture with the petals taken off the
common cards, drawn).

## What it is today
The floor's season (petals in spring, leaves in summer and autumn, flakes in
winter; `ink_seasons.dart`) falls over everything, so it lands on every card of the
hand alike.

## Proposal
- A gear card carries the season's pieces over it only when its item is **Rare** (or
  **Relic**, the tier above: Relic has no weapons, only some other slots). Common and
  Uncommon cards are registered like a panel, so the falling pieces go behind them
  (the existing "panel" rule, `ink_weather.dart`), and nothing rests on their top edge.
- The rest of the screen keeps the season as it is. Skill, spell, die, gift and loot
  cards other than gear are unchanged (they keep today's look) unless the user wants
  those too.
- Where the rarity comes from: the item's `rarity` field (Common 25, Uncommon 31,
  Rare 33, Relic 8 gear pieces).
- No rule or number changes; a look only. Reduce Motion unchanged.

## Questions for the user
1. Rare **and** Relic, or Rare only? (Relic is the top tier; Rare is the third of four.)
2. Do Uncommon cards stay plain (yes in the picture)?
3. Only gear cards, or every card with a rarity (skills and spells have one too)?
