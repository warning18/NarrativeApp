# Tower doors: ruleset 12, built and switched off

The design is R3 in `docs/proposals/tower-round-core.md` ("Doors
(redesigned, 1 December 2026)"), approved by the user. This note records what
was built, how it was measured, and where it departs from the design.

## What is built

- **Ruleset 12** (`towerRulesMax` 12, `towerRulesLive` stays 11). It is rules
  11 plus the doors, behind `towerDoorsLive = false` (`tower_doors.dart`). The
  switch is saved per climb at the start (`TowerRun.doorsOn`), as the pouches
  and the rare cards are. A rules-12 climb with the switch off plays as rules
  11, so nothing changes for the player now.
- **Forks.** `towerForkFloors = [3, 7, 12, 17, 22, 27]`. Each fork stands on
  the landing above its floor (4, 8, 13, 18, 23, 28), after the floor's card
  and before the next fight. The landing is offered on arriving there by any
  route, a rival's or shortcut's skip included. A fork that a skip jumps over
  is saved as `skipped`.
- **Doors.** Each fork has three doors of three different kinds, and one of
  them is always an Event. The doors are drawn on the board stream at index
  4000+k, and the event's and market's numbers at 4100+k, so no other draw
  moves.
  - **Event**: a skill test, a parley, a rival or a shortcut. Each plays on the
    landing's floor exactly as today, with its modal. A skill test passed
    through a door raises the next floor's loot one chest tier. The skill
    test is offered only while a setback is left.
  - **Market**: the merchant or the bargain, opened on this landing. They are
    drawn in today's landing shares, merchant 1 to bargain 2.
  - **Rest**: heals 30% of max health, or 15% at Ash.
  - **Elite**: the floor is fought as a shortcut's (`towerShortcutFloor`,
    ×1.35). Its loot is +1 chest tier and it pays +2 coins. Its +1 XP is the
    Elite's own (3 instead of 2), and the Elite's own band coin is paid too.
- **No double choice.** On a door climb, the fork floors and the floors after
  them have no random floor event and no landing store of their own.
- **Save.** The run saves `doorsOn`, `doors` (one door id per fork, in fork
  order; an unknown id reads as a rest) and `doorOffer` (the three doors
  while the player chooses). A save from before reads the doors as off.
- **Bot.** Under 50% health it takes Rest. Over 80% health, before a floor
  that is not a gate, it takes Elite. With 15 coins or more it takes a
  merchant. Otherwise it takes the Event if it is a shortcut it would take or
  a parley it would talk at. Otherwise it takes the first safe door (Market or
  Rest).
- **Door calling scale (variant S2, built in).** On door climbs only, each
  calling's foes are scaled by `towerDoorCallingScale`, on top of rules 11's
  scale. Read against rules 11's scale, the effective values are cleric
  1.022, ranger 1.022, rogue 1.045 and warrior 1.054.

## Measure

**Method.** Every unlock was owned and the pouches were on as live. Rare
cards were off. The greedy bot played QA's same-seed method: every calling
played the same seeds. Heat 0 used seeds 1 to 4000 (20,000 climbs a side) and
Heat 3 used seeds 1 to 2000 (10,000 a side). "Paired" is the mean difference
in wins on the same seed and calling, with its 95% half-width.

| | rules 11 | rules 12, doors on (S2) |
|---|---|---|
| Heat 0 top | 15.43 | 15.21 (paired −0.21 ±0.59) |
| Heat 0 callings (cleric / mage / ranger / rogue / warrior) | 16.0 / 14.5 / 14.9 / 15.1 / 16.7 | 16.5 / 13.8 / 14.7 / 16.4 / 14.8 |
| Heat 0 spread | 2.25 | 2.70 |
| Heat 3 top | 7.07 | 7.36 (paired +0.29 ±0.61) |
| Heat 3 spread | 2.45 | 2.65 |
| Events a climb, all (won climbs) | 8.8 (12.7) | 9.5 (14.1) |
| Doors chosen a climb (won climbs) | — | 3.9 (5.8) |

**Which doors the bot took** (Heat 0): Market 43.5% (bargain 27.4%, merchant
16.1%), Elite 26.5%, Rest 18.0%, Event 12.0% (parley 10.3%, shortcut 1.7%).
It never took a skill test or a rival: its policy names neither. When
offered, the bot took Rest 27%, Elite 40%, a Market 65% and a merchant 72% of
the time. At Heat 3 it took Rest 34% and Elite 34% of the time when offered.

**Variants** (Heat 0, seeds 1 to 2000 unless noted; paired against rules 11):

| Variant | Top | Paired | Spread | Per calling (paired) |
|---|---|---|---|---|
| As designed (no calling scale), seeds 1–4000 | 15.65 | +0.22 ±0.60 | 4.75 | cleric −2.1, mage −0.7, ranger +1.0, rogue +1.2, warrior +1.8 |
| Market 50/50 merchant:bargain | 16.03 | +0.11 | 3.60 | cleric −1.3, warrior +1.2 |
| Bot's safe door: Rest, then merchant, then bargain | 15.65 | −0.27 | 4.00 | cleric −0.9, warrior +1.15 |
| Rest 20% | 15.71 | −0.21 | 3.05 | cleric −2.0, warrior −0.05 |
| Calling scale S1 (cleric 1.015, ranger 1.025, rogue 1.047, warrior 1.06) | 15.18 | −0.74 | 3.90 | over-corrected: cleric +1.65, warrior −2.95 |
| **Calling scale S2 (built), seeds 1–4000** | **15.21** | **−0.21 ±0.59** | **2.70** | cleric +0.4, mage −0.7, ranger −0.15, rogue +1.3, warrior −1.9 |

As designed, the doors keep the top in place, but they cost the cleric about
two points and give the warrior about two. Rest's share and the Market's mix
barely move that. A calling scale for door climbs (S2) brings the spread back
to 2.7.

**Proof.** The rules 1 to 11 batches (`qa_tower_sim_test.dart` batch,
`TOWER_SEEDS=1000`, Heat 0 and 3) were run on main `dc3dcbfad` and on this
branch and compared with `cmp`: 22 of 22 are byte-identical. Rules 11 was
checked again after S2.

## Departures from the design

1. **A rival or a shortcut on a fork's landing.** Every fork's landing (4, 8,
   13, 18, 23, 28) stands one or two floors below a gate. Today's rules ("a
   skip lands on an ordinary floor, never past the floor before the gate")
   would allow no rival and no shortcut on any of them. Two changes follow:
   - A door's rival or shortcut may land on the gate itself, skipping exactly
     one floor, and never past the gate (`towerDoorShortcutLandsOn`).
   - Fork 1 (landing 4, with the warden of 5 above it) offers only a skill
     test or a parley.
2. **Floor 19's merchant (rules 11).** It does not collide. The fork after 17
   uses floors 17 and 18; floor 19's landing keeps its merchant. A climb that
   takes the Market at fork 4 can meet two stores in two landings (after 17
   and after 19).
3. **The bot's Market rule** takes a *merchant* at 15 coins or more. A
   bargain needs no coins, so the bot reaches it only as the first safe door.
4. **Coins and XP on the Elite door.** The door pays +2 coins on top of the
   Elite's own band coin (so +3 to +5 in all). Its +1 XP is the Elite's own.
5. **Calling scale S2.** This is not in the design. It is a balance knob for
   door climbs only. Dropping it gives the "as designed" row above.

## What other sessions need

- **UX.** Hook the door step into `tower_floor_screen.dart`: while
  `towerDoorPending(run)` is true, before the fight and the event card, show
  `towerDoorViewOf(run, data)`. It holds the fork, the landing and three
  `TowerDoorOption`s: id, kind, the event or store, Rest's heal, Elite's foes,
  tiers and coins, a test's or parley's ability, DC and odds, a parley's or
  merchant's clan, and a rival's or shortcut's landing and skip. On a tap,
  call `setRun(towerTakeDoor(run, data, i))`. A Market then shows today's
  store panel (`towerEventOf(...).storeOpen`). An Event shows today's event
  card on the floor. The functions that move a run deal the doors
  (`towerDealDoors`), so a saved run resumes at the door step. The ladder and
  rail can read `run.doors` to show the icon of the door taken.
- **Maps.** Read `towerForkFloors` (public const) and `towerForkAt(floor)`.
  Each marker sits between floor N and N+1. A door's rival or shortcut can
  skip onto a gate.
- **Narrative.** Door names and lines for the ids `test`, `parley`, `rival`,
  `shortcut`, `merchant`, `bargain`, `rest` and `elite`. Suggested keys:
  `tower_door_<id>` and `tower_door_<id>_line`, plus `tower_door_title`. Also
  a skipped-fork line.
- **Art.** Four door icons: Event, Market, Rest and Elite.
