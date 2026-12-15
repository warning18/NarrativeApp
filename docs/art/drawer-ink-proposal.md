# The Drawer's ink: pool, pour, orientation meters, spell chips (proposal; picture first, no gens spent)

Why: the Drawer's mana is Ink (Narrative's words: the pool is Ink, a Mana face pours ink, spells are lines). UX-2's mock-ups (`claude/ux-2-shots` `docs/ux-shots/round-drawer/`) draw it as flat teal and gold bars; the user wants drawn ink elements, in the Tower's ink look and Apollo, from PixelLab.
Board: `docs/art/boards/drawer-ink-pool.png` (the 4 pool states and the slot on UX-2's cast mock; **a placeholder drawn by code to show size and look, not PixelLab art**).

## Look rules
Tower ink colours only (the 17 of `test/qa_tower_ink_palette_test.dart`): ink `090A14` / `151D28` / `202E37` for the liquid, the glass in `577277` / `819796` / `C7CFCC`, a cream `E7E1CD` glint for the meniscus; red `A53030` (blood-ink) only for Blood and the Open Vein; no gold (the hand is blood-ink, never gold). The risk to name: black ink on the dark stone panel reads low, so every piece carries a pale glass rim and a 1 px sheen, and the fill is shown by its meniscus line.

## 1. The pool: an inkwell (slot about 30x170 px on a 412 screen, to confirm with UX-2)
The level moves (0 to 8 and over), so four fixed pictures are not enough; PixelLab paints the **pieces** and code assembles every level and the four states:
- the vial frame, empty, with 8 tick marks and the brim line (1 gen + 1 retry);
- the ink fill tile (liquid with meniscus and a sheen; code crops it to the level) (1 + 1);
- the dry dregs (cracked dried ink at the bottom) (1 + 1);
- the overflow lip (ink spilling over the rim and a drip) (1 + 1);
- the brim glint (cream meniscus highlight) is by code.
Size: painted at 16x88 and drawn at 2x (chunky pixels, as the user asked for the pennant), fallback 32x176 reduced by code. **About 8 gens, cap 10.**

## 2. The pour (die to well, 3-4 frames)
One ink drop with a trailing streak (1 gen + 1 retry) that code moves along the path from the die to the well, plus a splash of 4 frames at the well (a still and animate_image, 2 gens + 1 retry); strip 4 frames of 32x32. **About 5 gens, cap 6.**

## 3. Orientation meter icons (16x16, a full and an empty state each, empties by code)
Tempest spark orb (ink-lightning), Blood drop (blood-ink), Rime frost pip (an ink-frost diamond) and a FROZEN seal (a small badge shape 48x16; the word is UX-2's, PixelLab draws no text), Confluence heat pip (the element dots reuse the existing `pixel_fx/el_*.png`), Echo chain link. 7 painted pieces, 1 gen each + about 3 retries: **about 10 gens, cap 12.**

## 4. Spell-chip icons: Brimming Hand, Open Vein, Two Hands
Today's recipe (the skill-icon sample): a bold PixelLab glyph at 32x32 reduced by code to 9 px in the diamond container, in ink colours. Brimming Hand: a cupped hand holding a drop; Open Vein: a cut wrist and a drop (red); Two Hands: two hands clasped. **About 5 gens, cap 6.**

## Cost and balance
| Piece | Gens | Cap |
|---|---|---|
| 1 Pool pieces | 8 | 10 |
| 2 Pour | 5 | 6 |
| 3 Meter icons | 10 | 12 |
| 4 Spell chips | 5 | 6 |
| **Total** | **28** | **34** |
Balance 41 now, so 7 to 13 left after. To stay under 30 a batch, as two: **A pool + pour (13, cap 16), then B meters + chips (15, cap 18)**, a board after each. Hand-offs to UX-2 through the Manager; nothing wired by me. No gens until the user types the go here.
