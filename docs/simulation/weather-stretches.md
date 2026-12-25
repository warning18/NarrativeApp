# The Tower's weather in five-floor stretches (rules 29)

Status: the pairs were approved on 24 December 2026. Built and switched off
(`towerRulesLive` is under 29) until the fight page, the simulator's conditions
and the dice are merged and the weather is measured once more on top of them.
The one table to change is `towerSkyPairs` in `lib/data/weather_effects.dart`.


## Final figures (25 December 2026, the corrected bot)

QA found that the simulated hero kept rules 28's Empty Face where a player
rolls it again, so every table below this section reads too low. These were
played with Core's correction (ff0b3182b) on baf07f088, the same seeds under
rules 28 (without the weather) and 29 (with it). "±" is one standard error of
the difference.

| Limit | Without | With | Must hold | Climbs |
|---|---|---|---|---|
| New players | 3.57% | 3.71% (+0.14 ± 0.10) | 4% | 32,000 |
| Careful mage | 22.46% | 21.96% (−0.50 ± 0.72) | 25% | 2,400 |
| Careful cleric | 25.50% | 24.58% (−0.92 ± 0.56) | 27% | 2,400 |

New players are the cap guard's own 8,000 seeds (3.69 → 3.85%) and 24,000
fresh ones (3.53 → 3.67%). With the weather the rate is 3.71% with a standard
error of 0.11: 3.5 to 3.9% at two errors.

Wins at the top, 8,000 climbs per calling and cell, without → with:

| | Every unlock, Heat 0 | Every unlock, Heat 3 | No unlocks, Heat 0 | No unlocks, Heat 3 |
|---|---|---|---|---|
| Warrior | 25.75 → 25.79 | 9.25 → 9.71 | 3.34 → 3.46 | 0.64 → 0.65 |
| Mage | 23.30 → 21.98 | 10.75 → 10.78 | 3.41 → 3.51 | 1.05 → 1.01 |
| Rogue | 28.24 → 28.10 | 9.61 → 9.01 | 3.02 → 3.69 | 0.62 → 0.64 |
| Cleric | 20.11 → 19.64 | 9.04 → 9.22 | 5.15 → 4.90 | 1.57 → 1.51 |
| Ranger | 24.39 → 24.66 | 10.26 → 10.12 | 3.65 → 3.41 | 0.79 → 0.79 |
| All | 24.36 → 24.03 | 9.78 → 9.77 | 3.71 → 3.79 | 0.94 → 0.92 |

The only changes past three standard errors: the mage with every unlock at
Heat 0 (−1.32 ± 0.38) and the rogue with none (+0.66 ± 0.20).

## The rule

- One sky holds five floors and changes after each guardian. Half the stretches
  are clear; the same weather never comes twice running.
- Each weather gives one thing and takes one. A storm keeps its anomaly and adds
  no rule of its own.
- The battlefield condition (Ambush, Darkness, High Ground, Shrine, Cramped) is
  drawn from the climb's seed and known before the fight, at the odds of today.
- New climbs only. Climbs already begun, the Descent and the story keep theirs.

| Weather | Floors | Gives | Takes | Fights that end differently |
|---|---|---|---|---|
| Rain | 1–10 | healing +15% | Fire and Burn −30% | 25–30% |
| Fog | 1–20 | foes hit −5% | foes' intents hidden | 19–29% |
| Dust | 11–20 | strikes +10% | foes hit +5% | 56–61% |
| Ash | 11–30 | strikes +10% | healing −20% | 59–64% |
| Snow | 21–30 | foes hit −5% | strikes −10% | 63–73% |

"Strikes" are the Attack and Skill faces, never the spells.

## Win rate, today → rules 29 (%)

4,000 seeds a calling; the bot places its skills on the face the player is
offered, and plays the battlefield conditions; without the giants or the dice.

| | No unlocks, heat 0 | No unlocks, heat 3 | All, heat 0 | All, heat 3 |
|---|---|---|---|---|
| Cleric | 3.62 → 3.23 | 1.02 → 0.97 | 15.80 → 14.93 | 7.50 → 6.80 |
| Mage | 4.47 → 4.70 | 1.62 → 1.62 | 26.32 → 25.50 | 13.15 → 12.80 |
| Ranger | 2.12 → 1.77 | 0.47 → 0.53 | 18.68 → 17.82 | 7.55 → 7.65 |
| Rogue | 2.60 → 2.52 | 0.38 → 0.47 | 26.18 → 27.27 | 8.47 → 8.90 |
| Warrior | 2.27 → 2.15 | 0.40 → 0.57 | 19.00 → 18.88 | 7.92 → 7.35 |
| **All** | 3.02 → 2.88 | 0.78 → 0.83 | 21.20 → 20.88 | 8.92 → 8.70 |

The build plays 2,000 of those climbs (100 seeds, five callings, four settings)
to the same end as the prototype behind the table. It is to be measured once more
on top of the giants and the dice before it ships.

## Again on the giants, before the dice

The shared reference with Core (`claude/core-ref-base` 183689579): the game as
it ships without #1854, the giants (rules 26), the conditions on, the bot on the
offered face and casting nothing for the Carver, seeds 1 to 8000 a calling,
every unlock. Points, ± one standard error.

| | Heat 0 | | Heat 3 | |
|---|---|---|---|---|
| Cleric | 16.3 → 15.1 | −1.2 ±0.3 | 7.0 → 6.7 | −0.4 ±0.2 |
| Mage | 25.6 → 26.0 | +0.4 ±0.4 | 12.8 → 13.0 | +0.2 ±0.3 |
| Ranger | 18.7 → 18.7 | +0.1 ±0.4 | 7.2 → 7.4 | +0.1 ±0.3 |
| Rogue | 28.0 → 28.1 | +0.1 ±0.5 | 9.2 → 9.9 | +0.7 ±0.3 |
| Warrior | 15.9 → 15.9 | 0.0 ±0.4 | 5.0 → 5.1 | 0.0 ±0.2 |

With no unlocks no calling moves more than 0.4. The first table's warrior (19.0,
7.9) cast spells the app gives it no button for; this one doesn't, which is why
it wins less. 4,000 seeds a calling are too few for a one-point line.

## The final measure, on the Carver's fix and the dice

On Core's dice branch (rules 27 and 28; c78c95954, and df70fba70 plays the same
climbs), rules 28 → 29, the bot as that build ships it. Points, ± one standard
error.

| | All unlocks, Heat 0 (24,000 seeds) | All unlocks, Heat 3 (8,000) | No unlocks, Heat 0 (8,000) |
|---|---|---|---|
| Cleric | 19.1 → 18.8, −0.3 ±0.2 | 8.5 → 8.7, +0.2 ±0.2 | 5.0 → 4.7, −0.2 ±0.2 |
| Mage | 23.8 → 22.7, −1.1 ±0.2 | 10.7 → 10.9, +0.2 ±0.3 | 3.2 → 3.3, +0.1 ±0.2 |
| Ranger | 24.6 → 24.3, −0.3 ±0.2 | 10.7 → 10.4, −0.3 ±0.3 | 3.6 → 3.4, −0.2 ±0.2 |
| Rogue | 28.1 → 28.1, 0.0 ±0.3 | 9.6 → 9.3, −0.4 ±0.3 | 3.2 → 3.7, +0.5 ±0.2 |
| Warrior | 24.3 → 23.8, −0.4 ±0.3 | 8.2 → 8.8, +0.6 ±0.3 | 3.0 → 3.0, 0.0 ±0.2 |
| All | 24.0 → 23.5, −0.4 ±0.1 | 9.5 → 9.6, +0.1 ±0.1 | 3.6 → 3.7, +0.1 ±0.1 |

With no unlocks at Heat 3 nobody moves more than 0.1. The new-player cap's own
setting (calling and people by seed, 8,000 seeds): 3.58 → 3.64, under the 4% cap.

The first 8,000 seeds alone gave the mage −1.5 ±0.4 at Heat 0; 16,000 fresh ones
gave −0.9 ±0.3. Hence the 24,000 above, for every calling.

## What the screens read

- `towerSkiesAhead(run)` (`tower_sky_news.dart`): the sky of the floor first,
  then each next one. Each has `kind`, `from`, `until`, `stormFloors` and
  `pair` (null when clear). Empty on a climb that foretells none.
- `pair.good` and `pair.bad`: what is touched (`TowerSkyLever`: healing,
  strikes, foes, fire, hidden) and its signed percentage (0 for hidden).
- `towerConditionOf(run, floor)` (`tower_condition.dart`): the fight's
  condition or null; words in `conditionLabelKey` and `conditionDescriptionKey`.
- `towerFloorEffectsOf` lists both already (`weather`, with its `args`, and the
  new `condition`, which borrows the ambush's icon until it has its own).
- Sentences: `tower_weather_rain`…, with `{good}` and `{bad}`; `effects.fill`
  puts the numbers in. The wording is Narrative's.
