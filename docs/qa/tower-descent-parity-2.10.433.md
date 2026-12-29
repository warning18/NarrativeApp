# Tower improvements in the Green Descent (2.10.433)

One row per Tower version from 2.10.400 to 2.10.433, then the queue read on its
branches on 23 December 2026. Checked in the code and by hand: one descent with
each of the five callings, English at 412x860 (deaths at depths 8, 9, 9 and 12,
one still going at depth 21), and the first depth in French at 360x640. "Code"
marks a row read in the code but not met in play.

## In a word

- **Missing and wanted (4):** the calling bars (#1756), the Hex (#1757), the fire with its flag and merchant (403, 405), the
  Descent's own words on the shared screens (#1760).
- **One cause behind most of it:** a Descent is held at rules 16
  (`towerDescentRules`); the Tower plays 23. Everything gated on rules 17 to 24
  stays out, wanted or not. The bars need a gate of their own, not a jump to 23:
  rules 17 (loot every 3 floors, and its retune) would also change the Descent.
- **In the queue, two versions will miss the Descent unless told to reach it:**
  439 and 443, both behind the calling bars.

## On main, 2.10.400 to 2.10.433

| Version | Improvement | In the Descent | Why, or what was seen |
|---|---|---|---|
| 400 | A foe's Skill face has its own icon | Works | Code: one foe die for every Tower fight |
| 401, 402 | Tower names and playstyles of the callings | Works | Seen on the hero choice, the Heat page and the end screen |
| 403 | No Fight button by the fire: the flag leads to the fight | **Missing** | `towerBonfireFloor` is false for a descent: every node keeps the red "Fight with ..." buttons, and there is no fire |
| 404 | Vica walks in the practice fight | Makes no sense | The practice is offered before a climb only; the Descent opens after a first win |
| 405 | The merchant's floor by the fire | **Missing** | The descent's merchant (shop node, camp) opens as the old flat page. Trading works: a boon bought at depth 21 |
| 406, 407, 408 | The three rare merchants | **Missing** | Never on a descent (`_rareKeeperDrawnAt`, rules 23), nor is the Hooded Stranger. A choice for Core: the shop node could draw one |
| 409, 410 | New card pictures, colourful grounds, smaller pouches | Works | Seen |
| 411 | Gear cards say only what matters | Works | Seen ("ATK 2 -1") |
| 412 | Craft names: Carver, Inker, Kindler, Tracker | Works, but misleading | The names and lines are there; the lines promise Fury, Edge, Fire and Aim, which are off (#1756) |
| 413 | Art's details panels on the cards | Works | Loot and level-up tables. A merchant's boon still shows the old frames and cut texts: 434 fixes it |
| 414 | Purse and supplies show what they hold | Works | Seen |
| 415, 416 | Vica presents the firsts | Works, one line missing | Marks, oaths and Descent on the door, the tabs, the Kept strip in the fight: seen. "Double-tap your hero" waits for the fire, so it never comes; the double-tap does nothing on a descent |
| 417 | Tabs leave the header clear | Works | Seen at 412 and at 360 in French ("Profondeur 1 sur 24" goes below the tabs) |
| 418 | The clan oath fits a short phone | Works | The same page. An oath was offered and sworn in play (412x860); code for the short phone |
| 419 | Three foes, readable plates | Works | Code: the same plates; a descent draws packs of up to three |
| 420 | French names for the die faces | Works | Same widgets. "Rogue Mastery Die" stays in English and says Rogue, in both modes |
| 422 | The Inker's practice advice | Makes no sense | Practice only, before a climb |
| 426 | A new player's first Legate is softer | Makes no sense | The Descent opens after a first win, and has no Legate |
| 430 | Floor 21 is a slope | Makes no sense | A descent fights with the foes of floors 1 to 20 at most |
| 432 | The fight fits a short phone | Works | Seen at 360x640 in French |
| 433 | The Perks open for a new player; Keen Eye | Works | One shop for both modes; Keen Eye reads the gamble cards on rules 4 and up (code) |
| before 400 | The calling bars: Fury, Edge, Fire, Aim (rules 22) | **Missing** | #1756, High. Seen with the four callings at depth 1 |
| before 400 | The Hex makes the next foes stronger | **Missing** | #1757, Medium. Shown by a test |
| before 400 | The Market room (275), doors | Makes no sense | The map's nodes take the doors' place |
| before 400 | Climb again, same hero | Was broken, **fixed in 2.10.435** | #1759, High. It started a Tower climb |
| before 400 | Continue the climb | Was broken in both modes, **fixed in 2.10.435** | #1758, Critical. The Descent's card covered it |

## On the way (read on the branches, not played)

| Version | Improvement | In the Descent | Why |
|---|---|---|---|
| 434 (merged) | A boon bought deals its three cards | Will work | The change covers the floor page's boon table, the one the Descent uses. The Market half has no use there |
| was 435, renumbered | The preview shows the payoff | Partly | Only the Drawer has payoffs until #1756 |
| 436 | Closing the app in a fight: it starts over | Will work | One provider for both modes. Its words say "climb"; the end line "You left the fight" was seen in a descent |
| 437 | The "so close" line after a fall | Will work | One end screen, one recap |
| 438 | "The Green Descent, Depth N" in the fight, its foes drawn | It is the Descent's own | Part of #1728. "Floor N cleared", the merchant and the end screen are not in it (#1760) |
| 439 | The Carver's self-kept Guard | **Will miss it** | Part of the Carver's kit, off in a descent (#1756) |
| 440 | The recommended face, better chosen | Will work | One rating for both modes |
| 441 | "Big hit! next turn" | Will work | Shown in any Tower fight, a descent's too |
| 442 | Steady faces of the clan and die cards become plain, worth 1 more | Will work | Both modes read the same dice table (corrected: I had called it test only) |
| 443 | The Kindler's spells feed the Fire (rules 24) | **Will miss it** | Rules 24, and the Fire is off anyway (#1756) |
| 445 | Newcomer fixes | Mostly no sense | Practice lines are the climb's. A first-time line said in a fight will work |
| 447 | Oath pace, fourth clans | Will work | Set before the descent is built, so both modes get it |
| 446 (was 431) | The Tower's own copies of rule texts | Will work, but | It would describe the Fire where the Descent has none (#1756) |
| 444 | Celebrations: payoff flare, boss ribbon, merge scene | Will work | Shown in any Tower fight. No payoff to flare for four callings until #1756 |
| 449 | The merges' new rules | Will work | Set in the start both modes share, from rules 10 |
| 450 | Shake to throw | Will work | Any Tower fight |

## Everything the rules 16 ceiling keeps out

Every line of the code that asks for rules 17 or more, and what it means in a
descent. This is the list to go through when the ceiling is raised.

| Rules | What they bring to the Tower | In the Descent today | Bring it? |
|---|---|---|---|
| 17 | Loot every 3 floors, richer; its retune of health and foes | Loot at every node, the older numbers | No: the Descent was tuned on it |
| 18 | The sky comes in spells, a few floors at a time | It is rolled afresh at each depth: rain, then dust, then snow | Yes, if wanted: looks and small elemental bonuses |
| 19 | The Hooded Stranger | Never | A choice |
| 20 | One keeper a Market, two at most | No Market | No sense |
| 21 | Foes hit harder from floor 11, and have more health from 21 | Not applied: from about depth 13 the foes keep the older, softer blow | With a simulator run |
| 22 | No forced ambush on the first floors | **The first depths still open on an ambush** (seen at depth 2, English and French) | Yes: it was removed from the Tower as unfair |
| 22 | The calling bars (#1756) | Off for four callings | Yes, first |
| 22 | Fewer merchants met by chance; rivals' grudges on the first floors | No chance merchants, no rivals | No sense |
| 23 | The three rare merchants | Never | A choice |

## Order I would fix them in

1. #1756 with #1757, in one change with one simulator run. 435, 439, 443 and the
   celebrations then reach the Descent by themselves.
2. #1760, the words.
3. The fire, the flag and the merchant by it (403, 405, and Vica's double-tap).
4. The rare merchants, if wanted: a design choice, not a bug.
