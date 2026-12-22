# Two small Tower texts, and the Kindler's Tower fire (drafts, original style)

For the manager (22 December 2026); nothing is built until the user reads it.

## 1. A fight resumed after the app was closed (Core's #1742)

Replaces `tower_fight_left` ("You left the fight: it counts as lost.") **in that case only**; leaving on purpose keeps its text. New key proposed: `tower_fight_resumed`.

| EN | FR |
|---|---|
| The app was closed mid-fight: it picks up again, with the same dice. | L’application a été fermée en plein combat : il reprend, avec les mêmes dés. |

(No participle depends on the hero.)

## 2. An honest "so close" line after a fall

New keys, UX-3 places them. `{enemy}` is the foe's bare name, as `{enemy} strikes first` already uses it; `{n}` is what was left. Never comforting falsely, no exclamation marks; the Tower's own dry voice (compare `tower_death_*`). Which variant shows is UX/Core's rule (the conditions are my suggestion).

| Case | EN | FR |
|---|---|---|
| Any foe, a few health left | {enemy} had {n} health left. | {enemy} avait encore {n} de santé. |
| Any foe, one more hit would have done it | One more hit, and {enemy} would have fallen: {n} health. | Un coup de plus, et {enemy} tombait : il lui restait {n} de santé. |
| Any foe, the fight was close | {enemy} was {n} health from falling. | {enemy} était à {n} de santé de tomber. |
| A boss | {enemy} stood on {n} health. The Tower keeps its own. | {enemy} tenait sur {n} de santé. La Tour garde les siens. |
| A boss | {enemy} lives on {n} health. You were that near. | {enemy} vit sur {n} de santé. Vous en étiez là. |
| A check failed by one point | The check failed by one point. One more, and it would have held. | Le jet a échoué d’un point. Un de plus, et il tenait. |

Notes: the slot is `{enemy}` (not `{foe}`) to match the existing strings; the foe's name has no article in the data, so each line puts it first. The check line has no slot.

## 3. For Core's 427: spells feed the Kindler's fire (to confirm with Core)

| Key | EN | FR |
|---|---|---|
| `watchfire_tip_tower` | Each face that heals or gives mana feeds a fire that takes blows first; so does a spell you cast. What is left at the round’s end burns the enemy ×2. | Chaque face qui soigne ou donne du mana nourrit un feu qui encaisse les coups d’abord, comme un sort lancé ; ce qu’il en reste à la fin de la manche brûle l’ennemi ×2. |
| the Kindler's `towerPlaystyle` | Heals and casts; a Watchfire that burns back | Soigne et lance des sorts ; un Feu de veille qui brûle en retour |

Also to reword once the rule is final: `practice_cleric_meter` (it lists what feeds the fire) and `starter_cleric_*` if a starter changes.
