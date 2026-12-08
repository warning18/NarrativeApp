# Dwarf rogue review (8 Dec 2026, user: "Review dwarf rogue too, some versions are really bad"): 0 gens

Board `docs/art/boards/dwarf-rogue-review.png` (the 8 directions, the idle and the walk strips; green = ok, red = broken; at the right, the proposed east).

## What is broken
| Frame | Verdict | Why |
|---|---|---|
| south, south-east, south-west, north, north-east, north-west, west | ok | hooded and masked, the dagger in view (the north views show it at the hip), the same build and palette |
| **east** | **broken** | **faceless** (the hood's dark inside and an ear, no eyes, no mask) and **no dagger** (only a bare peach hand); every other view shows the dagger |
| **idle east** (4 frames) | broken | made from the east view, so faceless and without the dagger |
| **walk east** (6 frames) | broken | the same, the arm swings with a bare hand |
| **walk west** (6 frames) | broken | the mirror of walk east, so faceless too, while the west view has a face and the dagger: **the west strip and the west view do not match** |
Not broken (style): the small red speckles on the cloak are on every dwarf figure; south-east shows one eye half in shadow, which reads as the hood's shadow.

## The fix
1. **East view, 0 gens:** use the **west view mirrored** (shown at the right of the board): it has the face with the mask and the dagger low in front, the same hood and build. (Its dagger hand is then on the other side, which is fine: the figure keeps its dagger in the same hand as seen from the other side only if the south views are consistent; the south views show it in the figure's right hand, and the mirror shows it in the left, which is a small inconsistency to accept or to correct by flipping the dagger by code.)
2. **Idle east and the two walk strips:**
   - **Option A, 0 gens, by code (recommended first):** paste the new east view's head (face and mask) and the dagger into every strip frame, aligned frame by frame (the head moves by at most 1 px; the hand swings in the walk); I check each by eye. Risk: the walk's arm swing makes the dagger placement fiddly, and the result can look pasted.
   - **Option B, redo the strips, about 3 gens (4 with a retry):** a new east-facing animation on a character built from the fixed east (the 8 directions as imported directions 1 + an east idle 1 + an east walk 1); the west strip mirrored, so the west strip and view match.
3. Total: east 0 gens, strips 0 gens (A) or about 3 to 4 gens (B). I do A first and only spend gens if the board shows it fails.

## Face fix try (2 gens, img2img from v2 SE and E at strength 200)
User: keep v2's blade and body, make the face match the original (mask, eyes, beard). South already matches the original (same face), so the gap is south-east and east, where v2 shows bare skin. Both tries drifted (outfit recoloured, face still open): not usable. Board: `boards/dwarf-rogue-face-try.png`. Script `art/pixellab-hero-adult/dwarf_face.py`, raw in `raw9/`.

## Dwarf rogue from the dwarf mage (user: "take the mage one and change the clothes"), 2 gens so far
img2img from `art/pixellab-hero-doll/turntable/dwarf_mage/south.png` (`dwarf_dress.py`, raw in `raw11/`). Strength 120 keeps the hood and build but turns the beard grey-white and the face softer, no daggers; strength 150 drifts further (teal hood, ginger beard). Board `boards/dwarf-rogue-from-mage.png`. Stopped for the Manager.

## Dwarf rogue from the dwarf mage, tries 3 and 4 (strength 95 and 105, prompt names the dark beard and the daggers; 4 gens total on this)
Try 3 (seed 21, strength 95): brown hood, dark mask-beard, a dagger in each hand, mage's build and face shape: proposed. Try 4 (seed 22, strength 105): ginger beard, teal pointed hood, face drifted: not used. Board `boards/dwarf-rogue-from-mage-2.png`.

## Decision (user, 8 Dec): the dwarf rogue stays as in the game today
Everything generated for it (v2, face tries, try 3 and `dwarf_rogue_v3/` with its idle and walk) is **not used (user, 8 Dec)**. Nothing was handed to UX.
