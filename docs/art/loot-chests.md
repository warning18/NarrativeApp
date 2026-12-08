# Tower loot chests for the three pouch kinds (picture first, nothing wired) (7 Dec 2026)

The user wants a real painted chest instead of the code gold trim on the loot pouch backs (UX-2's mock-up `docs/ux-shots/round-loot-chest/loot-chest-and-hint.png` on `claude/ux-2-shots`). One chest per pouch kind (gear, supplies, purse), closed and open, in the Tower's 17 ink colours (hard alpha, transparent).

**Cost: 7 of the cap 12 gens** (`art/pixellab-chests/gen.py`): 3 closed (pixflux 64×48, seed 1401, first tries), 1 img2img attempt to open the lid (strength 140: the lid stayed shut, not used), 3 open (text only, seed 1421, first tries). A code-drawn open lid (a flipped lid and a cream band) looked wrong and was dropped.
Files `art/pixellab-chests/handoff/chest_{gear,supplies,purse}_{closed,open}.png`, 64×48 (the slot size is a guess: UX-2 can scale by whole numbers). Contact sheet `docs/art/boards/loot-chests.png` (each chest at ×4 on a cream pouch-back colour).
| Kind | The chest | The mark |
|---|---|---|
| gear | a black iron-bound chest with heavy pewter straps | a red shield with a small anvil on the front |
| supplies | a dark wooden chest with pewter straps and a cream lock | a red potion bottle on a cream plate |
| purse | a small dark coffer with a rounded lid and pewter straps | a cream coin with a red centre |
Honest notes: the Tower's set has no gold, so the trim is pewter and cream, and the glow of the open chests is a cream heap of coins with red specks; the open chests are separate drawings, not the same chest with the lid lifted (their size and angle differ a little), so swap, do not animate between them; the marks are small on the open ones.

**NOT USED (user, 8 Dec 2026): the user changed their mind after "Use them": no chests, the pouch and cards stay.** The files stay in `art/pixellab-chests/` and nothing is to be wired (UX-2 was told to disregard the first hand-off). No more generations; 7 of 12 used, 5 unspent.
