# The three giants: names and lines (Tower and Descent only)

Final, the user's first picks (The Buried Watcher, The Hollow Crown, The Root-Crowned). The boss lines for floors 20 and 30 and the depth-18 line are in `app_strings.dart` on this branch; the win lines (`tower_win_boss_20`, `_30`, `descent_win_boss_18`) ship with the story-lines PR. Earlier: proposal, nothing changed. The story's own fights with Hesk Morrow, the
Sovereign and the Waking Finger stay exactly as they are; only the Tower and
the Descent show the new bodies. Names are mine to pick from; the Void, the
Tear and the Titans are never explained, only hinted. EN and FR, « vous ».

## 1. Tower floor 20: the half-crumbled head and hand in sand, one eye lit

| | EN | FR |
|---|---|---|
| **Name (pick)** | The Buried Watcher | Le Guetteur enseveli |
| Other | The Sand Colossus | Le Colosse de sable |
| **Line** (`tower_boss_line_20`) | It keeps the Great Hall under sand, one eye still lit, and asks only that you do not stop. | Il garde la Grande Salle sous le sable, un œil encore allumé, et ne demande qu’une chose\u00a0: que vous ne vous arrêtiez pas. |
| Win line (`tower_win_boss_20`) | The Buried Watcher closes its eye. The hall is only sand. | Le Guetteur enseveli ferme son œil. La salle n’est plus que du sable. |

"Colosse" is avoided: floor 25 already has a Colosse warden.

## 2. Tower floor 30: the hollow giant with a pale mask, the stair inside its chest

| | EN | FR |
|---|---|---|
| **Name (pick)** | The Hollow Crown | La Couronne creuse |
| Other | The Pale Mask | Le Masque pâle |
| **Line** (`tower_boss_line_30`) | The stair climbs through its empty chest, and the sand has not stopped pouring. | L’escalier monte dans sa poitrine vide, et le sable n’a pas cessé de couler. |
| Win line (`tower_win_boss_30`) | The Hollow Crown is down. The stair has nothing above it. | La Couronne creuse est tombée. L’escalier n’a plus rien au-dessus. |

"The Crown" is already the Tower's last band, so the name pays that word off:
« La Couronne vous a demandé de partir » (`tower_death_boss_2`) now reads as
this giant. The hint of the tear on this floor stays with the floor-10 line.

## 3. Descent depth 18: the stone Titan crowned with roots, gold in its cracks

| | EN | FR |
|---|---|---|
| **Name (pick)** | The Root-Crowned | Le Couronné de racines |
| Other | The Waking Giant | Le Géant qui s’éveille |
| **Line** (`descent_boss_line_18`, new) | Stone under a crown of roots, gold in every crack, only now remembering what it was. | De la pierre sous une couronne de racines, de l’or dans chaque fissure, qui se souvient à peine de ce qu’il fut. |
| Warden line, depth 18 (`descent_arrival_warden_line_18`) | The stone under the roots is waking: a long, hard fight. | La pierre sous les racines s’éveille\u00a0: un combat long et rude. |

If it becomes a boss (not a warden), it also needs a `descent_win_boss_18`:
"The Root-Crowned settles. The gold goes out, crack by crack." / « Le Couronné
de racines se pose. L’or s’éteint, fissure après fissure. »

## Lines that would contradict the new looks

Found by search in `app_strings.dart`, `enemies.json` and the Tower code:
- `tower_boss_line_20` and `tower_boss_line_30`: written for a man (Morrow) and for "a crown the tear wore first": replaced above.
- `tower_win_boss_20` and `_30` (the lines I added in the story-lines branch, not yet shipped): named Hesk Morrow and the Sovereign: replaced above. `tower_win_boss_*` for floors 10 and 12 are unaffected.
- My optional depth-18 warden line, "a finger at a time" (in `green-descent-words.md`, section G): replaced above.
- `tower_death_boss_1/2` ("What stood between you and the top…", "The Crown asked you to leave"): still true, and better with the Hollow Crown.
- Nothing in Vica's lines, the guide or the Tower map names Morrow, the Sovereign or the Finger.
- The foes' names on the fight page, the arrival panel and the end screen come from `enemies.json` (`enemyName`, `claimant_morrow`, `void_sovereign`, `descent_waking_finger`) and the story's fights read the same rows. **A Tower-only name needs a field from Core** (for example `towerName` / `towerName_fr` and a `towerDescription`, as the professions have), read only when the fight is a Tower or Descent one. I did not touch `enemies.json`.

## Win lines (ship with the giants' PR, after the story-lines PR 457)

457 ships first with neutral lines for floors 20 and 30 (`tower_win_boss_20`,
`_30`: "The hall is quiet. The stair goes on." / "Nothing above it now. The
stair is only a stair."). The giants' PR swaps them in place and adds the
depth-18 line:

| Key | EN | FR |
|---|---|---|
| `tower_win_boss_20` | The Buried Watcher closes its eye. The hall is only sand. | Le Guetteur enseveli ferme son œil. La salle n’est plus que du sable. |
| `tower_win_boss_30` | The Hollow Crown is down. The stair has nothing above it. | La Couronne creuse est tombée. L’escalier n’a plus rien au-dessus. |
| `descent_win_boss_18` (new, if depth 18 shows a win panel) | The Root-Crowned settles. The gold goes out, crack by crack. | Le Couronné de racines se pose. L’or s’éteint, fissure après fissure. |
