# The hooded trader (the user keeps both shopkeepers): hand-off to UX-2

PixelLab v3 character from a reference (the img2img'd south view), the heroes' sprite style and size (48x48), hero palette, hard alpha, transparent. A mysterious trader: a deep dark hood, a long dark cloak, a big backpack with a purse.
- `doll/merchant_hooded_<direction>.png`: 48x48, 8 directions (`south`, `south_east`, `east`, `north_east`, `north`, `north_west`, `west`, `south_west`). Standing at the stall: the direction that faces the player.
- `merchant_hooded_sit_east.png`: 9 frames of 64x64 (576x64; frame 0 the standing east figure, hero at x 8, y 12), he sits down and holds; play once and hold frame 8. `merchant_hooded_seated_east.png` is frame 8 alone. Same format as the seated heroes, facing the bonfire on the right; a 1 px bob by code is enough.
- The first merchant (the bearded man in the wide hat) is in `art/handoff/merchant/`; both appear in the game.
- Preview: `docs/art/boards/merchant-hooded.png`, `merchant-hooded-seated.gif`. Cost: 3 gens (south img2img 1, v3 from reference 1, sit-down 1).
