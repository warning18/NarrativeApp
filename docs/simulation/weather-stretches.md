# The Tower's weather in five-floor stretches (rules 28)

Status: the pairs were approved on 24 December 2026. Built and switched off
(`towerRulesLive` is under 28) until the fight page, the simulator's conditions
and the dice are merged and the weather is measured once more on top of them.
The one table to change is `towerSkyPairs` in `lib/data/weather_effects.dart`.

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

## Win rate, today → rules 28 (%)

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
