# Oaths v2: the words (EN and FR)

For `docs/proposals/tower-oaths-v2.md` (Core). Each line is about 45 characters
or fewer. A `{n}` is the number Core fills (the level's figure), so no figure is
typed in the text; where the wording itself changes by level (Compact, Crows,
Penitents) there is one key per level. French uses a non-breaking space
(`\u00a0`) before `: ; ! ?`. The card already carries the labels "Gain" and
"Cost", so these are the sentences alone. No lore on the card.

Keys: `tower_oath_<clan>_gain` (or `_gain_1/_2/_3`) and `tower_oath_<clan>_cost`;
`<clan>` = dominion, vigil, compact, mire, crows, penitents.

| key | EN | FR |
|---|---|---|
| dominion_gain | Your Attack faces hit +{n}. | Vos faces d’attaque frappent +{n}. |
| dominion_cost | One roll fewer each round. | Un lancer de moins par manche. |
| vigil_gain | Heal {n} at the start of each round. | Soin de {n} au début de chaque manche. |
| vigil_cost | Your hits deal {n} less. | Vos coups infligent {n} de moins. |
| compact_gain_1 | Foes take half of what you block. | Les ennemis subissent la moitié de ce que vous bloquez. |
| compact_gain_2 | Foes take two thirds of what you block. | Les ennemis subissent les deux tiers de ce que vous bloquez. |
| compact_gain_3 | Foes take all of what you block. | Les ennemis subissent tout ce que vous bloquez. |
| compact_cost | Heal faces heal half as much. | Les faces de soin soignent deux fois moins. |
| mire_gain | Every hit you land poisons for {n}. | Chaque coup porté empoisonne de {n}. |
| mire_cost | Each fight starts with {n} poison on you. | Chaque combat commence avec {n} de poison sur vous. |
| crows_gain_1 | Your Momentum builds twice as fast. | Votre Élan monte deux fois plus vite. |
| crows_gain_2 | …and it holds through one hit. | …et il tient encore un coup. |
| crows_gain_3 | …and it holds through two hits. | …et il tient encore deux coups. |
| crows_cost | A hit you take ends your Momentum. | Un coup reçu brise votre Élan. |
| penitents_gain_1 | Spells cost no mana. | Les sorts ne coûtent pas de mana. |
| penitents_gain_2 | Spells cost no mana and have +{n} power. | Les sorts sont gratuits et ont +{n} de puissance. |
| penitents_cost | Each spell costs you {n} health. | Chaque sort vous coûte {n} de santé. |

(`crows_gain_2/_3` and `penitents_gain_2/_3` read as the growth of level 1.
On the card, show the level's own full sentence: for Crows level 2, « Votre
Élan monte deux fois plus vite, et il tient encore un coup. » / "Your Momentum
builds twice as fast, and it holds through one hit." A comma and the sentence
join in code. For Penitents the same `penitents_gain_2` serves levels 2 and 3
with a different `{n}`.)

## When it grows

- `tower_oath_grows`: EN "Your oath grows: {gain}" / FR « Votre serment grandit\u00a0: {gain} » — `{gain}` is the level's gain sentence without its final full stop.
- Floor panel, once sworn: `tower_oath_level`: EN "{clan} {level}" / FR « {clan} {level} » (level in Roman numerals I, II, III).
- Card footer: `tower_oath_grows_note`: EN "Grows at floors 15 and 25." / FR « Grandit aux étages 15 et 25. » (Descent: « aux profondeurs 15 et 25 », "at depths 15 and 25".)

## Notes
- Mire's cost says "poison on you": « de poison sur vous » avoids a gendered "empoisonné(e)".
- Vigil's cost slot `{n}` is always the number Core sets (1 today); if it never changes, the plain "Your hits deal one less." / « Vos coups infligent un de moins. » is also fine.
- Compact's cost is "half as much": if Core changes the fraction, reword.
