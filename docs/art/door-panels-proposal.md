# Tower door-step panels with PixelLab: a proposal (7 Dec 2026, no generation, picture first)

Read from `lib/screens/tower/tower_door_step.dart` and `tower_door_signs.dart` on main. Today each of the (up to three) doors is an `InkPanel` card: a 40 px tile holding the 16 px Art sign at ×2 (a "?", a coin, a campfire, a red skull, a shrine, a chest), the kind in small caps, the door's name, one line, and small figures (fills to, fall to, setbacks, the chance and stat). Six kinds: event, market, rest, elite, shrine, cache.

Picture: `docs/art/boards/door-panels-proposal.png` (today on the left; right: a painted strip in the card, using the new merchant and parley vignettes for market and elite; the other four are placeholders).

## Proposal: a painted strip per door kind
- **What:** a small ink vignette (cream paper, black and navy flat shapes, one red, the style of the new event vignettes the user chose) as the card's picture, replacing the 40 px sign tile; the 16 px sign can stay as a corner stamp.
- **Size:** 96×32 art px, drawn at ×2 = 192×64 logical (about half the card's width, text on the right). UX confirms the exact size; 96×40 or 128×48 are possible at the same cost.
- **Subjects:** market = the Lantern stall (the merchant vignette, cropped, **0 gens**); elite = the guard silhouette (the parley vignette, cropped, **0 gens**); new: event (a door ajar with a light and a "?" shape), rest (a campfire in the dark, red flame), shrine (a small altar with a red flame and a banner), cache (a chest with a red clasp) = **4 gens**.
- **Cost:** 4 first-pass gens, about 6 with retries. If all six are to be new and the same size, 6 gens, about 9 with retries.
- **By code, 0 gens:** the card frame (the worn-edge 9-slice `panel_normal`; `panel_lit` for the held door, with the red `lit` state), the elite warning tint, the strip crop of the two existing vignettes.
- **Other options:** (B) 32×32 painted medallions (6 gens, about 9 with retries) in place of the 40 px sign tile only, smaller and safer for the text; (C) both a strip and a medallion (12 gens).
- **Recommendation:** the strip, 4 new gens, with the two reused; the text stays readable because the picture sits at the left.

## Done (7 Dec 2026): the strips
The Manager's go (up to 6 gens); the user picked the strip, 4 new and 2 reused. **6 gens used** (4 first pass, 2 retries for shrine and cache; `art/pixellab-doors/gen_strips.py`, seeds 1201 and 1211).
- Files `art/pixellab-doors/handoff_strips/door_strip_{event,market,rest,elite,shrine,cache}.png`, **192×64** (= 96×32 art at ×2, drawn at ×1; finer than a real 96×32, as with the event vignettes). Five colours of the ink set (E7E1CD, C9C2A6, 090A14, 28283A, A53030). Sheet old vs new: `docs/art/boards/door-strips-old-new.png`.
- event: a door ajar with a red sliver of light and a red '?' (PixelLab, first try). rest: a campfire with a red flame on black logs (first try). shrine: a small altar with a red flame under a black banner (first try; the bigger retry was less clear). cache: a black chest with a red clasp (the retry, bigger and bolder). market: the merchant vignette cropped. elite: the parley guard reframed to head and shoulders (the first crop cut off the head).
- Honest notes: the shrine and the rest subjects are small in the strip; the cache retry is the only larger one. All have a lot of cream around them, which is the paper of the style.

## UX-2's size (7 Dec 2026): banners on top of each card, 168×32 art px (0 new gens)
UX-2 set the strip as a banner **on top of each door card**, 168×32 art px drawn at ×2 (336×64 at 412 wide; at 320 wide it crops to 244 wide, centred, on whole pixels), subject centred, the 16 px sign as a corner stamp, same five colours and names.
- Made **by code, 0 gens**, from the 192×64 strips: each is box-reduced to the Tower's ×2 grid (96×32), snapped to the five colours and centred on a 168×32 cream paper strip (36 px of calm paper each side, so the top-left corner stays clear for the stamp). All six subjects survive the 244 crop whole.
- Files `art/pixellab-doors/handoff_strips_168/door_strip_{event,market,rest,elite,shrine,cache}.png`. Contact sheet `docs/art/boards/door-strips-168.png` (each strip at ×2 with the 244 crop beside it and the 16 px sign drawn as the stamp at the top left).
- Honest notes: the reduction makes the pictures chunkier than the 192×64 versions (the Tower's ×2 look) and a few red specks remain in the market's grass; the elite guard stands slightly left of centre, inside the crop.

## The card frame and its lit frame (7 Dec 2026): 0 gens
UX-2 asked how much a frame and a lit frame for the door card would cost. They already exist: the worn-edge panel of Round 4 (`art/pixellab-pilots/round4/B_worn_edge/dark/panel_normal.png` and `panel_lit.png`, 48×32, a 9-slice with 6 px corners at art scale, its generations already spent). The lit version is gold; a red lit version in the Tower red (A53030, for the held door) is made by code from it. **Cost: 0 gens.**
- Files `art/pixellab-doors/handoff_frames/door_card_frame_{normal,lit,lit_red}.png` (48×32, 9-slice, 6 px corners; draw the art at ×2). The strip sits inside the frame at the top (168×32 art px).
- Sketch: `docs/art/boards/door-card-frames.png` (normal, held in the round4 gold, held in the Tower red; an event and an elite card with their strips).
- Honest notes: the corner studs are square pixel blocks (grey when unheld, gold or red when lit); the red recolour keeps the worn texture; a different frame look would need PixelLab (about 2 gens for a new normal and lit pair).

Picked by the user (7 Dec 2026): the worn frame with the held door in the Tower red (`door_card_frame_normal` + `door_card_frame_lit_red`); files handed to UX-2 by the Manager (v2.10.241). `door_card_frame_lit` (gold) is not used. 0 gens.

## Palette fix (7 Dec 2026, QA's Tower ink guard): 0 gens
QA's `test/qa_tower_ink_palette_test.dart` allows the Tower's 17 colours (Apollo greys 090A14 10141F 151D28 202E37 394A50 577277 819796 A8B5B2 C7CFCC EBEDE9, reds 411D31 752438 A53030, paper C9C2A6 E7E1CD, ink 28283A, pewter 8B9BA0). The round4 frames carried purples and browns (#4A4552 #3B3743 #2C2831 #1F1C23, and #726046 #544737). `door_card_frame_normal.png` and `door_card_frame_lit_red.png` are remapped by code to the nearest set colours (normal: 151D28, 28283A, 394A50; lit_red: 151D28, 394A50, 577277, A53030), hard alpha, same names and size. Board `docs/art/boards/door-card-frames-palette.png`. The look changes a little: the panel fill is blue-black (151D28) instead of purple-black (1F1C23), the worn edge blue-grey, and the lit frame keeps the red with grey-teal flecks. There is no gold in the set, so `door_card_frame_lit` (gold) cannot be used as it is.
