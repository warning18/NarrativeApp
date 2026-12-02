# Tower weather in the fight (rules 13): proposal

**Ask (the user):** the Tower's weather should affect combat as it does in story mode. Until now the Tower's sky (`towerSkyOf`, UX's v2.10.53 table) was a look only: the fight got `WeatherEffects.of(null)`.

**Status:** built, behind its own switch, `towerWeatherRulesLive = false`. The live rules stay 11; rules 12 is the doors'. A climb begun on rules 13 with the switch off plays as rules 12. A climb saves the switch when it starts (`TowerRun.weather`), the same way pouches and rare cards do.

## What each sky does (story-mode rules, unchanged)

The sky table now lives in Core (`lib/data/tower/tower_weather.dart`, `towerSkyFor`). It gives the same sky as before, byte for byte, for every seed and floor tested (seeds 0 to 3000 and edge seeds, floors 1 to 30).

| Sky | Where | `WeatherEffects` (every hit, both sides) | Perception | The anomaly roll (30 % of fights, story's `rollFieldAnomaly`) on the stage that goes with the sky |
|---|---|---|---|---|
| rain | floors 1–10 (40 %) | Fire −30 %, Water +20 %, Lightning +20 % | −1 | fields: downpour, hailstorm, thunderstorm, flash flood, sinking ground, sunburst, earth break, … |
| rain storm | 5 and 10 when rain | as rain | −1 | **thunderstorm, certain** (round 2, 3 rounds, side rolled: Lightning +40 %, Fire −20 %, 12 % tick on one) |
| fog | 1–10 (30 %), 11–20 (30 %) | Fire −10 % | −5 | reeds: fog bank (Perception −5), earth break, marsh lights, eclipse, wellspring, … |
| dust | 11–20 (35 %) | Fire +15 %, Wind +15 %, Water −15 % | −3 | dunes: sandstorm, heatstroke, salt glare, earth break, … |
| sandstorm | 15 and 20, always | as dust | −3 | **sandstorm, certain** (shared: Wind +25 %, Fire +10 %, Water −15 %, Perception −4, 3 % tick on everyone) |
| ash | 11–20 (35 %), 21–30 (25 %) | Fire +20 %, Wind +10 % | −3 | ashlands: ash storm, ember pits, earth break, eclipse |
| snow | 21–30 (60 %) | Fire −25 %, Ice +25 % | −2 | snowfields: whiteout, hailstorm, black ice, earth break, … |
| clear | 1–10 (30 %), 21–30 (15 %) | none | 0 | none (a still floor) |

- **The anomaly comes from Core.** Each floor's anomaly is drawn from the run's own stream (`TowerStream.weather`). The app's fight and the bot therefore meet the same anomaly, and it is the same on every read. It reaches the screen as `EncounterModifiers.forcedAnomaly`. With a sky handed in, the screen rolls no anomaly of its own (before this change the app's Tower fight rolled one from wherever the story stood, and the simulator never did).
- **Ambush floors** (rules 5's early floors) get no anomaly, as in a story fight with set circumstances. They still get the sky's effects.
- **Perception** decides whether the player can read the foe's intent. The bot never reads intents, so this cost does not appear in the numbers below. Fog (−5) is the sky that costs a human player most.
- **Tower-specific tweaks.** (a) The storm floors' anomaly is certain: thunderstorm on rain floors 5 and 10, sandstorm on 15 and 20. Each matches what the screen already draws (lightning, blown sand). (b) The Crown's snow eases its foes by ×0.98 (the retune below). (c) Heat stays apart: Heat's embers are a look, and its curses stay numbers on the foes. Ash's Fire +20 % already rewards fire, so a Heat/ash rule would count it twice. No interplay is proposed.

## Numbers

Method: QA's same-seed method. Every calling plays the same seeds 1–2,000, so there are 10,000 climbs per cell, with every unlock, pouches on as live, and the bot's own picks (`playTowerRun`). Rules 11 is compared with rules 13 and the switch on. Paired differences are shown with their 95 % half-width.

### As the story's rules alone (no retune)

| | Heat 0 | Heat 3 |
|---|---|---|
| top, rules 11 → 13 | 15.92 → 14.82 (−1.10 ± 0.69) | 7.07 → 7.21 (+0.14 ± 0.53) |
| cleric / mage / ranger / rogue / warrior | −1.15 / −1.75 / −0.40 / −0.35 / −1.85 | +0.05 / −0.45 / +1.40 / +0.30 / −0.60 |
| spread of the callings' tops | 1.80 → 1.70 | 2.45 → 4.05 |
| deaths, % of climbs, floors 1–10 / 11–20 / 21–30 | 12.3→11.4 / 40.5→40.3 / 31.3→33.5 | 23.8→19.3 / 48.6→50.7 / 20.5→22.8 |

Deaths per floor fought, by sky (Heat 0, off → on): snow 8.86 → **10.07 %**, sandstorm 13.71 → 12.85, storm (5/10) 1.39 → 0.61, ash 4.88 → 4.82, dust 3.58 → 3.56, fog 2.24 → 2.14, clear 2.38 → 2.41, rain 1.12 → 1.10. At Heat 3, snow 10.44 → 11.51 and storm 7.28 → 2.26.

The Crown's snow is the wall: Fire −25 % and Ice +25 % in the last band take a point off the top at Heat 0. Rain on the floor-5 and floor-10 wardens and bosses makes those floors easier (Fire −30 % on their fire).

### Retune measured (proposed): snow floors' foes ×0.98

| | Heat 0 | Heat 3 |
|---|---|---|
| top, rules 11 → 13 | 15.92 → **15.96** (+0.04 ± 0.70) | 7.07 → **7.63** (+0.56 ± 0.54) |
| cleric | 16.00 → 16.20 (+0.20) | 6.85 → 7.30 (+0.45) |
| mage | 15.45 → 14.45 (−1.00) | 8.00 → 7.85 (−0.15) |
| ranger | 15.30 → 17.30 (+2.00) | 7.60 → 9.05 (+1.45) |
| rogue | 15.75 → 15.80 (+0.05) | 7.35 → 8.15 (+0.80) |
| warrior | 17.10 → 16.05 (−1.05) | 5.55 → 5.80 (+0.25) |
| spread | 1.80 → 2.85 | 2.45 → 3.25 |
| deaths 1–10 / 11–20 / 21–30 | 12.3→11.4 / 40.5→40.3 / 31.3→32.3 | 23.8→19.3 / 48.6→50.7 / 20.5→22.4 |
| deaths per floor: snow / sandstorm / storm | 8.86→9.18 / 13.71→12.85 / 1.39→0.61 | 10.44→10.93 / 18.35→17.19 / 7.28→2.26 |

Every calling stays within 2 points (each cell's half-width is about ±1.5). The ranger is at the edge at Heat 0 (+2.00 ± 1.62). The mage, a fire caster, loses a point in rain and snow. That is the weather mattering, as intended.

Also measured and not proposed:
- (A) snow ×0.96 with storm foes ×1.06: the top rises by 1.06 at Heat 0 and 1.20 at Heat 3, an overshoot.
- (B) snow ×0.98 with the thunderstorm not certain: +0.13 and +0.53, about the same as the proposal, but it drops the lightning the screen already draws.

## The user's decisions (2 December 2026), measured with R1 on

The user approved: snow floors' foes ×0.98; the storm floors' anomaly certain (thunderstorm on rain floors 5 and 10, sandstorm on 15 and 20, shown as a red tag before the fight); the Heat 3 spread at 3 points or under together with R1's touch-up. The switch stays off in this PR; QA sweeps it before it is turned on.

Same method on top of R1 on and its calling touch-up (`towerRareCallingScale`), rules 13 with the switch on, seeds 1 to 4,000 for every calling (20,000 climbs a Heat):

| set | Heat | all | cleric | mage | ranger | rogue | warrior | spread |
|---|---|---|---|---|---|---|---|---|
| R1 on, touch-up | 0 | 16.50 | 15.68 | 17.10 | 15.85 | 16.05 | 17.83 | 2.15 |
| with weather | 0 | 16.94 | 16.85 | 16.60 | 18.23 | 16.20 | 16.80 | 2.03 |
| R1 on, touch-up | 3 | 7.48 | 7.40 | 8.18 | 8.03 | 6.95 | 6.83 | 1.35 |
| with weather | 3 | 8.02 | 7.63 | 8.85 | 8.80 | 7.53 | 7.28 | 1.58 |

Both spreads stay under 3 with no further retune. The ranger gains most from the skies (as on rules 11), the warrior least.

## Before the fight: what the player sees (UX implements)

- **In the fight, nothing more is needed.** With `EncounterModifiers.sky` set, the fight shows the story's three marks by itself: the title strip ("Floor 12 · Ash fall"), the opening log line ("Ash fall: the ash and embers feed the flames (Fire +20%)…"), and the cloud chip with its tip. Anomalies get their omen and toast as in a story fight.
- **On the floor screen (`tower_floor_screen.dart`)**, in the tag row under the foes (where Ambush, Hex and Elite sit), add one tag, `tower_weather_tag`:
  - text: `WeatherChip.iconOf(kind)` + `weather_<kind>` + `WeatherChip.effects` (for example "Rain · Fire −30% · Water +20% · Lightning +20%");
  - tap: the `weather_effect_<kind>` sentence;
  - on a storm floor, a second red tag with the anomaly's name (`anomaly_thunderstorm`, `anomaly_sandstorm`), because that anomaly is certain;
  - every other anomaly stays the fight's surprise, as in the story;
  - no new strings are needed.
- **Core accessor:** `towerFloorWeatherOf(run, data)` returns a `TowerFightWeather?`, or null when the climb plays no weather (the sky is then a look only). It exposes `.sky` (kind, storm), `.effects` (`effectKey`, `elementTags`, `perceptionPenalty`), `.anomaly` and `.stormCertain`.

## Changes

- Core: `lib/data/tower/tower_weather.dart` (new), `tower_run.dart` (`weather`, save), `tower_tables.dart` (`towerRulesMax` 13), `tower_floors.dart` (`TowerStream.weather`, `modifiersFor(weather:)`), `tower_bot.dart`, `lib/data/sim_combat.dart` and `sim_combat/` (the headless fight plays a sky and an anomaly: element factors, ticks), `lib/combat/encounter.dart` (`sky`), `lib/screens/fight/fight_ground.dart` (no rolled anomaly under a Tower sky).
- Shared: `lib/screens/fight/fight_setup.dart` (one line: the Tower's `modifiers.sky`), `lib/screens/tower/tower_fight_launcher.dart` (one argument).
- **UX's:** `lib/screens/tower/tower_sky.dart`. The table moved to Core; `towerSkyOf` now delegates to `towerSkyFor` (keeping `towerSkyOverride` for the pictures) and re-exports `TowerSky`.

**Proof:** the rules 1–11 batches (`qa_tower_sim_test.dart` batch, `TOWER_SEEDS=1000`, Heat 0 and 3) give 22 of 22 files byte-identical to main (`cmp`). `test/tower_rules13_test.dart` covers the sky table, switch off (plays as rules 11, whole climbs compared), switch on (sky, anomaly and the retune reach the modifiers and the bot), save and resume, an old save reading off, and the app's fight showing the floor's sky.
