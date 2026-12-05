# The Green Descent: rules proposal (Core)

Core, 5 December 2026. The user's idea: a second climb-like mode that goes down into a jungle titan's ruins, picked at the Tower's door instead of the Ashen Tower. This note proposes rules and code shape only. No numbers are final; they come from sweeps.

The user's picks:
- a branching map: 2–3 paths per depth that cross and rejoin;
- the Tower's core (fights, dice, hero, clans, Ash Marks, the record);
- its own foes, events and boss.

Narrative writes the lore and the foes, Maps and UX draw it, and Core builds after the current queue.

## The user's decisions (5 December 2026)
- **Name:** "The Green Descent" / « La Descente verte » (Narrative's strings).
- **Length:** 24 depths in 4 stretches, as proposed (§1).
- **The map:** the whole map is visible from the start. Every node shows its kind and its edges from depth 1, so no reveal rule is needed (see the answers to Maps below).
- **Entry:** open from the first run. Both plates show on "Choose your way" with no Tower win needed (§3).
- **Shared progress:** Ash Marks, unlocks, Heat, mastery, favour and clan rank are shared; best depth, runs and wins are kept per mode (§5).
- **Trials:** the Tower's trials (clans from the hero, every calling open, calm first fight, skill on a face) apply to the Descent through the same switches. There are no separate Descent switches.
- **Boss:** the Gardener, at depth 24 (the heart).
- **Fever:** for now only the Descent's name for Heat: the same levels, curses and unlocks, with no new mechanic. If the user decides otherwise, it gets its own note.
- **Build:** the 6-PR plan (§7) stands, behind an OFF switch (`descentLive = false`). It starts only once the current queue (v2.10.179–.184) has merged, and the manager reserves the versions then.

## 1. The map

### Shape
- **Depths:** 24 (Tower: 30 floors).
  - A depth is one step down; the run ends at the titan's heart, depth 24.
  - Fewer steps than the Tower, because each depth asks a route choice as well.
- **Nodes per depth:** 3 lanes, and 2 or 3 nodes live at each depth.
  - Depths 1, 12 (the mid boss) and 24 (the heart) have one node: every path passes through them.
  - A gate depth (6 and 18, the Tower's wardens) also has one node.
  - So the map is four stretches of 4–5 depths that open into lanes and close again at a gate. That is the "cross and rejoin".
- **Edges:** from a node on lane *l* at depth *d*, a path goes to the node on lane *l*, *l−1* or *l+1* at *d+1*, where one exists.
  - Each node keeps 1 or 2 ways down. At least one way is guaranteed, and every node is reachable from depth 1.
  - Paths may cross, as on a route map: the lane-to-lane edges cross when drawn, with no special rule.

### Node kinds and weights
Weights per stretch, all to tune:

| Kind | Share | Notes |
|---|---|---|
| fight | ~50% | the Tower's ordinary floor |
| elite | ~12% | an Elite or Elite pack, a better card |
| event | ~15% | the Descent's own events (Narrative), Tower event mechanics reused: checks, parleys, rivals |
| rest | ~8% | heal or train, one choice |
| shop | ~8% | the Tower's merchant |
| treasure | ~7% | a card table with no fight |
| gate / mid boss / heart | fixed depths | wardens and bosses |

### Placement rules
- No rest or shop on the first depth of a stretch.
- No two elites in a row on one lane.
- At least one rest on some lane before each gate.
- At least one shop per half of the descent.

### Seeded and replayable
- The whole map is a pure function of the run's seed and its rules version, built once: `descentMapOf(seed, rules)`. It is never saved.
- The run saves only the path taken (the list of node ids), the same way the Tower saves its door choices.
- Each node's contents (foes, affixes, event roll, table) come from `towerRandom(seed, nodeId, stream)`, keyed by node id instead of floor. So a node is the same whichever path reaches it, and a resumed run rebuilds exactly.

## 2. What is reused and what is new

**Reused as they are:**
- **The hero:**
  - `towerHeroOf` replays the run's cards, gear, level ups, skills, die choice and die upgrades;
  - the hero code reads a run's taken table, keyed by step instead of floor.
- **Fights:**
  - `TowerFightSession`, `towerBotFight`;
  - the fight opening (`fight_opening.dart`);
  - foe scaling through `TowerFloor`, built per node.
- **Rewards and the run's economy:**
  - cards, tables and rarities;
  - coins, the merchant and the coin sink;
  - bargains, clans, oaths, clan rank and mastery.
- **Events:** the check and its dice, parleys, rivals, and the result records.
- **Records and progress:** `TowerProgress` (marks, unlocks, Heat, mastery, favour) and the end screen and recap (`TowerKiller`, death lines).
- **Trials and switches:** they apply as they do in the Tower, with each run recording its own.

**New modules:**
- **`descent_map.dart`:** the map generator, node kinds, edges, `descentMapOf`, path validity.
- **`descent_run.dart`:** a thin layer on `TowerRun`.
  - It adds the mode, the path, and the current node.
  - `floor` becomes "depth reached", so the existing code keeps working.
- **`descent_nodes.dart`:** builds a `TowerFloor` for a fight, elite or boss node, from its own foe pools and its own curve. It also handles rest, treasure and the shop node.
- **`descent_tables.dart`:**
  - the depth budgets (the Tower's `towerBudgets`, by depth);
  - the gates and bosses;
  - the foe pools: jungle and titan foes from Narrative's list, which are enemies.json records that Core adds.
- **Descent events:** new kinds only where a Tower kind won't do.
- **The bot's route choice:** a node score from hero health, coins and node kind (§6).

## 3. Save format and mode
- `TowerRun.mode`: `'tower'` by default, so old saves read as Tower; `'descent'` for a descent. It is saved only when it isn't the default.
- New descent fields, saved only for a descent:
  - `path` (node ids taken, in order);
  - `node` (the node the run stands on).
- `depth` is `path.length`.
- Same storage keys (`tower_run_v1`, `tower_marks_v1`): one run at a time across both modes, as today. The start screen offers the mode only when no run is open.
- **Entry (decided):** both modes are open from the first run. There is no unlock and no Tower win needed; while the switch is off, only the Tower plate shows.
- The run's `rules` keeps meaning the rule set, and descents start at their own `descentRulesLive`. A later change to the map makes a new rules number, so saved descents replay the map they began with.

## 4. Difficulty by depth
- **The foe curve:** the Tower's `extra` budget per depth, scaled so depth 24 matches the Tower's floor 30 in hit points per fight. Elites, gates and the bosses get the Tower's multipliers.
- **The lanes:**
  - A lane's risk comes only from its node kinds: more elites mean more reward and more risk.
  - The foes on a depth are the same strength on every lane, so a route is a choice of reward and recovery, not of difficulty.
- **Early depths:**
  - The Tower's gentle start applies as is (the blow cap and the foe dice read on depths 1–8).
  - The calm first fight trial applies to depth 1 if it is on.
- **Heat:**
  - The same Heat levels and curses, keyed by depth band instead of floor band.
  - A Heat won in one mode opens it in both (§5).
  - **Fever (decided for now):** the Descent shows Heat as "Fever". It is the same value, the same levels and the same curses: a label only (Narrative's strings), with no code beyond picking the string by mode.

## 5. Records, marks and Heat across both modes

| What | How it is kept |
|---|---|
| Ash Marks | one purse, earned by both, spent in the same shop |
| Unlocks | shared: a calling, die or perk bought opens in both |
| Heat | shared, the highest won in either mode opens the next |
| Mastery, favour, clan rank | shared, earned by both |
| Best depth / best floor | per mode (`bestFloor` stays the Tower's, `bestDepth` added) |
| Runs and wins | per mode, with a shared total for the existing screens |

- Marks per depth are set so a full descent pays about what a full climb pays (to tune).
- The first-win bonus is per mode: winning a descent for the first time pays it once more.
- An old save holds only Tower fields. The new fields are 0, and nothing is migrated.

## 6. The bot and the sweep
- **The bot:** `playDescentRun(seed, data, progress, …)`.
  - It shares the Tower bot's card, gear, store and event choices and its fights.
  - What's new is the route choice at each fork. It scores each next node:
    - a rest scores high when health is low;
    - a shop scores high when the coins can buy;
    - an elite scores high when health is high;
    - treasure always scores some.
  - Then it picks the best, with a seeded tie-break.
- **The sweep:** `qa_descent_sweep_test.dart` (QA's) with the Tower sweep's knobs.
  - It reports wins, deaths by depth band, the route chosen (node kinds per climb) and marks per climb.
  - Target: no unlocks and all unlocks in about the same win bands as the Tower's, Heat 0 and 3.
- **The first pins:** set only once the numbers are agreed, as for the Tower.

## 7. PR plan (sizes are rough)

| # | PR | What | Size |
|---|---|---|---|
| 1 | Map | `descent_map.dart`, generator, rules, tests (every node reachable, gates single, placement rules), no UI | ~400 lines |
| 2 | Run | `TowerRun.mode`/`path`/`node`, JSON, `descentStart`, node → `TowerFloor`, hero replay by step, progress fields; a switch, off | ~500 |
| 3 | Foes and budgets | Narrative's foes in enemies.json, the depth budgets, gates and bosses; tests | ~300 + data |
| 4 | Bot and sweep | route choice, `playDescentRun`, QA's sweep; first numbers to the user | ~350 |
| 5 | Events and nodes | rest, treasure, the descent's events (Narrative's text) | ~400 |
| 6 | Tune and switch on | numbers from the sweeps, pins, the start screen's mode choice (UX's) | ~200 |

UX and Maps build the map screen and the node screens alongside PRs 2–5, on the API of PRs 1 and 2. Narrative supplies the foes before PR 3 and the events before PR 5.

## Open questions for the user (answered, see "The user's decisions" at the top)
1. **Length:** 24 depths with 4 stretches (proposed), or the Tower's 30?
2. **Can the player see the whole map from the start (proposed), or only the next two depths?**
3. **Shared Heat (proposed), or each mode its own?**
4. **Do the Tower's trials (clans, callings, calm first fight, skill on a face) apply to the Descent from the start, or does it ship with only the Tower's defaults?**

## Answers to Maps (map screen)
1. **At most 3 nodes per depth.** There is no 4th lane. A depth has 1 node (depths 1, 6, 12, 18, 24), or 2 or 3. `descentMapOf` asserts this, and the map screen can size for 3 columns.
2. **"Next two depths only" (not chosen: the user picked the whole map).** Kept for the record, if a later trial wants it:
   - The two depths below the current node are shown in full: each node, its kind icon and its edges.
   - Below those, the screen shows only that the depths exist: a faint row of unlabelled dots, so the lane count reads, with no kinds and no edges.
   - Fixed-depth nodes (gate, mid boss, heart) always show, kind included, so the player can plan towards them.
   - Visited nodes and the path taken stay drawn.
   - The rule would be one Core helper, `descentRevealOf`. With the whole map shown, PR 1 doesn't build it: every node is *known*.
3. **No path skips a depth.** Every edge goes from depth *d* to *d+1*.
   - The "Collapsing floor" event drops the player one depth, as a forced move along an edge. The player doesn't choose the lane; it is seeded among the node's ways down. The skipped choice is the loss.
   - The node landed on is played as normal, so there is no jump past a depth and nothing is drawn across rows. The map shows it as a normal edge with a "fell" marker on the path (a flag in the saved path entry).
   - If Narrative later wants a true two-depth drop, it would be a separate rule with its own edge kind. I don't propose it: it breaks the "every depth asks a choice" rhythm and the guaranteed rest before each gate.
