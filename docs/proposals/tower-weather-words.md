# The Tower's foreseeable weather: words (all four parts final)

Proposal, no code. EN and FR, « vous », « ennemis » (never « adversaires »),
no figure in the text (`{n}` slots), as short as the picture
(`docs/maps/ux-consistency/mockup-weather.png` on `claude/maps-2`) needs.

Status: the weather effects were approved by the user, so parts 2 and 3 are
written from that list (rain, fog, dust, ash, snow). Numbers stay in slots.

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

## 2. Effects (final, from the user's approved list)

"Strikes" = the Attack and Skill faces, not spells. The word the player
already knows is **blows** ("heavy blow", « coup lourd », « coups »): "Your
blows" / « Vos coups ». The foes' are "Foes' blows" / « Coups ennemis ». Good
thing first, bad thing second, each number a `{n}` slot (Core-2: the numbers
will change). The key is one per sky, `weather_tower_<sky>_effect`.

| Sky | EN | FR |
|---|---|---|
| Rain | Healing +{n}% · Fire and Burn −{n}% | Soins +{n}\u00a0% · Feu et Brûlure −{n}\u00a0% |
| Fog | Foes' blows −{n}% · their next move hidden | Coups ennemis −{n}\u00a0% · leur prochain coup caché |
| Dust | Your blows +{n}% · foes' blows +{n}% | Vos coups +{n}\u00a0% · coups ennemis +{n}\u00a0% |
| Ash | Your blows +{n}% · Healing −{n}% | Vos coups +{n}\u00a0% · Soins −{n}\u00a0% |
| Snow | Foes' blows −{n}% · your blows −{n}% | Coups ennemis −{n}\u00a0% · vos coups −{n}\u00a0% |

## 3. Vica by the fire (for the user to read before release)

Vica speaks only when the **next** weather is a hard one. My proposal for
which skies are hard, by what the bad half costs the player:
- **Hard (she speaks): Fog, Ash, Snow.** Fog hides the foes' next move (you cannot plan), Ash cuts healing (the player's safety net), Snow cuts your own blows (fights run longer).
- **Not hard (she stays quiet): Rain, Dust.** Rain gives healing and only costs fire; Dust makes the foes hit a little harder, but so do you.
If the user wants her to speak for all five, the Rain and Dust lines are below.

Each line is her voice (cheerful, first person, "Woof!" / « Wouf\u00a0! »), one
sentence and one tip that is true whatever the numbers become. Keys
`vica_weather_<sky>`.

| Sky | EN | FR |
|---|---|---|
| Fog (hard) | Woof! Fog ahead: neither of us will see their next move. Come in with health to spare. | Wouf\u00a0! Du brouillard devant\u00a0: ni vous ni moi ne verrons leur prochain coup. Entrez avec de la santé en réserve. |
| Ash (hard) | Woof! Ash ahead: healing is weaker there. Mend before it falls, not in it. | Wouf\u00a0! De la cendre devant\u00a0: on y soigne moins. Soignez-vous avant qu'elle tombe, pas dedans. |
| Snow (hard) | Woof! Snow ahead: your blows are weaker in it, so the fights run long. Bring your health and your patience. | Wouf\u00a0! De la neige devant\u00a0: vos coups y sont plus faibles, les combats s'allongent. Gardez votre santé, et votre patience. |
| Rain (only if wanted) | Woof! Rain ahead: good for healing, bad for fire. Leave the flames for later. | Wouf\u00a0! De la pluie devant\u00a0: bonne pour soigner, mauvaise pour le feu. Gardez les flammes pour plus tard. |
| Dust (only if wanted) | Woof! Dust ahead: you hit harder there, and so do they. Finish them quick. | Wouf\u00a0! De la poussière devant\u00a0: vous frappez plus fort, eux aussi. Finissez-en vite. |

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

## 5. Storms in the forecast (draft; Core-2 confirms the cases)

A storm floor is a guardian's floor under rain (floors 5 and 10: a
thunderstorm) or under dust (15 and 20: a sandstorm); from the code
(`tower_weather.dart`, `field_anomaly.dart`), a storm is not forced any more:
it comes about 1 climb in 5 (rain) and 1 in 7 (dust). The forecast says it
before the floor. At most two lines at 360 px. The user's own example:
« Pluie jusqu'à l'étage 5, orage au gardien ».

Storm words (`{storm}`): thunderstorm / orage; sandstorm / tempête de sable.

| Key (suggested) | Case | EN | FR |
|---|---|---|---|
| `tower_forecast_until_storm` | the sky, then a storm at its guardian, nothing after | {sky} until floor {n}, {storm} at the guardian | {sky} jusqu’à l’étage {n}, {storm} au gardien |
| `tower_forecast_until_storm_then` | the storm, then another sky follows | {sky} until floor {n}, {storm} at the guardian, then {next} | {sky} jusqu’à l’étage {n}, {storm} au gardien, puis {next} |

If the guardian's storm is the last floor of the stretch and the next sky
starts right after, the second form says it all in two lines.

What the storm does, if the box has room (a second line under the first;
numbers from `field_anomaly.dart`, so slots; from the second round, for three
rounds, per `towerStormAnomalyOf`):

| Key (suggested) | EN | FR |
|---|---|---|
| `tower_storm_thunderstorm_effect` | Rounds 2 to 4: lightning +{a}%, Fire −{b}%, and each round a bolt strikes one fighter for {c}% of their health. | Manches 2 à 4\u00a0: foudre +{a}\u00a0%, Feu −{b}\u00a0%, et chaque manche un éclair frappe un combattant pour {c}\u00a0% de sa santé. |
| `tower_storm_sandstorm_effect` | Rounds 2 to 4: Wind +{a}%, Fire +{b}%, Water −{c}%, the sand hides what they will do and wears {d}% of everyone's health each round. | Manches 2 à 4\u00a0: Vent +{a}\u00a0%, Feu +{b}\u00a0%, Eau −{c}\u00a0%, le sable cache leurs intentions et use {d}\u00a0% de la santé de chacun à chaque manche. |

To confirm with Core-2 before these ship: that the storm anomaly is the same
for both sides ("shared" in the code, for the sandstorm only; the
thunderstorm hits one fighter a round, `one: true`); whether the elements'
factors above are still the Tower's after the new weather replaces the old;
and that "rounds 2 to 4" is still the storm's window.
