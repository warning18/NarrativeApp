# Weather and events: how they trigger (review, read and measure only)

Asked by the user: "review the way the weather and events triggers", then "ideally weather is minimum for 5 floors to let the user anticipate". Nothing in the game was changed. Measured on 2.10.473.

**How it was measured**
- *Drawn*: every floor of 5,000 seeds, Tower and Green Descent, as if climbed straight up.
- *Played*: the simulator's bot, 5,000 climbs each for no unlocks and every unlock.
- *Same fight, one thing changed*: about 10,000 Tower fights, each replayed with four sets of dice, under each weather and each ground event.
- *5-floor rules*: 2,000 seeds for each of the five callings, so 10,000 climbs per figure, against today's weather on the same seeds. ± is the 95% margin.
- The bot never reads the foe's intent. What fog, dust and snow hide from a player is therefore **not** in any win rate here.
- The tools are in `weather-and-events-measure.patch.txt` (a patch for a scratch copy, never for the game).

---

# Part 1. A weather that lasts at least 5 floors

## 1. Today

| | Tower | Green Descent |
|---|---|---|
| One weather lasts | 2 floors (56%) or 3 (43%), average 2.5 | 1 floor (67%) or 2 (22%), average 1.5 |
| Weather changes per climb | 9 | 15 |
| Floors with a weather | 41% (clear 59%) | 85% |
| Climbs with no weather at all | 1.7% | none |

**The player cannot know the next weather.** The current one is on the floor sheet, on the arrival card and in the fight. Nothing says how long it lasts or what follows, not even the Hooded Stranger's map scrap, which lists foes, events and doors only.

## 2. Does today's weather change a choice? No.

| Weather | Fights that end exactly the same as under a clear sky | Win rate | Health kept |
|---|---|---|---|
| Rain | 81% | +0.0 to +0.5 | +1% |
| Fog | 85 to 90% | 0 | 0 |
| Dust, ash | 80 to 85% | 0 to +1 | 0 |
| Snow | 63 to 65% | 0 | 0 |

(Range: no unlocks to every unlock. Win rate in points per fight, health in % of the maximum.)

- The percentages apply to elements, and to a strike's base damage only. Many skills have no element.
- The real effect is hidden from the simulator: **the foe's intent**. Even under a clear sky the intent mark is blank for 55 to 63% of foes. Rain makes it blank for about 80%, snow 87%, dust and ash 90%, fog 98 to 99%.

So a longer weather alone gives the player nothing to plan. It needs an effect worth planning for (point 5).

## 3. Three rules compared

All three: half the stretches clear, the same weather never twice in a row, each part of the Tower keeping its own kinds (rain and fog; dust, ash and fog; snow and ash). The Descent gets rain and fog only, with its storms on its guardians' depths (6, 12, 18, 24).

- **A. Fixed:** floors 1–5, 6–10 and so on, changing after each guardian. Descent: its own four stretches of 6 depths.
- **B. Drawn:** 5 to 7 floors, from the seed.
- **C. One per part:** 10 floors each (Tower only).

Wins, in % of climbs, today → rule:

| | Today | A | B | C |
|---|---|---|---|---|
| Tower, no unlocks, Heat 0 | 2.42 | 2.49 (+0.07 ±0.26) | 2.43 | 2.49 |
| Tower, no unlocks, Heat 3 | 0.64 | 0.62 (−0.02 ±0.14) | 0.50 | 0.52 |
| Tower, every unlock, Heat 0 | 20.25 | 19.96 (−0.29 ±0.61) | 19.99 | 20.13 |
| Tower, every unlock, Heat 3 | 7.48 | 7.69 (+0.21 ±0.43) | 7.95 | 7.57 |
| Descent, no unlocks, Heat 0 | 3.50 | 3.63 (+0.13 ±0.35) | 3.49 | |
| Descent, no unlocks, Heat 3 | 1.82 | 1.74 (−0.08 ±0.25) | 1.82 | |
| Descent, every unlock, Heat 0 | 28.91 | 30.09 (+1.18 ±0.74) | 29.67 | |
| Descent, every unlock, Heat 3 | 16.86 | 17.88 (+1.02 ±0.62) | 17.50 | |

Rule A by calling (change in points):

| | Cleric | Mage | Ranger | Rogue | Warrior |
|---|---|---|---|---|---|
| Tower, none, H0 | −0.25 | +0.30 | +0.05 | +0.25 | 0.00 |
| Tower, none, H3 | −0.10 | −0.35 | +0.20 | 0.00 | +0.15 |
| Tower, all, H0 | −0.05 | −0.30 | −0.60 | +0.95 | −1.45 |
| Tower, all, H3 | −0.40 | +0.40 | +0.80 | +0.25 | 0.00 |
| Descent, none, H0 | +0.10 | +0.30 | −0.10 | −0.35 | +0.70 |
| Descent, none, H3 | +0.10 | +0.10 | −0.40 | −0.25 | +0.05 |
| Descent, all, H0 | +1.15 | **+4.10** | **−2.00** | +1.80 | +0.85 |
| Descent, all, H3 | +0.75 | **+2.50** | −0.65 | +0.50 | **+2.00** |

- **Tower: safe.** Averages move by 0.3 at most, every calling stays within 1.5.
- **Descent: not ready as it is.** The mage gains up to 4 points, over the limit. That comes with changing the Descent's kinds and storms as well as the length, and I have not separated the two. It needs its own tuning.

**A bad stretch does not sink a climb.** Under rule A, the share of climbs that get through a stretch (Tower, every unlock, Heat 0):

| Floors | 1–5 | 6–10 | 11–15 | 16–20 | 21–25 | 26–30 |
|---|---|---|---|---|---|---|
| Clear | 100 | 98.4 | 92.3 | 82.1 | 61.0 | 43.1 |
| Worst weather | 99.9 | 98.5 | 90.3 (fog) | 82.8 | 62.6 (ash) | 40.9 (snow) |
| Best weather | 99.9 | 98.8 | 93.6 (ash) | 84.6 (ash) | 63.9 (snow) | 42.7 (ash) |

Over all eight cases, the worst weather is never more than about 4 points under a clear stretch. That holds because today's weather does so little; stronger effects would have to be measured again.

## 4. Recommendation: rule A

The player learns it once: **the weather changes after each guardian.** The storm then falls on the guardian that closes the stretch, as a climax the player saw coming. B gives the same win rates but has to be counted, and can change in the middle of nowhere. C is too long: one weather for a third of the climb.

**What the player would see** (needs a picture first)
- On the route and the floor sheet: "Rain until floor 5, then clear."
- By the bonfire after a guardian: the new weather, and the one after it.
- The Stranger's charm would clear the rest of the stretch rather than 3 floors, and his map scrap would show the skies.

New climbs only: a climb already begun keeps its weather.

## 5. One good thing and one bad thing for each weather

Ideas for the user to choose from. **None of this is built or measured.** Each acts on a kind of face, so every calling is concerned.

| Weather | Good for | Bad for | What the player can do |
|---|---|---|---|
| Rain | Healing +25% | Fire and Burn −30% | potions now, no fire skill on a face |
| Fog | Your Guard +25% | The foe's intent is hidden (as today) | a Guard die, armour |
| Dust | Attack faces +15% | Guard −25% | finish fast, change die |
| Ash | Spells and Burn +20% | Healing −25% | heal before the stretch, take the Rest door |
| Snow | Guard and Ice +25% | Attack faces −10% | the long fight, armour |
| Clear | nothing | nothing | |

## 6. Ground events follow the weather

They already half do: a ground event comes only under a weather, and storms are certain on a guardian's floor. But 28% of them have nothing to do with the sky (an earthquake, an eclipse, a tail wind under rain). Proposal: each weather keeps two or three of its own, and the general ones go. The heaviest of all, the earthquake, is one of those general ones, so this must be measured.

---

# Part 2. Everything that happens "by itself"

## Frequency table

Tower, drawn on 5,000 seeds. Share of floors by part of the Tower, then for a full climb of 30 floors.

| What | 1–10 | 11–20 | 21–30 | Per full climb | Full climbs with none | Most seen |
|---|---|---|---|---|---|---|
| A weather | 42% | 41% | 39% | 12.2 | 1.7% | 23 |
| A certain storm (guardians) | 4.1% | 2.7% | 0 | 0.7 | 56% | 4 |
| Snowstorm (25, 30) | | | 3.7% | 0.4 | 71% | 2 |
| A ground event planned | 14.3% | 14.1% | 11.6% | 4.0 | 4.6% | 13 |
| … on a guardian | 5.1% | 4.1% | 1.8% | 1.1 | 34% | 6 |
| … two floors running | 2.8% | 3.0% | 2.2% | 0.8 | 49% | 6 |
| Elite set by the floor | 5.2% | 7.5% | 0 | 1.3 | 26% | 6 |
| Pack | 7% | 23% | 80% | 11.1 | 0 | 17 |
| Setback (skill test) | 5.9% | 8.1% | 7.9% | 2.2 (one played at most) | 9% | 7 |
| Shortcut | 4.0% | 4.1% | 3.5% | 1.2 | 33% | 6 |
| Parley | 3.4% | 4.3% | 4.1% | 1.2 | 31% | 6 |
| Rival drawn (needs a grudge to come) | 4.1% | 4.1% | 4.1% | 1.2 | 27% | 6 |
| Merchant (3 are fixed) | 12.9% | 19.6% | 4.1% | 3.7 | 0 | 9 |
| Bargain | 2.0% | 1.9% | 2.8% | 0.7 | 50% | 5 |
| Hooded Stranger | 1.3% | 1.1% | 1.8% | 0.4 | 65% | 4 |
| A rare merchant | 0.1% | 0.2% | 0.3% | 0.07 | 93.5% | 2 |

The doors' own events come on top: six forks, each with one event door.

**What a player really meets** (played climbs end early):

| | No unlocks | Every unlock |
|---|---|---|
| Ground events planned / that really broke | 2.1 / 1.6 | 3.1 / 2.5 |
| Climbs where none broke | 28% | 14% |
| Climbs with a rival | 20% | 32% |
| Elites (the fight's own roll included) | 1.9 | 2.5 |

**Green Descent** (one path of 24 depths): 9.6 plain fights, 2.0 Elite nodes, 2.9 events, 2.7 rests, 1.4 shops, 1.3 caches. The ten events come equally often (9.5 to 10.5% each). Rare merchants: about 7% of paths. No Stranger, rival, parley or door, by design.

## What triggers each

| What | Rule | Where |
|---|---|---|
| Weather, Tower | each part stays clear 25% of the time, else spells of 2 or 3 floors, then at least 1 clear floor | `lib/data/tower/tower_weather.dart`, `towerSpellBandOf` |
| Weather, Descent | rolled anew at each depth, the Tower's old table | same file, `towerFloorSkyFor` |
| Ground event | 30% of fights under a weather, breaks on round 2 to 4 for 2 or 3 rounds, told one round before; never under a clear sky | `lib/combat/field_anomaly.dart`, `rollFieldAnomaly` |
| Certain storm | rain on 5 and 10, dust on 15 and 20: round 2, three rounds | `tower_weather.dart`, `towerStormAnomalyOf` |
| Ambush, Dark, High Ground, Shrine | 25% of fights, equal shares; no Ambush on floors 1 to 3 | `lib/combat/battlefield_condition.dart`, `rollBattlefieldCondition` |
| Elite, pack | by floor: Elite 12 to 25% of lone foes, packs 30 to 70% | `lib/data/tower/tower_tables.dart`, `towerBudgets` |
| Setback, shortcut, rival | 20%, 15%, 10% of ordinary floors; none by a fork | `lib/data/tower/tower_events.dart`, `_drawn` |
| Parley, merchant, bargain | 15%, 15%, 10% of the floors left | same file, `_peacefulDrawn` |
| Rival's reason | from floor 4, a clan wronged or the same foe killed 10 times | `lib/data/tower/tower_grudges.dart` |
| Stranger, rare merchants | half of the chance merchants; 4% each for the rare ones, in their floors | `tower_stranger.dart`, `tower_rare_merchants.dart` |
| Fixed merchants | after 10, 19 and 20 | `towerShopFloorsOf` |
| Descent nodes | by weight: fight 50, event 15, Elite 12, rest 8, shop 8, cache 7 | `lib/data/tower/descent_map.dart` |

There is no "invader" in the Tower or the Descent: the rival is the only one who comes for the hero. **Story:** the weather is the day's, at the place; a ground event is 30% of fights, more in a dangerous place, and can come under a clear sky.

## Is it worth noticing?

One fight, every unlock. "On you" and "on them" is a coin toss for most ground events.

| Ground event | Health, on you | Health, on them | Win rate, floors 21–30 (you / them) |
|---|---|---|---|
| Certain thunderstorm (5, 10) | −14% | +4% | (floors 1–10 only) |
| Earthquake | −8 to −10% | +2 to +4% | −5.3 / +3.5 to +3.9 |
| Black ice | −7% | +4% | −3.4 / +3.3 |
| Ember pits | −6% | +2% | −2.8 / +2.5 |
| Heatstroke | −4% | +2% | (11–20 only) |
| Wellspring | +3 to +7% | −2 to −3% | cannot come there |
| Tail wind, sunburst | +1% | −1% | +0.6 / −1.5 |
| Sandstorm, ash storm, hail (both sides) | −1 to −2% | | 0 to +0.6 |
| **Fog bank, marsh lights, salt glare, downpour, eclipse** | **0** | | 0, eclipse −1 |
| An Ambush, for comparison | −5 to −6% | | −4.2 |

## Faults

1. **Weather does nothing a player can feel** except blank the foe's intent (part 1).
2. **Five ground events do nothing** in 80 to 97% of the fights they are planned in, though each gets a warning, a chip and a full-screen effect. Whiteout is nearly the same (88%).
3. **An Ambush is not told on the floor sheet.** From floor 4 about 1 fight in 16 rolls one, guardians included. The floor sheet and the arrival card only know the old fixed ambush of floors 1 to 3, which no longer exists. The player learns it on the page before "Enter Battle", once the fight is chosen. Dark, High Ground and Shrine are the same.
4. **The simulator does not play those four.** It costs 4 points of win per ambushed fight above floor 20 (8 with no unlocks), but High Ground and Shrine help as much: taught all of them (branch `claude/core-sim-conditions`, 4,000 seeds a calling), the bot wins 19.43 → 19.79% with every unlock at heat 0 and 2.29 → 2.45% with none, no calling moving a full point. The win rates were not too high.
5. **Ground events that never come.** About one in five planned in the Tower never breaks: the fight ends first. The warning alone shows in about 1 in 8.
6. **Wellspring cannot come above floor 20.** It needs rain or fog, and the Crown has only snow and ash. By construction, not by bad luck.
7. **The Descent plays the Tower's weather by depth (#1831).** Every fight at depths 15 and 20 is a sandstorm, no guardian ever has its certain storm, and 60% of depths 21 to 24 are under snow.
8. **The Market door forgot rules 22.** That rule tripled the merchants met on landings (5% to 15%), but the door still draws with the old 5%: two bargains for each merchant. It may be meant; nothing in the code says so.
9. **No Elite is ever drawn on floors 21 to 29.** The table gives them 20 to 25%, but only a lone foe can be an Elite and every ordinary fight there is a pack. The Heat rule Flame says "Elites turn up more often in the upper Tower": true on floors 11 to 19 (7.5% to 21.7% of floors), false above 20 (0% before and after). Only an Elite door or a shortcut brings one there.
10. **The Stranger is rarer than his note says**: 35% of full climbs, where the code comment says about one in two.

**What is seen and what is true.** The sky drawn is the sky that plays, in the Tower and the Descent (read in the code, not checked on pictures). Rain is drawn over the cards on every Tower screen (already noted for UX).

Core's own figures agree: Wellspring forced on every guardian takes the top from 20.5 to 18.6%, and Core's test mended both sides. The "28% low down to 7% high up" is for guardian floors; over all floors a ground event is planned on 14%, falling to 12%.

---

# Proposals, by what the player would feel

| # | Proposal | Work | Risk to the balance | Advice |
|---|---|---|---|---|
| 1 | Weather in stretches of 5 floors, changing after each guardian, the next one told (Tower) | medium, with UX | very low, measured | **do it** |
| 2 | One good and one bad effect for each weather | medium | real: must be measured weather by weather | **do it, with 1** |
| 3 | Tell an Ambush, Dark, High Ground or Shrine on the floor sheet | small, with UX | none if only told | **do it** |
| 4 | The Descent's own weather: rain and fog, storms on its guardians (#1831) | medium | the mage gains up to 4 points: needs tuning | do it after 1 |
| 5 | Ground events that belong to their weather; drop or strengthen the five that do nothing | medium | medium: the earthquake weighs most | do it after 2 |
| 6 | Teach the simulator the four conditions | small | none for the player; done, the measured win rates barely move | do it before 2, so 2 is measured right |
| 7 | The Market door's merchant share brought to rules 22 | very small | low, to measure | the user's choice |
| 8 | Flame's Elites above floor 20: let a pack be an Elite pack there, or reword Flame | small | real if the rule changes, none if only the words do | the user's choice |

1 to 5, 7 and 8 would be for new climbs only.

The five-floor weather with its final pairs is in `docs/simulation/weather-stretches.md` on the branch `claude/core-weather-stretch`.
