# Oaths v2: the words (EN and FR)

Updated 29 December for the five oaths (Penitents is set aside in
`tower_oath_terms.dart`) and Core's branch `claude/core-553`: the clan's die
comes with the oath's second step, not at the start, and the guardians that
raise the oath are floors 15 and 25 (Descent: depths 12 and 18). Floors are
`{n}` in the text, never typed. Numbers are not final: every figure is a
`{n}` slot Core fills.

For `docs/proposals/tower-oaths-v2.md` (Core). Each line is about 45 characters
or fewer. A `{n}` is the number Core fills (the level's figure), so no figure is
typed in the text; where the wording itself changes by level (Crows) there is one key per level. French uses a non-breaking space
(`\u00a0`) before `: ; ! ?`. The card already carries the labels "Gain" and
"Cost", so these are the sentences alone. No lore on the card.

Keys: `tower_oath_<clan>_gain` (Crows: `_gain_1/_2/_3`) and `tower_oath_<clan>_cost`;
`<clan>` = dominion, vigil, compact, mire, crows.

| key | EN | FR |
|---|---|---|
| dominion_gain | Your Attack faces hit +{n}. | Vos faces d’attaque frappent +{n}. |
| dominion_cost | One roll fewer each round. | Un lancer de moins par manche. |
| vigil_gain | Heal {n} at the start of each round. | Soin de {n} au début de chaque manche. |
| vigil_cost | Your hits deal {n} less. | Vos coups infligent {n} de moins. |
| compact_gain | Foes take {n}% of what you block. | Les ennemis subissent {n}\u00a0% de ce que vous bloquez. |
| compact_cost | Your hits deal {n} less. | Vos coups infligent {n} de moins. |
| compact_cost (variant) | Heal faces heal half as much. | Les faces de soin soignent deux fois moins. |
| mire_gain | Every hit you land poisons for {n}. | Chaque coup porté empoisonne de {n}. |
| mire_cost | Each fight starts with {n} poison on you. | Chaque combat commence avec {n} de poison sur vous. |
| crows_gain_1 | Your Momentum builds twice as fast. | Votre Élan monte deux fois plus vite. |
| crows_gain_2 | …and it holds through one hit. | …et il tient encore un coup. |
| crows_gain_3 | …and it holds through two hits. | …et il tient encore deux coups. |
| crows_cost | A hit you take ends your Momentum. | Un coup reçu brise votre Élan. |

(`crows_gain_2/_3` read as the growth of level 1. On the card, show the level's own full sentence: Crows level 2, « Votre Élan monte deux fois plus vite, et il tient encore un coup. » / "Your Momentum builds twice as fast, and it holds through one hit." The comma and the sentence join in code.)

## When it grows

- `tower_oath_grows`: EN "Your oath grows: {gain}" / FR « Votre serment grandit\u00a0: {gain} » — `{gain}` is the level's gain sentence without its final full stop.
- Floor panel, once sworn: `tower_oath_level`: EN "{clan} {level}" / FR « {clan} {level} » (level in Roman numerals I, II, III).
- Card footer: `tower_oath_grows_note`: EN "Grows at floors 15 and 25." / FR « Grandit aux étages 15 et 25. » (Descent: « aux profondeurs 15 et 25 », "at depths 15 and 25".)

## Notes
- Mire's cost says "poison on you": « de poison sur vous » avoids a gendered "empoisonné(e)".
- Vigil's cost slot `{n}` is always the number Core sets (1 today); if it never changes, the plain "Your hits deal one less." / « Vos coups infligent un de moins. » is also fine.
- Compact's cost is "half as much": if Core changes the fraction, reword.

## The start window and the die

- `tower_clan_sworn_hint` (start window), replacing "its die is in your bag from the first floor":
  EN "A clan that counts you as its own may take your oath before the climb. Its oath works at once; its die joins your bag after floor {n}'s guardian."
  FR « Un clan qui vous compte parmi les siens peut recevoir votre serment avant l’ascension. Son serment agit tout de suite\u00a0; son dé rejoint votre sac après le gardien de l’étage\u00a0{n}. »
  Descent twin `descent_clan_sworn_hint`: "...after depth {n}'s guardian." / « ...après le gardien de la profondeur\u00a0{n}. »
- `tower_oath_die_yours` (shown when the die arrives): EN "The clan's die is yours: it is in your bag." / FR « Le dé du clan est à vous\u00a0: il est dans votre sac. »
- `tower_oath_grows`: see above. Order: the grows line first, then the die line at the oath's second step.
- `tower_mastery_die_in_bag` ("In your bag from the first floor.") is the *calling's* mastery die, not the clan's: unchanged.

## The two missing log lines (QA's finding 7)

- `tower_oath_thorns_log` (`{name}` = the foe, `{n}` = damage sent back): EN "Your oath turns the blow back: {name} takes {n}." / FR « Votre serment renvoie le coup\u00a0: {name} subit {n}. »
- `tower_oath_mire_start_log` (`{n}` = poison): EN "The Mire marks you before the fight: {n} poison." / FR « Les Cours vous marquent avant le combat\u00a0: {n} de poison. »
