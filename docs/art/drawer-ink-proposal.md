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

---
## Update: UX-2's exact sizes, and what PixelLab paints versus what code draws
UX-2's sizes (art px, shown x2, hard alpha, one PNG per piece): inkwell body 22x88 (16 plus a 3 px brim notch), ink segment 12x10 x3 inks, 4 state tops 16x12, pour splash 16x10 x4, droplet 8x8 + 4-frame tail, orientation slot 48x16 and icons, chip frame 56x14 x3 states, cost badge 12x12, foe pips (frost pip 8x8, FROZEN tag 30x8, ice crust 24x24), the 3 starter icons 16x16.
**Rule I follow:** PixelLab's strokes break up below about 16 px (the pre-fight icons showed it), and these ink parts are flat strokes. So code draws every tiny or rectangular part; PixelLab paints only what needs a painted hand and is then reduced.
- **Drawn by code, 0 gens, already made as a first pass** (27 PNG in `art/handoff/drawer-ink-code/`, board `docs/art/boards/drawer-ink-code-pieces.png`, script `art/pixellab-drawer/code_pieces.py`): the 3 ink segments, slot frame 48x16, the 3 chip frames, cost badge, blood drop and track, frost pip, FROZEN tag shape (no word), spark orb (rough), heat flame pip, element dots (fire, ice, storm, blood), echo cell and "x", droplet and tail. They are first-pass shapes in the Tower ink colours; the flame, drop and orb shapes will be refined once the user has seen them.
- **Painted by PixelLab, then reduced by code (about 17 gens, cap 20):**
  | Piece | How | Gens |
  |---|---|---|
  | Inkwell body 22x88 | paint 32x176, reduce | 2 |
  | OVERFLOW top, 3-4 frame loop (DRY, STEADY, BRIM tops are by code from the body) | paint 64x48, animate, reduce to 16x12 | 3 |
  | Pour splash, 4 frames 16x10 | paint 64x40, animate, reduce | 3 |
  | Spark orb 10x10 (ink-lightning) | paint 32x32, reduce | 2 |
  | Ice crust 24x24 (optional) | pixen 24x24 | 2 |
  | The 3 starter icons 16x16 | skill-icon recipe | 5 |
  | **Total** | | **17 (cap 20)** |
If the user wants it cheaper: drop the ice crust and the orb (code) = 13, cap 15. Balance 41; after the full 17, 24 left. One batch, a board after the first 12 (body, top, splash, orb) and the icons last. No gens until the user types the go here.

---
## Update 16 Dec: the ink vial is dropped
The user dropped the pool look (vial, tube, stopper, pool ink); the game keeps today's mana display. Removed from the pending batch: the inkwell body (2), the OVERFLOW top loop (3) and the pour splash (3) = 8 gens. The code pieces for the pool (the 3 ink segments, droplet and tail) are no longer needed and stay unused in `art/handoff/drawer-ink-code/`.
**Pending, element pieces only, still waiting for the user's own go typed in my session:**
| Piece | How | Gens |
|---|---|---|
| Spark orb 10x10 (ink-lightning) | paint 32x32, reduce | 2 |
| Ice crust 24x24 (optional) | pixen 24x24 | 2 |
| The 3 starter icons 16x16 (Brimming Hand, Open Vein, Two Hands) | skill-icon recipe | 5 |
| **Total** | | **9, cap 11** (7, cap 9 without the crust) |
Balance 41, so 32 left after. The other meter and chip parts stay drawn by code (0 gens).
