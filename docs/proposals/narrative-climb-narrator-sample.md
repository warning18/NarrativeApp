# The climb narrator: a sample (draft, not wired)

For `docs/proposals/narrative-deep-review.md`, item T2. Ten lines to show
the voice: a warden, a third beginning, a fork, two deaths (calling × heat),
one victory and one foe line. Draft only; no keys exist yet and nothing is
wired. Short, in the Tower's voice, no tunable figures (`{n}` is the floor,
`{clan}` the full name from `nameFor`). French is in « vous », with no
gendered participle, and the spaces before `: ; ! ?` are non-breaking.

| Where | Suggested key | EN | FR |
|---|---|---|---|
| Warden arrives (floor 5, 15, 25) | `tower_warden_line_5` | Something keeps this landing. It has kept it a long time. | Quelque chose garde ce palier. Depuis longtemps. |
| Warden beaten | `tower_warden_down` | It steps aside. The stair does not thank you. | Il s’écarte. L’escalier ne vous remercie pas. |
| Warden, floor 15 (The Cold Hearth) | `tower_warden_line_15` | The hearth is cold, and still someone guards it. | L’âtre est froid, et pourtant quelqu’un le garde. |
| Third begins, floor 11 (past the Gatehouse) | `tower_third_2` | Past the gatehouse the stair stops being polite. | Passé le corps de garde, l’escalier cesse d’être poli. |
| Fork (above the doors' title) | `tower_door_lead_a` | The stair divides. It never says which way is kind. | L’escalier se divise. Il ne dit jamais quelle voie est clémente. |
| Fork, second wording | `tower_door_lead_b` | The wall watches which way you trust. | Le mur regarde la voie à laquelle vous vous fiez. |
| Death: warrior, plain climb | `tower_death_warrior_plain` | You fought every step. The stair only had to wait. Floor {n}. | Vous avez combattu chaque marche. L’escalier n’avait qu’à attendre. Étage {n}. |
| Death: mage, Pyre or Ash | `tower_death_mage_hot` | The heat took the rest. Your light went out first. Floor {n}. | La chaleur a pris le reste. Votre lumière s’est éteinte la première. Étage {n}. |
| Victory: sworn to a clan | `tower_victory_sworn` | The roof, and no one left to bar it. The word will reach {clan}. | Le toit, et plus personne pour le barrer. La nouvelle atteindra {clan}. |
| Boss foe line (floor 20) | `tower_boss_foe_20` | “Climb. I will still be here.” | « Montez. Je serai encore là. » |

## How it would be used

- **Warden and boss lines** show where `tower_boss_line_N` shows now, one per
  warden floor (5, 15, 25) and a second line on the win.
- **Thirds** (floors 1, 11, 21) show once, on arrival, above the floor name.
- **Fork lines** replace nothing: they sit above "Three doors", and the two
  wordings alternate by fork.
- **Death and victory** pick a line by calling, then by heat (plain, or
  Pyre and Ash); a calling with no line of its own falls back to today's
  `tower_death` and `tower_victory`, so a line missing is never a blank.
- Needs a picture first for where each sits (UX); no Core change.

Note: the rules 12 data (`tower_doors.dart`) deals three doors at every fork, so "Three doors" (`tower_door_title`) is true as shipped. The two fork lines above carry no count in case a fork ever shows fewer.
