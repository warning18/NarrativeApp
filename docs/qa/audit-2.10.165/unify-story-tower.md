# Story mode and the Tower: what exists twice, what one could lend the other

Read-only audit of `/home/user/NarrativeApp`, 5 December 2026. Nothing in the repo was changed, no test or app was run: every claim below comes from reading the code on both sides. Line numbers are those of the working tree at the time.

## Short answer

The Tower already reuses most of the story's machinery (see "Already shared" at the end), so the big duplicates the brief expected (fight screen, level-up, loot, checks, weather rules) are not there. What is left falls in three groups:

1. **Places where the Tower re-implements a story rule next to the shared one, and the two have drifted.** Two of them look like real defects in the app today (A1, A2).
2. **Two implementations of the same idea inside the shared fight screen**, one per mode (A3), and the fight's opening maths copied three times (A4).
3. **Features one mode has behind a Tower-only or story-only switch** that the other would get by passing a flag (section B).

Ranked by gain over risk.

---

## A. Duplicates to unify

### A1. Die face changes: the Tower's smith and the story's Hammersmith (probable defect)

- **What.** A face of a die made stronger for good.
- **Story.** `lib/combat/face_smithing.dart:155` `smithedFaces(faces, DieUpgrades)`, read by the fight at `lib/screens/fight/fight_setup.dart:341-343` and `:398` (`session.upgradesOfDie`), and at `fight_quick.dart:124`.
- **Tower.** `lib/data/tower/tower_coin_sink.dart:95-149` (`towerSmithFacesOf`, `towerApplySmithing`: hones kept in `TowerRun.smithed`, written straight into `SimCharacter.ownedDice`), and the Smith bargain's faces in `lib/data/tower/tower_bargains.dart:192-213`. Both are applied in `towerHeroOf` (`tower_hero.dart:572`).
- **Duplicated.** About 90 lines (55 in the coin sink, 25 in the bargains, the cap borrowed from `maxHonesFor`).
- **Accidental difference, and the defect.** The app's Tower fight never sees these faces. `towerSessionOf` (`lib/data/tower/tower_session.dart:18-67`) passes no `diceUpgrades`, and `TowerFightSession.wrap` (`lib/providers/tower_fight_session.dart:100-112`) scopes the dice table to the static `data.dice`. The fight screen builds the hero's faces from that table plus `session.upgradesOfDie` (empty). So a hone bought at a stall, and the Smith bargain's "weak face −1, best face +2", play in the bot's headless fight (`hero.diceFaces`) and show in the Dice tab, but not in the fight the player plays. The coin sink is a trial that is off by default; the Smith bargain is live (`towerFreshBargainsLive = true`). I found no test that pumps a `FightScreen` after a hone. Not run: confirm with one widget test before fixing.
- **Real difference.** The Smith bargain lowers a face, which `FaceUpgrade` cannot say today (hones are 0 or more).
- **How to unify (Core).** Keep the Tower's hones as `DieUpgrades` per die. `towerHeroOf` applies `smithedFaces` (it is pure) so the bot reads the same faces; `towerSessionOf` passes `diceUpgrades` so the app's fight does too. For the Smith bargain, either allow a signed value change on `FaceUpgrade`, or hand the fight a per-run dice table (`gameDbScopedTo(diceSchema, …)` with the changed faces).
- **Risk.** Low to medium: the bot's numbers must not move (same faces as today), saved `TowerRun.smithed` must still read.
- **Gain.** High: fixes a paid-for effect that does nothing in the played fight, removes the bot/app gap, and opens Temper, Inscribe and Recast to the Tower's smith for almost nothing.

### A2. "Seen once" fight tips have no memory in the Tower (probable defect)

- **What.** The one-time tips on the pre-fight screen (a doctrine, an ambush, a goal).
- **Where.** `lib/screens/fight/fight_view.dart:69` shows `FightTipsCard` in every fight, Tower included (the next line's goal card is gated by `!modifiers.tower`, this one is not). `lib/screens/fight/fight_tips.dart:42-55` reads and writes `playerSessionProvider` (`seenFightTipIds`, `markFightTipsSeen`).
- **Why it breaks.** In the Tower that provider is a detached session rebuilt from the run for each fight (`tower_fight_session.dart:104-109`, `tower_session.dart`), so `seenFightTipIds` is always empty and the write is thrown away. With tutorials on, each Tower fight under a doctrine or an ambush shows its "first time" tip again. QA's real-fight test turns tutorials off (`test/qa_tower_real_fight_sample_test.dart:139`), so no test would see it.
- **How to unify.** A small "seen" store the tips read instead of the session: the story's backed by the save, the Tower's by `TowerProgress` (a `seenTips` list). Core owns the store, UX the card. A one-line first step: hide the card when `modifiers.tower`.
- **Risk.** Low. **Gain.** Medium: removes a nag in every climb, and the same store would serve any future one-time hint in the Tower (the Tower has no tutorial of its own: nothing in `lib/tutorial/` mentions it).

### A3. Two "play the rounds for me" loops in one fight screen

- **What.** The fight rolling and confirming by itself until hurt.
- **Story: Quick Resolve.** `lib/combat/quick_resolve.dart` (rules, 45 lines), `lib/screens/fight/fight_quick.dart:11-98` (loop and bar).
- **Tower: Fast rounds.** `lib/data/tower/tower_fast_rounds.dart` (rules, 79 lines), `lib/screens/fight/fight_fast_rounds.dart` (226 lines: loop, pill, banner).
- **Duplicated.** The loop itself, about 30 lines each, is the same state machine (`_rolling` → wait, `_awaitingDecision` → confirm, `_rollCount == 0` → roll, safety counter), plus two "offered" and two "stop" predicates: about 120 lines in all.
- **Real differences.** Offered by kill counts (story) or by floor kind and Heat (Tower); the story stops when a companion falls.
- **Accidental differences.** Fast rounds reroll a weak face as the bot does (`towerFastRerolls`), stop when the telegraphed blows could kill (`TowerFastStop.danger`), wait for an open sheet, and can be switched on and off mid-fight from a pill; Quick Resolve does none of these, stops at 45% health instead of 50%, and is started only from the setup screen.
- **How to unify.** One `_FightAuto` extension with a small policy record (offered, stop check, reroll or not, how it is switched). Rules in `lib/combat/` (Core), the pill and banner one widget in two skins (UX). The file is a shared fight file: check open PRs first.
- **Risk.** Medium (the loop touches the fight's state flags; both modes' tests). **Gain.** High: the story's Quick Resolve gets the reroll, the danger stop and the mid-fight switch for free; about 150 lines go.

### A4. The fight's opening, written three times

- **What.** Rolling the Elite, the doctrine, the affixes, and scaling each foe's health and damage.
- **Where.**
  - App: `lib/screens/fight/fight_setup.dart:27-72` (Elite, doctrine, affixes, forced affix) and `:195-232` (stats).
  - Tower bot: `lib/data/tower/tower_bot.dart:93-116` (the same Elite, doctrine and affix roll, copied), `:118-133` (Resonance and the die's lent skills, copied from `fight_setup.dart:380,584`).
  - Headless fight: `lib/data/sim_combat/sim_fight_setup.dart:133-170` (stats).
  - A third stat copy: `lib/data/tower/tower_windup_preview.dart:19-54`.
  - Story simulator: `lib/screens/playthrough_simulator/sim_engine.dart:1449-1455` copies the Resonance block again, and rolls no Elite and no affix at all (`sim_combat.dart:69-76` says so).
- **Duplicated.** About 25 lines of opening roll twice, about 35 lines of stat scaling three times, the Resonance block three times.
- **Accidental differences.** The app rounds after each multiplier (curve, damage factor, threat, Elite, pack); the headless fight multiplies curve, factor and pack together and rounds once; the preview rounds in a third order. A foe can differ by a point between the played fight, the bot and the landing's warning. The tower bot's header (`tower_bot.dart:51-76`) lists by hand what it mirrors.
- **How to unify (Core).** Two pure functions in `lib/combat/`: `rollFightOpening(enemies, {forceElite, forcedAffixes, random})` returning Elite, doctrine and affixes with the draws in today's order, and `scaledFoeStats(record, level, curve, {damageMultiplier, threat, elite, pack, packLeader, healthMultiplier})`. The fight screen, `towerBotFight`, the preview and the story simulator call them.
- **Risk.** Medium: the draw order must be kept exactly (the Tower's seeds and QA's batch reports depend on it), and choosing one rounding order moves some numbers by 1. **Gain.** High for trust in the bot and the simulator; see B2 for what the story simulator gets.

### A5. A simulated hero turned into a session, twice

- **What.** `SimCharacter` → what the fight screen reads.
- **Where.** `lib/data/tower/tower_session.dart:18-67` (`towerSessionOf`, builds a `PlayerSession`) and `lib/data/sim_snapshot.dart:43-108` (`simSessionSave`, builds the same fields as JSON for `PlayerSession.fromJson`).
- **Duplicated.** About 45 lines each, field for field.
- **Accidental differences.** The Tower lists worn pieces in `inventoryItemIds` too, the story's leaves them out; the Tower places skills only for the die in play (see A8); the Tower passes no `specIds`, `heldSigns`, `diceUpgrades` (A1).
- **How to unify (Core).** One `sessionOfSim(SimCharacter, {politics, potions, …})` in `lib/data/`, `simSessionSave` being its `toJson()`; `towerSessionOf` adds the Tower's own fields (pending picks, antidotes, politics).
- **Risk.** Low. **Gain.** Medium: a new hero field is added once, and A1 and A8 are fixed in the one place.

### A6. The death recap: the story names the wrong killer

- **What.** Saying what killed the hero.
- **Tower.** `lib/combat/fight_recap.dart` (the recorder, already generic), fed from the fight's events by `TowerFightSession._record` (`lib/providers/tower_fight_session.dart:78-94`), read by `lib/data/tower/tower_recap.dart` and shown by `lib/screens/tower/tower_recap_view.dart`.
- **Story.** `lib/screens/fight/fight_rewards.dart:879` passes `killerName: _enemies.first.displayName`: the first foe of the fight, whoever struck last, although `death_screen.dart:27` documents it as "who landed the last blow". No last blows, no cause.
- **How to unify.** Move `_record` and `_RecapListener` out of the Tower's session into `lib/combat/` (Core) so any fight can listen; the story's defeat reads `recap.lastHit` for the killer. The cause enum (`TowerDeathCause`, `tower_recap.dart:20-45`: status, came in low, burst, ambush, Elite, affix) is not Tower-specific apart from the floor kind and could move too; the hint table (`tower_recap_hints.dart`) is generated from the Tower's bot and stays.
- **Risk.** Low (recording is read-only). **Gain.** Medium: a correct killer on the story's death screen, and "last three blows" there for a small UX job.

### A7. A clan's gift of a skill, and the clans' tables, parsed twice

- **What.** Which skill a clan can offer a hero on the branches it sponsors; who is an ally or a rival.
- **Story.** `lib/data/offers.dart:655-707` (`_sponsoredBranchesFor`, `offerableSkillsFor`), `:109` (`_skillIndexCapFor`), `lib/data/factions/standing.dart:115-116` (`_allyMinStep = 6`, `_rivalMaxStep = 3`), `ClanData.fromTables` (`lib/data/factions/clan_data.dart:144`, with `relations.baseSteps`).
- **Tower.** `lib/data/tower/tower_clans.dart:19-59` (`TowerClanTables`: sponsors and relation steps parsed again from the same JSON), `:136-165` (`towerClanSkillsFor`, the same branch walk), `:129` (the same four depth tiers on a 0-6 scale), `tower_tables.dart:1051-1052` (`towerAllyRelationStep = 6`, `towerRivalRelationStep = 3`, the same numbers again). `TowerData` already builds a `ClanData` as well (`tower_hero.dart:128`), so the Tower holds both.
- **Duplicated.** About 70 lines.
- **Real differences.** The Tower offers one skill per branch (the first whose turn has come) and has no alignment, specialisation or banned-gift rules; its standing runs 0 to 6.
- **Accidental difference.** On a skill id missing from the table the story skips it (`continue`), the Tower stops the branch (`break`).
- **How to unify (Core).** One branch walk in `lib/data/skill_tree.dart` (`nextSkillsOnBranch(branch, known, skills, cap, {firstOnly})`) used by both; `TowerClanTables` replaced by reads of `ClanData`; the two thresholds exported once from `factions/standing.dart`.
- **Risk.** Low to medium: the Tower's deals are seeded, so the list and its order must come out identical (a test over a few hundred seeds proves it). **Gain.** Medium.

### A8. The die chooser shows twice in a Tower fight

- **What.** Choosing the die to roll.
- **Tower.** The landing's "Your dice" panel and the Dice tab: `lib/data/tower/tower_dice.dart` (`towerChooseDie`), `lib/screens/tower/tower_dice_panel.dart`.
- **Story.** The pre-fight loadout chips: `lib/screens/fight/fight_quick.dart:104-193`, shown at `fight_view.dart:306-309` whenever the session owns more than one die. Not gated for the Tower, so a Tower hero with a second die gets both.
- **Accidental difference.** A swap made on the story's chips in a Tower fight reads `session.diceSkillAssignments[dieId]`, which `towerSessionOf` fills only for the die in play (`tower_session.dart:51`): the swapped die fights with no skill on its faces, and the run is not told (the recap's "other die" hint, the next floor). Not run: check by hand with two dice.
- **How to unify.** Either hide the chips when `modifiers.tower` (UX, one line; the Tower's own panel stays the only way), or make the chips the Tower's way too by filling every owned die's assignments in the shared builder of A5 and reporting the choice back through `onFinished`. The first is enough.
- **Risk.** Low. **Gain.** Medium (removes a wrong path), small in lines.

### A9. Fusing two skills, three times

- **Where.** `lib/providers/session_skills_combat.dart:69-91` (`mergeSkills`), `lib/data/sim_growth.dart:1018-1022` (the simulator's), `lib/data/tower/tower_rare_cards.dart:250-273` (`towerApplyFuse`); the recipe read three times too (`lib/data/skill_craft.dart:49-70`, `sim_policy.dart:447` `simMergeWorthIt`, `tower_rare_cards.dart:158-180`).
- **Duplicated.** About 15 lines of rule and 15 of recipe parsing, each time.
- **Accidental difference.** The story's session and the Tower drop the inputs' ranks; the story's simulator does not.
- **How to unify (Core).** `parseMergeRecipes(merges)` and `mergedSkills(known, tiers, recipe)` in `skill_craft.dart`, returning the new set and tiers; each caller stores them its own way.
- **Risk.** Low. **Gain.** Low to medium.

### A10. The clan's gift card drawn twice

- **Where.** `lib/widgets/clan_offer_gifts.dart:100-308` (`ClanCardView`, about 210 lines) and `lib/screens/tower/tower_clan_cards.dart:49-213` (`TowerClanCard`, about 165 lines). The Tower file's header says it is the story's banner card "laid out the same way", at the story's own 210 x 346 so the shared `ClanHandFan` fans it; the two constructors take the same fields (`color, flag, icon, name, tags, greeting, clanName, standing, backdropId, lit`).
- **Real difference.** The look (ink and paper, a wax seal for the rarity, the ripple line).
- **How to unify (UX).** One card with a skin (colours, frame, seal or tier plate, optional ripple line); the Tower passes its ink skin.
- **Risk.** Medium (two approved looks, pixel tests on both). **Gain.** Medium: about 150 lines, and a layout fix lands once.

### A11. Small ones (each low risk, low gain; worth doing in passing)

| What | Where | Note |
|---|---|---|
| Gear's flat score | `tower_hero.dart:339-345` (`attackDamage + damage + armor`, worn on `>=`) and `sim_policy.dart:45` (`attackDamage + armor`, worn on `>`) | Two rules for "is this piece better". One function with the tie rule as a parameter (Core). |
| The eight abilities as a map | `tower_hero.dart:198`, `tower_bookmarks.dart:380`, `tower_offer_view.dart:937` (through `dynamic`), `sim_snapshot.dart:65`, `level_up_stats.dart:142`, `skills_radar_card.dart:61`, `origin_stories_screen.dart:440` | A getter `abilities` on `SimCharacter` and on `PlayerSession` (Core). |
| The weather's element tags line | `tower_weather_tag.dart:20-27` and `weather_chip.dart:40-46` | Word for word the same four lines. The Tower can call `WeatherChip.effects`. (UX) |
| Damage and armour with gear | `tower_bookmarks.dart:393-408` and about ten story call sites of `equipmentScalingBonusFor` | `lib/combat/strike_damage.dart` already has the sum; the Tower's Stats tab could read it. |
| A trial's default written twice | each `towerXLive` constant in `lib/data/tower/` and the literal in `combat_settings_provider.dart:59-119` (`_flag('tower_mastery', true)` …) | They match today. Pass the constant as the default so they cannot drift (Core). |
| Unreadable-save handling | `tower_save.dart:47-80` keeps the text under `…_unreadable` and reports; `save_game_provider.dart:150-168` returns null in silence | A shared `readJsonPref(prefs, key, parse)`; see B5. |

### A12. Strings

A script over `lib/l10n/app_strings.dart` (3,724 keys parsed, 754 of them `tower_*`) found **28** Tower strings identical in English and French to a story string, all one or two words ("Buy", "Take", "Equip", "Dice", "Fight", "Back", "Clans", "Perks", "Cost", "Rest" …), plus `tower_offer_frame_title` = `offer_title` ("The clans come to you"). Another 29 `tower_*` keys duplicate another `tower_*` key ("Elite" four times, "Purse" three). No sentence-length duplicate. Not worth a pass: short labels diverge by context, and Narrative may reword either side. Only near-identical strings were not searched for.

---

## B. What one mode has that the other would get almost for free

| # | Feature | Has it | What the other needs | Risk | Gain |
|---|---|---|---|---|---|
| B1 | Automatic first roll (`EncounterModifiers.autoFirstRoll`, `fight_auto_roll.dart`) | Tower | Nothing in the code is Tower-specific; the story's fights only need the flag set from a setting. | Low | Medium: one tap less a round |
| B2 | Elite, affixes, weather, anomaly, weak-face reroll in the headless fight | Tower bot (`simulateSimFight` already takes `elite`, `affixes`, `weather`, `anomaly`, `rerollWeakFaces`) | The story simulator passes none (`sim_engine.dart:1456-1474`). With A4's shared opening roll it would play them. Baselines move: QA compares with the last report. | Medium | High for the simulator's truth |
| B3 | Fast rounds' reroll, danger stop and pill | Tower | See A3. | Medium | High |
| B4 | Death recap (killer, last blows, cause) | Tower | See A6. | Low | Medium |
| B5 | An unreadable save kept and reported | Tower | The story's `load` drops it in silence. A shared reader gives the story the same safety. | Low | Medium (lost saves can be studied) |
| B6 | Blow cap on early fights (`towerBlowCap`), foe-dice read bonus (`foeDiceRead`), Presence (`towerPresence`), Mage opening mana (`towerMageMana`) | Tower | All four are plain fields of `EncounterModifiers` read by the shared fight; the story's chapter 1 could set the blow cap or the dice read with no new code. A balance decision for Core and the user, not a refactor. | Low in code, a balance question | Depends on the decision |
| B7 | Temper, Inscribe, Recast at the smith | Story | After A1 the Tower's smith could sell them: the fight already plays them. | Low after A1 | Medium |
| B8 | One-time tips and tours | Story | After A2's store, the Tower can have first-time hints (doors, pouches, Heat). | Low | Medium |
| B9 | In-app motion setting (Full, Short, Off: `tower_motion.dart`) | Tower | The story honours only the phone's setting (`lib/widgets/motion.dart` `stillMotion`, about 130 call sites of `disableAnimations`). If `stillMotion` also read the player's setting, most of the story would follow. Not free: the direct `MediaQuery` reads would not. | Medium | Low to medium |
| B10 | Achievements | Story | Not free: they live in the story's save (`PlayerSession`), which the Tower never writes, and `achievements.json` has no Tower entry. Needs a store outside both saves first. | Medium | Medium |

---

## C. Looks duplicated, should stay separate

- **Coins, Ash Marks and gold.** Three currencies with three jobs (`tower_coins.dart` header); the Tower's fights pay no gold on purpose (`fight_rewards.dart:197`).
- **The two saves.** `tower_save.dart` keeps two keys apart from the story's slots so deleting one never touches the other. Share the reader (B5), not the keys or the format.
- **The Tower's hero rebuilt from the run** (`towerHeroOf`) versus the story's stored session. The replay is what makes a Tower save drift-proof; do not store a Tower character.
- **Clan standing 0-6 per climb, and clan rank between climbs** (`tower_clans.dart`, `tower_clan_rank.dart`) versus the story's −100..100 standing and `StandingTier`. Different scales, lifetimes and rewards. Only the ally and rival thresholds and the branch walk are shared (A7).
- **The Tower's pinned foes and dice** (`towerEnemyStats`, `towerDieFaces`, `tower_tables.dart:1319-1440`). Deliberate forks so a story retune does not move the climb's curve.
- **The Tower's sky table** (`towerSkyFor`, seeded per floor) versus the story's climate (`climate.dart`, by place and day). Different sources on purpose; the effects, the anomaly roll and the fight's handling are already one code.
- **The ink weather** (`lib/screens/tower/ink/ink_weather.dart`, `ink_snowfall.dart`, `ink_storm.dart`, `ink_seasons.dart`, about 2,500 lines) versus the story's `FightBackdrop` particles and `ChartWeather`. Two looks the user chose; snow that settles on the pieces is the Tower's own. Not compared line by line.
- **Stores.** The Tower's merchant sells three fixed goods for coins on a landing (`tower_events.dart`, `tower_one_choice.dart`); the story's shops sell stock from `shops.json` for gold with standing prices (`shop_stock.dart`, `shop_pricing.dart`). No shared code and no reason for any.
- **Floor events and their outcomes** (`tower_events.dart`, `tower_event_outcomes.dart`) versus road events, detours and `check_outcomes.dart`. The check itself is already one (`ability_check.dart`, `showAbilityRoll`); the content and the outcome shapes are each mode's.
- **Levels.** Tower XP and its card tables (`tower_levelup_loot.dart`) versus the story's XP curve and stat picks. The XP per level is the Tower's power knob.
- **The two bots.** `tower_bot.dart` and the playthrough simulator share the fight and the scoring helpers (`simSkillScore`, `simDieValue`, `simSkillAssignments`); their choices and die trials (`tower_bot.dart:781-817`, `sim_engine.dart:599-634`) differ in what they measure, and merging them would move every recorded baseline for no player gain.
- **End screens.** `death_screen.dart` (a permadeath reset) and `tower_end_screen.dart` (marks, mastery, favour) tell different things; share the recap data (A6), not the screens.
- **Gear compare.** `tower_gear_replace.dart` and `compare_dialog.dart` already share the stat lines (`item_stats.dart`); the layouts answer different questions.
- **Perks.** The Tower's marks shop perks and the story's perk tree are different systems with the same word.

---

## Already shared (so nobody redoes it)

The fight screen and all its rules (`FightScreen` under `TowerFightSession`'s provider scope); the headless fight (`simulateSimFight`); the loot chest roll (`loot_box.dart`) and the spoils sheet (`LootSheet`); the stat pick draw (`drawStatPick`) and the Level Up screen (`TowerLevelUpSession`); ability checks and the d20 dialog; weather effects and field anomalies; clan dice and Resonance; potion heal; the fanned hand (`ClanHandFan`); the people and calling cards and the hero doll (`race_profession_screen.dart`, `hero_doll.dart`); the die's ring of faces (`DieSlotRing`); the ability radar and Level Up art; the settings flag notifier (`PersistedFlagNotifier`); the recap recorder.

## Seen on the way, outside the brief

- **Old Tower rules still carried.** New climbs play rules 16 (`towerRulesLive`). The story's Level Up screen in the Tower (`towerPendingPicks` returns 0 from rules 2, `tower_run.dart:1716-1721`), the tarot and row cards (`tower_tarot_card.dart`, the `_card` path of `tower_offer_view.dart:555-800`) and the hand-built spoils lines are reached only by a climb saved before rules 2. A climb is one sitting's save, so retiring rules 1 would remove more code than any item above. A manager and Core decision.
- **The app's Tower fight rolls a battlefield condition** the bot does not play (`tower_bot.dart:66-68` says so); A4 would make that explicit in one place.

## What was checked, and what was not

**Read on both sides:** fight entry and setup, hero building, session building, level-up, loot and gear wear, smithing, skill merge, clans (tables, gifts, standing, rank), weather (rules and the chip), saves, settings switches, the two auto-play loops, death recap and end screens, fight tips, die choosing, the bots' fight setup and die trials, the clan cards, the l10n table (by script, exact matches only).

**Skimmed (headers and signatures only):** `tower_events.dart` (1,523 lines), `tower_pouch.dart`, `tower_doors.dart`, `tower_rules4.dart`, `tower_mastery.dart`, `tower_coins.dart`, `tower_run.dart`, `tower_tables.dart`; the Tower's ink weather files; `offer_dialog.dart`; the story's shops.

**Not looked at:** the tests' own duplicates; the story's ship, voyage, expedition, camp and politics screens (no Tower counterpart found by name); near-duplicate strings; assets; the Maps and Art areas.

**Not done:** no test, analyzer or app run. A1, A2 and A8 are defects by reading; each needs one test or a hand check before a fix is planned.
