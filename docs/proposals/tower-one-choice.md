# Tower: one choice per screen or pop-in

Rule (user): never two different decisions on one screen. A step offers one
choice (it may have several options of that choice); anything else is on its
own screen or pop-in. Pictures at 360 px in `docs/ux-shots/round-one-choice/`.

Overview of what was walked: `audit-overview-360.png` (real screens, each
labelled ONE decision or TWO or more).

## Audit, in the order a climb meets them

| Step | Today | Verdict |
|---|---|---|
| Start screen | Marks (shop) + Continue / New climb + Heat picker + band list | **two or more** |
| Plain floor | Fight | one |
| Door pick | the doors (one decision) | one |
| Shortcut / parley / bargain | sheet over the dimmed floor: Take or Leave (the floor's Fight is unreachable under it) | one |
| Merchant landing | store sheet, then Fight after it is closed | one (the sheet hides Fight) |
| Setback intro | a line, then Fight; the check waits behind "Face it" | one |
| Pouch step (which pouch) | pouches only | one |
| Card table | Take **+ Reroll · n + Banish + Not now (+1 mark)** | **two or more** |
| Spoils confirm | Confirm / Back | one |
| Gear replace | opens as its own sheet only after the card table is left | one (check it never shows over the table) |
| Oath | oath options | one |
| Level Up | the stat to raise | one |
| End screen | result + menu actions (Marks, New climb, Back) | flagged for Core / UX follow-up |
| Fight round (Core's screens) | dice, skills, Flee, end turn share one view | flagged for Core; not changed here |

Only two steps in the climb itself break the rule: the **start screen** and the
**card table**.

## Proposals

### 1. Card table: the cards, then "Services" in a pop-in
`card-table-before-after-360.png`.

- The table keeps one decision: which card (Take).
- Reroll, Banish and "Not now (+1 mark)" leave the table. A chip "Coins n ·
  Services" under the header opens a **pop-in** (own scrim, ≤400 ms fade, tap
  skips, Reduce Motion = no motion) holding the three coin services and a
  "Back to the cards" button; the pop-in is one decision too (which service).
- A service used returns to the cards with the changed table (reroll) or the
  banish picker; "Skip the table" ends the step as "Not now" does today.
- No new numbers; Core keeps the prices and the +1 mark.
- New strings (EN/FR drafts for Narrative): `tower_services_chip`,
  `tower_services_title`, `tower_services_back`.

### 2. Start screen: Continue only
`start-screen-before-after-360.png`.

- Marks leaves the body: a corner action in the header strip ("0 Marks ▸")
  opening the Marks screen.
- The band list (Lower Stairs, Middle Halls, Crown) is information, not a
  choice: it moves under the Continue card as a dimmed read-only list, or
  into the Marks screen if it is only for browsing. UX picks at build time.
- A **new** climb asks its Heat in its own step ("The Heat"), with its own
  header and one Climb button, not on the start screen.

## The queued builds against the rule

- **Coin-sink store (.132)**: the store step holds boon rows (one decision:
  what to buy) and Leave. "Smith a face" opens its own picker pop-in; dice then
  faces are two steps of one choice each. Follows the rule if the rows stay a
  single list (buy X, buy Y, Smith, Leave) and the picker is a pop-in, never
  inline. OK as designed.
- **Heat à la carte (.134)**: **breaks the rule as drawn** if Ladder and À la
  carte tabs sit on the start screen next to Continue. Fix: the Heat step
  (see 2) is its own screen with the tabs and one Climb button; the
  run-screen Heat chip stays read-only. The pictures stay valid, only the
  host screen changes. Flagging to the Manager.

## Transitions
All new screens and pop-ins use the existing TowerMotion rules: ≤400 ms
(open 320, fade 100), a tap skips, Reduce Motion / Off = instant.

## Needs Core
Fight round view, end-screen menu, any rule on "Not now" (+1 mark) wording.

## Round 2: Core's list, drawn at 360 (supersedes the card-table and store notes above)

Order the player meets: doors → event modal or store → pedlar → landing
(Fight) → fight → setback → pouch → cards → gear → oath → Level Ups.

1. **Landing** — `landing-before-after-360.png`. The pedlar is a one-line
   pop-in before the landing ("Buy a potion for N? Yes, buy it / Go on"),
   once per landing, only when affordable. The landing is Fight only; with 2+
   dice the Fight button is the die choice ("Fight with d8" / "Fight with
   d10"), one tap fights. The dice panel's "Roll this die" leaves the landing.
2. **Merchant store** — `merchant-before-after-360.png`. The store is a menu
   of goods (name, price, ›) plus Leave; no Buy button on a row. A good opens
   its own pop-in: item = Buy / Back; boon = its table of three; hone = die
   pop-in, then face pop-in. The pedlar folds into the store's menu when a
   merchant is there.
3. **Card table** — `card-table-v2-before-after-360.png`. The table is one
   choice: which card, "Not now (+1 mark)" being one of the options. Reroll and
   Banish live behind one "Change the hand" card that opens a pop-in.
4. **Coin-sink store (.132)** — `coin-store-menu-360.png`. The same menu: A
   boon, Smith a face, Leave. Smith opens the die pop-in, then the face
   pop-in (one die skips straight to faces). After buying, a row reads "sold
   out" dimmed, as in the picture. Replaces the buy-button-per-row design.

New strings (EN/FR drafts when built, listed for Narrative): fight_with_die,
pedlar_ask, pedlar_yes, pedlar_go_on, change_the_hand, back_to_cards.
All pop-ins: open 320 ms, fade 100 ms, tap skips, Reduce Motion = instant.

## Round 3: Manager's review (v2 pictures replace the round 2 ones of the same name)

- **Landing, real state** (Purse perk + 2 dice, floor 3): `landing-before-after-360.png`
  now starts from real captures: the pedlar link under the coin chip, and the
  "Your dice" panel above the Fight button. After: pedlar pop-in first
  ("Buy a potion for 4 coins? Yes, buy it / Go on"); landing = die buttons
  "Fight with Lucky Die / Flame Die" (one tap fights), a lone Fight with one
  die. Die names are the dice's own names, not d8/d10.
- **Merchant landing**: `merchant-before-after-360.png`; the pedlar link beside
  the coin chip is real pixels. After: the pedlar folds into the store as one
  more good ("The pedlar's potion · 4 coins (Purse)"), shown only with Purse.
- **Coin store**: `coin-store-menu-360.png` (A boon, Smith a face, Leave).
- **Start screen**: `start-screen-before-after-360.png` now keeps the ink art
  (scene, torn-paper cards, bands) from the real screen: Marks leaves as the
  black torn button in the header corner, the Continue card moves up, the
  bands stay below as read-only art. A new climb asks the Heat on its own step.
- **Card table**: unchanged; "Skip the table (+1 mark)" lives in the Change the
  hand pop-in as agreed with the Manager (the pop-in then reads Reroll /
  Banish / Skip the table / Back to the cards).
