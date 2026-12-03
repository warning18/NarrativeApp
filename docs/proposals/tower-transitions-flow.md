# Tower transitions: the flow (Core's part)

**Ask (the user, through the manager, 3 December 2026):** make the Tower's transitions between actions and screens better. UX does the look and the motion. This note is the flow: the order of the steps, what each one shows, what survives a resume, and the hooks UX needs to animate a change.

**Status:** proposals only. No code.
- Each change that moves the game sits behind a new rules number or an off switch, saved per climb as the doors and weather are. A climb already under way keeps its flow.
- The two bug fixes (B1, B2) change no rule; they make the app keep what it already promised to keep.

**Source:** `origin/main` v2.10.113 (rules 13 live: doors, weather, pouches, rare cards).
- The game logic is in `lib/data/tower/`.
- The screens are in `lib/screens/tower/`. The step a screen shows is worked out from the run's fields (`tower_floor_screen.dart:380-648`); there is no step enum.

## One climb, step by step

| # | Step | What marks it | What moves it on | Screen |
|---|---|---|---|---|
| 1 | Start: people, calling, Heat | no run | `TowerController.start`, saved before the floor opens | `TowerStartScreen` → `RaceProfessionScreen` |
| 2 | Floor landing | `climbing` | Fight | `_FloorIntro`: foes, tags, weather, HP, dice |
| 3 | Fork: the doors | `towerDoorPending` (after floors 3, 7, 12, 17, 22, 27) | tap a door, then Take → `towerTakeDoor` | `TowerDoorStep` |
| 4 | Floor event | `_eventOf(run)`: shortcut or parley modal, store, rival line, test line | its choice, saved on tap | over `_FloorIntro` |
| 5 | Fight | `fightBegun` saved on round 1 | win: auto-leave after 1.5 s; loss: Continue | `FightScreen` |
| 6 | Loot pouch | `atPouchStep`, table loot | tap a pouch → `towerOpenPouch` | offer view, pouch step |
| 7 | Loot cards | `choosing`, offer | Take (held locally), then Confirm → `towerPick` | card table → `TowerPickConfirm` or `TowerGearReplace` |
| 8 | Oath (when due) | table oath | Swear or Not now | `TowerOathMoment` |
| 9 | Level Up (each pending) | pouch step, then cards, then Confirm | as 6 and 7 | the same views |
| 10 | Setback test | `checkPending` | Face it (forced) | modal over the floor |
| 11 | Next floor | `towerAfterTable` → `floor + 1`, then store and doors dealt | — | back to 2 (or 3 on a fork landing) |
| 12 | End | `dead`, `won` or `abandoned` | `TowerController.end` banks marks, then removes the run | `TowerEndScreen`: line, recap, tally |
| 13 | Climb again | — | same hero: `start`; or the start screen | `TowerEndScreen` buttons |
| 14 | Resume | the saved run | Continue the climb | start screen → floor screen |

## Findings

### (1) Taps with no choice
- **Take, then Confirm, on every card.** Take only holds the card locally (`tower_floor_screen.dart:597-604`); Confirm applies it (:504-553). With pouches, one loot table costs three screens (pouch, cards, confirm), and each Level Up the same. Confirm is a second "are you sure" on a choice already made.
- **The doors: select, then Take** (`tower_door_step.dart`). Here the select step earns its place, because it shows the door's details before committing.
- **"Continue the climb" on an empty offer** (a revisited floor, or a Pyre floor with nothing dealt; `tower_offer_view.dart:1295-1306`): nothing to choose.
- **Face it** on a forced setback test: one tap, no choice (`:390-403`).
- **The gamble reveal**: a dialog closed by a tap (`tower_rules4_views.dart:205`).
- **The defeat Continue**: it only leads to the end screen.
- **A merchant's landing**: Fight is hidden while the store is open (`:974-979`), so the player taps Leave, then Fight.

### (2) Order that hides what the player needs
- **The next floor's foes and weather** are fixed by the seed, but shown only on the next landing. The loot and Level Up tables are chosen without them, for example a fire skill before a rain floor (Fire −30%).
- **HP is missing** from the card table, the pouch step, the confirm sheet and the door step. It is only behind the Stats bookmark. Supplies against Purse (Purse costs HP) and the Rest door (which shows its heal, not the HP it would fill) are chosen blind.
- **The doors are dealt after the fork floor's tables** (`tower_levelup_loot.dart:820-827`), though fixed by the seed, so the Level Up on floor 7 can't plan for the fork.
- **The confirm sheet's coins are short**: it shows the base amount, without the Hexborn and Elite-door coins the run then pays (`tower_floor_screen.dart:528` against `tower_levelup_loot.dart:520-521`).

### (3) Steps lost or repeated
- **B1. A won fight is lost if the app is killed in the 1.5 s victory auto-leave**, or between the fight's close and the next save.
  - The save still holds `fightBegun`, and a load turns `fightBegun` into a loss (`tower_providers.dart:90-102`).
  - The same window drops a real defeat's killer, so its end screen has no recap.
  - Verified in the code.
- **B2. Climb on the start screen overwrites a saved climb.**
  - The Climb button stays on while "Continue the climb" is shown (`tower_start_screen.dart:204-207`, 256-261).
  - `TowerController.start` saves the new run over the old one with no prompt, and the old climb's marks are never banked (`tower_providers.dart:128-158`).
  - Verified in the code.
- **Repeated on resume:**
  - the gear question, because `_pickGear` saves twice;
  - the first clan of the oath moment.
  
  Both are harmless.
- **Lost on resume:**
  - the gamble reveal, because only `_pick` reads `lastGamble`;
  - a held card or door, though nothing had counted yet.
- **Double taps:**
  - "Climb again, same hero" (`tower_end_screen.dart:81-91`) has no busy guard, so two taps can start two runs (the second overwrites the first).
  - `openPouch` has no in-flight flag (unconfirmed race).
  - A second tap on Confirm or Replace/Keep can hit `_pending!` after it is cleared (unconfirmed).
- **Back** from any step returns to the start screen and loses only local state.

### (4) Hooks for "what just changed"
- **Today:**
  - one session-only flag, `_newEvent`, set in `setRun` (`tower_providers.dart:164-197`);
  - the ladder and sky compare floors on their own;
  - the standing toast keeps its own before and after.
- **Every move goes through `TowerController.setRun`.** It holds both the run before and the run after, so it is the one place a change can be captured.
- **Fight damage against recovery** can only be split in `_fight`, which holds the run before the fight, `healthLeft` and the run after.

## Proposals, ranked by value against risk

| Rank | Change | Value | Risk | Behind | Who |
|---|---|---|---|---|---|
| 1 | **B1: keep a won fight on resume.** Save the fight's result as it ends, before the victory screen's auto-leave: `towerFightResult(run, won, healthLeft, …)` saved through `setRun`, then the pop. A load with `fightBegun` and a saved result applies the result, not a loss. | High: a win is never lost | Low: one more save; old saves read as today | none (a fix) | Core (data, provider), UX (one call in the launcher) |
| 2 | **B2: Climb with a saved climb asks first.** "Abandon the climb on floor N? Its marks are banked." On yes, `towerAbandon` → `end` (banks), then start. | High: no silent loss | Low | none (a fix) | UX (dialog), Core (provider order), Narrative (two strings) |
| 3 | **Guards:** a busy flag on "Climb again, same hero", `openPouch` and Confirm/Replace (ignore a second tap while one is in flight). | Medium | Very low | none (a fix) | UX, Core (provider) |
| 4 | **A change event from `setRun`:** `TowerChange {floorFrom, floorTo, healthFrom, healthTo, maxHealth, coinsFrom, coinsTo, gained: [reward], xp, eventResult, doorTaken}` on a stream (`towerChangesProvider`), worked out by comparing the run before and after. Read-only, nothing saved. | High for UX: every screen can animate a delta instead of jumping | Low: pure compare, no rule touched | none (new, read-only) | Core (the compare, tests), UX (consumers) |
| 5 | **HP on every choosing screen** (cards, pouch, confirm, door step) as a read-only band, plus the Rest door's "fills to N/M". | High: Purse, Supplies and Rest stop being blind | Low | none (look); Core exposes `towerHealthOf(run, data)` (current/max) | UX, Core (accessor) |
| 6 | **One tap to take a card** (Take applies; the confirm sheet becomes an undo toast for 3 s, or goes). | High: about a third of the taps between floors | Medium: no undo after the toast; a misclick costs a card | new switch `towerOneTapPick`, saved per climb | UX, Core (flag) |
| 7 | **"Next floor" preview on the tables:** foes, the boss band and weather of floor + 1 in a small strip. They are fixed by the seed already (`towerFloorOf` on floor + 1). | Medium: better picks; a teaching moment | Low: no rule change, but it reveals more, so the user decides | new switch `towerNextFloorPreview` | Core (`towerNextFloorOf`), UX |
| 8 | **Auto-advance where nothing is chosen:** an empty offer goes straight on; the gamble reveal and Face it play as a timed banner with tap-to-skip; Fight stays shown with an open merchant (Fight closes the store, as Leave does). | Medium | Low-medium: a reveal missed if one looks away; keep tap-to-hold | new switch `towerAutoAdvance`, saved per climb | UX, Core (store-close order) |
| 9 | **Deal the doors with the fork floor's tables, not after**, so the fork's Level Up sees them. | Low-medium | Medium: it changes when `doorOffer` is saved; old saves need a path | new rules 14 | Core |
| 10 | **Confirm sheet coins correct** (base + Hexborn + Elite door): use the run's own `towerCoinsFor(...)`. | Low | Very low | none (a fix) | Core (accessor), UX |

## Order of work
1. B1, B2 and the guards (3), as fixes now: one Core PR plus a small UX one.
2. The change event (4) and the HP accessor (5), Core first, read-only, no behaviour change; UX builds the motion on them.
3. One-tap pick (6), auto-advance (8) and the next-floor preview (7), each behind its own switch and off at first. The user tries them on the phone before any goes on.
4. The doors' timing (9): only if the user wants it after 7, since 7 covers most of its value.
