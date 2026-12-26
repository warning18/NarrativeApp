# Tower feedback, 6 December 2026 (v2.10.207, mage, floors 8–10)

In-app notes, no screenshots. Seed 583524740, 384 × 832 dp, EN.

| # | Note | Owner |
|---|---|---|
| 1 | Make the pouch choice like the card one | UX (picture first) |
| 2a | Improve the style of the clan names | UX (look) + Narrative (names) |
| 2b | The banner flags move with a slight wind | UX (picture first) |
| 3 | Remove "Dominion pouch open": we just did it | UX |
| 4 | On a card, show the card type ("Skill", "Upgrade"…) instead of "Gift Dominion" | UX + Narrative (words) |
| 5a | A skill once added should also show on the die's equipment slot | Core (rule/data) + UX (display); QA guard |
| 5b | Basic attacks and mana are skills too | Core + UX |
| 6 | Redo the stat pop-in with PixelLab art | Art → UX (picture first, cost first) |
| 7 | Redo the gear screen with PixelLab art like the skills; bigger hero in the middle | Art → UX (picture first, cost first) |
| 8 | Pouches are not rare themselves; what is inside is | UX (+ Core if the rarity comes from data) |

## Second batch (v2.10.207, mage, floors 11–12)

| # | Note | Owner |
|---|---|---|
| 9 | Sandstorm (sky dust) seems to miss its code effect | UX (bug) + QA guard |
| 10 | Redo the pre-fight screen with PixelLab elements | Art → UX (picture first, cost first) |
| 11 | Fight actions must follow each other: a spell can be cast while a foe's die is rolling | UX (bug) + QA guard |
| 12 | Refusing a card earns coins, not marks (the label says "+1 mark") | Core (which is right) → UX/Narrative label |
| 13 | Tapping an open node's button again should close it | UX (or Maps if it is the map rail) |
| 14 | In a fight, show the hero's chosen die under the hero, like the foes, instead of the faces below | UX (picture first) |

## Third note (phone, floor 1, Inquisition Warden, rain)

Screenshot: `docs/feedback/2026-12-06-fight-turn-order.jpg`

| # | Note | Owner |
|---|---|---|
| 15 | "The action is in the wrong sense." During the player's turn the red dashed arrow runs from the foe to the hero (the foe's read blow, `tower_threat_*`), so the fight reads as the foe acting first. Wanted order: the player throws (up to 3 times), picks a die and strikes the foe; then the foe throws its die and strikes the hero; then the player again. | UX (what the arrow shows and when, picture first) + Core (confirm the turn order in the rules); QA guard |

## Fourth note (on the v2.10.222 build shot, 320 FR)

Screenshot: `docs/feedback/2026-12-06-fight-kept-die.jpg`

| # | Note | Owner |
|---|---|---|
| 16 | Circled: the hint line and the row of six faces under the die. "It is not the highlighted die to inherit but the die stored instead of the faces under." Answers note 14 ("like in story mode"): the faces row gives way to the kept (stored) die, as the story fight's "Kept" strip. | UX (picture first) |

## 17. Place your new skill: the wheel and the "replaced" strip disagree (7 Dec)

Screenshot: `docs/feedback/2026-12-07-place-skill-face-mismatch.jpg`.
On the face picked for the new skill, the wheel shows generic labels (I ATK, I DEF, SKL) while the strip under it names a real skill ("Precision Thrust is lost", "Improvised Strike is lost"). The strip's "before" icon is the same diamond as the new skill, not the face being replaced. The wheel, the die in the middle and the strip must show the same face for the same slot. Owner: UX (Core if the face data is wrong). QA guard asked.

## 18–21. In-app notes, 6–7 Dec (build 2.10.233+1315, seed 56087136, rogue elf, Heat 0)

- 18 (floor 4, pouch step, parley): "Remove the name on the card." Which card to confirm with a picture (pouch card or sudden-event card). Owner: UX.
- 19 (floor 4, pouch step): "Present the cards as choosing from a hand." Owner: UX, picture first.
- 20 (floor 8, door step, fork 1): "Improve the panels choices with PixelLab." Owner: Art (cost first) then UX wires.
- 21 (floor 11, merchant event, before the fight): "Shouldn't the merchant have its own screen? I think we built it already." TowerMerchantRoom / TowerStoreMenu exist on main. Owner: UX to check why the room did not show.

Answers (7 Dec): 18 is the pouch plates (Gear / Supplies / Purse names off, kept for screen readers); 19 is the tight fan; 20 is the door strip on top of each card, 4 new + 2 reused (Art, 168×32); 21 is the merchant card opening straight into the room. UX-2 builds 18 + 19 as v2.10.239 and 21 as v2.10.240, picture first.

## 22–23. Phone notes, 9 Dec (floor 4)

- 22 (`docs/feedback/2026-12-09-pantheon-foe-banner.jpg`): on "Choose a clan" (the pantheon), the next foe's red banner from the bonfire shows at the bottom right. "Pantheon should not have the banner next fight." Owner: UX (bug); QA guard.
- 23 (`docs/feedback/2026-12-09-doors-double-tap.jpg`): on the three-door choice, a double tap on a card should pick it at once. Owner: UX.

## 24. Weather values in colour (9 Dec)

Screenshot: `docs/feedback/2026-12-09-weather-values-colour.jpg`. On the floor's weather strip and the weather pop-in, show each effect value (Fire −30%, Water +20%, Lightning +20%) bold and coloured: green for a rise, red for a drop. Owner: UX-2, picture first.

## 25. Pouch hand: swipe up or double tap to open (9 Dec)

Screenshot: `docs/feedback/2026-12-09-pouch-swipe-up.jpg`. In the fanned pouch hand after a floor, swiping a card up, or double tapping it, opens that pouch, like Take. Seen on the same screen: the "Next: Street Bandit / Tap again to fight" tip covers the Take button. Owner: UX-2.

## 26. Ambush skips the bonfire (10 Dec)

Screenshot: `docs/feedback/2026-12-10-ambush-skips-bonfire.jpg` (floor 2, "Ambush: foes strike first"). The hero still sits at the bonfire with a Fight button. "When ambushed upon arriving on the floor you don't go through the bonfire." An ambush floor should go straight from the climb into the fight, with no bonfire stage. Owner: UX-2 (the floor flow), Core if the engine needs a change; QA guard.

## 27. Pre-fight screen in pixel art (10 Dec)

Screenshot: `docs/feedback/2026-12-10-prefight-pixelart.jpg` (ambush storyboard frame 3, floor 2). The ambush keeps the pre-fight screen. "Start to enhance this interface with pixel art": the chips, foe card, die card and Enter Battle button are plain app widgets over the stair plate. Owner: UX-2, picture first; Art for any painted pieces (cost first, the user's go in the Art session).
