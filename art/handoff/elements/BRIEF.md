# Element overlays (BURNING / SHOCKED / FROZEN), hand-off to UX-2

`fx_element_fire.png`, `fx_element_shock.png`, `fx_element_frost.png`: each 1024x64 = 8 frames of 128x64, PNG8 Apollo, hard alpha, loop (fire is a ping-pong of 5 painted frames). The middle of every frame is empty: put the word there.
- fire: two flames at the sides over a dark ember line (the centre fill the painter added is removed).
- shock: the painted bolt, placed twice (the right one mirrored, out of phase) by code; it flickers yellow, cream and blue.
- frost: a thin crystalline ice ring that glints.
Tests with real words: `docs/art/boards/element-fire-test.gif`, `element-shock-test.gif`, `element-frost-test.gif`, board `docs/art/boards/element-overlays.png`. Words are drawn by code only for the test.
Cost: 8 PixelLab gens (fire 2, shock 3 + the animation, frost 2; shock needed re-draws because the painter drew a frame, then a single bolt). Batch total with the pennant: 10 of the cap 21.
