# The Tower's foreseeable weather: words (part 1 and 4 final; 2 and 3 wait)

Proposal, no code. EN and FR, « vous », « ennemis » (never « adversaires »),
no figure in the text (`{n}` slots), as short as the picture
(`docs/maps/ux-consistency/mockup-weather.png` on `claude/maps-2`) needs.

Status, from Core-2: today's skies and their effects are being replaced for
new climbs, so the effect lines (2) and Vica's tips (3) wait for the final
pairs. The line (1) and the four fight conditions (4) do not depend on them.

## 1. The line (final)

The sky's name comes from the existing `weather_*` keys (Rain / Pluie, Fog /
Brouillard, Dust / Poussière, Ash fall / Pluie de cendres, Snow / Neige,
Clear / Ciel dégagé).

| Key (suggested) | EN | FR |
|---|---|---|
| `tower_forecast_until` | {sky} until floor {n}, then {next} | {sky} jusqu’à l’étage {n}, puis {next} |
| `tower_forecast_last` (the last stretch, nothing after it) | {sky} to the top | {sky} jusqu’au sommet |
| In the Green Descent (same, with depth) `descent_forecast_until` | {sky} until depth {n}, then {next} | {sky} jusqu’à la profondeur {n}, puis {next} |

Examples: "Rain until floor 5, then clear" / « Pluie jusqu’à l’étage 5, puis ciel
dégagé ». The sky names are lower-cased inside the line in English ("then
clear") and in French; UX lower-cases the first letter of `{next}`.

## 2. Effects (waits for the final pairs)

Format, so UX can build it now: "{good} · {bad}", each with a `{n}` slot:
"Healing +{n}% · Fire −{n}%" / « Soins +{n}\u00a0% · Feu −{n}\u00a0% ». The
words per effect are already in the game: Fire / Feu, Ice / Glace, Water / Eau,
Wind / Vent, Lightning / Foudre, Healing / Soins. Core-2 says each weather will
give one good and one bad thing, and that the things, not only the figures,
may change: I write nothing more until the list is settled.

## 3. Vica by the fire (waits)

One line per sky (rain, fog, dust, ash, snow), only when the next weather is a
hard one, each with a tip true in play. Core-2: no sky is "simply hard" any
more, and the effects are still being measured. I will write them from the
final list, in her voice ("Woof!" / « Wouf\u00a0! »), cheerful, one sentence
and one tip.

## 4. The four fight conditions as red tags (final)

Under 30 characters, « ennemis ». They exist in any fight, Tower included
(25% of fights, one at most; `battlefield_condition.dart`). Their names are
the existing `condition_*` keys; these are the short tags beside them.
Suggested keys `condition_*_tag`.

| Condition | Tag EN | Tag FR | What it does (Core-2) |
|---|---|---|---|
| Ambush | Foes strike first | Les ennemis frappent d’abord | foes take a turn before your first roll; nothing readable in round 1; never on floors 1 to 3 |
| Darkness (Dark) | Foes harder to read | Ennemis plus durs à lire | each foe's intent reads one step worse |
| High Ground | Your blocks +{n}% | Vos blocages +{n}\u00a0% | everything you block with is worth more, faces and spells |
| Shrine | Your heals +{n}% | Vos soins +{n}\u00a0% | every heal is worth more: faces, spells and potions |
| (Cramped, only against three foes or more) | Only {n} foes reach you | {n} ennemis vous atteignent | two of them act each round |

EN lengths: 17, 19, 17, 16 and 23 characters; FR: 28, 25, 18, 16 and 24.
Ambush's FR is the longest: if it overflows, « Ils frappent d’abord » (21).
