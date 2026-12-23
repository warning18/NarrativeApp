# Rare merchants and the Hooded Stranger in the Green Descent

Docs only. Lines read from `app_strings.dart`. Only the lines that name the
stair, the Tower or a floor must change; the "stone" lines are optional (the
Descent has stone too, but its ground is mostly root and moss).
No key renamed: a Descent copy is `<key>_descent`, read when `run.isDescent`.

## Must change (the stair)

| Key | Tower EN | Descent EN | Descent FR |
|---|---|---|---|
| `tower_stranger_body` | A cloak spread on the stone, and on it things from no stair you know. He does not look up. | A cloak spread on the moss, and on it things from no way down you know. He does not look up. | Une cape étalée sur la mousse, et dessus des choses d’aucun chemin que vous connaissiez. Il ne lève pas les yeux. |

## Optional ("stone": fits a descent only as moss or root)

| Key | Descent EN | Descent FR |
|---|---|---|
| `tower_stranger_leave` | He folds the cloak without a sound. When you look back, there is only moss. | Il replie sa cape sans un bruit. Quand vous regardez derrière vous, il n’y a que de la mousse. |
| `tower_rare_skills_leave` | The nib stops, for the first time. Then the desk is only roots. | La plume s’arrête, pour la première fois. Puis le pupitre n’est plus que racines. |
| `tower_rare_dice_leave` | When you look back, there is only a loose end of thread on the root. | Quand vous regardez derrière vous, il ne reste qu’un bout de fil sur la racine. |
| `tower_rare_relics_body` | Candles in a ring on the moss, and in the ring, things that were once someone’s. He counts them without moving. | Des bougies en cercle sur la mousse, et dans le cercle, des choses qui furent à quelqu’un. Il les compte sans bouger. |

## Nothing to change

Names, greetings, `_bought` lines, the stranger’s greeting / blood line /
bought line, and `tower_rare_skills_body`, `tower_rare_dice_body`, and the
Scribe, Knot-Mender and Reliquarist names: none names the Tower, a floor or
the stair.

## Also check (not these lines)

The merchant's shared shop texts (`tower_merchant_body`, "Back to the stair")
already have Descent versions in `green-descent-words.md`; the rare merchants
and the Stranger should use those for their leave button.
