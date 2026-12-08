# The Tower's merchant shopkeeper (2 poses), hand-off to UX-2

PixelLab v3 character from text, heroes' sprite style and size (48x48, 8 directions), hero palette, hard alpha, transparent. A stout friendly man with a short beard, a wide-brimmed brown hat, a dark brown coat, a big backpack with rolled blankets and a purse.
- `doll/merchant_<direction>.png`: 48x48, 8 directions (`south`, `south_east`, `east`, `north_east`, `north`, `north_west`, `west`, `south_west`). Standing at the stall: use the direction that faces the player (east or south_east).
- `merchant_sit_east.png`: 9 frames of 64x64 (576x64; frame 0 is the standing east figure, hero at x 8, y 12), he sits down and puts the pack behind him; play once and hold frame 8. `merchant_seated_east.png` is frame 8 alone. Same format as the seated heroes, facing the bonfire on the right. A 1 px bob by code is enough for the seated idle.
- Preview: `docs/art/boards/merchant.png`, `merchant-seated.gif`. Cost 3 of the 4 gens (character 2, sit-down 1).
