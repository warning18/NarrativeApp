# The Descent: lore, places, foes and events (a proposal, no build)

**Decided by the user (5 December 2026):** the name is **The Green Descent** /
**La Descente verte**; the bottom boss is **the Gardener** / **Le Jardinier**; the Descent is
**open from the start**, not after the first Tower win, so no line assumes the player has
climbed the Tower (see section 2); **Fever** is the Descent's *name* for Heat only, not a new
mechanic for now. Core will ask for the foes before its PR 3 and the events' text before PR 5.

Written by Narrative for the user's idea: a second mode that goes **down** into jungle-grown
Titan ruins, a branching map, the same core as the Ashen Tower. Words and ideas only; every
number and rule is Core's. Checked against `Cleaned_Narrative_DAG.json`, `chapters.json`,
`factions.json`, `biomes.json` and the Tower's strings.

## 1. Its name (decided)

| | EN | FR |
|---|---|---|
| The Tower | The Ashen Tower | La Tour de Cendre |
| **The Descent** | **The Green Descent** | **La Descente verte** |

"Green" is the Tower's opposite (ash, flame, cold) in one word, and « verte » reads as plainly
as « de Cendre » does.

## 2. Where it sits in the story

**The idea in four lines.** The Titans' age built **inverted towers**: not towers that rise, but
wells that go down into the stone, and the Dissidents' revolution dug them deeper. The Ashen
Tower is **one such well seen from the bottom**: its climb ends in open sky (the victory line
says so already: "No door, only sky"), and its lid is ash because the Lantern burned and sealed
it. The Green Descent is **a sister well the Lantern never reached**: the jungle took its roof,
roots went down the stair, and nobody sealed it. In the Tower you climb *out* of the abyss; in
the Descent you walk *in*, down the same kind of stair the other way.

**Open from the start.** The player may enter the Descent before ever seeing the Tower's top,
so the Descent never says "you have climbed out of one of these". It says it as a **rumour**:
a Scribes' Cellar inscription, a hunter's diary or a Penitent's saying tells of "a well in the
north that ends in open sky", and the player is left to wonder. A player who did win the
Tower reads the same line as a wink; a player who did not reads it as a story told by others.
Nothing in the Descent's text depends on either.

Why it fits what the game already says:

- **The Drowned Stair** (ch. 4) is the *small* inverted tower the player has already walked down;
  the Hollow Court at its foot is what the revolution became. The Descent is the large one.
- The game already has a **jungle** biome (`biomes.json`: "a road that has to be cut again by
  whoever walks it next", Jungle fever, strangler fig, caiman) and **no place on any map
  uses it**. The Descent can be that place, south of the last charted coast, where no chapter goes.
- The Tower's **Heat** (Embers, Smoke, Flame, Pyre, Ash) is the Lantern burning. The Descent
  calls the same thing **Fever** (the jungle's heat is wet, not dry): a **name only**, same
  numbers, same levels. I will write its five level names (EN and FR) when Core asks, in the
  green's words (a first itch, a sweat, a shiver, a delirium, the white sweats).

**The clans, in one line each** (they are the same six as the Tower's):
the Dominion wants the relics; the Vigil counts the dead who went below; the Compact asks the
way down and why; the Mire Courts feel at home in the green; the Salt Crows sell what comes
back up; the Ashen Penitents pray in the roots.

**What it must not do.** It must not explain the Void or the tear, and it does not name the
Titans' sleeper: a Titan is a continent. The bottom is a **chamber of stillness**, not an enemy.
Nothing here contradicts the DAG: the word "Titan" is in the game 0 times today, so the Descent
can introduce it through inscriptions, as a rumour, before any chapter names it.

## 3. Places along the way (eight kinds)

A branching map of 2-3 paths per depth, each node one of these:

| EN | FR | What it is |
|---|---|---|
| Overgrown Hall | La Salle envahie | A great hall under a green roof: fights among pillars and ferns |
| Root-choked Stair | L’Escalier aux racines | A narrow stair the roots have half-eaten: slow, one way at a time |
| Flooded Nave | La Nef noyée | Knee-deep water, light from above, things that swim |
| The Titan’s Hand | La Main du Titan | A colossal stone hand: each finger a path, the palm a rest |
| Hanging Gallery | La Galerie suspendue | Rope bridges across a hollow: a place for a check, not a fight |
| Scribes’ Cellar | La Cave des scribes | Walls of inscriptions (the lore place) |
| Bone Terrace | La Terrasse d’os | A shelf of Titan bone, home to the wardens |
| Glow Cistern | La Citerne luisante | A pool lit from below: a quiet, odd place (rest or reflection) |

## 4. Foes (an idea for the roster, no stats)

| Group | EN | FR |
|---|---|---|
| Beasts | Howler Pack; Jaguar; River Caiman; Leaf-cutter Swarm | Bande de hurleurs; Jaguar; Caïman du fleuve; Essaim de fourmis coupe-feuille |
| Plants | Strangler Fig; Thorn Liana | Figuier étrangleur; Liane épineuse |
| Ruin guardians | Moss Warden; Stone Sentinel; Glass Shepherd (already in the game) | Gardien de mousse; Sentinelle de pierre; Berger de verre |
| Titan relics | The Waking Finger; Lantern Husk | Le Doigt qui s’éveille; Coque de lanterne |
| People | Relic-hunters (Inquisition scavengers); Crow expedition | Chasseurs de reliques; Expédition des Corneilles |

Wardens (mid-depth): **the Bone Terrace's Keeper**; bottom boss: **the Gardener** (section 5). Foe kinds map onto the Tower's existing ones
(beast, construct, person, giant), so no new kind is needed.

## 5. The bottom boss (decided)

**The Gardener** / **Le Jardinier**: the last of the Dissidents, who dug down, never came up,
and has been tending the stillness for so long that the roots are part of him. He is not evil
and not the Titan; he keeps it asleep, and he does not want to be relieved. His line, in the
Tower's voice (like `tower_boss_line_30`): "He waits in the root chamber, and asks only that
you do not wake what he has watered."

## 6. Events suited to going down (ten)

| EN | FR | The idea |
|---|---|---|
| Lost path | Chemin perdu | The map shows two branches; the way you took was not the one you chose |
| Collapsing floor | Plancher qui cède | A fall to the next depth, hurt but quicker |
| Titan inscription | Inscription titanesque | Read it (a check): lore, a blessing or a curse |
| Strangler-fig fruit | Fruit du figuier | Eat it: heal, or a mauvais sort (Hex) |
| Rope bridge | Pont de cordes | A check: cross, or turn back to another branch |
| Beast’s den | Tanière | A cub among bones: spare it, or take the den’s hoard |
| Hunters’ camp | Camp de chasseurs | Trade, or an ambush |
| Mirror pool | Bassin-miroir | A hollow reflection offers a trade (never says what it is) |
| A seed falls | Une graine tombe | Plant it: a gift on a later depth |
| The last diary | Le dernier journal | An expedition’s end: a map, a warning, a debt |

## 7. What is left

Decided: the name, the Gardener, open from the start, Fever as a name. Still open: nothing
from my side. When Core asks I write, in this order: **the foes** (names, one line each, EN and
FR, before Core's PR 3), **the five Fever names**, then **the events' text** (before PR 5).
