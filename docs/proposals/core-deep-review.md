# Core deep review: game mechanics (2 December 2026)

Data: greedy bot, every unlock, each calling on seeds 1–4000 (20,000 climbs a Heat).
Live is main on 2 December 2026 (rules 11, R1 on). Doors is the doors flip as built, before the fix below.
Code: `origin/main` (v2.10.105). The bot is not a player: its picks show its own rules, not human taste.
Method: QA's same-seed sweep (`test/qa_tower_sweep_test.dart`, `TOWER_SWEEP_CROSS=1`, policy greedy, every unlock).

## Top 5

| # | Item | Size | Needs |
|---|---|---|---|
| 1 | Fix the floor-8 spike before the doors go live (**decided: option A, in the doors flip**) | S | none |
| 2 | Give coins a late sink: climbers die with half their coins | M | UX, Narrative |
| 3 | Meta progression runs out after about 16 climbs | M | UX, Narrative, Art |
| 4 | Remove the automatic picks and the dead options | S–M | Narrative (text) |
| 5 | Log card ids and doors in the sweep, and run it on isolates | S | QA |

---

## 1. Tower

### 1.1 Doors: floor 8 becomes the death floor (rank 1, S, none)
- Heat 0, deaths on floor 8: live 3.1% of climbs, doors 7.4% (with the ranger band scale 7.2%). Heat 3: 3.8% → 5.6%.
- Floor-8 Elite fights per 10,000 climbs: live 1,107 (lost 15.0%), doors 3,616 (lost 18.1% plain, 11.6% as shortcut). The Elite door after floor 7 triples them.
- Floor-4 Elites (fork 1) cost almost nothing (0.1–0.5% lost). So the fork-2 Elite is the problem, not the Elite door.
- The doors move deaths, they do not add them: top 16.5% → 17.5% at Heat 0 (not paired), floor 15 deaths 8.4 → 7.3%, floor 30 11.2 → 9.3%.
- Already live, without doors, floors 8–9 kill 7.7% of Heat-0 climbs, more than the floor-10 boss (2.3%).
- The sweep has no door record, so door choices are inferred, not counted (`tower_records.dart` has no `TowerDoorRecord`).
- **Decided (the user, option A, QA's #1317):** no Elite door at the forks after floors 3 and 7 (`towerDoorFirstEliteFork = 2`), in the doors flip. Measured with the ranger band: floor-8 deaths 3.8% (Heat 0) and 3.6% (Heat 3), the Stairs' deaths 10.4% (live 12.0), the mean floor 21.2 (live 20.9), the top 18.6% (live 16.5). Still open: why floor-8 Elites lose 15% when floor-4 Elites lose 0.1%.

### 1.2 Economy: players die rich (rank 2, M, UX + Narrative)
- Heat 0: dead climbs earn 65.7 coins and keep 30.9 (47%). Won climbs earn 129.8 and keep 65.7 (51%). Coins end with the climb (`tower_coins.dart` header).
- Store visits: 90% buy something, mean 13.4 coins paid. Stock: boon (35,924 bought), salve (26,156), potions (3,448). Nothing else.
- Floor-19 merchant: 40.4 coins in hand, 16.2 spent. Floor-26–29 stores: 53–66 in hand, about 16 spent. One boon (15) caps the spend.
- Rerolls and stall boons are the best trade in the Tower (+3.3 points for 0.2 minutes, `docs/qa/tower-speed-2.10.79.md`), so the sink is good but too shallow.
- **Proposal:** a second and third boon at a rising price; a late-band service (smith one die face, borrowed from `combat/face_smithing.dart`; banish already exists). Optionally bank leftover coins as marks at 10:1.

### 1.3 Meta progression runs out (rank 3, M, UX + Narrative + Art)
- To buy everything: unlocks 210 + perks 405 + trims 50 = 665 marks (`tower_tables.dart:1268`, `tower_coins.dart:412,501`). First-win bonuses add 30 + 5×20.
- Marks per climb: 41.5 (Heat 0) to 62.8 (Heat 4). So the shop is empty after about 12–16 climbs (5–8 hours, using the speed note's ~17–30 min a climb).
- After that only the Heat ladder and the Ash trim are left. One perk slot only (`towerPerkSlots = 1`).
- `TowerProgress` keeps bestFloor, runs, wins, heatWon(By), lastClimb. No per-calling best floor, no history, no challenges.
- **Proposal:** per-calling mastery (a small line of unlocks per calling, earned by floors with that calling); a second perk slot opened at Heat 3; Tower records worth chasing (fastest win, deepest per calling).

### 1.4 Choice depth (rank 4, S–M, Narrative)
Take rate when offered (Heat 0) and win rate of that climb, took vs skipped, same offer, by band (floors 1–10 / 11–20 / 21–30):
- **Near-automatic:** clan oath 100% (the only card), bargain 95.5%, rare 92%, gamble 85%, fuse 85%, purse 75%.
- **Almost never:** gear on a Level Up table 3.4% (186 of 5,459), the supplies pouch 14.9% when dealt, stat picks 16.7%.
- **Most picks change little:** took vs skipped differs by under 2–3 points for skill, rank-up, spell, stat pick, purse and gamble in every band.
- **Strong:** rare in band 3 (47.6% vs 37.1%), fuse in band 2 (28.1% vs 18.5%). Late bundles and late gear look like traps (38.1 vs 45.7%, 39.5 vs 43.9%), but the bot takes bundles when hurt, so this is confounded.
- **Gamble is not a gamble:** taken outcomes are 78% good (gilded 39%, twin 28%, hoard 11%; wound 8.8%, dud 7.4%, spill 5.7%).
- **Events are near-free:** a shortcut taken is won 95.7% of the time; a rival is lost 2%; checks pass 68–73%.
- **Charisma:** checks test only wisdom, strength and dexterity (40,136 checks). Charisma feeds 1 parley in 3 (`towerParleyAbilities`, `tower_tables.dart:1157`). Parleys: 30,254 met, 49% talked, 67% of talks passed. A stat pick into Charisma is the weakest pick: it helps one parley in three and nothing in a fight.
- Stat picks by calling are skewed by the bot: cleric 79 and ranger 105 picks, rogue 7,349 and warrior 7,901.
- Clan pouches are skewed: Dominion chosen 47.9% when dealt, Penitents 26.6%. Warrior takes Dominion 7,567 times and the Mire 1,920. Rogue takes the Mire 7,040 times and the Compact 1,711.
- **Proposal:** raise the gamble's bad outcomes to about 35%; give shortcuts a real cost; remove Charisma from Tower stat picks or give it a fight effect (a parley mid-fight, or a foe's morale); drop gear from Level Up tables or make it rare-quality. Needs Narrative only for card text.

### 1.5 Heat ladder (rank 6, S, none)
- Win %: 16.5 / 13.2 / 10.0 / 7.5 / 4.9 / **0.2**. Mean floor: 20.9 / 20.3 / 19.1 / 17.7 / 17.1 / **14.0**.
- Ash is a wall: the step from Pyre is 4.7 points, the others 2.6–3.5. At Ash, 14.3% of climbs die on floor 15; floor-30 deaths fall to 0.7% because almost nobody gets there.
- Smoke (Heat 2) turns the floor-10 boss into a wall: 2.6% → 10.3% of climbs die there.
- Heats 3, 4 and 5 are identical on floors 1–10 (same deaths and losses to the decimal). By design (Pyre and Ash start at floor 11, `towerHeatUpperFloor`), but a third of a high-Heat climb replays Heat 3.
- Marks rise with Heat (41.5 → 62.8) although climbs get shorter: fine, but it speeds up 1.3.
- Human wins most at every Heat (17.6% vs orc 15.3% at Heat 0). Callings stay within 2.1 points at Heat 0 (cleric 15.7 to warrior 17.8).
- **Proposal:** Ash at 1.06–1.08 foes (now 1.12, or 1.09 on the retune) and one Ash rule on floors 1–10, aiming at 1–2%.

### 1.6 Weather (rank 9, none)
- QA's paired sweep (`docs/qa/tower-weather-2.10.101.md`): weather makes the Tower slightly easier (+0.2 to +0.55 floors), not harder. The ranger gains most (+0.69 floors).
- **Proposal:** if weather should be a challenge, make the foe-side element factor smaller than the hero side. S.

## 2. Story mode

### 2.1 The story simulator does not play several systems (rank 7, M, QA)
- No `sim_*` or `autoplay_*` file mentions ships, sea events, the forge, contracts or rival hunters (grep). Those systems have no balance numbers.
- The walk takes 86% of simulator time, outside fights (`docs/proposals/core-ideas-round-4.md` #2). Unverified whether it has been profiled since.
- **Proposal:** add the sea and the forge to the autoplay first, since they cost and pay gold.

### 2.2 Duplication between the modes (rank 8, S, none)
- The Tower keeps its own copies: enemy stats (`towerEnemyStats`, `tower_tables.dart:1380`), dice faces (`towerDiceTable`), skill rarities (`towerSkillRarities`, :1206) and its own clan tables (`tower_clans.dart`). A change to the story data does not reach the Tower, and the reverse.
- That separation is intended (the story softening left the Tower byte-identical, `docs/qa/story-1.932.md`), but nothing lists the overlays.
- **Proposal:** a guard test that lists every Tower override of `enemies.json` and `dice.json`, so a future change is a choice, not an accident.

### 2.3 The modes are separate (rank 10, L, Narrative + UX)
- Nothing outside `lib/data/tower/` reads `TowerProgress` (grep).
- **Tower → story:** the card table with reroll and banish for story loot; the death recap; doors as road forks (`road_events.dart`).
- **Story → Tower:** clan standing (`approval.dart`, `clan_affinity.dart`) as a persistent Tower clan rank that the oath and pouches feed; face smithing as the coin sink (1.2); the forge's materials as Tower spoils.
- Unverified: the story's gold economy (14 shops, 134 items) was not measured in this review.

## 3. Optimizations (code reading)

### 3.1 Sweep speed (rank 5 with 5.1, S, QA)
- 10,000 climbs take about 3 minutes (doors 4 min 15 s), about 18 ms a climb, in one test process. Today the halves are run by hand (`TOWER_SWEEP_FIRST`).
- **Proposal:** run the sweep's seeds on an isolate pool inside `test/qa_tower_sweep_test.dart`, one isolate a core. Expect close to N× faster. Check byte-identical output.

### 3.2 `towerHeroOf` replays (rank 11, M, none, unverified)
- `tower_bot.dart` calls `towerHeroOf` at 15 sites. Each builds a long key string per floor (`tower_hero.dart:382`). A die trial rebuilds the hero (`tower_bot.dart:723`). The cache holds 4,096 heroes.
- **Proposal:** profile one batch. Reuse the hero inside one bot step; build the key incrementally.

### 3.3 Saves (rank 12, S, none)
- The Tower save is small: `TowerRun.toJson` holds per-floor maps and flags. `TowerProgress` embeds one full `lastClimb`. Fine.
- The story autosave writes three prefs keys on every choice, including the whole `history` list and the visited set (`providers/story_providers.dart:231–247`). Both grow without a cap.
- **Proposal:** cap the history (the back button needs a few steps) and debounce the write. Unverified: actual save size on a long game.

## 4. New features

- **The late walls** (the user's ask, numbers first, next after the doors flip): the mage and the warrior on floor 30 (11.8% and 15.9% of their climbs end there), the rogue and the ranger at the floor-20 boss (13–15%). Probe a calling's scale on those floors, as the ranger's early band was done.
- **Daily climb** (rank 13, M, UX): the climb is already deterministic by seed. One shared seed a day, with its doors and weather, and a personal best. Cheap replay value.
- **Per-calling mastery** (see 1.3).
- **Heat modifiers à la carte** (rank 14, M, UX + Narrative): pick 2–3 rules instead of a fixed ladder, marks scaled by what is chosen.
- **Tower clan rank** that the story's standing can raise (see 2.3, L).

## 5. Instrumentation (rank 5, S, QA)
- The sweep logs card kinds, not card ids. Per-skill, per-item and per-stat pick rates cannot be measured. Door choices are not logged at all.
- **Proposal:** add `id` to each offered card and a `TowerDoorRecord` (door kinds offered, door taken). Then 1.4 can name individual dead and dominant cards.
