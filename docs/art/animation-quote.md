# Quote: characters and animations through PixelLab (31 Dec, balance 1202)
Prices are from PixelLab's own reference (animate_character, create_character) and from my receipts. The receipt's "cost:" line decides; I stop and report on any call that charges more than quoted.

## What I paid (receipts)
- create_character v3 + reference sprite, 64x64, 8 directions: **1.0 generation** (Naga and troll, today). 
- create_image_pixflux 64x64: 1 generation each (11 tries so far, always 1).
- Animation: the only clip I have bought before (an idle sample, earlier job) charged **9 where I had counted 5**: so I will treat any animation price as +50% until the first receipt of each mode is read. No animation has been bought for these three people yet.

## Price list used (64x64 characters, directions counted one by one)
| call | cost |
|---|---|
| v3 + reference, 8 views | 1 (ceil(64*64*8/65536)); each direction I draw myself and pass in = +0.25 |
| skeleton-v3 template clip (breathing-idle 4 f, walking-6-frames 6 f) | 3 per direction (4-10 frames) |
| skeleton-v3 custom move (e.g. `sit`, `sit_seat`, 3-15 f) | 3 per direction up to 10 frames |
| pixminimax 4 or 8 frames | 2 per direction (16 f = 4; 40 f = 12) |
| v3 animation, 8 frames, 64x64 character (~84 px canvas) | 2 per direction |
Template clips animate ALL 8 directions unless I pass `directions` (I always will: that is the difference between 3 and 24).

## a) The three Carvers
Goblin: a PixelLab character built from MY dressed 8 views (south as the reference, the 7 others as `direction_images`): 1 + 7 x 0.25 = **2.75**, and every view stays exactly as drawn. Naga and troll exist already (ids in art/handoff/warriors-8views/README.md).
Clips (one direction each unless said): north breath (fight), south breath (choice), east idle, east walk, east seated (goblin and troll only; the Naga rests on its tail and glides: no seat).

| per person | minimum that looks right | full |
|---|---|---|
| clips | north breath, east idle, east walk, (east seat) | + south breath |
| pixminimax (2/dir) | goblin 8, troll 8, Naga 6 = **22** | goblin 10, troll 10, Naga 8 = **28** |
| skeleton-v3 (3/dir) | 12 + 12 + 9 = **33** | 15 + 15 + 12 = **42** |
| + goblin character | 2.75 | 2.75 |
The minimum has no front breath: the choice page would show the still. The full version breathes from the front too.

## b) The 12 other characters (goblin, Naga, troll x Drawer, Inker, Kindler, Tracker), no weapon
Per character: front = 2 pixflux tries restyled from the Carver of its people (init strength 150-200, as the troll round 3: 1 generation worked) = 2; then 8 views = 1 (v3 + reference); hand finishing free. **3 per character, 36 for the twelve.** Honest risk: my troll took 5 tries and the goblin 3 from scratch; from the people's own Carver as init I expect 1-2, but a calling that needs a new object or garment may need more. Cap it at 2 tries per front as you said, and the best one is finished by hand.
Animations, same clips as (a):
| | minimum | full |
|---|---|---|
| pixminimax | 8 people-with-legs characters x 8 + 4 Nagas x 6 = **88** | 8 x 10 + 4 x 8 = **112** |
| skeleton-v3 | 8 x 12 + 4 x 9 = **132** | 8 x 15 + 4 x 12 = **168** |
Total (b): pixminimax **124 minimum / 148 full**; skeleton-v3 **168 / 204**.

## Whole programme
- Carvers: 22-42 + 2.75.  - Other 12: 124-204.  So between about **150 and 250 generations** (balance 1202, resets 16 Jan).

## What I'd do first, and the risk between frames
1. Goblin character (2.75), then ONE test clip per mode before any batch: Naga north breath (skeleton-v3 breathing-idle, 3) and troll east walk (walking-6-frames, 3). Read both receipts and look at the frames. About 9 generations in all.
2. Risk of the figure changing between frames, from what I have seen of PixelLab so far: skeleton-v3 redraws every frame ("small details can shift, colours hold"), so thin 1 px details drift first: the troll's tattoo lines, the goblin's goggles and patch, the Naga's barbels and the scale mantle. pixminimax is cheaper but drifts more in outline weight and proportions. A back view is safest (fewest details). The Naga's skeleton is a humanoid's: the tail may be warped by a walking or seat template, so its idle should be a custom pixminimax motion ("slow breathing, tail stays coiled, glides") and I would test that before the template. A bad direction is redone with replace_existing (charged again); I count 1 redo in 4 in the budget above.
3. Hand work stays small: a colour, an outline, a tattoo line re-drawn on the frames that lost it.
