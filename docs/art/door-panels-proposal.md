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
