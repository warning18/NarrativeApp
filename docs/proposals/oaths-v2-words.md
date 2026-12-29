# Oaths v2: the words (EN and FR)

For `docs/proposals/tower-oaths-v2.md` (Core) and the likely final set
(manager, 29 December: the user still has to say yes). Five oaths; Penitents
is set aside. Every figure is a `{n}` slot Core fills (steps I, II, III), so
no number is typed in the text. Floors 15 and 25 raise the oath (Descent:
depths 12 and 18). The card already carries the labels "Gain" and "Cost", so
these are the sentences alone. French uses a non-breaking space (`\u00a0`)
before `: ; ! ?` and `%`. No lore on the card. Keys: `tower_oath_<clan>_gain`,
`tower_oath_<clan>_cost` (Crows gain has one key per step).

## The five cards (gain · cost)

| key | EN | FR |
|---|---|---|
| dominion_gain | Attacks deal +{n}, skills +{m}. | Les attaques infligent +{n}, les compétences +{m}. |
| dominion_cost | One roll fewer each round. | Un lancer de moins par manche. |
| vigil_gain | Heal {n} at the start of each round. | Soin de {n} au début de chaque manche. |
| vigil_cost | Your hits deal {n} less. | Vos coups infligent {n} de moins. |
| compact_gain (the Riposte) | What you block, you strike back with on your next hit: {n}%. | Ce que vous bloquez, vous le rendez au prochain coup\u00a0: {n}\u00a0%. |
| compact_cost | Your hits deal {n} less. | Vos coups infligent {n} de moins. |
| mire_gain | Your hits add {n} poison to the foe, up to {max}. | Vos coups ajoutent {n} de poison à l’ennemi, jusqu’à {max}. |
| mire_cost | Each fight starts with {n} poison on you. | Chaque combat commence avec {n} de poison sur vous. |
| crows_gain_1 | Your Momentum builds twice as fast and survives the first hit you take each fight. | Votre Élan monte deux fois plus vite et survit au premier coup reçu à chaque combat. |
| crows_gain_2 | Your Momentum builds twice as fast and survives the first two hits you take each fight. | Votre Élan monte deux fois plus vite et survit aux deux premiers coups reçus à chaque combat. |
| crows_gain_3 | Your Momentum builds twice as fast and survives the first three hits you take each fight. | Votre Élan monte deux fois plus vite et survit aux trois premiers coups reçus à chaque combat. |
| crows_cost | After that, a hit ends it. | Ensuite, un coup le brise. |

(If a line is too long on the card, the short forms: Compact gain "Block now, strike back next hit: {n}%." / « Bloquez, rendez au prochain coup\u00a0: {n}\u00a0%. ».)

## The fight log

| key | EN | FR |
|---|---|---|
| tower_oath_riposte_stored_log (after each blocked blow; {n} = the total waiting) | Riposte stored: +{n} on your next hit. | Riposte en réserve\u00a0: +{n} au prochain coup. |
| tower_oath_riposte_struck_log | Riposte! +{n} damage. | Riposte\u00a0! +{n} dégâts. |
| tower_oath_mire_start_log | The Mire marks you before the fight: {n} poison. | Les Cours vous marquent avant le combat\u00a0: {n} de poison. |
| tower_oath_blow_log | Your oath adds {n} to the blow. | Votre serment ajoute {n} au coup. |

(`tower_oath_riposte_struck_log` replaces the old `tower_oath_thorns_log`; if
Core keeps that key, same text. "Blow with oath" is the line for Dominion's +n
or any gain that adds to a blow; the Vigil and Compact costs are told on the
card, not in the log.)

## When it grows

- `tower_oath_grows` (the notice after the guardian of floor 15 and of floor 25): EN "Your oath grows: {gain}" / FR « Votre serment grandit\u00a0: {gain} » — `{gain}` is that step's gain sentence without its final full stop.
- `tower_oath_grows_note` (card footer): EN "Grows after floors {a} and {b}." / FR « Grandit après les étages {a} et {b}. » (Descent: "after depths" / « après les profondeurs »).
- Floor panel once sworn, `tower_oath_level`: EN "{clan} {level}" / FR « {clan} {level} » (level in I, II, III).

## The start window and the die

- `tower_clan_sworn_hint`, replacing "its die is in your bag from the first floor":
  EN "A clan that counts you as its own may take your oath before the climb. Its oath works at once; its die joins your bag after floor {n}'s guardian."
  FR « Un clan qui vous compte parmi les siens peut recevoir votre serment avant l’ascension. Son serment agit tout de suite\u00a0; son dé rejoint votre sac après le gardien de l’étage\u00a0{n}. »
  Descent twin `descent_clan_sworn_hint`: "...after depth {n}'s guardian." / « ...après le gardien de la profondeur\u00a0{n}. »
- `tower_oath_die_yours`: EN "The clan's die is yours: it is in your bag." / FR « Le dé du clan est à vous\u00a0: il est dans votre sac. »
- `tower_mastery_die_in_bag` ("In your bag from the first floor.") is the *calling's* mastery die: unchanged.

## Two fight tooltips

- `tower_oath_tip_riposte`: EN "Riposte: what you block is added to your next hit." / FR « Riposte\u00a0: ce que vous bloquez s’ajoute à votre prochain coup. »
- `tower_oath_tip_momentum`: EN "Momentum: builds with every strike you land. Enough hits taken break it." / FR « Élan\u00a0: monte à chaque coup porté. Assez de coups reçus le brisent. »

## Dominion and Crows, as read on the cards

- Dominion: `{n}` = the Attack bonus (+1/+2/+3), `{m}` = the Skill bonus (+1/+1/+2): both are Core's figures; "Attacks deal +2, skills +1" is what step II reads.
- Crows: the gain says how many hits Momentum survives (one, two, three); the cost is what comes after. Core's rule: the first N hits you take in a fight do not end Momentum (counted per fight, not per build); after those, each hit taken ends it.
